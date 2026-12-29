import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/auth.dart';
import 'login_screen.dart';
import 'dnevnik_screen.dart';
import 'domovi_screen.dart';
import 'gss_screen.dart';
import 'lista_screen.dart';
import 'ture_screen.dart';
import 'vodici_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moduli = <(String, IconData, Widget)>[
      ('Zanimljiva mjesta', Icons.place, const ListaScreen('Zanimljiva mjesta', mjesta)),
      ('Domovi i udruženja', Icons.cabin, const DomoviScreen()),
      ('Sigurnost i pomoć', Icons.sos, const GssScreen()),
      ('Ture i izazovi', Icons.hiking, const TureScreen()),
      ('Vodiči', Icons.badge, const VodiciScreen()),
      ('Moj dnevnik', Icons.book, const DnevnikScreen()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Planinar.BA'), actions: [
        IconButton(
            tooltip: 'Odjava',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Auth.odjavi();
              if (!context.mounted) return;
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()));
            }),
      ]),
      body: ListView(
        children: [
          for (final (naziv, ikona, ekran) in moduli)
            ListTile(
              leading: Icon(ikona),
              title: Text(naziv),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ekran)),
            ),
        ],
      ),
    );
  }
}
