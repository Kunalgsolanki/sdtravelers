import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class AccountMenuItem extends StatelessWidget {
  const AccountMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: subtitle == null,
      leading: Icon(icon, color: AppColors.skyPrimary, size: 22),
      title: Text(
        title,
        style: AppTypography.cardHeading.copyWith(
          color: AppColors.inkNavy,
          fontSize: 13.5,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
            ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.inkNavy,
        size: 18,
      ),
      onTap: onTap,
    );
  }
}
