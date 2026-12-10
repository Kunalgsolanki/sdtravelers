import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/flight_timeline.dart';
import '../controller/flight_booking_controller.dart';

/// Booking confirmation screen shown after successful payment.
class BookingConfirmedScreen extends StatefulWidget {
  const BookingConfirmedScreen({super.key});

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scale;
  late final FlightBookingController _bookingController;

  @override
  void initState() {
    super.initState();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : _initBinding();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _scaleCtrl.forward();
  }

  FlightBookingController _initBinding() {
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final booking = _bookingController.activeBooking.value;

      if (booking == null) {
        return const Scaffold(body: Center(child: Text('Booking not found')));
      }

      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top success banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppGradients.pageBackground,
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [AppSidebarMenuButton(color: Colors.white)],
                      ),
                      ScaleTransition(
                        scale: _scale,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Booking Confirmed!',
                        style: AppTypography.heading2.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your e-ticket has been sent to ${booking.contactDetails.maskedEmail}',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Booking details card
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [
                      // PNR + Booking ID
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.xlBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MetaCol(
                                label: 'PNR',
                                value: booking.pnr,
                                mono: true,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: AppColors.borderSubtle,
                            ),
                            Expanded(
                              child: _MetaCol(
                                label: 'Booking ID',
                                value: booking.bookingId,
                                mono: true,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: AppColors.borderSubtle,
                            ),
                            Expanded(
                              child: _MetaCol(
                                label: 'Status',
                                value: 'Confirmed',
                                valueColor: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Flight timeline
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.xlBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: FlightTimeline(flight: booking.flight),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Travellers
                      _InfoCard(
                        title: 'Travellers',
                        icon: Icons.people_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: booking.travellers
                              .map(
                                (t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• ${t.fullName.isNotEmpty ? t.fullName : "Traveller"}  (${t.gender})',
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.inkNavy,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Payment summary
                      _InfoCard(
                        title: 'Payment',
                        icon: Icons.payment_rounded,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.payment.method,
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.inkNavy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'TXN: ${booking.payment.transactionId}',
                                    style: AppTypography.caption.copyWith(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _fmt(booking.fareBreakdown.total),
                              style: AppTypography.price.copyWith(
                                color: AppColors.inkNavy,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // CTA Buttons
                      _CtaButton(
                        label: 'View E-Ticket',
                        icon: Icons.receipt_long_rounded,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/my-trips/eticket'),
                        primary: true,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CtaButton(
                        label: 'Go to My Trips',
                        icon: Icons.luggage_rounded,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamedAndRemoveUntil(
                          AppRoutes.home,
                          (_) => false,
                          arguments: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _MetaCol extends StatelessWidget {
  const _MetaCol({
    required this.label,
    required this.value,
    this.mono = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool mono;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: mono
                ? AppTypography.monoCode.copyWith(
                    color: valueColor ?? AppColors.inkNavy,
                    fontSize: 13,
                  )
                : AppTypography.cardHeading.copyWith(
                    color: valueColor ?? AppColors.inkNavy,
                    fontSize: 13,
                  ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.skyPrimary),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppTypography.cardHeading.copyWith(
                  color: AppColors.inkNavy,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(color: AppColors.borderSubtle, height: 1),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: primary ? AppGradients.skyAction : null,
          color: primary ? null : AppColors.surface,
          borderRadius: AppRadius.largeBorder,
          border: Border.all(
            color: primary ? Colors.transparent : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: primary ? Colors.white : AppColors.inkNavy,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.button.copyWith(
                color: primary ? Colors.white : AppColors.inkNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
