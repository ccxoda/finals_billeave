enum BillStatus { paid, upcoming, overdue }

class Bill {
  final String id;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String? notes;
  final double amountDue;
  final DateTime dueDate;
  final DateTime billingMonth;
  final bool isPaid;

  const Bill({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.notes,
    required this.amountDue,
    required this.dueDate,
    required this.billingMonth,
    required this.isPaid,
  });

  /// Status is calculated, never stored (paid / overdue / upcoming)
  /// depends on today's date
  BillStatus get status {
    if (isPaid) return BillStatus.paid;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return dueDate.isBefore(today) ? BillStatus.overdue : BillStatus.upcoming;
  }

  /// A copy of this bill with is_paid changed (used for instant UI updates).
  Bill copyWith({bool? isPaid}) {
    return Bill(
      id: id,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      notes: notes,
      amountDue: amountDue,
      dueDate: dueDate,
      billingMonth: billingMonth,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    // select('*, categories(name, icon)') nests the category under 'categories'
    final category = json['categories'] as Map<String, dynamic>?;
    return Bill(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: category?['name'] as String? ?? 'Unknown',
      categoryIcon: category?['icon'] as String? ?? 'receipt',
      notes: json['notes'] as String?,
      amountDue: double.parse(json['amount_due'].toString()),
      dueDate: DateTime.parse(json['due_date'] as String),
      billingMonth: DateTime.parse(json['billing_month'] as String),
      isPaid: json['is_paid'] as bool,
    );
  }
}
