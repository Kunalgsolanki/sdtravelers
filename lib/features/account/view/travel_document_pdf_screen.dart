import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../services/travel_document_pdf_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../models/account_models.dart';

class TravelDocumentPdfScreen extends StatelessWidget {
  const TravelDocumentPdfScreen({
    super.key,
    required this.document,
    this.previewBytes,
  });

  final TravelDocument document;
  final Uint8List? previewBytes;

  @override
  Widget build(BuildContext context) {
    final filePath = document.filePath;
    if (filePath == null && previewBytes == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(document.type, style: AppTypography.cardHeading),
        ),
        body: const Center(child: Text('No PDF is attached to this document.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          document.fileName ?? document.type,
          style: AppTypography.cardHeading,
        ),
      ),
      body: PdfPreview(
        build: (_) {
          final bytes = previewBytes;
          if (bytes != null) return bytes;
          return TravelDocumentPdfService().read(filePath!);
        },
        allowPrinting: false,
        allowSharing: false,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        useActions: false,
        scrollViewDecoration: BoxDecoration(color: AppColors.background),
        pdfPreviewPageDecoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.inkNavy.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        loadingWidget: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: CircularProgressIndicator(),
          ),
        ),
        onError: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'Could not open this PDF: $error',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ),
      ),
    );
  }
}
