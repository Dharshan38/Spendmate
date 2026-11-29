import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/spendmate_store.dart';
import '../services/upi_payment_service.dart';
import '../theme/app_theme.dart';

class UpiPaySheet extends StatefulWidget {
  final double? initialAmount;
  final String? initialPayee;
  final String? initialVpa;
  final String? initialCategory;
  final String? initialNote;

  const UpiPaySheet({
    super.key,
    this.initialAmount,
    this.initialPayee,
    this.initialVpa,
    this.initialCategory,
    this.initialNote,
  });

  static void show(
    BuildContext context, {
    double? initialAmount,
    String? initialPayee,
    String? initialVpa,
    String? initialCategory,
    String? initialNote,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => UpiPaySheet(
        initialAmount: initialAmount,
        initialPayee: initialPayee,
        initialVpa: initialVpa,
        initialCategory: initialCategory,
        initialNote: initialNote,
      ),
    );
  }

  @override
  State<UpiPaySheet> createState() => _UpiPaySheetState();
}

class _UpiPaySheetState extends State<UpiPaySheet> {
  late TextEditingController _amountController;
  late TextEditingController _vpaController;
  late TextEditingController _nameController;
  late TextEditingController _noteController;

  String _selectedCategory = 'Food & Canteen';
  UpiPaymentAppInfo _selectedApp = UpiPaymentService.popularApps.first;
  bool _paymentInitiated = false;
  bool _isLoading = false;
  bool _manualVpaMode = false;
  bool _rememberUpi = true;

  final List<String> _categories = [
    'Food & Canteen',
    'Transit & Metro',
    'College & Prints',
    'Shopping',
    'Bills & Utility',
    'General',
  ];

  final List<Map<String, String>> _presets = [
    {'name': 'Campus Canteen', 'vpa': 'canteen@upi', 'cat': 'Food & Canteen'},
    {'name': 'Swiggy', 'vpa': 'swiggy@icici', 'cat': 'Food & Canteen'},
    {'name': 'Zomato', 'vpa': 'zomato@axis', 'cat': 'Food & Canteen'},
    {'name': 'Metro Card', 'vpa': 'metro@dmrc', 'cat': 'Transit & Metro'},
    {'name': 'Campus Xerox', 'vpa': 'xerox@upi', 'cat': 'College & Prints'},
  ];

  @override
  void initState() {
    super.initState();
    final store = SpendMateStore.instance;
    final initialUpi = widget.initialVpa ??
        (store.savedUpiId.isNotEmpty ? store.savedUpiId : 'merchant@upi');

    _amountController = TextEditingController(
      text: widget.initialAmount != null && widget.initialAmount! > 0
          ? widget.initialAmount!.toStringAsFixed(0)
          : '',
    );
    _vpaController = TextEditingController(text: initialUpi);
    _nameController = TextEditingController(text: widget.initialPayee ?? '');
    _noteController = TextEditingController(
      text: (widget.initialNote != null && widget.initialNote!.trim().isNotEmpty)
          ? widget.initialNote!.trim()
          : 'SpendMate Expense',
    );
    _manualVpaMode = widget.initialVpa != null || store.savedUpiId.isEmpty;

    if (widget.initialCategory != null && _categories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _vpaController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _applyQuickAmount(double add) {
    final current = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final updated = current + add;
    _amountController.text = updated.toStringAsFixed(0);
  }

  void _applyPreset(Map<String, String> p) {
    setState(() {
      _nameController.text = p['name']!;
      _vpaController.text = p['vpa']!;
      _selectedCategory = p['cat']!;
    });
  }

  Future<void> _handlePayUpi() async {
    final amt = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final vpa = _vpaController.text.trim();
    final name = _nameController.text.trim();

    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount to pay.'),
          backgroundColor: AppColors.errorRose,
        ),
      );
      return;
    }

