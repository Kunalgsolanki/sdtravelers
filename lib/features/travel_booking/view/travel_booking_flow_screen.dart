import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../models/hotel_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/addons_section.dart';
import '../../../widgets/booking/coupon_section.dart';
import '../../../widgets/booking/flight_timeline.dart';
import '../../../widgets/booking/travel_booking_components.dart';
import '../../../widgets/booking/traveller_form_card.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../../widgets/travel_components.dart';
import '../../flights/controller/flight_booking_controller.dart';
import '../../flights/models/flight_models.dart';
import '../controller/travel_booking_controller.dart';
import '../models/travel_booking_models.dart';

enum TravelBookingStage {
  selection,
  travellerDetails,
  review,
  payment,
  processing,
  paymentPending,
  confirmation,
}

class TravelBookingFlowScreen extends StatefulWidget {
  const TravelBookingFlowScreen({super.key, required this.stage});

  final TravelBookingStage stage;

  @override
  State<TravelBookingFlowScreen> createState() =>
      _TravelBookingFlowScreenState();
}

class _TravelBookingFlowScreenState extends State<TravelBookingFlowScreen> {
  String? _processingError;
  bool _paymentStarted = false;

  @override
  void initState() {
    super.initState();
    if (widget.stage == TravelBookingStage.processing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _processPayment());
    }
  }

  String get _title => switch (widget.stage) {
    TravelBookingStage.selection => 'Selection & Details',
    TravelBookingStage.travellerDetails => 'Traveller / Guest Details',
    TravelBookingStage.review => 'Review Booking',
    TravelBookingStage.payment => 'Secure Payment',
    TravelBookingStage.processing => 'Processing Payment',
    TravelBookingStage.paymentPending => 'Payment pending',
    TravelBookingStage.confirmation => 'Booking Confirmed',
  };

  int get _progressStep => switch (widget.stage) {
    TravelBookingStage.selection => 0,
    TravelBookingStage.travellerDetails => 1,
    TravelBookingStage.review => 2,
    TravelBookingStage.payment ||
    TravelBookingStage.processing ||
    TravelBookingStage.paymentPending => 3,
    TravelBookingStage.confirmation => 4,
  };

  String? get _nextRoute => switch (widget.stage) {
    TravelBookingStage.selection => AppRoutes.bookingTravellerDetails,
    TravelBookingStage.travellerDetails => AppRoutes.bookingReview,
    TravelBookingStage.review => AppRoutes.bookingPayment,
    TravelBookingStage.payment => AppRoutes.bookingProcessing,
    TravelBookingStage.processing ||
    TravelBookingStage.paymentPending ||
    TravelBookingStage.confirmation => null,
  };

  String get _buttonLabel => switch (widget.stage) {
    TravelBookingStage.selection => 'Continue to traveller details',
    TravelBookingStage.travellerDetails => 'Review booking',
    TravelBookingStage.review => 'Continue to payment',
    TravelBookingStage.payment => 'Pay securely',
    TravelBookingStage.processing => 'Processing',
    TravelBookingStage.paymentPending => 'Back to home',
    TravelBookingStage.confirmation => 'Back to home',
  };

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    if (!Get.isRegistered<FlightBookingController>()) {
      FlightBookingBinding().dependencies();
    }
    final bookingProvider = Get.find<TravelBookingController>();
    final flightController = Get.find<FlightBookingController>();

    return Obx(() {
      final draft = bookingProvider.activeBooking.value;
      if (draft == null) {
        return Scaffold(
          drawer: const AppSidebarDrawer(),
          backgroundColor: AppColors.background,
          appBar: AppBar(title: Text(_title)),
          body: const Center(child: Text('No booking is in progress.')),
        );
      }

      final body = switch (widget.stage) {
        TravelBookingStage.selection => _SelectionDetailsView(draft: draft),
        TravelBookingStage.travellerDetails => _TravellerDetailsView(
          draft: draft,
        ),
        TravelBookingStage.review => _BookingReviewView(draft: draft),
        TravelBookingStage.payment => _PaymentView(draft: draft),
        TravelBookingStage.processing => _ProcessingView(
          error: _processingError,
          onRetry: _processPayment,
        ),
        TravelBookingStage.paymentPending => const _TourPaymentPendingView(),
        TravelBookingStage.confirmation => _ConfirmationView(draft: draft),
      };

      final enabled = _isContinueEnabled(
        draft,
        bookingProvider,
        flightController,
      );
      final isBus = draft.kind == TravelBookingKind.bus;

      return Scaffold(
        drawer:
            widget.stage == TravelBookingStage.processing ||
                widget.stage == TravelBookingStage.paymentPending ||
                isBus
            ? null
            : const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                FigmaDarkHeader(
                  kicker: 'TRAVEL BOOKING',
                  title:
                      isBus &&
                          widget.stage == TravelBookingStage.travellerDetails
                      ? 'Review & pay'
                      : _title,
                  onBack:
                      widget.stage == TravelBookingStage.confirmation ||
                          widget.stage == TravelBookingStage.processing ||
                          widget.stage == TravelBookingStage.paymentPending
                      ? null
                      : () => Navigator.of(context).maybePop(),
                ),
                if (!isBus) TravelBookingProgress(currentStep: _progressStep),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [body],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _bottomButton(context, draft, enabled),
      );
    });
  }

  bool _isContinueEnabled(
    TravelBookingDraft draft,
    TravelBookingController bookingProvider,
    FlightBookingController flight,
  ) {
    switch (widget.stage) {
      case TravelBookingStage.selection:
        return true;
      case TravelBookingStage.travellerDetails:
        if (draft.kind == TravelBookingKind.bus) {
          return bookingProvider.travellerNames.every(
                (name) => name.trim().length >= 2,
              ) &&
              bookingProvider.contactPhone.value
                      .replaceAll(RegExp(r'\D'), '')
                      .length >=
                  10 &&
              bookingProvider.termsAccepted.value;
        }
        if (draft.kind == TravelBookingKind.flight) {
          return flight.areTravellersValid &&
              flight.contactDetails.value.isValid;
        }
        return bookingProvider.travellerNames.every(
              (name) => name.trim().length >= 2,
            ) &&
            bookingProvider.contactName.value.trim().length >= 2 &&
            bookingProvider.contactEmail.value.contains('@') &&
            bookingProvider.contactPhone.value
                    .replaceAll(RegExp(r'\D'), '')
                    .length >=
                10;
      case TravelBookingStage.review:
        return draft.kind == TravelBookingKind.flight
            ? flight.canProceedToPayment
            : bookingProvider.termsAccepted.value;
      case TravelBookingStage.payment:
        return true;
      case TravelBookingStage.processing:
        return false;
      case TravelBookingStage.confirmation:
        return true;
      case TravelBookingStage.paymentPending:
        return true;
    }
  }

  Widget? _bottomButton(
    BuildContext context,
    TravelBookingDraft draft,
    bool enabled,
  ) {
    if (widget.stage == TravelBookingStage.processing) return null;
    if (draft.kind == TravelBookingKind.bus &&
        widget.stage == TravelBookingStage.travellerDetails) {
      return Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'TOTAL TO PAY',
                      style: AppTypography.caption.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '₹${draft.totalAmount}',
                      style: AppTypography.price.copyWith(fontSize: 21),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                width: 190,
                child: FilledButton(
                  onPressed: enabled ? () => _continue(context, draft) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.deepTurquoise,
                    foregroundColor: AppColors.surface,
                  ),
                  child: const Text('Continue to payment'),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: FilledButton(
            onPressed: enabled ? () => _continue(context, draft) : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepTurquoise,
              foregroundColor: AppColors.surface,
            ),
            child: Text(
              draft.kind == TravelBookingKind.bus &&
                      widget.stage == TravelBookingStage.travellerDetails
                  ? 'Continue to payment'
                  : _buttonLabel,
            ),
          ),
        ),
      ),
    );
  }

  void _continue(BuildContext context, TravelBookingDraft draft) {
    final bookingProvider = Get.find<TravelBookingController>();
    final flightController = Get.find<FlightBookingController>();
    if (widget.stage == TravelBookingStage.payment &&
        draft.kind == TravelBookingKind.tour) {
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.bookingPaymentPending);
      return;
    }
    if (widget.stage == TravelBookingStage.selection &&
        draft.kind == TravelBookingKind.flight) {
      bookingProvider.updateActiveBooking(
        draft.copyWith(totalAmount: flightController.totalAmount),
      );
    } else if (widget.stage == TravelBookingStage.travellerDetails) {
      if (draft.kind == TravelBookingKind.flight) {
        final firstTraveller = flightController.travellers.first;
        bookingProvider.updateContact(
          name: firstTraveller.fullName,
          email: flightController.contactDetails.value.email,
          phone: flightController.contactDetails.value.mobileNumber,
        );
        bookingProvider.updateActiveBooking(
          draft.copyWith(
            travellerNames:
                flightController.travellers.map((t) => t.fullName).toList(),
          ),
        );
      } else {
        final names = List<String>.from(bookingProvider.travellerNames);
        bookingProvider.updateActiveBooking(
          draft.copyWith(
            travellerNames: names,
            contactName: draft.kind == TravelBookingKind.bus && names.isNotEmpty
                ? names.first
                : bookingProvider.contactName.value,
            contactEmail: bookingProvider.contactEmail.value,
            contactPhone: bookingProvider.contactPhone.value,
          ),
        );
        if (draft.kind == TravelBookingKind.bus) {
          Navigator.of(context).pushNamed(AppRoutes.bookingPayment);
          return;
        }
      }
    } else if (widget.stage == TravelBookingStage.review &&
        draft.kind == TravelBookingKind.flight) {
      flightController.enterPaymentStep();
    } else if (widget.stage == TravelBookingStage.payment) {
      if (draft.kind == TravelBookingKind.flight) {
        final type = PaymentMethodType.values.firstWhere(
          (method) => method.label == bookingProvider.paymentMethod.value,
          orElse: () => PaymentMethodType.upi,
        );
        flightController.setPaymentMethod(type);
        flightController.enterPaymentStep();
      }
    } else if (widget.stage == TravelBookingStage.confirmation) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      return;
    } else if (widget.stage == TravelBookingStage.paymentPending) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      return;
    }

    final route = _nextRoute;
    if (route != null) Navigator.of(context).pushNamed(route);
  }

  Future<void> _processPayment() async {
    if (_paymentStarted || !mounted) return;
    _paymentStarted = true;
    final travelBookingProvider = Get.find<TravelBookingController>();
    final draft = travelBookingProvider.activeBooking.value;
    if (draft == null) return;

    try {
      if (draft.kind == TravelBookingKind.flight) {
        final flightProvider = Get.find<FlightBookingController>();
        final success = await flightProvider.completePayment();
        if (!success) {
          throw StateError(
            flightProvider.lastError.value ??
                'Payment could not be completed.',
          );
        }
        final bookingId = flightProvider.bookingId.value;
        if (bookingId == null) {
          throw StateError('The flight booking confirmation was not created.');
        }
        travelBookingProvider.completeExternalPayment(
          bookingId: bookingId,
          method: flightProvider.paymentMethod.value.label,
        );
      } else {
        if (draft.kind == TravelBookingKind.tour) {
          Navigator.of(context)
              .pushReplacementNamed(AppRoutes.bookingPaymentPending);
          return;
        }
        await travelBookingProvider.processPayment();
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.bookingConfirmation);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _processingError = error.toString().replaceFirst('Bad state: ', '');
        _paymentStarted = false;
      });
    }
  }
}

