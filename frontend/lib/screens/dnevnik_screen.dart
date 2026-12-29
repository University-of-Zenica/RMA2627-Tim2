import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/app_data.dart';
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
            padding: const EdgeInsets.all(16),
            children: [
              Kartica(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Broj(appData.km.toStringAsFixed(1), 'km'),
                        Broj('${appData.uspon}', 'm uspona'),
                        Broj('${appData.brojVrhova}', 'vrhova'),
                      ]),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                          value: (appData.km / 100).clamp(0, 1).toDouble()),
                      const SizedBox(height: 6),
                      const Text('Napredak do 100 km',
                          style: TextStyle(fontSize: 13, color: magla)),
                    ],
                  ),
                ),
              ),
              const Naslov('Snimljene rute'),
              if (appData.rute.isEmpty)
                const Stavka(Icons.route, 'Još nema ruta',
                    opis: 'Na početnoj izaberite "Kreni na rutu".'),
              for (final r in appData.rute.reversed.map((s) => jsonDecode(s)))
                Stavka(
                  Icons.route,
                  'Ruta ${r['datum']}',
                  opis: '${(r['km'] as num).toStringAsFixed(2)} km, ${r['uspon']} m uspona',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => _RutaScreen([
                                for (final t in r['tacke'])
                                  LatLng((t[0] as num).toDouble(),
                                      (t[1] as num).toDouble())
                              ]))),
                ),
              const Naslov('Osvojeni vrhovi'),
              for (final v in appData.bedzevi)
                Stavka(Icons.terrain, v, opis: 'Potvrđen GPS-om'),
              for (final v in appData.vrhovi.map((s) => jsonDecode(s)))
                Stavka(Icons.terrain, v['naziv'], opis: v['opis']),
              OutlinedButton.icon(
                  onPressed: () => _dodajVrh(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Dodaj osvojeni vrh')),
              if (appData.zavrsene.isNotEmpty) const Naslov('Završene ture'),
              for (final t in appData.zavrsene)
                Stavka(Icons.check_circle_outline, t.naziv,
                    opis: '${t.km} km, ${t.uspon} m uspona'),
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
