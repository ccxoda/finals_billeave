import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finals_billeave/presentation/widgets/app_textfield.dart';
import 'package:finals_billeave/presentation/widgets/app_userheader.dart';
import 'package:finals_billeave/presentation/widgets/bill_dropdown.dart';
import 'package:finals_billeave/presentation/widgets/app_bigbutton.dart';

import 'package:finals_billeave/services/auth_service.dart';
import 'package:finals_billeave/services/bill_service.dart';
import 'package:finals_billeave/services/profile_service.dart';

import 'package:finals_billeave/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _billService = BillService();
  final _authService = AuthService();

  String _name = '';
  late final String _email;
  DateTime? _month; // the month shown in the totals (null = all time)
  ({double total, double paid})? _summary;
  bool _busy = false; // true while deleting the account

  static const _remainingCardHeight = 95.0;
  static const _cardOverlap = 58.0;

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

  @override
  void initState() {
    super.initState();
    _email = Supabase.instance.client.auth.currentUser?.email ?? '';
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);

    ProfileService().fetchName().then((name) {
      if (mounted) setState(() => _name = name);
    });
    _loadSummary();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ---- Totals ----
  Future<void> _loadSummary() async {
    final requested = _month;
    try {
      final summary = await _billService.fetchSummary(month: requested);
      // ignore the result if the user already picked another month
      if (!mounted || requested != _month) return;
      setState(() => _summary = summary);
    } catch (e) {
      if (!mounted || requested != _month) return;
      _showError('Could not load your totals.');
    }
  }

  void _changeMonth(DateTime? month) {
    setState(() {
      _month = month;
      _summary = null;
    });
    _loadSummary();
  }

  // ---- Edit info ----
  Future<void> _editInfo() async {
    final newName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _EditInfoSheet(name: _name, email: _email),
    );
    if (newName != null && mounted) setState(() => _name = newName);
  }

  // ---- Log out / delete ----
  Future<void> _logOut() async {
    await _authService.signOut();
    _backToAuthGate();
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This permanently deletes your account, your bills and your '
          'custom categories. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.overdue),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _authService.deleteAccount();
      _backToAuthGate();
    } catch (e) {
      _showError('Could not delete your account. Please try again.');
      if (mounted) setState(() => _busy = false);
    }
  }

  void _backToAuthGate() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _money(double value) => '₱${value.toStringAsFixed(2)}';

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final total = summary?.total ?? 0;
    final paid = summary?.paid ?? 0;
    final progress = total > 0 ? (paid / total).clamp(0.0, 1.0) : 0.0;
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AppUserHeader(
                  subtitle: 'Account',
                  title: _name,
                  // the gradient continues below the info card, behind the top part of the Remaining Due card
                  bottomPadding: 24 + _cardOverlap,
                  child: _buildInfoCard(),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: -(_remainingCardHeight - _cardOverlap),
                  child: _buildRemainingCard(
                    summary == null ? '...' : _money(total - paid),
                  ),
                ),
              ],
            ),

            // room for the part of the card that hangs below the header
            SizedBox(height: _remainingCardHeight - _cardOverlap + 24),

            // progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFC9C9C9),
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        summary == null
                            ? 'Paid ...'
                            : 'Paid ${_money(paid)} of ${_money(total)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                      PillDropdown<DateTime>(
                        label: 'Month',
                        width: 120,
                        value: _month,
                        // this year's 12 months; "All" shows every month
                        options: {
                          for (var m = 1; m <= 12; m++)
                            DateTime(now.year, m, 1): _monthNames[m - 1],
                        },
                        onChanged: _changeMonth,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),

            // logout + delete buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppBigButton(
                    text: 'LOG OUT',
                    onPressed: _busy ? null : _logOut,
                  ),
                  const SizedBox(height: 12),
                  AppBigButton(
                    text: 'DELETE ACCOUNT',
                    onPressed: _busy ? null : _deleteAccount,
                    backgroundColor: AppColors.overdue,
                  ),
                ],
              ),
            ),
            SizedBox(height: 32 + MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  // ButtonStyle _bigButtonStyle(Color color) {
  //   return ElevatedButton.styleFrom(
  //     backgroundColor: color,
  //     foregroundColor: Colors.white,
  //     minimumSize: const Size.fromHeight(46),
  //     textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  //   );
  // }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _infoRow('Name', _name),
          _infoRow('Email Address', _email),
          _infoRow('Password', '••••••••'),
          const SizedBox(height: 4),
          Material(
            color: const Color(0xFFEFF0F3),
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: _editInfo,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 26, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_square, size: 14),
                    SizedBox(width: 8),
                    Text('Edit Info', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemainingCard(String amount) {
    return Container(
      height: _remainingCardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Text(
            'Remaining Due:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F4C4C),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for changing the name and/or password.
/// Email is shown but not editable here: changing it in Supabase sends
/// confirmation links, which is a bigger flow than this page needs.
class _EditInfoSheet extends StatefulWidget {
  const _EditInfoSheet({required this.name, required this.email});

  final String name;
  final String email;

  @override
  State<_EditInfoSheet> createState() => _EditInfoSheetState();
}

class _EditInfoSheetState extends State<_EditInfoSheet> {
  late final _nameController = TextEditingController(text: widget.name);
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;
  String? _error; // shown inside the sheet (a snackbar would hide behind it)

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
      if (password.length < 6) {
        setState(() => _error = 'Password must be at least 6 characters.');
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
      Navigator.pop(context, name); // the Account page shows the new name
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
    // lift the sheet above the keyboard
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
              style: const TextStyle(fontSize: 12),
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
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }
}
