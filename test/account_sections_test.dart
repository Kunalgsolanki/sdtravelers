import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_i18n;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sdtravelers/app/routes.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/features/account/controller/account_controller.dart';
import 'package:sdtravelers/features/auth/controller/auth_controller.dart';
import 'package:sdtravelers/models/account_models.dart';
import 'package:sdtravelers/models/user_model.dart';
import 'package:sdtravelers/screens/tabs/account_tab_screen.dart';
import 'package:sdtravelers/theme/app_theme.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  tearDown(() {
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  test('light and dark themes preserve their existing palettes', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    expect(light.scaffoldBackgroundColor, const Color(0xFFF3F6FA));
    expect(light.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(light.colorScheme.onSurface, const Color(0xFF0F172A));
    expect(dark.scaffoldBackgroundColor, const Color(0xFF0B1220));
    expect(dark.colorScheme.surface, const Color(0xFF111B2A));
    expect(dark.colorScheme.onSurface, const Color(0xFFF1F5F9));
    expect(light.colorScheme.primary, const Color(0xFF0284C7));
    expect(dark.colorScheme.secondary, const Color(0xFFEA580C));
  });

  testWidgets('Material UI widgets support the Hindi locale', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('hi'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          // ignore: deprecated_member_use
          flutter_i18n.GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('hi')],
        home: const Scaffold(body: TextField()),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  test('account data and preferences survive a controller restart', () async {
    final controller = AccountController();
    await controller.load();

    await controller.saveTraveller(
      const SavedTraveller(
        id: 'traveller-1',
        fullName: 'Aarav Kumar',
        phone: '+919876543210',
        email: 'aarav@example.com',
        relationship: 'Self',
      ),
    );
    await controller.saveDocument(
      const TravelDocument(
        id: 'document-1',
        type: 'Passport',
        holderName: 'Aarav Kumar',
        expiryDate: '2030-01-01',
        filePath: r'C:\app\travel_documents\passport.pdf',
        fileName: 'passport.pdf',
      ),
    );
    await controller.savePriceAlert(
      const PriceAlert(
        id: 'alert-1',
        origin: 'Delhi',
        destination: 'Goa',
        targetPrice: 12000,
        currencyCode: 'USD',
      ),
    );
    await controller.savePreferences(
      const AccountPreferences(
        languageCode: 'hi',
        currencyCode: 'USD',
        themeMode: 'dark',
      ),
    );

    final restored = AccountController();
    await restored.load();

    expect(restored.travellers.single.fullName, 'Aarav Kumar');
    expect(restored.documents.single.type, 'Passport');
    expect(
      restored.documents.single.filePath,
      r'C:\app\travel_documents\passport.pdf',
    );
    expect(restored.documents.single.fileName, 'passport.pdf');
    expect(restored.priceAlerts.single.targetPrice, 12000);
    expect(restored.priceAlerts.single.currencyCode, 'USD');
    expect(restored.preferences.value.languageCode, 'hi');
    expect(restored.preferences.value.currencyCode, 'USD');
    expect(restored.preferences.value.themeMode, 'dark');
  });

  test('removing saved account data persists the removal', () async {
    final controller = AccountController();
    await controller.load();
    await controller.saveTraveller(
      const SavedTraveller(
        id: 'traveller-1',
        fullName: 'Aarav Kumar',
        phone: '',
        email: '',
        relationship: 'Self',
      ),
    );

    await controller.removeTraveller('traveller-1');

    final restored = AccountController();
    await restored.load();
    expect(restored.travellers, isEmpty);
  });

  testWidgets('account section rows open their destination screens', (
    tester,
  ) async {
    Get.put<AuthController>(
      AuthController(
        initialUser: const AuthUser(
          phone: '+919876543210',
          fullName: 'Aarav Kumar',
          email: 'aarav@example.com',
        ),
      ),
    );
    AccountBinding().dependencies();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          // ignore: deprecated_member_use
          flutter_i18n.GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: const AccountTabScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    final travellers = find.text('Saved travellers');
    await tester.ensureVisible(travellers);
    await tester.tap(travellers);
    await tester.pumpAndSettle();

    expect(find.text('No saved travellers yet'), findsOneWidget);
  });

  testWidgets('empty travel document fields show validation errors', (
    tester,
  ) async {
    Get.put<AuthController>(
      AuthController(
        initialUser: const AuthUser(
          phone: '+919876543210',
          fullName: 'Aarav Kumar',
          email: 'aarav@example.com',
        ),
      ),
    );
    AccountBinding().dependencies();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          // ignore: deprecated_member_use
          flutter_i18n.GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: const AccountTabScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    final documents = find.text('Travel documents');
    await tester.ensureVisible(documents);
    await tester.tap(documents);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add document'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the document holder name'), findsOneWidget);
    expect(find.text('Attach a PDF to continue'), findsOneWidget);
    expect(find.text('Add travel document'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
