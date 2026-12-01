import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

Future<bool> saveCertificate(Uint8List bytes, String name) async {
  if (Platform.isAndroid) {
    return await const MethodChannel(
          'digitalheritage/certificates',
        ).invokeMethod<bool>('savePdf', {'bytes': bytes, 'name': name}) ??
        false;
  }
  final destination = await getSaveLocation(
    suggestedName: name,
    acceptedTypeGroups: [
      const XTypeGroup(label: 'PDF', extensions: ['pdf']),
    ],
  );
  if (destination == null) return false;
  await XFile.fromData(
    bytes,
    name: name,
    mimeType: 'application/pdf',
  ).saveTo(destination.path);
  return true;
}
