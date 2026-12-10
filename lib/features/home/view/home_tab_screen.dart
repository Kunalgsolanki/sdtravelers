import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../configs/travel_search_config.dart';
import '../../../data/travel_story_data.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../widgets/home/home_quick_access.dart';
import '../../../widgets/home/home_travel_cards.dart';
import '../../../widgets/home/home_vertical_cards.dart';
import '../../../widgets/home/home_website_sections.dart';
import '../../../widgets/travel_stories/travel_story_card.dart';
import '../controller/home_controller.dart';
import '../models/home_models.dart';
import '../widgets/home_hero_sliver.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  final ScrollController _scrollController = ScrollController();
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openFlightSearch(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.flightSearch);
  }

  void _openProductSearch(
    BuildContext context,
    TravelSearchProduct product, {
    String? initialDestination,
  }) {
    final arguments = initialDestination == null
        ? product
        : TravelSearchRequest(
            product: product,
            initialDestination: initialDestination,
          );
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.travelProductSearch, arguments: arguments);
  }

  void _openSelectedSearch(
    BuildContext context,
    WebsiteVertical selectedVertical,
  ) {
    switch (selectedVertical) {
      case WebsiteVertical.flights:
        _openFlightSearch(context);
        break;
      case WebsiteVertical.hotels:
        _openProductSearch(context, TravelSearchProduct.hotels);
        break;
      case WebsiteVertical.buses:
        _openProductSearch(context, TravelSearchProduct.buses);
        break;
      case WebsiteVertical.tours:
        widget.onSelectTab(1);
        break;
    }
  }

  void _openOffer(BuildContext context, WebsiteOfferItem offer) {
    switch (offer.category) {
      case 'Flights':
        _openFlightSearch(context);
        break;
      case 'Hotels':
        _openProductSearch(context, TravelSearchProduct.hotels);
        break;
      case 'Buses':
        _openProductSearch(context, TravelSearchProduct.buses);
        break;
      case 'Holidays':
        widget.onSelectTab(1);
        break;
      default:
        widget.onSelectTab(3);
        break;
    }
  }

  String _selectedOfferCategory(WebsiteVertical vertical) => switch (vertical) {
    WebsiteVertical.flights => 'Flights',
    WebsiteVertical.hotels => 'Hotels',
    WebsiteVertical.buses => 'Buses',
    WebsiteVertical.tours => 'Holidays',
  };

  List<Widget> _buildSelectedContent(WebsiteVertical vertical) {
    return switch (vertical) {
      WebsiteVertical.flights => _buildFlightContent(),
      WebsiteVertical.hotels => _buildHotelContent(),
      WebsiteVertical.buses => _buildBusContent(),
      WebsiteVertical.tours => _buildTourContent(),
    };
  }

  Widget _homeQuickAccess() => HomeQuickAccess(
    items: [
      HomeQuickAccessItem(
        label: 'Gift Cards',
        icon: Icons.card_giftcard_outlined,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.accountGiftCards),
      ),
      HomeQuickAccessItem(
        label: 'Wallet',
        icon: Icons.account_balance_wallet_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.accountWallet),
      ),
      HomeQuickAccessItem(
        label: 'My Reviews',
        icon: Icons.rate_review_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.accountReviews),
      ),
      HomeQuickAccessItem(
        label: 'Travel Insurance',
        icon: Icons.shield_outlined,
        onTap: () => _openFlightSearch(context),
      ),
      HomeQuickAccessItem(
        label: 'Saved Trips',
        icon: Icons.bookmark_border_rounded,
        onTap: () => widget.onSelectTab(2),
      ),
      HomeQuickAccessItem(
        label: 'Help & Support',
        icon: Icons.support_agent_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.accountSupport),
      ),
      HomeQuickAccessItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.accountPreferences),
      ),
      HomeQuickAccessItem(
        label: 'More',
        icon: Icons.grid_view_rounded,
        onTap: () => widget.onSelectTab(1),
      ),
    ],
  );

  List<Widget> _buildFlightContent() => [
    HomePhotoCarousel(
      title: 'Popular destinations',
      actionLabel: 'View all',
      items: _controller.destinations,
      onItemTap: () => widget.onSelectTab(1),
      onSelectedItem: (item) => _openProductSearch(
        context,
        TravelSearchProduct.hotels,
        initialDestination: item.searchDestination ?? item.title,
      ),
      cardHeight: 96,
      cardWidth: 78,
    ),
    const SizedBox(height: AppSpacing.md),
    _homeQuickAccess(),
    const SizedBox(height: AppSpacing.lg),
    TravelSectionHeader(
      title: 'Popular flight routes',
      actionLabel: 'Search flights',
      onAction: () => _openFlightSearch(context),
    ),
    const SizedBox(height: AppSpacing.sm),
    SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _controller.quickFlightCorridors.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final deal = _controller.quickFlightCorridors[index];
          return SizedBox(
            width: 190,
            child: PressLiftCard(
              onTap: () => _openFlightSearch(context),
              borderRadius: AppRadius.largeBorder,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    deal.routeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardHeading.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    deal.priceLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.deepTurquoise,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    HomePhotoCarousel(
      title: 'Airlines to fly with',
      actionLabel: 'Search flights',
      items: _controller.airlineStores,
      onItemTap: () => _openFlightSearch(context),
    ),
  ];

  List<Widget> _buildHotelContent() => [
    TravelSectionHeader(
      title: 'Popular stays',
      actionLabel: 'View all',
      onAction: () => _openProductSearch(context, TravelSearchProduct.hotels),
    ),
    const SizedBox(height: AppSpacing.sm),
    SizedBox(
      height: 238,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _controller.stays.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => SizedBox(
          width: 176,
          child: HomeStayCard(
            stay: _controller.stays[index],
            onTap: () =>
                _openProductSearch(context, TravelSearchProduct.hotels),
          ),
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    HomePhotoCarousel(
      title: 'Handpicked hotel collections',
      actionLabel: 'Explore stays',
      items: _controller.hotelBrands,
      onItemTap: () => _openProductSearch(context, TravelSearchProduct.hotels),
    ),
  ];

  List<Widget> _buildBusContent() => [
    TravelSectionHeader(
      title: 'Popular coach routes',
      actionLabel: 'Search buses',
      onAction: () => _openProductSearch(context, TravelSearchProduct.buses),
    ),
    const SizedBox(height: AppSpacing.sm),
    SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _controller.buses.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => SizedBox(
          width: 248,
          child: HomeBusRouteCard(
            route: _controller.buses[index],
            onTap: () => _openProductSearch(context, TravelSearchProduct.buses),
          ),
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    HomePhotoCarousel(
      title: 'Trusted coach operators',
      actionLabel: 'Find a bus',
      items: _controller.busOperators,
      onItemTap: () => _openProductSearch(context, TravelSearchProduct.buses),
    ),
  ];

  List<Widget> _buildTourContent() => [
    HomePhotoCarousel(
      title: 'Handpicked tour packages',
      actionLabel: 'View all',
      items: _controller.destinations,
      onItemTap: () => widget.onSelectTab(1),
      cardHeight: 180,
    ),
    const SizedBox(height: AppSpacing.lg),
    TravelStoriesSection(
      stories: TravelStoryData.stories,
      onViewAll: () => widget.onSelectTab(1),
      onOpenStory: (story) => Navigator.of(
        context,
      ).pushNamed(AppRoutes.travelStoryDetails, arguments: story.id),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Obx(() {
        final selectedVertical = _controller.selectedVertical.value;
        return CustomScrollView(
          key: const ValueKey('home-content-list'),
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            WebsiteHeroSliverAppBar(
              selectedVertical: selectedVertical,
              scrollController: _scrollController,
              corridors: _controller.quickFlightCorridors,
              onVerticalChanged: _controller.selectVertical,
              onSearchTap: () => _openSelectedSearch(context, selectedVertical),
              onQuickCorridorTap: (_) => _openFlightSearch(context),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ParallaxScrollLift(
                      scrollController: _scrollController,
                      child: WebsiteOffersSection(
                        key: ValueKey(selectedVertical),
                        onExploreOffers: () => widget.onSelectTab(3),
                        onOfferTap: (offer) => _openOffer(context, offer),
                        initialCategory: _selectedOfferCategory(
                          selectedVertical,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ..._buildSelectedContent(selectedVertical),
                    const SizedBox(height: AppSpacing.lg),
                    if (selectedVertical != WebsiteVertical.flights) ...[
                      _homeQuickAccess(),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    const SafeDrivePromiseStrip(),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
