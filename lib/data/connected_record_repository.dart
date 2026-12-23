import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_repository.dart';
import 'contribution_repository.dart';

enum AccountRecordField {
  title('Record title', 300),
  titleBangla('Bangla title', 300),
  description('Description', 20000),
  history('Historical context', 20000),
  visitingHours('Visiting hours', 1000),
  conditions('Site conditions', 4000),
  etiquette('Visitor etiquette', 4000);

  const AccountRecordField(this.label, this.limit);
  final String label;
  final int limit;
  bool get required => this == title || this == description;
}

class AccountRecordFields {
  AccountRecordFields(Map<AccountRecordField, String> values)
    : values = Map.unmodifiable(values) {
    if (values.length != AccountRecordField.values.length ||
        AccountRecordField.values.any((f) => !values.containsKey(f))) {
      throw const FormatException('Incomplete record fields');
    }
  }
  final Map<AccountRecordField, String> values;
  String operator [](AccountRecordField field) => values[field]!;
  void validate() {
    if (AccountRecordField.values.any(
      (f) =>
          this[f].runes.length > f.limit ||
          (f.required && this[f].trim().isEmpty),
    )) {
      throw const ContributionFailure('INVALID_INPUT');
    }
  }

  Map<String, String> toJson() => {
    for (final f in AccountRecordField.values) f.name: this[f],
  };
  factory AccountRecordFields.fromJson(Object? value) {
    final v = _object(value);
    if (v.length != AccountRecordField.values.length) {
      throw const FormatException('Invalid record fields');
    }
    final result = AccountRecordFields({
      for (final f in AccountRecordField.values) f: _text(v[f.name], f.limit),
    });
    result.validate();
    return result;
  }
  List<AccountRecordField> differences(AccountRecordFields other) => [
    for (final f in AccountRecordField.values)
      if (this[f] != other[f]) f,
  ];
}

Map<String, dynamic> _object(Object? v) {
  if (v is! Map<String, dynamic>) {
    throw const FormatException('Invalid record object');
  }
  return v;
}

String _text(Object? v, int limit) {
  if (v is! String || v.runes.length > limit) {
    throw const FormatException('Invalid record text');
  }
  return v;
}

int _version(Object? v) {
  if (v is! int || v < 1 || v > 9007199254740991) {
    throw const FormatException('Invalid record version');
  }
  return v;
}

String _id(Object? v) {
  if (v is! String || !validContributionId(v)) {
    throw const FormatException('Invalid record ID');
  }
  return v;
}

String _date(Object? v) {
  final text = _text(v, 40);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(text) ||
      DateTime.tryParse(text) == null) {
    throw const FormatException('Invalid record date');
  }
  return text;
}

class AccountRecordVersion {
  const AccountRecordVersion(this.id, this.version);
  final String id;
  final int version;
  factory AccountRecordVersion.fromJson(Object? v) {
    final row = _object(v);
    return AccountRecordVersion(_id(row['id']), _version(row['version']));
  }
}

class AccountHeritageRecord {
  const AccountHeritageRecord({
    required this.revision,
    required this.currentVersion,
    required this.content,
    required this.sourceContent,
    required this.fields,
    required this.changeNote,
    required this.createdAt,
    required this.originatingSubmissionId,
    this.publication = 'NOT_PUBLISHED',
  });
  final AccountRecordVersion revision;
  final int currentVersion;
  final ContributionContent content, sourceContent;
  final AccountRecordFields fields;
  final String changeNote, createdAt;
  final String? originatingSubmissionId;
  final String publication;
  factory AccountHeritageRecord.fromJson(Object? value) {
    final v = _object(value), revision = AccountRecordVersion.fromJson(value);
    final content = ContributionContent.fromJson(v['content']);
    final source = ContributionContent.fromJson(v['sourceContent']);
    final editorial = _object(v['editorial']);
    final current = _version(v['currentVersion']);
    if (!v.containsKey('originatingSubmissionId') ||
        current < revision.version ||
        content.geography == null ||
        source.geography == null ||
        editorial.length != 4 ||
        ![
          'titleBangla',
          'visitingHours',
          'conditions',
          'etiquette',
        ].every(editorial.containsKey) ||
        v['verification'] != 'UNDER_REVIEW' ||
        v['sourceReview'] != 'SOURCE_REVIEW_PENDING' ||
        v['authority'] != 'NON_AUTHORITATIVE_PROTOTYPE' ||
        !['NOT_PUBLISHED', 'PUBLISHED'].contains(v['publication'])) {
      throw const FormatException('Invalid private prototype record');
    }
    return AccountHeritageRecord(
      revision: revision,
      currentVersion: current,
      content: content,
      sourceContent: source,
      fields: AccountRecordFields.fromJson({
        'title': content.title,
        'description': content.description,
        'history': content.history,
        ...editorial,
      }),
      changeNote: _text(v['changeNote'], 4000),
      createdAt: _date(v['createdAt']),
      originatingSubmissionId: v['originatingSubmissionId'] == null
          ? null
          : _id(v['originatingSubmissionId']),
      publication: v['publication'] as String,
    );
  }
}

