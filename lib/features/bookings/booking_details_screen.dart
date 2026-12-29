import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/payment_status_badge.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment_entry.dart';
import '../../state/app_state.dart';
import 'booking_form_screen.dart';

/// Detailed view of a single booking with payment summary, notes,
/// and edit / delete actions.
class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({
    super.key,
    required this.appState,
    required this.bookingId,
  });

  final AppState appState;
  final String bookingId;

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

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatCurrency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toInt()}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  Future<void> _openEdit(BuildContext context, Booking booking) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => BookingFormScreen(
          appState: appState,
          existingBooking: booking,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Delete booking?',
          style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
        ),
        content: Text(
          'Are you sure you want to remove the booking for ${booking.clientName}? This cannot be undone.',
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: AppColors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await appState.deleteBooking(booking.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _showRecordPaymentDialog(
    BuildContext context,
    Booking booking,
  ) async {
    final result = await showDialog<({double amount, String note})>(
      context: context,
      builder: (_) => _RecordPaymentDialog(
        remainingBalance: booking.balanceDue,
        formatCurrency: _formatCurrency,
      ),
    );

    if (result != null) {
      await appState.recordPayment(
        bookingId: booking.id,
        amount: result.amount,
        note: result.note,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final booking = appState.findBookingById(bookingId);
        if (booking == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Booking Details')),
            body: const Center(child: Text('Booking not found')),
          );
        }

        final progress = booking.totalPrice > 0
            ? (booking.totalPaid / booking.totalPrice).clamp(0.0, 1.0)
            : 0.0;
        final percent = (progress * 100).round();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Booking Details'),
            actions: [
              IconButton(
                tooltip: 'Edit booking',
                icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
                onPressed: () => _openEdit(context, booking),
              ),
              IconButton(
                tooltip: 'Delete booking',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFDC2626),
                ),
                onPressed: () => _confirmDelete(context, booking),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContent(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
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
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: booking.category.pastelColor,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  booking.category.icon,
                                  size: 26,
                                  color: booking.category.accentColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: booking.category.pastelColor,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            booking.category.label,
                                            style: textTheme.labelSmall?.copyWith(
                                              color:
                                                  booking.category.accentColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        PaymentStatusBadge(
                                          status: booking.paymentStatus,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      booking.clientName,
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 16,
                                color: AppColors.purple,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Event on ${_formatDate(booking.eventDate)}',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w600,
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
                                'Payment Summary',
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$percent% paid',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.purple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: AppColors.purpleSoft,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.purple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _SummaryRow(
                            label: 'Total price',
                            value: _formatCurrency(booking.totalPrice),
                          ),
                          const SizedBox(height: 10),
                          _SummaryRow(
                            label: 'Total paid',
                            value: _formatCurrency(booking.totalPaid),
                          ),
                          const SizedBox(height: 10),
                          _SummaryRow(
                            label: 'Balance due',
                            value: _formatCurrency(booking.balanceDue),
                            valueColor: booking.isPaidInFull
                                ? const Color(0xFF059669)
                                : AppColors.purple,
                            isBold: true,
                          ),
                          const Divider(height: 24, color: AppColors.border),
                          _SummaryRow(
                            label: 'Payment due date',
                            value: booking.paymentDueDate != null
                                ? _formatDate(booking.paymentDueDate!)
                                : (booking.isPaidInFull
                                    ? 'Paid in full'
                                    : 'Not set'),
                          ),
                          if (!booking.isPaidInFull) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _showRecordPaymentDialog(context, booking),
                                icon: const Icon(Icons.add_card_rounded, size: 18),
                                label: const Text('Record Payment'),
                              ),
                            ),
                          ],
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
                                'Payment History',
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${booking.payments.length}',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.purple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (booking.payments.isEmpty)
                            Text(
                              'No payments recorded yet.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            )
                          else
                            ...booking.payments.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PaymentHistoryTile(
                                  entry: entry,
                                  formattedDate: _formatDate(entry.paidAt),
                                  formattedAmount: _formatCurrency(entry.amount),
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
                            'Notes',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            booking.notes.isNotEmpty
                                ? booking.notes
                                : 'No notes added for this booking.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: booking.notes.isNotEmpty
                                  ? AppColors.navy
                                  : AppColors.textMuted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openEdit(context, booking),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _confirmDelete(context, booking),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                          ),
                          label: const Text('Delete'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFEE2E2),
                            foregroundColor: const Color(0xFFDC2626),
                            minimumSize: const Size.fromHeight(50),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            color: valueColor ?? AppColors.navy,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RecordPaymentDialog extends StatefulWidget {
  const _RecordPaymentDialog({
    required this.remainingBalance,
    required this.formatCurrency,
  });

  final double remainingBalance;
  final String Function(double) formatCurrency;

  @override
  State<_RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<_RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.trim());
    Navigator.of(context).pop((amount: amount, note: _noteController.text));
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
        'Record Payment',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Remaining balance: ${widget.formatCurrency(widget.remainingBalance)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.purple,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: '0.00',
                prefixText: '\$ ',
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount';
                }
                if (parsed > widget.remainingBalance) {
                  return 'Cannot exceed ${widget.formatCurrency(widget.remainingBalance)}';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Final balance, Bank transfer',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save Payment'),
        ),
      ],
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({
    required this.entry,
    required this.formattedDate,
    required this.formattedAmount,
  });

  final PaymentEntry entry;
  final String formattedDate;
  final String formattedAmount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 16,
              color: Color(0xFF059669),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.note.isNotEmpty ? entry.note : 'Payment received',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  formattedDate,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formattedAmount,
            style: textTheme.titleSmall?.copyWith(
              color: const Color(0xFF059669),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
