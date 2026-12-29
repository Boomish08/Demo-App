import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';

/// Quick action shortcuts for adding a booking and jumping to the calendar.
class DashboardShortcutsRow extends StatelessWidget {
  const DashboardShortcutsRow({
    super.key,
    required this.onAddBookingTap,
    required this.onCalendarTap,
  });

  final VoidCallback onAddBookingTap;
  final VoidCallback onCalendarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutCard(
            label: 'Add booking',
            subtitle: 'Create new event',
            icon: Icons.add_circle_rounded,
            accentColor: AppColors.purple,
            softColor: AppColors.purpleSoft,
            onTap: onAddBookingTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ShortcutCard(
            label: 'Calendar',
            subtitle: 'View schedule',
            icon: Icons.calendar_month_rounded,
            accentColor: AppColors.pink,
            softColor: AppColors.pinkSoft,
            onTap: onCalendarTap,
          ),
        ),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softColor,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
    );
  }
}

/// Reusable dashboard section with title, count badge, and friendly empty state.
class DashboardEmptySection extends StatelessWidget {
  const DashboardEmptySection({
    super.key,
    required this.title,
    required this.count,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.icon,
    required this.accentColor,
    required this.softColor,
  });

  final String title;
  final int count;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData icon;
  final Color accentColor;
  final Color softColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: textTheme.labelSmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 24, color: accentColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emptyTitle,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        emptySubtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
