import 'dart:async';
import 'package:digital_heritage_app/features/workspace/private_video_controls.dart';
import 'package:digital_heritage_app/features/workspace/private_video_handle.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'contribution_test_support.dart';

// Player-intent fixture, not a video decoder or device playback certification.
class _Controller extends VideoPlayerController {
  _Controller() : super.asset('private-test');
  bool disposed = false;
  @override
  Future<void> initialize() async => value = value.copyWith(
    duration: const Duration(seconds: 4),
    size: const Size(160, 90),
    isInitialized: true,
  );
  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);
  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);
  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);
  @override
  Future<void> dispose() async {
    disposed = true;
    await super.dispose();
  }
}

void main() {
  for (final language in ['en', 'bn']) {
    testWidgets(
      'private video $language: explicit play/pause, lifecycle pause and source cleanup',
      (tester) async {
        final controller = _Controller();
        var created = 0, released = 0;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: PrivateVideoControls(
                  bytes: mp4Bytes(),
                  mime: 'video/mp4',
                  description: 'Literal video description',
                  createSource: (bytes, mime) async {
                    created++;
                    expect(bytes, mp4Bytes());
                    expect(mime, 'video/mp4');
                    return PrivateVideoHandle(controller, () async {
                      released++;
                    });
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(created, 0);
        final play = language == 'en'
            ? 'Play private video'
            : 'ব্যক্তিগত ভিডিও চালান';
        final pause = language == 'en'
            ? 'Pause private video'
            : 'ব্যক্তিগত ভিডিও বিরতি দিন';
        await tester.tap(find.text(play));
        await tester.pumpAndSettle();
        expect(created, 1);
        expect(controller.value.isPlaying, true);
        expect(find.byType(VideoPlayer), findsOneWidget);
        await tester.tap(find.text(pause));
        await tester.pumpAndSettle();
        expect(controller.value.isPlaying, false);
        await tester.tap(find.text(play));
        await tester.pumpAndSettle();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pumpAndSettle();
        expect(controller.value.isPlaying, false);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        expect(controller.disposed, true);
        expect(released, 1);
      },
    );
  }
  testWidgets('playback errors show safe feedback and permit a fresh retry', (
    tester,
  ) async {
    var attempts = 0;
    final controller = _Controller();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PrivateVideoControls(
              bytes: mp4Bytes(),
              mime: 'video/mp4',
              description: 'Test clip',
              createSource: (_, _) async {
                if (++attempts == 1) throw StateError('private details');
                return PrivateVideoHandle(controller, () async {});
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Play private video'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be played'), findsOneWidget);
    expect(find.textContaining('private details'), findsNothing);
    await tester.tap(find.text('Play private video'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Pause private video'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'leaving while the private source loads releases the late result',
    (tester) async {
      final pending = Completer<PrivateVideoHandle>();
      final controller = _Controller();
      var released = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: PrivateVideoControls(
                bytes: mp4Bytes(),
                mime: 'video/mp4',
                description: 'Test clip',
                createSource: (_, _) => pending.future,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Play private video'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      pending.complete(
        PrivateVideoHandle(controller, () async {
          released++;
        }),
      );
      await tester.pumpAndSettle();
      expect(controller.disposed, true);
      expect(released, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
