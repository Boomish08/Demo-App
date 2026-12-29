import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/theme/app_theme.dart';
import 'package:notifyloop/core/widgets/alert_popup_dialog.dart';
import 'package:notifyloop/core/widgets/floating_bottom_nav_bar.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';
import 'package:notifyloop/core/widgets/payment_status_badge.dart';
import 'package:notifyloop/data/local/app_storage.dart';
import 'package:notifyloop/data/models/booking.dart';
import 'package:notifyloop/data/models/event_category.dart';
import 'package:notifyloop/data/models/payment_entry.dart';
import 'package:notifyloop/data/models/reminder_settings.dart';
import 'package:notifyloop/features/bookings/booking_details_screen.dart';
import 'package:notifyloop/features/bookings/booking_form_screen.dart';
import 'package:notifyloop/features/bookings/bookings_screen.dart';
import 'package:notifyloop/features/calendar/calendar_screen.dart';
import 'package:notifyloop/features/home/home_screen.dart';
import 'package:notifyloop/features/home/widgets/category_chips_section.dart';
import 'package:notifyloop/features/home/widgets/dashboard_hero.dart';
import 'package:notifyloop/features/home/widgets/dashboard_sections.dart';
import 'package:notifyloop/features/onboarding/onboarding_screen.dart';
import 'package:notifyloop/features/settings/settings_screen.dart';
import 'package:notifyloop/features/splash/splash_screen.dart';
import 'package:notifyloop/main.dart';
import 'package:notifyloop/services/reminder_service.dart';
import 'package:notifyloop/state/app_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SplashScreen transitions to OnboardingScreen on fresh start and completes via Get Started', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    await tester.pumpWidget(NotifyloopApp(appState: appState));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(NotifyloopLogo), findsOneWidget);
    expect(find.text('Notifyloop'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      find.text('Every Booking, Beautifully in one place.'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text("Know what's paid and what's due."), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      find.text('Never miss a celebration or a due date.'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(appState.hasCompletedOnboarding, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(FloatingBottomNavBar), findsOneWidget);
    expect(find.byType(DashboardHeroSection), findsOneWidget);
    expect(find.byType(DashboardShortcutsRow), findsOneWidget);
    expect(find.byType(CategoryChipsSection), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    for (final category in EventCategory.values) {
      expect(find.text(category.label), findsOneWidget);
    }

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wedding'));
    await tester.pumpAndSettle();
    expect(appState.selectedCategory, EventCategory.wedding);
    await tester.tap(find.text('Wedding'));
    await tester.pumpAndSettle();
    expect(appState.selectedCategory, isNull);
    expect(find.text('Total bookings'), findsOneWidget);
    expect(find.text('Upcoming events'), findsNWidgets(2));
    expect(find.text('Outstanding'), findsOneWidget);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('Add booking'), findsOneWidget);
    expect(find.text('No upcoming events yet'), findsOneWidget);
    expect(find.text('Payment deadlines'), findsOneWidget);
    expect(find.text('No payment deadlines'), findsOneWidget);
    expect(find.text('\$0'), findsNWidgets(2));

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text('Event'), findsOneWidget);
    expect(find.text('Payment deadline'), findsOneWidget);
    expect(find.text('Clear schedule'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('Event reminders'), findsOneWidget);
    expect(find.text('Payment reminders'), findsOneWidget);
    expect(find.text('Advance days'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('Permissions'), findsNothing);
    expect(find.text('Preview Pop-Up Alert'), findsOneWidget);
    expect(find.text('Active Pop-Up Alerts'), findsOneWidget);
    expect(find.text('Backup & Export'), findsOneWidget);
    expect(find.text('App Information'), findsOneWidget);
    expect(find.text('Notifyloop v1.0.0'), findsOneWidget);

    await Scrollable.ensureVisible(
      tester.element(find.text('Preview Pop-Up Alert')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview Pop-Up Alert'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertPopupDialog), findsOneWidget);
    expect(find.text('Alert Preview'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertPopupDialog), findsNothing);

    await tester.tap(find.text('3 days'));
    await tester.pumpAndSettle();
    expect(appState.reminderSettings.advanceDays, 3);
  });

  testWidgets('BookingFormScreen validates and saves a new booking', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HomeScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add booking'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingFormScreen), findsOneWidget);
    expect(find.text('Client name'), findsOneWidget);
    expect(find.text('Event date'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Total price'), findsOneWidget);
    expect(find.text('Advance paid'), findsOneWidget);
    expect(find.text('Payment due date'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter the client name'), findsOneWidget);
    expect(find.text('Please select an event date'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'e.g. Sophia & Liam'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Sophia & Liam'),
      'Elena & Marcus',
    );
    await tester.tap(find.text('Select event date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Corporate'));
    await tester.pumpAndSettle();

    final priceFields = find.widgetWithText(TextFormField, '0.00');
    await tester.enterText(priceFields.at(0), '2000');
    await tester.enterText(priceFields.at(1), '500');

    await tester.ensureVisible(find.text('Save Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Booking'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please select a payment deadline for the balance due'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Select payment due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select payment due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Venue details, package deliverables, or special requests...',
      ),
      'Grand Ballroom setup',
    );

    await tester.ensureVisible(find.text('Save Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Booking'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(appState.totalBookingsCount, 1);
    expect(appState.collectedAmount, 500);
    expect(appState.outstandingAmount, 1500);
    expect(appState.bookings.first.clientName, 'Elena & Marcus');
    expect(appState.bookings.first.category, EventCategory.corporate);
    expect(appState.bookings.first.paymentDueDate, isNotNull);

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingsScreen), findsOneWidget);
    expect(find.text('Elena & Marcus'), findsOneWidget);
    expect(find.byIcon(EventCategory.corporate.icon), findsOneWidget);
    expect(find.text('\$2000'), findsOneWidget);
    expect(find.text('\$500'), findsOneWidget);
    expect(find.text('\$1500'), findsOneWidget);
    expect(find.text('Partially Paid'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search client, category, or notes...'),
      'Unknown',
    );
    await tester.pumpAndSettle();
    expect(find.text('No matching bookings'), findsOneWidget);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Elena & Marcus'), findsOneWidget);

    await tester.tap(find.text('Elena & Marcus'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingDetailsScreen), findsOneWidget);
    expect(find.text('Payment Summary'), findsOneWidget);
    expect(find.text('25% paid'), findsOneWidget);
    expect(find.text('Payment History'), findsOneWidget);
    expect(find.text('Initial advance'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Grand Ballroom setup'), findsOneWidget);

    await tester.ensureVisible(find.text('Record Payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record Payment'));
    await tester.pumpAndSettle();

    expect(find.text('Remaining balance: \$1500'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, '0.00'), '1500');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Final balance, Bank transfer'),
      'Final balance',
    );
    await tester.tap(find.text('Save Payment'));
    await tester.pumpAndSettle();

    expect(find.text('100% paid'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Final balance'), findsOneWidget);
    expect(appState.collectedAmount, 2000);
    expect(appState.outstandingAmount, 0);
    expect(appState.bookings.first.payments.length, 2);

    await tester.ensureVisible(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Booking'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Elena & Marcus'),
      'Elena & Marcus VIP',
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Update Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Booking'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingDetailsScreen), findsOneWidget);
    expect(find.text('Elena & Marcus VIP'), findsOneWidget);

    await tester.ensureVisible(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete booking?'), findsOneWidget);

    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.byType(BookingsScreen), findsOneWidget);
    expect(appState.totalBookingsCount, 0);
    expect(find.text('No bookings yet'), findsOneWidget);
  });

  testWidgets('OnboardingScreen Skip navigates directly to HomeScreen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: OnboardingScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(appState.hasCompletedOnboarding, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('SplashScreen skips onboarding when already completed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    await tester.pumpWidget(NotifyloopApp(appState: appState));
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('CalendarScreen shows markers and related bookings for selected date', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final otherDay = today.day == 15 ? 16 : 15;

    await appState.addBooking(
      Booking(
        id: 'cal-1',
        clientName: 'Ava & Noah',
        eventDate: today,
        category: EventCategory.wedding,
        totalPrice: 3000,
        advancePaid: 1000,
        paymentDueDate: today,
        createdAt: now,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: CalendarScreen(appState: appState),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ava & Noah'), findsOneWidget);
    expect(find.text('Event day'), findsOneWidget);
    expect(find.text('Payment due'), findsOneWidget);

    await tester.tap(find.text('$otherDay'));
    await tester.pumpAndSettle();
    expect(find.text('Clear schedule'), findsOneWidget);
  });

  test('AppState exports and restores JSON backup and exports CSV', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    final booking = Booking(
      id: 'bak-1',
      clientName: 'Clara & Sam',
      eventDate: DateTime(2027, 2, 14),
      category: EventCategory.wedding,
      totalPrice: 4000,
      advancePaid: 1500,
      paymentDueDate: DateTime(2027, 2, 1),
      notes: 'Outdoor garden',
      createdAt: DateTime(2026, 12, 29),
    );
    await appState.addBooking(booking);

    final jsonBackup = appState.exportBackupJson();
    final csvExport = appState.exportBookingsCsv();
    expect(csvExport, contains('Client Name,Event Date,Category'));
    expect(csvExport, contains('Clara & Sam'));

    final tempDir = await Directory.systemTemp.createTemp('notifyloop_csv_');
    try {
      final csvPath = await appState.exportAndShareBookingsCsv(
        directory: tempDir,
      );
      final csvFile = File(csvPath);
      expect(await csvFile.exists(), isTrue);
      expect(csvPath, endsWith('.csv'));
      final fileContent = await csvFile.readAsString();
      expect(fileContent, contains('Clara & Sam'));
      expect(fileContent, contains('Outdoor garden'));
    } finally {
      await tempDir.delete(recursive: true);
    }

    await appState.deleteBooking('bak-1');
    expect(appState.totalBookingsCount, 0);

    final restoredCount = await appState.restoreBackupJson(jsonBackup);
    expect(restoredCount, 1);
    expect(appState.totalBookingsCount, 1);
    expect(appState.bookings.first.clientName, 'Clara & Sam');
  });

  testWidgets('SettingsScreen Restore Backup requires confirmation before restoring', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );

    final backupState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );
    await backupState.addBooking(
      Booking(
        id: 'rest-1',
        clientName: 'Liam & Olivia',
        eventDate: DateTime(2027, 4, 10),
        category: EventCategory.wedding,
        totalPrice: 3000,
        advancePaid: 1000,
        payments: [
          PaymentEntry(
            id: 'pay-1',
            amount: 1000,
            paidAt: DateTime(2026, 12, 29),
            note: 'Initial advance',
          ),
        ],
        createdAt: DateTime(2026, 12, 29),
      ),
    );
    final jsonBackup = backupState.exportBackupJson();
    await appState.deleteBooking('rest-1');
    expect(appState.totalBookingsCount, 0);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsScreen(appState: appState),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Restore Backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore Backup'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '{"bookings": [...]}'),
      jsonBackup,
    );
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Restore?'), findsOneWidget);
    expect(
      find.text(
        'This backup contains 1 booking and 1 payment. Restoring will replace your current data.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirm Restore'));
    await tester.pumpAndSettle();

    expect(appState.totalBookingsCount, 1);
    expect(appState.bookings.first.clientName, 'Liam & Olivia');
    expect(appState.bookings.first.payments.length, 1);
  });

  test('ReminderService builds in-app pop-up alerts within advance days and supports dismissal', () {
    final service = ReminderService();
    final now = DateTime(2026, 12, 13, 8, 0);
    final booking = Booking(
      id: 'rem-1',
      clientName: 'Mia & Leo',
      eventDate: DateTime(2026, 12, 16),
      category: EventCategory.wedding,
      totalPrice: 2500,
      advancePaid: 500,
      paymentDueDate: DateTime(2026, 12, 15),
      createdAt: now,
    );

    const settings = ReminderSettings(
      eventRemindersEnabled: true,
      paymentRemindersEnabled: true,
      advanceDays: 3,
      notificationHour: 10,
      notificationMinute: 30,
    );

    final alerts = service.buildAlertsForBookings(
      [booking],
      settings,
      now: now,
    );

    expect(alerts.length, 2);
    expect(alerts[0].type, AlertType.payment);
    expect(alerts[0].message, contains('due in 2 days'));
    expect(alerts[1].type, AlertType.event);
    expect(alerts[1].message, contains('in 3 days'));

    service.dismissAll(alerts);
    expect(
      service.buildAlertsForBookings([booking], settings, now: now),
      isEmpty,
    );
    expect(
      service.buildAlertsForBookings(
        [booking],
        settings,
        now: now,
        includeDismissed: true,
      ).length,
      2,
    );

    final disabledSettings = settings.copyWith(
      eventRemindersEnabled: false,
      paymentRemindersEnabled: false,
    );
    expect(
      service.buildAlertsForBookings(
        [booking],
        disabledSettings,
        now: now,
        includeDismissed: true,
      ),
      isEmpty,
    );
  });

  testWidgets('HomeScreen pops up AlertPopupDialog when active alerts exist', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: ReminderService(),
    );
    final now = DateTime.now();
    await appState.addBooking(
      Booking(
        id: 'pop-1',
        clientName: 'Aria & Jude',
        eventDate: now.add(const Duration(days: 1)),
        category: EventCategory.wedding,
        totalPrice: 2000,
        advancePaid: 500,
        paymentDueDate: now,
        createdAt: now,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HomeScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AlertPopupDialog), findsOneWidget);
    expect(find.text('Notifyloop Alerts'), findsOneWidget);
    expect(find.text('Payment reminder: Aria & Jude'), findsOneWidget);

    await tester.tap(find.text('Dismiss All'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertPopupDialog), findsNothing);
    expect(appState.activeAlerts, isEmpty);
  });

  test('AppStorage starts empty and persists bookings, payments, and reminder settings across reloads', () async {
    SharedPreferences.setMockInitialValues({});
    final storage1 = await AppStorage.init();
    expect(storage1.loadBookings(), isEmpty);

    final state1 = AppState(
      storage: storage1,
      reminderService: ReminderService(),
    );
    expect(state1.totalBookingsCount, 0);

    await state1.addBooking(
      Booking(
        id: 'persist-1',
        clientName: 'Noah & Emma',
        eventDate: DateTime(2027, 5, 20),
        category: EventCategory.party,
        totalPrice: 1200,
        advancePaid: 300,
        paymentDueDate: DateTime(2027, 5, 10),
        createdAt: DateTime(2026, 12, 29),
      ),
    );
    await state1.recordPayment(
      bookingId: 'persist-1',
      amount: 200,
      note: 'Second installment',
    );
    await state1.updateReminderSettings(
      const ReminderSettings(advanceDays: 5, notificationHour: 14, notificationMinute: 15),
    );

    final storage2 = await AppStorage.init();
    final state2 = AppState(
      storage: storage2,
      reminderService: ReminderService(),
    );
    expect(state2.totalBookingsCount, 1);
    expect(state2.bookings.first.clientName, 'Noah & Emma');
    expect(state2.bookings.first.totalPaid, 500);
    expect(state2.bookings.first.balanceDue, 700);
    expect(state2.reminderSettings.advanceDays, 5);
    expect(state2.reminderSettings.formattedTime, '2:15 PM');
  });

  test(
    'Booking.paymentStatus and PaymentStatusBadge map Paid (green), Partially Paid (amber), Unpaid (muted navy), and Overdue (red)',
    () {
      final now = DateTime.now();
      final future = now.add(const Duration(days: 7));
      final past = now.subtract(const Duration(days: 2));

      final paid = Booking(
        id: '1',
        clientName: 'A',
        eventDate: future,
        category: EventCategory.wedding,
        totalPrice: 1000,
        advancePaid: 1000,
        createdAt: now,
      );
      final partial = Booking(
        id: '2',
        clientName: 'B',
        eventDate: future,
        category: EventCategory.birthday,
        totalPrice: 1000,
        advancePaid: 400,
        paymentDueDate: future,
        createdAt: now,
      );
      final unpaid = Booking(
        id: '3',
        clientName: 'C',
        eventDate: future,
        category: EventCategory.party,
        totalPrice: 1000,
        advancePaid: 0,
        paymentDueDate: future,
        createdAt: now,
      );
      final overdue = Booking(
        id: '4',
        clientName: 'D',
        eventDate: future,
        category: EventCategory.corporate,
        totalPrice: 1000,
        advancePaid: 200,
        paymentDueDate: past,
        createdAt: now,
      );

      expect(paid.paymentStatus, PaymentStatus.paid);
      expect(partial.paymentStatus, PaymentStatus.partiallyPaid);
      expect(unpaid.paymentStatus, PaymentStatus.unpaid);
      expect(overdue.paymentStatus, PaymentStatus.overdue);

      expect(
        const PaymentStatusBadge(status: PaymentStatus.paid).textColor,
        const Color(0xFF059669),
      );
      expect(
        const PaymentStatusBadge(status: PaymentStatus.partiallyPaid).textColor,
        const Color(0xFFD97706),
      );
      expect(
        const PaymentStatusBadge(status: PaymentStatus.unpaid).textColor,
        AppColors.navy.withValues(alpha: 0.72),
      );
      expect(
        const PaymentStatusBadge(status: PaymentStatus.overdue).textColor,
        const Color(0xFFDC2626),
      );
    },
  );

  test(
    'AppTheme configures light Material 3 with Navy text, Purple accent, and rounded white cards',
    () {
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
    },
  );
}
