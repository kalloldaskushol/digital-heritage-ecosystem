import 'dart:convert';
import 'package:digital_heritage_app/data/admin_media.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keep media metadata/rights regressions; the retired standalone UI is tested
/// by admin_workspace_routes_test.dart, not obsolete screen expectations.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog heritage;
  late AdminMediaCatalog media;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    heritage = await FixtureHeritageRepository().loadCatalog();
    media = await FixtureAdminMediaRepository().load(heritage.images);
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/admin_media_library.json',
              ),
            )
            as Map<String, dynamic>;
  });
  test(
    'nine media records project registered images without inventing rights',
    () {
      expect(media.records, hasLength(9));
      expect(
        media.records.map((r) => r.key).toSet(),
        heritage.images.keys.toSet(),
      );
      for (final r in media.records) {
        expect(identical(r.image, heritage.images[r.key]), isTrue);
        expect(r.image.assetPath, startsWith('assets/images/'));
        expect(r.usages, isNotEmpty);
        expect(r.usages.map((u) => u.href).toSet(), hasLength(r.usages.length));
      }
      expect(
        media.records.where(
          (r) => r.image.rightsStatus == RightsStatus.prototypeOnly,
        ),
        hasLength(6),
      );
      expect(
        media.records.where(
          (r) => r.image.rightsStatus == RightsStatus.cleared,
        ),
        hasLength(3),
      );
      expect(media.find('gopalMishtyGhor')!.format, 'PNG');
      expect(media.find('shahJalalDargah')!.format, 'JPEG');
      expect(media.find('unknown'), isNull);
      expect(() => media.records.clear(), throwsUnsupportedError);
      expect(() => media.records.first.usages.clear(), throwsUnsupportedError);
    },
  );
  test(
    'search matches English Bangla and alt text regardless display language',
    () {
      expect(media.filter('', RecordPillar.places), hasLength(6));
      expect(media.filter('', RecordPillar.food), hasLength(1));
      expect(media.filter('', RecordPillar.culture), hasLength(2));
      for (final search in [' GOPAL ', 'গোপাল']) {
        expect(media.filter(search, null).single.key, 'gopalMishtyGhor');
      }
      expect(
        media.filter('standing stones', RecordPillar.places).single.key,
        'jaintapurMegaliths',
      );
      expect(media.filter('gopal', RecordPillar.culture), isEmpty);
    },
  );
  test(
    'evidence related and conditional uses remain distinct from dossier links',
    () {
      final evidence = media.find('jaintapurMegaliths')!;
      expect(evidence.evidenceOnly, isTrue);
      expect(evidence.recordHref, isNull);
      expect(evidence.usages.single.href, '/add');
      expect(
        evidence.usages.single.context,
        'Sample evidence, not a published heritage record',
      );
      expect(media.find('jaintapurRajbari')!.recordHref, isNull);
      expect(media.find('sengKutSnem')!.recordHref, isNull);
      final estate = media.find('prithimpashaZamindarBari')!;
      expect(estate.recordHref, '/places/prithimpasha-zamindar-bari');
      expect(
        estate.usages.firstWhere((u) => u.href == '/registry').context,
        contains('only when'),
      );
      expect(
        estate.usages
            .firstWhere((u) => u.href == '/places/ali-amjad-clock-keane-bridge')
            .context,
        'Related heritage photograph',
      );
    },
  );
  for (final defect in [
    'missing',
    'duplicate',
    'unregistered',
    'remote',
    'empty-usages',
    'duplicate-usage',
    'remote-record',
    'wrong-format',
  ]) {
    test('rejects invalid media projection: $defect', () {
      final copy = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
      final records = copy['records'] as List;
      final first = records.first as Map<String, dynamic>;
      switch (defect) {
        case 'missing':
          records.removeLast();
        case 'duplicate':
          records.add(records.first);
        case 'unregistered':
          first['imageId'] = 'unknown';
        case 'remote':
          (first['usages'] as List).first['href'] = 'https://example.com';
        case 'empty-usages':
          first['usages'] = [];
        case 'duplicate-usage':
          (first['usages'] as List).add(first['usages'][0]);
        case 'remote-record':
          first['recordHref'] = '//example.com';
        case 'wrong-format':
          first['format'] = 'GIF';
      }
      expect(
        () => AdminMediaCatalog.fromJson(copy, heritage.images),
        throwsFormatException,
      );
    });
  }
}
