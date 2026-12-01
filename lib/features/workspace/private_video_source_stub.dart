import 'dart:typed_data';
import 'private_video_handle.dart';

Future<PrivateVideoHandle> createPrivateVideoSource(
  Uint8List bytes,
  String mime,
) => Future.error(UnsupportedError('Video playback is unavailable.'));
