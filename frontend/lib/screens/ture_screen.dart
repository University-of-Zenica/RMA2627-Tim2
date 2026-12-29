import 'package:flutter/material.dart';
import '../data/app_data.dart';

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
                  trailing: appData.zavrsene.contains(t)
                      ? const Icon(Icons.military_tech)
                      : appData.prijave.contains(t)
                          ? OutlinedButton(
                              onPressed: () => appData.zavrsi(t),
                              child: const Text('Završi'))
                          : FilledButton(
                              onPressed: () => appData.prijavi(t),
                              child: const Text('Prijavi se')),
                ),
            ],
          ),
        ),
      );
}
