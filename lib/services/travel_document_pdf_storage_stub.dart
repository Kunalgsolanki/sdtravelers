import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'travel_document_pdf_file.dart';

Future<void> ensureSupported() async {
  throw UnsupportedError(
    'Travel document PDF storage is not available on this platform.',
  );
}

Future<StoredTravelDocumentPdf> store(
  PlatformFile picked,
  String documentId,
) async {
  await ensureSupported();
  throw StateError('PDF storage should be unreachable on this platform.');
}

Future<Uint8List> read(String path) async {
  await ensureSupported();
  throw StateError('PDF reading should be unreachable on this platform.');
}

Future<void> delete(String path) async {}
