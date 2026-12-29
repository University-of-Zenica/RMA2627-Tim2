import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../theme.dart';
import 'tura_detalji_screen.dart';

class TureScreen extends StatelessWidget {
  const TureScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ture i izazovi')),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final t in ture)
                Stavka(
                  appData.zavrsene.contains(t)
                      ? Icons.military_tech
                      : appData.prijave.contains(t)
                          ? Icons.check_circle
                          : Icons.hiking,
                  t.naziv,
                  opis: '${t.km} km, ${t.uspon} m uspona. Težina: ${t.tezina.toLowerCase()}',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => TuraDetaljiScreen(t))),
                ),
            ],
          ),
        ),
      );
}
