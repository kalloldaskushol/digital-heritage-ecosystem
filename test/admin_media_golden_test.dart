import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/admin_media.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog heritage;
  late AdminMediaCatalog media;
  setUpAll(() async {
    heritage = await FixtureHeritageRepository().loadCatalog();
    media = await FixtureAdminMediaRepository().load(heritage.images);
    for (final name in [
      'PlusJakartaSans',
      'NotoSerif',
      'NotoSerifBengali',
      'JetBrainsMono',
    ]) {
      await (FontLoader(
        name,
      )..addFont(rootBundle.load('assets/fonts/$name.ttf'))).load();
    }
  });
  Future<void> capture(
    WidgetTester tester,
    String route,
    String name,
    String language, {
    Size size = const Size(390, 844),
    double? fraction,
    bool empty = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => heritage),
        adminMediaProvider.overrideWith((ref) => media),
        localeProvider.overrideWith(() => _Locale(language)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      for (final image in heritage.images.values) {
        await precacheImage(
          AssetImage(image.assetPath),
          context,
          onError: (e, s) => Error.throwWithStackTrace(e, s!),
        );
      }
    });
    await tester.pumpAndSettle();
    if (empty) {
      await tester.enterText(
        find.byKey(const Key('media-search')),
        'no-photograph-123',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }
    if (fraction != null) {
      final scroll = find
          .descendant(
            of: find.byKey(const Key('admin-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      final state = tester.state<ScrollableState>(scroll);
      state.position.jumpTo(state.position.maxScrollExtent * fraction);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/part4c_$name.png'),
    );
  }

  const library = '/admin/media-library';
  for (final language in ['en', 'bn']) {
    for (final (name, route) in [
      ('gallery', library),
      ('detail', '$library/prithimpashaZamindarBari'),
    ]) {
      for (final (position, fraction) in <(String, double?)>[
        ('top', null),
        ('middle', .5),
        ('bottom', 1),
      ]) {
        testWidgets('Part 4C $name $language $position golden', (tester) async {
          await capture(
            tester,
            route,
            '${name}_${language}_$position',
            language,
            fraction: fraction,
          );
        });
      }
      for (final (label, size) in [
        ('wide_phone', Size(540, 870)),
        ('tablet', Size(820, 1180)),
        ('desktop', Size(1280, 900)),
      ]) {
        testWidgets('Part 4C $name $language $label golden', (tester) async {
          await capture(
            tester,
            route,
            '${name}_${language}_$label',
            language,
            size: size,
          );
        });
      }
    }
    for (final (name, key) in [
      ('food', 'gopalMishtyGhor'),
      ('evidence', 'jaintapurMegaliths'),
    ]) {
      for (final (position, fraction) in <(String, double?)>[
        ('top', null),
        ('bottom', 1),
      ]) {
        testWidgets('Part 4C $name $language $position golden', (tester) async {
          await capture(
            tester,
            '$library/$key',
            '${name}_${language}_$position',
            language,
            fraction: fraction,
          );
        });
      }
    }
    testWidgets('Part 4C unknown $language golden', (tester) async {
      await capture(tester, '$library/unknown', 'unknown_$language', language);
    });
    testWidgets('Part 4C empty $language golden', (tester) async {
      await capture(tester, library, 'empty_$language', language, empty: true);
    });
  }
}
