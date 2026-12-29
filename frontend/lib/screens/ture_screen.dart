import 'package:flutter/material.dart';
import '../data/app_data.dart';
import 'tura_detalji_screen.dart';

class TureScreen extends StatelessWidget {
  const TureScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ture i izazovi')),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) => ListView(
            children: [
              for (final t in ture)
                ListTile(
                  title: Text(t.naziv),
                  subtitle: Text('${t.tezina}, ${t.km} km, ${t.uspon} m uspona'),
                  trailing: Icon(appData.zavrsene.contains(t)
                      ? Icons.military_tech
                      : appData.prijave.contains(t)
                          ? Icons.check_circle
                          : Icons.chevron_right),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TuraDetaljiScreen(t))),
                ),
            ],
          ),
        ),
      );
}
