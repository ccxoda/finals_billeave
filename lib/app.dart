import 'package:finals_billeave/presentation/screens/main_shell.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'services/auth_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'presentation/screens/auth/auth_screen.dart';

class BilleaveApp extends StatelessWidget {
  const BilleaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      title: 'Billeave App',
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<AuthState>(
        stream: AuthService().authChanges,
        builder: (context, snapshot) {
          final session = Supabase.instance.client.auth.currentSession;
          return session != null ? const MainShell() : const AuthScreen();
        },
      ),
    );
  }
}
