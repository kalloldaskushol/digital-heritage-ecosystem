import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/heritage_localizations.dart';
import 'admin_records.dart';
import 'models.dart';
import 'providers.dart';

enum WorkflowKind {
  verification(
    'Verification Manager',
    '/admin/verification',
    'Verification Detail Preview',
    'Preview Review Outcome',
    'Outcome Preview Summary',
  ),
  publication(
    'Status Manager',
    '/admin/status',
    'Publication Preview',
    'Preview Visibility Change',
    'Visibility Preview Summary',
  );

  const WorkflowKind(
    this.title,
    this.route,
    this.detailTitle,
    this.action,
    this.summary,
  );
  final String title, route, detailTitle, action, summary;
  String detailRoute(String id) =>
      this == verification ? '$route/$id' : '$route/$id/publication';
}

class LabeledValue {
  const LabeledValue(this.label, this.description);
  final String label, description;
}

class ValueChange {
  const ValueChange(this.field, this.current, this.proposed);
  final String field, current, proposed;
}

class TagFields {
  const TagFields({
    this.name = '',
    this.banglaName = '',
    this.description = '',
  });
  final String name, banglaName, description;
  factory TagFields.fromJson(Map<String, dynamic> j) => TagFields(
    name: j['name'] as String,
    banglaName: j['banglaName'] as String,
    description: j['description'] as String,
  );
  List<ValueChange> changes(TagFields proposed) => List.unmodifiable([
    if (name != proposed.name) ValueChange('Tag Name', name, proposed.name),
    if (banglaName != proposed.banglaName)
      ValueChange('Bangla Name', banglaName, proposed.banglaName),
    if (description != proposed.description)
      ValueChange('Description', description, proposed.description),
  ]);
  String get error => name.trim().isEmpty ? 'Enter a tag name.' : '';
}

class TagExample {
  const TagExample(this.id, this.pillar, this.fields, this.recordId);
  final String id, recordId;
  final RecordPillar pillar;
  final TagFields fields;
  factory TagExample.fromJson(Map<String, dynamic> j) {
    if (j['purpose'] != 'ILLUSTRATIVE_TAG_ONLY') {
      throw const FormatException('Tags must remain illustrative');
    }
    return TagExample(
      j['id'] as String,
      RecordPillar.decode(j['pillar'] as String),
      TagFields.fromJson(j['fields'] as Map<String, dynamic>),
      j['exampleRecordId'] as String,
    );
  }
}

class ActivityExample {
  ActivityExample({
    required this.key,
    required this.action,
    required this.category,
    required this.pillar,
    required this.target,
    required List<ValueChange> changes,
    required this.note,
  }) : changes = List.unmodifiable(changes);
  final String key, action, category, note;
  final RecordPillar pillar;
  final Map<String, String> target;
  final List<ValueChange> changes;
  bool get record => target['kind'] == 'record';
  factory ActivityExample.fromJson(Map<String, dynamic> j) {
    if (j['purpose'] != 'ILLUSTRATIVE_ACTIVITY_ONLY' ||
        j['actor'] != 'Example reviewer' ||
        j['time'] != 'Illustrative time') {
      throw const FormatException(
        'Audit examples cannot represent live events',
      );
    }
    final target = Map<String, String>.unmodifiable(
      (j['target'] as Map).cast<String, String>(),
    );
    for (final entry in target.entries.where((e) => e.key.endsWith('Href'))) {
      _localRoute(entry.value);
    }
    return ActivityExample(
      key: j['key'] as String,
      action: j['action'] as String,
      category: j['category'] as String,
      pillar: RecordPillar.decode(j['pillar'] as String),
      target: target,
      changes: (j['changes'] as List)
          .map(
            (v) => ValueChange(
              v['field'] as String,
              v['current'] as String,
              v['proposed'] as String,
            ),
          )
          .toList(),
      note: j['note'] as String,
    );
  }
}

