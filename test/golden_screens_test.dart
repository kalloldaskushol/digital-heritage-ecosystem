import 'localized_test_support.dart';

import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'golden_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog goldenCatalog;

  setUpAll(() async {
    await loadGoldenFonts();
    goldenCatalog = await FixtureHeritageRepository().loadCatalog();
  });

  Future<void> capture(
    WidgetTester tester,
    String route,
    String filename, {
    Size size = const Size(390, 844),
    double? scrollFraction,
    double textScale = 1,
    String language = 'en',
    bool seedWorkspace = false,
    Future<void> Function()? configure,
  }) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    if (seedWorkspace) {
      await tester.runAsync(() async {
        await PreferencesBookmarkStore().save(goldenCatalog.savableIds);
        await PreferencesContributionDraftStore().save(
          goldenCatalog.contribution.defaultDraft.copyWith(
            title: 'Local field notes · বাংলা',
          ),
        );
      });
    }
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (language == 'en')
            englishLocaleOverride
          else
            localeProvider.overrideWith(BanglaTestLocale.new),
          catalogProvider.overrideWith((ref) => goldenCatalog),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
    await settleGoldenScreen(
      tester,
      goldenCatalog,
      ready: () async {
        await container.read(catalogProvider.future);
        await container.read(bookmarksProvider.notifier).ready;
        await container.read(savedDraftProvider.future);
      },
    );
    if (configure != null) await configure();
    if (scrollFraction != null) {
      final verticalScrollable = find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first;
      final scrollable = tester.state<ScrollableState>(verticalScrollable);
      scrollable.position.jumpTo(
        scrollable.position.maxScrollExtent * scrollFraction,
      );
      await tester.pumpAndSettle();
    }
    await settleGoldenScreen(tester, goldenCatalog);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$filename.png'),
    );
  }

  tearDown(() {
    appRouter.go('/');
  });

  testWidgets('mobile Explore golden', (tester) async {
    await capture(tester, '/', 'explore_mobile');
  });

  testWidgets('mobile Places golden', (tester) async {
    await capture(tester, '/places', 'places_mobile');
  });

  testWidgets('mobile dossier golden', (tester) async {
    await capture(
      tester,
      '/places/prithimpasha-zamindar-bari',
      'dossier_mobile',
    );
  });

  testWidgets('mobile Add golden', (tester) async {
    await capture(tester, '/add', 'add_mobile');
  });

  for (final code in ['en', 'bn']) {
    for (final (legacy, fallback) in [
      ('/image-credits', '/'),
      ('/request-admin', '/profile'),
    ]) {
      testWidgets('retired $legacy $code redirects instead of a golden', (
        tester,
      ) async {
        appRouter.go('$legacy?legacy=1');
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              if (code == 'en')
                englishLocaleOverride
              else
                localeProvider.overrideWith(BanglaTestLocale.new),
              catalogProvider.overrideWith((ref) => goldenCatalog),
            ],
            child: const DigitalHeritageApp(),
          ),
        );
        await tester.pumpAndSettle();
        await settleGoldenScreen(tester, goldenCatalog);
        expect(appRouter.routeInformationProvider.value.uri.path, fallback);
        expect(find.byKey(const Key('request-submit')), findsNothing);
        expect(find.text('Image credits & media rights'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('tablet Places golden', (tester) async {
    await capture(
      tester,
      '/places',
      'places_tablet',
      size: const Size(820, 1180),
    );
  });

  testWidgets('desktop Explore golden', (tester) async {
    await capture(tester, '/', 'explore_desktop', size: const Size(1280, 900));
  });

  testWidgets('wide phone Explore golden', (tester) async {
    await capture(
      tester,
      '/',
      'explore_wide_phone',
      size: const Size(540, 870),
    );
  });

  testWidgets('narrow phone Explore golden', (tester) async {
    await capture(
      tester,
      '/',
      'explore_narrow_phone',
      size: const Size(320, 780),
    );
  });

  testWidgets('narrow dossier at 200 percent text golden', (tester) async {
    await capture(
      tester,
      '/places/prithimpasha-zamindar-bari',
      'dossier_narrow_text_200',
      size: const Size(320, 780),
      textScale: 2,
    );
  });

  const longScreens = <(String, String)>[
    ('explore', '/'),
    ('places', '/places'),
    ('dossier', '/places/prithimpasha-zamindar-bari'),
    ('add', '/add'),
  ];
  for (final screen in longScreens) {
    for (final position in <(String, double?)>[
      ('top', null),
      ('middle', .5),
      ('bottom', 1),
    ]) {
      testWidgets('Bangla ${screen.$1} ${position.$1} golden', (tester) async {
        await capture(
          tester,
          screen.$2,
          '${screen.$1}_bn_mobile_${position.$1}',
          language: 'bn',
          scrollFraction: position.$2,
        );
      });
    }
    testWidgets('mobile ${screen.$1} middle golden', (tester) async {
      await capture(
        tester,
        screen.$2,
        '${screen.$1}_mobile_middle',
        scrollFraction: .5,
      );
    });

    testWidgets('mobile ${screen.$1} bottom golden', (tester) async {
      await capture(
        tester,
        screen.$2,
        '${screen.$1}_mobile_bottom',
        scrollFraction: 1,
      );
    });
  }
  const partTwoScreens = <(String, String)>[
    ('food', '/food'),
    ('culture', '/culture'),
    ('gopal', '/food/gopal-mishty-ghor-sylhet'),
    ('dhamail', '/culture/sylheti-dhamail'),
    ('shah_jalal', '/places/shah-jalal-dargah-complex'),
    ('ali_amjad', '/places/ali-amjad-clock-keane-bridge'),
    ('irabati', '/places/irabati-panthashala'),
  ];
  for (final screen in partTwoScreens) {
    for (final language in ['en', 'bn']) {
      testWidgets('Part 2 ${screen.$1} $language top golden', (tester) async {
        await capture(
          tester,
          screen.$2,
          'part2_${screen.$1}_${language}_mobile_top',
          language: language,
        );
      });
      if (partTwoScreens.indexOf(screen) < 4) {
        for (final position in [('middle', .5), ('bottom', 1.0)]) {
          testWidgets('Part 2 ${screen.$1} $language ${position.$1} golden', (
            tester,
          ) async {
            await capture(
              tester,
              screen.$2,
              'part2_${screen.$1}_${language}_mobile_${position.$1}',
              language: language,
              scrollFraction: position.$2,
            );
          });
        }
      }
    }
  }
  for (final variant in <(String, String, Size, String)>[
    ('food', '/food', Size(540, 870), 'en'),
    ('culture', '/culture', Size(820, 1180), 'bn'),
    ('gopal', '/food/gopal-mishty-ghor-sylhet', Size(1280, 900), 'en'),
    ('dhamail', '/culture/sylheti-dhamail', Size(1280, 900), 'bn'),
    ('shah_jalal', '/places/shah-jalal-dargah-complex', Size(820, 1180), 'en'),
    ('irabati', '/places/irabati-panthashala', Size(540, 870), 'bn'),
  ]) {
    testWidgets('Part 2 ${variant.$1} ${variant.$4} wide golden', (
      tester,
    ) async {
      await capture(
        tester,
        variant.$2,
        'part2_${variant.$1}_${variant.$4}_wide',
        size: variant.$3,
        language: variant.$4,
      );
    });
  }

  const partThreeScreens = <(String, String)>[
    ('saved', '/registry'),
    ('submissions', '/my-submissions'),
    ('status', '/submission-status'),
    ('profile', '/profile'),
    ('auth', '/auth'),
  ];
  for (final screen in partThreeScreens) {
    for (final language in ['en', 'bn']) {
      for (final position in [('top', 0.0), ('middle', .5), ('bottom', 1.0)]) {
        testWidgets('Part 3 ${screen.$1} $language ${position.$1} golden', (
          tester,
        ) async {
          await capture(
            tester,
            screen.$2,
            'part3_${screen.$1}_${language}_${position.$1}',
            language: language,
            scrollFraction: position.$2,
          );
        });
      }
    }
    testWidgets('Part 3 ${screen.$1} wide golden', (tester) async {
      final index = partThreeScreens.indexOf(screen);
      await capture(
        tester,
        screen.$2,
        'part3_${screen.$1}_wide',
        language: index.isEven ? 'bn' : 'en',
        size: [
          const Size(540, 870),
          const Size(820, 1180),
          const Size(1280, 900),
        ][index % 3],
      );
    });
  }
  for (final language in ['en', 'bn']) {
    testWidgets('Part 3 populated saved $language golden', (tester) async {
      await capture(
        tester,
        '/registry',
        'part3_saved_${language}_populated',
        language: language,
        seedWorkspace: true,
        scrollFraction: .4,
      );
    });
    testWidgets('Part 3 populated draft $language golden', (tester) async {
      await capture(
        tester,
        '/my-submissions',
        'part3_submissions_${language}_populated',
        language: language,
        seedWorkspace: true,
      );
    });
    for (final screen in [
      ('status', '/submission-status'),
      ('auth', '/auth'),
    ]) {
      testWidgets('Part 3 ${screen.$1} alternate $language golden', (
        tester,
      ) async {
        await capture(
          tester,
          screen.$2,
          'part3_${screen.$1}_${language}_alternate',
          language: language,
          configure: () async {
            await tester.ensureVisible(
              find.byKey(const Key('workspace-tab-1')),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('workspace-tab-1')));
            await tester.pumpAndSettle();
          },
          scrollFraction: .35,
        );
      });
    }
  }

  testWidgets('Bangla desktop dossier golden', (tester) async {
    await capture(
      tester,
      '/places/prithimpasha-zamindar-bari',
      'dossier_bn_desktop',
      language: 'bn',
      size: const Size(1280, 900),
    );
  });
  testWidgets('Bangla wide phone Add golden', (tester) async {
    await capture(
      tester,
      '/add',
      'add_bn_wide_phone',
      language: 'bn',
      size: const Size(540, 870),
    );
  });
}

class BanglaTestLocale extends LocaleController {
  @override
  Locale? build() => const Locale('bn');
}
