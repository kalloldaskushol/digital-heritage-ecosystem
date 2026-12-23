import 'dart:async';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'connected_review_test_support.dart';

const accountRecordId = '40000000-0000-4000-8000-000000000001';
const editorId = '10000000-0000-4000-8000-000000000008';
Map<String, dynamic> cloneRecord(Map<String, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

/// Injected contract fixture, not a substitute for hosted authorization testing.
class RecordTestGateway extends ReviewTestGateway {
  RecordTestGateway() {
    userId = editorId;
    sourceContent = cloneRecord(content);
    revisions[1] = cloneRecord(record);
  }
  late Map<String, dynamic> sourceContent;
  Map<String, dynamic> editorial = {
    'titleBangla': '',
    'visitingHours': '',
    'conditions': '',
    'etiquette': '',
  };
  final revisions = <int, Map<String, dynamic>>{};
  int recordWrites = 0;
  String note = '';
  bool catalogImported = false;
  List<Map<String, dynamic>>? recordRows;
  Map<String, dynamic> get record => {
    'id': accountRecordId,
    'version': version,
    'currentVersion': version,
    'content': cloneRecord(content),
    'sourceContent': cloneRecord(sourceContent),
    'editorial': {...editorial},
    'changeNote': note,
    'createdAt': '2026-11-27T01:00:00Z',
    'originatingSubmissionId': catalogImported
        ? null
        : '20000000-0000-4000-8000-000000000001',
    'verification': 'UNDER_REVIEW',
    'sourceReview': 'SOURCE_REVIEW_PENDING',
    'authority': 'NON_AUTHORITATIVE_PROTOTYPE',
    'publication': 'NOT_PUBLISHED',
  };
  Map<String, dynamic> get summary => {
    'id': accountRecordId,
    'version': version,
    'title': content['title'],
    'titleBangla': editorial['titleBangla'],
    'category': content['category'],
    'upazilaId': (content['geography'] as Map)['upazilaId'],
    'createdAt': '2026-11-27T01:00:00Z',
    'updatedAt': '2026-11-27T01:00:00Z',
    'catalogImported': catalogImported,
  };
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    if (![
      'list_heritage_records',
      'read_heritage_record',
      'list_record_revisions',
      'update_heritage_record',
    ].contains(name)) {
      return super.rpc(name, params);
    }
    calls.add((name, cloneRecord(params)));
    if (intercept != null) return intercept!(name, params);
    if (name == 'list_heritage_records') {
      if (denyRead || empty) return [];
      final rows = recordRows ?? [summary];
      final start =
          rows.indexWhere((row) => row['id'] == params['p_before_id']) + 1;
      return rows.skip(start).take(params['p_limit'] as int).toList();
    }
    if (denyRead || params['p_id'] != accountRecordId) {
      throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
    }
    if (name == 'read_heritage_record') {
      final v = params['p_version'] as int?;
      final snapshot = v == null || v == version ? record : revisions[v];
      if (snapshot == null) {
        throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
      }
      return {...cloneRecord(snapshot), 'currentVersion': version};
    }
    if (name == 'list_record_revisions') {
      final before = params['p_before_version'] as int?;
      return [
        for (final v in revisions.keys.toList()..sort((a, b) => b.compareTo(a)))
          if (before == null || v < before)
            {
              'version': v,
              'createdAt': '2026-11-27T01:00:00Z',
              'action': v != 1
                  ? 'RECORD_UPDATED'
                  : catalogImported
                  ? 'CATALOG_IMPORTED'
                  : 'CANDIDATE_CREATED',
            },
      ].take(10).toList();
    }
    if (denyDecision) {
      throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
    }
    final key = params['p_key'] as String;
    if (results.containsKey(key)) return results[key];
    if (params['p_version'] != version) {
      throw const PostgrestException(
        message: 'VERSION_CONFLICT',
        code: 'PT412',
      );
    }
    final fields = cloneRecord(params['p_fields'] as Map<String, dynamic>);
    content = {
      ...content,
      for (final key in ['title', 'description', 'history']) key: fields[key],
    };
    editorial = {
      for (final key in [
        'titleBangla',
        'visitingHours',
        'conditions',
        'etiquette',
      ])
        key: fields[key],
    };
    note = params['p_note'] as String;
    version++;
    recordWrites++;
    revisions[version] = cloneRecord(record);
    final result = {'id': accountRecordId, 'version': version};
    results[key] = result;
    if (loseResponseOn == name) {
      loseResponseOn = null;
      throw TimeoutException('lost response');
    }
    return result;
  }
}
