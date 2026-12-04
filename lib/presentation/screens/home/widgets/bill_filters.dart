import 'package:material_ui/material_ui.dart';

import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/models/category.dart';

import 'package:finals_billeave/presentation/widgets/pill_dropdown.dart';

class BillFilters extends StatelessWidget {
  final BillStatus? selectedStatus;
  final String? selectedCategory;
  final List<Category> categories;
  final ValueChanged<BillStatus?> onStatusChanged;
  final ValueChanged<String?> onCategoryChanged;

  const BillFilters({
    super.key,
    required this.selectedStatus,
    required this.selectedCategory,
    required this.categories,
    required this.onStatusChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PillDropdown<BillStatus>(
          label: 'Status',
          value: selectedStatus,
          options: const {
            BillStatus.overdue: 'Overdue',
            BillStatus.upcoming: 'Upcoming',
            BillStatus.paid: 'Paid',
          },
          onChanged: onStatusChanged,
        ),
        PillDropdown<String>(
          label: 'Category',
          value: selectedCategory,
          options: {for (final c in categories) c.id: c.name},
          onChanged: onCategoryChanged,
        ),
      ],
    );
  }
}
