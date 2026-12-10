import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../models/booking_ticket.dart';
import '../../../models/flight_booking_models.dart';
import '../../../models/hotel_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/constants.dart';
import '../../../widgets/booking/booking_ticket_dialog.dart';
import '../../../widgets/press_lift_card.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../../widgets/travel_components.dart';
import '../../flights/controller/flight_booking_controller.dart';
import '../controller/travel_booking_controller.dart';
import '../models/travel_booking_models.dart';

enum _TripTab { upcoming, completed, cancelled }

enum _BookingCategory { all, flights, hotels, buses, tours }

class MyTripsTabScreen extends StatefulWidget {
  const MyTripsTabScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  State<MyTripsTabScreen> createState() => _MyTripsTabScreenState();
}

class _MyTripsTabScreenState extends State<MyTripsTabScreen> {
  _TripTab _selected = _TripTab.upcoming;
  _BookingCategory _selectedCategory = _BookingCategory.all;

  late final FlightBookingController _flightController;
  late final TravelBookingController _travelController;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<FlightBookingController>()) {
      FlightBookingBinding().dependencies();
    }
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    _flightController = Get.find<FlightBookingController>();
    _travelController = Get.find<TravelBookingController>();
    // Load persisted bookings when the tab opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _flightController.loadSavedBookings();
    });
  }

  static final _dateFmt = DateFormat('d MMM yyyy');

  DateTime? _parseTravelDate(String raw) {
    try {
      return _dateFmt.parse(raw);
    } catch (_) {
      return null;
    }
  }

  List<FlightBookingRecord> _filter(List<FlightBookingRecord> all) {
    final today = DateUtils.dateOnly(DateTime.now());

    final result = all.where((b) {
      if (_selectedCategory != _BookingCategory.all &&
          _selectedCategory != _BookingCategory.flights) {
        return false;
      }
      final travel = _parseTravelDate(b.travelDate);
      final isPast = travel != null && travel.isBefore(today);

      switch (_selected) {
        case _TripTab.upcoming:
          return b.status == BookingLifecycleStatus.confirmed && !isPast;
        case _TripTab.completed:
          return b.status == BookingLifecycleStatus.confirmed && isPast;
        case _TripTab.cancelled:
          return b.status == BookingLifecycleStatus.cancelled;
      }
    }).toList();

    // Soonest travel date first for upcoming, latest first otherwise.
    result.sort((a, b) {
      final da = _parseTravelDate(a.travelDate) ?? today;
      final db = _parseTravelDate(b.travelDate) ?? today;
      return _selected == _TripTab.upcoming
          ? da.compareTo(db)
          : db.compareTo(da);
    });
    return result;
  }

  List<TravelBookingDraft> _filterTravelBookings(List<TravelBookingDraft> all) {
    final today = DateUtils.dateOnly(DateTime.now());
    return all.where((booking) {
      if (booking.kind == TravelBookingKind.flight) return false;
      final matchesCategory = switch (_selectedCategory) {
        _BookingCategory.all => true,
        _BookingCategory.flights => false,
        _BookingCategory.hotels => booking.kind == TravelBookingKind.hotel,
        _BookingCategory.buses => booking.kind == TravelBookingKind.bus,
        _BookingCategory.tours => booking.kind == TravelBookingKind.tour,
      };
      if (!matchesCategory) return false;
      if (_selected == _TripTab.cancelled) {
        return booking.status == TravelBookingStatus.cancelled;
      }
      if (booking.status == TravelBookingStatus.cancelled) return false;
      return switch (_selected) {
        _TripTab.upcoming => !booking.travelDate.isBefore(today),
        _TripTab.completed => booking.travelDate.isBefore(today),
        _TripTab.cancelled => false,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _flightController;
    final travelProvider = _travelController;
    return Obx(() {
      final trips = _filter(provider.savedBookings);
      final travelTrips = _filterTravelBookings(
        travelProvider.confirmedBookings,
      );
      final hasTrips = trips.isNotEmpty || travelTrips.isNotEmpty;

      return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Trips & Bookings', style: AppTypography.heading2),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'All your confirmed flights, hotels, buses, and tour packages in one place.',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.borderSubtle),
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              scrollDirection: Axis.horizontal,
              children: [
                _BookingCategoryPill(
                  label: 'All',
                  selected: _selectedCategory == _BookingCategory.all,
                  onTap: () =>
                      setState(() => _selectedCategory = _BookingCategory.all),
                ),
                _BookingCategoryPill(
                  label: 'Flights',
                  selected: _selectedCategory == _BookingCategory.flights,
                  onTap: () => setState(
                    () => _selectedCategory = _BookingCategory.flights,
                  ),
                ),
                _BookingCategoryPill(
                  label: 'Hotels',
                  selected: _selectedCategory == _BookingCategory.hotels,
                  onTap: () => setState(
                    () => _selectedCategory = _BookingCategory.hotels,
                  ),
                ),
                _BookingCategoryPill(
                  label: 'Buses',
                  selected: _selectedCategory == _BookingCategory.buses,
                  onTap: () => setState(
                    () => _selectedCategory = _BookingCategory.buses,
                  ),
                ),
                _BookingCategoryPill(
                  label: 'Tours',
                  selected: _selectedCategory == _BookingCategory.tours,
                  onTap: () => setState(
                    () => _selectedCategory = _BookingCategory.tours,
                  ),
                ),
              ],
            ),
          ),
          if (provider.bookingsLoadError.value != null ||
              travelProvider.loadError.value != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  [
                    provider.bookingsLoadError.value,
                    travelProvider.loadError.value,
                  ].whereType<String>().join('\n'),
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                _TripTabPill(
                  label: 'Upcoming',
                  selected: _selected == _TripTab.upcoming,
                  onTap: () => setState(() => _selected = _TripTab.upcoming),
                ),
                const SizedBox(width: AppSpacing.xs),
                _TripTabPill(
                  label: 'Completed',
                  selected: _selected == _TripTab.completed,
                  onTap: () => setState(() => _selected = _TripTab.completed),
                ),
                const SizedBox(width: AppSpacing.xs),
                _TripTabPill(
                  label: 'Cancelled',
                  selected: _selected == _TripTab.cancelled,
                  onTap: () => setState(() => _selected = _TripTab.cancelled),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              children: [
                if (!hasTrips)
                  _emptyFor(_selected)
                else ...[
                  ...travelTrips.map(
                    (booking) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _TravelTripCard(
                        booking: booking,
                        tab: _selected,
                        onViewTicket: () => _showTravelTicket(booking),
                        onCancel:
                            _selected == _TripTab.upcoming &&
                                booking.status == TravelBookingStatus.confirmed
                            ? () => _confirmCancelTravel(booking)
                            : null,
                      ),
                    ),
                  ),
                  ...trips.map(
                    (booking) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _BookingCard(
                        booking: booking,
                        tab: _selected,
                        onManage: () => _openManageSheet(booking),
                        onViewTicket: () => _showFlightTicket(booking),
                        onCancel:
                            _selected == _TripTab.upcoming &&
                                booking.status ==
                                    BookingLifecycleStatus.confirmed
                            ? () => _confirmCancel(booking)
                            : null,
                      ),
                    ),
                  ),
                ],
                if (_selected == _TripTab.upcoming &&
                    _selectedCategory == _BookingCategory.all) ...[
                  if (!hasTrips) const SizedBox(height: AppSpacing.md),
                  _HolidayCard(onExplore: widget.onExplore),
                  const SizedBox(height: AppSpacing.md),
                  _ImportPnrCard(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    });
  }

  Future<void> _showTravelTicket(TravelBookingDraft booking) {
    final canCancel =
        booking.status == TravelBookingStatus.confirmed &&
        _selected == _TripTab.upcoming;
    return showDialog<void>(
      context: context,
      builder: (_) => BookingTicketDialog(
        ticket: BookingTicket.fromTravel(booking),
        onCancel: canCancel ? () => _confirmCancelTravel(booking) : null,
      ),
    );
  }

  Future<void> _showFlightTicket(FlightBookingRecord booking) {
    final canCancel =
        booking.status == BookingLifecycleStatus.confirmed &&
        _selected == _TripTab.upcoming;
    return showDialog<void>(
      context: context,
      builder: (_) => BookingTicketDialog(
        ticket: BookingTicket.fromFlight(booking),
        onCancel: canCancel ? () => _confirmCancel(booking) : null,
      ),
    );
  }

  Widget _emptyFor(_TripTab tab) {
    switch (tab) {
      case _TripTab.upcoming:
        return PressLiftCard(
          onTap: widget.onExplore,
          borderRadius: AppRadius.xlBorder,
          child: SizedBox(
            height: 174,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const SmoothAssetImage(
                  assetPath: AppConstants.onboardingHero2,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.zero,
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      'NO UPCOMING TRIPS · TAP TO EXPLORE',
                      style: AppTypography.label.copyWith(
                        color: AppColors.inkNavy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case _TripTab.completed:
        return const TravelEmptyState(
          icon: Icons.history_rounded,
          title: 'Your completed trips will be here',
          message: 'Once you complete a journey, your boarding passes and receipts live here.',
        );
      case _TripTab.cancelled:
        return const TravelEmptyState(
          icon: Icons.cancel_outlined,
          title: 'No cancelled bookings',
          message: 'Any cancelled trips and instant refund statuses will appear here.',
        );
    }
  }

  // ── Manage bottom sheet ───────────────────────────────────────────────────
  Future<void> _openManageSheet(FlightBookingRecord booking) async {
    final provider = _flightController;
    final canEdit =
        booking.status == BookingLifecycleStatus.confirmed &&
        _selected == _TripTab.upcoming;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking ${booking.bookingId}',
                style: AppTypography.cardHeading.copyWith(
                  color: AppColors.inkNavy,
                ),
              ),
              Text(
                'PNR ${booking.pnr}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _SheetAction(
                icon: Icons.confirmation_number_outlined,
                label: 'View e-ticket',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showFlightTicket(booking);
                },
              ),
              if (canEdit) ...[
                _SheetAction(
                  icon: Icons.edit_calendar_outlined,
                  label: 'Change travel date',
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final today = DateUtils.dateOnly(DateTime.now());
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          _parseTravelDate(booking.travelDate) ?? today,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      await provider.modifyBookingDate(
                        booking.bookingId,
                        picked,
                      );
                    }
                  },
                ),
                _SheetAction(
                  icon: Icons.cancel_outlined,
                  label: 'Cancel booking',
                  color: AppColors.error,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _confirmCancel(booking);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmCancel(FlightBookingRecord booking) async {
    final provider = _flightController;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          'Booking ${booking.bookingId} will be cancelled. '
          'This fare may be non-refundable.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await provider.cancelBooking(booking.bookingId);
      } on Object catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not cancel booking: $error')),
        );
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking ${booking.bookingId} cancelled')),
      );
    }
  }

  Future<void> _confirmCancelTravel(TravelBookingDraft booking) async {
    final provider = _travelController;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          'Booking ${booking.bookingId} will be marked cancelled in this app. '
          'Any refund must be confirmed with the travel provider.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await provider.cancelBooking(booking.bookingId);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not cancel booking: $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking ${booking.bookingId} cancelled')),
    );
  }
}

