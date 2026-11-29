import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_config.dart';

class SupabaseService {
  static final SupabaseService instance = SupabaseService._internal();
  SupabaseService._internal();

  SupabaseClient? get _client =>
      SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  bool get isConfigured => SupabaseConfig.isConfigured;

  User? get currentUser => _client?.auth.currentUser;

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  /// Sign Up with Email and Password
  Future<AuthResponse?> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    if (_client == null) return null;
    return await _client!.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
  }

  /// Sign In with Email and Password
  Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    if (_client == null) return null;
    return await _client!.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign Out
  Future<void> signOut() async {
    if (_client == null) return;
    await _client!.auth.signOut();
  }

  /// Stream real-time expenses collection
  Stream<List<Expense>>? streamExpenses() {
    if (_client == null || currentUser == null) return null;
    return _client!
        .from('expenses')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((records) => records
            .map((item) => Expense(
                  id: item['id']?.toString() ?? '',
                  title: item['title'] ?? '',
                  amount: (item['amount'] as num?)?.toDouble() ?? 0.0,
                  category: item['category'] ?? 'General',
                  date: item['date'] ?? '',
                  group: item['group_name'] ?? 'TODAY',
                  method: item['method'] ?? 'UPI',
                  bank: item['bank'] ?? 'Primary Account',
                  icon: item['icon'] ?? 'receipt',
                ))
            .toList());
  }

  /// Stream real-time savings goals collection
  Stream<List<SavingsGoal>>? streamGoals() {
    if (_client == null || currentUser == null) return null;
    return _client!
        .from('savings_goals')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((records) => records
            .map((item) => SavingsGoal(
                  id: item['id']?.toString() ?? '',
                  title: item['title'] ?? '',
                  category: item['category'] ?? 'Savings',
                  target: (item['target'] as num?)?.toDouble() ?? 1000.0,
                  saved: (item['saved'] as num?)?.toDouble() ?? 0.0,
                  deadline: item['deadline'] ?? 'Active',
                  icon: item['icon'] ?? 'savings',
                ))
            .toList());
  }

  /// Fetch all expenses for the authenticated user
  Future<List<Expense>> fetchExpenses() async {
    if (_client == null || currentUser == null) return [];
    try {
      final response = await _client!
          .from('expenses')
          .select()
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => Expense(
                id: item['id']?.toString() ?? '',
                title: item['title'] ?? '',
                amount: (item['amount'] as num?)?.toDouble() ?? 0.0,
                category: item['category'] ?? 'General',
                date: item['date'] ?? '',
                group: item['group_name'] ?? 'TODAY',
                method: item['method'] ?? 'UPI',
                bank: item['bank'] ?? 'Primary Account',
                icon: item['icon'] ?? 'receipt',
              ))
          .toList();
    } catch (e) {
      debugPrint('Error fetching expenses from Supabase: $e');
      return [];
    }
  }

  /// Insert a new expense
  Future<Expense?> addExpense(Expense expense) async {
    if (_client == null || currentUser == null) return null;
    try {
      final response = await _client!.from('expenses').insert({
        'id': expense.id,
        'user_id': currentUser!.id,
        'title': expense.title,
        'amount': expense.amount,
        'category': expense.category,
        'date': expense.date,
        'group_name': expense.group,
        'method': expense.method,
        'bank': expense.bank,
        'icon': expense.icon,
      }).select().single();

      return Expense(
        id: response['id']?.toString() ?? expense.id,
        title: response['title'] ?? expense.title,
        amount: (response['amount'] as num?)?.toDouble() ?? expense.amount,
        category: response['category'] ?? expense.category,
        date: response['date'] ?? expense.date,
        group: response['group_name'] ?? expense.group,
        method: response['method'] ?? expense.method,
        bank: response['bank'] ?? expense.bank,
        icon: response['icon'] ?? expense.icon,
      );
    } catch (e) {
      debugPrint('Error inserting expense into Supabase: $e');
      return null;
    }
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    if (_client == null || currentUser == null) return;
    try {
      await _client!.from('expenses').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting expense from Supabase: $e');
    }
  }

  /// Fetch savings goals
  Future<List<SavingsGoal>> fetchGoals() async {
    if (_client == null || currentUser == null) return [];
    try {
      final response = await _client!
          .from('savings_goals')
          .select()
          .order('created_at', ascending: true);

      return (response as List<dynamic>)
          .map((item) => SavingsGoal(
                id: item['id']?.toString() ?? '',
                title: item['title'] ?? '',
                category: item['category'] ?? 'Savings',
                target: (item['target'] as num?)?.toDouble() ?? 1000.0,
                saved: (item['saved'] as num?)?.toDouble() ?? 0.0,
                deadline: item['deadline'] ?? 'Active',
                icon: item['icon'] ?? 'savings',
              ))
          .toList();
    } catch (e) {
      debugPrint('Error fetching goals from Supabase: $e');
      return [];
    }
  }

  /// Add a savings goal
  Future<SavingsGoal?> addGoal(SavingsGoal goal) async {
    if (_client == null || currentUser == null) return null;
    try {
      final response = await _client!.from('savings_goals').insert({
        'id': goal.id,
        'user_id': currentUser!.id,
        'title': goal.title,
        'category': goal.category,
        'target': goal.target,
        'saved': goal.saved,
        'deadline': goal.deadline,
        'icon': goal.icon,
      }).select().single();

      return SavingsGoal(
        id: response['id']?.toString() ?? goal.id,
        title: response['title'] ?? goal.title,
        category: response['category'] ?? goal.category,
        target: (response['target'] as num?)?.toDouble() ?? goal.target,
        saved: (response['saved'] as num?)?.toDouble() ?? goal.saved,
        deadline: response['deadline'] ?? goal.deadline,
        icon: response['icon'] ?? goal.icon,
      );
    } catch (e) {
      debugPrint('Error inserting goal into Supabase: $e');
      return null;
    }
  }

  /// Update saved amount for a goal
  Future<void> updateGoalAmount(String id, double newAmount) async {
    if (_client == null || currentUser == null) return;
    try {
      await _client!
          .from('savings_goals')
          .update({'saved': newAmount, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', id);
    } catch (e) {
      debugPrint('Error updating goal in Supabase: $e');
    }
  }

  /// Delete a savings goal from Supabase
  Future<void> deleteGoal(String id) async {
    if (_client == null || currentUser == null) return;
    try {
      await _client!.from('savings_goals').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting goal in Supabase: $e');
    }
  }
}
