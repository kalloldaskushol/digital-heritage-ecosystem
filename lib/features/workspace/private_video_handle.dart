import 'package:video_player/video_player.dart';

/// Owns the player and its private local source. Never a public Storage URL.
class PrivateVideoHandle {
  PrivateVideoHandle(this.controller, this.releaseSource);
  final VideoPlayerController controller;
  final Future<void> Function() releaseSource;
  bool _disposed = false;
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await controller.dispose();
    } finally {
      await releaseSource();
    }
  }
}
