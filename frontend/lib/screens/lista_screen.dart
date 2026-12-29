import 'package:flutter/material.dart';
import '../models/models.dart';
import 'mjesto_detalji_screen.dart';
import 'mapa_screen.dart';

class ListaScreen extends StatefulWidget {
  final String naslov;
  final List<Mjesto> stavke;
  const ListaScreen(this.naslov, this.stavke, {super.key});

  @override
  State<ListaScreen> createState() => _State();
}

class _State extends State<ListaScreen> {
  var _upit = '';
  String? _kategorija;

  @override
  Widget build(BuildContext context) {
    final kategorije = {for (final s in widget.stavke) s.kategorija};
    final vidljive = widget.stavke
        .where((s) =>
            (_kategorija == null || s.kategorija == _kategorija) &&
            '${s.naziv} ${s.opis}'.toLowerCase().contains(_upit))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.naslov), actions: [
        IconButton(
            tooltip: 'Mapa',
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MapaScreen(vidljive)))),
      ]),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => _upit = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                  labelText: 'Pretraži mjesta', prefixIcon: Icon(Icons.search)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(spacing: 8, children: [
              for (final k in kategorije)
                FilterChip(
                  label: Text(k),
                  selected: _kategorija == k,
                  onSelected: (da) => setState(() => _kategorija = da ? k : null),
                ),
            ]),
          ),
          if (vidljive.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Nema rezultata. Promijenite pretragu ili filter.')),
          for (final s in vidljive)
            ListTile(
              title: Text(s.naziv),
              subtitle: Text('${s.kategorija}: ${s.opis}'),
              onTap: s.lat == null
                  ? null
                  : () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => MjestoDetaljiScreen(s))),
            ),
        ],
      ),
    );
  }
}
