import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/presentation/widgets/app_textfield.dart';

class BillFormSheet extends StatelessWidget {
  final double keyboardInset;
  final bool isEditing;
  final bool isSaving;
  final TextEditingController notesController;
  final TextEditingController amountController;
  final TextEditingController dueDateController;
  final TextEditingController billingMonthController;
  final VoidCallback onPickDueDate;
  final VoidCallback onPickBillingMonth;
  final VoidCallback onSave;

  const BillFormSheet({
    super.key,
    required this.keyboardInset,
    required this.isEditing,
    required this.isSaving,
    required this.notesController,
    required this.amountController,
    required this.dueDateController,
    required this.billingMonthController,
    required this.onPickDueDate,
    required this.onPickBillingMonth,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    // Small screens get the compact look, bigger screens keep the roomy one.
    final compact = media.size.height < 700;

    final fieldGap = compact ? 10.0 : 14.0;
    final buttonGap = compact ? 18.0 : 28.0;
    final topPadding = compact ? 26.0 : 36.0;
    final sidePadding = compact ? 28.0 : 32.0;
    final restingBottom = compact ? 22.0 : 32.0;
    final bottomPadding = keyboardInset > 0
        ? 12.0
        : restingBottom + media.padding.bottom;
    final cornerRadius = compact ? 40.0 : 48.0;
    final buttonWidth = compact ? 170.0 : 190.0;
    final buttonHeight = compact ? 44.0 : 52.0;
    final buttonFont = compact ? 14.0 : 16.0;

    final maxHeight = media.size.height - keyboardInset - media.padding.top;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1F8F8C), Color(0xFF3CB8A2)],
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
                controller: notesController,
                hint: 'Notes',
                dense: compact,
                textCapitalization: TextCapitalization.sentences,
              ),
              SizedBox(height: fieldGap),
              AppTextField(
                controller: amountController,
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
                controller: dueDateController,
                hint: 'Due Date',
                dense: compact,
                readOnly: true,
                onTap: onPickDueDate,
                suffixIcon: const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Icon(
                    Icons.calendar_today_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
              ),
              SizedBox(height: fieldGap),
              AppTextField(
                controller: billingMonthController,
                hint: 'Billing Month',
                dense: compact,
                readOnly: true,
                onTap: onPickBillingMonth,
                suffixIcon: const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
              ),
              SizedBox(height: buttonGap),
              SizedBox(
                width: buttonWidth,
                child: ElevatedButton(
                  onPressed: isSaving ? null : onSave,
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(buttonHeight),
                    textStyle: TextStyle(
                      fontSize: buttonFont,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? 'Save Changes' : 'Add New Bill',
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
