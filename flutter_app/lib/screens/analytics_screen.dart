import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ai_advisor_service.dart';
import '../services/backend_service.dart';
import '../services/spendmate_store.dart';
import '../theme/app_theme.dart';
import '../widgets/top_bar_actions.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _aiPromptController = TextEditingController();
  String? _aiResponse;
  bool _isAiLoading = false;

  @override
  void dispose() {
    _aiPromptController.dispose();
    super.dispose();
  }

  Future<void> _askAi(SpendMateStore store) async {
    final query = _aiPromptController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isAiLoading = true;
      _aiResponse = 'Analyzing real-time transactions...';
    });

    String? backendAnswer;
    try {
      backendAnswer = await BackendService.instance.askAi(query);
    } catch (_) {}

    final answer = backendAnswer ??
        AiAdvisorService.askAssistant(
          query,
          expenses: store.expenses,
          monthlyBudget: store.monthlyBudget,
        );

    if (mounted) {
      setState(() {
        _isAiLoading = false;
        _aiResponse = answer;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([SpendMateStore.instance, ThemeController.instance]),
      builder: (context, child) {
        final store = SpendMateStore.instance;
        final insights = AiAdvisorService.generateInsights(
          expenses: store.expenses,
          monthlyBudget: store.monthlyBudget,
          goals: store.goals,
        );

        // Calculate Category Breakdown
        final Map<String, double> categoryTotals = {};
        for (var e in store.expenses) {
          categoryTotals[e.category] = (categoryTotals[e.category] ?? 0.0) + e.amount;
        }

        final totalSpent = store.totalSpent > 0 ? store.totalSpent : 1.0;

        return Scaffold(
          backgroundColor: AppColors.darkCanvas,
          appBar: AppBar(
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
                        'Analytics & AI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Pacing & Category Breakdown',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ask AI Assistant Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryTeal.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryTeal.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.auto_awesome, size: 20, color: AppColors.primaryLight),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ask SpendMate AI',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Instant answers about your balance & budget',
                                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Input bar
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _aiPromptController,
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'e.g. Can I afford dinner tonight?',
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: AppColors.borderDark),
                                ),
                              ),
                              onSubmitted: (_) => _askAi(store),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _askAi(store),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryTeal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Icon(Icons.send_rounded, size: 18),
                          ),
                        ],
                      ),

                      // Suggested Prompts
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildQuickChip('Can I afford dinner?', store),
                            const SizedBox(width: 6),
                            _buildQuickChip('How much spent on food?', store),
                            const SizedBox(width: 6),
                            _buildQuickChip('Budget remaining?', store),
                          ],
                        ),
                      ),

                      // AI Response Bubble
                      if (_aiResponse != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.darkInput,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.primaryLight),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _aiResponse!,
                                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Top Metrics Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        'Total Spent',
                        '₹${store.totalSpent.toStringAsFixed(0)}',
                        '${((store.totalSpent / (store.monthlyBudget > 0 ? store.monthlyBudget : 1)) * 100).toStringAsFixed(0)}% of limit',
                        Icons.payments_outlined,
                        AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        'Remaining',
                        '₹${store.remainingBudget.toStringAsFixed(0)}',
                        '11 days left',
                        Icons.account_balance_wallet_outlined,
                        AppColors.emeraldSuccess,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Category Spending Breakdown
                Text(
                  'Spending by Category',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  child: Column(
                    children: categoryTotals.entries.map((entry) {
                      final percentage = (entry.value / totalSpent).clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹${entry.value.toStringAsFixed(0)} (${(percentage * 100).toStringAsFixed(0)}%)',
                                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryLight),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percentage,
                                minHeight: 6,
                                backgroundColor: AppColors.darkInput,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // AI Financial Advice Feed
                Text(
                  'Smart Recommendations',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ...insights.map((insight) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.darkCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: insight.impactLevel == 'high'
                              ? AppColors.errorRose.withOpacity(0.4)
                              : AppColors.primaryTeal.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            insight.impactLevel == 'high' ? Icons.warning_amber_rounded : Icons.tips_and_updates_outlined,
                            size: 20,
                            color: insight.impactLevel == 'high' ? AppColors.errorRose : AppColors.primaryLight,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  insight.title,
                                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  insight.recommendation,
                                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickChip(String text, SpendMateStore store) {
    return GestureDetector(
      onTap: () {
        _aiPromptController.text = text;
        _askAi(store);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.darkInput,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderDark),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
