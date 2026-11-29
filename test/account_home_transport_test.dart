// Real Dart Supabase SDK against loopback HTTP. No hosted project or real Auth.
import 'dart:convert';
import 'dart:io';

import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/home_upazila_repository.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'contribution_test_support.dart'
    show citizenId, divisionId, districtId, upazilaId;

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late SupabaseAccountRepository accounts;
  late List<({String path, Map body, Map<String, String> headers})> requests;
  String? homeId;
  Map<String, dynamic> user() => {
    'id': citizenId,
    'aud': 'authenticated',
    'email': 'citizen@example.test',
    'created_at': '2026-11-29T00:00:00Z',
    'app_metadata': {'provider': 'email'},
    'user_metadata': {'display_name': 'Literal name'},
    'identities': [],
  };
  Map<String, dynamic> home() => {
    'homeUpazila': homeId == null
        ? null
        : {
            'id': homeId,
            'code': 'jaintiapur',
            'nameEn': 'Jaintiapur',
            'nameBn': 'জৈন্তাপুর',
            'selectable': true,
            'geography': {
              'divisionId': divisionId,
              'districtId': districtId,
              'upazilaId': homeId,
            },
          },
  };

  setUp(() async {
    requests = [];
    homeId = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final raw = await utf8.decoder.bind(request).join();
      final decoded = raw.isEmpty ? null : jsonDecode(raw);
      final body = decoded as Map? ?? <String, dynamic>{};
      requests.add((
        path: request.uri.path,
        body: body,
        headers: {
          for (final key in [
            'content-profile',
            'accept-profile',
            'authorization',
          ])
            key: request.headers.value(key) ?? '',
        },
      ));
      Object? result;
      switch (request.uri.path) {
        case '/auth/v1/logout':
          result = <String, dynamic>{};
        case '/auth/v1/signup':
          homeId = (body['data'] as Map)['home_upazila_id'] as String?;
          result = user(); // Confirmation required: no session is returned.
        case '/auth/v1/token':
          final payload = base64Url
              .encode(
                utf8.encode(
                  jsonEncode({
                    'sub': citizenId,
                    'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
                  }),
                ),
              )
              .replaceAll('=', '');
          result = {
            'access_token': 'eyJhbGciOiJIUzI1NiJ9.$payload.fixture',
            'refresh_token': 'local-only',
            'expires_in': 3600,
            'token_type': 'bearer',
            'user': user(),
          };
        case '/rest/v1/rpc/read_session':
          result = {
            'id': citizenId,
            'role': 'USER',
            'accountStatus': 'ACTIVE',
            'assurance': 'aal1',
          };
        case '/rest/v1/rpc/read_own_home_upazila':
          result = home();
        case '/rest/v1/rpc/update_own_home_upazila':
          homeId = body['p_upazila_id'] as String;
          result = home();
        case '/rest/v1/rpc/list_locations':
          final parent = body['p_parent_id'];
          result = [
            if (parent == null)
              {
                'id': divisionId,
                'parentId': null,
                'kind': 'DIVISION',
                'code': 'sylhet-division',
                'nameEn': 'Sylhet Division',
                'nameBn': 'সিলেট বিভাগ',
              },
            if (parent == divisionId)
              {
                'id': districtId,
                'parentId': divisionId,
                'kind': 'DISTRICT',
                'code': 'sylhet',
                'nameEn': 'Sylhet',
                'nameBn': 'সিলেট',
              },
            if (parent == districtId)
              {
                'id': upazilaId,
                'parentId': districtId,
                'kind': 'UPAZILA',
                'code': 'jaintiapur',
                'nameEn': 'Jaintiapur',
                'nameBn': 'জৈন্তাপুর',
              },
          ];
        default:
          request.response.statusCode = 404;
          result = {'message': 'Unknown fixture route'};
      }
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(result));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'sb_publishable_local_fixture_only',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    accounts = SupabaseAccountRepository(client);
  });
  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  test(
    'signup sends the selected ID as metadata before any session, without changing literal password',
    () async {
      await accounts.register(
        ' Literal name ',
        ' citizen@example.test ',
        ' literal password ',
        homeUpazilaId: upazilaId,
      );
      expect(client.auth.currentSession, isNull);
      expect(requests.single.path, '/auth/v1/signup');
      expect(requests.single.body['data'], {
        'display_name': 'Literal name',
        'home_upazila_id': upazilaId,
      });
      expect(requests.single.body['email'], 'citizen@example.test');
      expect(requests.single.body['password'], ' literal password ');
    },
  );

  test('replayed SDK sign-in events do not loop identity requests', () async {
    await accounts.signIn('citizen@example.test', 'password');
    final container = ProviderContainer(
      overrides: [accountRepositoryProvider.overrideWithValue(accounts)],
    );
    addTearDown(container.dispose);
    container.listen(accountIdentityProvider, (_, _) {});
    final identity = await container
        .read(accountIdentityProvider.future)
        .timeout(const Duration(seconds: 2));
    expect(identity!.id, citizenId);
    final before = requests
        .where((r) => r.path.endsWith('read_session'))
        .length;
    expect(before, lessThanOrEqualTo(4));
    container.invalidate(accountIdentityProvider);
    expect(
      (await container.read(accountIdentityProvider.future))!.id,
      citizenId,
    );
    final after = requests.where((r) => r.path.endsWith('read_session')).length;
    expect(after - before, 1);
  });

  test(
    'the persistent SDK subscription still reacts to sign-in and sign-out',
    () async {
      final container = ProviderContainer(
        overrides: [accountRepositoryProvider.overrideWithValue(accounts)],
      );
      addTearDown(container.dispose);
      container.listen(accountIdentityProvider, (_, _) {});
      expect(await container.read(accountIdentityProvider.future), isNull);
      await accounts.signIn('citizen@example.test', 'password');
      await pumpEventQueue();
      expect(
        (await container.read(accountIdentityProvider.future))!.id,
        citizenId,
      );
      await accounts.signOut();
      await pumpEventQueue();
      expect(await container.read(accountIdentityProvider.future), isNull);
    },
  );

  test(
    'existing signup callers omit home metadata and malformed IDs make no request',
    () async {
      await accounts.register('Name', 'citizen@example.test', 'password');
      expect(requests.single.body['data'], {'display_name': 'Name'});
      await expectLater(
        accounts.register(
          'Name',
          'citizen@example.test',
          'password',
          homeUpazilaId: 'wrong',
        ),
        throwsFormatException,
      );
      expect(requests.length, 1);
    },
  );

  test(
    'real SDK loads public locations unsigned and own Profile update uses authenticated api RPC only',
    () async {
      final gateway = SupabaseContributionGateway(client);
      final locations = await PilotLocationRepository(gateway.rpc).locations();
      expect(client.auth.currentUser, isNull);
      expect(locations.single.id, upazilaId);
      expect(
        requests.every(
          (request) => request.path == '/rest/v1/rpc/list_locations',
        ),
        isTrue,
      );
      await accounts.signIn('citizen@example.test', 'password');
      final repository = HomeUpazilaRepository(gateway, citizenId);
      expect(await repository.read(), isNull);
      expect((await repository.update(upazilaId)).location.id, upazilaId);
      expect((await repository.read())!.location.nameBn, 'জৈন্তাপুর');
      final update = requests.singleWhere(
        (r) => r.path.endsWith('/update_own_home_upazila'),
      );
      expect(update.body, {'p_upazila_id': upazilaId});
      expect(update.headers['content-profile'], 'api');
      expect(update.headers['authorization'], startsWith('Bearer eyJ'));
      expect((await accounts.readIdentity())!.role, 'USER');
    },
  );
}
