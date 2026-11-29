import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'spendmate_store.dart';

class BackendService extends ChangeNotifier {
  static final BackendService instance = BackendService._internal();
  BackendService._internal();

  /// Known candidate addresses for local backend:
  /// - 'localhost': Direct USB adb reverse / Desktop / Web
  /// - '10.69.199.140': Local Wi-Fi network IP of developer machine
  /// - '10.0.2.2': Android Emulator loopback
  /// - '192.168.56.1': Secondary network adapter
  static const List<String> defaultCandidates = [
    'localhost',
    '10.69.199.140',
    '10.0.2.2',
    '192.168.56.1',
  ];

  String activeHost = 'localhost';
  int port = 5000;

  String get serverUrl => 'http://$activeHost:$port';
  String get wsUrl => 'ws://$activeHost:$port';

  WebSocket? _webSocket;
  bool isConnected = false;
  bool isDiscovering = false;
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  final _transactionStreamController = StreamController<Expense>.broadcast();
  Stream<Expense> get onRealtimeTransaction => _transactionStreamController.stream;

  /// Probes candidate hosts in parallel and selects the fastest responding backend
  Future<String?> discoverActiveHost() async {
    isDiscovering = true;
    notifyListeners();

    for (final host in defaultCandidates) {
      try {
        final client = HttpClient();
        client.connectionTimeout = const Duration(milliseconds: 1500);
        final request = await client.getUrl(Uri.parse('http://$host:$port/api/health'));
        final response = await request.close().timeout(const Duration(milliseconds: 1500));
        final body = await response.transform(utf8.decoder).join();
        client.close();

        if (response.statusCode == 200) {
          final json = jsonDecode(body);
          if (json['status'] == 'online') {
            debugPrint('[BackendService] Connected to active backend at $host:$port');
            activeHost = host;
            isDiscovering = false;
            notifyListeners();
            return host;
          }
        }
      } catch (_) {
        // Continue to next candidate
      }
    }

    isDiscovering = false;
    notifyListeners();
    return null;
  }

  /// Automatically discovers the backend host and establishes real-time connection
  Future<void> autoConnect() async {
    if (isConnected) return;

    // 1. Probe for available host
    final foundHost = await discoverActiveHost();
    if (foundHost == null) {
      debugPrint('[BackendService] Searching for backend... Retrying in 6s');
      _scheduleReconnect();
      return;
    }

    // 2. Fetch full sync snapshot via REST to ensure instant hydration
    await fetchFullSync();

    // 3. Connect WebSocket to discovered host for real-time live events
    try {
      _webSocket = await WebSocket.connect(wsUrl).timeout(const Duration(seconds: 4));
      isConnected = true;
      notifyListeners();
      debugPrint('[BackendService] Connected to Real-time WebSocket at $wsUrl');

      // Heartbeat ping
      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        if (isConnected && _webSocket != null) {
          try {
            _webSocket!.add(jsonEncode({'event': 'PING'}));
          } catch (_) {}
        }
      });

