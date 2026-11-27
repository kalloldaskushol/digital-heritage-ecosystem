import 'dart:io';
import 'dart:ui' as ui;
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/admin/connected_record_widgets.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'connected_record_test_support.dart';
import 'connected_review_test_support.dart';

class _RecordCaptureLocale extends LocaleController {
  _RecordCaptureLocale(this.code);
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
    final cache = File(Platform.resolvedExecutable).parent.parent.parent.parent;
    final icons = await File(
      '${cache.path}/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future<ByteData>.value(ByteData.sublistView(icons)))).load();
  });
  for (final language in ['en', 'bn']) {
    for (final size in [
      const Size(390, 844),
      const Size(540, 870),
      const Size(820, 1180),
      const Size(1280, 900),
    ]) {
      for (final entry in {
        'directory': accountRecordsPath,
        'record': accountRecordPath(accountRecordId),
        'editor': accountRecordPath(accountRecordId, editing: true),
      }.entries) {
        testWidgets('account records capture ${entry.key} $language $size', (
          tester,
        ) async {
          SharedPreferencesAsyncPlatform.instance =
              InMemorySharedPreferencesAsync.empty();
          final gateway = RecordTestGateway();
          gateway.content = {
            ...gateway.content,
            'title': 'Bhobanipur Ancient Menhir',
            'description':
                'A citizen-submitted candidate. Its heritage claims remain under review.',
          };
          gateway.editorial['titleBangla'] = 'ভবানীপুরের প্রাচীন মেনহির';
          final accounts = ReviewTestAccounts(gateway);
          addTearDown(accounts.events.close);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          appRouter.go(entry.value);
          const boundaryKey = Key('record-capture-boundary');
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                localeProvider.overrideWith(
                  () => _RecordCaptureLocale(language),
                ),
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
          final scroll = tester.state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const Key('admin-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          final max = scroll.position.maxScrollExtent;
          for (final stage in {
            'top': 0.0,
            'middle': max / 2,
            'bottom': max,
          }.entries) {
            scroll.position.jumpTo(stage.value);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final render = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(boundaryKey),
            );
            await tester.runAsync(() async {
              final image = await render.toImage(pixelRatio: 1);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final directory = Directory(
                'build/record-ui/$language-${size.width.toInt()}',
              )..createSync(recursive: true);
              await File(
                '${directory.path}/${entry.key}-${stage.key}.png',
              ).writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
          await tester.pumpWidget(const SizedBox());
          appRouter.go('/');
          await tester.pumpAndSettle();
        });
      }
    }
  }
}
