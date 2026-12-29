/// User-configurable preferences for local event and payment reminders.
class ReminderSettings {
  const ReminderSettings({
    this.eventRemindersEnabled = true,
    this.paymentRemindersEnabled = true,
    this.advanceDays = 2,
    this.notificationHour = 9,
    this.notificationMinute = 0,
  });

  final bool eventRemindersEnabled;
  final bool paymentRemindersEnabled;
  final int advanceDays;
  final int notificationHour;
  final int notificationMinute;

  String get formattedTime {
    final hour12 = notificationHour % 12 == 0 ? 12 : notificationHour % 12;
    final minuteStr = notificationMinute.toString().padLeft(2, '0');
    final period = notificationHour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minuteStr $period';
  }

  ReminderSettings copyWith({
    bool? eventRemindersEnabled,
    bool? paymentRemindersEnabled,
    int? advanceDays,
    int? notificationHour,
    int? notificationMinute,
  }) {
    return ReminderSettings(
      eventRemindersEnabled:
          eventRemindersEnabled ?? this.eventRemindersEnabled,
      paymentRemindersEnabled:
          paymentRemindersEnabled ?? this.paymentRemindersEnabled,
      advanceDays: advanceDays ?? this.advanceDays,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'eventRemindersEnabled': eventRemindersEnabled,
        'paymentRemindersEnabled': paymentRemindersEnabled,
        'advanceDays': advanceDays,
        'notificationHour': notificationHour,
        'notificationMinute': notificationMinute,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      eventRemindersEnabled: json['eventRemindersEnabled'] as bool? ?? true,
      paymentRemindersEnabled:
          json['paymentRemindersEnabled'] as bool? ?? true,
      advanceDays: json['advanceDays'] as int? ?? 2,
      notificationHour: json['notificationHour'] as int? ?? 9,
      notificationMinute: json['notificationMinute'] as int? ?? 0,
    );
  }
}