class _SelectionDetailsView extends StatelessWidget {
  const _SelectionDetailsView({required this.draft});

  final TravelBookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final flightProvider = draft.kind == TravelBookingKind.flight
        ? Get.find<FlightBookingController>()
        : null;

    Widget buildContent() {
      final flight = flightProvider?.selectedFlight.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TravelBookingCard(
            title: draft.kind.label,
            icon: _iconFor(draft.kind),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (draft.imageAsset.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: double.infinity,
                      height: 175,
                      child: SmoothAssetImage(
                        assetPath: draft.imageAsset,
                        semanticLabel: draft.title,
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(draft.title, style: AppTypography.sectionHeading),
                const SizedBox(height: 3),
                Text(draft.subtitle, style: AppTypography.bodySmall),
                if (flight != null && flightProvider != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  FlightTimeline(
                    flight: BookedFlightSnapshot.fromOffer(
                      flight,
                      originCity: flightProvider.originCity.value,
                      destinationCity: flightProvider.destinationCity.value,
                      cabinClass:
                          flightProvider.criteria.value?.cabinClass.label ??
                              'Economy',
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                ...draft.summaryLines.map(
                  (line) => _SummaryLine(label: line.label, value: line.value),
                ),
                ...draft.bookingDetails.entries.map(
                  (detail) =>
                      _SummaryLine(label: detail.key, value: detail.value),
                ),
              ],
            ),
          ),
          if (draft.kind == TravelBookingKind.tour) ...[
            const SizedBox(height: AppSpacing.sm),
            const _TourSelectionControls(),
          ],
          if (flightProvider != null && flight != null) ...[
            const SizedBox(height: AppSpacing.sm),
            TravelBookingCard(
              title: 'Choose your fare',
              icon: Icons.airline_seat_recline_normal_rounded,
              child: RadioGroup<FareTier>(
                groupValue: flightProvider.selectedFare.value,
                onChanged: (tier) {
                  if (tier != null) flightProvider.selectFareTier(tier);
                },
                child: Column(
                  children: FareTier.values.map((tier) {
                    return RadioListTile<FareTier>(
                      contentPadding: EdgeInsets.zero,
                      value: tier,
                      title: Text(tier.title),
                      subtitle: Text(tier.summary),
                      secondary: Text(
                        'Rs ${flight.price + tier.extraPerPax}',
                      ),
                      activeColor: AppColors.deepTurquoise,
                      dense: true,
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const AddonsSection(),
            const SizedBox(height: AppSpacing.sm),
            const CouponSection(),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Current total: ${formatHotelPrice(flightProvider.totalAmount)}',
              style: AppTypography.cardHeading,
              textAlign: TextAlign.end,
            ),
          ],
        ],
      );
    }

    if (flightProvider != null) {
      return Obx(buildContent);
    }
    return buildContent();
  }
}

class _TourSelectionControls extends StatelessWidget {
  const _TourSelectionControls();

  @override
  Widget build(BuildContext context) {
    final provider = Get.find<TravelBookingController>();
    return Obx(() {
      final draft = provider.activeBooking.value;
      if (draft == null || draft.kind != TravelBookingKind.tour) {
        return const SizedBox.shrink();
      }
      final adults = int.tryParse(draft.bookingDetails['Adults'] ?? '') ?? 1;
      final children =
          int.tryParse(draft.bookingDetails['Children'] ?? '') ?? 0;
      return TravelBookingCard(
        title: 'Plan your trip',
        icon: Icons.event_available_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded),
                title: const Text('Start date'),
                subtitle: Text(
                  DateFormat('EEE, d MMM yyyy').format(draft.travelDate),
                ),
                trailing: const Icon(Icons.edit_calendar_rounded),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                        draft.travelDate.isBefore(
                          DateUtils.dateOnly(DateTime.now()),
                        )
                        ? DateUtils.dateOnly(DateTime.now())
                        : draft.travelDate,
                    firstDate: DateUtils.dateOnly(DateTime.now()),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (picked != null) provider.updateTourDate(picked);
                },
              ),
            ),
            const Divider(height: 1),
            _TourPartyCounter(
              label: 'Adults',
              subtitle: 'Ages 12 or above',
              count: adults,
              minimum: 1,
              canIncrease: adults + children < 9,
              onChanged: (value) =>
                  provider.updateTourParty(adults: value, children: children),
            ),
            _TourPartyCounter(
              label: 'Children',
              subtitle: 'Ages 2–11',
              count: children,
              minimum: 0,
              canIncrease: adults + children < 9,
              onChanged: (value) =>
                  provider.updateTourParty(adults: adults, children: value),
            ),
            Text(
              'Tour price is shown per traveller. Children are currently charged at the same package rate.',
              style: AppTypography.caption,
            ),
          ],
        ),
      );
    });
  }
}

