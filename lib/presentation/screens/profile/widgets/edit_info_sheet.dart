import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finals_billeave/presentation/widgets/app_bigbutton.dart';
import 'package:finals_billeave/presentation/widgets/app_textfield.dart';
import 'package:finals_billeave/services/auth_service.dart';
import 'package:finals_billeave/services/profile_service.dart';
import 'package:finals_billeave/utils/validators.dart';
import 'package:finals_billeave/theme/app_theme.dart';

class EditInfoSheet extends StatefulWidget {
  const EditInfoSheet({super.key, required this.name, required this.email});

  final String name;
  final String email;

  static Future<String?> show(
    BuildContext context, {
    required String name,
    required String email,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => EditInfoSheet(name: name, email: email),
    );
  }

  @override
  State<EditInfoSheet> createState() => _EditInfoSheetState();
}

class _EditInfoSheetState extends State<EditInfoSheet> {
  late final _nameController = TextEditingController(text: widget.name);
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (name.isEmpty) {
      setState(() => _error = 'Name cannot be empty.');
      return;
    }
    if (password.isNotEmpty) {
      final passwordError = validateStrongPassword(password);
      if (passwordError != null) {
        setState(() => _error = passwordError);
        return;
      }
      if (password != confirm) {
        setState(() => _error = 'Passwords do not match.');
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (name != widget.name) await ProfileService().updateName(name);
      if (password.isNotEmpty) await AuthService().updatePassword(password);
      if (!mounted) return;
      Navigator.pop(context, name);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Info',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.email,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _nameController,
              hint: 'Name',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _passwordController,
              hint: 'New password (optional)',
              obscure: true,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _confirmController,
              hint: 'Re-enter new password',
              obscure: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.overdue, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            AppBigButton(text: 'SAVE', onPressed: _saving ? null : _save),
          ],
        ),
      ),
    );
  }
}
