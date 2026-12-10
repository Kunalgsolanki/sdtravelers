import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'travel_document_pdf_file.dart';
import 'travel_document_pdf_storage_stub.dart'
    if (dart.library.io) 'travel_document_pdf_storage_io.dart'
    as storage;

class TravelDocumentPdfService {
  Future<PlatformFile?> pickPdf() async {
    await storage.ensureSupported();
    return FilePicker.pickFile(
      dialogTitle: 'Choose a travel document PDF',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
  }

  Future<StoredTravelDocumentPdf> storePickedPdf(
    PlatformFile picked,
    String documentId,
  ) => storage.store(picked, documentId);

  Future<Uint8List> read(String path) => storage.read(path);

  Future<void> delete(String path) => storage.delete(path);
}
