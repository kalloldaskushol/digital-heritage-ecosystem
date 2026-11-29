import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'contribution_test_support.dart';

const reviewerId = '10000000-0000-4000-8000-000000000003';

class ReviewTestAccounts implements AccountRepository {
  ReviewTestAccounts(this.gateway);
  final ReviewTestGateway gateway;
  final events = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => events.stream;
  @override
  Future<AccountIdentity?> readIdentity() async => gateway.userId == null
      ? null
      : AccountIdentity(
          id: gateway.userId!,
          role: gateway.role,
          email: 'reviewer@example.test',
        );
  @override
  Future<void> signIn(String email, String password) async {
    gateway.userId = reviewerId;
    events.add(null);
  }

  @override
  Future<void> signOut() async {
    gateway.userId = null;
    events.add(null);
  }

  @override
  Future<void> register(
    String name,
    String email,
    String password, {
    String? homeUpazilaId,
  }) async {}
}

/// API contract fixture only. Real authorization is tested separately using the
/// existing SQL suite; this mock does not claim to emulate hosted Auth or RLS.
class ReviewTestGateway extends TestContributionGateway {
  ReviewTestGateway() {
    userId = reviewerId;
    state = 'SUBMITTED';
  }
  String role = 'ADMIN';
  bool denyRead = false, denyDecision = false;
  int downloadCount = 0;
  final reviews = <Map<String, dynamic>>[];
  List<Map<String, dynamic>>? queueRows;
  Map<String, dynamic> get snapshot => {
    ...currentVersion,
    'content': content,
    'reviews': reviews,
  };
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    if (![
      'list_review_queue',
      'read_review_submission',
      'transition_submission',
      'read_evidence_upload',
    ].contains(name)) {
      return super.rpc(name, params);
    }
    calls.add((name, jsonDecode(jsonEncode(params)) as Map<String, dynamic>));
    if (intercept != null) return intercept!(name, params);
    if (name == 'list_review_queue') {
      return queueRows ??
          (empty || !['SUBMITTED', 'UNDER_REVIEW'].contains(state)
              ? []
              : [
                  {...currentVersion, 'createdAt': '2026-11-27T01:00:00Z'},
                ]);
    }
    if (name == 'read_review_submission') {
      if (denyRead) {
        throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
      }
      return {...snapshot, 'id': params['p_id']};
    }
    if (name == 'read_evidence_upload') {
      if (denyRead) {
        throw const PostgrestException(message: 'NOT_FOUND', code: 'PT404');
      }
      return evidence.firstWhere((v) => v['id'] == params['p_id']);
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
    final next = params['p_next'] as String;
    if (!((state == 'SUBMITTED' && next == 'UNDER_REVIEW') ||
        (state == 'UNDER_REVIEW' &&
            ['APPROVED', 'CHANGES_REQUESTED', 'REJECTED'].contains(next)))) {
      throw const PostgrestException(
        message: 'INVALID_TRANSITION',
        code: 'PT409',
      );
    }
    reviews.add({
      'fromState': state,
      'toState': next,
      'citizenMessage': params['p_citizen_message'],
      'internalNote': params['p_internal_note'],
    });
    state = next;
    version++;
    final result = jsonDecode(jsonEncode(currentVersion));
    results[key] = result;
    if (loseResponseOn == name) {
      loseResponseOn = null;
      throw TimeoutException('lost response');
    }
    return result;
  }

  @override
  Future<Uint8List> download(String path) {
    downloadCount++;
    return super.download(path);
  }
}
