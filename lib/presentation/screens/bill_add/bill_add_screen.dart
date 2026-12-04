import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';

import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/models/category.dart';

import 'widgets/add_category_dialog.dart';
import 'widgets/bill_form_sheet.dart';
import 'widgets/category_grid.dart';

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
    final result = await AddCategoryDialog.show(context);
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
          SafeArea(bottom: false, child: _buildTopBar()),
          Expanded(
            child: CategoryGrid(
              isLoading: _loadingCategories,
              error: _categoriesError,
              categories: _categories,
              selectedCategoryId: _selectedCategoryId,
              onRetry: _loadCategories,
              onSelectCategory: (id) =>
                  setState(() => _selectedCategoryId = id),
              onAddNew: _addCategory,
            ),
          ),
          Transform.translate(
            offset: Offset(0, -keyboard),
            child: BillFormSheet(
              keyboardInset: keyboard,
              isEditing: _isEditing,
              isSaving: _saving,
              notesController: _notesController,
              amountController: _amountController,
              dueDateController: _dueDateController,
              billingMonthController: _billingMonthController,
              onPickDueDate: _pickDueDate,
              onPickBillingMonth: _pickBillingMonth,
              onSave: _save,
            ),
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
}
