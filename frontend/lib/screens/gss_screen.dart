import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class GssScreen extends StatefulWidget {
  const GssScreen({super.key});

  @override
  State<GssScreen> createState() => _State();
}

class _State extends State<GssScreen> {
  static const brojevi = {
    'GSS Zenica (0-24)': '062997522',
    'Civilna zaštita': '121',
    'Policija': '122',
    'Vatrogasci': '123',
    'Hitna pomoć': '124',
  };

  // Izvori: fgss.ba, gsszenica.org, pdklekovaca.org (29.12.2026).
  static const stanice = {
    'Zenica': '062 997 522',
    'Sarajevo': '061 299 443',
    'Mostar': '061 250 394',
    'Banja Luka': '066 345 112',
    'Bihać': '061 144 248',
    'Goražde': '061 572 982',
    'Konjic': '062 205 881',
    'Visoko': '061 593 828',
    'Zavidovići': '061 985 333',
    'Brčko': '061 656 414',
  };

  static const upute = {
    'Prije polaska': 'Provjerite prognozu i javite nekome rutu i vrijeme povratka.',
    'Ako se izgubite': 'Stanite, ostanite smireni i nemojte silaziti nepoznatim terenom.',
    'Nevrijeme': 'Siđite s grebena i vrha, sklonite se dalje od usamljenog drveća.',
    'Povreda': 'Pozovite pomoć, utoplite povrijeđenog i ne ostavljajte ga samog.',
  };

  String? _lokacija;
  var _poruka = 'Lokacija još nije dohvaćena.';

  Future<void> _dohvati() async {
    setState(() => _poruka = 'Dohvaćam lokaciju...');
    try {
      var dozvola = await Geolocator.checkPermission();
      if (dozvola == LocationPermission.denied) {
        dozvola = await Geolocator.requestPermission();
      }
      final p = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lokacija = '${p.latitude},${p.longitude}';
        _poruka = 'Vaša lokacija: $_lokacija';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _poruka =
          'Lokacija nije dostupna. Uključite GPS i dozvolite pristup.');
    }
  }

  Future<void> _posalji() => launchUrl(Uri.parse('sms:?body=' +
      Uri.encodeComponent('SOS! Trebam pomoć. Moja lokacija: '
          'https://maps.google.com/?q=$_lokacija')));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sigurnost i pomoć')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(_poruka),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: _dohvati,
                icon: const Icon(Icons.my_location),
                label: const Text('Dohvati lokaciju')),
            OutlinedButton.icon(
                onPressed: _lokacija == null ? null : _posalji,
                icon: const Icon(Icons.sos),
                label: const Text('Pripremi SOS poruku')),
            OutlinedButton.icon(
                onPressed: () => launchUrl(
                    Uri.https('www.google.com', '/maps/search/',
                        {'api': '1', 'query': 'Gorska služba spašavanja'}),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.local_hospital),
                label: const Text('Najbliže GSS stanice')),
            const SizedBox(height: 16),
            for (final b in brojevi.entries)
              ListTile(
                title: Text(b.key),
                trailing: Text(b.value),
                leading: const Icon(Icons.call),
                onTap: () => launchUrl(Uri(scheme: 'tel', path: b.value)),
              ),
            ExpansionTile(
              leading: const Icon(Icons.home_work),
              title: const Text('GSS stanice u BiH'),
              children: [
                for (final g in stanice.entries)
                  ListTile(
                    title: Text(g.key),
                    subtitle: Text(g.value),
                    trailing: const Icon(Icons.call),
                    onTap: () => launchUrl(Uri(
                        scheme: 'tel', path: g.value.replaceAll(' ', ''))),
                  ),
              ],
            ),
            const ListTile(title: Text('Sigurnosne upute (rade i offline)')),
            for (final u in upute.entries)
              ExpansionTile(
                title: Text(u.key),
                children: [ListTile(title: Text(u.value))],
              ),
          ],
        ),
      );
}
