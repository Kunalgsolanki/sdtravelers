import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/flight_booking_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/booking_stepper.dart';
import '../../../widgets/travel_components.dart';
import '../controller/flight_booking_controller.dart';

/// Payment method selection screen.
class FlightPaymentScreen extends StatefulWidget {
  const FlightPaymentScreen({super.key});

  @override
  State<FlightPaymentScreen> createState() => _FlightPaymentScreenState();
}

class _FlightPaymentScreenState extends State<FlightPaymentScreen> {
  final _upiCtrl = TextEditingController();
  final _cardNumCtrl = TextEditingController();
  final _cardExpCtrl = TextEditingController();
  final _cardCvvCtrl = TextEditingController();
  final _cardNameCtrl = TextEditingController();
  late final FlightBookingController _bookingController;
  String _selectedBank = 'HDFC Bank';

  static const _banks = [
    'HDFC Bank',
    'ICICI Bank',
    'SBI',
    'Axis Bank',
    'Kotak Bank',
    'Bank of Baroda',
    'Yes Bank',
  ];

  @override
  void initState() {
    super.initState();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : _initBinding();
  }

  FlightBookingController _initBinding() {
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  @override
  void dispose() {
    _upiCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardExpCtrl.dispose();
    _cardCvvCtrl.dispose();
    _cardNameCtrl.dispose();
    super.dispose();
  }

  void _proceed() {
    _bookingController.enterPaymentStep();
    Navigator.of(context).pushNamed('/flights/processing');
  }

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final p = _bookingController;

    return Obx(() {
      final breakdown = p.fareBreakdown;

      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                FigmaDarkHeader(
                  kicker: 'BOOKING · PAYMENT',
                  title: 'Secure Checkout',
                  onBack: () => Navigator.of(context).pop(),
                ),
                const BookingStepper(currentStep: 3),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [
                      // Payment method tabs
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.xlBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Column(
                          children: [
                            // Tab row
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.figmaSkyTint,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                              ),
                              child: Row(
                                children: PaymentMethodType.values.map((m) {
                                  final selected = p.paymentMethod.value == m;
                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () => p.setPaymentMethod(m),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.skyPrimary
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.only(
                                            topLeft: m == PaymentMethodType.upi
                                                ? const Radius.circular(16)
                                                : Radius.zero,
                                            topRight:
                                                m == PaymentMethodType.wallet
                                                ? const Radius.circular(16)
                                                : Radius.zero,
                                          ),
                                        ),
                                        child: Text(
                                          m.label,
                                          textAlign: TextAlign.center,
                                          style: AppTypography.caption.copyWith(
                                            color: selected
                                                ? Colors.white
                                                : AppColors.textMuted,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            fontSize: 10.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),

                            // Content
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: _paymentContent(p),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Security badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_rounded,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '100% Secure · 256-bit SSL Encrypted',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Mini fare summary
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.xlBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Total Amount',
                              style: AppTypography.cardHeading.copyWith(
                                color: AppColors.inkNavy,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _fmt(breakdown.total),
                              style: AppTypography.price.copyWith(
                                color: AppColors.inkNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: GestureDetector(
              onTap: _proceed,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppGradients.skyAction,
                  borderRadius: AppRadius.largeBorder,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'PAY ${_fmt(breakdown.total)}',
                      style: AppTypography.button.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _paymentContent(FlightBookingController p) {
    return switch (p.paymentMethod.value) {
      PaymentMethodType.upi => _UpiContent(controller: _upiCtrl),
      PaymentMethodType.card => _CardContent(
        numCtrl: _cardNumCtrl,
        expCtrl: _cardExpCtrl,
        cvvCtrl: _cardCvvCtrl,
        nameCtrl: _cardNameCtrl,
      ),
      PaymentMethodType.netBanking => _NetBankingContent(
        selected: _selectedBank,
        banks: _banks,
        onChanged: (v) => setState(() => _selectedBank = v ?? _selectedBank),
      ),
      PaymentMethodType.wallet => const _WalletContent(),
    };
  }
}

class _UpiContent extends StatelessWidget {
  const _UpiContent({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter your UPI ID',
          style: AppTypography.cardHeading.copyWith(
            color: AppColors.inkNavy,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          decoration: InputDecoration(
            hintText: 'yourname@upi',
            hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            filled: true,
            fillColor: AppColors.surfaceSubtle,
            border: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.skyPrimary),
            ),
            suffixText: 'Verify',
            suffixStyle: AppTypography.caption.copyWith(
              color: AppColors.skyPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const _QuickUpiRow(),
      ],
    );
  }
}

class _QuickUpiRow extends StatelessWidget {
  const _QuickUpiRow();

  @override
  Widget build(BuildContext context) {
    final apps = [
      (Icons.payment_rounded, 'GPay'),
      (Icons.phone_android_rounded, 'PhonePe'),
      (Icons.account_balance_wallet_rounded, 'Paytm'),
      (Icons.currency_rupee_rounded, 'BHIM'),
    ];
    return Row(
      children: apps.map((item) {
        return Expanded(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: AppRadius.mediumBorder,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  Icon(item.$1, color: AppColors.skyPrimary, size: 22),
                  const SizedBox(height: 4),
                  Text(item.$2, style: AppTypography.caption),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CardContent extends StatelessWidget {
  const _CardContent({
    required this.numCtrl,
    required this.expCtrl,
    required this.cvvCtrl,
    required this.nameCtrl,
  });

  final TextEditingController numCtrl;
  final TextEditingController expCtrl;
  final TextEditingController cvvCtrl;
  final TextEditingController nameCtrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Input(hint: 'Card Number', controller: numCtrl, maxLength: 19),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _Input(hint: 'MM/YY', controller: expCtrl, maxLength: 5),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _Input(
                hint: 'CVV',
                controller: cvvCtrl,
                obscure: true,
                maxLength: 3,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Input(hint: 'Cardholder Name', controller: nameCtrl),
        const SizedBox(height: 8),
        Text(
          '⚠ CVV is never stored. This is a demo UI only.',
          style: AppTypography.caption.copyWith(color: AppColors.warning),
        ),
      ],
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.maxLength,
  });

  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      maxLength: maxLength,
      keyboardType: TextInputType.number,
      style: AppTypography.body.copyWith(color: AppColors.inkNavy),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
        counterText: '',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.skyPrimary),
        ),
      ),
    );
  }
}

class _NetBankingContent extends StatelessWidget {
  const _NetBankingContent({
    required this.selected,
    required this.banks,
    required this.onChanged,
  });

  final String selected;
  final List<String> banks;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      style: AppTypography.body.copyWith(color: AppColors.inkNavy),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorder,
          borderSide: BorderSide(color: AppColors.skyPrimary),
        ),
      ),
      items: banks
          .map((b) => DropdownMenuItem<String>(value: b, child: Text(b)))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _WalletContent extends StatelessWidget {
  const _WalletContent();

  @override
  Widget build(BuildContext context) {
    final wallets = [
      (Icons.account_balance_wallet_rounded, 'Paytm Wallet'),
      (Icons.payment_rounded, 'Amazon Pay'),
      (Icons.phone_android_rounded, 'Mobikwik'),
      (Icons.currency_rupee_rounded, 'Freecharge'),
    ];
    return Column(
      children: wallets.map((w) {
        return GestureDetector(
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: AppRadius.mediumBorder,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(w.$1, color: AppColors.skyPrimary, size: 22),
                const SizedBox(width: 10),
                Text(
                  w.$2,
                  style: AppTypography.body.copyWith(color: AppColors.inkNavy),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
