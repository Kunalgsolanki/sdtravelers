import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/booking/booking_stepper.dart';
import '../../../widgets/booking/fare_summary_card.dart';
import '../../../widgets/booking/traveller_form_card.dart';
import '../../../widgets/travel_components.dart';
import '../controller/flight_booking_controller.dart';

/// Step 2 — traveller details + contact info.
class FlightTravellersScreen extends StatefulWidget {
  const FlightTravellersScreen({super.key});

  @override
  State<FlightTravellersScreen> createState() => _FlightTravellersScreenState();
}

class _FlightTravellersScreenState extends State<FlightTravellersScreen> {
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  late final FlightBookingController _bookingController;

  @override
  void initState() {
    super.initState();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : _initBinding();
    final contact = _bookingController.contactDetails.value;
    _phoneCtrl.text = contact.mobileNumber;
    _emailCtrl.text = contact.email;
    _stateCtrl.text = contact.state;
    _gstCtrl.text = contact.gstNumber;
  }

  FlightBookingController _initBinding() {
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _stateCtrl.dispose();
    _gstCtrl.dispose();
    super.dispose();
  }

  void _syncContact() {
    _bookingController.updateContactDetails(
      _bookingController.contactDetails.value.copyWith(
        mobileNumber: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        gstNumber: _gstCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _bookingController;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.pageBackground),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              FigmaDarkHeader(
                kicker: 'BOOKING · STEP 2 OF 4',
                title: 'Traveller Details',
                onBack: () => Navigator.of(context).pop(),
              ),
              const BookingStepper(currentStep: 1),
              Expanded(
                child: Obx(() {
                  final travellers = p.travellers;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: AppRadius.mediumBorder,
                          border: Border.all(color: AppColors.warning),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.warning,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Make sure name matches your government-issued ID or Passport approved ID.',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...travellers.indexed.map(((int, dynamic) pair) {
                        final (i, t) = pair;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: TravellerFormCard(
                            index: i,
                            details: t,
                            isInternational: p.isInternational,
                            onChanged: (updated) =>
                                p.updateTraveller(i, updated),
                            onRemove: i > 0 ? () => p.removeTraveller(i) : null,
                          ),
                        );
                      }),
                      if (travellers.length < 9)
                        GestureDetector(
                          onTap: p.addTraveller,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.md),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.figmaSkyTint,
                              borderRadius: AppRadius.xlBorder,
                              border: Border.all(
                                color: AppColors.skyPrimary.withValues(
                                  alpha: 0.3,
                                ),
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.skyPrimary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '+ Add Adult Traveller',
                                  style: AppTypography.body.copyWith(
                                    color: AppColors.skyPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      _SectionCard(
                        title: 'Booking Confirmation will be sent to',
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSubtle,
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                    ),
                                    borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    '+91',
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.inkNavy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    onChanged: (_) => _syncContact(),
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.inkNavy,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Mobile Number',
                                      counterText: '',
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                      filled: true,
                                      fillColor: AppColors.surfaceSubtle,
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                              right: Radius.circular(8),
                                            ),
                                        borderSide: BorderSide(
                                          color: AppColors.borderSubtle,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                              right: Radius.circular(8),
                                            ),
                                        borderSide: BorderSide(
                                          color: AppColors.borderSubtle,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                              right: Radius.circular(8),
                                            ),
                                        borderSide: BorderSide(
                                          color: AppColors.skyPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _FormField(
                              hint: 'Email Address',
                              controller: _emailCtrl,
                              onChanged: (_) => _syncContact(),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _FormField(
                              hint: 'State',
                              controller: _stateCtrl,
                              onChanged: (_) => _syncContact(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _FormField(
                              hint: 'GST Number (Optional)',
                              controller: _gstCtrl,
                              onChanged: (_) => _syncContact(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => FareSummaryCard(
          breakdown: p.fareBreakdown,
          ctaLabel: 'Continue to Add-ons',
          ctaEnabled: p.areTravellersValid && p.contactDetails.value.isValid,
          onCta: () => Navigator.of(context).pushNamed('/flights/addons'),
          showDetails: false,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.title});

  final Widget child;
  final String? title;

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
          if (title != null) ...[
            Text(
              title!,
              style: AppTypography.cardHeading.copyWith(
                color: AppColors.inkNavy,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          child,
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.hint,
    required this.controller,
    this.onChanged,
    this.keyboardType,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      style: AppTypography.body.copyWith(color: AppColors.inkNavy),
      decoration: InputDecoration(
        hintText: hint,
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
      ),
    );
  }
}
