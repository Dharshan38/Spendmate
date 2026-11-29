import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ai_advisor_service.dart';
import '../services/spendmate_store.dart';
import '../theme/app_theme.dart';

class TopBarActions extends StatelessWidget {
  final Widget? leadingAction;

  const TopBarActions({Key? key, this.leadingAction}) : super(key: key);

  static void showNotifications(BuildContext context) {
    final store = SpendMateStore.instance;
    final insights = AiAdvisorService.generateInsights(
      expenses: store.expenses,
      monthlyBudget: store.monthlyBudget,
      goals: store.goals,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      isScrollControlled: true,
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
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primaryLight, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI Notifications & Insights',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            if (insights.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No new alerts. Your finances are on track! ✨',
                    style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              )
            else
              ...insights.take(3).map(
                    (i) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderDark),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.title,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            i.recommendation,
                            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDarkMode;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingAction != null) ...[
              leadingAction!,
              const SizedBox(width: 2),
            ],
            // Bell Notification Icon
            InkResponse(
              onTap: () => showNotifications(context),
              radius: 18,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.notifications_none_outlined,
                  size: 21,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 2),
            // Light / Dark Mode Toggle
            InkResponse(
              onTap: () => ThemeController.instance.toggleTheme(),
              radius: 18,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: anim,
                    child: ScaleTransition(scale: anim, child: child),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    key: ValueKey(isDark),
                    size: 21,
                    color: isDark ? AppColors.warningOrange : AppColors.primaryTeal,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }
}
