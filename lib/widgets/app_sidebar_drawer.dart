import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../app/routes.dart';
import '../features/auth/controller/auth_controller.dart';
import '../features/auth/models/user_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/constants.dart';
import 'smooth_asset_image.dart';

/// MakeMyTrip + SD Travelers website-style navigation sidebar drawer showing
/// person details, profile strength, quick shortcuts (My Trips, Profile,
/// Wishlists), support/account items, hosting promo, and logout.
class AppSidebarDrawer extends StatefulWidget {
  const AppSidebarDrawer({super.key, this.onSelectTab, this.onOpenWishlist});

  final ValueChanged<int>? onSelectTab;
  final VoidCallback? onOpenWishlist;

  @override
  State<AppSidebarDrawer> createState() => _AppSidebarDrawerState();
}

class _AppSidebarDrawerState extends State<AppSidebarDrawer> {
  double _profileStrength(AuthUser user) {
    var score = 0.25;
    if (user.fullName.trim().isNotEmpty) score += 0.25;
    if (user.email.trim().isNotEmpty) score += 0.25;
    if (user.phone.trim().isNotEmpty) score += 0.25;
    return score;
  }

  AuthController _authController() {
    if (!Get.isRegistered<AuthController>()) {
      AuthBinding().dependencies();
    }
    return Get.find<AuthController>();
  }

  Future<void> _logout() async {
    try {
      await _authController().signOut();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
  }

  void _navigateToTab(int tabIndex) {
    final navigator = Navigator.of(context);
    navigator.pop();
    final onSelectTab = widget.onSelectTab;
    if (onSelectTab != null) {
      onSelectTab(tabIndex);
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.home,
      (_) => false,
      arguments: tabIndex,
    );
  }

  void _openWishlist() {
    final navigator = Navigator.of(context);
    navigator.pop();
    final onOpenWishlist = widget.onOpenWishlist;
    if (onOpenWishlist != null) {
      onOpenWishlist();
      return;
    }
    navigator.pushNamed(AppRoutes.wishlist);
  }

  @override
  Widget build(BuildContext context) {
    final auth = _authController();
    return Obx(() {
      final user = auth.currentUser.value ?? AuthUser.guest;
      final profileStrength = _profileStrength(user);
      final strengthPercent = (profileStrength * 100).round();

      return Drawer(
      key: const ValueKey('app-sidebar-drawer'),
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // ── Blue Gradient Person Detail Card ──────────────────────────
            GestureDetector(
              onTap: () => _navigateToTab(4),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: AppGradients.skyAction,
                  borderRadius: AppRadius.xlBorder,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          child: Text(
                            user.firstName.substring(0, 1).toUpperCase(),
                            style: AppTypography.cardHeading.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardHeading.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                user.phone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.80),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Profile Strength',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 10.5,
                          ),
                        ),
                        Text(
                          '$strengthPercent%',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: AppRadius.pillBorder,
                      child: LinearProgressIndicator(
                        value: profileStrength,
                        minHeight: 5,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // ── Quick 3-Card Row: My Trips / Profile / Wishlists ──────────
            Row(
              children: [
                Expanded(
                  child: _SidebarQuickTile(
                    icon: Icons.luggage_outlined,
                    label: 'My Trips',
                    onTap: () => _navigateToTab(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _SidebarQuickTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Profile',
                    onTap: () => _navigateToTab(4),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _SidebarQuickTile(
                    key: const ValueKey('sidebar-wishlist-tile'),
                    icon: Icons.favorite_border_rounded,
                    label: 'Wishlists',
                    showBadge: true,
                    onTap: _openWishlist,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // ── Website & Account Sections ────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.xlBorder,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _SidebarMenuRow(
                    icon: Icons.groups_outlined,
                    title: 'Saved Travellers',
                    onTap: () => _navigateToTab(4),
                  ),
                  Divider(height: 1, color: AppColors.borderSubtle),
                  _SidebarMenuRow(
                    icon: Icons.local_offer_outlined,
                    title: 'Offers & Deals',
                    onTap: () => _navigateToTab(3),
                  ),
                  Divider(height: 1, color: AppColors.borderSubtle),
                  _SidebarMenuRow(
                    icon: Icons.explore_outlined,
                    title: 'Explore Destinations',
                    onTap: () => _navigateToTab(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.xlBorder,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _SidebarMenuRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Customer Support',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(AppRoutes.accountSupport);
                    },
                  ),
                  Divider(height: 1, color: AppColors.borderSubtle),
                  _SidebarMenuRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    onTap: () => _navigateToTab(3),
                  ),
                  // Divider(height: 1, color: AppColors.borderSubtle),
                  // _SidebarMenuRow(
                  //   icon: Icons.card_giftcard_rounded,
                  //   title: 'Gift Cards',
                  //   onTap: () => _showComingSoon('SD Gift Cards'),
                  // ),
                  // Divider(height: 1, color: AppColors.borderSubtle),
                  // _SidebarMenuRow(
                  //   icon: Icons.rate_review_outlined,
                  //   title: 'My Reviews',
                  //   onTap: () => _showComingSoon('My Reviews'),
                  // ),
                  // Divider(height: 1, color: AppColors.borderSubtle),
                  // _SidebarMenuRow(
                  //   icon: Icons.group_add_outlined,
                  //   title: 'Refer & Earn',
                  //   onTap: () => _showComingSoon('Refer & Earn'),
                  // ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // ── Hosting Promo Card ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.xlBorder,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.mediumBorder,
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: SmoothAssetImage(
                        assetPath: AppConstants.onboardingHero1,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.zero,
                        semanticLabel: 'Hosting banner',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Get Started with Hosting',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.inkNavy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'List your property & earn extra income',
                          maxLines: 2,
                          style: AppTypography.caption.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.skyPrimary,
                    size: 18,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // ── Logout ────────────────────────────────────────────────────
            Material(
              color: AppColors.surface,
              borderRadius: AppRadius.xlBorder,
              child: InkWell(
                onTap: _logout,
                borderRadius: AppRadius.xlBorder,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Logout',
                        style: AppTypography.body.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    });
  }
}

class AppSidebarMenuButton extends StatelessWidget {
  const AppSidebarMenuButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (buttonContext) => IconButton(
        tooltip: 'Open navigation menu',
        onPressed: () => Scaffold.maybeOf(buttonContext)?.openDrawer(),
        icon: Icon(Icons.menu_rounded, color: color),
      ),
    );
  }
}

class _SidebarQuickTile extends StatelessWidget {
  const _SidebarQuickTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: AppRadius.largeBorder,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 20, color: AppColors.inkNavy),
                  if (showBadge)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: AppColors.urgent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.inkNavy,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarMenuRow extends StatelessWidget {
  const _SidebarMenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 13,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AppColors.textMuted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.skyPrimary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
