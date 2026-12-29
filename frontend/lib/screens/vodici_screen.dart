import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import 'tura_detalji_screen.dart';
import 'objave_screen.dart';
import 'verifikacija_screen.dart';

class Vodic {
  final String ime, opis;
  final Tura tura;
  const Vodic(this.ime, this.opis, this.tura);
}

// Probni podaci, zamijeniti stvarnim.
final vodici = [
  Vodic('Probni vodič A', 'Vodi lakše ture za početnike.', ture[3]),
  Vodic('Probni vodič B', 'Vodi zahtjevnije ture.', ture[1]),
];

class VodiciScreen extends StatelessWidget {
  const VodiciScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Vodiči'), actions: [
          IconButton(
              tooltip: 'Verifikacija vodiča',
              icon: const Icon(Icons.how_to_reg),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const VerifikacijaScreen()))),
          IconButton(
              tooltip: 'Organizovane ture',
              icon: const Icon(Icons.event),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ObjaveScreen()))),
        ]),
        body: ListView(
          children: [
            for (final v in vodici)
              ListTile(
                leading: const Icon(Icons.verified),
                title: Text(v.ime),
                subtitle: Text(v.opis),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => VodicDetaljiScreen(v))),
              ),
          ],
        ),
      );
}

class VodicDetaljiScreen extends StatefulWidget {
  final Vodic vodic;
  const VodicDetaljiScreen(this.vodic, {super.key});

  @override
  State<VodicDetaljiScreen> createState() => _State();
}

class _State extends State<VodicDetaljiScreen> {
  final _unos = TextEditingController();
  var _ocjena = 5;
  var _recenzije = <String>[]; // format: "ocjena|tekst"

  String get _kljuc => 'vodic_${widget.vodic.ime}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _recenzije = p.getStringList(_kljuc) ?? []);
      }
    });
  }

  @override
  void dispose() {
    _unos.dispose();
    super.dispose();
  }

  Future<void> _dodaj() async {
    final tekst = _unos.text.trim();
    if (tekst.isEmpty) return;
    setState(() => _recenzije = [..._recenzije, '$_ocjena|$tekst']);
    _unos.clear();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kljuc, _recenzije);
  }

  String get _prosjek {
    if (_recenzije.isEmpty) return 'još nema ocjena';
    final zbir =
        _recenzije.fold(0, (s, r) => s + int.parse(r.split('|').first));
    return (zbir / _recenzije.length).toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vodic;
    return Scaffold(
      appBar: AppBar(title: Text(v.ime)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(v.opis),
          Text('Prosječna ocjena: $_prosjek'),
          Text('Bodovi: ${_recenzije.fold(0, (s, r) => s + 10 * int.parse(r.split('|').first))}'),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => TuraDetaljiScreen(v.tura))),
              child: Text('Pogledaj turu: ${v.tura.naziv}')),
          const SizedBox(height: 24),
          DropdownButton<int>(
            value: _ocjena,
            onChanged: (o) => setState(() => _ocjena = o!),
            items: [
              for (var i = 1; i <= 5; i++)
                DropdownMenuItem(value: i, child: Text('Ocjena $i')),
            ],
          ),
          TextField(
              controller: _unos,
              decoration: const InputDecoration(labelText: 'Vaša recenzija')),
          TextButton(onPressed: _dodaj, child: const Text('Dodaj recenziju')),
          for (final r in _recenzije)
            ListTile(
              leading: Text('${r.split('|').first}/5'),
              title: Text(r.substring(r.indexOf('|') + 1)),
            ),
        ],
      ),
    );
  }
}
