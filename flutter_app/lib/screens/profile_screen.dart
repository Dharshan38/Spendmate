import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/spendmate_store.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/top_bar_actions.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _autoDetectSms = true;
  bool _aiInsightsEnabled = true;
  bool _roundUpRuleActive = true;

  void _showEditBudgetDialog(SpendMateStore store) {
    final controller = TextEditingController(text: store.monthlyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Monthly Budget', style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set your monthly spending ceiling (₹)', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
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

  void _showEditUpiDialog(SpendMateStore store) {
    final controller = TextEditingController(text: store.savedUpiId);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.bolt, color: AppColors.primaryLight, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Auto-Connected UPI ID',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Once added, SpendMate connects automatically without asking again.',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: GoogleFonts.plusJakartaSans(fontSize: 15, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                hintText: 'e.g. rahul@okhdfcbank, 9876543210@upi',
                prefixIcon: Icon(Icons.alternate_email, size: 18),
              ),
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
              final newUpi = controller.text.trim();
              if (newUpi.isNotEmpty && newUpi.contains('@')) {
                store.updateSavedUpiId(newUpi);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            child: const Text('Save & Connect'),
          ),
        ],
      ),
    );
  }

  void _handleSignOut() async {
    await SupabaseService.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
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
            backgroundColor: AppColors.darkSurface.withOpacity(0.95),
            elevation: 0,
            titleSpacing: 12,
            title: Text(
              'Profile & Preferences',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            actions: const [
              TopBarActions(),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryTeal, AppColors.primaryLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            store.userName.isNotEmpty ? store.userName[0].toUpperCase() : 'U',
                            style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.userName,
                              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              store.userEmail,
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Financial Settings Group
                Text(
                  'FINANCIAL CONTROLS',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryLight, letterSpacing: 0.8),
                ),
                const SizedBox(height: 8),
                Material(
                  color: AppColors.darkCard,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: AppColors.borderDark),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primaryLight),
                        title: Text('Monthly Budget', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        subtitle: Text('₹${store.monthlyBudget.toStringAsFixed(0)} / month', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        trailing: TextButton(
                          onPressed: () => _showEditBudgetDialog(store),
                          child: Text('Edit', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.primaryLight)),
                        ),
                      ),
                      Divider(height: 1, color: AppColors.borderDark),
                      SwitchListTile(
                        value: _roundUpRuleActive,
                        activeColor: AppColors.primaryTeal,
                        title: Text('Round-Up Spare Change', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        subtitle: Text('Auto-invest ₹10 micro-savings on every UPI spend', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        onChanged: (v) => setState(() => _roundUpRuleActive = v),
                      ),
                      Divider(height: 1, color: AppColors.borderDark),
                      ListTile(
                        leading: const Icon(Icons.bolt, color: AppColors.primaryLight),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Auto-Connected UPI',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (store.savedUpiId.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldSuccess.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.emeraldSuccess.withValues(alpha: 0.3)),
                                ),
                                child: Text('✓ Linked', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.emeraldSuccess)),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          store.savedUpiId.isNotEmpty ? '${store.savedUpiId} · Connects automatically' : 'Not connected · Tap to link',
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        trailing: TextButton(
                          onPressed: () => _showEditUpiDialog(store),
                          child: Text(
                            store.savedUpiId.isNotEmpty ? 'Change' : 'Connect',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.primaryLight),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // AI & Smart Automation Group
                Text(
                  'AI & AUTOMATION',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryLight, letterSpacing: 0.8),
                ),
                const SizedBox(height: 8),
                Material(
                  color: AppColors.darkCard,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: AppColors.borderDark),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _autoDetectSms,
                        activeColor: AppColors.primaryTeal,
                        title: Text('Auto-Detect SMS Transactions', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        subtitle: Text('Parse incoming bank & UPI payment alerts', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        onChanged: (v) => setState(() => _autoDetectSms = v),
                      ),
                      Divider(height: 1, color: AppColors.borderDark),
                      SwitchListTile(
                        value: _aiInsightsEnabled,
                        activeColor: AppColors.primaryTeal,
                        title: Text('AI Spending Advisor', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        subtitle: Text('Contextual pacing alerts and budget optimization', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        onChanged: (v) => setState(() => _aiInsightsEnabled = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Sign Out Button
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _handleSignOut,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRose,
                      side: BorderSide(color: AppColors.errorRose.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text('Log Out of SpendMate', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 24),

                // Footer: Centered Terms & Conditions and Developer Credits
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _showTermsDialog(context),
                        child: Text(
                          'Terms & Conditions',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Developed by Siddesh Dharshan',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Terms & Conditions',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SpendMate Privacy & Terms of Service',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '1. Privacy First: All personal transaction data is stored locally and securely encrypted on your device.\n\n'
                '2. Smart Processing: Automatic SMS transaction detection is processed on-device for maximum security and privacy.\n\n'
                '3. AI Advisory: Financial recommendations and analytics are generated locally to help optimize your monthly budget and savings targets.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Understood',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
