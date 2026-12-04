import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/models/category.dart';
import "package:finals_billeave/theme/app_theme.dart";
import 'package:finals_billeave/utils/category_icons.dart';

class CategoryGrid extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<Category> categories;
  final String? selectedCategoryId;
  final VoidCallback onRetry;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onAddNew;

  const CategoryGrid({
    super.key,
    required this.isLoading,
    required this.error,
    required this.categories,
    required this.selectedCategoryId,
    required this.onRetry,
    required this.onSelectCategory,
    required this.onAddNew,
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
            Text(error!),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 20.0;
        const minTileWidth = 76.0;
        final usableWidth = constraints.maxWidth - horizontalPadding * 2;
        final columns = (usableWidth / minTileWidth).floor().clamp(4, 8);

        return GridView.count(
          crossAxisCount: columns,
          padding: const EdgeInsets.fromLTRB(
            horizontalPadding,
            0,
            horizontalPadding,
            16,
          ),
          mainAxisSpacing: 12,
          crossAxisSpacing: 8,
          childAspectRatio: 0.82,
          children: [
            for (final category in categories)
              _CategoryTile(
                label: category.name,
                icon: iconForKey(category.icon),
                selected: category.id == selectedCategoryId,
                onTap: () => onSelectCategory(category.id),
              ),
            _CategoryTile(
              label: 'Add New',
              icon: Icons.add,
              selected: false,
              onTap: onAddNew,
            ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.primary : Colors.white,
              border: Border.all(
                color: selected ? AppColors.primary : Colors.grey.shade400,
              ),
            ),
            child: Icon(
              icon,
              size: 28,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textDark, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