class _TourPartyCounter extends StatelessWidget {
  const _TourPartyCounter({
    required this.label,
    required this.subtitle,
    required this.count,
    required this.minimum,
    required this.canIncrease,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final int count;
  final int minimum;
  final bool canIncrease;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.cardHeading),
            Text(subtitle, style: AppTypography.caption),
          ],
        ),
      ),
      IconButton(
        onPressed: count > minimum ? () => onChanged(count - 1) : null,
        icon: const Icon(Icons.remove_circle_outline_rounded),
      ),
      Text('$count', style: AppTypography.cardHeading),
      IconButton(
        onPressed: canIncrease ? () => onChanged(count + 1) : null,
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
    ],
  );
}

class _TravellerDetailsView extends StatelessWidget {
  const _TravellerDetailsView({required this.draft});

  final TravelBookingDraft draft;

  @override
  Widget build(BuildContext context) {
    if (draft.kind == TravelBookingKind.flight) {
      return const _FlightTravellerForm();
    }
    if (draft.kind == TravelBookingKind.bus) {
      return _BusReviewAndPassengerView(draft: draft);
    }
    return _GuestTravellerForm(draft: draft);
  }
}

class _BusReviewAndPassengerView extends StatefulWidget {
  const _BusReviewAndPassengerView({required this.draft});

