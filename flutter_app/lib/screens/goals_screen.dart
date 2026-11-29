import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/spendmate_store.dart';
import '../theme/app_theme.dart';
import '../widgets/top_bar_actions.dart';
import '../widgets/upi_pay_sheet.dart';

class ScheduledBill {
  final String id;
  final String title;
  final String provider;
  final double amount;
  final String dueDate;
  final String vpa;
  final String category;
  final IconData icon;
  bool isPaid;

  ScheduledBill({
    required this.id,
    required this.title,
    required this.provider,
    required this.amount,
    required this.dueDate,
    required this.vpa,
    required this.category,
    required this.icon,
    this.isPaid = false,
  });
}

class CategoryLimitItem {
  final String category;
  double limit;
  final IconData icon;
  final Color color;

  CategoryLimitItem({
    required this.category,
    required this.limit,
    required this.icon,
    required this.color,
  });
}

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({Key? key}) : super(key: key);

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  int _selectedTabIndex = 0; // 0: Savings Goals, 1: Limits, 2: Bills

  final List<CategoryLimitItem> _categoryLimits = [
    CategoryLimitItem(
      category: 'Food & Dining',
      limit: 3000.0,
      icon: Icons.restaurant,
      color: AppColors.primaryLight,
    ),
    CategoryLimitItem(
      category: 'Transit & Metro',
      limit: 1200.0,
      icon: Icons.directions_bus,
      color: const Color(0xFF0284C7),
    ),
    CategoryLimitItem(
      category: 'Shopping & General',
      limit: 1500.0,
      icon: Icons.shopping_bag,
      color: const Color(0xFFF59E0B),
    ),
    CategoryLimitItem(
      category: 'College & Academic',
      limit: 800.0,
      icon: Icons.menu_book,
      color: const Color(0xFF10B981),
    ),
  ];

  final List<ScheduledBill> _bills = [
    ScheduledBill(
      id: 'B-1',
      title: 'Airtel Xstream Fiber WiFi',
      provider: 'Airtel Broadband',
      amount: 799.0,
      dueDate: 'Due Oct 28 (5 days left)',
      vpa: 'airtel@icici',
      category: 'Bills & Utility',
      icon: Icons.wifi,
    ),
    ScheduledBill(
      id: 'B-2',
      title: 'Jio 5G Prepaid Plan',
      provider: 'Reliance Jio',
      amount: 299.0,
      dueDate: 'Due Oct 31 (8 days left)',
      vpa: 'jio@upi',
      category: 'Bills & Utility',
      icon: Icons.phone_android,
    ),
    ScheduledBill(
      id: 'B-3',
      title: 'College Mess & Meal Plan',
      provider: 'Campus Canteen Services',
      amount: 3500.0,
      dueDate: 'Due Nov 05 (13 days left)',
      vpa: 'campus@sbi',
      category: 'Bills & Utility',
      icon: Icons.restaurant,
    ),
    ScheduledBill(
      id: 'B-4',
      title: 'Spotify Student Premium',
      provider: 'Spotify India',
      amount: 119.0,
      dueDate: 'Due Nov 10 (18 days left)',
      vpa: 'spotify@paytm',
      category: 'Bills & Utility',
      icon: Icons.music_note,
    ),
  ];

  void _openCreateGoalModal() {
    final titleController = TextEditingController(text: 'MacBook Pro Fund');
    final targetController = TextEditingController(text: '25000');
    final deadlineController = TextEditingController(text: '60 days left');
    String selectedCategory = 'Personal Tech';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Create Savings Goal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text('Goal Name', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: titleController,
                  style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(hintText: 'e.g. Goa Trip, New Phone'),
                ),
                const SizedBox(height: 12),

                Text('Target Amount (₹)', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(hintText: '5000', prefixText: '₹ '),
                ),
                const SizedBox(height: 12),

                Text('Target Deadline', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: deadlineController,
                  style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(hintText: '30 days left'),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final title = titleController.text.trim();
                      final target = double.tryParse(targetController.text) ?? 5000.0;
                      if (title.isNotEmpty) {
                        SpendMateStore.instance.createGoal(
                          title: title,
                          category: selectedCategory,
                          target: target,
                          deadline: deadlineController.text.trim(),
                          icon: 'savings',
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('🎉 Goal "$title" created!'), backgroundColor: AppColors.primaryTeal),
                        );
                      }
                    },
                    child: Text('Create Goal', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDepositModal(SavingsGoal goal) {
    final amountController = TextEditingController(text: '500');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Deposit to Goal', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                          Text(goal.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryLight)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text('Deposit Amount (₹)', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(prefixText: '₹ '),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [100, 250, 500, 1000].map((amt) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.darkInput,
                            side: BorderSide(color: AppColors.borderDark),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onPressed: () => amountController.text = amt.toString(),
                          child: Text('+₹$amt', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final amt = double.tryParse(amountController.text) ?? 500.0;
                      SpendMateStore.instance.addSavings(goal.id, amt);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('🎯 Saved +₹${amt.toInt()} into "${goal.title}"!'), backgroundColor: AppColors.primaryTeal),
                      );
                    },
                    child: Text('Deposit Savings', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openWithdrawModal(SavingsGoal goal) {
    if (goal.saved <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pot "${goal.title}" has ₹0 saved. Nothing to remove.'),
          backgroundColor: AppColors.warningOrange,
        ),
      );
      return;
    }

    final defaultAmt = (goal.saved >= 500 ? 500 : goal.saved).toInt();
    final amountController = TextEditingController(text: defaultAmt.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final enteredAmt = double.tryParse(amountController.text) ?? 0.0;
            final isExceeding = enteredAmt > goal.saved;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Remove Money from Pot',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                goal.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      IconButton(
                        icon: Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Pot Balance Info Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderDark),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Available in Pot:',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        Text(
                          '₹${goal.saved.toStringAsFixed(0)}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emeraldSuccess,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Amount to Remove (₹)',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      errorText: isExceeding ? 'Cannot remove more than ₹${goal.saved.toInt()}' : null,
                    ),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 12),

                  // Quick chips
                  Row(
                    children: [
                      ...[100, 250, 500].map((amt) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.darkInput,
                                side: BorderSide(color: AppColors.borderDark),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              onPressed: () {
                                setModalState(() {
                                  amountController.text = amt.toString();
                                });
                              },
                              child: Text(
                                '-₹$amt',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.warningOrange.withValues(alpha: 0.12),
                              side: BorderSide(color: AppColors.warningOrange.withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () {
                              setModalState(() {
                                amountController.text = goal.saved.toInt().toString();
                              });
                            },
                            child: Text(
                              'All',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warningOrange,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warningOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isExceeding || enteredAmt <= 0
                          ? null
                          : () {
                              final amt = double.tryParse(amountController.text) ?? 0.0;
                              if (amt > 0 && amt <= goal.saved) {
                                SpendMateStore.instance.withdrawSavings(goal.id, amt);
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('✓ Removed ₹${amt.toInt()} from "${goal.title}"'),
                                    backgroundColor: AppColors.warningOrange,
                                  ),
                                );
                              }
                            },
                      child: Text(
                        'Remove ₹${enteredAmt.toInt()} from Pot',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          },
        );
      },
    );
  }

  void _confirmDeleteGoal(SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.darkSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.borderDark),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.roseExpense.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline, color: AppColors.roseExpense, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Remove Pot?',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to remove "${goal.title}"?',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This will remove this savings pot. Current accumulated amount is ₹${goal.saved.toStringAsFixed(0)}.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                SpendMateStore.instance.deleteGoal(goal.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🗑️ Pot "${goal.title}" removed'),
                    backgroundColor: AppColors.roseExpense,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roseExpense,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text(
                'Remove',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([SpendMateStore.instance, ThemeController.instance]),
      builder: (context, child) {
        final store = SpendMateStore.instance;
        return Scaffold(
          backgroundColor: AppColors.darkCanvas,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.darkSurface.withOpacity(0.95),
            elevation: 0,
            titleSpacing: 12,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primaryTeal.withOpacity(0.4)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedTabIndex == 0
                            ? 'Savings Goals'
                            : (_selectedTabIndex == 1 ? 'Spending Limits' : 'Bills & Subscriptions'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      Text(
                        _selectedTabIndex == 0
                            ? 'Pots · ${store.goals.length} Goals'
                            : (_selectedTabIndex == 1
                                ? 'Ceilings & Category Caps'
                                : '${_bills.length} Upcoming Bills'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: const [
              TopBarActions(),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clean, Balanced Segmented Tab Control (Properly Aligned Across Page)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSubNavSegment(
                          title: 'Savings Goals',
                          count: store.goals.length,
                          isSelected: _selectedTabIndex == 0,
                          onTap: () => setState(() => _selectedTabIndex = 0),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildSubNavSegment(
                          title: 'Limits',
                          count: null,
                          isSelected: _selectedTabIndex == 1,
                          onTap: () => setState(() => _selectedTabIndex = 1),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildSubNavSegment(
                          title: 'Bills',
                          count: _bills.length,
                          isSelected: _selectedTabIndex == 2,
                          onTap: () => setState(() => _selectedTabIndex = 2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                if (_selectedTabIndex == 0)
                  _buildSavingsGoalsTab(store)
                else if (_selectedTabIndex == 1)
                  _buildLimitsTab(store)
                else
                  _buildBillsTab(store),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSavingsGoalsTab(SpendMateStore store) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total Personal Savings Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Personal Savings', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(
                          '₹${store.totalSavedAmount.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        Text(
                          'of ₹${store.totalSavingsTarget.toStringAsFixed(0)} target',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.savings_outlined, size: 26, color: AppColors.primaryLight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: store.overallGoalsPercentage,
                  backgroundColor: AppColors.darkInput,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Active Goals List Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Pots',
              style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            InkWell(
              onTap: _openCreateGoalModal,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'New Pot',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Goals Cards
        if (store.goals.isEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.savings_outlined, color: AppColors.primaryLight, size: 22),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No Active Savings Goals',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "+ New Pot" above to create a savings goal.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...store.goals.map((goal) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.savings, size: 17, color: AppColors.primaryLight),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              goal.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${goal.category} · ${goal.deadline}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 10.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          '${(goal.progressPercentage * 100).toInt()}%',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '₹${goal.saved.toStringAsFixed(0)} / ₹${goal.target.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '₹${(goal.target - goal.saved).clamp(0, double.infinity).toStringAsFixed(0)} left',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: goal.progressPercentage,
                      backgroundColor: AppColors.darkInput,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emeraldSuccess),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Sleek, reduced size down options (Never overflows)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Remove Pot Option (Compact)
                        InkWell(
                          onTap: () => _confirmDeleteGoal(goal),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: AppColors.roseExpense.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.roseExpense.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.delete_outline, size: 11, color: AppColors.roseExpense),
                                const SizedBox(width: 3),
                                Text(
                                  'Remove',
                                  style: GoogleFonts.inter(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.roseExpense,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Remove Money Button (Compact)
                            InkWell(
                              onTap: () => _openWithdrawModal(goal),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: AppColors.darkInput,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.borderDark),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.remove, size: 11, color: AppColors.warningOrange),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Remove Money',
                                      style: GoogleFonts.inter(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),

                            // Add Money Button (Compact)
                            InkWell(
                              onTap: () => _openDepositModal(goal),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTeal,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.add, size: 11, color: Colors.white),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Add Money',
                                      style: GoogleFonts.inter(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

        // Round-Up Rule Active Card (High Contrast Slate)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.military_tech_outlined, size: 20, color: AppColors.primaryLight),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Round-Up Rule Active',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTeal.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+₹${store.roundUpTotal.toStringAsFixed(0)} saved',
                            style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primaryLight),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('Saves spare change automatically on every UPI spend.', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLimitsTab(SpendMateStore store) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Monthly Spending Limit Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Budget Ceiling', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(
                          '₹${store.monthlyBudget.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        Text(
                          '₹${store.remainingBudget.toStringAsFixed(0)} remaining of limit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showEditMonthlyLimitDialog(store),
                    icon: const Icon(Icons.edit, size: 14),
                    label: Text('Edit Limit', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: store.budgetUtilizedPercentage,
                  backgroundColor: AppColors.darkInput,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    store.budgetUtilizedPercentage > 0.9
                        ? AppColors.errorRose
                        : (store.budgetUtilizedPercentage > 0.75 ? AppColors.warningOrange : AppColors.primaryTeal),
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spent: ₹${store.totalSpent.toStringAsFixed(0)} (${(store.budgetUtilizedPercentage * 100).toInt()}%)',
                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  Text(
                    '11 days remaining',
                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Daily Pace Guideline Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSuccess.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.speed, size: 20, color: AppColors.emeraldSuccess),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recommended Daily Pace Limit', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                    Text(
                      '₹${(store.remainingBudget / 11).clamp(0, double.infinity).toStringAsFixed(0)} / day',
                      style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    Text(
                      'Spend under this to avoid exhausting your limit',
                      style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Category Spending Limits Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Category Spending Limits',
              style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            InkWell(
              onTap: _showAddCategoryLimitDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'Set Limit',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // List of category limits
        ..._categoryLimits.map((catItem) {
          final spent = store.expenses.where((e) {
            return e.category.toLowerCase().contains(catItem.category.toLowerCase().split(' ').first);
          }).fold(0.0, (sum, e) => sum + e.amount);

          final progress = catItem.limit > 0 ? (spent / catItem.limit).clamp(0.0, 1.0) : 0.0;
          final isExceeded = spent > catItem.limit;
          final isNear = spent > catItem.limit * 0.75;

          final Color statusColor = isExceeded
              ? AppColors.errorRose
              : (isNear ? AppColors.warningOrange : AppColors.emeraldSuccess);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: catItem.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(catItem.icon, size: 16, color: catItem.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            catItem.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            '₹${spent.toStringAsFixed(0)} spent of ₹${catItem.limit.toStringAsFixed(0)} cap',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        isExceeded ? 'Exceeded' : (isNear ? 'Near Cap' : 'Healthy'),
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.darkInput,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isExceeded
                          ? '₹${(spent - catItem.limit).toStringAsFixed(0)} over limit'
                          : '₹${(catItem.limit - spent).toStringAsFixed(0)} available',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isExceeded ? AppColors.errorRose : AppColors.textMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showEditCategoryLimitDialog(catItem),
                      child: Text(
                        'Change Cap',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryLight),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  void _markBillPaid(ScheduledBill bill) {
    final index = _bills.indexOf(bill);
    if (index == -1) return;

    final expenseId = 'BILL-EXP-${DateTime.now().millisecondsSinceEpoch}';

    final paidExpense = Expense(
      id: expenseId,
      title: bill.title,
      amount: bill.amount,
      category: bill.category,
      date: 'Today',
      group: 'TODAY',
      method: 'UPI',
      bank: bill.provider,
      icon: 'receipt',
    );

    setState(() {
      _bills.removeAt(index);
    });

    SpendMateStore.instance.addExpense(paidExpense);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Paid & removed "${bill.title}" (₹${bill.amount.toStringAsFixed(0)})'),
        backgroundColor: AppColors.emeraldSuccess,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _bills.insert(index.clamp(0, _bills.length), bill);
            });
            SpendMateStore.instance.deleteExpense(expenseId);
          },
        ),
      ),
    );
  }

  void _removeBill(ScheduledBill bill) {
    final index = _bills.indexOf(bill);
    if (index == -1) return;

    setState(() {
      _bills.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Removed "${bill.title}"'),
        backgroundColor: AppColors.warningOrange,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _bills.insert(index.clamp(0, _bills.length), bill);
            });
          },
        ),
      ),
    );
  }

  Widget _buildBillsTab(SpendMateStore store) {
    final totalPendingAmount = _bills.fold(0.0, (sum, b) => sum + b.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bills Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending Bills This Month', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(
                          '₹${totalPendingAmount.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        Text(
                          _bills.isEmpty
                              ? 'All clear! No pending recurring bills'
                              : '${_bills.length} upcoming recurring commitments',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.bolt, size: 26, color: AppColors.primaryLight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.darkInput,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, size: 14, color: AppColors.emeraldSuccess),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Smart reminders active · 1-tap pay via UPI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Upcoming Bills Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Scheduled Bills (${_bills.length})',
              style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            InkWell(
              onTap: _showAddBillDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'Add Bill',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // List of bills or Empty State
        if (_bills.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.emeraldSuccess.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_outline, color: AppColors.emeraldSuccess, size: 30),
                ),
                const SizedBox(height: 12),
                Text(
                  'All Bills Paid!',
                  style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'You have no pending scheduled bills. Great job staying on top of your finances!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _showAddBillDialog,
                  icon: const Icon(Icons.add, size: 14, color: AppColors.primaryLight),
                  label: Text('Add New Bill', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryLight)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
          )
        else
          ..._bills.map((bill) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          bill.icon,
                          size: 18,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bill.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                            Text(
                              '${bill.provider} · ${bill.dueDate}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${bill.amount.toStringAsFixed(0)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => _removeBill(bill),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(Icons.close, size: 16, color: AppColors.textMuted.withValues(alpha: 0.7)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Action buttons row: Pay UPI and Mark Paid (which removes it)
                  Row(
                    children: [
                      // Pay via UPI Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            UpiPaySheet.show(
                              context,
                              initialAmount: bill.amount,
                              initialPayee: bill.provider,
                              initialVpa: bill.vpa,
                              initialCategory: bill.category,
                              initialNote: bill.title,
                            );
                          },
                          icon: const Icon(Icons.bolt, size: 14),
                          label: Text('Pay UPI', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Mark as Paid Button (Removes bill immediately, logs expense, provides Undo)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _markBillPaid(bill),
                          icon: const Icon(Icons.check, size: 14, color: AppColors.emeraldSuccess),
                          label: Text(
                            'Mark Paid',
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.emeraldSuccess),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.emeraldSuccess.withValues(alpha: 0.35)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  void _showEditMonthlyLimitDialog(SpendMateStore store) {
    final controller = TextEditingController(text: store.monthlyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Monthly Budget Limit', style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set your overall spending limit for the month (₹)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(fontSize: 18, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(prefixText: '₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final newBudget = double.tryParse(controller.text.trim()) ?? store.monthlyBudget;
              if (newBudget > 0) {
                store.updateMonthlyBudget(newBudget);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✓ Monthly budget limit updated to ₹${newBudget.toStringAsFixed(0)}'), backgroundColor: AppColors.primaryTeal),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showEditCategoryLimitDialog(CategoryLimitItem item) {
    final controller = TextEditingController(text: item.limit.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit ${item.category} Limit', style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set maximum monthly spending cap (₹)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(fontSize: 18, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(prefixText: '₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final newLimit = double.tryParse(controller.text.trim()) ?? item.limit;
              if (newLimit > 0) {
                setState(() => item.limit = newLimit);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✓ ${item.category} limit set to ₹${newLimit.toStringAsFixed(0)}'), backgroundColor: AppColors.primaryTeal),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            child: const Text('Save Limit'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryLimitDialog() {
    final catController = TextEditingController(text: 'Entertainment');
    final limitController = TextEditingController(text: '1500');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Category Limit', style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category Name', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: catController,
              style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
              decoration: const InputDecoration(hintText: 'e.g. Entertainment, Gym, Books'),
            ),
            const SizedBox(height: 12),
            Text('Monthly Limit (₹)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: limitController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(prefixText: '₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final cat = catController.text.trim();
              final limit = double.tryParse(limitController.text.trim()) ?? 1000.0;
              if (cat.isNotEmpty && limit > 0) {
                setState(() {
                  _categoryLimits.add(
                    CategoryLimitItem(
                      category: cat,
                      limit: limit,
                      icon: Icons.tune,
                      color: AppColors.primaryTeal,
                    ),
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✓ Added limit for $cat: ₹${limit.toStringAsFixed(0)}'), backgroundColor: AppColors.primaryTeal),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            child: const Text('Add Limit'),
          ),
        ],
      ),
    );
  }

  void _showAddBillDialog() {
    final titleController = TextEditingController();
    final providerController = TextEditingController();
    final amountController = TextEditingController();
    final vpaController = TextEditingController(text: 'merchant@upi');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Schedule Recurring Bill', style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary, fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bill Name', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: titleController,
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(hintText: 'e.g. Gym Membership, Netflix'),
              ),
              const SizedBox(height: 10),
              Text('Biller / Provider', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: providerController,
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(hintText: 'e.g. Gold Gym, Netflix India'),
              ),
              const SizedBox(height: 10),
              Text('Amount (₹)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
                decoration: const InputDecoration(prefixText: '₹ '),
              ),
              const SizedBox(height: 10),
              Text('Biller UPI ID (Optional)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: vpaController,
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(hintText: 'e.g. biller@okaxis'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              final prov = providerController.text.trim();
              final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
              final vpa = vpaController.text.trim();

              if (title.isNotEmpty && amt > 0) {
                setState(() {
                  _bills.add(
                    ScheduledBill(
                      id: 'B-${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      provider: prov.isNotEmpty ? prov : title,
                      amount: amt,
                      dueDate: 'Due 1st of next month',
                      vpa: vpa.isNotEmpty ? vpa : 'biller@upi',
                      category: 'Bills & Utility',
                      icon: Icons.receipt_long,
                    ),
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✓ Added bill "$title" for ₹${amt.toStringAsFixed(0)}'), backgroundColor: AppColors.primaryTeal),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            child: const Text('Save Bill'),
          ),
        ],
      ),
    );
  }

  Widget _buildSubNavSegment({
    required String title,
    required int? count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTeal : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryTeal.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : AppColors.darkInput,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
