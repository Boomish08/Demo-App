import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';

/// Navy-to-purple gradient hero section displaying key booking and payment metrics.
class DashboardHeroSection extends StatelessWidget {
  const DashboardHeroSection({
    super.key,
    required this.totalBookings,
    required this.upcomingEvents,
    required this.outstandingAmount,
    required this.collectedAmount,
  });

  final int totalBookings;
  final int upcomingEvents;
  final double outstandingAmount;
  final double collectedAmount;

  String _formatCurrency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toInt()}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.pink,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Dashboard',
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroMetricCard(
                  label: 'Total bookings',
                  value: '$totalBookings',
                  icon: Icons.event_note_rounded,
                  iconColor: AppColors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetricCard(
                  label: 'Upcoming events',
                  value: '$upcomingEvents',
                  icon: Icons.celebration_rounded,
                  iconColor: AppColors.pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroMetricCard(
                  label: 'Outstanding',
                  value: _formatCurrency(outstandingAmount),
                  icon: Icons.pending_actions_rounded,
                  iconColor: AppColors.pink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetricCard(
                  label: 'Collected',
                  value: _formatCurrency(collectedAmount),
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetricCard extends StatelessWidget {
  const _HeroMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 10),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.white.withValues(alpha: 0.78),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
