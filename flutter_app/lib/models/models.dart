class Expense {
  final String id;
  final String title;
  final double amount;
  final String category;
  final String date;
  final String group;
  final String method;
  final String bank;
  final String icon;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.group,
    required this.method,
    required this.bank,
    required this.icon,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? 'General',
      date: json['date'] ?? '',
      group: json['group'] ?? 'TODAY',
      method: json['method'] ?? 'UPI',
      bank: json['bank'] ?? 'Bank',
      icon: json['icon'] ?? 'receipt',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date,
      'group': group,
      'method': method,
      'bank': bank,
      'icon': icon,
    };
  }
}

class SavingsGoal {
  final String id;
  final String title;
  final String category;
  final double target;
  double saved;
  final String deadline;
  final String icon;

  SavingsGoal({
    required this.id,
    required this.title,
    required this.category,
    required this.target,
    required this.saved,
    required this.deadline,
    required this.icon,
  });

  double get progressPercentage => target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
  bool get isReached => saved >= target;

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'Savings',
      target: (json['target'] as num?)?.toDouble() ?? 1000.0,
      saved: (json['saved'] as num?)?.toDouble() ?? 0.0,
      deadline: json['deadline'] ?? 'Active',
      icon: json['icon'] ?? 'savings',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'target': target,
      'saved': saved,
      'deadline': deadline,
      'icon': icon,
    };
  }
}
