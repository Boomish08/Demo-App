/// Service responsible for managing booking and payment reminder operations.
class ReminderService {
  const ReminderService();

  /// Returns the number of scheduled reminders currently active.
  /// Starts at 0 with empty storage.
  int get scheduledCount => 0;
}
