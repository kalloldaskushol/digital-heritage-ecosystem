import 'dart:io';

import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'fixture catalogue decodes typed records and media invariants',
    () async {
      final catalog = await FixtureHeritageRepository().loadCatalog();
      expect(catalog.images, hasLength(24));
      expect(
        catalog.images.values.where(
          (image) => image.rightsStatus == RightsStatus.prototypeOnly,
        ),
        hasLength(12),
      );
      expect(catalog.places.first.id, 'prithimpasha-zamindar-bari');
      expect(catalog.detail.titleBangla, 'পৃথিমপাশা জমিদার বাড়ি');
      expect(catalog.highlights[1].media, isA<ImageHighlightMedia>());
      expect(
        catalog.locations.map((location) => location.area),
        contains('Kulaura'),
      );
    },
  );

  test('draft serialization round-trips', () {
    const draft = ContributionDraft(
      pillar: 'culture',
      title: 'Test tradition',
      location: 'jaintapur',
      landmark: 'Village square',
      description: 'A sufficiently detailed local description.',
      hasTraditionBearer: true,
      traditionBearer: 'Community narrator',
    );
    expect(ContributionDraft.decode(draft.encode()).toJson(), draft.toJson());
  });

  test(
    'draft decoding rejects unsupported identifiers without coercing text',
    () {
      const valid = ContributionDraft(
        pillar: 'food',
        title: 'Literal English বাংলা',
        location: 'jaintapur',
        landmark: '',
        description: '',
        hasTraditionBearer: false,
        traditionBearer: '',
      );
      expect(ContributionDraft.decode(valid.encode()).title, valid.title);
      expect(
        () => ContributionDraft.decode(
          valid.copyWith(pillar: 'unknown').encode(),
        ),
        throwsFormatException,
      );
      expect(
        () =>
            ContributionDraft.decode(valid.copyWith(location: 'ঢাকা').encode()),
        throwsFormatException,
      );
      expect(() => ContributionDraft.decode('[]'), throwsA(isA<TypeError>()));
    },
  );

  test(
    'corrupt saved draft remains untouched until explicit replacement',
    () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
            PreferencesContributionDraftStore.storageKey: '{not-json',
          });
      const fallback = ContributionDraft(
        pillar: 'places',
        title: '',
        location: 'jaintiapur',
        landmark: '',
        description: '',
        hasTraditionBearer: false,
        traditionBearer: '',
      );
      final store = PreferencesContributionDraftStore();
      final loaded = await store.load();
      expect(loaded.invalid, true);
      expect(loaded.draft, isNull);
      expect(await store.save(fallback), false);
      expect((await store.load()).invalid, true);
      expect(await store.save(fallback, replaceInvalid: true), true);
      expect((await store.load()).draft!.toJson(), fallback.toJson());
    },
  );

  test('prototype rights pass and release rights intentionally fail', () async {
    final flutterCache = File(
      Platform.resolvedExecutable,
    ).parent.parent.parent.parent;
    final dartExecutable = File(
      '${flutterCache.path}${Platform.pathSeparator}dart-sdk${Platform.pathSeparator}bin${Platform.pathSeparator}dart.exe',
    ).path;
    final prototype = await Process.run(dartExecutable, <String>[
      'tool/check_media_rights.dart',
    ], workingDirectory: Directory.current.path);
    expect(
      prototype.exitCode,
      0,
      reason: '${prototype.stdout}\n${prototype.stderr}',
    );

    final release = await Process.run(dartExecutable, <String>[
      'tool/check_media_rights.dart',
      '--release',
    ], workingDirectory: Directory.current.path);
    expect(release.exitCode, isNot(0));
    expect(release.stderr, contains('Release blocked'));
  });
}
