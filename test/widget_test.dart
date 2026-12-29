import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/theme/app_theme.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';
import 'package:notifyloop/data/local/app_storage.dart';
import 'package:notifyloop/main.dart';
import 'package:notifyloop/services/reminder_service.dart';
import 'package:notifyloop/state/app_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Notifyloop starts with empty storage and renders tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: const ReminderService(),
    );

    await tester.pumpWidget(NotifyloopApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('Notifyloop'), findsOneWidget);
    expect(find.byType(NotifyloopLogo), findsOneWidget);
    expect(find.text('Ready for your first event'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.text('No payments recorded'), findsOneWidget);

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('No reminders scheduled'), findsOneWidget);
  });

  test('AppTheme configures light Material 3 with Navy text, Purple accent, and rounded white cards', () {
    final theme = AppTheme.lightTheme;

    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.colorScheme.primary, AppColors.purple);
    expect(theme.colorScheme.secondary, AppColors.pink);
    expect(theme.textTheme.bodyMedium?.color, AppColors.navy);
    expect(theme.cardTheme.color, AppColors.white);
    expect(theme.cardTheme.elevation, greaterThan(0));
    expect(AppShadows.softCard, isNotEmpty);
  });
}
