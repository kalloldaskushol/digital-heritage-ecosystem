import 'dart:io';
import 'dart:ui' as ui;
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'contribution_test_support.dart';

class _ReviewLocale extends LocaleController {
  _ReviewLocale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

void main() {
  late HeritageCatalog catalog;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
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
  for (final language in ['en', 'bn']) {
    for (final width in [390.0, 540.0, 820.0, 1280.0]) {
      for (final entry in {
        'add': '/add?submission=$submissionId',
        'submissions': '/my-submissions',
        'status': '/submission-status?id=$submissionId',
      }.entries) {
        testWidgets('connected visual ${entry.key} $language ${width}px', (
          tester,
        ) async {
          SharedPreferencesAsyncPlatform.instance =
              InMemorySharedPreferencesAsync.empty();
          final gateway = TestContributionGateway()
            ..state = 'CHANGES_REQUESTED';
          final accounts = TestCitizenAccounts(gateway);
          addTearDown(accounts.events.close);
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          appRouter.go(entry.value);
          const boundaryKey = Key('connected-visual-boundary');
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                localeProvider.overrideWith(() => _ReviewLocale(language)),
                catalogProvider.overrideWith((ref) => catalog),
                accountRepositoryProvider.overrideWithValue(accounts),
                contributionGatewayProvider.overrideWithValue(gateway),
              ],
              child: const RepaintBoundary(
                key: boundaryKey,
                child: DigitalHeritageApp(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(DigitalHeritageApp));
          await tester.runAsync(
            () => Future.wait(
              catalog.images.values.map(
                (image) => precacheImage(AssetImage(image.assetPath), context),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final vertical = find.byType(Scrollable).evaluate().firstWhere((
            element,
          ) {
            final axis = (element.widget as Scrollable).axisDirection;
            return axis == AxisDirection.down || axis == AxisDirection.up;
          });
          final position =
              (vertical as StatefulElement).state as ScrollableState;
          final max = position.position.maxScrollExtent;
          final stages = {'top': 0.0, 'middle': max / 2, 'bottom': max};
          for (final stage in stages.entries) {
            position.position.jumpTo(stage.value);
            await tester.pumpAndSettle();
            final render = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(boundaryKey),
            );
            await tester.runAsync(() async {
              final image = await render.toImage(pixelRatio: 1);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final directory = Directory(
                'build/contribution-review/$language-${width.toInt()}',
              )..createSync(recursive: true);
              await File(
                '${directory.path}/${entry.key}-${stage.key}.png',
              ).writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
            expect(tester.takeException(), isNull);
          }
          await tester.pumpWidget(const SizedBox());
          appRouter.go('/');
          await tester.pumpAndSettle();
        });
      }
    }
  }
}
