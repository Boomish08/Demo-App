import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/booking.dart';
import '../data/models/reminder_settings.dart';

enum ReminderType { event, payment }

/// Computed reminder item for an event or payment deadline.
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.type,
  });

  final int id;
  final String bookingId;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final ReminderType type;
}

/// Service responsible for computing and scheduling local event and payment reminders.
class ReminderService {
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  int _scheduledCount = 0;

  int get scheduledCount => _scheduledCount;

  static const String _channelId = 'notifyloop_reminders';
  static const String _channelName = 'Booking & Payment Reminders';
  static const String _channelDesc =
      'Local reminders for upcoming client events and payment deadlines.';

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } on MissingPluginException {
      // Platform channel unavailable in unit/widget tests.
    } catch (_) {
      // Ignore initialization errors on unsupported host platforms.
    }
  }

  Future<void> requestPermissions() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } on MissingPluginException {
      // Ignore in test environments.
    } catch (_) {
      // Ignore on unsupported host platforms.
    }
  }

  /// Builds all upcoming event and payment reminders for [bookings]
  /// according to [settings].
  List<ScheduledReminder> buildRemindersForBookings(
    List<Booking> bookings,
    ReminderSettings settings, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final reminders = <ScheduledReminder>[];

    for (final booking in bookings) {
      if (settings.eventRemindersEnabled) {
        final targetDate = booking.eventDate.subtract(
          Duration(days: settings.advanceDays),
        );
        final scheduledAt = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          settings.notificationHour,
          settings.notificationMinute,
        );
        if (scheduledAt.isAfter(currentTime)) {
          final daysLabel = settings.advanceDays == 0
              ? 'today'
              : (settings.advanceDays == 1
                  ? 'tomorrow'
                  : 'in ${settings.advanceDays} days');
          reminders.add(
            ScheduledReminder(
              id: '${booking.id}_event'.hashCode & 0x7fffffff,
              bookingId: booking.id,
              title: 'Upcoming ${booking.category.label}: ${booking.clientName}',
              body: 'Event is scheduled $daysLabel.',
              scheduledAt: scheduledAt,
              type: ReminderType.event,
            ),
          );
        }
      }

      if (settings.paymentRemindersEnabled &&
          !booking.isPaidInFull &&
          booking.paymentDueDate != null) {
        final targetDate = booking.paymentDueDate!.subtract(
          Duration(days: settings.advanceDays),
        );
        final scheduledAt = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          settings.notificationHour,
          settings.notificationMinute,
        );
        if (scheduledAt.isAfter(currentTime)) {
          final balance = booking.balanceDue == booking.balanceDue.roundToDouble()
              ? '\$${booking.balanceDue.toInt()}'
              : '\$${booking.balanceDue.toStringAsFixed(2)}';
          reminders.add(
            ScheduledReminder(
              id: '${booking.id}_payment'.hashCode & 0x7fffffff,
              bookingId: booking.id,
              title: 'Payment due: ${booking.clientName}',
              body: 'Remaining balance of $balance is due soon.',
              scheduledAt: scheduledAt,
              type: ReminderType.payment,
            ),
          );
        }
      }
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return reminders;
  }

  /// Cancels existing notifications and schedules all active reminders.
  Future<void> syncReminders(
    List<Booking> bookings,
    ReminderSettings settings,
  ) async {
    final reminders = buildRemindersForBookings(bookings, settings);
    _scheduledCount = reminders.length;

    if (!_initialized) {
      await init();
    }

    try {
      await _plugin.cancelAll();
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);

      for (final reminder in reminders) {
        final tzDate = tz.TZDateTime.from(reminder.scheduledAt, tz.local);
        await _plugin.zonedSchedule(
          id: reminder.id,
          title: reminder.title,
          body: reminder.body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on MissingPluginException {
      // Platform channel unavailable in unit/widget tests.
    } catch (_) {
      // Ignore scheduling errors on unsupported host platforms.
    }
  }

  /// Sends an immediate test notification so users can verify device alerts.
  Future<void> sendTestNotification() async {
    if (!_initialized) {
      await init();
    }
    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.show(
        id: 999999,
        title: 'Notifyloop Reminder Test',
        body: 'Local event and payment notifications are working.',
        notificationDetails: details,
      );
    } on MissingPluginException {
      // Platform channel unavailable in unit/widget tests.
    } catch (_) {
      // Ignore on unsupported host platforms.
    }
  }
}
