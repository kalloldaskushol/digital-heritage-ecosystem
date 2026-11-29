import 'dart:async';

import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/home_upazila_repository.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'contribution_test_support.dart';

Map<String, dynamic> selectedHome({bool selectable = true}) => {
  'homeUpazila': {
    'id': upazilaId,
    'code': 'jaintiapur',
    'nameEn': 'Jaintiapur',
    'nameBn': 'জৈন্তাপুর',
    'geography': geography,
    'selectable': selectable,
  },
};

Matcher failure(String code) =>
    isA<HomeUpazilaFailure>().having((value) => value.code, 'safe code', code);

void main() {
  late TestContributionGateway gateway;
  late HomeUpazilaRepository repository;
  setUp(() {
    gateway = TestContributionGateway();
    repository = HomeUpazilaRepository(gateway, citizenId);
  });

  test(
    'public location lookup works unsigned; contribution reads stay gated',
    () async {
      gateway.userId = null;
      final locations = await PilotLocationRepository(gateway.rpc).locations();
      expect(locations.single.id, upazilaId);
      expect(locations.single.nameBn, 'জৈন্তাপুর');
      expect(locations.single.geography, geography);
      expect(() => locations.add(locations.single), throwsUnsupportedError);
      expect(() => locations.single.geography.clear(), throwsUnsupportedError);
      expect(
        gateway.calls.every((value) => value.$1 == 'list_locations'),
        isTrue,
      );
      await expectLater(
        ContributionRepository(gateway, citizenId).locations(),
        throwsA(isA<ContributionFailure>()),
      );
    },
  );

  test(
    'malformed and failed public lookups fail safely, never fabricate locations',
    () async {
      final base = TestContributionGateway();
      for (final invalid in [
        null,
        {},
        [1],
        [
          {'id': upazilaId, 'kind': 'UPAZILA', 'parentId': null},
        ],
      ]) {
        gateway.intercept = (_, _) async => invalid;
        await expectLater(
          PilotLocationRepository(gateway.rpc).locations(),
          throwsA(isA<PilotLocationFailure>()),
        );
      }
      gateway.intercept = (name, params) async {
        final result = await base.rpc(name, params);
        return params['p_parent_id'] == districtId
            ? [...result as List, ...result]
            : result;
      };
      await expectLater(
        PilotLocationRepository(gateway.rpc).locations(),
        throwsA(isA<PilotLocationFailure>()),
      );
      gateway.intercept = (_, _) => throw StateError('Private server details');
      await expectLater(
        PilotLocationRepository(gateway.rpc).locations(),
        throwsA(isA<PilotLocationFailure>()),
      );
    },
  );

  test(
    'missing area is explicit null; malformed responses never mean Area not set',
    () async {
      gateway.intercept = (_, _) async => {'homeUpazila': null};
      expect(await repository.read(), isNull);
      for (final invalid in [
        null,
        {},
        {'unexpected': null},
        {'homeUpazila': {}},
        {
          'homeUpazila': {
            ...selectedHome()['homeUpazila'] as Map,
            'selectable': 'yes',
          },
        },
      ]) {
        gateway.intercept = (_, _) async => invalid;
        await expectLater(repository.read(), throwsA(failure('UNAVAILABLE')));
      }
    },
  );

  test(
    'typed own reads and Profile updates pass only a canonical ID, never owner or role',
    () async {
      gateway.intercept = (_, _) async => selectedHome();
      final home = await repository.read();
      expect(home!.location.id, upazilaId);
      expect(home.selectable, isTrue);
      expect(gateway.calls.last.$1, 'read_own_home_upazila');
      expect(gateway.calls.last.$2, isEmpty);
      final changed = await repository.update(upazilaId);
      expect(changed.location.nameBn, 'জৈন্তাপুর');
      expect(gateway.calls.last.$1, 'update_own_home_upazila');
      expect(gateway.calls.last.$2, {'p_upazila_id': upazilaId});
      gateway.intercept = (_, _) async => selectedHome(selectable: false);
      expect((await repository.read())!.selectable, isFalse);
    },
  );

  test(
    'invalid selection and unrelated response IDs cannot report successful updates',
    () async {
      await expectLater(
        repository.update('wrong'),
        throwsA(failure('INVALID_HOME_UPAZILA')),
      );
      expect(gateway.calls, isEmpty);
      gateway.intercept = (_, _) async => {'homeUpazila': null};
      await expectLater(
        repository.update(upazilaId),
        throwsA(failure('UNAVAILABLE')),
      );
      gateway.intercept = (_, _) async => selectedHome();
      await expectLater(
        repository.update(otherCitizenId),
        throwsA(failure('UNAVAILABLE')),
      );
    },
  );

  test(
    'session changes block requests and discard late private home data',
    () async {
      gateway.userId = null;
      await expectLater(
        repository.read(),
        throwsA(failure('SESSION_REQUIRED')),
      );
      await expectLater(
        repository.update(upazilaId),
        throwsA(failure('SESSION_REQUIRED')),
      );
      expect(gateway.calls, isEmpty);
      gateway.userId = citizenId;
      final pending = Completer<Object?>();
      gateway.intercept = (_, _) => pending.future;
      final read = repository.read();
      gateway.userId = otherCitizenId;
      pending.complete(selectedHome());
      await expectLater(read, throwsA(failure('SESSION_REQUIRED')));
    },
  );

  test('RPC errors expose safe codes without leaking server detail', () async {
    for (final entry in {
      'PT401': 'SESSION_REQUIRED',
      'PT403': 'ACCESS_DENIED',
      '42501': 'ACCESS_DENIED',
      'PT422': 'INVALID_HOME_UPAZILA',
      'XX000': 'UNAVAILABLE',
    }.entries) {
      gateway.intercept = (_, _) =>
          throw PostgrestException(message: 'Secret detail', code: entry.key);
      await expectLater(repository.read(), throwsA(failure(entry.value)));
    }
  });
}
