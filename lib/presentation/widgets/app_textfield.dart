import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.suffixIcon,
    this.suffixIconConstraints,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.dense = false,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Widget? suffixIcon;
  final BoxConstraints? suffixIconConstraints;
  final int maxLines;

  /// For fields filled by a picker (dates): no typing, just a tap.
  final bool readOnly;
  final VoidCallback? onTap;

  /// Limits what can be typed, e.g. digits only for an amount.
  final List<TextInputFormatter>? inputFormatters;

  final bool dense;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      inputFormatters: inputFormatters,
      style: dense ? const TextStyle(fontSize: 14) : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: dense ? const TextStyle(fontSize: 14) : null,
        suffixIcon: suffixIcon,
        suffixIconConstraints: suffixIconConstraints,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: dense ? 10 : 14,
        ),
        isDense: dense,
        // contentPadding: dense
        //     ? const EdgeInsets.symmetric(horizontal: 18, vertical: 11)
        //     : null,
      ),
    );
  }
}
