import 'dart:async';

import 'connected_review_test_support.dart';

/// Synthetic API contract responses only; authorization is tested in SQL.
class DashboardTestGateway extends ReviewTestGateway {
  int? registered = 7, pending = 12;
  int countRequests = 0;
  Object? countError;
  Completer<Object?>? response;

  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    if (name != 'read_admin_dashboard_counts') {
      final previous = state;
      final result = await super.rpc(name, params);
      if (name == 'transition_submission' && previous != state) {
        if (state == 'APPROVED') registered = registered! + 1;
        if (['APPROVED', 'CHANGES_REQUESTED', 'REJECTED'].contains(state)) {
          pending = pending! - 1;
        }
      }
      return result;
    }
    calls.add((name, Map.of(params)));
    countRequests++;
    if (countError != null) throw countError!;
    if (response != null) return response!.future;
    return {
      'registeredHeritageRecords': registered,
      'pendingSubmissions': pending,
    };
  }
}
