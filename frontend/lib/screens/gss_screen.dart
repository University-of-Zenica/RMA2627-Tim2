import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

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

  Future<void> _posalji() async {
    if (_lokacija == null) await _dohvati();
    if (_lokacija == null) return;
    final tekst = 'SOS! Trebam pomoć. Moja lokacija: https://maps.google.com/?q=$_lokacija';
    await launchUrl(Uri.parse('sms:?body=${Uri.encodeComponent(tekst)}'));
  }

  void _zovi(String broj) =>
      launchUrl(Uri(scheme: 'tel', path: broj.replaceAll(' ', '')));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sigurnost i pomoć')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: markacija,
                    minimumSize: const Size.fromHeight(72)),
                onPressed: () => _zovi('062997522'),
                icon: const Icon(Icons.sos, size: 32),
                label: const Text('Pozovi GSS Zenica')),
            const SizedBox(height: 10),
            OutlinedButton.icon(
                onPressed: _posalji,
                icon: const Icon(Icons.sms_outlined),
                label: const Text('Pošalji moju lokaciju porukom')),
            const SizedBox(height: 8),
            Text(_poruka, textAlign: TextAlign.center, style: const TextStyle(color: magla)),
            const Naslov('Hitni brojevi'),
            for (final b in brojevi.entries)
              Stavka(Icons.call, b.key,
                  onTap: () => _zovi(b.value), kraj: Text(b.value)),
            const Naslov('GSS stanice u BiH'),
            Kartica(
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Icon(Icons.home_work_outlined),
                title: Text(_pozicija == null
                    ? 'Spisak stanica'
                    : 'Najbliža: ${_poBlizini.first.key}'),
                children: [
                  if (_pozicija == null)
                    TextButton.icon(
                        onPressed: _dohvati,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Poredaj po blizini')),
                  for (final g in _poBlizini)
                    ListTile(
                      title: Text(g.key),
                      subtitle: Text(_pozicija == null
                          ? g.value
                          : '${g.value}, oko ${_udaljenost(g.key).round()} km zračno'),
                      trailing: const Icon(Icons.call),
                      onTap: () => _zovi(g.value),
                    ),
                ],
              ),
            ),
            const Naslov('Sigurnosne upute (rade i offline)'),
            for (final u in upute.entries)
              Kartica(
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(u.key),
                  children: [ListTile(title: Text(u.value))],
                ),
              ),
          ],
        ),
      );
}
