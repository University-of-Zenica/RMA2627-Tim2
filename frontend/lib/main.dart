import 'package:flutter/material.dart';
import 'data/app_data.dart';
import 'data/auth.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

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
        theme: tema,
        debugShowCheckedModeBanner: false,
        // Na širokom ekranu (laptop) aplikacija ostaje širine telefona.
        builder: (context, child) => ColoredBox(
          color: rub,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        ),
        home: prijavljen ? const HomeScreen() : const LoginScreen(),
      );
}
