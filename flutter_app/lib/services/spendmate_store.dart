import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'backend_service.dart';
import 'supabase_service.dart';

class SpendMateStore extends ChangeNotifier {
  static final SpendMateStore instance = SpendMateStore._internal();
  SpendMateStore._internal() {
    _loadInitialData();
    _loadPreferences();
  }

  String userName = 'Rahul Sharma';
  String userEmail = 'rahul.sharma@gmail.com';
  String savedUpiId = 'rahul@okhdfcbank';
  List<String> recentUpiIds = ['canteen@upi', 'swiggy@icici', 'zomato@axis'];
  bool autoConnectUpi = true;
  double monthlyBudget = 6000.0;
  double roundUpTotal = 140.0;
  bool isLoading = false;

  List<Expense> expenses = [];
  List<SavingsGoal> goals = [];

  bool get isRealtimeConnected => BackendService.instance.isConnected;

  /// Sync data from real-time backend database payload
  void syncFromBackendData(Map<String, dynamic> data) {
    bool changed = false;

    if (data['transactions'] is List) {
      final List rawTxns = data['transactions'];
      expenses = rawTxns
          .map((t) => Expense.fromJson(Map<String, dynamic>.from(t)))
          .toList();
      changed = true;
    }

    if (data['goals'] is List) {
      final List rawGoals = data['goals'];
      goals = rawGoals
          .map((g) => SavingsGoal.fromJson(Map<String, dynamic>.from(g)))
          .toList();
      changed = true;
    }

    if (data['monthlyBudget'] != null) {
      monthlyBudget = (data['monthlyBudget'] as num).toDouble();
      changed = true;
    }

    if (data['roundUpTotal'] != null) {
      roundUpTotal = (data['roundUpTotal'] as num).toDouble();
      changed = true;
    }

    if (changed) {
      notifyListeners();
      debugPrint('[SpendMateStore] Hydrated ${expenses.length} txns from real-time database');
    }
  }

  /// Real-time event handler for incoming new transaction
  void handleTransactionCreated(
    Expense expense, {
    double? roundUpAdded,
    List<SavingsGoal>? updatedGoals,
  }) {
    final existingIdx = expenses.indexWhere((e) => e.id == expense.id);
    if (existingIdx >= 0) {
      expenses[existingIdx] = expense;
    } else {
      expenses.insert(0, expense);
    }

    if (roundUpAdded != null && roundUpAdded > 0) {
      roundUpTotal += roundUpAdded;
    }

    if (updatedGoals != null && updatedGoals.isNotEmpty) {
      goals = updatedGoals;
    }

    notifyListeners();
  }

  /// Real-time event handler for transaction deletion
  void handleTransactionDeleted(String id) {
    final initialCount = expenses.length;
    expenses.removeWhere((e) => e.id == id);
    if (expenses.length != initialCount) {
      notifyListeners();
    }
  }

  /// Real-time event handler for budget updates
  void handleBudgetUpdated(double budget) {
    if (monthlyBudget != budget) {
      monthlyBudget = budget;
      notifyListeners();
    }
  }

  /// Real-time event handler for goals updates
  void handleGoalsUpdated(List<SavingsGoal> newGoals) {
    goals = newGoals;
    notifyListeners();
  }

  /// Sync data from Supabase if connected
  Future<void> syncFromSupabase() async {
    if (!SupabaseService.instance.isConfigured || SupabaseService.instance.currentUser == null) {
      return;
    }
    isLoading = true;
    notifyListeners();

    try {
      final cloudExpenses = await SupabaseService.instance.fetchExpenses();
      if (cloudExpenses.isNotEmpty) {
        expenses = cloudExpenses;
      }

      final cloudGoals = await SupabaseService.instance.fetchGoals();
      if (cloudGoals.isNotEmpty) {
        goals = cloudGoals;
      }
    } catch (e) {
      debugPrint('Error syncing from Supabase: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _loadInitialData() {
    expenses = [
      Expense(
        id: 'SM-1',
        title: 'Lunch & Dining',
        amount: 80,
        category: 'Food & Canteen',
        date: 'Today, 1:15 PM',
        group: 'TODAY',
        method: 'UPI',
        bank: 'State Bank of India',
        icon: 'restaurant',
      ),
      Expense(
        id: 'SM-2',
        title: 'City Bus Pass',
        amount: 30,
        category: 'Transit & Metro',
        date: 'Today, 9:10 AM',
        group: 'TODAY',
        method: 'Cash',
        bank: 'Cash in Hand',
        icon: 'directions_bus',
      ),
      Expense(
        id: 'SM-3',
        title: 'Books & Stationery',
        amount: 120,
        category: 'College & Prints',
        date: 'Yesterday, 4:20 PM',
        group: 'YESTERDAY',
        method: 'UPI',
        bank: 'HDFC Bank',
        icon: 'menu_book',
      ),
      Expense(
        id: 'SM-4',
        title: 'Supermarket Groceries',
        amount: 340,
        category: 'Shopping',
        date: '17 Oct, 7:30 PM',
        group: 'THIS WEEK',
        method: 'Card',
        bank: 'ICICI Platinum',
        icon: 'shopping_bag',
      ),
    ];

    goals = [
      SavingsGoal(
        id: 'goal-1',
        title: 'Noise-Cancelling Headphones',
        category: 'Work Gadgets',
        target: 3500,
        saved: 2450,
        deadline: '15 Nov (27 days left)',
        icon: 'headphones',
      ),
      SavingsGoal(
        id: 'goal-2',
        title: 'Semester Trip to Goa',
        category: 'Travel & Trips',
        target: 8000,
        saved: 3200,
        deadline: '20 Dec (57 days left)',
        icon: 'flight',
      ),
      SavingsGoal(
        id: 'goal-3',
        title: 'Emergency Medical Cushion',
        category: 'Emergency',
        target: 4500,
        saved: 1500,
        deadline: 'Ongoing',
        icon: 'shield',
      ),
    ];
  }

  double get totalSpent => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get remainingBudget => (monthlyBudget - totalSpent).clamp(0.0, double.infinity);
  double get budgetUtilizedPercentage => monthlyBudget > 0 ? (totalSpent / monthlyBudget).clamp(0.0, 1.0) : 0.0;

  double get totalSavingsTarget => goals.fold(0.0, (sum, g) => sum + g.target);
  double get totalSavedAmount => goals.fold(0.0, (sum, g) => sum + g.saved);
  double get overallGoalsPercentage => totalSavingsTarget > 0 ? (totalSavedAmount / totalSavingsTarget).clamp(0.0, 1.0) : 0.0;

  void updateUserProfile({required String name, required String email}) {
    userName = name;
    userEmail = email;
    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedUpi = prefs.getString('spendmate_saved_upi_id');
      if (storedUpi != null && storedUpi.isNotEmpty) {
        savedUpiId = storedUpi;
      }
      final storedRecents = prefs.getStringList('spendmate_recent_upi_ids');
      if (storedRecents != null && storedRecents.isNotEmpty) {
        recentUpiIds = storedRecents;
      }
      autoConnectUpi = prefs.getBool('spendmate_auto_connect_upi') ?? true;
      notifyListeners();
    } catch (e) {
      debugPrint('[SpendMateStore] Error loading prefs: $e');
    }
  }

  Future<void> updateSavedUpiId(String upiId) async {
    final clean = upiId.trim();
    savedUpiId = clean;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('spendmate_saved_upi_id', clean);
    } catch (_) {}
  }

