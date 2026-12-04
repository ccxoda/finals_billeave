import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/utils/category_icons.dart';

import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/models/category.dart';

import 'package:finals_billeave/presentation/widgets/app_textfield.dart';

import 'package:finals_billeave/services/bill_service.dart';
import 'package:finals_billeave/services/category_service.dart';

class AddBillScreen extends StatefulWidget {
  /// no bill: add new one
  /// bill only: edit that bill
  /// bill + duplicate: new bill pre-filled from that bill
  const AddBillScreen({super.key, this.bill, this.duplicate = false});

  final Bill? bill;
  final bool duplicate;

  @override
  State<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends State<AddBillScreen> {
  final _categoryService = CategoryService();

  final _notesController = TextEditingController();
  final _amountController = TextEditingController();
  final _dueDateController = TextEditingController(); // shows the picked date
  final _billingMonthController =
      TextEditingController(); // shows "December 2026"

  // ---- State ----
  List<Category> _categories = [];
  bool _loadingCategories = true;
  String? _categoriesError;
  String? _selectedCategoryId;
  DateTime? _dueDate;
  DateTime? _billingMonth; // always the 1st of the month
  bool _saving = false;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool get _isEditing => widget.bill != null && !widget.duplicate;

  @override
  void initState() {
    super.initState();
    _prefillFromBill();
    _loadCategories();
  }

  void _prefillFromBill() {
    final bill = widget.bill;
    if (bill == null) return;

    _selectedCategoryId = bill.categoryId;
    _notesController.text = bill.notes ?? '';
    _amountController.text = bill.amountDue.toStringAsFixed(2);

    // A duplicate is usually next month's copy, so move both dates forward
    // one month. Set shift to 0 if you want an exact copy instead.
    final shift = widget.duplicate ? 1 : 0;
    _dueDate = _addMonths(bill.dueDate, shift);
    _dueDateController.text = _dueDate!.toIso8601String().substring(0, 10);
    _setBillingMonth(_addMonths(bill.billingMonth, shift));
  }

  /// Adds months without overflowing (Jan 31 + 1 month = Feb 28/29).
  DateTime _addMonths(DateTime date, int months) {
    final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(date.year, date.month + months, day);
  }

  @override
  void dispose() {
    _notesController.dispose();
    _amountController.dispose();
    _dueDateController.dispose();
    _billingMonthController.dispose();
    super.dispose();
  }

  // ---- Categories ----
  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoriesError = null;
    });
    try {
      final categories = await _categoryService.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _categoriesError = 'Could not load categories.';
        _loadingCategories = false;
      });
    }
  }

  Future<void> _addCategory() async {
    final result = await showDialog<({String name, String icon})>(
      context: context,
      builder: (_) => const _AddCategoryDialog(),
    );
    if (result == null) return;

    try {
      final category = await _categoryService.addCategory(
        name: result.name,
        icon: result.icon,
      );
      if (!mounted) return;
      setState(() {
        _categories = [..._categories, category];
        _selectedCategoryId = category.id; // select the new one right away
      });
    } catch (e) {
      _showError('Could not add the category. Please try again.');
    }
  }

  // ---- Pickers ----
  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null) return;

    setState(() {
      _dueDate = picked;
      _dueDateController.text = picked.toIso8601String().substring(0, 10);
      // First time only: guess the billing month from the due date
      if (_billingMonth == null) {
        _setBillingMonth(picked);
      }
    });
  }

  Future<void> _pickBillingMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _billingMonth ?? _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      helpText: 'Select any day in the billing month',
    );
    if (picked == null) return;
    setState(() => _setBillingMonth(picked));
  }

  void _setBillingMonth(DateTime date) {
    _billingMonth = DateTime(date.year, date.month, 1);
    _billingMonthController.text =
        '${_monthNames[date.month - 1]} ${date.year}';
  }

  // ---- Save ----
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', ''),
    );

    if (_selectedCategoryId == null) {
      _showError('Please pick a category.');
      return;
    }
    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount.');
      return;
    }
    if (_dueDate == null) {
      _showError('Please pick a due date.');
      return;
    }
    if (_billingMonth == null) {
      _showError('Please pick a billing month.');
      return;
    }

    setState(() => _saving = true);
    try {
      final service = BillService();
      final Bill saved;
      if (_isEditing) {
        saved = await service.updateBill(
          id: widget.bill!.id,
          categoryId: _selectedCategoryId!,
          notes: _notesController.text,
          amountDue: amount,
          dueDate: _dueDate!,
          billingMonth: _billingMonth!,
        );
      } else {
        saved = await service.addBill(
          categoryId: _selectedCategoryId!,
          notes: _notesController.text,
          amountDue: amount,
          dueDate: _dueDate!,
          billingMonth: _billingMonth!,
        );
      }
      if (!mounted) return;
      // The saved bill goes back to the previous screen (null = cancelled)
      Navigator.pop(context, saved);
    } catch (e) {
      _showError('Could not save the bill. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          SafeArea(bottom: false, child: _buildTopBar()), // fixed
          Expanded(child: _buildCategoryGrid()), // the only scrollable part
          Transform.translate(
            offset: Offset(0, -keyboard), // slide up above the keyboard
            child: _buildFormSheet(keyboard), // fixed
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.primary, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            _isEditing ? 'Edit Bill' : 'Add New Bill',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    if (_loadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_categoriesError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_categoriesError!),
            TextButton(onPressed: _loadCategories, child: const Text('Retry')),
          ],
        ),
      );
    }

    // No shrinkWrap: the grid fills the space above the sheet and scrolls
    // by itself when there are more categories than fit.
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
            for (final category in _categories)
              _CategoryTile(
                label: category.name,
                icon: iconForKey(category.icon),
                selected: category.id == _selectedCategoryId,
                onTap: () => setState(() => _selectedCategoryId = category.id),
              ),
            _CategoryTile(
              label: 'Add New',
              icon: Icons.add,
              selected: false,
              onTap: _addCategory,
            ),
          ],
        );
      },
    );
  }

  Widget _buildFormSheet(double keyboard) {
    final media = MediaQuery.of(context);

    // Small screens get the compact look, bigger screens keep the roomy one.
    final compact = media.size.height < 700;

    final fieldGap = compact ? 10.0 : 14.0;
    final buttonGap = compact ? 18.0 : 28.0;
    final topPadding = compact ? 26.0 : 36.0;
    final sidePadding = compact ? 28.0 : 32.0;
    final restingBottom = compact ? 22.0 : 32.0;
    // less empty space under the button while the keyboard is open
    final bottomPadding = keyboard > 0
        ? 12.0
        : restingBottom + media.padding.bottom;
    final cornerRadius = compact ? 40.0 : 48.0;
    final buttonWidth = compact ? 170.0 : 190.0;
    final buttonHeight = compact ? 44.0 : 52.0;
    final buttonFont = compact ? 14.0 : 16.0;

    // Normally the sheet is just as tall as its content (static). Only on a
    // short screen with the keyboard open does it get capped and scroll.
    final maxHeight = media.size.height - keyboard - media.padding.top;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0XFF1F8F8C), Color(0xff3CB8A2)],
          ),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(cornerRadius),
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            sidePadding,
            topPadding,
            sidePadding,
            bottomPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _notesController,
                hint: 'Notes',
                dense: compact,
                textCapitalization: TextCapitalization.sentences,
              ),
              SizedBox(height: fieldGap),
              AppTextField(
                controller: _amountController,
                hint: 'Amount Due',
                dense: compact,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
              SizedBox(height: fieldGap),
              AppTextField(
                controller: _dueDateController,
                hint: 'Due Date',
                dense: compact,
                readOnly: true,
                onTap: _pickDueDate,
              ),
              SizedBox(height: fieldGap),
              AppTextField(
                controller: _billingMonthController,
                hint: 'Billing Month',
                dense: compact,
                readOnly: true,
                onTap: _pickBillingMonth,
              ),
              SizedBox(height: buttonGap),
              SizedBox(
                width: buttonWidth,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(buttonHeight),
                    textStyle: TextStyle(
                      fontSize: buttonFont,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Add New Bill',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.surface,
                                fontSize: 16,
                              ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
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

/// dialog for creating a custom category
class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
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
