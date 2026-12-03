import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finals_billeave/services/auth_service.dart';

import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/presentation/widgets/app_textfield.dart';

enum AuthMode { landing, login, signup }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.landing;
  bool _loading = false;

  // text controllers for the input fields
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _setMode(AuthMode mode) {
    FocusScope.of(context).unfocus();
    _passwordController.clear();
    _confirmController.clear();
    setState(() => _mode = mode);
  }

  // Drag-handle gesture: swipe up opens login, swipe down returns to landing.
  double _dragDistance = 0;

  void _onHandleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final draggedUp = _dragDistance < -30 || velocity < -300;
    final draggedDown = _dragDistance > 30 || velocity > 300;
    _dragDistance = 0;

    if (draggedUp && _mode == AuthMode.landing) {
      _setMode(AuthMode.login);
    } else if (draggedDown && _mode != AuthMode.landing) {
      _setMode(AuthMode.landing);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_mode == AuthMode.landing) {
      _setMode(AuthMode.login);
      return;
    }

    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (_mode == AuthMode.login) {
      if (email.isEmpty || password.isEmpty) {
        _showError('Please enter your email and password.');
        return;
      }
    } else {
      if (email.isEmpty ||
          name.isEmpty ||
          password.isEmpty ||
          confirm.isEmpty) {
        _showError('Please fill in all fields.');
        return;
      }
      if (password.length < 6) {
        _showError('Password must be at least 6 characters.');
        return;
      }
      if (password != confirm) {
        _showError('Passwords do not match.');
        return;
      }
    }

    setState(() => _loading = true);
    try {
      if (_mode == AuthMode.login) {
        await AuthService().signIn(email: email, password: password);
      } else {
        await AuthService().signUp(
          name: name,
          email: email,
          password: password,
        );
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
            ),
          ),
          _buildTopArea(),
          Align(alignment: Alignment.bottomCenter, child: _buildSheet()),
        ],
      ),
    );
  }

  Widget _buildTopArea() {
    final isLanding = _mode == AuthMode.landing;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 56),
        child: Column(
          children: [
            // app title stays on top
            const Center(
              child: Text(
                'Billeave',
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),

            // animated opacity for the tagline and logo, which fade out when the sheet is open
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: isLanding ? 1 : 0,
              child: Column(
                children: const [
                  SizedBox(height: 8),
                  Text(
                    'If you billeave, you can say goodbye to late fees.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 64),
                  Icon(
                    Icons.mail_outline,
                    size: 160,
                    color: Colors.white,
                  ), // placeholder logo
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheet() {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        // AnimatedSize smoothly grows/shrinks the sheet between states.
        child: AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
            child: SafeArea(top: false, child: _buildSheetContent()),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetContent() {
    final isLanding = _mode == AuthMode.landing;
    final isLogin = _mode == AuthMode.login;
    final isSignup = _mode == AuthMode.signup;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Drag handle: the padding makes the touch area bigger than the pill.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) => _dragDistance = 0,
          onVerticalDragUpdate: (d) => _dragDistance += d.delta.dy,
          onVerticalDragEnd: _onHandleDragEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (!isLanding)
          Text(
            isLogin ? 'Welcome Back!' : 'Create an Account',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        if (!isLanding) const SizedBox(height: 24),

        // text input fields
        if (!isLanding) ...[
          AppTextField(
            controller: _emailController,
            hint: 'Email Address',
            keyboardType: TextInputType.emailAddress,
          ),
          if (isSignup) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: _nameController,
              hint: 'Name',
              textCapitalization: TextCapitalization.words,
            ),
          ],
          const SizedBox(height: 14),
          AppTextField(
            controller: _passwordController,
            hint: 'Password',
            obscure: true,
          ),
          if (isSignup) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: _confirmController,
              hint: 'Re-enter Password',
              obscure: true,
            ),
          ],
          const SizedBox(height: 24),
        ],

        ElevatedButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isSignup ? 'SIGN UP' : 'LOG IN'),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isSignup ? 'Already have an account?' : "Don't have an account?",
              style: const TextStyle(fontSize: 12),
            ),
            TextButton(
              onPressed: () =>
                  _setMode(isSignup ? AuthMode.login : AuthMode.signup),
              child: Text(
                isSignup ? 'Log In' : 'Sign Up',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