class AccountRecordSummary {
  const AccountRecordSummary(
    this.revision,
    this.title,
    this.titleBangla,
    this.category,
    this.upazilaId,
    this.createdAt,
    this.updatedAt, {
    this.catalogImported = false,
  });
  final AccountRecordVersion revision;
  final String title, titleBangla, category, upazilaId, createdAt, updatedAt;
  final bool catalogImported;
  factory AccountRecordSummary.fromJson(Object? value) {
    final v = _object(value);
    if (!['PLACE', 'FOOD', 'CULTURE'].contains(v['category'])) {
      throw const FormatException('Invalid record pillar');
    }
    return AccountRecordSummary(
      AccountRecordVersion.fromJson(value),
      _text(v['title'], 300),
      _text(v['titleBangla'], 300),
      v['category'] as String,
      _id(v['upazilaId']),
      _date(v['createdAt']),
      _date(v['updatedAt']),
      catalogImported: v['catalogImported'] == true,
    );
  }
}

class AccountRecordPage {
  AccountRecordPage(List<AccountRecordSummary> items, this.cursor)
    : items = List.unmodifiable(items);
  final List<AccountRecordSummary> items;
  final ContributionCursor? cursor;
}

class AccountRecordHistoryItem {
  const AccountRecordHistoryItem(this.version, this.createdAt, this.action);
  final int version;
  final String createdAt, action;
  factory AccountRecordHistoryItem.fromJson(Object? value) {
    final v = _object(value);
    if (![
      'CANDIDATE_CREATED',
      'CATALOG_IMPORTED',
      'RECORD_UPDATED',
    ].contains(v['action'])) {
      throw const FormatException('Invalid revision action');
    }
    return AccountRecordHistoryItem(
      _version(v['version']),
      _date(v['createdAt']),
      v['action'] as String,
    );
  }
}

class AccountRecordHistoryPage {
  AccountRecordHistoryPage(List<AccountRecordHistoryItem> items, this.cursor)
    : items = List.unmodifiable(items);
  final List<AccountRecordHistoryItem> items;
  final int? cursor;
}

final connectedRecordRepositoryProvider =
    Provider.family<ConnectedRecordRepository, AccountIdentity>(
      (ref, actor) => ConnectedRecordRepository(
        ref.watch(contributionGatewayProvider)!,
        actor,
      ),
    );

/// Local role checks only gate presentation. Every narrow RPC rechecks the
/// current master access or same-grant records.maintain permission/scope in SQL.
class ConnectedRecordRepository {
  ConnectedRecordRepository(this.gateway, this.actor);
  final ContributionGateway gateway;
  final AccountIdentity actor;
  void checkActor() {
    if (gateway.userId != actor.id) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
    if (!['ADMIN', 'SUPER_ADMIN'].contains(actor.role)) {
      throw const ContributionFailure('RECORD_ACCESS_REQUIRED');
    }
  }

  Future<T> _read<T>(Future<T> Function() run) async {
    checkActor();
    try {
      final result = await run().timeout(const Duration(seconds: 25));
      checkActor();
      return result;
    } on ContributionFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw ContributionFailure(
        const {
              'PT401': 'SESSION_REQUIRED',
              'PT403': 'ACCOUNT_UNAVAILABLE',
              'PT404': 'NOT_FOUND',
              'PT412': 'VERSION_CONFLICT',
              'PT422': 'INVALID_INPUT',
            }[e.code] ??
            'UNAVAILABLE',
      );
    } on Object {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }

