import '../models/models.dart';

class AiInsight {
  final String title;
  final String recommendation;
  final String category;
  final String impactLevel; // 'high', 'medium', 'positive'

  AiInsight({
    required this.title,
    required this.recommendation,
    required this.category,
    required this.impactLevel,
  });
}

class AiAdvisorService {
  /// Generates dynamic contextual financial recommendations based on actual spending
  static List<AiInsight> generateInsights({
    required List<Expense> expenses,
    required double monthlyBudget,
    required List<SavingsGoal> goals,
  }) {
    final insights = <AiInsight>[];

    final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final remaining = (monthlyBudget - totalSpent).clamp(0.0, double.infinity);
    final percentage = monthlyBudget > 0 ? (totalSpent / monthlyBudget) : 0.0;

    // 1. Budget Pace Check
    if (percentage > 0.70) {
      insights.add(AiInsight(
        title: 'High Burn Rate Warning',
        recommendation: 'You have utilized ${(percentage * 100).toStringAsFixed(0)}% of your monthly budget. Limit dining out to keep ₹${remaining.toStringAsFixed(0)} safe for month-end essentials.',
        category: 'Budget Pacing',
        impactLevel: 'high',
      ));
    } else {
      insights.add(AiInsight(
        title: 'Budget On Track',
        recommendation: 'Great pacing! You have ₹${remaining.toStringAsFixed(0)} remaining. At your current pace, you will finish the month with ₹${(remaining * 0.4).toStringAsFixed(0)} surplus to allocate to your savings goals.',
        category: 'Pacing Guide',
        impactLevel: 'positive',
      ));
    }

    // 2. Category Aggregation Check
    final Map<String, double> categorySums = {};
    for (var e in expenses) {
      categorySums[e.category] = (categorySums[e.category] ?? 0.0) + e.amount;
    }

    String topCategory = 'Food & Canteen';
    double topAmount = 0.0;
    categorySums.forEach((cat, amt) {
      if (amt > topAmount) {
        topAmount = amt;
        topCategory = cat;
      }
    });

    if (topAmount > 0) {
      insights.add(AiInsight(
        title: '$topCategory is your #1 Expense',
        recommendation: 'You have spent ₹${topAmount.toStringAsFixed(0)} on $topCategory (${((topAmount / (totalSpent > 0 ? totalSpent : 1)) * 100).toStringAsFixed(0)}% of all expenses). Micro-saving ₹50/day on this category adds ₹1,500/month.',
        category: topCategory,
        impactLevel: 'medium',
      ));
    }

    // 3. Savings Goal Acceleration
    if (goals.isNotEmpty) {
      final activeGoal = goals.firstWhere((g) => !g.isReached, orElse: () => goals.first);
      final needed = (activeGoal.target - activeGoal.saved).clamp(0.0, double.infinity);
      insights.add(AiInsight(
        title: 'Accelerate "${activeGoal.title}"',
        recommendation: 'You need ₹${needed.toStringAsFixed(0)} to reach your goal. Enabling 10% UPI round-up spare change can auto-fill this by ${activeGoal.deadline}.',
        category: 'Smart Savings',
        impactLevel: 'positive',
      ));
    }

    return insights;
  }

  /// Interactive AI Chat Query responder
  static String askAssistant(String question, {
    required List<Expense> expenses,
    required double monthlyBudget,
  }) {
    final q = question.toLowerCase();
    final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final remaining = (monthlyBudget - totalSpent).clamp(0.0, double.infinity);

    if (q.contains('afford') || q.contains('dinner') || q.contains('spend') || q.contains('buy')) {
      if (remaining > 500) {
        return 'Yes! You have ₹${remaining.toStringAsFixed(0)} remaining this month. A ₹200-300 purchase fits comfortably within today\'s ₹401 daily pace.';
      } else {
        return 'Caution advised: You only have ₹${remaining.toStringAsFixed(0)} remaining for the month. Consider deferring non-essential purchases.';
      }
    } else if (q.contains('food') || q.contains('dining') || q.contains('swiggy')) {
      final foodTotal = expenses.where((e) => e.category.toLowerCase().contains('food')).fold(0.0, (sum, e) => sum + e.amount);
      return 'You have spent ₹${foodTotal.toStringAsFixed(0)} on Food & Dining so far.';
    } else if (q.contains('budget') || q.contains('remaining') || q.contains('balance')) {
      return 'Your monthly budget is ₹${monthlyBudget.toStringAsFixed(0)}. Total spent is ₹${totalSpent.toStringAsFixed(0)}, leaving ₹${remaining.toStringAsFixed(0)} remaining.';
    } else {
      return 'Based on your recent transactions, your finances are healthy. Total spending is ₹${totalSpent.toStringAsFixed(0)} across ${expenses.length} transactions.';
    }
  }
}
