import 'dart:async';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'connected_review_test_support.dart';
import 'contribution_test_support.dart';

const superActorId = '10000000-0000-4000-8000-000000000099';
const selectedPersonId = '10000000-0000-4000-8000-000000000001';
const secondPilotUpazila = '73000000-0000-4000-8000-000000000005';
Map<String, dynamic> cloneSuper(Map<String, dynamic> v) =>
    jsonDecode(jsonEncode(v)) as Map<String, dynamic>;
Map<String, dynamic> superHome() => {
  'id': upazilaId,
  'code': 'test-upazila',
  'nameEn': 'Jaintiapur',
  'nameBn': 'জৈন্তাপুর',
  'geography': geography,
  'selectable': true,
};
Map<String, dynamic> emptyPerson(int n) => {
  'id': '10000000-0000-4000-8000-${n.toString().padLeft(12, '0')}',
  'displayName': 'Citizen $n বাংলা',
  'email': 'citizen$n@example.test',
  'role': 'USER',
  'status': 'ACTIVE',
  'version': 1,
  'eligibleForAdminAccess': true,
  'homeUpazila': n == 1 ? superHome() : null,
  'grants': <Map<String, dynamic>>[],
  'assignedLocations': <Map<String, dynamic>>[],
};

/// Synthetic API contract fixture only. SQL tests exercise real permission,
/// scope, eligibility, audit and count semantics in disposable local databases.
class SuperTestGateway extends ReviewTestGateway {
  SuperTestGateway() {
    userId = superActorId;
    role = 'SUPER_ADMIN';
  }
  final peopleRows = [for (var i = 1; i <= 13; i++) emptyPerson(i)];
  final accessAudit = <Map<String, dynamic>>[];
  int assignmentWrites = 0;
  bool denySuper = false;
  bool failLocations = false;
  bool incompleteAssignmentResponse = false;
  Object? overviewError, peopleError;
  Completer<Object?>? overviewResponse;
  Map<String, dynamic> overview(String id) => {
    'locationId': id,
    'registeredHeritageRecords': id == districtId
        ? 4
        : (id == upazilaId ? 3 : 1),
    'pendingSubmissions': id == districtId ? 14 : (id == upazilaId ? 12 : 2),
    'rows': [
      if (id == districtId || id == upazilaId)
        {
          'upazilaId': upazilaId,
          'nameEn': 'Jaintiapur',
          'nameBn': 'জৈন্তাপুর',
          'registeredHeritageRecords': 3,
          'pendingSubmissions': 12,
        },
      if (id == districtId || id == secondPilotUpazila)
        {
          'upazilaId': secondPilotUpazila,
          'nameEn': 'Gowainghat',
          'nameBn': 'গোয়াইনঘাট',
          'registeredHeritageRecords': 1,
          'pendingSubmissions': 2,
        },
    ],
  };
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    if (name == 'list_locations' && failLocations) {
      throw StateError('Synthetic location failure');
    }
    if (name == 'list_locations' && params['p_parent_id'] == districtId) {
      final rows = await super.rpc(name, params) as List;
      return [
        ...rows,
        {
          'id': secondPilotUpazila,
          'parentId': districtId,
          'kind': 'UPAZILA',
          'code': 'gowainghat',
          'nameEn': 'Gowainghat',
          'nameBn': 'গোয়াইনঘাট',
        },
      ];
    }
    if (![
      'read_super_admin_overview',
      'list_super_admin_people',
      'read_super_admin_person',
      'assign_admin_area',
    ].contains(name)) {
      return super.rpc(name, params);
    }
    calls.add((name, cloneSuper(params)));
    if (denySuper) {
      throw const PostgrestException(
        message: 'SUPER_ADMIN_REQUIRED',
        code: 'PT403',
      );
    }
    if (name == 'read_super_admin_overview') {
      if (overviewError != null) throw overviewError!;
      if (overviewResponse != null) return overviewResponse!.future;
      return overview(params['p_location_id'] as String);
    }
    if (name == 'list_super_admin_people') {
      if (peopleError != null) throw peopleError!;
      final needle = (params['p_search'] as String).toLowerCase();
      final rows = peopleRows
          .where(
            (p) =>
                ((p['displayName'] as String).toLowerCase().contains(needle) ||
                    (p['email'] as String).toLowerCase().contains(needle)) &&
                (params['p_home_upazila_id'] == null ||
                    (p['homeUpazila'] as Map?)?['id'] ==
                        params['p_home_upazila_id']) &&
                (params['p_area_not_set'] != true ||
                    p['homeUpazila'] == null) &&
                (params['p_after_id'] == null ||
                    (p['id'] as String).compareTo(
                          params['p_after_id'] as String,
                        ) >
                        0),
          )
          .toList();
      return {
        'items': rows.take(10).map(cloneSuper).toList(),
        'nextCursor': rows.length > 10 ? rows[9]['id'] : null,
      };
    }
    final row = peopleRows
        .where(
          (p) =>
              p['id'] ==
              params[name == 'read_super_admin_person' ? 'p_id' : 'p_target'],
        )
        .firstOrNull;
    if (row == null) {
      throw const PostgrestException(
        message: 'PERSON_NOT_FOUND',
        code: 'PT404',
      );
    }
    if (name == 'read_super_admin_person') return cloneSuper(row);
    if (row['eligibleForAdminAccess'] != true) {
      throw const PostgrestException(
        message: 'TARGET_UNAVAILABLE',
        code: 'PT403',
      );
    }
    final retry = params['p_key'] as String;
    if (results.containsKey(retry)) return results[retry];
    if (row['version'] != params['p_version']) {
      throw const PostgrestException(
        message: 'VERSION_CONFLICT',
        code: 'PT412',
      );
    }
    final location = params['p_location'] as String;
    final grants = (row['grants'] as List).cast<Map<String, dynamic>>();
    final existing = grants
        .where((g) => g['locationId'] == location)
        .firstOrNull;
    if (existing == null && params['p_status'] == 'SUSPENDED') {
      throw const PostgrestException(
        message: 'INVALID_ASSIGNMENT',
        code: 'PT422',
      );
    }
    final grant =
        existing ??
        {'id': '30000000-0000-4000-8000-000000000001', 'locationId': location};
    grant['status'] = params['p_status'];
    grant['permissions'] = List.of(params['p_permissions'] as List);
    if (existing == null) {
      grants.add(grant);
      row['grants'] = grants;
      (row['assignedLocations'] as List).add({
        'id': location,
        'kind': location == districtId ? 'DISTRICT' : 'UPAZILA',
        'nameEn': location == districtId ? 'Sylhet' : 'Jaintiapur',
        'nameBn': location == districtId ? 'সিলেট' : 'জৈন্তাপুর',
      });
    }
    row['role'] = 'ADMIN';
    row['version'] = (row['version'] as int) + 1;
    assignmentWrites++;
    accessAudit.add({
      'reason': params['p_reason'],
      'target': row['id'],
      'version': row['version'],
    });
    final saved = cloneSuper(row);
    results[retry] = saved;
    if (incompleteAssignmentResponse) {
      incompleteAssignmentResponse = false;
      return {
        'id': saved['id'],
        'version': saved['version'],
        'role': saved['role'],
      };
    }
    if (loseResponseOn == name) {
      loseResponseOn = null;
      throw TimeoutException('Synthetic lost response');
    }
    return saved;
  }
}
