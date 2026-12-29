import 'package:material_ui/material_ui.dart';
import '../../features/bookings/booking_details_screen.dart';
import '../../services/reminder_service.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import 'app_page_route.dart';

/// In-app pop-up alert dialog for upcoming events and payment deadlines.
class AlertPopupDialog extends StatelessWidget {
  const AlertPopupDialog({
    super.key,
    required this.appState,
    required this.alerts,
    this.isPreview = false,
  });

  final AppState appState;
  final List<AppAlert> alerts;
  final bool isPreview;

  static Future<void> show(
    BuildContext context, {
    required AppState appState,
    required List<AppAlert> alerts,
    bool isPreview = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertPopupDialog(
        appState: appState,
        alerts: alerts,
        isPreview: isPreview,
      ),
    );
  }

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

  String _formatDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.navy, AppColors.purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPreview ? 'Alert Preview' : 'Notifyloop Alerts',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${alerts.length} ${alerts.length == 1 ? 'notification' : 'notifications'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: alerts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    final isEvent = alert.type == AlertType.event;
                    final accentColor = alert.isOverdue
                        ? const Color(0xFFDC2626)
                        : (isEvent ? AppColors.purple : const Color(0xFFD97706));
                    final softColor = alert.isOverdue
                        ? const Color(0xFFFEE2E2)
                        : (isEvent
                            ? AppColors.purpleSoft
                            : const Color(0xFFFEF3C7));

                    return InkWell(
                      onTap: isPreview
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                AppPageRoute<void>(
                                  builder: (_) => BookingDetailsScreen(
                                    appState: appState,
                                    bookingId: alert.bookingId,
                                  ),
                                ),
                              );
                            },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: softColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isEvent
                                    ? Icons.celebration_rounded
                                    : Icons.payments_rounded,
                                size: 18,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    alert.message,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textMuted,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(alert.targetDate),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: accentColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!isPreview)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          appState.dismissAllAlerts(alerts);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Dismiss All'),
                      ),
                    ),
                  if (!isPreview) const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Got it'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
