import 'localized_test_support.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    appRouter.go('/');
  });

  testWidgets('Explore loads local fixture content and searches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [englishLocaleOverride],
        child: DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jaintapur Rajbari Ruins'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'gopal');
    await tester.pump();
    expect(find.text('Gopal Mishty Ghor'), findsOneWidget);
    expect(find.text('Jaintapur Rajbari Ruins'), findsNothing);
  });
}
