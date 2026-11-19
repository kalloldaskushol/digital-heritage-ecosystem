import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/administration.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'administration_test.dart' show remainingRoutes;

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdministrationCatalog catalog;
  setUpAll(() async {
    catalog = AdministrationCatalog(
      await FixtureAdminExamplesRepository().load(),
      await FixtureAdminRecordsRepository().load(),
      await FixtureHeritageRepository().loadCatalog(),
    );
    for (final font in [
      'PlusJakartaSans',
      'NotoSerif',
      'NotoSerifBengali',
      'JetBrainsMono',
    ]) {
      await (FontLoader(
        font,
      )..addFont(rootBundle.load('assets/fonts/$font.ttf'))).load();
    }
  });

  Future<void> capture(
    WidgetTester tester,
    String route,
    String code,
    String position, {
    bool wide = false,
    String? preview,
  }) async {
    tester.view.physicalSize = wide
        ? const Size(1280, 900)
        : const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        administrationProvider.overrideWith((ref) => catalog),
        catalogProvider.overrideWith((ref) => catalog.heritage),
        adminRecordsProvider.overrideWith((ref) => catalog.records),
        localeProvider.overrideWith(() => _Locale(code)),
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
      for (final image in catalog.heritage.images.values) {
        await precacheImage(
          AssetImage(image.assetPath),
          context,
          onError: (e, s) => Error.throwWithStackTrace(e, s!),
        );
      }
    });
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    if (preview == 'workflow') {
      await tap('workflow-choice-0');
      await tap('workflow-preview');
    } else if (preview == 'tag') {
      final input = find.byKey(const Key('tag-name'));
      await tester.ensureVisible(input);
      await tester.enterText(input, 'Historic Estates - local preview');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap('tag-preview');
    } else if (preview == 'access') {
      await tap('access-decision-reject');
      await tap('access-preview');
    }
    if (position != 'top' && preview == null) {
      final root = find.byKey(
        Key(route.startsWith('/super-admin') ? 'super-scroll' : 'admin-scroll'),
      );
      final scroll = find
          .descendant(of: root, matching: find.byType(Scrollable))
          .first;
      final state = tester.state<ScrollableState>(scroll);
      state.position.jumpTo(
        state.position.maxScrollExtent * (position == 'middle' ? .5 : 1),
      );
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    final name = route.substring(1).replaceAll('/', '_');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        'goldens/remaining_${name}_${code}_${preview ?? position}${wide ? '_wide' : ''}.png',
      ),
    );
  }

  // New regression candidates only. Existing approved baselines are not rewritten.
  for (final code in ['en', 'bn']) {
    for (final route in remainingRoutes) {
      for (final position in ['top', 'middle', 'bottom']) {
        testWidgets('remaining $route $code $position golden', (tester) async {
          await capture(tester, route, code, position);
        });
      }
      testWidgets('remaining $route $code desktop golden', (tester) async {
        await capture(tester, route, code, 'top', wide: true);
      });
    }
    for (final (route, preview) in [
      ('/admin/verification/prithimpasha-zamindar-bari', 'workflow'),
      ('/admin/status/prithimpasha-zamindar-bari/publication', 'workflow'),
      ('/admin/tags/historic-estates', 'tag'),
      ('/super-admin/requests/applicant-a', 'access'),
    ]) {
      testWidgets('remaining $route $code $preview golden', (tester) async {
        await capture(tester, route, code, 'top', preview: preview);
      });
    }
  }
}
