import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/account_menu_item.dart';
import '../../../widgets/brand_mark.dart';
import '../../../widgets/press_lift_card.dart';
import '../../../widgets/travel_components.dart';
import '../../auth/controller/auth_controller.dart';
import '../../auth/models/user_model.dart';
import '../controller/account_controller.dart';

class AccountTabScreen extends StatefulWidget {
  const AccountTabScreen({super.key});

  @override
  State<AccountTabScreen> createState() => _AccountTabScreenState();
}

class _AccountTabScreenState extends State<AccountTabScreen> {
  late final AuthController _authController;
  late final AccountController _accountController;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    _authController = Get.find<AuthController>();
    _accountController = Get.find<AccountController>();
  }

  Future<void> _signOut() async {
    try {
      await _authController.signOut();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = _authController.currentUser.value ?? AuthUser.guest;
      final account = _accountController;
      return ColoredBox(
        color: AppColors.background,
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            FigmaDarkHeader(
              kicker: 'SD TRAVELER · ${user.tier}',
              title: 'Hello, ${user.firstName}',
              trailing: const BrandMark.header(),
            ),
            const SizedBox(height: AppSpacing.md),
            if (account.error.value != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'Some saved account details could not be loaded.',
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PressLiftCard(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.accountProfile),
                  borderRadius: AppRadius.xlBorder,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: AppTypography.heading2.copyWith(
                          color: AppColors.inkNavy,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.phone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Edit profile  →',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.inkNavy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${user.tier} · Member since ${user.memberSince}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.skyPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Builder(
                        builder: (context) {
                          var strength = 0.25;
                          if (user.fullName.trim().isNotEmpty) {
                            strength += 0.25;
                          }
                          if (user.email.trim().isNotEmpty) {
                            strength += 0.25;
                          }
                          if (user.phone.trim().isNotEmpty) {
                            strength += 0.25;
                          }
                          final pct = (strength * 100).round();
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Profile Strength',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    '$pct%',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.skyPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: AppRadius.pillBorder,
                                child: LinearProgressIndicator(
                                  value: strength,
                                  minHeight: 6,
                                  backgroundColor: AppColors.borderSubtle,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.skyPrimary,
                                      ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: PressLiftCard(
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountRewards),
                        color: AppColors.figmaSkyTint,
                        borderRadius: AppRadius.xlBorder,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.workspace_premium_outlined,
                              color: AppColors.skyPrimary,
                              size: 22,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              user.points == null
                                  ? 'Not connected'
                                  : '${user.points} points',
                              style: AppTypography.heading3.copyWith(
                                color: AppColors.inkNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SD Rewards  →',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: PressLiftCard(
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountWallet),
                        color: AppColors.figmaSkyTint,
                        borderRadius: AppRadius.xlBorder,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: AppColors.skyPrimary,
                              size: 22,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              user.walletBalance == null
                                  ? 'Not connected'
                                      : NumberFormat.simpleCurrency(
                                          name:
                                              account.preferences.value.currencyCode,
                                          decimalDigits: 0,
                                        ).format(user.walletBalance),
                              style: AppTypography.heading3.copyWith(
                                color: AppColors.inkNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Wallet  →',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PressLiftCard(
                  borderRadius: AppRadius.xlBorder,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: [
                      AccountMenuItem(
                        icon: Icons.people_outline_rounded,
                        title: 'Saved travellers',
                        subtitle: account.travellers.isEmpty
                            ? 'Add your travel companions'
                            : '${account.travellers.length} saved traveller${account.travellers.length == 1 ? '' : 's'}',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountTravellers),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.description_outlined,
                        title: 'Travel documents',
                        subtitle: account.documents.isEmpty
                            ? 'No documents saved'
                            : '${account.documents.length} saved document${account.documents.length == 1 ? '' : 's'}',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountDocuments),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // AccountMenuItem(
                      //   icon: Icons.notifications_none_rounded,
                      //   title: 'Price alerts',
                      //   subtitle:
                      //       '${account.priceAlerts.length} saved fare target${account.priceAlerts.length == 1 ? '' : 's'}',
                      //   onTap: () => Navigator.of(
                      //     context,
                      //   ).pushNamed(AppRoutes.accountPriceAlerts),
                      // ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.shield_outlined,
                        title: 'Privacy & security',
                        subtitle: 'Permissions and account protection',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountPrivacy),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PressLiftCard(
                  borderRadius: AppRadius.xlBorder,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: [
                      AccountMenuItem(
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        subtitle:
                            'Language, currency and appearance · ${account.preferences.value.themeMode}',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountPreferences),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.card_giftcard_outlined,
                        title: 'My gift cards',
                        subtitle: 'View and redeem gift cards',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountGiftCards),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.rate_review_outlined,
                        title: 'My reviews',
                        subtitle: 'Share feedback about completed trips',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountReviews),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.support_agent_rounded,
                        title: 'Help & support',
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.accountSupport),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AccountMenuItem(
                        icon: Icons.logout_rounded,
                        title: 'Sign out / Switch account',
                        onTap: _signOut,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'SD Travelers · A world of good journeys.\nVersion 1.0 · Terms · Privacy',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    });
  }
}