    if (vpa.isEmpty || !vpa.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid UPI ID (e.g., name@bank or 9876543210@upi).'),
          backgroundColor: AppColors.warningOrange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Save and remember UPI ID so SpendMate auto-connects next time without asking again
    if (_rememberUpi && vpa.isNotEmpty) {
      SpendMateStore.instance.updateSavedUpiId(vpa);
      SpendMateStore.instance.rememberUpiId(vpa);
    }

    final req = UpiPaymentRequest(
      payeeVpa: vpa,
      payeeName: name.isEmpty ? 'Merchant' : name,
      amount: amt,
      note: _noteController.text.trim(),
      category: _selectedCategory,
    );

    final launched = await UpiPaymentService.initiatePayment(
      req,
      selectedApp: _selectedApp,
    );

    setState(() {
      _isLoading = false;
      _paymentInitiated = true;
    });

    if (mounted) {
      if (launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening ${_selectedApp.name}... Confirm your UPI PIN in the app.'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open UPI app directly. You can confirm & log expense below.'),
            backgroundColor: AppColors.warningOrange,
          ),
        );
      }
    }
  }

  void _saveExpense() {
    final amt = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final vpa = _vpaController.text.trim();
    final name = _nameController.text.trim();

    if (_rememberUpi && vpa.isNotEmpty) {
      SpendMateStore.instance.updateSavedUpiId(vpa);
      SpendMateStore.instance.rememberUpiId(vpa);
    }

    final req = UpiPaymentRequest(
      payeeVpa: vpa,
      payeeName: name.isEmpty ? 'UPI Merchant' : name,
      amount: amt,
      note: _noteController.text.trim(),
      category: _selectedCategory,
    );

    final exp = UpiPaymentService.recordUpiExpense(
      req,
      appName: _selectedApp.id == 'any' ? 'UPI' : _selectedApp.name,
    );

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Saved ₹${exp.amount.toStringAsFixed(0)} to ${exp.title} (${exp.category}) in SpendMate!'),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.borderDark, width: 1.5)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bolt, color: AppColors.primaryLight, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pay via UPI App',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'GPay · PhonePe · Paytm · BHIM',
                              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldSuccess.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.emeraldSuccess.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    'Instant NPCI',
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.emeraldSuccess),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Merchant Presets
            Text(
              'QUICK PRESETS',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryLight, letterSpacing: 0.6),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _presets.map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(p['name']!, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textPrimary)),
                      backgroundColor: AppColors.darkInput,
                      side: BorderSide(color: AppColors.borderDark),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      onPressed: () => _applyPreset(p),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Amount Field
            Text(
              'Amount to Pay (₹)',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryLight,
              ),
              decoration: const InputDecoration(
                prefixText: '₹ ',
                prefixStyle: TextStyle(fontSize: 24, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
                hintText: '0',
              ),
            ),
            const SizedBox(height: 8),

            // Quick Amount Increment Buttons
            Row(
              children: [50.0, 100.0, 200.0, 500.0].map((val) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: OutlinedButton(
                      onPressed: () => _applyQuickAmount(val),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        side: BorderSide(color: AppColors.borderDark),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        '+₹${val.toInt()}',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Payee UPI ID (Auto-Connected vs Manual)
            if (!_manualVpaMode && SpendMateStore.instance.savedUpiId.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSuccess.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.emeraldSuccess.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSuccess.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bolt, color: AppColors.emeraldSuccess, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'AUTO-CONNECTED UPI',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.emeraldSuccess,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.check_circle, size: 12, color: AppColors.emeraldSuccess),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _vpaController.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _manualVpaMode = true),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        backgroundColor: AppColors.darkInput,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text('Change', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryLight)),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Payee UPI ID (VPA) / Mobile Number',
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (SpendMateStore.instance.savedUpiId.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _vpaController.text = SpendMateStore.instance.savedUpiId;
                          _manualVpaMode = false;
                        });
                      },
                      child: Text(
                        'Use Saved UPI',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryLight),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _vpaController,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'e.g. merchant@okaxis, 9876543210@upi',
                  prefixIcon: const Icon(Icons.alternate_email, size: 18),
                  suffixIcon: _vpaController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () => setState(() => _vpaController.clear()),
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _rememberUpi,
                      activeColor: AppColors.primaryTeal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (v) => setState(() => _rememberUpi = v ?? true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Remember & auto-connect this UPI ID (don't ask again)",
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              if (SpendMateStore.instance.recentUpiIds.isNotEmpty) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text('Recent: ', style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMuted)),
                      ...SpendMateStore.instance.recentUpiIds.map((vpa) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => setState(() => _vpaController.text = vpa),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.darkInput,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Text(vpa, style: GoogleFonts.inter(fontSize: 10, color: AppColors.primaryLight)),
                          ),
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 14),

            // Payee Name / Merchant
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Merchant / Payee Name', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Swiggy, Canteen',
                          prefixIcon: Icon(Icons.storefront_outlined, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Category', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.darkInput,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderDark),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            dropdownColor: AppColors.darkCard,
                            items: _categories.map((c) {
                              return DropdownMenuItem(
                                value: c,
                                child: Text(c, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedCategory = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Select Target Payment App
            Text(
              'PAYMENT APP TARGET',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryLight, letterSpacing: 0.6),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: UpiPaymentService.popularApps.map((app) {
                  final isSelected = _selectedApp.id == app.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(app.icon, size: 16, color: isSelected ? Colors.white : app.brandColor),
                      label: Text(
                        app.name,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primaryTeal,
                      backgroundColor: AppColors.darkInput,
                      side: BorderSide(color: isSelected ? AppColors.primaryTeal : AppColors.borderDark),
                      onSelected: (val) {
                        if (val) setState(() => _selectedApp = app);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            if (!_paymentInitiated) ...[
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handlePayUpi,
                  icon: _isLoading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.open_in_new, size: 18),
                  label: Text(
                    _isLoading ? 'Launching UPI...' : 'Pay with ${_selectedApp.name}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: AppColors.primaryLight, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'UPI payment launched in ${_selectedApp.name}. Log this expense?',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _handlePayUpi,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.borderDark),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text('Re-open App', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _saveExpense,
                            icon: const Icon(Icons.check, size: 16),
                            label: Text('Confirm & Save', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryTeal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
