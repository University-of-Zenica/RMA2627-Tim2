import 'package:flutter/material.dart';
import '../data/app_data.dart';

class DnevnikScreen extends StatelessWidget {
  const DnevnikScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Moj dnevnik')),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) => ListView(
            children: [
              ListTile(
                title: Text('${appData.km.toStringAsFixed(1)} km, ${appData.uspon} m uspona'),
                subtitle: Text('Bedževa: ${appData.zavrsene.length}'),
              ),
              ListTile(
                title: const Text('Napredak do cilja od 100 km'),
                subtitle: LinearProgressIndicator(
                    value: (appData.km / 100).clamp(0, 1).toDouble()),
              ),
              for (final t in appData.zavrsene)
                ListTile(
                    leading: const Icon(Icons.military_tech),
                    title: Text(t.naziv)),
            ],
          ),
        ),
      );
}
