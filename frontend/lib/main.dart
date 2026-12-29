import 'package:flutter/material.dart';
import 'data/app_data.dart';
import 'data/auth.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appData.load();
  runApp(PlaninarApp(prijavljen: await Auth.prijavljen()));
}

class PlaninarApp extends StatelessWidget {
  final bool prijavljen;
  const PlaninarApp({super.key, this.prijavljen = false});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Planinar.BA',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5C45)),
        home: prijavljen ? const HomeScreen() : const LoginScreen(),
      );
}
