import 'dart:async';
import 'dart:convert';

import 'package:digital_heritage_app/core/heritage_theme.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/heritage_chat_repository.dart';
import 'package:digital_heritage_app/features/chat/heritage_chat_screen.dart';
import 'package:digital_heritage_app/features/shared/app_chrome.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _record = '73100000-0000-4000-8000-000000000003';
const _endpoint = 'http://127.0.0.1:8787';
const _token = 'local.test.token';
const _identity = AccountIdentity(
  id: 'alice',
  role: 'USER',
  email: 'alice@example.test',
);

Map<String, Object> _payload(
  String locale, {
  String path = '/places/$_record',
}) => {
  'answer': locale == 'bn' ? 'ক্যাটালগের স্থান' : 'Places from the catalog',
  'sources': [
    {
      'id': _record,
      'path': path,
      'title': 'Shah Jalal Dargah Complex',
      'titleBangla': 'হযরত শাহজালাল (র.)-এর দরগাহ',
      'verification': 'PILOT_EXAMPLE_NOT_VERIFIED',
      'location': {'upazilaEn': 'Sylhet Sadar', 'upazilaBn': 'সিলেট সদর'},
      'passage': '',
    },
  ],
};

HeritageChatRepository _repository(
  Future<http.Response> Function(http.Request) responder, {
  String? Function()? user,
  bool guest = false,
}) => HeritageChatRepository(
  endpoint: Uri.parse(_endpoint),
  accessToken: () => guest ? null : _token,
  currentUserId: user ?? () => guest ? null : _identity.id,
  client: () => MockClient(responder),
);

void main() {
  test(
    'endpoint requires HTTPS except local loopback and rejects arbitrary source routes',
    () async {
      expect(HeritageChatRepository.parseOrigin(_endpoint), isNotNull);
      expect(
        HeritageChatRepository.parseOrigin('https://chat.example.test'),
        isNotNull,
      );
      expect(HeritageChatRepository.parseOrigin('http://192.168.1.6'), isNull);
      expect(
        HeritageChatRepository.parseOrigin(
          'https://chat.example.test/?token=x',
        ),
        isNull,
      );
      final repository = _repository(
        (_) async => http.Response.bytes(
          utf8.encode(
            jsonEncode(_payload('en', path: 'https://unexpected.example.test')),
          ),
          200,
        ),
      );
      await expectLater(
        repository.ask(
          question: 'Visit Sylhet',
          locale: 'en',
          previous: const [],
          canceled: Completer<void>().future,
        ),
        throwsA(
          isA<ChatException>().having(
            (value) => value.failure,
            'failure',
            ChatFailure.unavailable,
          ),
        ),
      );
    },
  );

  test('a reply cannot cross into a changed account session', () async {
    String? user = _identity.id;
    final repository = _repository((_) async {
      user = 'bob';
      return http.Response.bytes(utf8.encode(jsonEncode(_payload('en'))), 200);
    }, user: () => user);
    await expectLater(
      repository.ask(
        question: 'Visit Sylhet',
        locale: 'en',
        previous: const [],
        canceled: Completer<void>().future,
      ),
      throwsA(
        isA<ChatException>().having(
          (value) => value.failure,
          'failure',
          ChatFailure.signIn,
        ),
      ),
    );
  });

  for (final locale in ['en', 'bn']) {
    testWidgets(
      'guest chat $locale replaces Places and handles source and retry',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final messages = lookupAppLocalizations(Locale(locale));
        var requests = 0;
        final repository = _repository((request) async {
          expect(request.url.toString(), '$_endpoint/v1/chat');
          expect(request.headers, isNot(contains('authorization')));
          expect(jsonDecode(request.body)['locale'], locale);
          requests++;
          if (requests == 1) return http.Response('{}', 503);
          return http.Response.bytes(
            utf8.encode(jsonEncode(_payload(locale))),
            200,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
          );
        }, guest: true);
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(
                bottomNavigationBar: HeritageBottomNavigation(activePath: '/'),
              ),
            ),
            GoRoute(
              path: '/chat',
              builder: (_, _) => const HeritageChatScreen(),
            ),
            GoRoute(
              path: '/places/:id',
              builder: (_, _) => const Scaffold(body: Text('Record route')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              heritageChatProvider.overrideWithValue(repository),
              accountIdentityProvider.overrideWith((_) async => null),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: buildHeritageTheme(bangla: locale == 'bn'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale(locale),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final tab = find.byKey(const Key('bottom-nav-chat'));
        expect(find.byKey(const Key('bottom-nav-places')), findsNothing);
        expect(tab, findsOneWidget);
        await tester.tap(tab);
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, '/chat');
        final scroll = find.byType(Scrollable).first;
        final suggestion = find.widgetWithText(
          TextButton,
          messages.chatTravelSuggestion,
        );
        await tester.scrollUntilVisible(
          suggestion.hitTestable(),
          100,
          scrollable: scroll,
        );
        await tester.tap(suggestion);
        await tester.pumpAndSettle();
        expect(requests, 1);
        await tester.scrollUntilVisible(
          find.text(messages.chatRetry).hitTestable(),
          100,
          scrollable: scroll,
        );
        expect(find.text(messages.chatUnavailable), findsOneWidget);
        await tester.tap(find.text(messages.chatRetry));
        await tester.pumpAndSettle();
        expect(requests, 2);
        final sourceTitle = locale == 'bn'
            ? 'হযরত শাহজালাল (র.)-এর দরগাহ'
            : 'Shah Jalal Dargah Complex';
        final source = find.widgetWithText(TextButton, sourceTitle);
        await tester.scrollUntilVisible(
          source.hitTestable(),
          -100,
          scrollable: scroll,
        );
        await tester.tap(source);
        await tester.pumpAndSettle();
        expect(find.text('Record route'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
