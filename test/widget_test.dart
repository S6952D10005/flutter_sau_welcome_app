import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_sau_welcome_app/views/forgot_ui.dart';
import 'package:flutter_sau_welcome_app/views/home_ui.dart';
import 'package:flutter_sau_welcome_app/views/login_ui.dart';
import 'package:flutter_sau_welcome_app/views/new_password_ui.dart';
import 'package:flutter_sau_welcome_app/views/otp_ui.dart';
import 'package:flutter_sau_welcome_app/views/password_change_ui.dart';

/// ตั้งขนาดจอทดสอบให้เท่ามือถือ (iPhone 14/15: 390x844) แทนค่าเริ่มต้น 800x600
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('HomeUi Login button opens LoginUi, back returns home', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeUi()));

    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Created by SAU Dev Team'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginUi), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.byType(LoginUi), findsNothing);
    expect(find.byType(HomeUi), findsOneWidget);
  });

  testWidgets('LoginUi toggles password visibility and validates input', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: LoginUi()));

    TextField passwordField() => tester.widget<TextField>(
      find.widgetWithText(TextField, 'Enter your password'),
    );

    expect(passwordField().obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // empty form -> warning message
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Please enter your email and password'), findsOneWidget);

    // filled form -> success message
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your email'),
      'dev@sau.ac.th',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Login success'), findsOneWidget);
  });

  testWidgets('PasswordChangeUi Back to Login opens LoginUi', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: PasswordChangeUi()));
    expect(find.text('Password Changed!'), findsOneWidget);

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginUi), findsOneWidget);
  });

  testWidgets('LoginUi Forgot Password opens ForgotUi and validates email', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeUi()));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotUi), findsOneWidget);

    final sendCode = find.widgetWithText(ElevatedButton, 'Send Code');
    final email = find.widgetWithText(TextField, 'Enter your email');

    await tester.tap(sendCode);
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);

    await tester.enterText(email, 'not-an-email');
    await tester.tap(sendCode);
    await tester.pump();
    expect(find.text('Please enter a valid email'), findsOneWidget);

    await tester.enterText(email, 'dev@sau.ac.th');
    await tester.tap(sendCode);
    await tester.pumpAndSettle();
    expect(find.byType(OtpUi), findsOneWidget);

    // back from OTP to Forgot
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.byType(OtpUi), findsNothing);

    // wait for the "Code sent" SnackBar to close (it covers the bottom link)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // "Remember Password? Login" goes back to LoginUi
    await tester.tap(find.widgetWithText(TextButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotUi), findsNothing);
    expect(find.byType(LoginUi), findsOneWidget);
  });

  testWidgets('OtpUi moves focus between boxes and validates the code', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: OtpUi()));
    await tester.pump();

    final boxes = find.byType(TextField);
    expect(boxes, findsNWidgets(4));
    String boxText(int i) =>
        tester.widget<TextField>(boxes.at(i)).controller!.text;

    // incomplete code -> warning
    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pump();
    expect(find.text('Please enter the 4-digit code'), findsOneWidget);

    // letters are rejected, digits accepted
    await tester.enterText(boxes.at(0), 'a');
    expect(boxText(0), '');
    await tester.enterText(boxes.at(0), '1');
    await tester.pump();
    expect(boxText(0), '1');

    // focus jumps to the next box automatically after each digit
    for (final digit in ['2', '3', '4']) {
      tester.testTextInput.enterText(digit);
      await tester.pump();
    }
    expect([for (var i = 0; i < 4; i++) boxText(i)], ['1', '2', '3', '4']);

    // pasting a whole code into the first box fills every box
    await tester.enterText(boxes.at(0), '5678');
    await tester.pump();
    expect([for (var i = 0; i < 4; i++) boxText(i)], ['5', '6', '7', '8']);

    // complete code -> NewPasswordUi
    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(find.byType(NewPasswordUi), findsOneWidget);
  });

  testWidgets('NewPasswordUi validates passwords and toggles visibility', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: NewPasswordUi()));

    final newField = find.widgetWithText(TextField, 'New Password');
    final confirmField = find.widgetWithText(TextField, 'Confirm Password');
    final reset = find.widgetWithText(ElevatedButton, 'Reset Password');
    bool hidden(Finder f) => tester.widget<TextField>(f).obscureText;

    // each eye button toggles only its own field
    expect(hidden(newField), isTrue);
    expect(hidden(confirmField), isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    expect(hidden(newField), isFalse);
    expect(hidden(confirmField), isTrue);

    Future<void> submit(String a, String b) async {
      await tester.enterText(newField, a);
      await tester.enterText(confirmField, b);
      await tester.tap(reset);
      await tester.pump();
    }

    await submit('', '');
    expect(
      find.text('Please enter and confirm your new password'),
      findsOneWidget,
    );
    await submit('123', '123');
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    await submit('secret123', 'secret999');
    expect(find.text('Passwords do not match'), findsOneWidget);

    await submit('secret123', 'secret123');
    await tester.pumpAndSettle();
    expect(find.byType(PasswordChangeUi), findsOneWidget);
  });

  testWidgets('Full forgot-password flow ends back on LoginUi', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeUi()));

    Future<void> tapAndSettle(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tapAndSettle(find.text('Login')); // Home -> Login
    await tapAndSettle(find.text('Forgot Password?')); // Login -> Forgot
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your email'),
      'dev@sau.ac.th',
    );
    await tapAndSettle(find.text('Send Code')); // Forgot -> OTP
    await tester.enterText(find.byType(TextField).first, '1234');
    await tapAndSettle(find.text('Verify')); // OTP -> New Password
    await tester.enterText(
      find.widgetWithText(TextField, 'New Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm Password'),
      'secret123',
    );
    await tapAndSettle(find.text('Reset Password')); // -> Password Changed
    expect(find.text('Password Changed!'), findsOneWidget);

    await tapAndSettle(find.text('Back to Login')); // -> Login
    expect(find.byType(LoginUi), findsOneWidget);

    // the in-between screens were removed: back from Login goes to Home
    await tapAndSettle(find.byIcon(Icons.arrow_back_ios_new));
    expect(find.byType(HomeUi), findsOneWidget);
  });

  for (final screen in const <Widget>[
    HomeUi(),
    LoginUi(),
    ForgotUi(),
    OtpUi(),
    NewPasswordUi(),
    PasswordChangeUi(),
  ]) {
    testWidgets('${screen.runtimeType} fits small phone without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568); // iPhone SE (1st gen)
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(home: screen));
      expect(tester.takeException(), isNull);
    });
  }
}
