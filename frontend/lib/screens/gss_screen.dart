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
    'Civilna zaštita': '121',
    'Policija': '122',
    'Vatrogasci': '123',
    'Hitna pomoć': '124',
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
            const SizedBox(height: 16),
            for (final b in brojevi.entries)
              ListTile(
                title: Text(b.key),
                trailing: Text(b.value),
                leading: const Icon(Icons.call),
                onTap: () => launchUrl(Uri(scheme: 'tel', path: b.value)),
              ),
          ],
        ),
      );
}
