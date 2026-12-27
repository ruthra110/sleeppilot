import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/accessibility_provider.dart';
import 'screens/splash/splash_screen.dart';

class SleepPilotApp extends StatelessWidget {
  const SleepPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityProvider>();

    return MaterialApp(
      title: 'Sleep Pilot',
      debugShowCheckedModeBanner: false,
      theme: a11y.highContrast
          ? AppTheme.highContrastTheme()
          : AppTheme.lightTheme(),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(a11y.textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
