import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../l10n/heritage_localizations.dart';

/// Private bytes only: no public/signed URL or disk export is created by the UI.
class PrivateAudioControls extends StatefulWidget {
  const PrivateAudioControls({
    required this.bytes,
    required this.mime,
    super.key,
  });
  final Uint8List bytes;
  final String mime;
  @override
  State<PrivateAudioControls> createState() => _PrivateAudioControlsState();
}

class _PrivateAudioControlsState extends State<PrivateAudioControls> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _subscription;
  bool _playing = false, _busy = false, _failed = false;
  Future<void> _toggle() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (_player == null) {
        _player = AudioPlayer();
        _subscription = _player!.onPlayerStateChanged.listen(
          (state) {
            if (mounted) {
              setState(() => _playing = state == PlayerState.playing);
            }
          },
          onError: (Object _) {
            if (mounted) setState(() => _failed = true);
          },
        );
      }
      if (_playing) {
        await _player!.pause();
      } else {
        await _player!.play(BytesSource(widget.bytes, mimeType: widget.mime));
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_player?.dispose().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton(
        onPressed: _busy ? null : _toggle,
        child: HeritageText(
          _playing ? 'Pause private audio' : 'Play private audio',
        ),
      ),
      if (_failed)
        const HeritageText(
          'The private audio could not be played on this device.',
        ),
    ],
  );
}
