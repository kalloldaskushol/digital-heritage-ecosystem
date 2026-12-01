import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<bool> saveCertificate(Uint8List bytes, String name) async {
  final url = web.URL.createObjectURL(
    web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'application/pdf')),
  );
  try {
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    web.document.body!.append(anchor);
    anchor.click();
    anchor.remove();
    // Keep the blob alive long enough for the browser download to consume it.
    await Future<void>.delayed(const Duration(seconds: 1));
    return true;
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
