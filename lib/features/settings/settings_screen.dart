import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/notifyloop_logo.dart';
import '../../services/reminder_service.dart';
import '../../state/app_state.dart';
import '../onboarding/onboarding_screen.dart';

/// Settings screen with reminder preferences, notification controls,
/// backup & export tools, and app information.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

  final AppState appState;

  static const List<int> _advanceDayOptions = [0, 1, 2, 3, 5, 7];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDateTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${_months[dt.month - 1]} ${dt.day} · $hour12:$minuteStr $period';
  }

  String _advanceDayLabel(int days) {
    if (days == 0) return 'Same day';
    if (days == 1) return '1 day';
    return '$days days';
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
      ),
    );
  }

  Future<void> _pickNotificationTime(BuildContext context) async {
    final settings = appState.reminderSettings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.notificationHour,
        minute: settings.notificationMinute,
      ),
      builder: (context, child) {
        final baseTheme = Theme.of(context);
        return Theme(
          data: baseTheme.copyWith(
            colorScheme: baseTheme.colorScheme.copyWith(
              primary: AppColors.purple,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await appState.updateReminderSettings(
        settings.copyWith(
          notificationHour: picked.hour,
          notificationMinute: picked.minute,
        ),
      );
    }
  }

  Future<void> _copyBackupJson(BuildContext context) async {
    final jsonText = appState.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!context.mounted) return;
    _showSnack(context, 'JSON backup copied to clipboard.');
  }

  Future<void> _exportAndShareCsv(BuildContext context) async {
    try {
      await appState.exportAndShareBookingsCsv();
      if (!context.mounted) return;
      _showSnack(context, 'CSV file exported and ready to share.');
    } catch (_) {
      final csvText = appState.exportBookingsCsv();
      await Clipboard.setData(ClipboardData(text: csvText));
      if (!context.mounted) return;
      _showSnack(context, 'CSV export copied to clipboard.');
    }
  }

  Future<void> _showRestoreDialog(BuildContext context) async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _RestoreBackupDialog(appState: appState),
    );
    if (result != null && context.mounted) {
      _showSnack(
        context,
        'Restored $result ${result == 1 ? 'booking' : 'bookings'} from backup.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final settings = appState.reminderSettings;
    final reminders = appState.scheduledReminders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.purpleSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: AppColors.purple,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications & Reminders',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            'Local alerts before events and payment due dates',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.purple,
                  title: Text(
                    'Event reminders',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Notify before scheduled event dates',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  value: settings.eventRemindersEnabled,
                  onChanged: (value) {
                    appState.updateReminderSettings(
                      settings.copyWith(eventRemindersEnabled: value),
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.purple,
                  title: Text(
                    'Payment reminders',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Notify before unpaid balance deadlines',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  value: settings.paymentRemindersEnabled,
                  onChanged: (value) {
                    appState.updateReminderSettings(
                      settings.copyWith(paymentRemindersEnabled: value),
                    );
                  },
                ),
                const Divider(height: 24, color: AppColors.border),
                Text(
                  'Advance days',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _advanceDayOptions.map((days) {
                    final selected = settings.advanceDays == days;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      backgroundColor: AppColors.background,
                      selectedColor: AppColors.purpleSoft,
                      side: BorderSide(
                        color: selected ? AppColors.purple : AppColors.border,
                      ),
                      label: Text(
                        _advanceDayLabel(days),
                        style: textTheme.labelMedium?.copyWith(
                          color: selected ? AppColors.purple : AppColors.navy,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      onSelected: (_) {
                        appState.updateReminderSettings(
                          settings.copyWith(advanceDays: days),
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: () => _pickNotificationTime(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 20,
                          color: AppColors.purple,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Notification time',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            settings.formattedTime,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.purple,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await appState.requestNotificationPermissions();
                          if (!context.mounted) return;
                          _showSnack(context, 'Notification permissions checked.');
                        },
                        icon: const Icon(Icons.verified_user_outlined, size: 18),
                        label: const Text('Permissions'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await appState.sendTestNotification();
                          if (!context.mounted) return;
                          _showSnack(context, 'Test notification triggered.');
                        },
                        icon: const Icon(Icons.notifications_none_rounded, size: 18),
                        label: const Text('Test Alert'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Scheduled Reminders',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.purpleSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${reminders.length}',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.purple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (reminders.isEmpty)
                  Text(
                    'No reminders scheduled yet. Reminders will be queued automatically when you add upcoming events or payment deadlines.',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  )
                else
                  ...reminders.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: r.type == ReminderType.event
                                    ? AppColors.purpleSoft
                                    : AppColors.pinkSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                r.type == ReminderType.event
                                    ? Icons.celebration_rounded
                                    : Icons.payments_rounded,
                                size: 18,
                                color: r.type == ReminderType.event
                                    ? AppColors.purple
                                    : AppColors.pink,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.title,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    _formatDateTime(r.scheduledAt),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Backup & Export',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Save a local JSON backup, restore bookings, or export a CSV spreadsheet.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsActionTile(
                  icon: Icons.backup_outlined,
                  iconColor: AppColors.purple,
                  softColor: AppColors.purpleSoft,
                  title: 'Backup Data (JSON)',
                  subtitle: 'Copy all bookings & reminder settings',
                  onTap: () => _copyBackupJson(context),
                ),
                const Divider(height: 16, color: AppColors.border),
                _SettingsActionTile(
                  icon: Icons.restore_rounded,
                  iconColor: AppColors.purple,
                  softColor: AppColors.purpleSoft,
                  title: 'Restore Backup',
                  subtitle: 'Paste a saved JSON backup to restore',
                  onTap: () => _showRestoreDialog(context),
                ),
                const Divider(height: 16, color: AppColors.border),
                _SettingsActionTile(
                  icon: Icons.table_chart_outlined,
                  iconColor: AppColors.pink,
                  softColor: AppColors.pinkSoft,
                  title: 'Export Bookings (CSV)',
                  subtitle: 'Generate a CSV file and share it',
                  onTap: () => _exportAndShareCsv(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'App Information',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const NotifyloopLogo(size: 46, showShadow: false),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppConstants.appName} v${AppConstants.appVersion}',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.appTagline,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border),
                _SettingsActionTile(
                  icon: Icons.auto_awesome_rounded,
                  iconColor: AppColors.purple,
                  softColor: AppColors.purpleSoft,
                  title: 'View Onboarding',
                  subtitle: 'Revisit the 3-step introduction',
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => OnboardingScreen(appState: appState),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.iconColor,
    required this.softColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color softColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: softColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: textTheme.bodySmall?.copyWith(
          color: AppColors.textMuted,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}

class _RestoreBackupDialog extends StatefulWidget {
  const _RestoreBackupDialog({required this.appState});

  final AppState appState;

  @override
  State<_RestoreBackupDialog> createState() => _RestoreBackupDialogState();
}

class _RestoreBackupDialogState extends State<_RestoreBackupDialog> {
  final _controller = TextEditingController();
  String? _errorText;
  bool _isRestoring = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Please paste a JSON backup');
      return;
    }

    late final ({int bookingsCount, int paymentsCount}) summary;
    try {
      summary = widget.appState.previewBackupJson(text);
    } catch (_) {
      setState(() => _errorText = 'Invalid backup JSON format');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (confirmContext) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Confirm Restore?',
          style: Theme.of(confirmContext).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
        ),
        content: Text(
          'This backup contains ${summary.bookingsCount} ${summary.bookingsCount == 1 ? 'booking' : 'bookings'} and ${summary.paymentsCount} ${summary.paymentsCount == 1 ? 'payment' : 'payments'}. Restoring will replace your current data.',
          style: Theme.of(confirmContext).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(confirmContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(confirmContext).pop(true),
            child: const Text('Confirm Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _errorText = null;
      _isRestoring = true;
    });
    try {
      final count = await widget.appState.restoreBackupJson(text);
      if (!mounted) return;
      Navigator.of(context).pop(count);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = 'Invalid backup JSON format';
        _isRestoring = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'Restore Backup',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Paste your Notifyloop JSON backup below. This replaces current bookings.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: '{"bookings": [...]}',
              errorText: _errorText,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isRestoring ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isRestoring ? null : _restore,
          child: Text(_isRestoring ? 'Restoring...' : 'Restore'),
        ),
      ],
    );
  }
}