  Future<AccountRecordPage> page([ContributionCursor? cursor]) =>
      _read(() async {
        const pageSize = 5;
        final raw = await gateway.rpc('list_heritage_records', {
          'p_limit': pageSize + 1,
          'p_before_time': cursor?.time,
          'p_before_id': cursor?.id,
          'p_include_catalog': true,
        });
        if (raw is! List || raw.length > pageSize + 1) {
          throw const FormatException('Invalid records page');
        }
        final rows = raw.map(AccountRecordSummary.fromJson).toList();
        if (rows.map((v) => v.revision.id).toSet().length != rows.length) {
          throw const FormatException('Duplicate records');
        }
        return AccountRecordPage(
          rows.take(pageSize).toList(),
          rows.length > pageSize
              ? ContributionCursor(
                  rows[pageSize - 1].createdAt,
                  rows[pageSize - 1].revision.id,
                )
              : null,
        );
      });
  Future<AccountHeritageRecord> read(String id, {int? version}) =>
      _read(() async {
        if (!validContributionId(id) || (version != null && version < 1)) {
          throw const ContributionFailure('NOT_FOUND');
        }
        final row = AccountHeritageRecord.fromJson(
          await gateway.rpc('read_heritage_record', {
            'p_id': id,
            'p_version': version,
          }),
        );
        if (row.revision.id.toLowerCase() != id.toLowerCase() ||
            (version != null && row.revision.version != version)) {
          throw const FormatException('Wrong record revision');
        }
        return row;
      });
  Future<AccountRecordHistoryPage> history(String id, {int? before}) =>
      _read(() async {
        if (!validContributionId(id) || (before != null && before < 1)) {
          throw const ContributionFailure('NOT_FOUND');
        }
        final raw = await gateway.rpc('list_record_revisions', {
          'p_id': id,
          'p_before_version': before,
          'p_limit': 10,
        });
        if (raw is! List || raw.length > 10) {
          throw const FormatException('Invalid record history');
        }
        final rows = raw.map(AccountRecordHistoryItem.fromJson).toList();
        var previous = before;
        for (final row in rows) {
          if (previous != null && row.version >= previous) {
            throw const FormatException('Invalid revision order');
          }
          previous = row.version;
        }
        return AccountRecordHistoryPage(
          rows,
          rows.length == 10 ? rows.last.version : null,
        );
      });
  Future<List<PilotLocation>> locations() {
    checkActor();
    return ContributionRepository(gateway, actor.id).locations();
  }
}

class RecordSaveCommand {
  const RecordSaveCommand(this.revision, this.fields, this.note);
  final AccountRecordVersion revision;
  final AccountRecordFields fields;
  final String note;
  void validate() {
    fields.validate();
    if (!validContributionId(revision.id) ||
        revision.version < 1 ||
        note.trim().isEmpty ||
        note.runes.length > 4000) {
      throw const ContributionFailure('INVALID_INPUT');
    }
  }

  Map<String, dynamic> toParams() => {
    'p_id': revision.id,
    'p_version': revision.version,
    'p_fields': fields.toJson(),
    'p_note': note,
  };
}

class RecordSaveMutation {
  RecordSaveMutation(this.repository)
    : _mutation = ContributionMutation(
        ContributionRepository(repository.gateway, repository.actor.id),
      );
  final ConnectedRecordRepository repository;
  final ContributionMutation _mutation;
  RecordSaveCommand? _pending;
  bool get uncertain => _mutation.uncertain;
  bool get busy => _mutation.busy;
  Future<AccountRecordVersion> send(RecordSaveCommand command) async {
    repository.checkActor();
    if (uncertain) throw const ContributionFailure('UNCERTAIN');
    if (busy) throw const ContributionFailure('BUSY');
    command.validate();
    _pending = command;
    return _send();
  }

  Future<AccountRecordVersion> retry() async {
    repository.checkActor();
    if (!uncertain || _pending == null) {
      throw const ContributionFailure('INVALID_INPUT');
    }
    return _send();
  }

  Future<AccountRecordVersion> _send() async {
    final command = _pending!;
    try {
      final result = await _mutation.send(
        'update_heritage_record',
        command.toParams(),
        (raw) {
          final result = AccountRecordVersion.fromJson(raw);
          if (result.id != command.revision.id ||
              result.version != command.revision.version + 1) {
            throw const FormatException('Unconfirmed record save');
          }
          return result;
        },
      );
      repository.checkActor();
      return result;
    } finally {
      if (!_mutation.busy && !_mutation.uncertain) _pending = null;
    }
  }
}
