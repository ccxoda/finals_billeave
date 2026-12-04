import 'package:material_ui/material_ui.dart';

import 'package:finals_billeave/models/bill.dart';

import 'package:finals_billeave/presentation/screens/bills/widgets/bill_card.dart';
import 'package:finals_billeave/presentation/screens/bills/widgets/bill_status_sectionheader.dart';

class BillList extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<Bill> bills;
  final List<BillStatus> statusOrder;
  final VoidCallback onRetry;
  final void Function(Bill bill, bool isPaid) onTogglePaid;
  final ValueChanged<Bill> onTapBill;

  const BillList({
    super.key,
    required this.isLoading,
    required this.error,
    required this.bills,
    required this.statusOrder,
    required this.onRetry,
    required this.onTogglePaid,
    required this.onTapBill,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Could not load bills.\n$error', textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (bills.isEmpty) {
      return const Center(child: Text('No bills found'));
    }

    // Group into status sections
    final children = <Widget>[];
    for (final status in statusOrder) {
      final group = bills.where((bill) => bill.status == status).toList();
      if (group.isEmpty) continue;

      children.add(StatusSectionHeader(status: status));
      for (final bill in group) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BillCard(
              bill: bill,
              onChanged: (value) => onTogglePaid(bill, value),
              onTap: () => onTapBill(bill),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: children,
    );
  }
}
