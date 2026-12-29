import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page_route.dart';
import '../../data/models/booking.dart';
import '../../data/models/event_category.dart';
import '../../data/models/payment_entry.dart';
import '../../state/app_state.dart';

/// Rounded-card form for creating or editing an event booking.
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.appState,
    this.existingBooking,
  });

  final AppState appState;
  final Booking? existingBooking;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _totalPriceController = TextEditingController();
  final _advancePaidController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _eventDate;
  DateTime? _paymentDueDate;
  EventCategory _selectedCategory = EventCategory.wedding;
  bool _isSaving = false;

  bool get _isEditing => widget.existingBooking != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingBooking;
    if (existing != null) {
      _clientNameController.text = existing.clientName;
      _totalPriceController.text = _formatInputNumber(existing.totalPrice);
      _advancePaidController.text = _formatInputNumber(existing.advancePaid);
      _notesController.text = existing.notes;
      _eventDate = existing.eventDate;
      _paymentDueDate = existing.paymentDueDate;
      _selectedCategory = existing.category;
    }
  }

  String _formatInputNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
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

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void dispose() {
    _clientNameController.dispose();
    _totalPriceController.dispose();
    _advancePaidController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<DateTime?> _showThemedDatePicker({
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required String helpText,
  }) {
    final baseTheme = Theme.of(context);
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
      builder: (context, child) {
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
  }

  Future<void> _pickEventDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final initial = _eventDate != null && !_eventDate!.isBefore(today)
        ? _eventDate!
        : today;

    final picked = await _showThemedDatePicker(
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(now.year + 10),
      helpText: 'Select event date',
    );
    if (picked != null) {
      setState(() => _eventDate = picked);
      field.didChange(picked);
    }
  }

  Future<void> _pickPaymentDueDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final maxDate = _eventDate ?? DateTime(now.year + 10);
    final candidate = _paymentDueDate ?? _eventDate ?? today;
    final initial = candidate.isBefore(today)
        ? today
        : (candidate.isAfter(maxDate) ? maxDate : candidate);

    final picked = await _showThemedDatePicker(
      initialDate: initial,
      firstDate: today,
      lastDate: maxDate.isBefore(today) ? today : maxDate,
      helpText: 'Select payment deadline',
    );
    if (picked != null) {
      setState(() => _paymentDueDate = picked);
      field.didChange(picked);
    }
  }

  String? _validateEventDate(DateTime? value) {
    if (value == null) {
      return 'Please select an event date';
    }
    return null;
  }

  String? _validatePaymentDueDate(DateTime? value) {
    final total = double.tryParse(_totalPriceController.text.trim()) ?? 0;
    final advance = double.tryParse(_advancePaidController.text.trim()) ?? 0;
    final hasBalanceDue = total > 0 && advance < total;

    if (hasBalanceDue && value == null) {
      return 'Please select a payment deadline for the balance due';
    }
    if (value != null && _eventDate != null) {
      if (_dateOnly(value).isAfter(_dateOnly(_eventDate!))) {
        return 'Payment deadline cannot be after the event date';
      }
    }
    return null;
  }

  Future<void> _saveBooking() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid || _isSaving) return;

    setState(() => _isSaving = true);

    final totalPrice = double.parse(_totalPriceController.text.trim());
    final advanceText = _advancePaidController.text.trim();
    final advancePaid = advanceText.isEmpty ? 0.0 : double.parse(advanceText);

    final existing = widget.existingBooking;
    final now = DateTime.now();
    final List<PaymentEntry> payments = existing != null
        ? existing.payments
        : (advancePaid > 0
            ? [
                PaymentEntry(
                  id: now.microsecondsSinceEpoch.toString(),
                  amount: advancePaid,
                  paidAt: now,
                  note: 'Initial advance',
                ),
              ]
            : const []);

    final booking = Booking(
      id: existing?.id ?? now.microsecondsSinceEpoch.toString(),
      clientName: _clientNameController.text.trim(),
      eventDate: _eventDate!,
      category: _selectedCategory,
      totalPrice: totalPrice,
      advancePaid: advancePaid,
      paymentDueDate: _paymentDueDate,
      notes: _notesController.text.trim(),
      payments: payments,
      createdAt: existing?.createdAt ?? now,
    );

    if (_isEditing) {
      await widget.appState.updateBooking(booking);
    } else {
      await widget.appState.addBooking(booking);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Booking' : 'New Booking'),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('Client name'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _clientNameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Sophia & Liam',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.purple,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter the client name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Event date'),
                        const SizedBox(height: 8),
                        FormField<DateTime>(
                          initialValue: _eventDate,
                          validator: _validateEventDate,
                          builder: (field) => _DatePickerField(
                            valueText: _eventDate != null
                                ? _formatDate(_eventDate!)
                                : 'Select event date',
                            isPlaceholder: _eventDate == null,
                            errorText: field.errorText,
                            icon: Icons.calendar_today_rounded,
                            onTap: () => _pickEventDate(field),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Category'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: EventCategory.values.map((category) {
                            final selected = _selectedCategory == category;
                            return ChoiceChip(
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _selectedCategory = category);
                              },
                              showCheckmark: false,
                              backgroundColor: AppColors.background,
                              selectedColor: category.pastelColor,
                              side: BorderSide(
                                color: selected
                                    ? category.accentColor
                                    : AppColors.border,
                              ),
                              avatar: Icon(
                                category.icon,
                                size: 17,
                                color: category.accentColor,
                              ),
                              label: Text(
                                category.label,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _FieldLabel('Total price'),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _totalPriceController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: '0.00',
                                      prefixText: '\$ ',
                                    ),
                                    validator: (value) {
                                      final parsed = double.tryParse(
                                        value?.trim() ?? '',
                                      );
                                      if (parsed == null || parsed <= 0) {
                                        return 'Enter valid total';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _FieldLabel('Advance paid'),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _advancePaidController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: '0.00',
                                      prefixText: '\$ ',
                                    ),
                                    validator: (value) {
                                      final text = value?.trim() ?? '';
                                      if (text.isEmpty) return null;
                                      final advance = double.tryParse(text);
                                      if (advance == null || advance < 0) {
                                        return 'Invalid amount';
                                      }
                                      final total = double.tryParse(
                                        _totalPriceController.text.trim(),
                                      );
                                      if (total != null && advance > total) {
                                        return 'Exceeds total';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Payment due date'),
                        const SizedBox(height: 8),
                        FormField<DateTime>(
                          initialValue: _paymentDueDate,
                          validator: _validatePaymentDueDate,
                          builder: (field) => _DatePickerField(
                            valueText: _paymentDueDate != null
                                ? _formatDate(_paymentDueDate!)
                                : 'Select payment due date',
                            isPlaceholder: _paymentDueDate == null,
                            errorText: field.errorText,
                            icon: Icons.event_available_rounded,
                            onTap: () => _pickPaymentDueDate(field),
                            onClear: _paymentDueDate != null
                                ? () {
                                    setState(() => _paymentDueDate = null);
                                    field.didChange(null);
                                  }
                                : null,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Notes'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            hintText:
                                'Venue details, package deliverables, or special requests...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveBooking,
                    child: Text(
                      _isSaving
                          ? 'Saving...'
                          : (_isEditing ? 'Update Booking' : 'Save Booking'),
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.valueText,
    required this.isPlaceholder,
    required this.icon,
    required this.onTap,
    this.errorText,
    this.onClear,
  });

  final String valueText;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback onTap;
  final String? errorText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final borderColor = hasError
        ? Theme.of(context).colorScheme.error
        : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: hasError ? 1.4 : 1),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    valueText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isPlaceholder
                              ? AppColors.textMuted
                              : AppColors.navy,
                          fontWeight:
                              isPlaceholder ? FontWeight.w400 : FontWeight.w600,
                        ),
                  ),
                ),
                if (onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}
