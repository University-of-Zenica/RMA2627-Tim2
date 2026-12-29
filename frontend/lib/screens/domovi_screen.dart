import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class Dom {
  final String naziv, kontakt;
  final int kapacitet, cijena;
  final double lat, lng;
  const Dom(this.naziv, this.kontakt, this.kapacitet, this.cijena,
      this.lat, this.lng);
}

// Probni podaci, zamijeniti stvarnim.
const domovi = [
  Dom('Probni dom A', 'kontakt@primjer.ba', 20, 15, 44.2, 17.9),
  Dom('Probni dom B', 'info@primjer.ba', 40, 20, 44.3, 17.8),
];

const udruzenja = {
  'Probno udruženje A': 'Organizuje izlete. kontakt@primjer.ba',
  'Probno udruženje B': 'Održava staze. info@primjer.ba',
};

class DomoviScreen extends StatelessWidget {
  const DomoviScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Domovi i udruženja')),
        body: ListView(
          children: [
            for (final d in domovi)
              ListTile(
                title: Text(d.naziv),
                subtitle: Text('${d.kapacitet} mjesta, ${d.cijena} KM po noći'),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DomDetaljiScreen(d))),
              ),
            const ListTile(title: Text('Planinarska udruženja')),
            for (final u in udruzenja.entries)
              ExpansionTile(
                title: Text(u.key),
                children: [ListTile(title: Text(u.value))],
              ),
          ],
        ),
      );
}

class DomDetaljiScreen extends StatefulWidget {
  final Dom dom;
  const DomDetaljiScreen(this.dom, {super.key});

  @override
  State<DomDetaljiScreen> createState() => _State();
}

class _State extends State<DomDetaljiScreen> {
  String? _rezervacija;

  String get _kljuc => 'rezervacija_${widget.dom.naziv}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _rezervacija = p.getString(_kljuc));
    });
  }

  Future<void> _rezervisi() async {
    final danas = DateTime.now();
    final d = await showDatePicker(
        context: context,
        initialDate: danas,
        firstDate: danas,
        lastDate: danas.add(const Duration(days: 180)));
    if (d == null) return;
    final datum = '${d.day}.${d.month}.${d.year}.';
    final p = await SharedPreferences.getInstance();
    await p.setString(_kljuc, datum);
    if (mounted) setState(() => _rezervacija = datum);
  }

  Future<void> _otkazi() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kljuc);
    if (mounted) setState(() => _rezervacija = null);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dom;
    return Scaffold(
      appBar: AppBar(title: Text(d.naziv)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Kapacitet: ${d.kapacitet}'),
          Text('Cijena: ${d.cijena} KM po noći'),
          Text('Kontakt: ${d.kontakt}'),
          Text('GPS: ${d.lat}, ${d.lng}'),
          TextButton.icon(
              onPressed: () => launchUrl(Uri.https('www.google.com',
                  '/maps/search/', {'api': '1', 'query': '${d.lat},${d.lng}'})),
              icon: const Icon(Icons.map),
              label: const Text('Prikaži lokaciju')),
          const SizedBox(height: 24),
          if (_rezervacija == null)
            FilledButton(
                onPressed: _rezervisi, child: const Text('Rezerviši'))
          else ...[
            Text('Vaša rezervacija: $_rezervacija'),
            TextButton(
                onPressed: _otkazi, child: const Text('Otkaži rezervaciju')),
          ],
        ],
      ),
    );
  }
}
