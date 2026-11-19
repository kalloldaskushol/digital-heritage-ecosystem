import 'localized_test_support.dart';
import 'dart:io';

import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/admin_review.dart';
import 'package:digital_heritage_app/data/admin_records.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog goldenCatalog;
  late AdminReviewCatalog goldenAdminCatalog;
  late AdminRecordsCatalog goldenRecordsCatalog;

  setUpAll(() async {
    for (final entry in <String, String>{
      'PlusJakartaSans': 'assets/fonts/PlusJakartaSans.ttf',
      'NotoSerif': 'assets/fonts/NotoSerif.ttf',
      'NotoSerifBengali': 'assets/fonts/NotoSerifBengali.ttf',
      'JetBrainsMono': 'assets/fonts/JetBrainsMono.ttf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
    final flutterCache = File(
      Platform.resolvedExecutable,
    ).parent.parent.parent.parent;
    final materialIconBytes = await File(
      '${flutterCache.path}${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf',
    ).readAsBytes();
    final materialIcons = FontLoader(
      'MaterialIcons',
    )..addFont(Future<ByteData>.value(ByteData.sublistView(materialIconBytes)));
    await materialIcons.load();
    goldenCatalog = await FixtureHeritageRepository().loadCatalog();
    goldenAdminCatalog = await FixtureAdminReviewRepository().load();
    goldenRecordsCatalog = await FixtureAdminRecordsRepository().load();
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
          adminReviewCatalogProvider.overrideWith((ref) => goldenAdminCatalog),
          adminRecordsProvider.overrideWith((ref) => goldenRecordsCatalog),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pump();
    // Decode local photography before capture instead of blessing a loading frame.
    await tester.runAsync(() async {
      final context = tester.element(find.byType(Scaffold).first);
      for (final image in goldenCatalog.images.values) {
        await precacheImage(
          AssetImage(image.assetPath),
          context,
          onError: (error, stack) => Error.throwWithStackTrace(error, stack!),
        );
      }
    });
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(seconds: 1));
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

  testWidgets('mobile credits golden', (tester) async {
    await capture(tester, '/image-credits', 'credits_mobile');
  });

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
    ('credits', '/image-credits'),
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
    ('request', '/request-admin'),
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

  const partFourScreens = <(String, String)>[
    ('dashboard', '/admin'),
    ('queue', '/admin/review-queue'),
    ('samples', '/admin/review-queue?preview=samples'),
    ('review_place', '/admin/review-queue/example-place'),
    ('review_food', '/admin/review-queue/example-food'),
    ('review_culture', '/admin/review-queue/example-culture'),
  ];
  for (final screen in partFourScreens) {
    for (final language in ['en', 'bn']) {
      testWidgets('Part 4A ${screen.$1} $language top golden', (tester) async {
        await capture(
          tester,
          screen.$2,
          'part4a_${screen.$1}_${language}_top',
          language: language,
        );
      });
      if (['dashboard', 'samples', 'review_place'].contains(screen.$1)) {
        for (final position in [('middle', .5), ('bottom', 1.0)]) {
          testWidgets('Part 4A ${screen.$1} $language ${position.$1} golden', (
            tester,
          ) async {
            await capture(
              tester,
              screen.$2,
              'part4a_${screen.$1}_${language}_${position.$1}',
              language: language,
              scrollFraction: position.$2,
            );
          });
        }
      }
    }
  }
  for (final (name, route, size, language) in const [
    ('dashboard_desktop', '/admin', Size(1280, 900), 'en'),
    (
      'samples_desktop',
      '/admin/review-queue?preview=samples',
      Size(1280, 900),
      'bn',
    ),
    (
      'review_desktop',
      '/admin/review-queue/example-place',
      Size(1280, 900),
      'en',
    ),
    ('dashboard_tablet', '/admin', Size(820, 1180), 'bn'),
    ('queue_wide_phone', '/admin/review-queue', Size(540, 870), 'en'),
    (
      'review_tablet',
      '/admin/review-queue/example-food',
      Size(820, 1180),
      'bn',
    ),
  ]) {
    testWidgets('Part 4A $name golden', (tester) async {
      await capture(
        tester,
        route,
        'part4a_$name',
        language: language,
        size: size,
      );
    });
  }
  Future<void> prepareDecision(
    WidgetTester tester,
    ReviewDecision decision, {
    bool confirm = true,
  }) async {
    await tester.enterText(
      find.byKey(const Key('review-feedback')),
      'Local review notes · বাংলা',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('review-check-0')));
    await tester.tap(find.byKey(const Key('review-check-0')));
    await tester.pumpAndSettle();
    final action = find.byKey(Key('review-decision-${decision.name}'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    if (confirm) {
      await tester.ensureVisible(find.byKey(const Key('review-confirm')));
      await tester.tap(find.byKey(const Key('review-confirm')));
      await tester.pumpAndSettle();
    }
  }

  for (final language in ['en', 'bn']) {
    for (final decision in ReviewDecision.values) {
      testWidgets('Part 4A ${decision.name} result $language golden', (
        tester,
      ) async {
        await capture(
          tester,
          '/admin/review-queue/example-place',
          'part4a_result_${decision.name}_$language',
          language: language,
          configure: () => prepareDecision(tester, decision),
        );
      });
    }
    testWidgets('Part 4A confirmation $language golden', (tester) async {
      await capture(
        tester,
        '/admin/review-queue/example-place',
        'part4a_confirmation_$language',
        language: language,
        configure: () =>
            prepareDecision(tester, ReviewDecision.changes, confirm: false),
      );
    });
    testWidgets('Part 4A evidence $language golden', (tester) async {
      await capture(
        tester,
        '/admin/review-queue/example-place',
        'part4a_evidence_$language',
        language: language,
        configure: () async {
          await tester.ensureVisible(find.byKey(const Key('evidence-photo')));
          await tester.tap(find.byKey(const Key('evidence-photo')));
          await tester.pumpAndSettle();
        },
      );
    });
    testWidgets('Part 4A menu $language golden', (tester) async {
      await capture(
        tester,
        '/admin',
        'part4a_menu_$language',
        language: language,
        configure: () async {
          await tester.tap(find.byKey(const Key('admin-menu-toggle')));
          await tester.pumpAndSettle();
        },
      );
    });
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
  const recordsRoute = '/admin/heritage-records';
  const recordEditRoute = '$recordsRoute/prithimpasha-zamindar-bari/edit';
  for (final language in ['en', 'bn']) {
    for (final (name, route) in [
      ('directory', recordsRoute),
      ('edit', recordEditRoute),
    ]) {
      for (final (position, fraction) in <(String, double?)>[
        ('top', null),
        ('middle', .5),
        ('bottom', 1),
      ]) {
        testWidgets('Part 4B $name $language $position golden', (tester) async {
          await capture(
            tester,
            route,
            'part4b_${name}_${language}_$position',
            language: language,
            scrollFraction: fraction,
          );
        });
      }
      for (final (nameOfWidth, size) in [
        ('wide_phone', Size(540, 870)),
        ('tablet', Size(820, 1180)),
        ('desktop', Size(1280, 900)),
      ]) {
        testWidgets('Part 4B $name $language $nameOfWidth golden', (
          tester,
        ) async {
          await capture(
            tester,
            route,
            'part4b_${name}_${language}_$nameOfWidth',
            language: language,
            size: size,
          );
        });
      }
    }
    for (final (name, id) in [
      ('food', 'gopal-mishty-ghor-sylhet'),
      ('culture', 'sylheti-dhamail'),
    ]) {
      for (final (position, fraction) in <(String, double?)>[
        ('top', null),
        ('bottom', 1),
      ]) {
        testWidgets('Part 4B $name edit $language $position golden', (
          tester,
        ) async {
          await capture(
            tester,
            '$recordsRoute/$id/edit',
            'part4b_${name}_${language}_$position',
            language: language,
            scrollFraction: fraction,
          );
        });
      }
    }
    for (final confirm in [false, true]) {
      testWidgets(
        'Part 4B ${confirm ? 'result' : 'confirmation'} $language golden',
        (tester) async {
          await capture(
            tester,
            recordEditRoute,
            'part4b_${confirm ? 'result' : 'confirmation'}_$language',
            language: language,
            configure: () async {
              await tester.enterText(
                find.byKey(const Key('record-field-title')),
                'Literal proposal · বাংলা',
              );
              await tester.enterText(
                find.byKey(const Key('record-change-note')),
                'Literal change note · বাংলা',
              );
              FocusManager.instance.primaryFocus?.unfocus();
              await tester.pumpAndSettle();
              await tester.tap(find.byKey(const Key('record-preview')));
              await tester.pumpAndSettle();
              if (confirm) {
                await tester.ensureVisible(
                  find.byKey(const Key('record-confirm')),
                );
                await tester.tap(find.byKey(const Key('record-confirm')));
                await tester.pumpAndSettle();
              }
            },
          );
        },
      );
    }
    testWidgets('Part 4B empty $language golden', (tester) async {
      await capture(
        tester,
        recordsRoute,
        'part4b_empty_$language',
        language: language,
        configure: () async {
          await tester.enterText(
            find.byKey(const Key('record-search')),
            'no-matching-record',
          );
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
        },
      );
    });
    testWidgets('Part 4B validation $language golden', (tester) async {
      await capture(
        tester,
        recordEditRoute,
        'part4b_validation_$language',
        language: language,
        configure: () async {
          await tester.enterText(
            find.byKey(const Key('record-field-title')),
            '',
          );
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('record-preview')));
          await tester.pumpAndSettle();
        },
      );
    });
  }
  testWidgets('Bangla tablet credits golden', (tester) async {
    await capture(
      tester,
      '/image-credits',
      'credits_bn_tablet',
      language: 'bn',
      size: const Size(820, 1180),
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
