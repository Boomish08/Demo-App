import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/payment_status_badge.dart';
import '../../data/models/booking.dart';
import '../../state/app_state.dart';
import '../bookings/booking_details_screen.dart';

/// Monthly calendar displaying event and payment deadline markers
/// and the bookings associated with the selected date.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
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

  static const List<String> _weekdays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month, 1);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDate(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.day}, ${date.year}';

  String _formatCurrency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toInt()}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  void _previousMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    });
  }

  bool _hasEventOn(DateTime day, List<Booking> bookings) =>
      bookings.any((b) => _isSameDay(b.eventDate, day));

  bool _hasDeadlineOn(DateTime day, List<Booking> bookings) => bookings.any(
        (b) => b.paymentDueDate != null && _isSameDay(b.paymentDueDate!, day),
      );

  List<Booking> _bookingsForDay(DateTime day, List<Booking> bookings) {
    return bookings.where((b) {
      final isEvent = _isSameDay(b.eventDate, day);
      final isDeadline =
          b.paymentDueDate != null && _isSameDay(b.paymentDueDate!, day);
      return isEvent || isDeadline;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bookings = widget.appState.bookings;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstWeekdayOffset = _focusedMonth.weekday % 7; // Sun = 0 .. Sat = 6
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final weekCount = (totalCells / 7).ceil();

    final selectedBookings = _bookingsForDay(_selectedDate, bookings);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: _previousMonth,
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.navy,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: _nextMonth,
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: _weekdays
                      .map(
                        (day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                ...List.generate(weekCount, (weekIndex) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: List.generate(7, (dayIndex) {
                        final cellIndex = weekIndex * 7 + dayIndex;
                        final dayNumber = cellIndex - firstWeekdayOffset + 1;
                        if (dayNumber < 1 || dayNumber > daysInMonth) {
                          return const Expanded(child: SizedBox(height: 46));
                        }

                        final date = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month,
                          dayNumber,
                        );
                        final isSelected = _isSameDay(date, _selectedDate);
                        final isToday = _isSameDay(date, today);
                        final hasEvent = _hasEventOn(date, bookings);
                        final hasDeadline = _hasDeadlineOn(date, bookings);

                        return Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _selectedDate = date),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.purple
                                    : (isToday
                                        ? AppColors.purpleSoft
                                            .withValues(alpha: 0.65)
                                        : Colors.transparent),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$dayNumber',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? AppColors.white
                                          : AppColors.navy,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (hasEvent)
                                        Container(
                                          width: 5,
                                          height: 5,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.white
                                                : AppColors.purple,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasDeadline)
                                        Container(
                                          width: 5,
                                          height: 5,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1.5,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: AppColors.pink,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }),
                const Divider(height: 20, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _LegendDot(
                      color: AppColors.purple,
                      label: 'Event',
                    ),
                    const SizedBox(width: 20),
                    const _LegendDot(
                      color: AppColors.pink,
                      label: 'Payment deadline',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              _formatDate(_selectedDate),
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${selectedBookings.length}',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.purple,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (selectedBookings.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.purpleSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.event_busy_rounded,
                      color: AppColors.purple,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Clear schedule',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No events or payment deadlines fall on this date.',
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
          )
        else
          ...selectedBookings.map((booking) {
            final isEvent = _isSameDay(booking.eventDate, _selectedDate);
            final isDeadline = booking.paymentDueDate != null &&
                _isSameDay(booking.paymentDueDate!, _selectedDate);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute<void>(
                      builder: (_) => BookingDetailsScreen(
                        appState: widget.appState,
                        bookingId: booking.id,
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: booking.category.pastelColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                booking.category.icon,
                                size: 20,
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
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Balance: ${_formatCurrency(booking.balanceDue)}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PaymentStatusBadge(status: booking.paymentStatus),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (isEvent)
                              const _MarkerTag(
                                label: 'Event day',
                                color: AppColors.purple,
                                backgroundColor: AppColors.purpleSoft,
                              ),
                            if (isDeadline)
                              const _MarkerTag(
                                label: 'Payment due',
                                color: Color(0xFFDB2777),
                                backgroundColor: AppColors.pinkSoft,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _MarkerTag extends StatelessWidget {
  const _MarkerTag({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