class AccessExample {
  AccessExample({
    required this.id,
    required this.name,
    required this.district,
    required this.upazila,
    required this.administrator,
    required List<String> permissions,
    this.background = '',
    this.motivation = '',
    this.access = 'Active',
  }) : permissions = List.unmodifiable(permissions);
  final String id, name, district, upazila, background, motivation, access;
  final bool administrator;
  final List<String> permissions;
  String get scope => scopeLabel(district, upazila);
  String get route =>
      '/super-admin/${administrator ? 'administrators' : 'requests'}/$id';
  factory AccessExample.fromJson(Map<String, dynamic> j, bool administrator) {
    if (j['purpose'] !=
        (administrator
            ? 'ILLUSTRATIVE_ADMINISTRATOR_ONLY'
            : 'ILLUSTRATIVE_ACCESS_REQUEST_ONLY')) {
      throw const FormatException('Access examples must not be accounts');
    }
    return AccessExample(
      id: j['id'] as String,
      name: j['name'] as String,
      district: j['scope']['district'] as String,
      upazila: j['scope']['upazila'] as String,
      administrator: administrator,
      permissions: List<String>.from(j['permissions'] as List? ?? []),
      background: j['background'] as String? ?? '',
      motivation: j['motivation'] as String? ?? '',
      access: j['access'] as String? ?? 'Active',
    );
  }
}

String scopeLabel(String district, String upazila) =>
    'Sylhet Division · $district District · $upazila';
void _localRoute(String value) {
  if (!value.startsWith('/') ||
      value.startsWith('//') ||
      value.contains('://')) {
    throw const FormatException('Expected a local preview destination');
  }
}

class AccessFields {
  AccessFields({
    this.decision = '',
    this.district = '',
    this.upazila = '',
    List<String> permissions = const [],
    this.access = 'Active',
    this.notes = '',
  }) : permissions = List.unmodifiable(permissions);
  final String decision, district, upazila, access, notes;
  final List<String> permissions;
  factory AccessFields.baseline(AccessExample e) => AccessFields(
    district: e.district,
    upazila: e.upazila,
    permissions: e.permissions,
    access: e.access,
  );
  AccessFields copyWith({
    String? decision,
    String? district,
    String? upazila,
    List<String>? permissions,
    String? access,
    String? notes,
  }) => AccessFields(
    decision: decision ?? this.decision,
    district: district ?? this.district,
    upazila: upazila ?? this.upazila,
    permissions: permissions ?? this.permissions,
    access: access ?? this.access,
    notes: notes ?? this.notes,
  );
  AccessFields changeDistrict(String district, AdminExamples examples) =>
      copyWith(
        district: district,
        upazila: examples.pilotAreas[district]?.contains(upazila) == true
            ? upazila
            : '',
      );
  Map<String, String> errors(
    AdminExamples examples, {
    required bool administrator,
  }) {
    if (!administrator && decision == 'reject') return const {};
    if (!administrator && decision != 'approve') {
      return const {'decision': 'Choose a proposed decision.'};
    }
    return Map.unmodifiable({
      if (!examples.pilotAreas.containsKey(district))
        'district': 'Choose a pilot district.'
      else if (!examples.pilotAreas[district]!.contains(upazila))
        'upazila': 'Choose an upazila within the selected district.',
      if (!permissions.every(examples.permissions.contains))
        'permissions': 'Choose only the listed example permissions.',
      if (!['Active', 'Suspended'].contains(access))
        'access': 'Choose an example access status.',
    });
  }

  List<ValueChange> changes(AccessExample baseline, AdminExamples examples) {
    final selected = examples.permissions
        .where(permissions.contains)
        .join('\n');
    final current = examples.permissions
        .where(baseline.permissions.contains)
        .join('\n');
    return List.unmodifiable([
      if (district != baseline.district || upazila != baseline.upazila)
        ValueChange(
          'Geographic scope',
          baseline.scope,
          scopeLabel(district, upazila),
        ),
      if (selected != current)
        ValueChange(
          'Permissions',
          current.isEmpty ? 'None selected' : current,
          selected.isEmpty ? 'None selected' : selected,
        ),
      if (access != baseline.access)
        ValueChange('Access status', baseline.access, access),
    ]);
  }
}

