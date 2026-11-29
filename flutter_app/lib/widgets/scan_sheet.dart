import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/app_theme.dart';
import 'upi_pay_sheet.dart';

class ScanSheet extends StatefulWidget {
  const ScanSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ScanSheet(),
    );
  }

  @override
  State<ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends State<ScanSheet> with SingleTickerProviderStateMixin {
  late final MobileScannerController _scannerController;
  late AnimationController _animController;
  late Animation<double> _laserAnim;

  bool _flashOn = false;
  bool _isQrDetected = false;

  // Detected UPI Details
  String? _scannedVpa;
  String? _scannedPayee;
  double _scannedAmount = 100.0;
  String _scannedCategory = 'Food & Canteen';
  String? _scannedNote;

  final TextEditingController _amountController = TextEditingController(text: '100');
  final TextEditingController _purposeController = TextEditingController(text: 'Lunch');

  final List<String> _categories = [
    'Food & Canteen',
    'Shopping',
    'Transit & Metro',
    'College & Prints',
    'Bills & Utility',
    'General',
  ];

  final List<Map<String, String>> _quickPurposes = [
    {'emoji': '🍽️', 'title': 'Lunch / Food', 'note': 'Lunch', 'cat': 'Food & Canteen'},
    {'emoji': '☕', 'title': 'Chai & Snacks', 'note': 'Chai & Snacks', 'cat': 'Food & Canteen'},
    {'emoji': '🛒', 'title': 'Groceries', 'note': 'Daily Groceries', 'cat': 'Shopping'},
    {'emoji': '🖨️', 'title': 'Prints & Xerox', 'note': 'Assignment Prints', 'cat': 'College & Prints'},
    {'emoji': '🚕', 'title': 'Metro / Travel', 'note': 'Travel Fare', 'cat': 'Transit & Metro'},
    {'emoji': '⚡', 'title': 'Bill / Utility', 'note': 'Utility Payment', 'cat': 'Bills & Utility'},
  ];

  final List<int> _quickAmounts = [50, 100, 200, 500, 1000];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _laserAnim = Tween<double>(begin: 0.05, end: 0.95).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      returnImage: false,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _scannerController.dispose();
    _amountController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isQrDetected) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    for (final barcode in barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        _parseAndApplyQr(raw.trim());
        break;
      }
    }
  }

  void _parseAndApplyQr(String raw) {
    String vpa = raw;
    String payee = 'UPI Merchant';
    double? parsedAmount;
    String category = 'Food & Canteen';
    String note = 'Lunch';

    if (raw.toLowerCase().startsWith('upi://pay')) {
      try {
        final uri = Uri.parse(raw);
        final pa = uri.queryParameters['pa'];
        final pn = uri.queryParameters['pn'];
        final am = double.tryParse(uri.queryParameters['am'] ?? '');
        final tn = uri.queryParameters['tn'];
        final mc = uri.queryParameters['mc'];

        if (pa != null && pa.isNotEmpty) vpa = pa;
        if (pn != null && pn.isNotEmpty) {
          payee = pn;
        } else if (pa != null) {
          payee = pa.split('@').first.toUpperCase();
        }
        if (am != null && am > 0) parsedAmount = am;
        if (tn != null && tn.isNotEmpty) note = tn;
        if (mc != null && mc.isNotEmpty) {
          category = _mapMccToCategory(mc);
        }
      } catch (_) {}
    } else if (raw.contains('@') && !raw.contains(' ')) {
      vpa = raw;
      payee = raw.split('@').first.toUpperCase();
    }

    final finalAmt = parsedAmount ?? 100.0;

    setState(() {
      _scannedVpa = vpa;
      _scannedPayee = payee;
      _scannedAmount = finalAmt;
      _scannedCategory = category;
      _scannedNote = note;
      _isQrDetected = true;
      _amountController.text = parsedAmount != null ? parsedAmount.toStringAsFixed(0) : '100';
      _purposeController.text = note;
    });
  }

  String _mapMccToCategory(String mcc) {
    final code = int.tryParse(mcc);
    if (code == null) return 'Shopping';
    if (code >= 5811 && code <= 5814) return 'Food & Canteen';
    if (code >= 5411 && code <= 5499) return 'Shopping';
    if (code >= 4000 && code <= 4789) return 'Transit & Metro';
    if (code >= 5942 && code <= 5943) return 'College & Prints';
    if (code >= 4800 && code <= 4999) return 'Bills & Utility';
    return 'Shopping';
  }

  void _resetScanner() {
    setState(() {
      _isQrDetected = false;
      _scannedVpa = null;
      _scannedPayee = null;
      _scannedNote = null;
      _amountController.text = '100';
      _purposeController.text = 'Lunch';
    });
  }

  void _setAmount(int amt) {
    setState(() {
      _amountController.text = amt.toString();
      _scannedAmount = amt.toDouble();
    });
  }

  void _selectQuickPurpose(Map<String, String> item) {
    setState(() {
      _purposeController.text = item['note']!;
      _scannedCategory = item['cat']!;
    });
  }

  void _proceedToPayUpi() {
    if (_scannedVpa == null || _scannedVpa!.isEmpty) return;

    final vpa = _scannedVpa!;
    final payee = _scannedPayee ?? 'Merchant';
    final amt = double.tryParse(_amountController.text.trim()) ?? _scannedAmount;
    final cat = _scannedCategory;
    final purpose = _purposeController.text.trim().isNotEmpty
        ? _purposeController.text.trim()
        : (_scannedNote ?? 'Payment');

    Navigator.of(context).pop();

    UpiPaySheet.show(
      context,
      initialVpa: vpa,
      initialPayee: payee,
      initialAmount: amt > 0 ? amt : 100.0,
      initialCategory: cat,
      initialNote: purpose,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(
        maxHeight: screenHeight * 0.92,
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: AppColors.borderDark, width: 1.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _isQrDetected ? Icons.check_circle : Icons.qr_code_scanner,
                              color: _isQrDetected ? AppColors.emeraldSuccess : AppColors.primaryLight,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isQrDetected ? 'SpendMate Scanner' : 'SpendMate Scanner',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  _isQrDetected
                                      ? 'Enter amount & purpose to send'
                                      : 'Scan any UPI QR code with Camera',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_isQrDetected) ...[
                          IconButton(
                            onPressed: () => _scannerController.switchCamera(),
                            icon: Icon(Icons.flip_camera_ios, color: AppColors.textSecondary, size: 19),
                            tooltip: 'Switch Camera',
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () async {
                              await _scannerController.toggleTorch();
                              setState(() => _flashOn = !_flashOn);
                            },
                            icon: Icon(
                              _flashOn ? Icons.flash_on : Icons.flash_off,
                              color: _flashOn ? Colors.amber : AppColors.textSecondary,
                              size: 19,
                            ),
                            tooltip: 'Flashlight',
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 6),
                        ],
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, color: AppColors.borderDark),

          // Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              child: _isQrDetected ? _buildScannedPaymentForm() : _buildCameraScanningView(),
            ),
          ),
        ],
      ),
    );
  }

  // View A: Camera Scanner Viewfinder
  Widget _buildCameraScanningView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Camera Viewport Frame
        Center(
          child: Container(
            width: double.infinity,
            height: 270,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _flashOn ? Colors.amber.withValues(alpha: 0.7) : AppColors.borderDark,
                width: 1.5,
              ),
              boxShadow: [
                if (_flashOn)
                  BoxShadow(
                    color: Colors.amber.withValues(alpha: 0.15),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Camera Feed
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: _onDetect,
                    errorBuilder: (context, error) {
                      return Container(
                        color: Colors.black,
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.videocam_off, color: Colors.redAccent, size: 22),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Camera Access Required',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Please allow camera permission in phone settings to scan QR codes.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Reticle Box
                  Center(
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primaryLight.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          _buildCornerBracket(Alignment.topLeft, true, true),
                          _buildCornerBracket(Alignment.topRight, true, false),
                          _buildCornerBracket(Alignment.bottomLeft, false, true),
                          _buildCornerBracket(Alignment.bottomRight, false, false),
                        ],
                      ),
                    ),
                  ),

                  // Animated Scanning Laser
                  AnimatedBuilder(
                    animation: _laserAnim,
                    builder: (context, _) {
                      return Positioned(
                        top: 270 * _laserAnim.value,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: 2.5,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.primaryLight,
                                AppColors.emeraldSuccess,
                                AppColors.primaryLight,
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryLight.withValues(alpha: 0.8),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Bottom Badge
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.center_focus_strong, size: 12, color: AppColors.primaryLight),
                            const SizedBox(width: 5),
                            Text(
                              'Align QR code inside box',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Helper Guide Card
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.bolt, color: AppColors.primaryLight, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Universal UPI QR Support',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Works with Google Pay, PhonePe, Paytm, BHIM & Bank QRs.',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Simulator for Testing/Emulators
        InkWell(
          onTap: () {
            _parseAndApplyQr('upi://pay?pa=canteen.swiggy@icici&pn=Campus%20Cafeteria&am=120&tn=Lunch%20Combo&mc=5812');
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.darkInput,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app_outlined, size: 15, color: AppColors.primaryLight),
                const SizedBox(width: 6),
                Text(
                  'Tap here to test scan "Campus Cafeteria" QR',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // View B: Dedicated Amount & Purpose Prompt Screen (Clean, Resilient, Zero Overflow)
  Widget _buildScannedPaymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Scanned Payee Banner Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.emeraldSuccess.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSuccess.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.verified, color: AppColors.emeraldSuccess, size: 22),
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
                            _scannedPayee ?? 'Verified Merchant',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.check_circle, size: 13, color: AppColors.emeraldSuccess),
                      ],
                    ),
                    Text(
                      _scannedVpa ?? 'upi@bank',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Rescan Button
              InkWell(
                onTap: _resetScanner,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.darkInput,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.qr_code_scanner, size: 12, color: AppColors.primaryLight),
                      const SizedBox(width: 4),
                      Text(
                        'Rescan',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. QUESTION 1: "How much amount do you want to enter?"
        Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'HOW MUCH AMOUNT WANT TO ENTER?',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  Text(
                    'INR (₹)',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Large Amount Input
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.darkInput,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Row(
                  children: [
                    Text(
                      '₹',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emeraldSuccess,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          final parsed = double.tryParse(val);
                          if (parsed != null) {
                            setState(() => _scannedAmount = parsed);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Quick Amount Increment Chips
              Row(
                children: _quickAmounts.map((amt) {
                  final isCurrent = _amountController.text == amt.toString();
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: GestureDetector(
                        onTap: () => _setAmount(amt),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.primaryTeal.withValues(alpha: 0.25)
                                : AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCurrent ? AppColors.primaryTeal : AppColors.borderDark,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '₹$amt',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                              color: isCurrent ? AppColors.primaryLight : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 3. QUESTION 2: "Purpose of amount send"
        Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'PURPOSE OF AMOUNT SEND',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _scannedCategory,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Purpose text field
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.darkInput,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.edit_note, color: AppColors.primaryLight, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _purposeController,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Add purpose (e.g. Lunch, Grocery, Chai, Prints)',
                          hintStyle: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Quick tap purpose chips
              Text(
                'Quick Purpose Suggestions:',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _quickPurposes.map((item) {
                  final isSelected = _purposeController.text == item['note'];
                  return GestureDetector(
                    onTap: () => _selectQuickPurpose(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryTeal.withValues(alpha: 0.25)
                            : AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryTeal : AppColors.borderDark,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(item['emoji']!, style: const TextStyle(fontSize: 11)),
                          const SizedBox(width: 4),
                          Text(
                            item['title']!,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 4. Expense Category Selector
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EXPENSE CATEGORY',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _scannedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setState(() => _scannedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryTeal.withValues(alpha: 0.25)
                                : AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryTeal : AppColors.borderDark,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 5. Proceed to Pay Button (Flexible / Fitted, Never Overflows)
        GestureDetector(
          onTap: _proceedToPayUpi,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF0284C7)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Proceed to Pay ₹${_amountController.text.isEmpty ? "0" : _amountController.text} via UPI',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCornerBracket(Alignment alignment, bool top, bool left) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border(
            top: top
                ? const BorderSide(color: AppColors.primaryLight, width: 3)
                : BorderSide.none,
            bottom: !top
                ? const BorderSide(color: AppColors.primaryLight, width: 3)
                : BorderSide.none,
            left: left
                ? const BorderSide(color: AppColors.primaryLight, width: 3)
                : BorderSide.none,
            right: !left
                ? const BorderSide(color: AppColors.primaryLight, width: 3)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
