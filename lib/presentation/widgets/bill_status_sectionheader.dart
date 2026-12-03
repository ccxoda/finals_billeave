import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusSectionHeader extends StatelessWidget {
  const StatusSectionHeader({super.key, required this.status});

  final BillStatus status;

  Color get _color {
    switch (status) {
      case BillStatus.overdue:
        return AppColors.overdue;
      case BillStatus.upcoming:
        return AppColors.upcoming;
      case BillStatus.paid:
        return AppColors.paid;
    }
  }

  String get _label {
    switch (status) {
      case BillStatus.overdue:
        return 'Overdue';
      case BillStatus.upcoming:
        return 'Upcoming';
      case BillStatus.paid:
        return 'Paid';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Row(
        children: [
          Container(width: 4, height: 28, color: _color),
          const SizedBox(width: 8),
          Text(
            _label,
            style: GoogleFonts.momoTrustDisplay(
              fontSize: 22,
              // fontWeight: FontWeight.bold,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}
