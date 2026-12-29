import 'package:material_ui/material_ui.dart';
import '../../data/models/booking.dart';
import '../theme/app_theme.dart';

/// Pill badge displaying a booking's payment status with semantic colors:
/// Paid (green), Partially Paid (amber), Unpaid (muted navy), Overdue (red).
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({super.key, required this.status});

  final PaymentStatus status;

  Color get backgroundColor => switch (status) {
        PaymentStatus.paid => const Color(0xFFD1FAE5),
        PaymentStatus.partiallyPaid => const Color(0xFFFEF3C7),
        PaymentStatus.unpaid => AppColors.navy.withValues(alpha: 0.10),
        PaymentStatus.overdue => const Color(0xFFFEE2E2),
      };

  Color get textColor => switch (status) {
        PaymentStatus.paid => const Color(0xFF059669),
        PaymentStatus.partiallyPaid => const Color(0xFFD97706),
        PaymentStatus.unpaid => AppColors.navy.withValues(alpha: 0.72),
        PaymentStatus.overdue => const Color(0xFFDC2626),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
