import 'package:material_ui/material_ui.dart';

/// Centralized color tokens aligned with the SD Travelers website
/// (`sd-travels-pied.vercel.app`) & mobile glass system.
abstract final class AppColors {
  static Brightness activeBrightness = Brightness.light;

  static Color _adaptive(Color light, Color dark) =>
      activeBrightness == Brightness.dark ? dark : light;

  // 2026 SD Travelers cyan accent
  static const Color cyanAccent = Color(0xFF20C9E8);
  static const Color cyanAction = Color(0xFF00A6C4);
  static const Color travelNavy = Color(0xFF123B4A);
  static Color get travelMist =>
      _adaptive(const Color(0xFFF7FAFA), const Color(0xFF111B2A));

  // Primary Sky / Ocean Blue (Website Brand)
  static const Color skyPrimary = Color(0xFF0284C7);
  static const Color skyBright = Color(0xFF0EA5E9);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color indigoVerified = Color(0xFF4F46E5);
  static const Color deepOcean = Color(0xFF1E3A8A);

  // Dark Hero & Header Navy
  static const Color heroNavy = Color(0xFF071124);
  static const Color heroNavyDeep = Color(0xFF071022);
  static Color get inkNavy =>
      _adaptive(const Color(0xFF0F172A), const Color(0xFFF1F5F9));
  static Color get slateDark =>
      _adaptive(const Color(0xFF1E293B), const Color(0xFFCBD5E1));

  // Legacy-compatible Brand Aliases mapped to the Website Palette
  static const Color primaryTurquoise = skyBright;
  static const Color deepTurquoise = skyPrimary;

  // Warm Promotional / CTA Accents
  static const Color primaryOrange = Color(0xFFF59E0B);
  static const Color deepOrange = Color(0xFFEA580C);

  // Neutrals & Surfaces (Figma Ice-Blue + Clean White Cards)
  static Color get darkNavy => inkNavy;
  static const Color figmaNavBg = Color(0xFF0C1A2E);
  static Color get figmaPillSelected =>
      _adaptive(const Color(0xFFCDE6F7), const Color(0xFF18344A));
  static Color get figmaSandTint =>
      _adaptive(const Color(0xFFEBE2D1), const Color(0xFF302B22));
  static Color get figmaSkyTint =>
      _adaptive(const Color(0xFFD7E8F5), const Color(0xFF162B42));
  static Color get bodyText =>
      _adaptive(const Color(0xFF1D1D1F), const Color(0xFFE2E8F0));
  static Color get textMuted =>
      _adaptive(const Color(0xFF64748B), const Color(0xFF9AAAC0));
  static Color get textSubtle =>
      _adaptive(const Color(0xFF6E6E73), const Color(0xFF9AAAC0));
  static Color get background =>
      _adaptive(const Color(0xFFF3F6FA), const Color(0xFF0B1220));
  static const Color splashBackground = Color(0xFFF0F9FF);
  static Color get surface =>
      _adaptive(const Color(0xFFFFFFFF), const Color(0xFF111B2A));
  static Color get surfaceSubtle =>
      _adaptive(const Color(0xFFF8FAFC), const Color(0xFF182437));
  static Color get borderSubtle =>
      _adaptive(const Color(0xFFE2E8F0), const Color(0xFF2B3A50));
  static Color get indicatorInactive =>
      _adaptive(const Color(0xFFCBD5E1), const Color(0xFF46566D));

  // Light & Dark Glassmorphism Overlays
  static Color get glassFill =>
      _adaptive(const Color(0xCCFFFFFF), const Color(0xCC111B2A));
  static Color get glassFillStrong =>
      _adaptive(const Color(0xEBFFFFFF), const Color(0xEB111B2A));
  static Color get glassBorder =>
      _adaptive(const Color(0xB3FFFFFF), const Color(0x334A5A70));
  static const Color darkGlassFill = Color(0xB3071022); // #071022 @ 70%
  static const Color darkGlassBorder = Color(0x26FFFFFF); // white @ 15%
  static Color get turquoiseTint =>
      _adaptive(const Color(0x1A0EA5E9), const Color(0x3310A5C7));
  static const Color orangeTint = Color(0x1AEA580C);

  // Semantic Feedback States
  static const Color success = Color(0xFF059669);
  static Color get successBg =>
      _adaptive(const Color(0xFFECFDF5), const Color(0xFF0D2D26));
  static Color get successTint =>
      _adaptive(const Color(0xFFD1FAE5), const Color(0xFF124336));
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color urgent = Color(0xFFE11D48);
  static Color get errorTint =>
      _adaptive(const Color(0xFFFFE4E6), const Color(0xFF3A1F2A));
  static const Color info = skyPrimary;
  static const Color whatsappGreen = Color(0xFF25D366);

  // Web Spec Surfaces & Frosted Header
  static Color get cardBorder =>
      _adaptive(const Color(0x14000000), const Color(0x334A5A70));
  static Color get inputPanel =>
      _adaptive(const Color(0xFFFBFBFD), const Color(0xFF182437));
  static const Color headerFrosted = Color(0xEB071022);

  // Airline accents, keyed by IATA code
  static const Map<String, Color> airline = <String, Color>{
    '6E': Color(0xFF0052CC), // IndiGo
    'AI': Color(0xFFDC2626), // Air India
    'QP': Color(0xFFEA580C), // Akasa Air
    'IX': Color(0xFFB91C1C), // Air India Express
    'SG': Color(0xFFB91C1C), // SpiceJet
  };
}
