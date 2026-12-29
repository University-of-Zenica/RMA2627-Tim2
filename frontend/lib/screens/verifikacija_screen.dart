import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Demonstracija toka verifikacije. Bez servera nije prava provjera.
class VerifikacijaScreen extends StatefulWidget {
  const VerifikacijaScreen({super.key});

  @override
  State<VerifikacijaScreen> createState() => _State();
}

class _State extends State<VerifikacijaScreen> {
  final _ime = TextEditingController();
  final _licenca = TextEditingController();
  List<dynamic> _zahtjevi = [];
  var _ucitano = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _zahtjevi = jsonDecode(p.getString('verifikacije') ?? '[]');
        _ucitano = true;
      });
    });
  }

  @override
  void dispose() {
    _ime.dispose();
    _licenca.dispose();
    super.dispose();
  }

  Future<void> _spremi() async {
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setString('verifikacije', jsonEncode(_zahtjevi));
  }

  Future<void> _posalji() async {
    final ime = _ime.text.trim(), licenca = _licenca.text.trim();
    if (ime.isEmpty || licenca.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unesite ime i broj licence.')));
      return;
    }
    _zahtjevi.add({'ime': ime, 'licenca': licenca, 'odobren': false});
    _ime.clear();
    _licenca.clear();
    await _spremi();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Verifikacija vodiča')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
                controller: _ime,
                decoration: const InputDecoration(labelText: 'Ime i prezime')),
            const SizedBox(height: 12),
            TextField(
                controller: _licenca,
                decoration: const InputDecoration(labelText: 'Broj licence')),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: _ucitano ? _posalji : null,
                child: const Text('Pošalji zahtjev')),
            const SizedBox(height: 16),
            for (final z in _zahtjevi)
              ListTile(
                leading: Icon(
                    z['odobren'] ? Icons.verified : Icons.hourglass_empty),
                title: Text(z['ime']),
                subtitle: Text(
                    'Licenca ${z['licenca']}, ${z['odobren'] ? 'odobren (demo)' : 'čeka provjeru'}'),
                trailing: z['odobren']
                    ? null
                    : TextButton(
                        onPressed: () async {
                          z['odobren'] = true;
                          await _spremi();
                        },
                        child: const Text('Odobri (demo)')),
              ),
          ],
        ),
      );
}
