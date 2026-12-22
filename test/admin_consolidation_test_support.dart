import 'package:supabase_flutter/supabase_flutter.dart';
import 'connected_record_test_support.dart';

/// Local RPC contract fixture. Actual scope/permission enforcement is covered
/// by the disposable SQL regressions, not inferred from this mock.
class WorkspaceTestGateway extends RecordTestGateway {
  bool reviewOnly = false;
  bool scopeUnavailable = false;
  List<Map<String, String>> assignedAreas = [
    {
      'id': '20000000-0000-4000-8000-000000000003',
      'nameEn': 'Sylhet Sadar',
      'nameBn': 'সিলেট সদর',
    },
  ];
  int countRequests = 0;
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    if (name == 'read_admin_geographic_scope') {
      calls.add((name, Map.of(params)));
      if (scopeUnavailable) {
        throw const PostgrestException(message: 'UNAVAILABLE', code: '503');
      }
      return {
        'allPilotAreas': role == 'SUPER_ADMIN',
        'areas': role == 'SUPER_ADMIN' ? [] : assignedAreas,
      };
    }
    if (name == 'read_admin_dashboard_counts') {
      calls.add((name, Map.of(params)));
      countRequests++;
      return {'registeredHeritageRecords': 7, 'pendingSubmissions': 12};
    }
    if (reviewOnly && name == 'list_heritage_records') {
      calls.add((name, Map.of(params)));
      return [];
    }
    if (reviewOnly &&
        [
          'read_heritage_record',
          'list_record_revisions',
          'update_heritage_record',
        ].contains(name)) {
      calls.add((name, Map.of(params)));
      throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
    }
    if (name == 'list_review_queue') {
      calls.add((name, Map.of(params)));
      final cursor = params['p_before_id'] as String?;
      final start = cursor == null ? 0 : int.parse(cursor.split('-').last) + 1;
      final limit = params['p_limit'] as int;
      return [
        for (var i = start; i < 12 && i < start + limit; i++)
          {
            ...currentVersion,
            'id': '60000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
            'createdAt': '2026-11-27T01:00:00Z',
          },
      ];
    }
    return super.rpc(name, params);
  }
}
