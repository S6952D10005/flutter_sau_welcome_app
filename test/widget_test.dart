import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_sau_welcome_app/views/home_ui.dart';
import 'package:flutter_sau_welcome_app/views/password_change_ui.dart';

void main() {
  testWidgets('HomeUi shows Login/Register and opens PasswordChangeUi', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeUi()));

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Created by SAU Dev Team'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.byType(PasswordChangeUi), findsOneWidget);
    expect(find.text('Password Changed!'), findsOneWidget);

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeUi), findsOneWidget);
  });

  testWidgets('HomeUi fits small phone screen without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568); // iPhone SE (1st gen)
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HomeUi()));
    expect(tester.takeException(), isNull);
  });
}
