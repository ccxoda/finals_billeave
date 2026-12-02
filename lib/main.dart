import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY']!,
  );
  runApp(const BilleaveApp());
}

// class BilleaveApp extends StatelessWidget {
//   const BilleaveApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       theme: AppTheme.light,
//       title: 'Billeave App',
//       home: StreamBuilder<AuthState>(
//   stream: AuthService().authChanges,
//   builder: (context, snapshot) {
//     final session = Supabase.instance.client.auth.currentSession;
//     return session != null ? const HomePage() : const LoginScreen();
//   },
// ),
//     );
//   }
// }

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Text('Billeave App Test'),
//     );
//   }
// }