  Future<void> setAutoConnectUpi(bool value) async {
    autoConnectUpi = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('spendmate_auto_connect_upi', value);
    } catch (_) {}
  }

  Future<void> rememberUpiId(String upiId) async {
    final clean = upiId.trim();
    if (clean.isEmpty || !clean.contains('@')) return;

    if (savedUpiId.isEmpty || savedUpiId == 'merchant@upi') {
      await updateSavedUpiId(clean);
    }

    if (!recentUpiIds.contains(clean)) {
      recentUpiIds.insert(0, clean);
      if (recentUpiIds.length > 8) recentUpiIds.removeLast();
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('spendmate_recent_upi_ids', recentUpiIds);
      } catch (_) {}
    }
  }

  void updateMonthlyBudget(double newBudget) {
    monthlyBudget = newBudget;
    notifyListeners();
    // Sync to backend real-time database
    BackendService.instance.updateBudget(newBudget);
  }

  void addExpense(Expense expense) {
    final existingIdx = expenses.indexWhere((e) => e.id == expense.id);
    if (existingIdx >= 0) {
      expenses[existingIdx] = expense;
    } else {
      expenses.insert(0, expense);
    }
    notifyListeners();

    // Broadcast & persist to backend real-time database
    BackendService.instance.addExpense(expense);

    if (SupabaseService.instance.isConfigured && SupabaseService.instance.currentUser != null) {
      SupabaseService.instance.addExpense(expense);
    }
  }

  void deleteExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    notifyListeners();

    // Broadcast deletion to backend real-time database
    BackendService.instance.deleteExpense(id);
  }

  void addSavings(String goalId, double amount) {
    final index = goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      goals[index].saved = (goals[index].saved + amount).clamp(0.0, goals[index].target);
      notifyListeners();

      // Sync to backend real-time database
      BackendService.instance.depositToGoal(goalId, amount);

      if (SupabaseService.instance.isConfigured && SupabaseService.instance.currentUser != null) {
        SupabaseService.instance.updateGoalAmount(goalId, goals[index].saved);
      }
    }
  }

  void withdrawSavings(String goalId, double amount) {
    final index = goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      goals[index].saved = (goals[index].saved - amount).clamp(0.0, goals[index].target);
      notifyListeners();

      // Sync to backend real-time database
      BackendService.instance.depositToGoal(goalId, -amount);

      if (SupabaseService.instance.isConfigured && SupabaseService.instance.currentUser != null) {
        SupabaseService.instance.updateGoalAmount(goalId, goals[index].saved);
      }
    }
  }

  void createGoal({
    required String title,
    required String category,
    required double target,
    double initialSaved = 0.0,
    required String deadline,
    required String icon,
  }) {
    final newGoal = SavingsGoal(
      id: 'goal-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      target: target,
      saved: initialSaved,
      deadline: deadline,
      icon: icon,
    );
    goals.add(newGoal);
    notifyListeners();

    if (SupabaseService.instance.isConfigured && SupabaseService.instance.currentUser != null) {
      SupabaseService.instance.addGoal(newGoal);
    }
  }

  void deleteGoal(String id) {
    goals.removeWhere((g) => g.id == id);
    notifyListeners();

    // Sync to backend real-time database
    BackendService.instance.deleteGoal(id);

    // Sync to Supabase if configured
    if (SupabaseService.instance.isConfigured && SupabaseService.instance.currentUser != null) {
      SupabaseService.instance.deleteGoal(id);
    }
  }
}
