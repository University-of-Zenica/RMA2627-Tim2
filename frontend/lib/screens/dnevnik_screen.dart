import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/app_data.dart';
import '../data/vrhovi.dart';
import '../theme.dart';

class DnevnikScreen extends StatelessWidget {
  const DnevnikScreen({super.key});

  Future<void> _dodajVrh(BuildContext context) async {
    var naziv = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Osvojen vrh'),
        content: TextField(
            autofocus: true,
            onChanged: (v) => naziv = v.trim(),
            decoration: const InputDecoration(labelText: 'Naziv vrha')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Odustani')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Spremi')),
        ],
      ),
    );
    if (ok != true || naziv.isEmpty || !context.mounted) return;
    final poruka = ScaffoldMessenger.of(context);
    try {
      var d = await Geolocator.checkPermission();
      if (d == LocationPermission.denied) {
        d = await Geolocator.requestPermission();
      }
      final p = await Geolocator.getCurrentPosition();
      final s = DateTime.now();
      await appData.dodajVrh(jsonEncode({
        'naziv': naziv,
        'opis': '${s.day}.${s.month}.${s.year}. na ${p.altitude.round()} m (GPS)',
      }));
    } catch (_) {
      poruka.showSnackBar(const SnackBar(
          content: Text('Vrh nije spremljen. Uključite GPS i dozvolite lokaciju.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Moj dnevnik')),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) => ListView(
            children: [
              ListTile(
                title: Text(
                    '${appData.km.toStringAsFixed(1)} km, ${appData.uspon} m uspona'),
                subtitle: Text(
                    'Bedževa: ${appData.zavrsene.length + appData.bedzevi.length}, vrhova: ${appData.brojVrhova}'),
              ),
              ListTile(
                title: const Text('Napredak do cilja od 100 km'),
                subtitle: LinearProgressIndicator(
                    value: (appData.km / 100).clamp(0, 1).toDouble()),
              ),
              for (final v in bazaVrhova)
                ListTile(
                  leading: Icon(appData.bedzevi.contains(v.naziv)
                      ? Icons.military_tech
                      : Icons.lock_outline),
                  title: Text('${v.naziv}, ${v.visina} m'),
                  subtitle: Text(appData.bedzevi.contains(v.naziv)
                      ? 'Bedž osvojen'
                      : 'Dođite na vrh dok snimate rutu'),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                    onPressed: () => _dodajVrh(context),
                    icon: const Icon(Icons.flag),
                    label: const Text('Osvojio sam vrh')),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(spacing: 8, children: [
                  for (final (naziv, osvojen) in [
                    ('Prvih 10 km', appData.km >= 10),
                    ('100 km', appData.km >= 100),
                    ('1000 m uspona', appData.uspon >= 1000),
                    ('Prvi vrh', appData.brojVrhova >= 1),
                    ('5 vrhova', appData.brojVrhova >= 5),
                  ])
                    Chip(
                      avatar: Icon(osvojen ? Icons.military_tech : Icons.lock_outline),
                      label: Text(naziv),
                    ),
                ]),
              ),
              for (final v in appData.vrhovi.map((s) => jsonDecode(s)))
                ListTile(
                    leading: const Icon(Icons.terrain),
                    title: Text(v['naziv']),
                    subtitle: Text(v['opis'])),
              for (final r in appData.rute.reversed.map((s) => jsonDecode(s)))
                ListTile(
                  leading: const Icon(Icons.route),
                  title: Text('Ruta ${r['datum']}'),
                  subtitle: Text(
                      '${(r['km'] as num).toStringAsFixed(2)} km, ${r['uspon']} m uspona'),
                  trailing: const Icon(Icons.map),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => _RutaScreen([
                                for (final t in r['tacke'])
                                  LatLng((t[0] as num).toDouble(),
                                      (t[1] as num).toDouble())
                              ]))),
                ),
              for (final t in appData.zavrsene)
                ListTile(
                    leading: const Icon(Icons.military_tech),
                    title: Text(t.naziv)),
            ],
          ),
        ),
      );
}

class _RutaScreen extends StatelessWidget {
  final List<LatLng> tacke;
  const _RutaScreen(this.tacke);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Snimljena ruta')),
        body: FlutterMap(
          options: MapOptions(initialCenter: tacke.first, initialZoom: 15),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ba.planinar.planinar_ba',
            ),
            PolylineLayer(polylines: [
              Polyline(points: tacke, strokeWidth: 5, color: markacija),
            ]),
            const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
          ],
        ),
      );
}
