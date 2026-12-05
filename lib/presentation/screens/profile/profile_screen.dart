import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finals_billeave/presentation/widgets/app_userheader.dart';
import 'package:finals_billeave/presentation/widgets/pill_dropdown.dart';
import 'package:finals_billeave/presentation/widgets/app_bigbutton.dart';

import 'widgets/edit_info_sheet.dart';
import 'widgets/profile_cards.dart';

import 'package:finals_billeave/utils/date_helpers.dart';
import 'package:finals_billeave/utils/alert_snackbars.dart';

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
      showError(context, 'Could not load your totals.');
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
    final newName = await EditInfoSheet.show(
      context,
      name: _name,
      email: _email,
    );
    if (newName != null && mounted) {
      setState(() => _name = newName);
      showSuccess(context, 'Profile updated.');
    }
  }

  // ---- Log out / delete ----
  Future<void> _logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'CANCEL',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'LOG OUT',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _authService.signOut();
    _backToAuthGate();
  }

  Future<void> _verifyPassword(String password) async {
    if (_email.isEmpty) {
      throw const AuthException('Could not find your account email.');
    }
    await Supabase.instance.client.auth.signInWithPassword(
      email: _email,
      password: password,
    );
  }

  Future<void> _deleteAccount() async {
    final passwordController = TextEditingController();
    String? dialogError;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Delete account?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This permanently deletes your account, your bills and your '
                'custom categories. This cannot be undone.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Enter your password to verify',
                  errorText: dialogError,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'CANCEL',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () {
                final pwd = passwordController.text;
                if (pwd.isEmpty) {
                  setDialogState(() => dialogError = 'Password is required.');
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'DELETE',
                style: TextStyle(
                  color: AppColors.overdue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final password = passwordController.text;
    passwordController.dispose();

    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _verifyPassword(password);
      await _authService.deleteAccount();
      _backToAuthGate();
    } on AuthException catch (e) {
      showError(
        context,
        e.message.isNotEmpty ? e.message : 'Incorrect password.',
      );
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      showError(context, 'Could not delete your account. Please try again.');
      if (mounted) setState(() => _busy = false);
    }
  }

  void _backToAuthGate() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _money(double value) => '₱${value.toStringAsFixed(2)}';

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
                  bottomPadding: 24 + _cardOverlap,
                  child: ProfileInfoCard(
                    name: _name,
                    email: _email,
                    onEditInfo: _editInfo,
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: -(_remainingCardHeight - _cardOverlap),
                  child: RemainingDueCard(
                    amount: summary == null ? '...' : _money(total - paid),
                    height: _remainingCardHeight,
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
                        // current year's 12 months; "All" shows grand total (not including next/prev years)
                        options: {
                          for (var m = 1; m <= 12; m++)
                            DateTime(now.year, m, 1): monthNames[m - 1],
                        },
                        onChanged: _changeMonth,
                        fontsize: 12,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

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
}