/// Immutable, non-persistent snapshots; these are never verification or policy stores.
class WorkflowPreview {
  WorkflowPreview(
    this.kind,
    this.recordId,
    this.selection,
    List<bool> checks,
    String notes,
  ) : checks = List.unmodifiable(checks),
      notes = notes.trim();
  final WorkflowKind kind;
  final String recordId, selection, notes;
  final List<bool> checks;
}

class AccessPreview {
  AccessPreview(this.entry, AccessFields fields, AdminExamples examples)
    : fields = fields.copyWith(
        permissions: examples.permissions
            .where(fields.permissions.contains)
            .toList(),
      ),
      changes = List.unmodifiable(fields.changes(entry, examples)),
      added = List.unmodifiable(
        examples.permissions.where(
          (p) =>
              fields.permissions.contains(p) && !entry.permissions.contains(p),
        ),
      ),
      removed = List.unmodifiable(
        examples.permissions.where(
          (p) =>
              !fields.permissions.contains(p) && entry.permissions.contains(p),
        ),
      ) {
    if (fields
        .errors(examples, administrator: entry.administrator)
        .isNotEmpty) {
      throw ArgumentError('Invalid local access proposal');
    }
    if (entry.administrator && changes.isEmpty) {
      throw ArgumentError('No changes to preview.');
    }
  }
  final AccessExample entry;
  final AccessFields fields;
  final List<ValueChange> changes;
  final List<String> added, removed;
}

