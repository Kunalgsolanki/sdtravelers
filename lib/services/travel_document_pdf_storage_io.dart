import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'travel_document_pdf_file.dart';

Future<void> ensureSupported() async {}

Future<StoredTravelDocumentPdf> store(
  PlatformFile picked,
  String documentId,
) async {
  final bytes = await picked.readAsBytes();
  if (!_isPdf(bytes)) {
    throw const FormatException('The selected file is not a valid PDF.');
  }

  final directory = await _documentDirectory();
  final safeId = documentId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final path =
      '${directory.path}${Platform.pathSeparator}'
      '${safeId}_${DateTime.now().microsecondsSinceEpoch}.pdf';
  await File(path).writeAsBytes(bytes, flush: true);
  return StoredTravelDocumentPdf(path: path, fileName: picked.name);
}

Future<Uint8List> read(String path) async {
  final file = await _fileInDocumentDirectory(path);
  final bytes = await file.readAsBytes();
  if (!_isPdf(bytes)) {
    throw const FormatException('The saved file is not a valid PDF.');
  }
  return bytes;
}

Future<void> delete(String path) async {
  final file = await _fileInDocumentDirectory(path);
  if (await file.exists()) await file.delete();
}

Future<Directory> _documentDirectory() async {
  final appDirectory = await getApplicationDocumentsDirectory();
  final directory = Directory(
    '${appDirectory.path}${Platform.pathSeparator}travel_documents',
  );
  await directory.create(recursive: true);
  return directory;
}

Future<File> _fileInDocumentDirectory(String path) async {
  final directory = await _documentDirectory();
  final file = File(path).absolute;
  final parentPath = file.parent.path;
  final directoryPath = directory.absolute.path;
  final isWindows = Platform.isWindows;
  final parentMatches = isWindows
      ? parentPath.toLowerCase() == directoryPath.toLowerCase()
      : parentPath == directoryPath;
  if (!parentMatches) {
    throw ArgumentError.value(path, 'path', 'Not an app-stored PDF.');
  }
  return file;
}

bool _isPdf(Uint8List bytes) {
  return bytes.length >= 5 &&
      ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-';
}
