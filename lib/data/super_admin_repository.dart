import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_repository.dart';
import 'contribution_repository.dart';
import 'home_upazila_repository.dart';

Map<String, dynamic> _object(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Invalid Super Admin response');
  }
  return value;
}

String _id(Object? value) {
  if (!validContributionId(value)) throw const FormatException('Invalid ID');
  return value as String;
}

String _text(Object? value, [int limit = 320]) {
  if (value is! String || value.runes.length > limit) {
    throw const FormatException('Invalid text');
  }
  return value;
}

int _count(Object? value) {
  if (value is! int || value < 0 || value > 9007199254740991) {
    throw const FormatException('Invalid count');
  }
  return value;
}

class SuperArea {
  const SuperArea(this.id, this.kind, this.nameEn, this.nameBn);
  final String id, kind, nameEn, nameBn;
  factory SuperArea.fromJson(Object? value) {
    final v = _object(value);
    if (!['DISTRICT', 'UPAZILA'].contains(v['kind'])) {
      throw const FormatException('Invalid assignment level');
    }
    return SuperArea(
      _id(v['id']),
      v['kind'] as String,
      _text(v['nameEn']),
      _text(v['nameBn']),
    );
  }
}

class UpazilaTotals {
  const UpazilaTotals(
    this.id,
    this.nameEn,
    this.nameBn,
    this.registered,
    this.pending,
  );
  final String id, nameEn, nameBn;
  final int registered, pending;
  factory UpazilaTotals.fromJson(Object? value) {
    final v = _object(value);
    return UpazilaTotals(
      _id(v['upazilaId']),
      _text(v['nameEn']),
      _text(v['nameBn']),
      _count(v['registeredHeritageRecords']),
      _count(v['pendingSubmissions']),
    );
  }
}

class SuperOverview {
  SuperOverview(
    this.locationId,
    this.registered,
    this.pending,
    List<UpazilaTotals> rows,
  ) : rows = List.unmodifiable(rows);
  final String locationId;
  final int registered, pending;
  final List<UpazilaTotals> rows;
  factory SuperOverview.fromJson(Object? value) {
    final v = _object(value), raw = v['rows'];
    if (raw is! List || raw.length > 1000) {
      throw const FormatException('Invalid chart rows');
    }
    final rows = raw.map(UpazilaTotals.fromJson).toList();
    final registered = _count(v['registeredHeritageRecords']),
        pending = _count(v['pendingSubmissions']);
    if (rows.map((r) => r.id).toSet().length != rows.length ||
        rows.fold(0, (n, r) => n + r.registered) != registered ||
        rows.fold(0, (n, r) => n + r.pending) != pending) {
      throw const FormatException('Inconsistent chart totals');
    }
    return SuperOverview(_id(v['locationId']), registered, pending, rows);
  }
}

const assignablePermissions = ['contributions.review', 'records.maintain'];

class AdminAreaGrant {
  AdminAreaGrant(
    this.id,
    this.locationId,
    this.status,
    List<String> permissions,
  ) : permissions = List.unmodifiable(permissions);
  final String id, locationId, status;
  final List<String> permissions;
  bool get supported => permissions.every(assignablePermissions.contains);
  factory AdminAreaGrant.fromJson(Object? value) {
    final v = _object(value), permissions = v['permissions'];
    if (!['ACTIVE', 'SUSPENDED'].contains(v['status']) ||
        permissions is! List ||
        permissions.any((p) => p is! String) ||
        permissions.toSet().length != permissions.length) {
      throw const FormatException('Invalid grant');
    }
    return AdminAreaGrant(
      _id(v['id']),
      _id(v['locationId']),
      v['status'] as String,
      permissions.cast<String>(),
    );
  }
}

