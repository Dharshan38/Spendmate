import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/spendmate_store.dart';
import '../theme/app_theme.dart';

import '../widgets/add_expense_sheet.dart';
import '../widgets/top_bar_actions.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({Key? key}) : super(key: key);

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _activeCategory = 'All';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([SpendMateStore.instance, ThemeController.instance]),
      builder: (context, child) {
        final store = SpendMateStore.instance;
        final filteredExpenses = store.expenses.where((e) {
          final matchesCategory = _activeCategory == 'All' ||
              e.category.toLowerCase().contains(_activeCategory.toLowerCase());
          final matchesSearch = _searchQuery.isEmpty ||
              e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.bank.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.method.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchesCategory && matchesSearch;
        }).toList();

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
                        'Expenses',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      Text(
                        'October 2024 · ${store.expenses.length} txns',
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AddExpenseSheet.show(context),
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text('Add Expense', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
          body: Column(
            children: [
              // Search & Filter Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search expenses, merchants, UPI...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    fillColor: AppColors.darkCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                ),
              ),

              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: ['All', 'Food', 'Transit', 'Shopping', 'Bills'].map((cat) {
                    final isSelected = _activeCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryTeal,
                        backgroundColor: AppColors.darkCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: isSelected ? AppColors.primaryTeal : AppColors.borderDark),
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _activeCategory = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Transaction List
              Expanded(
                child: filteredExpenses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 42, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: 10),
                            Text(
                              _searchQuery.isNotEmpty ? 'No expenses match "$_searchQuery"' : 'No transactions in this category',
                              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap "+ Add Expense" to record a new transaction.',
                              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: filteredExpenses.length,
                        itemBuilder: (context, index) {
                          final item = filteredExpenses[index];
                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: AppColors.errorRose.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.centerRight,
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.delete_outline, color: Colors.white, size: 20),
                                  SizedBox(width: 6),
                                  Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                                ],
                              ),
                            ),
                            onDismissed: (direction) {
                              store.deleteExpense(item.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✓ Removed "${item.title}" from real-time database'),
                                  backgroundColor: AppColors.errorRose,
                                  action: SnackBarAction(
                                    label: 'UNDO',
                                    textColor: Colors.white,
                                    onPressed: () => store.addExpense(item),
                                  ),
                                ),
                              );
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _showTransactionDetail(context, item),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.darkCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.borderDark),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: AppColors.darkInput,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(_getCategoryIcon(item.category), size: 18, color: AppColors.primaryLight),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                          ),
                                          Text(
                                            '${item.category} · ${item.date}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('-₹${item.amount.toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                        Container(
                                          margin: const EdgeInsets.only(top: 2),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.darkInput,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(item.method, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primaryLight)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('food') || cat.contains('dining') || cat.contains('canteen') || cat.contains('restaurant')) {
      return Icons.restaurant;
    } else if (cat.contains('transit') || cat.contains('metro') || cat.contains('bus') || cat.contains('transport')) {
      return Icons.directions_bus;
    } else if (cat.contains('book') || cat.contains('college') || cat.contains('print') || cat.contains('study')) {
      return Icons.menu_book;
    } else if (cat.contains('bill') || cat.contains('utility') || cat.contains('recharge')) {
      return Icons.bolt;
    } else if (cat.contains('shop') || cat.contains('grocer') || cat.contains('mart')) {
      return Icons.shopping_bag;
    }
    return Icons.receipt_long;
  }

  static void _showTransactionDetail(BuildContext context, dynamic expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Transaction Details',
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Amount', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                        Text('₹${expense.amount.toStringAsFixed(0)}', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      ],
                    ),
                    Divider(height: 20, color: AppColors.borderDark),
                    _detailRow('Merchant / Title', expense.title),
                    const SizedBox(height: 8),
                    _detailRow('Category', expense.category),
                    const SizedBox(height: 8),
                    _detailRow('Payment Method', expense.method),
                    const SizedBox(height: 8),
                    _detailRow('Account / Bank', expense.bank),
                    const SizedBox(height: 8),
                    _detailRow('Date & Time', expense.date),
                    const SizedBox(height: 8),
                    _detailRow('Transaction ID', expense.id),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorRose,
                    side: BorderSide(color: AppColors.errorRose.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    SpendMateStore.instance.deleteExpense(expense.id);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✓ Removed "${expense.title}" from real-time database'),
                        backgroundColor: AppColors.errorRose,
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text('Delete Transaction', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
