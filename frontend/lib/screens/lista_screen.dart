import 'package:flutter/material.dart';
import '../models/models.dart';

class ListaScreen extends StatelessWidget {
  final String naslov;
  final List<Mjesto> stavke;
  const ListaScreen(this.naslov, this.stavke, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(naslov)),
        body: ListView(
          children: [
            for (final s in stavke)
              ListTile(title: Text(s.naziv), subtitle: Text(s.opis)),
          ],
        ),
      );
}
