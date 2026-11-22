import 'dart:async';
import 'package:digital_heritage_app/core/heritage_theme.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/features/workspace/connected_account_screen.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'localized_test_support.dart';

class FakeAccounts implements AccountRepository {
  AccountIdentity? identity;
  String? submittedEmail, submittedPassword;
  bool denied = false;
  final events = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => events.stream;
  @override
  Future<AccountIdentity?> readIdentity() async => identity;
  @override
  Future<void> signIn(String email, String password) async {
    if (denied) throw StateError('private server detail');
    submittedEmail = email;
    submittedPassword = password;
    identity = AccountIdentity(id: 'test', role: 'USER', email: email);
    events.add(null);
  }

  @override
  Future<void> register(String name, String email, String password) async {
    submittedEmail = email;
    submittedPassword = password;
  }

  @override
  Future<void> signOut() async {
    identity = null;
    events.add(null);
  }
}

void main() {
  Future<ProviderContainer> setup(
    WidgetTester tester,
    FakeAccounts accounts,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ConnectedAccountScreen()),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(accounts.events.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          englishLocaleOverride,
          accountRepositoryProvider.overrideWithValue(accounts),
        ],
        child: MaterialApp.router(
          theme: buildHeritageTheme(),
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('bn')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(ConnectedAccountScreen)),
    );
  }

  testWidgets('sign-in confirms role; sign-out removes identity', (
    tester,
  ) async {
    final accounts = FakeAccounts();
    await setup(tester, accounts);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'citizen@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'literal-password',
    );
    await tester.ensureVisible(find.byKey(const Key('connected-auth-submit')));
    await tester.tap(find.byKey(const Key('connected-auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('citizen@example.com'), findsOneWidget);
    expect(find.text('Account role: USER'), findsOneWidget);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(
      find.text('citizen@example.com'),
      findsOneWidget,
    ); // retained input, no account card
    expect(find.text('Account role: USER'), findsNothing);
  });
  testWidgets(
    'language switching preserves literal input and failures do not expose server errors',
    (tester) async {
      final accounts = FakeAccounts()..denied = true;
      final container = await setup(tester, accounts);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'citizen@example.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'literal-password',
      );
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller!
            .text,
        'citizen@example.com',
      );
      await tester.ensureVisible(
        find.byKey(const Key('connected-auth-submit')),
      );
      await tester.tap(find.byKey(const Key('connected-auth-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('private server detail'), findsNothing);
      expect(
        find.textContaining('অ্যাকাউন্টে প্রবেশ নিশ্চিত করা যায়নি'),
        findsOneWidget,
      );
    },
  );
}
