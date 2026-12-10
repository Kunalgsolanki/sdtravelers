import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../models/home_tab_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/constants.dart';
import '../brand_mark.dart';
import '../travel_components.dart';

/// Compact, light app bar for the main home screen.
class ModernHomeAppBar extends StatelessWidget {
  const ModernHomeAppBar({
    super.key,
    required this.onMenuTap,
    required this.onNotifications,
    required this.onAccount,
    required this.onGiftCards,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onNotifications;
  final VoidCallback onAccount;
  final VoidCallback onGiftCards;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            _HomeBarAction(
              icon: Icons.menu_rounded,
              label: 'Open navigation menu',
              onTap: onMenuTap,
            ),
            const SizedBox(width: AppSpacing.xs),
            const BrandMark.header(),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SD Travel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.inkNavy,
                      fontSize: 18,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    AppConstants.companySubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.55,
                    ),
                  ),
                ],
              ),
            ),
            _HomeBarAction(
              icon: Icons.card_giftcard_outlined,
              label: 'Gift cards',
              onTap: onGiftCards,
            ),
            const SizedBox(width: AppSpacing.xs),
            _HomeBarAction(
              icon: Icons.notifications_none_rounded,
              label: 'Notifications',
              onTap: onNotifications,
            ),
            const SizedBox(width: AppSpacing.xs),
            _HomeBarAction(
              icon: Icons.person_outline_rounded,
              label: 'Account',
              onTap: onAccount,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBarAction extends StatelessWidget {
  const _HomeBarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: IconButton(
        onPressed: onTap,
        tooltip: label,
        constraints: const BoxConstraints.tightFor(width: 42, height: 42),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.surfaceSubtle,
          foregroundColor: AppColors.inkNavy,
          shape: const CircleBorder(),
        ),
        icon: Icon(icon, size: 19),
      ),
    );
  }
}

/// Dark-glass SD Travelers Verified top bar matching `sd-travels-pied.vercel.app`.
class SdVerifiedHeader extends StatelessWidget {
  const SdVerifiedHeader({
    super.key,
    required this.onWishlist,
    required this.onAccount,
    required this.accountLabel,
    this.onOpenDrawer,
    this.isDarkHero = true,
  });

  final VoidCallback onWishlist;
  final VoidCallback onAccount;
  final String accountLabel;
  final VoidCallback? onOpenDrawer;
  final bool isDarkHero;

  @override
  Widget build(BuildContext context) {
    final openDrawer = onOpenDrawer;
    final pillBg = isDarkHero ? AppColors.darkGlassFill : AppColors.surface;
    final pillBorder = isDarkHero
        ? AppColors.darkGlassBorder
        : AppColors.borderSubtle;
    final titleColor = isDarkHero ? AppColors.surface : AppColors.inkNavy;
    final subtitleColor = isDarkHero
        ? AppColors.skyBright.withValues(alpha: 0.85)
        : AppColors.textMuted;

    return Row(
      children: [
        if (openDrawer != null) ...[
          _GlassCircleAction(
            icon: Icons.menu_rounded,
            tooltip: 'Open navigation menu',
            onTap: openDrawer,
            bgColor: pillBg,
            borderColor: pillBorder,
            iconColor: titleColor,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.largeBorder,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: AppRadius.largeBorder,
                  border: Border.all(color: pillBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.asset(
                        AppConstants.brandMarkAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  AppConstants.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardHeading.copyWith(
                                    color: titleColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGradients.verifiedBadge,
                                  borderRadius: AppRadius.pillBorder,
                                ),
                                child: Text(
                                  'VERIFIED',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.surface,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            AppConstants.companySubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: subtitleColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _GlassCircleAction(
          icon: Icons.favorite_border_rounded,
          tooltip: 'Saved Wishlist',
          onTap: onWishlist,
          bgColor: pillBg,
          borderColor: pillBorder,
          iconColor: titleColor,
        ),
        const SizedBox(width: AppSpacing.xs),
        GestureDetector(
          onTap: onAccount,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              gradient: AppGradients.skyAction,
              borderRadius: AppRadius.pillBorder,
              boxShadow: [
                BoxShadow(
                  color: AppColors.skyBright.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 5),
                Text(
                  accountLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassCircleAction extends StatelessWidget {
  const _GlassCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.bgColor,
    required this.borderColor,
    required this.iconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color bgColor;
  final Color borderColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.onNotifications});

  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark.header(),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppConstants.appName, style: AppTypography.cardHeading),
              Text(AppConstants.companySubtitle, style: AppTypography.caption),
            ],
          ),
        ),
        IconButton(
          onPressed: onNotifications,
          tooltip: 'Account and notifications',
          icon: Icon(Icons.notifications_none_rounded),
          color: AppColors.darkNavy,
        ),
      ],
    );
  }
}

class TravelSearchBar extends StatelessWidget {
  const TravelSearchBar({
    super.key,
    required this.onSearch,
    required this.onVoiceSearch,
  });

  final VoidCallback onSearch;
  final VoidCallback onVoiceSearch;

  @override
  Widget build(BuildContext context) {
    return TravelSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      borderRadius: AppRadius.pillBorder,
      showShadow: true,
      child: Row(
        children: [
          Icon(Icons.auto_awesome, color: AppColors.skyPrimary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: InkWell(
              onTap: onSearch,
              borderRadius: AppRadius.pillBorder,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  'Where would you like to go?',
                  style: AppTypography.bodySmall,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onVoiceSearch,
            tooltip: 'Voice search',
            icon: Icon(Icons.mic_none_rounded),
            color: AppColors.skyPrimary,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class HomeServiceGrid extends StatelessWidget {
  const HomeServiceGrid({
    super.key,
    required this.items,
    required this.onSelectService,
  });

  final List<HomeServiceItem> items;
  final ValueChanged<HomeServiceItem> onSelectService;

  @override
  Widget build(BuildContext context) {
    return TravelSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 76,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () => onSelectService(item),
            borderRadius: AppRadius.mediumBorder,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? AppColors.surfaceSubtle
                        : AppColors.turquoiseTint,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Icon(item.icon, color: AppColors.skyPrimary, size: 20),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
