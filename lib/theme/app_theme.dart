import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Instant transitions on web/desktop, native transitions on mobile.
class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

/// Centralized Material 3 theme wired to SD Travelers design tokens.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final previousBrightness = AppColors.activeBrightness;
    AppColors.activeBrightness = brightness;
    final textTheme = AppTypography.toTextTheme();
    final primaryButtonStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.skyPrimary.withValues(alpha: 0.45)
            : AppColors.skyPrimary,
      ),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
      ),
    );
    final pageTransitions = kIsWeb
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionsBuilder(),
              TargetPlatform.fuchsia: _NoTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionsBuilder(),
            },
          )
        : const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionsBuilder(),
            },
          );

    final themeData = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.skyPrimary,
            brightness: brightness,
          ).copyWith(
            primary: AppColors.skyPrimary,
            onPrimary: Colors.white,
            secondary: AppColors.deepOrange,
            onSecondary: AppColors.darkNavy,
            surface: AppColors.surface,
            onSurface: AppColors.darkNavy,
            surfaceContainerLowest: AppColors.surface,
            surfaceContainerLow: AppColors.surfaceSubtle,
            surfaceContainer: AppColors.surfaceSubtle,
            surfaceContainerHigh: AppColors.surfaceSubtle,
            surfaceContainerHighest: AppColors.surfaceSubtle,
            error: AppColors.error,
            onError: Colors.white,
            outline: AppColors.borderSubtle,
          ),
      textTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.darkNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.darkNavy),
        titleTextStyle: AppTypography.cardHeading,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeBorder,
          side: BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.cyanAction,
        unselectedItemColor: AppColors.textMuted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceSubtle,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTypography.caption.copyWith(
            color: states.contains(WidgetState.selected)
                ? AppColors.cyanAction
                : AppColors.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.cyanAction
                : AppColors.textMuted,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.sectionHeading,
        contentTextStyle: AppTypography.body,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.borderSubtle,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: AppTypography.body,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorder),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.skyPrimary,
        headerForegroundColor: AppColors.travelNavy,
        dayForegroundColor: WidgetStatePropertyAll(AppColors.darkNavy),
        todayForegroundColor: WidgetStatePropertyAll(AppColors.cyanAction),
        todayBorder: BorderSide(color: AppColors.cyanAction),
        yearForegroundColor: WidgetStatePropertyAll(AppColors.darkNavy),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: AppColors.darkNavy),
      primaryIconTheme: IconThemeData(color: AppColors.darkNavy),
      listTileTheme: ListTileThemeData(
        textColor: AppColors.darkNavy,
        iconColor: AppColors.textMuted,
        tileColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.cyanAction,
        linearTrackColor: AppColors.surfaceSubtle,
        circularTrackColor: AppColors.surfaceSubtle,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brightness == Brightness.dark
            ? AppColors.surfaceSubtle
            : AppColors.travelNavy,
        contentTextStyle: AppTypography.body.copyWith(color: Colors.white),
        actionTextColor: AppColors.cyanAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorder),
      ),
      // Strip default Material splash/ripple effects from custom designs.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.deepTurquoise,
        selectionColor: AppColors.primaryTurquoise.withValues(alpha: 0.28),
        selectionHandleColor: AppColors.deepTurquoise,
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStatePropertyAll(AppColors.textMuted),
          textStyle: WidgetStatePropertyAll(AppTypography.body),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(AppColors.skyPrimary),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          side: WidgetStatePropertyAll(
            BorderSide(color: AppColors.borderSubtle),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
          ),
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(AppRadius.pill),
        thickness: const WidgetStatePropertyAll(4),
        thumbColor: WidgetStatePropertyAll(
          AppColors.darkNavy.withValues(alpha: 0.25),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.base,
        ),
        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
        border: OutlineInputBorder(
          borderRadius: AppRadius.largeBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.largeBorder,
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.largeBorder,
          borderSide: BorderSide(color: AppColors.primaryTurquoise, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.largeBorder,
          borderSide: BorderSide(color: AppColors.error),
        ),
      ),
      pageTransitionsTheme: pageTransitions,
    );
    AppColors.activeBrightness = previousBrightness;
    return themeData;
  }
}
