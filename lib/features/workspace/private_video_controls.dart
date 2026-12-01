import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../l10n/heritage_localizations.dart';
import 'private_video_handle.dart';
import 'private_video_source.dart';

typedef PrivateVideoFactory =
    Future<PrivateVideoHandle> Function(Uint8List, String);

/// Only receives bytes after authenticated download and file-integrity checks.
/// Playback is explicit, pauses on backgrounding, and releases its local source.
class PrivateVideoControls extends StatefulWidget {
  const PrivateVideoControls({
    required this.bytes,
    required this.mime,
    required this.description,
    this.createSource = createPrivateVideoSource,
    super.key,
  });
  final Uint8List bytes;
  final String mime, description;
  final PrivateVideoFactory createSource;
  @override
  State<PrivateVideoControls> createState() => _PrivateVideoControlsState();
}

class _PrivateVideoControlsState extends State<PrivateVideoControls>
    with WidgetsBindingObserver {
  PrivateVideoHandle? _handle;
  bool _busy = false, _failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (_handle == null) {
        final handle = await widget.createSource(widget.bytes, widget.mime);
        if (!mounted) {
          await handle.dispose();
          return;
        }
        _handle = handle;
        handle.controller.addListener(_changed);
        await handle.controller.initialize().timeout(
          const Duration(seconds: 20),
        );
      }
      if (!mounted) return;
      final controller = _handle!.controller;
      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        if (controller.value.position >= controller.value.duration) {
          await controller.seekTo(Duration.zero);
        }
        await controller.play();
      }
    } on Object {
      final handle = _handle;
      _handle = null;
      handle?.controller.removeListener(_changed);
      try {
        await handle?.dispose();
      } on Object {
        /* Keep retry available. */
      }
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_handle?.controller.pause().catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _handle?.controller.removeListener(_changed);
    unawaited(_handle?.dispose().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _handle?.controller;
    final value = controller?.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value?.isInitialized == true)
          Semantics(
            label: widget.description,
            child: AspectRatio(
              aspectRatio: value!.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
              child: VideoPlayer(controller!),
            ),
          ),
        OutlinedButton(
          onPressed: _busy ? null : _toggle,
          child: HeritageText(
            _busy
                ? 'Loading private video…'
                : value?.isPlaying == true
                ? 'Pause private video'
                : 'Play private video',
          ),
        ),
        if (_failed || value?.hasError == true)
          const HeritageText(
            'The private video could not be played on this device. Try MP4 (H.264/AAC) or WebM.',
          ),
      ],
    );
  }
}
