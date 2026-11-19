import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/heritage_localizations.dart';

/// Content classifications are deliberately separate from submission decisions.
enum RecordContentStatus {
  sourceReviewed('Source Reviewed'),
  sourceReviewPending('Source Review Pending'),
  underReview('Under Review');

  const RecordContentStatus(this.label);
  final String label;
  static RecordContentStatus decode(String value) => values.firstWhere(
    (status) => status.label == value,
    orElse: () => throw FormatException('Unknown content status: $value'),
  );
}

enum RecordPillar {
  places('Places', 'building'),
  food('Food', 'bowl'),
  culture('Culture', 'community');

  const RecordPillar(this.label, this.icon);
  final String label, icon;
  static RecordPillar decode(String value) => values.firstWhere(
    (pillar) => pillar.label == value,
    orElse: () => throw FormatException('Unknown record pillar: $value'),
  );
}

enum RecordField {
  title('English Title'),
  titleBangla('Bangla Title'),
  description('Short Description'),
  historicalContext('Historical Context'),
  visitingHours('Access & Visiting Hours'),
  conditions('Site Conditions'),
  etiquette('Visitor Etiquette'),
  alt('Descriptive Alt Text');

  const RecordField(this.label);
  final String label;
  bool get required => this == title || this == description;
  bool get multiline => switch (this) {
    description || historicalContext || etiquette => true,
    _ => false,
  };
}

/// Values remain literal. Display localization must not rewrite a proposal.
class EditableRecordFields {
  EditableRecordFields(Map<RecordField, String> values)
    : values = Map.unmodifiable(values) {
    if (RecordField.values.any((field) => !values.containsKey(field))) {
      throw const FormatException('Missing editable record field');
    }
  }
  final Map<RecordField, String> values;
  String operator [](RecordField field) => values[field]!;
  EditableRecordFields withChanges(Map<RecordField, String> updates) =>
      EditableRecordFields({...values, ...updates});
  factory EditableRecordFields.fromJson(Map<String, dynamic> json) =>
      EditableRecordFields({
        for (final field in RecordField.values)
          field: json[field.name] as String,
      });
}

class AdminHeritageRecord {
  const AdminHeritageRecord({
    required this.id,
    required this.pillar,
    required this.area,
    required this.location,
    required this.district,
    required this.upazila,
    required this.locality,
    required this.status,
    required this.imageId,
    required this.imageFit,
    required this.href,
    required this.fields,
    required this.dataStatus,
  });
  final String id, area, location, district, upazila, locality;
  final String imageId, imageFit, dataStatus;
  final String? href;
  final RecordPillar pillar;
  final RecordContentStatus status;
  final EditableRecordFields fields;
  String get editRoute =>
      '/admin/heritage-records/${Uri.encodeComponent(id)}/edit';

  factory AdminHeritageRecord.fromJson(Map<String, dynamic> json) {
    if (json['dataStatus'] != 'NON_AUTHORITATIVE_PROTOTYPE' ||
        !['contain', 'cover'].contains(json['imageFit']) ||
        (json['id'] as String).trim().isEmpty) {
      throw const FormatException('Invalid prototype record classification');
    }
    final href = json['href'] as String?;
    if (href != null &&
        !RegExp(r'^/(places|food|culture)/[a-z0-9-]+$').hasMatch(href)) {
      throw const FormatException('Record link must be a local dossier');
    }
    return AdminHeritageRecord(
      id: json['id'] as String,
      pillar: RecordPillar.decode(json['pillar'] as String),
      area: json['area'] as String,
      location: json['location'] as String,
      district: json['district'] as String,
      upazila: json['upazila'] as String,
      locality: json['locality'] as String,
      status: RecordContentStatus.decode(json['status'] as String),
      imageId: json['imageId'] as String,
      imageFit: json['imageFit'] as String,
      href: href,
      fields: EditableRecordFields.fromJson(
        json['fields'] as Map<String, dynamic>,
      ),
      dataStatus: json['dataStatus'] as String,
    );
  }
}

class RecordFilters {
  const RecordFilters({this.search = '', this.pillar, this.area, this.status});
  final String search;
  final RecordPillar? pillar;
  final String? area;
  final RecordContentStatus? status;
}

class RecordFieldChange {
  const RecordFieldChange(this.field, this.current, this.proposed);
  final RecordField field;
  final String current, proposed;
}

List<RecordFieldChange> proposedRecordChanges(
  EditableRecordFields baseline,
  EditableRecordFields proposed,
) => List.unmodifiable([
  for (final field in RecordField.values)
    if (baseline[field] != proposed[field])
      RecordFieldChange(field, baseline[field], proposed[field]),
]);

Map<RecordField, String> recordPreviewErrors(EditableRecordFields fields) =>
    Map.unmodifiable({
      if (fields[RecordField.title].trim().isEmpty)
        RecordField.title: 'Enter an English title.',
      if (fields[RecordField.description].trim().isEmpty)
        RecordField.description: 'Enter a short description.',
    });

class RecordChangesPreview {
  RecordChangesPreview({
    required List<RecordFieldChange> changes,
    required this.note,
  }) : changes = List.unmodifiable(changes);
  final List<RecordFieldChange> changes;
  final String note;
}

class AdminRecordsCatalog {
  AdminRecordsCatalog(List<AdminHeritageRecord> records)
    : records = List.unmodifiable(records),
      areas = List.unmodifiable(records.map((record) => record.area).toSet()) {
    if (records.map((record) => record.id).toSet().length != records.length) {
      throw const FormatException('Duplicate administrative record ID');
    }
  }
  final List<AdminHeritageRecord> records;
  final List<String> areas;
  AdminHeritageRecord? find(String id) =>
      records.where((record) => record.id == id).firstOrNull;
  List<AdminHeritageRecord> filter(RecordFilters filters) => List.unmodifiable(
    records.where(
      (record) =>
          (filters.pillar == null || record.pillar == filters.pillar) &&
          (filters.area == null || record.area == filters.area) &&
          (filters.status == null || record.status == filters.status) &&
          bilingualMatches([
            record.fields[RecordField.title],
            record.fields[RecordField.titleBangla],
            record.location,
          ], filters.search),
    ),
  );
  factory AdminRecordsCatalog.fromJson(Map<String, dynamic> json) =>
      AdminRecordsCatalog(
        (json['records'] as List)
            .map(
              (record) =>
                  AdminHeritageRecord.fromJson(record as Map<String, dynamic>),
            )
            .toList(),
      );
}

abstract interface class AdminRecordsRepository {
  Future<AdminRecordsCatalog> load();
}

class FixtureAdminRecordsRepository implements AdminRecordsRepository {
  @override
  Future<AdminRecordsCatalog> load() async => AdminRecordsCatalog.fromJson(
    jsonDecode(
          await rootBundle.loadString(
            'assets/data/admin_heritage_records.json',
          ),
        )
        as Map<String, dynamic>,
  );
}

final adminRecordsRepositoryProvider = Provider<AdminRecordsRepository>(
  (ref) => FixtureAdminRecordsRepository(),
);
final adminRecordsProvider = FutureProvider<AdminRecordsCatalog>(
  (ref) => ref.watch(adminRecordsRepositoryProvider).load(),
  retry: (retryCount, error) => null,
);
