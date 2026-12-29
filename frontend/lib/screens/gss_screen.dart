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

  // Približni centri gradova, za procjenu koja je stanica najbliža.
  static const gradovi = {
    'Zenica': (44.2017, 17.9078),
    'Sarajevo': (43.8563, 18.4131),
    'Mostar': (43.3438, 17.8078),
    'Banja Luka': (44.7722, 17.1910),
    'Bihać': (44.8169, 15.8708),
    'Goražde': (43.6667, 18.9756),
    'Konjic': (43.6519, 17.9608),
    'Visoko': (43.9889, 18.1781),
    'Zavidovići': (44.4458, 18.1497),
    'Brčko': (44.8727, 18.8108),
  };

  double _udaljenost(String grad) {
    final g = gradovi[grad]!;
    return Geolocator.distanceBetween(
            _pozicija!.latitude, _pozicija!.longitude, g.$1, g.$2) /
        1000;
  }

  List<MapEntry<String, String>> get _poBlizini {
    final lista = stanice.entries.toList();
    if (_pozicija != null) {
      lista.sort((a, b) => _udaljenost(a.key).compareTo(_udaljenost(b.key)));
    }
    return lista;
  }

  static const upute = {
    'Prije polaska': 'Provjerite prognozu i javite nekome rutu i vrijeme povratka.',
    'Ako se izgubite': 'Stanite, ostanite smireni i nemojte silaziti nepoznatim terenom.',
    'Nevrijeme': 'Siđite s grebena i vrha, sklonite se dalje od usamljenog drveća.',
    'Povreda': 'Pozovite pomoć, utoplite povrijeđenog i ne ostavljajte ga samog.',
  };

  String? _lokacija;
  Position? _pozicija;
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
        _pozicija = p;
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
                onPressed: _dohvati,
                icon: const Icon(Icons.local_hospital),
                label: const Text('Najbliže GSS stanice')),
            if (_pozicija != null)
              Text(
                  'Najbliža: GSS ${_poBlizini.first.key}, oko ${_udaljenost(_poBlizini.first.key).round()} km zračno. Spisak je poredan po blizini.'),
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
                for (final g in _poBlizini)
                  ListTile(
                    title: Text(g.key),
                    subtitle: Text(_pozicija == null
                        ? g.value
                        : '${g.value}, oko ${_udaljenost(g.key).round()} km'),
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
