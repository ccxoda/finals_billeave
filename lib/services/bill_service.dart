import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finals_billeave/models/bill.dart';

class BillService {
  final _db = Supabase.instance.client;

  /// All of the signed-in user's bills for one month.
  /// RLS already limits rows to this user, so no user id is passed.
  Future<List<Bill>> fetchBills(DateTime month) async {
    // billing_month is stored as the 1st of the month, e.g. 2026-12-01
    final monthKey = DateTime(
      month.year,
      month.month,
      1,
    ).toIso8601String().substring(0, 10);

    final rows = await _db
        .from('bills')
        .select('*, categories(name, icon)') // join the category's name + icon
        .eq('billing_month', monthKey)
        .order('due_date');

    return rows.map<Bill>((row) => Bill.fromJson(row)).toList();
  }

  static const _selectWithCategory = '*, categories(name, icon)';

  Map<String, dynamic> _billValues({
    required String categoryId,
    String? notes,
    required double amountDue,
    required DateTime dueDate,
    required DateTime billingMonth,
  }) {
    return {
      'category_id': categoryId,
      'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      'amount_due': amountDue,
      'due_date': _dateOnly(dueDate),
      // the database requires the 1st of the month
      'billing_month': _dateOnly(
        DateTime(billingMonth.year, billingMonth.month, 1),
      ),
    };
  }

  /// add new bill for signed-in user
  /// defaults to false, so neither is sent from the app.
  Future<Bill> addBill({
    required String categoryId,
    String? notes,
    required double amountDue,
    required DateTime dueDate,
    required DateTime billingMonth,
  }) async {
    final row = await _db
        .from('bills')
        .insert(
          _billValues(
            categoryId: categoryId,
            notes: notes,
            amountDue: amountDue,
            dueDate: dueDate,
            billingMonth: billingMonth,
          ),
        )
        .select(_selectWithCategory)
        .single();
    return Bill.fromJson(row);
  }

  /// edits bill
  Future<Bill> updateBill({
    required String id,
    required String categoryId,
    String? notes,
    required double amountDue,
    required DateTime dueDate,
    required DateTime billingMonth,
  }) async {
    final row = await _db
        .from('bills')
        .update(
          _billValues(
            categoryId: categoryId,
            notes: notes,
            amountDue: amountDue,
            dueDate: dueDate,
            billingMonth: billingMonth,
          ),
        )
        .eq('id', id)
        .select(_selectWithCategory)
        .single();
    return Bill.fromJson(row);
  }

  /// permanently delets a bil;
  Future<void> deleteBill(String id) async {
    final deleted = await _db.from('bills').delete().eq('id', id).select('id');
    if (deleted.isEmpty) {
      throw Exception('Bill not found or not allowed to delete it.');
    }
  }

  String _dateOnly(DateTime d) => d.toIso8601String().substring(0, 10);

  /// marks bill as paid/unpaid
  Future<void> setPaid(String billId, bool isPaid) async {
    final updated = await _db
        .from('bills')
        .update({'is_paid': isPaid})
        .eq('id', billId)
        .select('id');

    // If RLS blocks an update, Supabase doesn't throw: it just updates 0 rows.
    if (updated.isEmpty) {
      throw Exception('Bill not found or not allowed to update it.');
    }
  }
}
