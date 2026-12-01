import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'private_video_handle.dart';

Future<PrivateVideoHandle> createPrivateVideoSource(
  Uint8List bytes,
  String mime,
) async {
  // App-private temporary storage, not the gallery/download folder. Delete on
  // player disposal; the OS may also clear cache left by a terminated process.
  final cache = await getTemporaryDirectory();
  final directory = await cache.createTemp('heritage-video-');
  try {
    final file = File(
      '${directory.path}/evidence.${mime == 'video/webm' ? 'webm' : 'mp4'}',
    );
    await file.writeAsBytes(bytes, flush: true);
    return PrivateVideoHandle(
      VideoPlayerController.file(file),
      () => directory.delete(recursive: true),
    );
  } on Object {
    await directory.delete(recursive: true);
    rethrow;
  }
}
