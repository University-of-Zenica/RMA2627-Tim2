import 'package:flutter/material.dart';
import '../models/models.dart';
import 'mjesto_detalji_screen.dart';
import 'mapa_screen.dart';

class ListaScreen extends StatelessWidget {
  final String naslov;
  final List<Mjesto> stavke;
  const ListaScreen(this.naslov, this.stavke, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(naslov), actions: [
          IconButton(
              tooltip: 'Mapa',
              icon: const Icon(Icons.map),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MapaScreen(stavke)))),
        ]),
        body: ListView(
          children: [
            for (final s in stavke)
              ListTile(
                title: Text(s.naziv),
                subtitle: Text('${s.kategorija}: ${s.opis}'),
                onTap: s.lat == null
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MjestoDetaljiScreen(s))),
              ),
          ],
        ),
      );
}
