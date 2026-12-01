import 'dart:js_interop';
import 'dart:typed_data';
import 'package:video_player/video_player.dart';
import 'package:web/web.dart' as web;
import 'private_video_handle.dart';

Future<PrivateVideoHandle> createPrivateVideoSource(
  Uint8List bytes,
  String mime,
) async {
  // Browser-memory blob, never a signed/public URL or persistent browser store.
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
  final url = web.URL.createObjectURL(blob);
  return PrivateVideoHandle(
    VideoPlayerController.networkUrl(Uri.parse(url)),
    () async => web.URL.revokeObjectURL(url),
  );
}
