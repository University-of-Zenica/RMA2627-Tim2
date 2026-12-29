import 'package:flutter/material.dart';
import 'data/app_data.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appData.load();
  runApp(const PlaninarApp());
}

class PlaninarApp extends StatelessWidget {
  const PlaninarApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Planinar.BA',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5C45)),
        home: const HomeScreen(),
      );
}
