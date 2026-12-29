import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/theme/app_theme.dart';
import 'package:notifyloop/core/widgets/floating_bottom_nav_bar.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';
import 'package:notifyloop/core/widgets/payment_status_badge.dart';
import 'package:notifyloop/data/local/app_storage.dart';
import 'package:notifyloop/data/models/booking.dart';
import 'package:notifyloop/data/models/event_category.dart';
import 'package:notifyloop/features/bookings/booking_details_screen.dart';
import 'package:notifyloop/features/bookings/booking_form_screen.dart';
import 'package:notifyloop/features/bookings/bookings_screen.dart';
import 'package:notifyloop/features/calendar/calendar_screen.dart';
import 'package:notifyloop/features/home/home_screen.dart';
import 'package:notifyloop/features/home/widgets/category_chips_section.dart';
import 'package:notifyloop/features/home/widgets/dashboard_hero.dart';
import 'package:notifyloop/features/home/widgets/dashboard_sections.dart';
import 'package:notifyloop/features/onboarding/onboarding_screen.dart';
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
      reminderService: const ReminderService(),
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
    expect(find.text('Preferences'), findsOneWidget);
  });

  testWidgets('BookingFormScreen validates and saves a new booking', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final storage = await AppStorage.init();
    final appState = AppState(
      storage: storage,
      reminderService: const ReminderService(),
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
      reminderService: const ReminderService(),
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
      reminderService: const ReminderService(),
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
      reminderService: const ReminderService(),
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