class SuperPerson {
  SuperPerson({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.version,
    required this.eligible,
    required this.home,
    required List<AdminAreaGrant> grants,
    required List<SuperArea> assignedLocations,
  }) : grants = List.unmodifiable(grants),
       assignedLocations = List.unmodifiable(assignedLocations);
  final String id, name, email, role, status;
  final int version;
  final bool eligible;
  final HomeUpazila? home;
  final List<AdminAreaGrant> grants;
  final List<SuperArea> assignedLocations;
  factory SuperPerson.fromJson(Object? value) {
    final v = _object(value),
        grants = v['grants'],
        areas = v['assignedLocations'];
    if (!['USER', 'ADMIN'].contains(v['role']) ||
        !['ACTIVE', 'SUSPENDED'].contains(v['status']) ||
        v['eligibleForAdminAccess'] is! bool ||
        !v.containsKey('homeUpazila') ||
        grants is! List ||
        areas is! List ||
        _count(v['version']) < 1) {
      throw const FormatException('Invalid person');
    }
    final decodedGrants = grants.map(AdminAreaGrant.fromJson).toList(),
        locations = areas.map(SuperArea.fromJson).toList();
    if (decodedGrants.map((g) => g.locationId).toSet().length !=
            decodedGrants.length ||
        locations.map((l) => l.id).toSet().length != locations.length ||
        decodedGrants.any((g) => !locations.any((l) => l.id == g.locationId))) {
      throw const FormatException('Incomplete assignments');
    }
    return SuperPerson(
      id: _id(v['id']),
      name: _text(v['displayName'], 200),
      email: v['email'] == null ? '' : _text(v['email']),
      role: v['role'] as String,
      status: v['status'] as String,
      version: v['version'] as int,
      eligible: v['eligibleForAdminAccess'] as bool,
      home: HomeUpazila.decode({'homeUpazila': v['homeUpazila']}),
      grants: decodedGrants,
      assignedLocations: locations,
    );
  }
}

class SuperPeoplePage {
  SuperPeoplePage(List<SuperPerson> people, this.nextCursor)
    : people = List.unmodifiable(people);
  final List<SuperPerson> people;
  final String? nextCursor;
  factory SuperPeoplePage.fromJson(Object? value) {
    final v = _object(value), raw = v['items'];
    if (raw is! List || raw.length > 10) {
      throw const FormatException('Invalid people page');
    }
    final rows = raw.map(SuperPerson.fromJson).toList();
    String? previous;
    for (final row in rows) {
      if (previous != null && row.id.compareTo(previous) <= 0) {
        throw const FormatException('Invalid page order');
      }
      previous = row.id;
    }
    final cursor = v['nextCursor'] == null ? null : _id(v['nextCursor']);
    if (cursor != null && (rows.length != 10 || rows.last.id != cursor)) {
      throw const FormatException('Invalid cursor');
    }
    return SuperPeoplePage(rows, cursor);
  }
}

final superAdminRepositoryProvider = Provider.autoDispose
    .family<SuperAdminRepository, AccountIdentity>(
      (ref, actor) =>
          SuperAdminRepository(ref.watch(contributionGatewayProvider)!, actor),
    );

class SuperAdminRepository {
  SuperAdminRepository(this.gateway, this.actor);
  final ContributionGateway gateway;
  final AccountIdentity actor;
  void checkActor() {
    if (gateway.userId != actor.id) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
    if (actor.role != 'SUPER_ADMIN') {
      throw const ContributionFailure('SUPER_ADMIN_REQUIRED');
    }
  }

  Future<T> _read<T>(
    String function,
    Map<String, dynamic> params,
    T Function(Object?) decode,
  ) async {
    checkActor();
    try {
      final raw = await gateway
          .rpc(function, params)
          .timeout(const Duration(seconds: 25));
      checkActor();
      return decode(raw);
    } on ContributionFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw ContributionFailure(switch (e.code) {
        'PT401' => 'SESSION_REQUIRED',
        'PT403' || '42501' => 'SUPER_ADMIN_REQUIRED',
        'PT404' => 'NOT_FOUND',
        'PT422' => 'INVALID_INPUT',
        _ => 'UNAVAILABLE',
      });
    } on Object {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }

