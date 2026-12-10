import 'package:easy_localization/easy_localization.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../auth/controller/auth_controller.dart';
import '../../auth/models/user_model.dart';
import '../../wallet/wallet_screen.dart';
import '../controller/account_controller.dart';
import '../models/account_models.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isSaving = false;

  AuthController _authController() {
    if (!Get.isRegistered<AuthController>()) {
      AuthBinding().dependencies();
    }
    return Get.find<AuthController>();
  }

  @override
  void initState() {
    super.initState();
    final user = _authController().currentUser.value ?? AuthUser.guest;
    _nameController = TextEditingController(text: user.fullName);
    _emailController = TextEditingController(text: user.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final auth = _authController();
    final current = auth.currentUser.value ?? AuthUser.guest;
    setState(() => _isSaving = true);
    try {
      await auth.registerAndLogin(
        current.copyWith(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim().toLowerCase(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update your profile: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = _authController();
    return Obx(() {
      final phone = auth.currentUser.value?.phone ?? '';
      return Scaffold(
      appBar: AppBar(
        title: Text('Edit profile', style: AppTypography.cardHeading),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Keep your traveller details up to date.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? 'Enter your full name'
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email address'),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return email.contains('@') && email.contains('.')
                        ? null
                        : 'Enter a valid email address';
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  initialValue: phone,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Verified phone number',
                    helperText: 'Phone changes require verification.',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: Text(_isSaving ? 'Saving…' : 'Save changes'),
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

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AuthController>()) {
      AuthBinding().dependencies();
    }
    final auth = Get.find<AuthController>();
    return Obx(() {
      final user = auth.currentUser.value ?? AuthUser.guest;
      return _AccountPage(
        title: 'SD Rewards',
        children: [
          _BalanceCard(
            icon: Icons.workspace_premium_outlined,
            label: 'Available points',
            value: user.points?.toString() ?? 'Not connected',
          ),
          const SizedBox(height: AppSpacing.md),
          const _InfoCard(
            icon: Icons.info_outline_rounded,
            message: 'Rewards activity will appear here when eligible booking data is available.',
          ),
        ],
      );
    });
  }
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WalletHomeScreen();
  }
}

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  Future<void> _openSystemSettings(BuildContext context) async {
    final opened = await openAppSettings();
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open device settings.')),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      if (!Get.isRegistered<AuthController>()) {
        AuthBinding().dependencies();
      }
      await Get.find<AuthController>().signOut();
      if (context.mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.auth, (_) => false);
      }
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AccountPage(
      title: 'Privacy & security',
      children: [
        const _InfoCard(
          icon: Icons.lock_outline_rounded,
          message: 'Your profile, sign-in session, and attached travel PDFs are stored on this device. Passwords and one-time codes are not saved.',
        ),
        const SizedBox(height: AppSpacing.sm),
        ListTile(
          leading: Icon(Icons.settings_outlined),
          title: Text('Device app settings', style: AppTypography.cardHeading),
          subtitle: Text(
            'Review permissions granted to SD Travelers',
            style: AppTypography.caption,
          ),
          trailing: Icon(Icons.chevron_right_rounded),
          onTap: () => _openSystemSettings(context),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _signOut(context),
            icon: Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ),
      ],
    );
  }
}

class LanguageCurrencyScreen extends StatelessWidget {
  const LanguageCurrencyScreen({super.key});

  static const _languages = {
    'en': 'English',
    'hi': 'Hindi',
    'sk': 'Slovak',
    'es': 'Spanish',
  };
  static const _currencies = {
    'INR': 'Indian Rupee (INR)',
    'USD': 'US Dollar (USD)',
    'EUR': 'Euro (EUR)',
    'GBP': 'British Pound (GBP)',
  };

  Future<void> _save(BuildContext context, AccountPreferences next) async {
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().savePreferences(next);
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save preferences: $error')),
      );
      return;
    }
    if (!context.mounted || context.locale.languageCode == next.languageCode) {
      return;
    }
    await context.setLocale(Locale(next.languageCode));
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    final account = Get.find<AccountController>();
    return Obx(() {
      final preferences = account.preferences.value;
      return _AccountPage(
        title: 'Settings',
        children: [
          DropdownButtonFormField<String>(
            initialValue: preferences.languageCode,
            decoration: const InputDecoration(labelText: 'Language'),
            items: _languages.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: account.isLoading.value
                ? null
                : (value) {
                    if (value == null) return;
                    _save(context, preferences.copyWith(languageCode: value));
                  },
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: preferences.currencyCode,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: _currencies.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: account.isLoading.value
                ? null
                : (value) {
                    if (value == null) return;
                    _save(context, preferences.copyWith(currencyCode: value));
                  },
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Appearance', style: AppTypography.sectionHeading),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Choose a theme or follow your device setting.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _ThemeModeCard(
                label: 'System',
                icon: Icons.brightness_auto_rounded,
                selected: preferences.themeMode == 'system',
                enabled: !account.isLoading.value,
                onTap: () =>
                    _save(context, preferences.copyWith(themeMode: 'system')),
              ),
              const SizedBox(width: AppSpacing.xs),
              _ThemeModeCard(
                label: 'Light',
                icon: Icons.wb_sunny_rounded,
                selected: preferences.themeMode == 'light',
                enabled: !account.isLoading.value,
                onTap: () =>
                    _save(context, preferences.copyWith(themeMode: 'light')),
              ),
              const SizedBox(width: AppSpacing.xs),
              _ThemeModeCard(
                label: 'Dark',
                icon: Icons.nightlight_round,
                selected: preferences.themeMode == 'dark',
                enabled: !account.isLoading.value,
                onTap: () =>
                    _save(context, preferences.copyWith(themeMode: 'dark')),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const _InfoCard(
            icon: Icons.translate_rounded,
            message: 'Your selections are saved. Some app text and travel prices may remain in English and INR until app-wide localization and currency formatting are available.',
          ),
        ],
      );
    });
  }
}

class _ThemeModeCard extends StatelessWidget {
  const _ThemeModeCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label theme',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: selected ? colors.secondaryContainer : colors.surface,
            borderRadius: AppRadius.largeBorder,
            border: Border.all(
              color: selected ? colors.secondary : AppColors.borderSubtle,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: AppRadius.largeBorder,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: selected ? colors.secondary : AppColors.textMuted,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        color: selected
                            ? colors.secondary
                            : AppColors.textMuted,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _AccountPage(
      title: 'Help & support',
      children: [
        Text('Frequently asked questions', style: AppTypography.sectionHeading),
        const SizedBox(height: AppSpacing.xs),
        const _FaqTile(
          question: 'Where can I find my bookings?',
          answer: 'Open My Trips from the bottom navigation to view saved bookings and travel details.',
        ),
        const _FaqTile(
          question: 'How do I update my profile?',
          answer: 'Open Account, select your profile card, and save your updated name or email address.',
        ),
        const _FaqTile(
          question: 'How do I sign out?',
          answer: 'Open Privacy & security and select Sign out. Your registered profile remains saved on this device.',
        ),
        const SizedBox(height: AppSpacing.md),
        const _InfoCard(
          icon: Icons.support_agent_rounded,
          message: 'Customer support contact details are not configured in this app build.',
        ),
      ],
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: AppTypography.cardHeading)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: children,
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.figmaSkyTint,
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.skyPrimary, size: 26),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTypography.heading1),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.skyPrimary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: AppTypography.bodySmall)),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(question, style: AppTypography.cardHeading),
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            bottom: AppSpacing.md,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(answer, style: AppTypography.bodySmall),
          ),
        ),
      ],
    );
  }
}
