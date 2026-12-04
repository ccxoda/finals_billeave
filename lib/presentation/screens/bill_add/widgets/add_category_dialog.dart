import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/presentation/widgets/app_textfield.dart';
import 'package:finals_billeave/utils/category_icons.dart';

class AddCategoryDialog extends StatefulWidget {
  const AddCategoryDialog({super.key});

  static Future<({String name, String icon})?> show(BuildContext context) {
    return showDialog<({String name, String icon})>(
      context: context,
      builder: (_) => const AddCategoryDialog(),
    );
  }

  @override
  State<AddCategoryDialog> createState() => AddCategoryDialogState();
}

class AddCategoryDialogState extends State<AddCategoryDialog> {
  final _nameController = TextEditingController();
  String _iconKey = 'receipt';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, (name: name, icon: _iconKey));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      title: Text(
        'New category',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: AppColors.primary),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _nameController,
              hint: 'Category name',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            const Text('Icon'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in categoryIcons.entries)
                  GestureDetector(
                    onTap: () => setState(() => _iconKey = entry.key),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: entry.key == _iconKey
                            ? AppColors.primary
                            : Colors.white,
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Icon(
                        entry.value,
                        size: 22,
                        color: entry.key == _iconKey
                            ? Colors.white
                            : AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
