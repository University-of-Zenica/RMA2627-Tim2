import 'package:flutter/material.dart';

class GssScreen extends StatelessWidget {
  const GssScreen({super.key});

  static const brojevi = {
    'Civilna zaštita': '121',
    'Policija': '122',
    'Vatrogasci': '123',
    'Hitna pomoć': '124',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sigurnost i pomoć')),
        body: ListView(
          children: [
            const ListTile(
                title: Text('SOS poziv i slanje lokacije još nisu aktivni.'),
                subtitle: Text('U hitnom slučaju pozovite broj telefonom.')),
            for (final b in brojevi.entries)
              ListTile(title: Text(b.key), trailing: Text(b.value)),
          ],
        ),
      );
}
