import 'package:material_ui/material_ui.dart';

import 'services/auth_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
// import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/auth_screen.dart';
import 'presentation/screens/bills/home_screen.dart';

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
          return session != null ? const HomeScreen() : const AuthScreen();
        },
      ),
    );
  }
}
