import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/booking_ticket.dart';
import '../../../services/booking_ticket_pdf_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/flight_timeline.dart';
import '../controller/flight_booking_controller.dart';

/// E-Ticket screen — boarding pass style ticket for the confirmed booking.
class ETicketScreen extends StatelessWidget {
  const ETicketScreen({super.key});

  FlightBookingController _bookingController() {
    if (Get.isRegistered<FlightBookingController>()) {
      return Get.find<FlightBookingController>();
    }
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final p = _bookingController();

    return Obx(() {
      final booking = p.activeBooking.value;

      if (booking == null) {
        return const Scaffold(body: Center(child: Text('No booking selected')));
      }

      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.heroNavy,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'E-Ticket',
            style: AppTypography.cardHeading.copyWith(color: Colors.white),
          ),
          actions: [
            const AppSidebarMenuButton(color: Colors.white),
            TextButton.icon(
              onPressed: () async {
                try {
                  await saveBookingTicketPdf(BookingTicket.fromFlight(booking));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ticket opened for printing or saving.'),
                    ),
                  );
                } on Object catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not create ticket PDF: $error'),
                    ),
                  );
                }
              },
              icon: Icon(Icons.download_rounded, color: Colors.white),
              label: Text(
                'Download',
                style: AppTypography.caption.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                // Ticket card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.xlBorder,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 24,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          gradient: AppGradients.pageBackground,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SD TRAVELERS',
                                  style: AppTypography.label.copyWith(
                                    color: Colors.white,
                                    letterSpacing: 2,
                                  ),
                                ),
                                Text(
                                  'BOARDING PASS',
                                  style: AppTypography.heading3.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: AppRadius.pillBorder,
                              ),
                              child: Text(
                                'CONFIRMED',
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      _DashedDivider(),

                      // Flight timeline
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: FlightTimeline(flight: booking.flight),
                      ),

                      _DashedDivider(),

                      // Booking meta
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            _TicketMeta(label: 'PNR', value: booking.pnr),
                            _TicketMeta(
                              label: 'Booking ID',
                              value: booking.bookingId,
                            ),
                            _TicketMeta(label: 'Date', value: booking.travelDate),
                          ],
                        ),
                      ),

                      _DashedDivider(),

                      // Passengers
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PASSENGERS',
                              style: AppTypography.label.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...booking.travellers.indexed.map((
                              (int, dynamic) pair,
                            ) {
                              final (i, t) = pair;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Text(
                                      '${i + 1}.',
                                      style: AppTypography.caption,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        t.fullName.isNotEmpty
                                            ? t.fullName.toUpperCase()
                                            : 'ADULT ${i + 1}',
                                        style: AppTypography.cardHeading.copyWith(
                                          color: AppColors.inkNavy,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    if (i < booking.seats.length)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.turquoiseTint,
                                          borderRadius: AppRadius.pillBorder,
                                        ),
                                        child: Text(
                                          'Seat: ${booking.seats[i]}',
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.skyPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      _DashedDivider(),

                      // Add-ons
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            _TicketMeta(
                              label: 'Baggage',
                              value: booking.baggage.isNotEmpty
                                  ? booking.baggage.first
                                  : 'Included',
                            ),
                            _TicketMeta(
                              label: 'Meal',
                              value: booking.meals.isNotEmpty
                                  ? booking.meals.first
                                  : 'No Meal',
                            ),
                            _TicketMeta(
                              label: 'Insurance',
                              value: booking.insuranceIncluded
                                  ? 'Included'
                                  : 'Not added',
                            ),
                          ],
                        ),
                      ),

                      _DashedDivider(),

                      // QR placeholder
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TOTAL PAID',
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    _fmt(booking.fareBreakdown.total),
                                    style: AppTypography.price.copyWith(
                                      color: AppColors.inkNavy,
                                      fontSize: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    booking.payment.method,
                                    style: AppTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.inkNavy,
                                borderRadius: AppRadius.mediumBorder,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.qr_code_2_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                  Text(
                                    booking.pnr,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Footer
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.figmaSkyTint,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(16),
                          ),
                        ),
                        child: Text(
                          'This is an electronic ticket. Please carry a valid government-issued photo ID while travelling. SD Travelers | CIN: U63000GJ2024PTC123456',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Share button
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sharing e-ticket…')),
                    );
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.largeBorder,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.share_rounded,
                          color: AppColors.inkNavy,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Share E-Ticket',
                          style: AppTypography.button.copyWith(
                            color: AppColors.inkNavy,
                          ),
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
    });
  }
}

class _DashedDivider extends StatelessWidget {
  _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        const dash = 8.0;
        const gap = 5.0;
        final count = (constraints.maxWidth / (dash + gap)).floor();
        return Row(
          children: List.generate(
            count,
            (_) => Padding(
              padding: const EdgeInsets.only(right: gap),
              child: SizedBox(
                width: dash,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.borderSubtle),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TicketMeta extends StatelessWidget {
  const _TicketMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.label.copyWith(
              color: AppColors.textMuted,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.monoCode.copyWith(
              color: AppColors.inkNavy,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
