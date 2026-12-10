import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/hotel_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../controller/travel_booking_controller.dart';
import '../models/travel_booking_models.dart';

/// Shared confirmation screen that accepts hotel, bus, or flight booking data.
class TravelBookingReviewScreen extends StatefulWidget {
  const TravelBookingReviewScreen({super.key, required this.draft});

  final TravelBookingDraft draft;

  @override
  State<TravelBookingReviewScreen> createState() =>
      _TravelBookingReviewScreenState();
}

class _TravelBookingReviewScreenState extends State<TravelBookingReviewScreen> {
  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.close_rounded),
          tooltip: 'Close',
        ),
        title: Text(
          _isConfirmed ? 'BOOKING CONFIRMED' : 'REVIEW BOOKING',
          style: AppTypography.caption.copyWith(
            color: AppColors.deepTurquoise,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.35,
          ),
        ),
        actions: const [AppSidebarMenuButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (_isConfirmed) ...[
            const SizedBox(height: AppSpacing.lg),
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 74,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Your booking is confirmed',
              textAlign: TextAlign.center,
              style: AppTypography.heading2,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Your ${draft.kind.label.toLowerCase()} details are ready in My Trips.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _BookingPreview(draft: draft),
          const SizedBox(height: AppSpacing.md),
          _SummaryCard(draft: draft),
          const SizedBox(height: AppSpacing.md),
          if (!_isConfirmed)
            SizedBox(
              height: 52,
              child: FilledButton(
                key: const ValueKey('confirm-travel-booking-button'),
                onPressed: () async {
                  if (!Get.isRegistered<TravelBookingController>()) {
                    TravelBookingBinding().dependencies();
                  }
                  await Get.find<TravelBookingController>().confirmBooking(
                    draft,
                  );
                  if (!mounted) return;
                  setState(() => _isConfirmed = true);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepTurquoise,
                  foregroundColor: AppColors.surface,
                ),
                child: const Text('Confirm and pay'),
              ),
            )
          else
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Back to home'),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingPreview extends StatelessWidget {
  const _BookingPreview({required this.draft});

  final TravelBookingDraft draft;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: SmoothAssetImage(
              assetPath: draft.imageAsset,
              semanticLabel: draft.title,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.kind.label.toUpperCase(),
                  style: AppTypography.label,
                ),
                const SizedBox(height: 4),
                Text(draft.title, style: AppTypography.cardHeading),
                const SizedBox(height: 2),
                Text(draft.subtitle, style: AppTypography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.draft});

  final TravelBookingDraft draft;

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
          Text('Payment summary', style: AppTypography.sectionHeading),
          const SizedBox(height: AppSpacing.sm),
          ...draft.summaryLines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(line.label, style: AppTypography.bodySmall),
                  ),
                  Text(
                    line.value,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text('Total payable', style: AppTypography.cardHeading),
              ),
              Text(
                formatHotelPrice(draft.totalAmount),
                style: AppTypography.price.copyWith(color: AppColors.darkNavy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
