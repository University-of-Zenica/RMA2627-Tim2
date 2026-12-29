import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme.dart';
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
    const ikone = {
      'Kultura': Icons.account_balance_outlined,
      'Planina': Icons.terrain,
      'Jezero': Icons.water,
      'Pećina': Icons.landscape_outlined,
      'Vidikovac': Icons.visibility_outlined,
      'Izvor': Icons.water_drop_outlined,
    };
    return Scaffold(
      appBar: AppBar(title: Text(widget.naslov)),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => MapaScreen(vidljive))),
          icon: const Icon(Icons.map),
          label: const Text('Mapa')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          TextField(
            onChanged: (v) => setState(() => _upit = v.trim().toLowerCase()),
            decoration: const InputDecoration(
                hintText: 'Pretraži mjesta', prefixIcon: Icon(Icons.search)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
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
            Stavka(
              ikone[s.kategorija] ?? Icons.place_outlined,
              s.naziv,
              opis: s.opis,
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
