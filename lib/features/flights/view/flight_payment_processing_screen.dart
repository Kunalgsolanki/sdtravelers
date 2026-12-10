import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../controller/flight_booking_controller.dart';

/// Animated payment processing screen — calls completePayment and auto-navigates.
class FlightPaymentProcessingScreen extends StatefulWidget {
  const FlightPaymentProcessingScreen({super.key});

  @override
  State<FlightPaymentProcessingScreen> createState() =>
      _FlightPaymentProcessingScreenState();
}

class _FlightPaymentProcessingScreenState
    extends State<FlightPaymentProcessingScreen>
    with SingleTickerProviderStateMixin {
  static const _navyTop = Color(0xFF071022);
  static const _navyMid = Color(0xFF0F172A);
  static const _navyBottom = Color(0xFF1E293B);
  static const _sky1 = Color(0xFF0284C7);
  static const _sky2 = Color(0xFF0EA5E9);
  static const _sky3 = Color(0xFF2563EB);
  static const _emerald = Color(0xFF059669);

  late final AnimationController _pulse;
  late final FlightBookingController _bookingController;

  /// Index of the active step. When == _steps.length, every step is done.
  int _step = 0;

  static const _steps = [
    'Verifying payment details',
    'Creating your booking',
    'Confirming with airline',
    'Generating PNR',
  ];

  @override
  void initState() {
    super.initState();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : _initBinding();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _runFlow();
  }

  FlightBookingController _initBinding() {
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _runFlow() async {
    for (var i = 0; i < _steps.length - 1; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (!mounted) return;
      setState(() => _step = i + 1);
    }

    final success = await _bookingController.completePayment();
    if (!mounted) return;

    if (success) {
      setState(() => _step = _steps.length);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/booking-confirmed',
        (route) => route.settings.name == '/home',
      );
    } else {
      _showFailure(
        _bookingController.lastError.value ?? 'Payment failed. Please retry.',
      );
    }
  }

  void _showFailure(String msg) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFE11D48).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFE11D48),
            size: 30,
          ),
        ),
        title: const Text(
          'Payment Failed',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          msg,
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF64748B)),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_sky1, _sky2, _sky3]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Retry Payment',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final p = _bookingController;
    final progress = _step / _steps.length;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _navyTop,
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_navyTop, _navyMid, _navyBottom],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  _buildPulseBadge(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Processing Payment',
                    textAlign: TextAlign.center,
                    style: AppTypography.heading2.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Please do not close the app or press back',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white60,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Obx(
                    () => _buildTripChip(
                      '${p.originCity.value} → ${p.destinationCity.value}',
                      _fmt(p.totalAmount),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildStepsCard(progress),
                  const Spacer(flex: 3),
                  _buildSecureFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPulseBadge() {
    return SizedBox(
      width: 150,
      height: 150,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          Widget ring(double offset) {
            final t = (_pulse.value + offset) % 1.0;
            return Container(
              width: 84 + 66 * t,
              height: 84 + 66 * t,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _sky2.withValues(alpha: (1 - t) * 0.55),
                  width: 2,
                ),
              ),
            );
          }

          return Stack(
            alignment: Alignment.center,
            children: [
              ring(0),
              ring(0.5),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_sky1, _sky2, _sky3],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _sky2.withValues(alpha: 0.45),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Transform.rotate(
                  angle: 0.785,
                  child: Icon(
                    Icons.flight_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTripChip(String route, String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flight_takeoff_rounded, color: _sky2, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              route,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 1,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: Colors.white24,
          ),
          Text(
            amount,
            style: AppTypography.caption.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsCard(double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation(_sky2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(progress * 100).round()}%',
                style: AppTypography.caption.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _steps.length; i++)
            _StepTile(
              label: _steps[i],
              done: i < _step,
              active: i == _step,
              isLast: i == _steps.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildSecureFooter() {
    Widget chip(String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        t,
        style: TextStyle(
          color: Colors.white54,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_rounded, color: _emerald, size: 14),
            const SizedBox(width: 6),
            Text(
              '256-BIT SECURE PAYMENT',
              style: AppTypography.caption.copyWith(
                color: Colors.white60,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            chip('UPI'),
            chip('VISA'),
            chip('MASTERCARD'),
            chip('RUPAY'),
          ],
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.label,
    required this.done,
    required this.active,
    required this.isLast,
  });

  final String label;
  final bool done;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    const sky = Color(0xFF0EA5E9);
    final dotColor = done
        ? AppColors.success
        : active
        ? sky
        : Colors.white.withValues(alpha: 0.12);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: sky.withValues(alpha: 0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, color: Colors.white, size: 15)
                      : active
                      ? const Padding(
                          padding: EdgeInsets.all(6),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: done
                          ? AppColors.success.withValues(alpha: 0.6)
                          : Colors.white12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: isLast ? 0 : 18),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: AppTypography.body.copyWith(
                  color: done || active ? Colors.white : Colors.white38,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
                child: Text(label),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
