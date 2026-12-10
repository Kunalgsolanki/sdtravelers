import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';
import '../utils/constants.dart';

/// Preloads bundled images and Google Fonts during Splash to avoid pop-in.
class AssetPreloadService {
  Future<void> preloadAll(BuildContext context) async {
    final imageFutures = AppConstants.preloadAssets.map(
      (path) => precacheImage(AssetImage(path), context).catchError((_) {}),
    );

    final fontFuture = GoogleFonts.pendingFonts(AppTypography.preloadStyles)
        .timeout(const Duration(milliseconds: 900))
        .then<void>((_) {})
        .catchError((_) {});

    await Future.wait([...imageFutures, fontFuture]);
  }
}