// ── Booking card ────────────────────────────────────────────────────────────
class _BookingStatusBadge extends StatelessWidget {
  const _BookingStatusBadge({required this.label, required this.isCancelled});

  final String label;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    final foreground = isCancelled ? AppColors.error : AppColors.success;
    final background = isCancelled
        ? AppColors.errorTint
        : AppColors.successTint;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(
          color: foreground,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _TravelTripCard extends StatelessWidget {
  const _TravelTripCard({
    required this.booking,
    required this.tab,
    required this.onViewTicket,
    this.onCancel,
  });

  final TravelBookingDraft booking;
  final _TripTab tab;
  final VoidCallback onViewTicket;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    String? bookingDate;
    for (final line in booking.summaryLines) {
      if (line.label == 'Stay dates' || line.label == 'Journey date') {
        bookingDate = line.value;
        break;
      }
    }
    final (label, icon) = switch (booking.kind) {
      TravelBookingKind.hotel => ('HOTEL STAY', Icons.apartment_rounded),
      TravelBookingKind.bus => ('BUS TICKET', Icons.directions_bus_rounded),
      TravelBookingKind.train => ('TRAIN TICKET', Icons.train_rounded),
      TravelBookingKind.flight => ('FLIGHT', Icons.flight_rounded),
      TravelBookingKind.tour => ('TOUR PACKAGE', Icons.explore_rounded),
    };
    final isCancelled = booking.status == TravelBookingStatus.cancelled;
    final statusLabel = isCancelled
        ? 'CANCELLED'
        : tab == _TripTab.completed
        ? 'COMPLETED'
        : 'CONFIRMED';
    final cancelButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: AppColors.error,
      side: BorderSide(color: AppColors.error),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
    );

    return PressLiftCard(
      borderRadius: AppRadius.xlBorder,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              gradient: AppGradients.festivalBanner,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'ID ${booking.bookingId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      _BookingStatusBadge(
                        label: statusLabel,
                        isCancelled: isCancelled,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: SmoothAssetImage(
                    assetPath: booking.imageAsset,
                    semanticLabel: booking.title,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardHeading,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                      if (bookingDate != null)
                        Text(
                          bookingDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatHotelPrice(booking.totalAmount),
                      style: AppTypography.price,
                    ),
                    Text('TOTAL PAID', style: AppTypography.label),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                if (onCancel != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onCancel,
                      style: cancelButtonStyle,
                      icon: Icon(Icons.cancel_outlined, size: 18),
                      label: Text(
                        'Cancel booking',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (onCancel != null) const SizedBox(width: AppSpacing.sm),
                if (tab == _TripTab.completed)
                  IconButton(
                    tooltip: 'Review this trip',
                    onPressed: () =>
                        Navigator.of(context)
                            .pushNamed(AppRoutes.accountReviews),
                    icon: const Icon(Icons.rate_review_outlined),
                    color: AppColors.skyPrimary,
                  ),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onViewTicket,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.skyPrimary,
                      foregroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.largeBorder,
                      ),
                      textStyle: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: Icon(Icons.confirmation_number_outlined, size: 18),
                    label: Text(
                      'View E-Ticket',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.tab,
    required this.onManage,
    required this.onViewTicket,
    this.onCancel,
  });

  final FlightBookingRecord booking;
  final _TripTab tab;
  final VoidCallback onManage;
  final VoidCallback onViewTicket;
  final VoidCallback? onCancel;

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final f = booking.flight;
    final paxCount = booking.travellers.length;
    final isCancelled = booking.status == BookingLifecycleStatus.cancelled;

    final badgeText = switch (tab) {
      _TripTab.upcoming => 'CONFIRMED',
      _TripTab.completed => 'COMPLETED',
      _TripTab.cancelled => 'CANCELLED',
    };
    return PressLiftCard(
      onTap: onManage,
      borderRadius: AppRadius.xlBorder,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              gradient: AppGradients.festivalBanner,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Icon(Icons.flight_rounded, color: Colors.white, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'FLIGHT BOARDING PASS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                SizedBox(
                  width: 90,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'PNR ${booking.pnr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      _BookingStatusBadge(
                        label: badgeText,
                        isCancelled: isCancelled,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.skyPrimary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Icon(
                    Icons.flight_takeoff_rounded,
                    color: isCancelled
                        ? AppColors.textMuted
                        : AppColors.deepOcean,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${f.originCode} → ${f.destinationCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heading3,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${f.airline} · ${f.flightNumber} · ${f.departureTime}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        '${booking.travelDate} · $paxCount traveller${paxCount > 1 ? 's' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              children: [
                Divider(height: 1, color: AppColors.borderSubtle),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TOTAL PAID', style: AppTypography.label),
                        Text(
                          _fmt(booking.fareBreakdown.total),
                          style: AppTypography.price,
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (tab == _TripTab.completed)
                      IconButton(
                        tooltip: 'Review this flight',
                        onPressed: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountReviews),
                        icon: const Icon(Icons.rate_review_outlined),
                        color: AppColors.skyPrimary,
                      ),
                    FilledButton.icon(
                      onPressed: onViewTicket,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.skyPrimary,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.largeBorder,
                        ),
                        textStyle: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: Icon(Icons.confirmation_number_outlined, size: 17),
                      label: const Text('View E-Ticket'),
                    ),
                  ],
                ),
                if (onCancel != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Cancel booking'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sheet action row ────────────────────────────────────────────────────────
class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.inkNavy;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: c, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(label, style: AppTypography.cardHeading.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}

// ── Holiday add-on card ─────────────────────────────────────────────────────
class _HolidayCard extends StatelessWidget {
  const _HolidayCard({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return PressLiftCard(
      onTap: onExplore,
      borderRadius: AppRadius.xlBorder,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Make it a whole holiday.', style: AppTypography.sectionHeading),
          const SizedBox(height: AppSpacing.sm),
          const _HolidayAddonRow(
            icon: Icons.bed_outlined,
            title: 'Find your perfect stay',
            subtitle: 'Boutique stays from ₹4,800 / night',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _HolidayAddonRow(
            icon: Icons.directions_car_outlined,
            title: 'Airport to beach, sorted',
            subtitle: 'Pre-book an airport transfer',
          ),
        ],
      ),
    );
  }
}

class _ImportPnrCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PressLiftCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter PNR to import booking')),
        );
      },
      color: AppColors.figmaSkyTint,
      borderRadius: AppRadius.xlBorder,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(
            Icons.add_circle_outline_rounded,
            color: AppColors.skyPrimary,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All your bookings in one place',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Booked elsewhere? Add a trip with your PNR.',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TripTabPill extends StatelessWidget {
  const _TripTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.figmaPillSelected : AppColors.surface,
            borderRadius: AppRadius.pillBorder,
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.inkNavy,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingCategoryPill extends StatelessWidget {
  const _BookingCategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 7),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.skyAction : null,
            color: selected ? null : AppColors.surface,
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.borderSubtle,
            ),
            borderRadius: AppRadius.pillBorder,
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: selected ? AppColors.surface : AppColors.inkNavy,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _HolidayAddonRow extends StatelessWidget {
  const _HolidayAddonRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.skyPrimary, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(subtitle, style: AppTypography.caption),
            ],
          ),
        ),
        Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.inkNavy),
      ],
    );
  }
}
