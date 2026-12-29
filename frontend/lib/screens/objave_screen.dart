import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/baza.dart';

class ObjaveScreen extends StatefulWidget {
  const ObjaveScreen({super.key});

  @override
  State<ObjaveScreen> createState() => _State();
}

class _State extends State<ObjaveScreen> {
  List<dynamic> _ture = [];
  var _ucitano = false;

  @override
  void initState() {
    super.initState();
    _ucitaj();
  }

  void _greska() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Baza nije dostupna. Provjerite internet.')));
    }
  }

  Future<void> _ucitaj() async {
    var lista = <dynamic>[];
    try {
      if (Baza.ukljucena) {
        final redovi = await Baza.citaj('objave',
            {'select': 'id,naziv,datum,ucesnici(ime)', 'order': 'id'});
        lista = [
          for (final t in redovi)
            {...t, 'ucesnici': [for (final u in t['ucesnici']) u['ime']]}
        ];
      } else {
        final p = await SharedPreferences.getInstance();
        lista = jsonDecode(p.getString('objave') ?? '[]');
      }
    } catch (_) {
      _greska();
    }
    if (!mounted) return;
    setState(() {
      _ture = lista;
      _ucitano = true;
    });
  }

  Future<void> _spremi() async {
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setString('objave', jsonEncode(_ture));
  }

  Future<String?> _pitaj(String naslov, String oznaka) async {
    var unos = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(naslov),
        content: TextField(
            autofocus: true,
            onChanged: (v) => unos = v.trim(),
            decoration: InputDecoration(labelText: oznaka)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Odustani')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Spremi')),
        ],
      ),
    );
    return ok == true && unos.isNotEmpty && mounted ? unos : null;
  }

  Future<void> _objavi() async {
    final naziv = await _pitaj('Nova tura', 'Naziv ture i vodič');
    if (naziv == null) return;
    final d = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d == null) return;
    final datum = '${d.day}.${d.month}.${d.year}.';
    if (Baza.ukljucena) {
      try {
        await Baza.dodaj('objave', {'naziv': naziv, 'datum': datum});
        await _ucitaj();
      } catch (_) {
        _greska();
      }
    } else {
      _ture.add({'naziv': naziv, 'datum': datum, 'ucesnici': []});
      await _spremi();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Organizovane ture')),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: _ucitano ? _objavi : null,
            icon: const Icon(Icons.add),
            label: const Text('Objavi turu')),
        body: _ture.isEmpty
            ? const Center(child: Text('Još nema objavljenih tura. Objavite prvu.'))
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final t in _ture)
                    ExpansionTile(
                      title: Text(t['naziv']),
                      subtitle: Text(
                          '${t['datum']} Učesnika: ${(t['ucesnici'] as List).length}'),
                      children: [
                        for (final u in t['ucesnici'])
                          ListTile(leading: const Icon(Icons.person), title: Text(u)),
                        TextButton(
                            onPressed: () async {
                              final ime = await _pitaj('Prijava na turu', 'Ime i prezime');
                              if (ime == null) return;
                              if (Baza.ukljucena) {
                                try {
                                  await Baza.dodaj('ucesnici',
                                      {'objava_id': t['id'], 'ime': ime});
                                  await _ucitaj();
                                } catch (_) {
                                  _greska();
                                }
                              } else {
                                (t['ucesnici'] as List).add(ime);
                                await _spremi();
                              }
                            },
                            child: const Text('Prijavi učesnika')),
                      ],
                    ),
                ],
              ),
      );
}
