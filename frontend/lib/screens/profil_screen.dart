import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/app_data.dart';
import '../data/vrhovi.dart';
import '../theme.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _State();
}

class _State extends State<ProfilScreen> {
  final _ime = TextEditingController();

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) _ime.text = p.getString('ime') ?? '';
    });
  }

  @override
  void dispose() {
    _ime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vrhova = appData.bedzevi.length;
    final (nivo, sljedece) = vrhova >= 3 || appData.km >= 200
        ? ('Alpinista', 'Najviši nivo je dostignut.')
        : vrhova >= 1 || appData.km >= 25
            ? ('Planinar', 'Za nivo Alpinista: 3 vrha ili 200 km.')
            : ('Početnik', 'Za nivo Planinar: 1 vrh ili 25 km.');
    return Scaffold(
      appBar: AppBar(title: const Text('Moj profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(child: Markacija(velicina: 72)),
          const SizedBox(height: 12),
          Text(nivo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: bor)),
          Text(sljedece, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextField(
            controller: _ime,
            decoration: const InputDecoration(labelText: 'Ime i prezime'),
            onChanged: (v) async =>
                (await SharedPreferences.getInstance()).setString('ime', v),
          ),
          const SizedBox(height: 16),
          Text(
              '${appData.km.toStringAsFixed(1)} km, ${appData.uspon} m uspona, $vrhova od ${bazaVrhova.length} vrhova',
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final v in bazaVrhova)
              Chip(
                avatar: Icon(
                    appData.bedzevi.contains(v.naziv) ? Icons.military_tech : Icons.lock_outline,
                    color: appData.bedzevi.contains(v.naziv) ? markacija : Colors.grey),
                label: Text(v.naziv),
              ),
          ]),
        ],
      ),
    );
  }
}