  final TravelBookingDraft draft;

  @override
  State<_BusReviewAndPassengerView> createState() =>
      _BusReviewAndPassengerViewState();
}

class _BusReviewAndPassengerViewState
    extends State<_BusReviewAndPassengerView> {
  late final List<TextEditingController> _names;
  late final TextEditingController _phone;
  final _promo = TextEditingController(text: 'SDBUS15');
  final _passengerNameFocus = FocusNode();
  bool _couponApplied = false;

  @override
  void initState() {
    super.initState();
    final provider = Get.find<TravelBookingController>();
    _names = provider.travellerNames
        .map((name) => TextEditingController(text: name))
        .toList();
    _phone = TextEditingController(text: provider.contactPhone.value);
  }

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    _phone.dispose();
    _promo.dispose();
    _passengerNameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Get.find<TravelBookingController>();
    return Obx(() {
      final draft = provider.activeBooking.value ?? widget.draft;
      final passengers = provider.travellerNames;
      final seats =
          draft.bookingDetails['Seat'] ?? draft.bookingDetails['Seats'] ?? '';
      final departure = draft.bookingDetails['Departure'] ?? '';
      final arrival = draft.bookingDetails['Arrival'] ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.largeBorder,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(draft.title, style: AppTypography.cardHeading),
              const SizedBox(height: 3),
              Text(
                draft.bookingDetails['Bus type'] ?? '',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 5),
              Text(
                '$seats · ${draft.travellerCount} '
                '${draft.travellerCount == 1 ? 'passenger' : 'passengers'}',
                style: TextStyle(
                  color: AppColors.deepTurquoise,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Boarding & dropping', style: AppTypography.cardHeading),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.largeBorder,
          ),
          child: Column(
            children: [
              _BusStopRow(
                color: AppColors.success,
                time: departure,
                city: draft.subtitle.split(' to ').first,
                location: draft.bookingDetails['Boarding point'] ?? '',
              ),
              const SizedBox(height: AppSpacing.md),
              _BusStopRow(
                color: AppColors.deepTurquoise,
                time: arrival,
                city: draft.subtitle.split(' to ').last,
                location: draft.bookingDetails['Dropping point'] ?? '',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                'Passenger details',
                style: AppTypography.cardHeading,
              ),
            ),
            TextButton(
              onPressed: () => _passengerNameFocus.requestFocus(),
              child: const Text('Edit'),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.largeBorder,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._names.indexed.map((entry) {
                final (index, controller) = entry;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == _names.length - 1 ? 0 : AppSpacing.sm,
                  ),
                  child: _TextInput(
                    controller: controller,
                    label: 'Passenger ${index + 1} full name',
                    focusNode: index == 0 ? _passengerNameFocus : null,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) =>
                        provider.updateTravellerName(index, value),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.largeBorder,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Text(
                '+91',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) => provider.updateContact(
                    name: passengers.isEmpty ? '' : passengers.first,
                    phone: value,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp number',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F4FC),
            borderRadius: AppRadius.largeBorder,
          ),
          child: Row(
            children: [
              Icon(
                Icons.local_offer_outlined,
                color: AppColors.deepTurquoise,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _promo,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Promo coupon',
                  ),
                ),
              ),
              TextButton(
                onPressed: _couponApplied ? null : _applyPromo,
                child: Text(_couponApplied ? 'Applied' : 'Apply'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.largeBorder,
          ),
          child: Column(
            children: [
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
                          color: line.label.startsWith('Discount')
                              ? AppColors.success
                              : AppColors.darkNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total amount',
                      style: AppTypography.cardHeading,
                    ),
                  ),
                  Text(
                    '₹${draft.totalAmount}',
                    style: AppTypography.cardHeading,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Your e-ticket & live tracking link arrive on WhatsApp.',
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.sm),
        Obx(
          () => Material(
            color: AppColors.background,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: provider.termsAccepted.value,
              onChanged: (value) =>
                  provider.setTermsAccepted(value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'I agree to the booking terms and cancellation policy.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ),
      ],
    );
    });
  }

  void _applyPromo() {
    if (_promo.text.trim().toUpperCase() != 'SDBUS15') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid bus promo code.')),
      );
      return;
    }
    if (!widget.draft.title.toLowerCase().contains('royal')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This promo is valid on Royal Coaches only.'),
        ),
      );
      return;
    }
    final provider = Get.find<TravelBookingController>();
    final draft = provider.activeBooking.value;
    if (draft == null) return;
    final discount = (draft.totalAmount * 0.15).round();
    provider.updateActiveBooking(
      draft.copyWith(
        totalAmount: draft.totalAmount - discount,
        summaryLines: [
          ...draft.summaryLines,
          BookingSummaryLine(label: 'Discount (SDBUS15)', value: '−₹$discount'),
        ],
      ),
    );
    setState(() => _couponApplied = true);
  }
}

class _BusStopRow extends StatelessWidget {
  const _BusStopRow({
    required this.color,
    required this.time,
    required this.city,
    required this.location,
  });

  final Color color;
  final String time;
  final String city;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, size: 9, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$time · $city',
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(location, style: AppTypography.caption),
            ],
          ),
        ),
        Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
      ],
    );
  }
}

