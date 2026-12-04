import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/utils/date_helpers.dart';

class BillDetailsCard extends StatelessWidget {
  final Bill bill;
  final bool isBusy;
  final ValueChanged<bool> onTogglePaid;

  const BillDetailsCard({
    super.key,
    required this.bill,
    required this.isBusy,
    required this.onTogglePaid,
  });

  @override
  Widget build(BuildContext context) {
    final notes = (bill.notes == null || bill.notes!.trim().isEmpty)
        ? '--'
        : bill.notes!;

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
            bill.categoryName,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.textDark),
          ),
          const SizedBox(height: 10),
          const _DashedDivider(),
          const SizedBox(height: 10),
          _buildRow('Notes', notes),
          _buildRow('Amount Due', '₱${bill.amountDue.toStringAsFixed(2)}'),
          _buildRow('Due Date', formatIsoDate(bill.dueDate)),
          _buildRow('Billing Month', monthName(bill.billingMonth.month)),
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
              value: bill.isPaid,
              onChanged: isBusy
                  ? null
                  : (value) => onTogglePaid(value ?? false),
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
}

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
