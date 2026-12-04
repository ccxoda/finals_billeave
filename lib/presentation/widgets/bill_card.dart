import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/theme/app_theme.dart';

class BillCard extends StatelessWidget {
  const BillCard({
    super.key,
    required this.bill,
    required this.onChanged,
    this.onTap,
  });

  final Bill bill;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dueDate = bill.dueDate.toIso8601String().substring(
      0,
      10,
    ); // YYYY-MM-DD
    final radius = BorderRadius.circular(16);

    // Material + InkWell gives the card a tap ripple on top of the white fill
    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              // checkbox
              Transform.scale(
                scale: 1.45,
                child: Checkbox(
                  value: bill.isPaid,
                  onChanged: (value) => onChanged(value ?? false),
                  activeColor: AppColors.primary,
                  side: BorderSide(color: Colors.grey.shade400, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // category name + notes
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (bill.notes != null && bill.notes!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        bill.notes!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // amount + due date
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₱${bill.amountDue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1E4D4D),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dueDate,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