  Future<SuperOverview> overview(String location) => _read(
    'read_super_admin_overview',
    {'p_location_id': _id(location)},
    (raw) {
      final data = SuperOverview.fromJson(raw);
      if (data.locationId != location) {
        throw const FormatException('Wrong chart selection');
      }
      return data;
    },
  );
  Future<SuperPeoplePage> people({
    String search = '',
    String? home,
    bool areaNotSet = false,
    String? after,
  }) => _read(
    'list_super_admin_people',
    {
      'p_search': search,
      'p_home_upazila_id': home,
      'p_area_not_set': areaNotSet,
      'p_after_id': after,
      'p_limit': 10,
    },
    (raw) {
      final page = SuperPeoplePage.fromJson(raw);
      if (after != null && page.people.any((p) => p.id.compareTo(after) <= 0)) {
        throw const FormatException('Stale page');
      }
      return page;
    },
  );
  Future<SuperPerson> person(String id) =>
      _read('read_super_admin_person', {'p_id': _id(id)}, (raw) {
        final person = SuperPerson.fromJson(raw);
        if (person.id != id) throw const FormatException('Wrong person');
        return person;
      });
}

class AdminAssignment {
  AdminAssignment({
    required this.target,
    required this.location,
    List<String> permissions = assignablePermissions,
    required this.status,
    required this.version,
    required this.reason,
  }) : permissions = List.unmodifiable(permissions);
  final String target, location, status, reason;
  final int version;
  final List<String> permissions;
  void validate() {
    if (!validContributionId(target) ||
        !validContributionId(location) ||
        version < 1 ||
        !['ACTIVE', 'SUSPENDED'].contains(status) ||
        reason.trim().isEmpty ||
        reason.runes.length > 2000 ||
        permissions.isEmpty ||
        permissions.length > assignablePermissions.length ||
        (status == 'ACTIVE' &&
            permissions.length != assignablePermissions.length) ||
        permissions.toSet().length != permissions.length ||
        permissions.any((p) => !assignablePermissions.contains(p))) {
      throw const ContributionFailure('INVALID_INPUT');
    }
  }

  Map<String, dynamic> toParams() => {
    'p_target': target,
    'p_location': location,
    'p_permissions': permissions,
    'p_status': status,
    'p_version': version,
    'p_reason': reason,
  };
}

/// Retains migration 007's exact RPC, expected account version, frozen request
/// key/payload, eligibility checks and append-only audit behavior.
class AdminAssignmentMutation {
  AdminAssignmentMutation(this.repository)
    : _mutation = ContributionMutation(
        ContributionRepository(repository.gateway, repository.actor.id),
      );
  final SuperAdminRepository repository;
  final ContributionMutation _mutation;
  AdminAssignment? _pending;
  bool get uncertain => _mutation.uncertain;
  bool get busy => _mutation.busy;
  Future<void> send(AdminAssignment command) async {
    repository.checkActor();
    if (uncertain) throw const ContributionFailure('UNCERTAIN');
    command.validate();
    if (command.target == repository.actor.id) {
      throw const ContributionFailure('INVALID_INPUT');
    }
    _pending = command;
    await _send();
  }

  Future<void> retry() async {
    repository.checkActor();
    if (!uncertain || _pending == null) {
      throw const ContributionFailure('INVALID_INPUT');
    }
    await _send();
  }

  Future<void> _send() async {
    final command = _pending!;
    try {
      await _mutation.send('assign_admin_area', command.toParams(), (raw) {
        final result = _object(raw);
        final rawGrants = result['grants'];
        if (rawGrants is! List) {
          throw const FormatException('Unconfirmed grant');
        }
        final selected = rawGrants
            .map(AdminAreaGrant.fromJson)
            .where((g) => g.locationId == command.location)
            .toList();
        if (result['id'] != command.target ||
            result['version'] != command.version + 1 ||
            result['role'] != 'ADMIN' ||
            selected.length != 1 ||
            selected.single.status != command.status ||
            selected.single.permissions.length != command.permissions.length ||
            !selected.single.permissions.every(command.permissions.contains)) {
          throw const FormatException('Unconfirmed assignment');
        }
        return true;
      });
      repository.checkActor();
    } finally {
      if (!_mutation.busy && !_mutation.uncertain) _pending = null;
    }
  }
}