class _FlightTravellerForm extends StatefulWidget {
  const _FlightTravellerForm();

  @override
  State<_FlightTravellerForm> createState() => _FlightTravellerFormState();
}

class _FlightTravellerFormState extends State<_FlightTravellerForm> {
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _state;
  late final TextEditingController _gst;

  @override
  void initState() {
    super.initState();
    final contact = Get.find<FlightBookingController>().contactDetails.value;
    _phone = TextEditingController(text: contact.mobileNumber);
    _email = TextEditingController(text: contact.email);
    _state = TextEditingController(text: contact.state);
    _gst = TextEditingController(text: contact.gstNumber);
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _state.dispose();
    _gst.dispose();
    super.dispose();
  }

  void _updateContact() {
    final provider = Get.find<FlightBookingController>();
    provider.updateContactDetails(
      provider.contactDetails.value.copyWith(
        mobileNumber: _phone.text.trim(),
        email: _email.text.trim(),
        state: _state.text.trim(),
        gstNumber: _gst.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Get.find<FlightBookingController>();
    return Obx(() => Column(
      children: [
        TravelBookingCard(
          title: 'Traveller information',
          icon: Icons.people_alt_outlined,
          child: Column(
            children: provider.travellers.indexed.map((entry) {
              final (index, traveller) = entry;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TravellerFormCard(
                  index: index,
                  details: traveller,
                  isInternational: provider.isInternational,
                  onChanged: (updated) =>
                      provider.updateTraveller(index, updated),
                  onRemove: index > 0
                      ? () => provider.removeTraveller(index)
                      : null,
                ),
              );
            }).toList(),
          ),
        ),
        if (provider.travellers.length < 9)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: provider.addTraveller,
              icon: Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Add traveller'),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        TravelBookingCard(
          title: 'Booking contact',
          icon: Icons.contact_mail_outlined,
          child: Column(
            children: [
              _TextInput(
                controller: _phone,
                label: 'Mobile number',
                keyboardType: TextInputType.phone,
                onChanged: (_) => _updateContact(),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TextInput(
                controller: _email,
                label: 'Email address',
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => _updateContact(),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TextInput(
                controller: _state,
                label: 'State',
                onChanged: (_) => _updateContact(),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TextInput(
                controller: _gst,
                label: 'GST number (optional)',
                onChanged: (_) => _updateContact(),
              ),
            ],
          ),
        ),
      ],
    ));
  }
}

class _GuestTravellerForm extends StatefulWidget {
  const _GuestTravellerForm({required this.draft});

  final TravelBookingDraft draft;

  @override
  State<_GuestTravellerForm> createState() => _GuestTravellerFormState();
}

class _GuestTravellerFormState extends State<_GuestTravellerForm> {
  final _contactName = TextEditingController();
  final _contactEmail = TextEditingController();
  final _contactPhone = TextEditingController();
  List<TextEditingController> _names = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final provider = Get.find<TravelBookingController>();
    _contactName.text = provider.contactName.value;
    _contactEmail.text = provider.contactEmail.value;
    _contactPhone.text = provider.contactPhone.value;
    _names = provider.travellerNames
        .map((name) => TextEditingController(text: name))
        .toList();
    _initialized = true;
  }

  @override
  void dispose() {
    _contactName.dispose();
    _contactEmail.dispose();
    _contactPhone.dispose();
    for (final controller in _names) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateGuest(int index, String value) {
    Get.find<TravelBookingController>().updateTravellerName(index, value);
  }

  void _updateContact() {
    Get.find<TravelBookingController>().updateContact(
      name: _contactName.text.trim(),
      email: _contactEmail.text.trim(),
      phone: _contactPhone.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noun = widget.draft.kind == TravelBookingKind.hotel
        ? 'Guest'
        : 'Traveller';
    return Column(
      children: [
        TravelBookingCard(
          title: '$noun information',
          icon: Icons.people_alt_outlined,
          child: Column(
            children: _names.indexed.map((entry) {
              final (index, controller) = entry;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _TextInput(
                  controller: controller,
                  label: '$noun ${index + 1} full name',
                  onChanged: (value) => _updateGuest(index, value),
                  textCapitalization: TextCapitalization.words,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TravelBookingCard(
          title: 'Booking contact',
          icon: Icons.contact_mail_outlined,
          child: Column(
            children: [
              _TextInput(
                controller: _contactName,
                label: 'Contact name',
                onChanged: (_) => _updateContact(),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpacing.sm),
              _TextInput(
                controller: _contactEmail,
                label: 'Email address',
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => _updateContact(),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TextInput(
                controller: _contactPhone,
                label: 'Mobile number',
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => _updateContact(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingReviewView extends StatelessWidget {
  const _BookingReviewView({required this.draft});

  final TravelBookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final generic = Get.find<TravelBookingController>();
    final flightProvider = draft.kind == TravelBookingKind.flight
        ? Get.find<FlightBookingController>()
        : null;
    return Obx(() {
      final names =
          flightProvider?.travellers
              .map((traveller) => traveller.fullName)
              .toList() ??
          generic.travellerNames.toList();
      final total = flightProvider?.totalAmount ?? draft.totalAmount;

      return Column(
        children: [
          TravelBookingCard(
            title: draft.kind.label,
            icon: _iconFor(draft.kind),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.title, style: AppTypography.sectionHeading),
                Text(draft.subtitle, style: AppTypography.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                ...draft.summaryLines.map(
                  (line) => _SummaryLine(label: line.label, value: line.value),
                ),
                ...draft.bookingDetails.entries.map(
                  (entry) => _SummaryLine(label: entry.key, value: entry.value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TravelBookingCard(
            title:
                '${draft.kind == TravelBookingKind.hotel ? 'Guests' : 'Travellers'} (${names.length})',
            icon: Icons.people_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: names
                  .map(
                    (name) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        name.isEmpty ? 'Name not provided' : name,
                        style: AppTypography.body,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TravelBookingCard(
            title: 'Contact',
            icon: Icons.contact_mail_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  flightProvider?.contactDetails.value.maskedPhone ??
                      generic.contactPhone.value,
                  style: AppTypography.body,
                ),
                Text(
                  flightProvider?.contactDetails.value.maskedEmail ??
                      generic.contactEmail.value,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TravelBookingCard(
            title: 'Fare summary',
            icon: Icons.receipt_long_rounded,
            child: Column(
              children: [
                ...draft.summaryLines.map(
                  (line) => _SummaryLine(label: line.label, value: line.value),
                ),
                Divider(),
                _SummaryLine(
                  label: 'Total payable',
                  value: formatHotelPrice(total),
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: draft.kind == TravelBookingKind.flight
                ? flightProvider!.termsAccepted.value
                : generic.termsAccepted.value,
            onChanged: (accepted) {
              generic.setTermsAccepted(accepted ?? false);
              if (draft.kind == TravelBookingKind.flight) {
                flightProvider!.setTermsAccepted(accepted ?? false);
              }
            },
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'I agree to the booking terms, privacy policy and cancellation policy.',
            ),
          ),
        ],
      );
    });
  }
}

class _PaymentView extends StatelessWidget {
  const _PaymentView({required this.draft});

  final TravelBookingDraft draft;

  static const _methods = [
    'UPI',
    'Credit / Debit Card',
    'Net Banking',
    'Wallets',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Get.find<TravelBookingController>();
    final flight = draft.kind == TravelBookingKind.flight
        ? Get.find<FlightBookingController>()
        : null;
    return Obx(() {
      final total = flight?.totalAmount ?? draft.totalAmount;
      return Column(
        children: [
          TravelBookingCard(
            title: 'Payment method',
            icon: Icons.payment_rounded,
            child: Material(
              color: AppColors.surface,
              child: RadioGroup<String>(
                groupValue: provider.paymentMethod.value,
                onChanged: (method) {
                  if (method != null) provider.selectPaymentMethod(method);
                },
                child: Column(
                  children: _methods.map((method) {
                    return RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: method,
                      title: Text(method),
                      activeColor: AppColors.deepTurquoise,
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        TravelBookingCard(
          title: 'Amount due',
          icon: Icons.receipt_long_rounded,
          child: _SummaryLine(
            label: 'Total payable',
            value: formatHotelPrice(total),
            bold: true,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_rounded, color: AppColors.success, size: 16),
            SizedBox(width: 6),
            Text('Secure checkout · Demo payment flow'),
          ],
        ),
      ],
    );
    });
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView({required this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return TravelBookingCard(
        title: 'Payment could not be completed',
        icon: Icons.error_outline_rounded,
        child: Column(
          children: [
            Text(error!, style: AppTypography.body),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Retry payment'),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Confirming your booking securely...'),
        ],
      ),
    );
  }
}

class _TourPaymentPendingView extends StatelessWidget {
  const _TourPaymentPendingView();

  @override
  Widget build(BuildContext context) => TravelBookingCard(
    title: 'Your tour request is ready',
    icon: Icons.hourglass_top_rounded,
    child: Column(
      children: [
        const Icon(
          Icons.pending_actions_rounded,
          size: 56,
          color: AppColors.deepTurquoise,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Payment has not been taken',
          style: AppTypography.sectionHeading,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Tour checkout is not connected to a payment provider yet. Your request is not confirmed. You can return home and contact our travel team to complete it.',
          style: AppTypography.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _ConfirmationView extends StatelessWidget {
  const _ConfirmationView({required this.draft});

  final TravelBookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final flightController = draft.kind == TravelBookingKind.flight
        ? Get.find<FlightBookingController>()
        : null;
    Widget buildContent() {
      final flight = flightController?.activeBooking.value;
      final bookingId = flight?.bookingId ?? draft.bookingId;
      final pnr = flight?.pnr;
      return Column(
        children: [
          const SizedBox(height: AppSpacing.md),
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: 76),
          const SizedBox(height: AppSpacing.sm),
          Text('Booking confirmed', style: AppTypography.heading2),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your ${draft.kind.label.toLowerCase()} has been booked.',
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          TravelBookingCard(
            title: draft.title,
            icon: _iconFor(draft.kind),
            child: Column(
              children: [
                if (bookingId.isNotEmpty)
                  _SummaryLine(label: 'Booking ID', value: bookingId, bold: true),
                if (pnr != null)
                  _SummaryLine(label: 'PNR', value: pnr, bold: true),
                _SummaryLine(label: 'Status', value: 'Confirmed'),
                _SummaryLine(
                  label: 'Amount paid',
                  value: formatHotelPrice(
                    flight?.fareBreakdown.total ?? draft.totalAmount,
                  ),
                  bold: true,
                ),
                if (draft.contactEmail.isNotEmpty)
                  _SummaryLine(
                    label: 'Confirmation sent to',
                    value: draft.contactEmail,
                  ),
              ],
            ),
          ),
        ],
      );
    }

    if (flightController != null) {
      return Obx(buildContent);
    }
    return buildContent();
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.inkNavy,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.onChanged,
    this.inputFormatters,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

IconData _iconFor(TravelBookingKind kind) => switch (kind) {
  TravelBookingKind.flight => Icons.flight_rounded,
  TravelBookingKind.hotel => Icons.hotel_rounded,
  TravelBookingKind.bus => Icons.directions_bus_rounded,
  TravelBookingKind.train => Icons.train_rounded,
  TravelBookingKind.tour => Icons.explore_rounded,
};
