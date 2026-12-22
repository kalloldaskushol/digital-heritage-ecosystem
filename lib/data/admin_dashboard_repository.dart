import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_repository.dart';
import 'contribution_repository.dart';
import 'pilot_location_repository.dart';

/// Null means no authorized area for that metric. Zero is a successful count.
class AdminDashboardCounts {
  const AdminDashboardCounts({
    required this.registeredHeritageRecords,
    required this.pendingSubmissions,
  });
  final int? registeredHeritageRecords, pendingSubmissions;

  factory AdminDashboardCounts.fromJson(Object? value) {
    const keys = {'registeredHeritageRecords', 'pendingSubmissions'};
    if (value is! Map<String, dynamic> ||
        value.length != keys.length ||
        !value.keys.every(keys.contains)) {
      throw const FormatException('Invalid dashboard totals');
    }
    int? count(String key) {
      final number = value[key];
      if (number == null) return null;
      if (number is! int || number < 0 || number > 9007199254740991) {
        throw const FormatException('Invalid dashboard count');
      }
      return number;
    }

    return AdminDashboardCounts(
      registeredHeritageRecords: count('registeredHeritageRecords'),
      pendingSubmissions: count('pendingSubmissions'),
    );
  }
}

final adminDashboardCountsProvider = FutureProvider.autoDispose
    .family<AdminDashboardCounts, AccountIdentity>(
      (ref, actor) => AdminDashboardRepository(
        ref.watch(contributionGatewayProvider)!,
        actor,
      ).read(),
      retry: (_, _) => null,
    );

class AdminGeographicScope {
  const AdminGeographicScope({
    required this.allPilotAreas,
    required this.areas,
  });
  final bool allPilotAreas;
  final List<PilotLocationName> areas;

  factory AdminGeographicScope.fromJson(Object? value) {
    if (value is! Map ||
        value['allPilotAreas'] is! bool ||
        value['areas'] is! List) {
      throw const FormatException('Invalid Admin geographic scope');
    }
    final areas = (value['areas'] as List).map((area) {
      if (area is! Map) {
        throw const FormatException('Invalid Admin area');
      }
      return PilotLocationName.fromJson(area);
    });
    return AdminGeographicScope(
      allPilotAreas: value['allPilotAreas'] as bool,
      areas: List.unmodifiable(areas),
    );
  }
}

final adminGeographicScopeProvider = FutureProvider.autoDispose
    .family<AdminGeographicScope, AccountIdentity>(
      (ref, actor) => AdminDashboardRepository(
        ref.watch(contributionGatewayProvider)!,
        actor,
      ).readGeographicScope(),
      retry: (_, _) => null,
    );

/// A role label only gates UI. The no-argument RPC decides every scope and
/// permission on the server; never infer totals from a paginated queue/list.
class AdminDashboardRepository {
  AdminDashboardRepository(this.gateway, this.actor);
  final ContributionGateway gateway;
  final AccountIdentity actor;

  void _checkActor() {
    if (gateway.userId != actor.id) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
    if (!['ADMIN', 'SUPER_ADMIN'].contains(actor.role)) {
      throw const ContributionFailure('REVIEW_ACCESS_REQUIRED');
    }
  }

  Future<AdminDashboardCounts> read() =>
      _read('read_admin_dashboard_counts', AdminDashboardCounts.fromJson);

  Future<AdminGeographicScope> readGeographicScope() =>
      _read('read_admin_geographic_scope', AdminGeographicScope.fromJson);

  Future<T> _read<T>(String rpc, T Function(Object?) decode) async {
    _checkActor();
    try {
      final result = await gateway
          .rpc(rpc, const {})
          .timeout(const Duration(seconds: 25));
      _checkActor();
      return decode(result);
    } on ContributionFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw ContributionFailure(switch (error.code) {
        'PT401' => 'SESSION_REQUIRED',
        'PT403' => 'ACCOUNT_UNAVAILABLE',
        _ => 'UNAVAILABLE',
      });
    } on Object {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }
}
