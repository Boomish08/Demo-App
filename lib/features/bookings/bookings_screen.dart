import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/payment_status_badge.dart';
import '../../data/models/booking.dart';
import '../../state/app_state.dart';
import 'booking_details_screen.dart';
import 'booking_form_screen.dart';

/// Searchable list of client bookings with category icons, dates,
/// amounts, and payment status badges.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatCurrency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toInt()}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  List<Booking> _filterBookings(List<Booking> bookings) {
    final q = _query.trim().toLowerCase();
    final selectedCategory = widget.appState.selectedCategory;

    return bookings.where((booking) {
      if (selectedCategory != null && booking.category != selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return booking.clientName.toLowerCase().contains(q) ||
          booking.category.label.toLowerCase().contains(q) ||
          booking.notes.toLowerCase().contains(q);
    }).toList();
  }

  void _openNewBooking() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => BookingFormScreen(appState: widget.appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allBookings = widget.appState.bookings;
    final filtered = _filterBookings(allBookings);

    if (allBookings.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.purpleSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  size: 30,
                  color: AppColors.purple,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No bookings yet',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your client event bookings and payment schedules are empty. Start fresh with your real events.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _openNewBooking,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Booking'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search client, category, or notes...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.purple,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _openNewBooking,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Add'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 36,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No matching bookings',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Try another client name or clear your search filter.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    child: const Text('Clear search'),
                  ),
                ],
              ),
            ),
          )
        else
          ...filtered.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BookingCard(
                booking: booking,
                formattedEventDate: _formatDate(booking.eventDate),
                formattedDueDate: booking.paymentDueDate != null
                    ? _formatDate(booking.paymentDueDate!)
                    : null,
                formatCurrency: _formatCurrency,
                onTap: () => Navigator.of(context).push(
                  AppPageRoute<void>(
                    builder: (_) => BookingDetailsScreen(
                      appState: widget.appState,
                      bookingId: booking.id,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.formattedEventDate,
    required this.formattedDueDate,
    required this.formatCurrency,
    required this.onTap,
  });

  final Booking booking;
  final String formattedEventDate;
  final String? formattedDueDate;
  final String Function(double) formatCurrency;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: booking.category.pastelColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    booking.category.icon,
                    size: 22,
                    color: booking.category.accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.clientName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            formattedEventDate,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PaymentStatusBadge(status: booking.paymentStatus),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _AmountColumn(
                      label: 'Total',
                      amount: formatCurrency(booking.totalPrice),
                    ),
                  ),
                  Expanded(
                    child: _AmountColumn(
                      label: 'Paid',
                      amount: formatCurrency(booking.totalPaid),
                    ),
                  ),
                  Expanded(
                    child: _AmountColumn(
                      label: 'Balance',
                      amount: formatCurrency(booking.balanceDue),
                      highlight: !booking.isPaidInFull,
                    ),
                  ),
                ],
              ),
            ),
            if (formattedDueDate != null && !booking.isPaidInFull) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.purple,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Due $formattedDueDate',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.purple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  const _AmountColumn({
    required this.label,
    required this.amount,
    this.highlight = false,
  });

  final String label;
  final String amount;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          amount,
          style: textTheme.titleSmall?.copyWith(
            color: highlight ? AppColors.purple : AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
