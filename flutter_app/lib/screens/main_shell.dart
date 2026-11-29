import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'expenses_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  static void navigateToTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainShellState>();
    state?.setTab(index);
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void setTab(int index) {
    if (mounted) {
      setState(() => _currentIndex = index);
    }
  }

  late final List<Widget> _screens = [
    HomeScreen(onNavigateTab: setTab),
    const ExpensesScreen(),
    const AnalyticsScreen(),
    const GoalsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.darkCanvas,
          body: IndexedStack(
            key: ValueKey(ThemeController.instance.isDarkMode),
            index: _currentIndex,
            children: [
              HomeScreen(onNavigateTab: setTab),
              const ExpensesScreen(),
              const AnalyticsScreen(),
              const GoalsScreen(),
              const ProfileScreen(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.darkSurface.withOpacity(0.95),
              border: Border(
                top: BorderSide(color: AppColors.borderDark, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 60,
                child: Row(
                  children: [
                    Expanded(child: _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home')),
                    Expanded(child: _buildNavItem(1, Icons.receipt_long_outlined, Icons.receipt_long, 'Expenses')),
                    Expanded(child: _buildNavItem(2, Icons.bar_chart_outlined, Icons.bar_chart, 'Analytics')),
                    Expanded(child: _buildNavItem(3, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, 'Budget')),
                    Expanded(child: _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile')),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected ? filledIcon : outlineIcon,
            size: 20,
            color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
