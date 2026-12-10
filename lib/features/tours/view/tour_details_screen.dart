import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../models/website_vertical_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../models/tour_models.dart';

class TourDetailsScreen extends StatefulWidget {
  const TourDetailsScreen({
    super.key,
    required this.story,
    required this.tour,
    required this.details,
  });

  final TravelStoryModel story;
  final WebsiteTourPackage tour;
  final TourDetailsModel details;

  @override
  State<TourDetailsScreen> createState() => _TourDetailsScreenState();
}

class _TourDetailsScreenState extends State<TourDetailsScreen> {
  int _selectedPackageIndex = 1;
  bool _saved = false;

  int get _selectedPrice => widget.details.packageOptions[_selectedPackageIndex]
      .priceFor(widget.tour);

  Future<void> _share() async {
    await Clipboard.setData(
      ClipboardData(text: '${widget.story.title} · ${widget.story.location}'),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Travel story details copied.')),
    );
  }

  void _bookSelectedPackage() {
    final package = widget.details.packageOptions[_selectedPackageIndex];
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.tour,
      title: widget.story.title,
      subtitle: '${widget.tour.destination} · ${widget.tour.durationLabel}',
      imageAsset: widget.story.imageAsset,
      totalAmount: _selectedPrice,
      travellerCount: 1,
      travelDate: DateUtils.dateOnly(
        DateTime.now().add(const Duration(days: 30)),
      ),
      summaryLines: [
        BookingSummaryLine(label: 'Destination', value: widget.story.location),
        BookingSummaryLine(label: 'Duration', value: widget.tour.durationLabel),
        BookingSummaryLine(label: 'Package', value: package.name),
        BookingSummaryLine(
          label: 'Accommodation',
          value: package.accommodation,
        ),
        const BookingSummaryLine(label: 'Travellers', value: '1 adult'),
      ],
      bookingDetails: {
        'Package': package.name,
        'Accommodation': package.accommodation,
        'Price per person': '₹${_formatPrice(_selectedPrice)}',
        'Adults': '1',
        'Children': '0',
      },
    );
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingSelection);
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final tour = widget.tour;
    final details = widget.details;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                TourVideoPlayer(story: story),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        _HeroActionButton(
                          tooltip: 'Back',
                          icon: Icons.arrow_back_rounded,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        _HeroActionButton(
                          tooltip: 'Share travel story',
                          icon: Icons.share_outlined,
                          onPressed: _share,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _HeroActionButton(
                          tooltip: _saved ? 'Remove saved story' : 'Save story',
                          icon: _saved
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          onPressed: () => setState(() => _saved = !_saved),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            sliver: SliverList.list(
              children: [
                _DestinationSummary(
                  story: story,
                  tour: tour,
                  startingPrice: tour.basePrice,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeading(title: 'About this experience'),
                const SizedBox(height: AppSpacing.xs),
                Text(details.about, style: AppTypography.body),
                const SizedBox(height: AppSpacing.md),
                _MetaTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Best time to visit',
                  value: details.bestTimeToVisit,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeading(title: 'Photo gallery'),
                const SizedBox(height: AppSpacing.sm),
                DestinationGallery(assets: details.galleryAssets),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeading(title: 'Tour highlights'),
                const SizedBox(height: AppSpacing.sm),
                ...details.highlights.map(
                  (highlight) => _BulletTile(
                    icon: Icons.check_circle_outline_rounded,
                    label: highlight,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeading(title: 'Day-by-day itinerary'),
                const SizedBox(height: AppSpacing.sm),
                ...tour.itinerary.indexed.map(
                  (entry) => _ItineraryDay(index: entry.$1, text: entry.$2),
                ),
                const SizedBox(height: AppSpacing.lg),
                _IncludedSection(
                  title: "What's included",
                  icon: Icons.check_circle_outline_rounded,
                  items: details.included,
                ),
                const SizedBox(height: AppSpacing.md),
                _IncludedSection(
                  title: "What's excluded",
                  icon: Icons.remove_circle_outline_rounded,
                  items: details.excluded,
                  excluded: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(child: _SectionHeading(title: 'Tour packages')),
                    Text('Per person', style: AppTypography.caption),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose a stay tier. Prices use the configured tour price and package add-ons.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...details.packageOptions.indexed.map((entry) {
                  final index = entry.$1;
                  final package = entry.$2;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: TourPackageCard(
                      package: package,
                      price: package.priceFor(tour),
                      selected: _selectedPackageIndex == index,
                      onTap: () =>
                          setState(() => _selectedPackageIndex = index),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: StickyBookingBar(
        price: _selectedPrice,
        onBook: _bookSelectedPackage,
      ),
    );
  }
}

class TourVideoPlayer extends StatelessWidget {
  const TourVideoPlayer({super.key, required this.story});

  final TravelStoryModel story;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.42,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SmoothAssetImage(
            assetPath: story.imageAsset,
            semanticLabel: story.title,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.zero,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x44000000),
                  Color(0x00000000),
                  Color(0xAA000000),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Tooltip(
              message: story.videoUrl == null
                  ? 'No destination video is configured'
                  : 'Video playback is unavailable',
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                child: const Icon(
                  Icons.play_disabled_rounded,
                  color: Colors.white,
                  size: 31,
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Row(
              children: [
                const Icon(Icons.photo_outlined, color: Colors.white, size: 15),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Destination preview · ${story.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(color: Colors.white),
                  ),
                ),
                Text(
                  story.durationLabel,
                  style: AppTypography.caption.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DestinationGallery extends StatelessWidget {
  const DestinationGallery({super.key, required this.assets});

  final List<String> assets;

  Future<void> _openGallery(BuildContext context, int initialIndex) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) =>
          _FullscreenGallery(assets: assets, initialIndex: initialIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 142,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: assets.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => SizedBox(
          width: 196,
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.largeBorder,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openGallery(context, index),
              child: SmoothAssetImage(
                assetPath: assets[index],
                semanticLabel: 'Destination photo ${index + 1}',
                fit: BoxFit.cover,
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FullscreenGallery extends StatefulWidget {
  const _FullscreenGallery({required this.assets, required this.initialIndex});

  final List<String> assets;
  final int initialIndex;

  @override
  State<_FullscreenGallery> createState() => _FullscreenGalleryState();
}

class _FullscreenGalleryState extends State<_FullscreenGallery> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.assets.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => Center(
              child: InteractiveViewer(
                child: Image.asset(widget.assets[index], fit: BoxFit.contain),
              ),
            ),
          ),
          SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Close gallery',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
                Text(
                  '${_index + 1} / ${widget.assets.length}',
                  style: AppTypography.body.copyWith(color: Colors.white),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TourPackageCard extends StatelessWidget {
  const TourPackageCard({
    super.key,
    required this.package,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final TourPackageOptionModel package;
  final int price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.largeBorder,
            border: Border.all(
              color: selected ? colors.primary : AppColors.borderSubtle,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? colors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(package.name, style: AppTypography.cardHeading),
                    Text(package.accommodation, style: AppTypography.caption),
                    const SizedBox(height: 3),
                    Text(package.description, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('₹${_formatPrice(price)}', style: AppTypography.price),
            ],
          ),
        ),
      ),
    );
  }
}

class StickyBookingBar extends StatelessWidget {
  const StickyBookingBar({
    super.key,
    required this.price,
    required this.onBook,
  });

  final int price;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('FROM · PER PERSON', style: AppTypography.caption),
                  Text(
                    '₹${_formatPrice(price)}',
                    style: AppTypography.heading3,
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onBook,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Book now'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: AppColors.darkNavy,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationSummary extends StatelessWidget {
  const _DestinationSummary({
    required this.story,
    required this.tour,
    required this.startingPrice,
  });

  final TravelStoryModel story;
  final WebsiteTourPackage tour;
  final int startingPrice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(story.location.toUpperCase(), style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Text(story.title, style: AppTypography.heading2),
        const SizedBox(height: AppSpacing.xs),
        Text(story.description, style: AppTypography.body),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _SummaryChip(
              icon: Icons.star_rounded,
              label: '${tour.rating} rating',
            ),
            _SummaryChip(
              icon: Icons.schedule_rounded,
              label: tour.durationLabel,
            ),
            _SummaryChip(icon: Icons.explore_outlined, label: tour.style),
            _SummaryChip(
              icon: Icons.payments_outlined,
              label: 'From ₹${_formatPrice(startingPrice)} per person',
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.deepTurquoise),
      const SizedBox(width: 4),
      Text(label, style: AppTypography.caption),
    ],
  );
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.deepTurquoise),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTypography.bodySmall)),
        Text(value, style: AppTypography.cardHeading),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppTypography.sectionHeading.copyWith(
      color: Theme.of(context).colorScheme.onSurface,
    ),
  );
}

class _BulletTile extends StatelessWidget {
  const _BulletTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.success),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTypography.body)),
      ],
    ),
  );
}

class _ItineraryDay extends StatelessWidget {
  const _ItineraryDay({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final separator = text.indexOf(':');
    final title = separator > 0
        ? text.substring(0, separator)
        : 'Day ${index + 1}';
    final description = separator > 0
        ? text.substring(separator + 1).trim()
        : text;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        leading: CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.surfaceSubtle,
          child: Text('${index + 1}', style: AppTypography.caption),
        ),
        title: Text(title, style: AppTypography.cardHeading),
        children: [Text(description, style: AppTypography.body)],
      ),
    );
  }
}

class _IncludedSection extends StatelessWidget {
  const _IncludedSection({
    required this.title,
    required this.icon,
    required this.items,
    this.excluded = false,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final bool excluded;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: excluded ? AppColors.textMuted : AppColors.success,
              size: 19,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(title, style: AppTypography.cardHeading),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text('•  $item', style: AppTypography.bodySmall),
          ),
      ],
    ),
  );
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black.withValues(alpha: 0.38),
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
    ),
  );
}

String _formatPrice(int value) =>
    NumberFormat.decimalPattern('en_IN').format(value);
