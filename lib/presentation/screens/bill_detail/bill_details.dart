import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/presentation/screens/bill_add/bill_add_screen.dart';

import 'widgets/bill_details_card.dart';

import 'package:finals_billeave/services/bill_service.dart';
import 'package:finals_billeave/theme/app_theme.dart';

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
                BillDetailsCard(
                  bill: _bill,
                  isBusy: _busy,
                  onTogglePaid: _togglePaid,
                ),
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
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.primary),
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
