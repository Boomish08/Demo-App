import 'event_category.dart';
import 'payment_entry.dart';

/// Payment status states for a booking.
enum PaymentStatus {
  paid('Paid'),
  partiallyPaid('Partially Paid'),
  unpaid('Unpaid'),
  overdue('Overdue');

  const PaymentStatus(this.label);

  final String label;
}

/// Represents a client event booking with payment history and automatic balance calculation.
class Booking {
  const Booking({
    required this.id,
    required this.clientName,
    required this.eventDate,
    required this.category,
    required this.totalPrice,
    required this.advancePaid,
    this.paymentDueDate,
    this.notes = '',
    this.payments = const [],
    required this.createdAt,
  });

  final String id;
  final String clientName;
  final DateTime eventDate;
  final EventCategory category;
  final double totalPrice;
  final double advancePaid;
  final DateTime? paymentDueDate;
  final String notes;
  final List<PaymentEntry> payments;
  final DateTime createdAt;

  /// Total amount collected from all recorded payments (or initial advance).
  double get totalPaid {
    if (payments.isNotEmpty) {
      return payments.fold(0.0, (sum, entry) => sum + entry.amount);
    }
    return advancePaid;
  }

  /// Remaining balance due, automatically calculated and clamped at 0.
  double get balanceDue {
    final diff = totalPrice - totalPaid;
    return diff < 0 ? 0 : diff;
  }

  bool get isPaidInFull => balanceDue <= 0;

  PaymentStatus get paymentStatus {
    if (isPaidInFull) return PaymentStatus.paid;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (paymentDueDate != null) {
      final due = DateTime(
        paymentDueDate!.year,
        paymentDueDate!.month,
        paymentDueDate!.day,
      );
      if (due.isBefore(today)) return PaymentStatus.overdue;
    }

    if (totalPaid > 0) return PaymentStatus.partiallyPaid;
    return PaymentStatus.unpaid;
  }

  Booking copyWith({
    String? id,
    String? clientName,
    DateTime? eventDate,
    EventCategory? category,
    double? totalPrice,
    double? advancePaid,
    DateTime? paymentDueDate,
    String? notes,
    List<PaymentEntry>? payments,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      eventDate: eventDate ?? this.eventDate,
      category: category ?? this.category,
      totalPrice: totalPrice ?? this.totalPrice,
      advancePaid: advancePaid ?? this.advancePaid,
      paymentDueDate: paymentDueDate ?? this.paymentDueDate,
      notes: notes ?? this.notes,
      payments: payments ?? this.payments,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientName': clientName,
        'eventDate': eventDate.toIso8601String(),
        'category': category.name,
        'totalPrice': totalPrice,
        'advancePaid': advancePaid,
        'paymentDueDate': paymentDueDate?.toIso8601String(),
        'notes': notes,
        'payments': payments.map((p) => p.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? '';
    final category = EventCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => EventCategory.otherServices,
    );

    final rawPayments = json['payments'] as List<dynamic>? ?? const [];
    final payments = rawPayments
        .map((item) => PaymentEntry.fromJson(item as Map<String, dynamic>))
        .toList();

    return Booking(
      id: json['id'] as String,
      clientName: json['clientName'] as String,
      eventDate: DateTime.parse(json['eventDate'] as String),
      category: category,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      advancePaid: (json['advancePaid'] as num).toDouble(),
      paymentDueDate: json['paymentDueDate'] != null
          ? DateTime.parse(json['paymentDueDate'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      payments: payments,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
