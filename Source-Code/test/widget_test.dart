import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sleep_pilot/core/theme/app_theme.dart';
import 'package:sleep_pilot/providers/accessibility_provider.dart';
import 'package:sleep_pilot/providers/app_state.dart';
import 'package:sleep_pilot/screens/auth/login_screen.dart';
import 'package:sleep_pilot/screens/settings/accessibility_screen.dart';
import 'package:sleep_pilot/screens/welcome/welcome_screen.dart';

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AppState()),
      ChangeNotifierProvider(create: (_) => AccessibilityProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(),
      home: child,
    ),
  );
}

void main() {
  testWidgets('WelcomeScreen shows branding and action buttons',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const WelcomeScreen()));

    expect(find.text('Welcome to Sleep Pilot'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Login to Existing Account'), findsOneWidget);
  });

  testWidgets('LoginScreen validates empty email and password', (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('AccessibilityScreen shows text size, contrast, and voice options',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const AccessibilityScreen()));

    expect(find.text('Text Size'), findsOneWidget);
    expect(find.text('High Contrast Mode'), findsOneWidget);
    expect(find.text('Voice Assistance'), findsOneWidget);
  });
}
