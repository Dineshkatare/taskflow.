import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskflow/features/auth/data/auth_service.dart';

import '../../helpers/fake_auth_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeAuthService auth;

  setUp(() => auth = FakeAuthService());

  testWidgets('signed-out users see the login screen', (tester) async {
    await pumpApp(tester, auth);

    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('validates the form before calling Supabase', (tester) async {
    await pumpApp(tester, auth);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('email sign in opens home, and sign out returns to login',
      (tester) async {
    await pumpApp(tester, auth);

    await tester.enterText(find.byKey(const Key('email')), 'dana@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['signIn:dana@example.com']);
    expect(find.text('You are signed in'), findsOneWidget);
    expect(find.text('dana@example.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('shows the error when sign in fails', (tester) async {
    await pumpApp(tester, auth);
    auth.failNext = const AuthFailure('Invalid login credentials');

    await tester.enterText(find.byKey(const Key('email')), 'dana@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid login credentials'), findsOneWidget);
    expect(find.text('You are signed in'), findsNothing);
  });

  testWidgets('sign up asks the user to confirm their email', (tester) async {
    await pumpApp(tester, auth);

    await tester.tap(find.text('New to TaskFlow? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'new@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret123');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['signUp:new@example.com']);
    expect(find.textContaining('Check new@example.com'), findsOneWidget);
  });

  testWidgets('Google button starts Google sign in', (tester) async {
    await pumpApp(tester, auth);

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['google']);
  });
}
