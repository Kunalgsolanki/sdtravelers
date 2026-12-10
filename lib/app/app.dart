import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' as flutter_mat;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../core/network/api_client.dart' as core_net;
import '../core/network/api_endpoints.dart';
import '../core/services/storage_service.dart';
import '../features/account/controller/account_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/friendly_error_view.dart';
import 'routes.dart';
import 'routes/app_pages.dart';

const _supportedLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('sk'),
  Locale('es'),
];

Locale _localeForLanguageCode(String languageCode) {
  for (final locale in _supportedLocales) {
    if (locale.languageCode == languageCode) return locale;
  }
  return const Locale('en');
}

flutter_mat.ThemeMode _themeModeFor(String preference) => switch (preference) {
  'light' => flutter_mat.ThemeMode.light,
  'dark' => flutter_mat.ThemeMode.dark,
  _ => flutter_mat.ThemeMode.system,
};

/// Root application widget wiring GetX navigation/DI, centralized theme, and routes.
class SdTravelersApp extends StatelessWidget {
  const SdTravelersApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  void _ensureCoreDependencies() {
    if (!Get.isRegistered<GetStorageService>()) {
      Get.put<GetStorageService>(GetStorageService(), permanent: true);
    }
    if (!Get.isRegistered<LocalStorageService>()) {
      Get.put<LocalStorageService>(
        Get.find<GetStorageService>(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<core_net.ApiClient>()) {
      Get.put<core_net.ApiClient>(
        core_net.HttpApiClient(baseUrl: ApiEndpoints.baseUrl),
        permanent: true,
      );
    }
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
  }

  @override
  Widget build(BuildContext context) {
    _ensureCoreDependencies();
    ErrorWidget.builder = (details) => const FriendlyErrorView();
    final accountController = Get.find<AccountController>();

    return EasyLocalization(
      supportedLocales: _supportedLocales,
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      useOnlyLangCode: true,
      saveLocale: false,
      child: Obx(() {
        final prefs = accountController.preferences.value;
        final themeMode = _themeModeFor(prefs.themeMode);
        final systemBrightness = MediaQuery.platformBrightnessOf(context);
        final brightness = switch (themeMode) {
          flutter_mat.ThemeMode.light => Brightness.light,
          flutter_mat.ThemeMode.dark => Brightness.dark,
          flutter_mat.ThemeMode.system => systemBrightness,
        };
        AppColors.activeBrightness = brightness;
        final activeUiTheme = brightness == Brightness.dark
            ? AppTheme.dark
            : AppTheme.light;

        if (!accountController.isLoading.value &&
            context.locale != _localeForLanguageCode(prefs.languageCode)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            final savedLocale = _localeForLanguageCode(
              accountController.preferences.value.languageCode,
            );
            if (context.locale != savedLocale) {
              unawaited(context.setLocale(savedLocale));
            }
          });
        }

        return GetMaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: flutter_mat.ThemeData.light(),
          darkTheme: flutter_mat.ThemeData.dark(),
          themeMode: themeMode,
          locale: context.locale,
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...context.localizationDelegates,
          ],
          supportedLocales: context.supportedLocales,
          initialRoute: initialRoute,
          getPages: AppPages.pages,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          builder: (context, child) {
            final clampedScaler = MediaQuery.textScalerOf(context).clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.25,
            );
            return Theme(
              data: activeUiTheme,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: clampedScaler),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      }),
    );
  }
}
