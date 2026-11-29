import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'contribution_repository.dart';
import 'pilot_location_repository.dart' show isLocationId;

class HomeUpazila {
  const HomeUpazila(this.location, {required this.selectable});
  final PilotLocation location;
  // A stored home remains readable when an operator disables that location.
  final bool selectable;

  static HomeUpazila? decode(Object? response) {
    if (response is! Map ||
        response.length != 1 ||
        !response.containsKey('homeUpazila')) {
      throw const FormatException('Invalid home area response');
    }
    final value = response['homeUpazila'];
    if (value == null) return null;
    if (value is! Map || value['selectable'] is! bool) {
      throw const FormatException('Invalid home area');
    }
    return HomeUpazila(
      PilotLocation.fromJson(value),
      selectable: value['selectable'] as bool,
    );
  }
}

class HomeUpazilaFailure implements Exception {
  const HomeUpazilaFailure(this.code);
  final String code;
  @override
  String toString() => code;
}

/// Session-owned profile data only. Home area never becomes an Admin grant.
class HomeUpazilaRepository {
  HomeUpazilaRepository(this.gateway, this.owner);
  final ContributionGateway gateway;
  final String owner;

  void _checkOwner() {
    if (gateway.userId != owner) {
      throw const HomeUpazilaFailure('SESSION_REQUIRED');
    }
  }

  Future<HomeUpazila?> _run(Future<Object?> Function() run) async {
    _checkOwner();
    try {
      final response = await run().timeout(const Duration(seconds: 25));
      _checkOwner();
      return HomeUpazila.decode(response);
    } on HomeUpazilaFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw HomeUpazilaFailure(switch (error.code) {
        'PT401' => 'SESSION_REQUIRED',
        'PT403' || '42501' => 'ACCESS_DENIED',
        'PT422' => 'INVALID_HOME_UPAZILA',
        _ => 'UNAVAILABLE',
      });
    } on Object {
      throw const HomeUpazilaFailure('UNAVAILABLE');
    }
  }

  Future<HomeUpazila?> read() =>
      _run(() => gateway.rpc('read_own_home_upazila', {}));

  Future<HomeUpazila> update(String upazilaId) async {
    _checkOwner();
    if (!isLocationId(upazilaId)) {
      throw const HomeUpazilaFailure('INVALID_HOME_UPAZILA');
    }
    final result = await _run(
      () => gateway.rpc('update_own_home_upazila', {'p_upazila_id': upazilaId}),
    );
    if (result == null ||
        result.location.id.toLowerCase() != upazilaId.toLowerCase()) {
      throw const HomeUpazilaFailure('UNAVAILABLE');
    }
    return result;
  }
}

final homeUpazilaRepositoryProvider =
    Provider.family<HomeUpazilaRepository, String>(
      (ref, owner) =>
          HomeUpazilaRepository(ref.watch(contributionGatewayProvider)!, owner),
    );
