import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'data/services/notification_service.dart';
import 'providers/accessibility_provider.dart';
import 'providers/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = AppState();
  final a11yProvider = AccessibilityProvider();

  await Future.wait([
    appState.initialize(),
    a11yProvider.initialize(),
    NotificationService.instance.init(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: a11yProvider),
      ],
      child: const SleepPilotApp(),
    ),
  );
}