      _webSocket!.listen(
        (message) {
          try {
            final parsed = jsonDecode(message.toString());
            final event = parsed['event'];
            final data = parsed['data'];

            debugPrint('[BackendService] Real-time event: $event');

            if (event == 'INITIAL_SYNC' && data != null) {
              SpendMateStore.instance.syncFromBackendData(Map<String, dynamic>.from(data));
            } else if (event == 'TRANSACTION_CREATED' && data != null) {
              final txnMap = data['transaction'] ?? data;
              final expense = Expense.fromJson(Map<String, dynamic>.from(txnMap));
              final roundUp = (data['roundUpAdded'] as num?)?.toDouble();

              List<SavingsGoal>? updatedGoals;
              if (data['goals'] is List) {
                updatedGoals = (data['goals'] as List)
                    .map((g) => SavingsGoal.fromJson(Map<String, dynamic>.from(g)))
                    .toList();
              }

              SpendMateStore.instance.handleTransactionCreated(
                expense,
                roundUpAdded: roundUp,
                updatedGoals: updatedGoals,
              );
              _transactionStreamController.add(expense);
            } else if (event == 'TRANSACTION_DELETED' && data != null) {
              final id = data['id']?.toString() ?? '';
              if (id.isNotEmpty) {
                SpendMateStore.instance.handleTransactionDeleted(id);
              }
            } else if (event == 'BUDGET_UPDATED' && data != null) {
              final budget = (data['monthlyBudget'] as num?)?.toDouble();
              if (budget != null) {
                SpendMateStore.instance.handleBudgetUpdated(budget);
              }
            } else if (event == 'GOALS_UPDATED' && data != null) {
              if (data['goals'] is List) {
                final goalsList = (data['goals'] as List)
                    .map((g) => SavingsGoal.fromJson(Map<String, dynamic>.from(g)))
                    .toList();
                SpendMateStore.instance.handleGoalsUpdated(goalsList);
              }
            }
          } catch (e) {
            debugPrint('[BackendService] Error handling WebSocket message: $e');
          }
        },
        onError: (err) {
          debugPrint('[BackendService] WebSocket error: $err');
          _scheduleReconnect();
        },
        onDone: () {
          debugPrint('[BackendService] WebSocket closed');
          isConnected = false;
          notifyListeners();
          _scheduleReconnect();
        },
      );
    } catch (e) {
      debugPrint('[BackendService] WebSocket connection failed to $wsUrl: $e');
      isConnected = false;
      notifyListeners();
      _scheduleReconnect();
    }
  }

  /// Full synchronization from backend REST endpoint
  Future<bool> fetchFullSync() async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 3);
      final request = await client.getUrl(Uri.parse('$serverUrl/api/sync'));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        if (json['success'] == true && json['data'] != null) {
          SpendMateStore.instance.syncFromBackendData(Map<String, dynamic>.from(json['data']));
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('[BackendService] Sync error: $e');
      return false;
    }
  }

  /// Process raw SMS or transaction text through the backend NLP pipeline
  Future<Expense?> processRawTransaction(String text) async {
    if (!isConnected) {
      await autoConnect();
    }

    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 5);
      final request = await client.postUrl(Uri.parse('$serverUrl/api/transactions/process'));
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode({'rawText': text})));

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(body);
        if (json['success'] == true && json['transaction'] != null) {
          final t = json['transaction'];
          final expense = Expense.fromJson(Map<String, dynamic>.from(t));
          return expense;
        }
      }
      return null;
    } catch (e) {
      debugPrint('[BackendService] Error processing transaction on backend: $e');
      return null;
    }
  }

  /// Add an expense directly to the real-time database
  Future<bool> addExpense(Expense expense) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client.postUrl(Uri.parse('$serverUrl/api/transactions'));
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode(expense.toJson())));

      final response = await request.close();
      client.close();
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('[BackendService] Error adding expense to backend: $e');
      return false;
    }
  }

  /// Delete an expense from the real-time database
  Future<bool> deleteExpense(String id) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client.deleteUrl(Uri.parse('$serverUrl/api/transactions/$id'));

      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[BackendService] Error deleting expense on backend: $e');
      return false;
    }
  }

  /// Update the monthly budget in real-time database
  Future<bool> updateBudget(double budget) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client.postUrl(Uri.parse('$serverUrl/api/budget'));
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode({'monthlyBudget': budget})));

      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[BackendService] Error updating budget on backend: $e');
      return false;
    }
  }

  /// Deposit savings into a goal in real-time database
  Future<bool> depositToGoal(String goalId, double amount) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client.postUrl(Uri.parse('$serverUrl/api/goals/$goalId/deposit'));
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode({'amount': amount})));

      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[BackendService] Error depositing to goal on backend: $e');
      return false;
    }
  }

  /// Delete a savings goal from real-time database
  Future<bool> deleteGoal(String id) async {
    if (isConnected && _webSocket != null) {
      try {
        _webSocket!.add(jsonEncode({
          'event': 'DELETE_GOAL',
          'data': {'id': id},
        }));
      } catch (_) {}
    }

    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client.deleteUrl(Uri.parse('$serverUrl/api/goals/$id'));

      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[BackendService] Error deleting goal on backend: $e');
      return false;
    }
  }

  /// Ask backend AI advisor
  Future<String?> askAi(String query) async {
    if (!isConnected) {
      await autoConnect();
    }

    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 5);
      final request = await client.postUrl(Uri.parse('$serverUrl/api/ai/query'));
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode({'query': query})));

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return json['answer'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('[BackendService] Error asking AI on backend: $e');
      return null;
    }
  }

  void _scheduleReconnect() {
    isConnected = false;
    notifyListeners();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 6), () {
      autoConnect();
    });
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _webSocket?.close();
    _transactionStreamController.close();
    super.dispose();
  }
}
