import 'package:material_ui/material_ui.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/local/app_storage.dart';
import 'features/splash/splash_screen.dart';
import 'services/reminder_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await AppStorage.init();
  final reminderService = ReminderService();
  await reminderService.init();
  await reminderService.requestPermissions();
  final appState = AppState(
    storage: storage,
    reminderService: reminderService,
  );
  await reminderService.syncReminders(
    appState.bookings,
    appState.reminderSettings,
  );
  runApp(NotifyloopApp(appState: appState));
}

/// Root widget for the Notifyloop application.
class NotifyloopApp extends StatelessWidget {
  const NotifyloopApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(appState: appState),
    );
  }
}
