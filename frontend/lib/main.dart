import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const PlaninarApp());

class PlaninarApp extends StatelessWidget {
  const PlaninarApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Planinar.BA',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5C45)),
        home: const HomeScreen(),
      );
}
