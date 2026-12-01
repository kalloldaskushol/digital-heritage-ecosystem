import 'dart:convert';
import 'package:digital_heritage_app/data/administration.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const estate = 'prithimpasha-zamindar-bari';

// Historical fixture metadata stays classified; retired UI routes have redirect
// tests. These checks cannot make an access grant or publication decision.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdministrationCatalog catalog;
  late AdminExamples examples;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    examples = await FixtureAdminExamplesRepository().load();
    catalog = AdministrationCatalog(
      examples,
      await FixtureAdminRecordsRepository().load(),
      await FixtureHeritageRepository().loadCatalog(),
    );
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/administration_examples.json',
              ),
            )
            as Map<String, dynamic>;
  });
  test(
    'all administrative fixtures keep their classification and immutable boundaries',
    () {
      expect(examples.orderedRecordIds, hasLength(7));
      expect(examples.checklist, hasLength(4));
      expect(examples.outcomes, hasLength(3));
      expect(examples.visibility, hasLength(4));
      expect(examples.tags, hasLength(3));
      expect(examples.activity, hasLength(3));
      expect(examples.requests, hasLength(3));
      expect(examples.administrators, hasLength(3));
      expect(examples.permissions, hasLength(6));
      expect(examples.pilotAreas['Moulvibazar'], ['Kulaura']);
      expect(() => examples.tags.clear(), throwsUnsupportedError);
      expect(() => examples.permissions.clear(), throwsUnsupportedError);
      expect(
        () => examples.pilotAreas['Sylhet']!.clear(),
        throwsUnsupportedError,
      );
      expect(
        catalog.records.records.every(
          (r) => r.dataStatus == 'NON_AUTHORITATIVE_PROTOTYPE',
        ),
        isTrue,
      );
    },
  );
  for (final kind in ['tags', 'activity', 'requests', 'administrators']) {
    test('rejects unclassified $kind fixtures', () {
      final json = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
      (json[kind] as List).first['purpose'] = 'LIVE_DATA';
      expect(() => AdminExamples.fromJson(json), throwsFormatException);
    });
  }
  test('rejects duplicate IDs and remote audit destinations', () {
    final json = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
    (json['tags'] as List).add(json['tags'][0]);
    expect(() => AdminExamples.fromJson(json), throwsFormatException);
    final remote = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
    remote['activity'][0]['target']['recordHref'] = 'https://example.com';
    expect(() => AdminExamples.fromJson(remote), throwsFormatException);
  });
  test('all directory filters compose and search both languages', () {
    expect(
      catalog.filtered(const RecordFilters(search: 'পৃথিমপাশা')).single.id,
      estate,
    );
    expect(
      catalog
          .filtered(const RecordFilters(pillar: RecordPillar.food))
          .single
          .id,
      'gopal-mishty-ghor-sylhet',
    );
    expect(examples.filterTags('sweet', null).single.id, 'sweet-shops');
    expect(
      examples.filterTags('নৃত্য', RecordPillar.culture).single.id,
      'folk-dance',
    );
    expect(examples.filterTags('sweet', RecordPillar.places), isEmpty);
    expect(
      examples.filterActivity('পৃথিমপাশা', 'All').single.key,
      'record-edit',
    );
    expect(examples.filterActivity('', 'Contribution Reviews'), hasLength(2));
    expect(
      examples.filterAccess(false, '', 'Moulvibazar').single.id,
      'applicant-c',
    );
    expect(
      examples.filterAccess(true, 'Suspended', 'All').single.id,
      'administrator-c',
    );
  });
  test('raw tag diffs include whitespace and cleared optional fields', () {
    final baseline = examples.tags.first.fields;
    expect(
      baseline.changes(
        TagFields(name: baseline.name, description: baseline.description),
      ),
      isEmpty,
    );
    final changes = baseline.changes(
      TagFields(name: '${baseline.name} ', description: ''),
    );
    expect(changes, hasLength(2));
    expect(changes.first.proposed, endsWith(' '));
    expect(changes.last.proposed, '');
    expect(const TagFields(name: ' ').error, 'Enter a tag name.');
  });
  test(
    'request requires an explicit decision and independent compatible scope',
    () {
      final empty = AccessFields();
      expect(empty.errors(examples, administrator: false), {
        'decision': 'Choose a proposed decision.',
      });
      final approve = empty.copyWith(decision: 'approve');
      expect(approve.errors(examples, administrator: false).keys, ['district']);
      expect(
        approve
            .copyWith(district: 'Sylhet', upazila: 'Kulaura')
            .errors(examples, administrator: false)
            .keys,
        ['upazila'],
      );
      final valid = approve.copyWith(
        district: 'Moulvibazar',
        upazila: 'Kulaura',
      );
      expect(valid.errors(examples, administrator: false), isEmpty);
      expect(
        empty
            .copyWith(decision: 'reject')
            .errors(examples, administrator: false),
        isEmpty,
      );
      final preview = AccessPreview(
        examples.requests.first,
        empty.copyWith(decision: 'reject', notes: ' literal '),
        examples,
      );
      expect(preview.fields.notes, ' literal ');
      expect(preview.entry.permissions, isEmpty);
      expect(
        () => AccessPreview(examples.requests.first, empty, examples),
        throwsArgumentError,
      );
    },
  );
  test(
    'district change clears incompatible upazila but retains notes and permissions',
    () {
      final current = AccessFields(
        district: 'Sylhet',
        upazila: 'Jaintiapur',
        permissions: [examples.permissions.first],
        notes: 'বাংলা literal',
      );
      final changed = current.changeDistrict('Moulvibazar', examples);
      expect(changed.upazila, '');
      expect(changed.notes, current.notes);
      expect(changed.permissions, current.permissions);
      expect(current.changeDistrict('Sylhet', examples).upazila, 'Jaintiapur');
    },
  );
  test(
    'administrator permission comparison canonicalizes ordering and never changes baseline',
    () {
      final entry = examples.administrators.first;
      final baseline = AccessFields.baseline(entry);
      expect(
        baseline
            .copyWith(permissions: entry.permissions.reversed.toList())
            .changes(entry, examples),
        isEmpty,
      );
      expect(
        () => AccessPreview(entry, baseline, examples),
        throwsArgumentError,
      );
      final fields = baseline.copyWith(
        access: 'Suspended',
        permissions: [examples.permissions.last],
        notes: '   raw  ',
      );
      final p = AccessPreview(entry, fields, examples);
      expect(p.added, [examples.permissions.last]);
      expect(p.removed, entry.permissions);
      expect(p.changes.map((c) => c.field), ['Permissions', 'Access status']);
      expect(entry.access, 'Active');
      expect(p.fields.notes, '   raw  ');
      expect(() => p.added.clear(), throwsUnsupportedError);
    },
  );
  test(
    'workflow snapshots copy checks and trim only review/publication notes',
    () {
      final checks = [true, false, false, false];
      final p = WorkflowPreview(
        WorkflowKind.verification,
        estate,
        examples.outcomes.first,
        checks,
        '  note  ',
      );
      checks[0] = false;
      expect(p.checks.first, isTrue);
      expect(p.notes, 'note');
      expect(() => p.checks.clear(), throwsUnsupportedError);
    },
  );
  test('new workflow counters are localized with typed accessors', () {
    final bn = lookupAppLocalizations(const Locale('bn'));
    for (final value in [
      '7 of 7 local pilot records',
      '3 of 3 local tag examples',
      '3 illustrative requests',
      '3 illustrative administrators',
      '2 of 4 selected in this preview',
      'Local examples could not be loaded',
    ]) {
      expect(translated(value, bn), isNot(value), reason: value);
    }
  });
}
