import 'package:flutter/physics.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../screens/account/account_detail_screens.dart'
    show WalletScreen;
import '../../../screens/flight_search_screen.dart';
import '../../../screens/tabs/account_tab_screen.dart';
import '../../../screens/tabs/explore_tab_screen.dart';
import '../../../screens/tabs/my_trips_tab_screen.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../widgets/home/home_header_components.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/home_controller.dart';
import 'home_tab_screen.dart';
import 'offers_tab_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HomeController _controller;
  late final AnimationController _pillController;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<HomeController>()) {
      _controller = Get.find<HomeController>();
      if (widget.initialTab != 0) {
        _controller.selectTab(widget.initialTab);
      }
    } else {
      HomeBinding().dependencies();
      _controller = Get.find<HomeController>();
      if (widget.initialTab != 0) {
        _controller.selectTab(widget.initialTab);
      }
    }
    _pillController = AnimationController.unbounded(
      vsync: this,
      value: _controller.bottomSelected.value.toDouble(),
    );
  }

  @override
  void dispose() {
    _pillController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_controller.selectedTab.value == index) return;
    _controller.selectTab(index);
    _animateBottomPill(_controller.bottomSelected.value);
  }

  void _selectBottomItem(int index) {
    if (index == 4) {
      _openAccount();
      return;
    }
    final tab = _controller.tabForBottomItem(index);
    _controller.selectedTab.value = tab;
    _controller.bottomSelected.value = index;
    _animateBottomPill(index);
  }

  void _animateBottomPill(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pillController.value = index.toDouble();
    } else {
      _pillController.animateWith(
        SpringSimulation(
          AppMotion.navSpring,
          _pillController.value,
          index.toDouble(),
          _pillController.velocity,
        ),
      );
    }
  }

  void _openAccount() {
    final getxUser = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentUser.value
        : null;
    if (getxUser == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
      return;
    }
    _selectTab(4);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.surface,
      drawer: AppSidebarDrawer(
        onSelectTab: _selectTab,
        onOpenWishlist: () =>
            Navigator.of(context).pushNamed(AppRoutes.wishlist),
      ),
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final selectedTab = _controller.selectedTab.value;
          return Column(
            children: [
              if (selectedTab == 0)
                ModernHomeAppBar(
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  onGiftCards: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.accountGiftCards),
                  onNotifications: () =>
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No new notifications right now.'),
                        ),
                      ),
                  onAccount: _openAccount,
                ),
              Expanded(
                child: IndexedStack(
                  index: selectedTab,
                  children: [
                    HomeTabScreen(onSelectTab: _selectTab),
                    ExploreTabScreen(onBack: () => _selectTab(0)),
                    MyTripsTabScreen(onExplore: () => _selectTab(0)),
                    OffersTabScreen(onExplore: () => _selectTab(0)),
                    const AccountTabScreen(),
                    const FlightSearchScreen(),
                    const WalletScreen(),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 54,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / 5;
                return Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _pillController,
                      builder: (context, _) {
                        final left =
                            (_pillController.value * itemWidth) +
                            (itemWidth - 48) / 2;
                        return Positioned(
                          top: 4,
                          left: left,
                          width: 48,
                          height: 3,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppGradients.skyAction,
                              borderRadius: AppRadius.pillBorder,
                            ),
                          ),
                        );
                      },
                    ),
                    Obx(() {
                      final bottomSelected = _controller.bottomSelected.value;
                      return Row(
                        children: [
                          _BottomTabItem(
                            label: 'Home',
                            icon: Icons.home_outlined,
                            selected: bottomSelected == 0,
                            onTap: () => _selectBottomItem(0),
                          ),
                          _BottomTabItem(
                            label: 'My Trips',
                            icon: Icons.luggage_outlined,
                            selected: bottomSelected == 1,
                            onTap: () => _selectBottomItem(1),
                          ),
                          _BottomTabItem(
                            label: 'Flight Booking',
                            icon: Icons.flight_takeoff_rounded,
                            selected: bottomSelected == 2,
                            onTap: () => _selectBottomItem(2),
                          ),
                          _BottomTabItem(
                            label: 'Wallet',
                            icon: Icons.account_balance_wallet_outlined,
                            selected: bottomSelected == 3,
                            onTap: () => _selectBottomItem(3),
                          ),
                          _BottomTabItem(
                            label: 'Profile',
                            icon: Icons.person_outline_rounded,
                            selected: bottomSelected == 4,
                            onTap: () => _selectBottomItem(4),
                          ),
                        ],
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomTabItem extends StatelessWidget {
  const _BottomTabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.deepTurquoise : AppColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
