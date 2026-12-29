import 'package:flutter/material.dart';
import '../data/app_data.dart';
import 'dnevnik_screen.dart';
import 'gss_screen.dart';
import 'lista_screen.dart';
import 'ture_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moduli = <(String, IconData, Widget)>[
      ('Zanimljiva mjesta', Icons.place, const ListaScreen('Zanimljiva mjesta', mjesta)),
      ('Domovi i udruženja', Icons.cabin, const ListaScreen('Domovi i udruženja', domovi)),
      ('Sigurnost i pomoć', Icons.sos, const GssScreen()),
      ('Ture i izazovi', Icons.hiking, const TureScreen()),
      ('Vodiči', Icons.badge, const ListaScreen('Vodiči', vodici)),
      ('Moj dnevnik', Icons.book, const DnevnikScreen()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Planinar.BA')),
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
