import 'dart:convert';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _directory = '/admin/heritage-records';
const _estate = 'prithimpasha-zamindar-bari';
String _edit(String id) => '$_directory/$id/edit';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdminRecordsCatalog records;
  late HeritageCatalog heritage;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    records = await FixtureAdminRecordsRepository().load();
    heritage = await FixtureHeritageRepository().loadCatalog();
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/admin_heritage_records.json',
              ),
            )
            as Map<String, dynamic>;
  });
  test(
    'seven typed source records retain the exact local photo and classification',
    () {
      expect(records.records, hasLength(7));
      expect(
        records.records.where((r) => r.pillar == RecordPillar.places),
        hasLength(4),
      );
      expect(
        records.records.where((r) => r.pillar == RecordPillar.food),
        hasLength(1),
      );
      expect(
        records.records.where((r) => r.pillar == RecordPillar.culture),
        hasLength(2),
      );
      for (final record in records.records) {
        expect(record.dataStatus, 'NON_AUTHORITATIVE_PROTOTYPE');
        expect(heritage.images.containsKey(record.imageId), isTrue);
        expect(record.editRoute, _edit(record.id));
        expect(record.fields.values, hasLength(8));
      }
      expect(records.find('gopal-mishty-ghor-sylhet')!.imageFit, 'contain');
      expect(records.find(_estate)!.imageFit, 'cover');
      expect(records.find('khasi-seng-kut-snem')!.href, isNull);
      expect(records.find('unknown'), isNull);
      expect(() => records.records.clear(), throwsUnsupportedError);
      expect(() => records.areas.clear(), throwsUnsupportedError);
      expect(
        () => records.records.first.fields.values.clear(),
        throwsUnsupportedError,
      );
      expect(
        () =>
            AdminRecordsCatalog([records.records.first, records.records.first]),
        throwsFormatException,
      );
    },
  );
  for (final (key, value) in <(String, dynamic)>[
    ('status', 'Approved'),
    ('pillar', 'Unknown'),
    ('dataStatus', 'VERIFIED'),
    ('imageFit', 'fill'),
    ('id', ' '),
    ('href', 'https://example.com'),
    ('href', '//example.com'),
  ]) {
    test('rejects invalid $key: $value', () {
      final record = Map<String, dynamic>.from(
        (raw['records'] as List).first as Map,
      );
      record[key] = value;
      expect(() => AdminHeritageRecord.fromJson(record), throwsFormatException);
    });
  }
  test(
    'record changes are ordered, immutable and literal, including whitespace and deletions',
    () {
      final original = records.records.first.fields;
      final changed = original.withChanges({
        RecordField.alt: '',
        RecordField.title: ' Explore ',
        RecordField.description: '${original[RecordField.description]} ',
      });
      final changes = proposedRecordChanges(original, changed);
      expect(changes.map((c) => c.field), [
        RecordField.title,
        RecordField.description,
        RecordField.alt,
      ]);
      expect(changes.first.proposed, ' Explore ');
      expect(changes.last.proposed, '');
      expect(original[RecordField.title], 'Prithimpasha Zamindar Bari');
      expect(() => changes.clear(), throwsUnsupportedError);
      final mutable = changes.toList();
      final snapshot = RecordChangesPreview(
        changes: mutable,
        note: '  Explore বাংলা  ',
      );
      mutable.clear();
      expect(snapshot.changes, hasLength(3));
      expect(snapshot.note, '  Explore বাংলা  ');
      expect(() => snapshot.changes.clear(), throwsUnsupportedError);
      expect(proposedRecordChanges(original, original), isEmpty);
    },
  );
  test(
    'only title and description are required; unknown guidance is not invented',
    () {
      final blank = EditableRecordFields({
        for (final f in RecordField.values) f: '',
      });
      expect(recordPreviewErrors(blank).keys, [
        RecordField.title,
        RecordField.description,
      ]);
      expect(
        recordPreviewErrors(
          blank.withChanges({
            RecordField.title: ' A ',
            RecordField.description: ' B ',
          }),
        ),
        isEmpty,
      );
      expect(() => EditableRecordFields({}), throwsFormatException);
      final food = records.find('gopal-mishty-ghor-sylhet')!;
      expect(food.fields[RecordField.visitingHours], isEmpty);
      expect(food.fields[RecordField.conditions], isEmpty);
    },
  );
  test(
    'English and Bangla search, whitespace and combined filters share stable IDs',
    () {
      for (final record in records.records) {
        for (final query in [
          record.fields[RecordField.title],
          record.fields[RecordField.titleBangla],
          translated(
            record.fields[RecordField.title],
            lookupAppLocalizations(const Locale('bn')),
          ),
        ]) {
          if (query.isNotEmpty) {
            expect(
              records.filter(RecordFilters(search: query)).map((r) => r.id),
              contains(record.id),
            );
          }
        }
      }
      expect(
        records.filter(const RecordFilters(search: '  GOPAL  ')).single.id,
        'gopal-mishty-ghor-sylhet',
      );
      expect(
        records
            .filter(
              const RecordFilters(
                pillar: RecordPillar.places,
                area: 'Kulaura',
                status: RecordContentStatus.sourceReviewed,
              ),
            )
            .single
            .id,
        _estate,
      );
      expect(
        records.filter(
          const RecordFilters(pillar: RecordPillar.food, area: 'Kulaura'),
        ),
        isEmpty,
      );
      expect(
        () => records.filter(const RecordFilters()).clear(),
        throwsUnsupportedError,
      );
    },
  );
}
