import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/dodaci.dart';

class MjestoDetaljiScreen extends StatefulWidget {
  final Mjesto mjesto;
  const MjestoDetaljiScreen(this.mjesto, {super.key});

  @override
  State<MjestoDetaljiScreen> createState() => _State();
}

class _State extends State<MjestoDetaljiScreen> {
  final _unos = TextEditingController();
  var _recenzije = <String>[];
  var _ocjena = 5;

  String get _kljuc => 'recenzije_${widget.mjesto.naziv}';

  @override
  void initState() {
    super.initState();
    _ucitaj();
  }

  @override
  void dispose() {
    _unos.dispose();
    super.dispose();
  }

  String get _prosjek {
    final ocjene = [
      for (final r in _recenzije)
        int.tryParse(RegExp(r'^Ocjena (\d)/5').firstMatch(r)?.group(1) ?? '')
    ].whereType<int>().toList();
    if (ocjene.isEmpty) return 'još nema ocjena';
    return (ocjene.reduce((a, b) => a + b) / ocjene.length).toStringAsFixed(1);
  }

  Future<void> _ucitaj() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _recenzije = p.getStringList(_kljuc) ?? []);
  }

  Future<void> _dodaj() async {
    final tekst = _unos.text.trim();
    if (tekst.isEmpty) return;
    setState(() => _recenzije = [..._recenzije, 'Ocjena $_ocjena/5: $tekst']);
    _unos.clear();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kljuc, _recenzije);
  }

  Future<void> _navigiraj() => launchUrl(Uri.https('www.google.com',
      '/maps/dir/', {
        'api': '1',
        'destination': '${widget.mjesto.lat},${widget.mjesto.lng}',
      }));

  @override
  Widget build(BuildContext context) {
    final m = widget.mjesto;
    return Scaffold(
      appBar: AppBar(title: Text(m.naziv)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(m.opis, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 8),
          Text('${m.kategorija}. GPS: ${m.lat}, ${m.lng}',
              style: const TextStyle(color: magla)),
          Text('Prosječna ocjena: $_prosjek', style: const TextStyle(color: magla)),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: _navigiraj,
              icon: const Icon(Icons.navigation),
              label: const Text('Navigiraj')),
          Galerija(m.naziv),
          const Naslov('Vaša recenzija'),
          Zvjezdice(_ocjena, (o) => setState(() => _ocjena = o)),
          TextField(
              controller: _unos,
              decoration: InputDecoration(
                  hintText: 'Kako vam se svidjelo?',
                  suffixIcon: IconButton(
                      tooltip: 'Dodaj recenziju',
                      icon: const Icon(Icons.send),
                      onPressed: _dodaj)),
              onSubmitted: (_) => _dodaj()),
          const SizedBox(height: 12),
          for (final r in _recenzije.reversed)
            Kartica(child: ListTile(title: Text(r))),
        ],
      ),
    );
  }
}