class AdminExamples {
  AdminExamples({
    required List<String> checklist,
    required List<String> outcomes,
    required List<LabeledValue> visibility,
    required List<String> orderedRecordIds,
    required List<TagExample> tags,
    required List<ActivityExample> activity,
    required Map<String, List<String>> pilotAreas,
    required List<String> permissions,
    required List<AccessExample> requests,
    required List<AccessExample> administrators,
  }) : checklist = List.unmodifiable(checklist),
       outcomes = List.unmodifiable(outcomes),
       visibility = List.unmodifiable(visibility),
       orderedRecordIds = List.unmodifiable(orderedRecordIds),
       tags = List.unmodifiable(tags),
       activity = List.unmodifiable(activity),
       pilotAreas = Map.unmodifiable(
         pilotAreas.map((k, v) => MapEntry(k, List<String>.unmodifiable(v))),
       ),
       permissions = List.unmodifiable(permissions),
       requests = List.unmodifiable(requests),
       administrators = List.unmodifiable(administrators) {
    for (final ids in [
      orderedRecordIds,
      tags.map((t) => t.id),
      activity.map((a) => a.key),
      requests.map((a) => a.id),
      administrators.map((a) => a.id),
    ]) {
      if (ids.toSet().length != ids.length) {
        throw const FormatException('Duplicate administrative example ID');
      }
    }
    for (final entry in [...requests, ...administrators]) {
      if (pilotAreas[entry.district]?.contains(entry.upazila) != true ||
          !entry.permissions.every(permissions.contains) ||
          !['Active', 'Suspended'].contains(entry.access)) {
        throw const FormatException(
          'Invalid illustrative scope or permissions',
        );
      }
    }
  }
  final List<String> checklist, outcomes, orderedRecordIds, permissions;
  final List<LabeledValue> visibility;
  final List<TagExample> tags;
  final List<ActivityExample> activity;
  final Map<String, List<String>> pilotAreas;
  final List<AccessExample> requests, administrators;
  List<TagExample> filterTags(String search, RecordPillar? pillar) =>
      List.unmodifiable(
        tags.where(
          (t) =>
              (pillar == null || t.pillar == pillar) &&
              bilingualMatches([
                t.fields.name,
                t.fields.banglaName,
                t.fields.description,
                t.pillar.label,
              ], search),
        ),
      );
  List<ActivityExample> filterActivity(String search, String category) =>
      List.unmodifiable(
        activity.where(
          (a) =>
              (category == 'All' || a.category == category) &&
              bilingualMatches([
                a.action,
                a.target['label']!,
                a.pillar.label,
                'Example reviewer',
                a.target['titleBangla'] ?? '',
              ], search),
        ),
      );
  List<AccessExample> filterAccess(
    bool admin,
    String search,
    String district,
  ) => List.unmodifiable(
    (admin ? administrators : requests).where(
      (a) =>
          (district == 'All' || a.district == district) &&
          bilingualMatches([
            a.name,
            a.scope,
            a.background,
            a.motivation,
            a.access,
          ], search),
    ),
  );
  factory AdminExamples.fromJson(Map<String, dynamic> j) => AdminExamples(
    checklist: List<String>.from(j['checklist'] as List),
    outcomes: List<String>.from(j['outcomes'] as List),
    visibility: (j['visibility'] as List)
        .map(
          (v) => LabeledValue(v['value'] as String, v['description'] as String),
        )
        .toList(),
    orderedRecordIds: List<String>.from(j['orderedRecordIds'] as List),
    tags: (j['tags'] as List)
        .map((v) => TagExample.fromJson(v as Map<String, dynamic>))
        .toList(),
    activity: (j['activity'] as List)
        .map((v) => ActivityExample.fromJson(v as Map<String, dynamic>))
        .toList(),
    pilotAreas: (j['pilotAreas'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, List<String>.from(v as List)),
    ),
    permissions: List<String>.from(j['permissions'] as List),
    requests: (j['requests'] as List)
        .map((v) => AccessExample.fromJson(v as Map<String, dynamic>, false))
        .toList(),
    administrators: (j['administrators'] as List)
        .map((v) => AccessExample.fromJson(v as Map<String, dynamic>, true))
        .toList(),
  );
}

abstract interface class AdminExamplesRepository {
  Future<AdminExamples> load();
}

class FixtureAdminExamplesRepository implements AdminExamplesRepository {
  @override
  Future<AdminExamples> load() async => AdminExamples.fromJson(
    jsonDecode(
          await rootBundle.loadString(
            'assets/data/administration_examples.json',
          ),
        )
        as Map<String, dynamic>,
  );
}

class AdministrationCatalog {
  const AdministrationCatalog(this.examples, this.records, this.heritage);
  final AdminExamples examples;
  final AdminRecordsCatalog records;
  final HeritageCatalog heritage;
  List<AdminHeritageRecord> filtered(RecordFilters filters) {
    final ids = records.filter(filters).map((r) => r.id).toSet();
    return List.unmodifiable(
      examples.orderedRecordIds
          .where(ids.contains)
          .map((id) => records.find(id)!),
    );
  }
}

final adminExamplesRepositoryProvider = Provider<AdminExamplesRepository>(
  (ref) => FixtureAdminExamplesRepository(),
);
final administrationProvider = FutureProvider<AdministrationCatalog>((
  ref,
) async {
  final examples = await ref.watch(adminExamplesRepositoryProvider).load();
  final records = await ref.watch(adminRecordsProvider.future);
  final heritage = await ref.watch(catalogProvider.future);
  if (examples.orderedRecordIds
          .toSet()
          .difference(records.records.map((r) => r.id).toSet())
          .isNotEmpty ||
      examples.orderedRecordIds.length != records.records.length ||
      examples.tags.any((t) => records.find(t.recordId) == null)) {
    throw const FormatException('Missing pilot record');
  }
  return AdministrationCatalog(examples, records, heritage);
}, retry: (count, error) => null);
