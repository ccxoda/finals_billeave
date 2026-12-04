import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';

class BillTopBar extends StatelessWidget {
  const BillTopBar({
    super.key,
    required this.title,
    this.onClose,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 24, 16),
  });

  final String title;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.primary, size: 30),
            onPressed: onClose ?? () => Navigator.pop(context),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
