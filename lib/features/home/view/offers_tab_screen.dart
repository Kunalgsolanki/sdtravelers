import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/app_helpers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../controller/home_controller.dart';

class OffersTabScreen extends StatefulWidget {
  const OffersTabScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  State<OffersTabScreen> createState() => _OffersTabScreenState();
}

class _OffersTabScreenState extends State<OffersTabScreen> {
  static const _categories = ['For you', 'Flights', 'Stays', 'Cards'];

  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    AppHelpers.hapticSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupon $code copied!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Obx(() {
        final selectedCategory = _controller.selectedOfferCategory.value;
        final showFlights =
            selectedCategory == 'For you' || selectedCategory == 'Flights';
        final showStays =
            selectedCategory == 'For you' || selectedCategory == 'Stays';
        final showCards =
            selectedCategory == 'For you' || selectedCategory == 'Cards';

        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            const FigmaDarkHeader(
              kicker: 'HANDPICKED OFFERS',
              title: 'More travel. Less spend.',
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = cat == selectedCategory;
                  return GestureDetector(
                    onTap: () => _controller.selectOfferCategory(cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.figmaPillSelected
                            : AppColors.surface,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Text(
                        cat,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkNavy,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  if (showFlights) ...[
                    PressLiftCard(
                      onTap: () => _copyCode('SDHELLO'),
                      color: AppColors.figmaSandTint,
                      borderRadius: AppRadius.xlBorder,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.local_offer_outlined,
                            color: AppColors.skyPrimary,
                            size: 26,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Your first trip.\nOur warm welcome.',
                            style: AppTypography.heading1.copyWith(
                              color: AppColors.inkNavy,
                              fontSize: 22,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Up to ₹1,500 off domestic flights',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'SDHELLO',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Copy code',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.inkNavy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.copy_rounded,
                                    size: 14,
                                    color: AppColors.inkNavy,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '10% off · Min. ₹5,000 · Until 31 Dec 2026',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (showStays) ...[
                    PressLiftCard(
                      onTap: () => _copyCode('SDSTAY15'),
                      color: AppColors.figmaSkyTint,
                      borderRadius: AppRadius.xlBorder,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stay a little longer.',
                            style: AppTypography.heading2.copyWith(
                              color: AppColors.inkNavy,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Save 15% on handpicked hotels',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'SDSTAY15',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Copy code',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.inkNavy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.copy_rounded,
                                    size: 14,
                                    color: AppColors.inkNavy,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Max. ₹2,000 · Min. ₹8,000 · New bookings only',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (showCards) ...[
                    PressLiftCard(
                      onTap: widget.onExplore,
                      borderRadius: AppRadius.xlBorder,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.credit_card_rounded,
                                color: AppColors.skyPrimary,
                                size: 22,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'A little extra from your bank',
                                      style: AppTypography.cardHeading.copyWith(
                                        color: AppColors.inkNavy,
                                      ),
                                    ),
                                    Text(
                                      'Up to ₹3,000 off with eligible cards',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: AppColors.inkNavy,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'View eligible cards & offer terms',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.skyPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  PressLiftCard(
                    color: AppColors.figmaSkyTint,
                    borderRadius: AppRadius.xlBorder,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.skyPrimary,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'All the details, upfront',
                                style: AppTypography.cardHeading.copyWith(
                                  color: AppColors.inkNavy,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Offers cannot be combined. Eligibility and terms apply.',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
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
          ],
        );
      }),
    );
  }
}
