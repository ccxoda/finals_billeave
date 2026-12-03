import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';

class PillDropdown<T extends Object> extends StatelessWidget {
  const PillDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.width = 180,
  });

  final String label;
  final T? value;
  final Map<T, String> options; // value -> text shown in the menu
  final ValueChanged<T?> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T?>(
          isExpanded: true,
          isDense: true,
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          // style: const TextStyle(fontSize: 16, color: AppColors.textDark),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textDark, fontSize: 16),
          borderRadius: BorderRadius.circular(16),
          items: [
            DropdownMenuItem<T?>(value: null, child: Text('All')),
            for (final entry in options.entries)
              DropdownMenuItem<T?>(value: entry.key, child: Text(entry.value)),
          ],
          // What the closed pill shows (same order as items above)
          selectedItemBuilder: (context) => [
            Text(label, overflow: TextOverflow.ellipsis),
            for (final entry in options.entries)
              Text(entry.value, overflow: TextOverflow.ellipsis),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
