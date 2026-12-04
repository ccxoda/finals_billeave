import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/presentation/screens/bills/bill_add_screen.dart';
import 'package:finals_billeave/services/bill_service.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({super.key, required this.bill});

  final Bill bill;

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  final _billService = BillService();

  late Bill _bill; // our own copy, so edits and the checkbox update this screen
  bool _changed = false; // tells Home to reload when we close
  bool _busy = false; // true while deleting

  static const _monthNames = [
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

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
  }

  void _close() => Navigator.pop(context, _changed);

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // isPaid checkbox
  Future<void> _togglePaid(bool isPaid) async {
    final previous = _bill;
    setState(() {
      _bill = _bill.copyWith(isPaid: isPaid);
      _changed = true;
    });
    try {
      await _billService.setPaid(previous.id, isPaid);
    } catch (e) {
      if (!mounted) return;
      setState(() => _bill = previous);
      _showError('Could not update the bill. Try again.');
    }
  }

  // ---- Edit: opens the Add Bill form filled with this bill ----
  Future<void> _edit() async {
    final updated = await Navigator.push<Bill>(
      context,
      MaterialPageRoute(builder: (_) => AddBillScreen(bill: _bill)),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _bill = updated;
      _changed = true;
    });
  }

  // ---- Duplicate: opens the form pre-filled; saving creates a NEW bill ----
  Future<void> _duplicate() async {
    final created = await Navigator.push<Bill>(
      context,
      MaterialPageRoute(
        builder: (_) => AddBillScreen(bill: _bill, duplicate: true),
      ),
    );
    if (created == null || !mounted) return;
    Navigator.pop(context, true); // back to Home, which reloads
  }

  // ---- Delete ----
  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this bill?'),
        content: Text(
          '${_bill.categoryName} (₱${_bill.amountDue.toStringAsFixed(2)}) '
          'will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.overdue),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _billService.deleteBill(_bill.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showError('Could not delete the bill. Please try again.');
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    // Also report "changed" when closed with the system back button/gesture
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopBar(),
                _buildCard(),
                const SizedBox(height: 8),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
            icon: const Icon(Icons.close, color: AppColors.primary, size: 30),
            onPressed: _close,
          ),
          Text(
            'Bill Details',
            style: GoogleFonts.momoTrustDisplay(
              fontSize: 22,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final notes = (_bill.notes == null || _bill.notes!.trim().isEmpty)
        ? '--'
        : _bill.notes!;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _bill.categoryName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const _DashedDivider(),
          const SizedBox(height: 10),
          _buildRow('Notes', notes),
          _buildRow('Amount Due', '₱${_bill.amountDue.toStringAsFixed(2)}'),
          _buildRow(
            'Due Date',
            _bill.dueDate.toIso8601String().substring(0, 10),
          ),
          _buildRow('Billing Month', _monthNames[_bill.billingMonth.month - 1]),
          _buildPaidRow(),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaidRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Text(
            'Paid',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Transform.scale(
            scale: 1.3,
            child: Checkbox(
              value: _bill.isPaid,
              onChanged: _busy ? null : (value) => _togglePaid(value ?? false),
              activeColor: AppColors.primary,
              side: BorderSide(color: Colors.grey.shade400, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Duplicate',
            icon: const Icon(Icons.file_copy, color: AppColors.primary),
            iconSize: 28,
            onPressed: _busy ? null : _duplicate,
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_square, color: AppColors.primary),
                iconSize: 28,
                onPressed: _busy ? null : _edit,
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete, color: AppColors.overdue),
                iconSize: 28,
                onPressed: _busy ? null : _delete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The dashed line under the card's title.
class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 4.0;
        const gap = 3.0;
        final count = (constraints.maxWidth / (dashWidth + gap)).floor();
        return Row(
          children: List.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1,
              margin: const EdgeInsets.only(right: gap),
              color: Colors.grey.shade500,
            ),
          ),
        );
      },
    );
  }
}
