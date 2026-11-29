import 'package:flutter_riverpod/flutter_riverpod.dart';

bool isLocationId(Object? value) =>
    value is String &&
    RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(value);

String _text(Map value, String key) {
  final text = value[key];
  if (text is! String || text.trim().isEmpty || text.runes.length > 300) {
    throw const FormatException('Invalid location text');
  }
  return text;
}

/// Canonical backend IDs, never the static discovery/demo geography.
class PilotLocationName {
  const PilotLocationName(this.id, this.nameEn, this.nameBn);
  final String id, nameEn, nameBn;
  factory PilotLocationName.fromJson(Map value) {
    if (!isLocationId(value['id'])) throw const FormatException('Invalid ID');
    return PilotLocationName(
      value['id'] as String,
      _text(value, 'nameEn'),
      _text(value, 'nameBn'),
    );
  }
}

class PilotLocation {
  const PilotLocation({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameBn,
    required this.geography,
    this.division,
    this.district,
  });
  final String id, code, nameEn, nameBn;
  final Map<String, String> geography;
  final PilotLocationName? division, district;

  factory PilotLocation.fromJson(Object? value) {
    if (value is! Map || !isLocationId(value['id'])) {
      throw const FormatException('Invalid location');
    }
    final geo = value['geography'];
    const keys = ['divisionId', 'districtId', 'upazilaId'];
    if (geo is! Map ||
        geo.length != keys.length ||
        !keys.every((key) => isLocationId(geo[key])) ||
        geo['upazilaId'] != value['id']) {
      throw const FormatException('Invalid location hierarchy');
    }
    return PilotLocation(
      id: value['id'] as String,
      code: _text(value, 'code'),
      nameEn: _text(value, 'nameEn'),
      nameBn: _text(value, 'nameBn'),
      geography: Map.unmodifiable({
        for (final key in keys) key: geo[key] as String,
      }),
      division: value['division'] is Map
          ? PilotLocationName.fromJson(value['division'] as Map)
          : null,
      district: value['district'] is Map
          ? PilotLocationName.fromJson(value['district'] as Map)
          : null,
    );
  }
}

typedef LocationRpc =
    Future<Object?> Function(String name, Map<String, dynamic> params);

class PilotLocationFailure implements Exception {
  const PilotLocationFailure();
  @override
  String toString() => 'LOCATIONS_UNAVAILABLE';
}

/// api.list_locations is intentionally public. No identity, private table or
/// contribution repository is required to populate a pre-sign-in picker.
class PilotLocationRepository {
  PilotLocationRepository(this.rpc);
  final LocationRpc rpc;

  Future<List<PilotLocation>> locations() async {
    try {
      return await _load().timeout(const Duration(seconds: 25));
    } on Object {
      throw const PilotLocationFailure();
    }
  }

  Future<List<PilotLocation>> _load() async {
    Future<List<Map>> rows(String? parent, String kind) async {
      final data = await rpc('list_locations', {'p_parent_id': parent});
      if (data is! List || data.length > 100) {
        throw const FormatException('Invalid locations');
      }
      return data.map((value) {
        if (value is! Map ||
            !isLocationId(value['id']) ||
            value['parentId'] != parent ||
            value['kind'] != kind) {
          throw const FormatException('Invalid hierarchy');
        }
        for (final key in ['code', 'nameEn', 'nameBn']) {
          _text(value, key);
        }
        return value;
      }).toList();
    }

    final result = <PilotLocation>[];
    for (final division in await rows(null, 'DIVISION')) {
      for (final district in await rows(division['id'] as String, 'DISTRICT')) {
        for (final upazila in await rows(district['id'] as String, 'UPAZILA')) {
          result.add(
            PilotLocation.fromJson({
              ...upazila,
              'division': division,
              'district': district,
              'geography': {
                'divisionId': division['id'],
                'districtId': district['id'],
                'upazilaId': upazila['id'],
              },
            }),
          );
        }
      }
    }
    if (result.map((value) => value.id).toSet().length != result.length) {
      throw const FormatException('Duplicate locations');
    }
    return List.unmodifiable(result);
  }
}

final pilotLocationRepositoryProvider = Provider<PilotLocationRepository?>(
  (ref) => null,
);

final enabledPilotLocationsProvider = FutureProvider<List<PilotLocation>>((
  ref,
) {
  final repository = ref.watch(pilotLocationRepositoryProvider);
  if (repository == null) throw const PilotLocationFailure();
  return repository.locations();
}, retry: (_, _) => null);
