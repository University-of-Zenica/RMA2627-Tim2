import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/app_data.dart';
import '../data/vrhovi.dart';
import '../theme.dart';

class SnimanjeScreen extends StatefulWidget {
  const SnimanjeScreen({super.key});

  @override
  State<SnimanjeScreen> createState() => _State();
}

class _State extends State<SnimanjeScreen> {
  final _mapa = MapController();
  final _tacke = <Position>[];
  StreamSubscription<Position>? _sub;
  Timer? _sat;
  final _vrijeme = Stopwatch();
  var _metri = 0.0;
  var _uspon = 0.0;
  double? _visina;
  var _pokrece = false;
  Vrh? _cilj;
  final _novi = <String>[]; // bedževi osvojeni na ovoj ruti

  @override
  void dispose() {
    _sub?.cancel();
    _sat?.cancel();
    _mapa.dispose();
    super.dispose();
  }

  void _javi(String tekst) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(tekst)));

  Future<void> _kreni() async {
    setState(() => _pokrece = true);
    try {
      var d = await Geolocator.checkPermission();
      if (d == LocationPermission.denied) {
        d = await Geolocator.requestPermission();
      }
      final ukljucen = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!ukljucen ||
          d == LocationPermission.denied ||
          d == LocationPermission.deniedForever) {
        _javi('Uključite GPS i dozvolite pristup lokaciji.');
        return;
      }
      _tacke.clear();
      _novi.clear();
      _metri = 0;
      _uspon = 0;
      _visina = null;
      _vrijeme
        ..reset()
        ..start();
      _sat = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
      _sub = Geolocator.getPositionStream(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: 5,
                foregroundNotificationConfig: const ForegroundNotificationConfig(
                    notificationTitle: 'Planinar.BA',
                    notificationText: 'Snimanje ture je u toku',
                    enableWakeLock: true))
            : const LocationSettings(
                accuracy: LocationAccuracy.high, distanceFilter: 5),
      ).listen(_nova, onError: (_) {
        _javi('GPS signal je prekinut.');
      });
    } catch (_) {
      if (mounted) _javi('Lokacija nije dostupna.');
    } finally {
      if (mounted) setState(() => _pokrece = false);
    }
  }

  void _nova(Position p) {
    if (p.accuracy > 30) return; // neprecizna očitanja preskačemo
    if (_tacke.isNotEmpty) {
      final z = _tacke.last;
      _metri += Geolocator.distanceBetween(
          z.latitude, z.longitude, p.latitude, p.longitude);
    }
    // GPS visina šumi, pa brojimo tek promjene od 5 m naviše.
    final v = _visina;
    if (v == null || p.altitude < v - 5) {
      _visina = p.altitude;
    } else if (p.altitude > v + 5) {
      _uspon += p.altitude - v;
      _visina = p.altitude;
    }
    for (final v in bazaVrhova) {
      if (!appData.bedzevi.contains(v.naziv) &&
          Geolocator.distanceBetween(p.latitude, p.longitude, v.lat, v.lng) <= 150) {
        appData.osvoji(v.naziv);
        _novi.add(v.naziv);
        _javi('Stigli ste na vrh: ${v.naziv}');
      }
    }
    setState(() => _tacke.add(p));
    _mapa.move(LatLng(p.latitude, p.longitude), 16);
  }

  Future<void> _zaustavi() async {
    await _sub?.cancel();
    _sat?.cancel();
    _vrijeme.stop();
    if (!mounted) return;
    setState(() => _sub = null);
    if (_novi.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.military_tech, size: 56),
          title: const Text('Novi bedž'),
          content: Text(_novi.join('\n'), textAlign: TextAlign.center),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Super')),
          ],
        ),
      );
      if (!mounted) return;
    }
    if (_tacke.length < 2) {
      _javi('Premalo tačaka, tura nije spremljena.');
      return;
    }
    await appData.dodajSnimak(_metri / 1000, _uspon.round(),
        [for (final p in _tacke) [p.latitude, p.longitude]]);
    if (mounted) _javi('Tura je dodana u dnevnik.');
  }

  Future<void> _kopirajGpx() async {
    final b = StringBuffer(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<gpx version="1.1" creator="Planinar.BA" xmlns="http://www.topografix.com/GPX/1/1">\n'
        '<trk><trkseg>\n');
    for (final p in _tacke) {
      b.writeln('<trkpt lat="${p.latitude}" lon="${p.longitude}">'
          '<ele>${p.altitude.toStringAsFixed(1)}</ele>'
          '<time>${p.timestamp.toUtc().toIso8601String()}</time></trkpt>');
    }
    b.write('</trkseg></trk>\n</gpx>\n');
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (mounted) _javi('GPX je kopiran.');
  }

  Widget _broj(String vrijednost, String opis) => Expanded(
        child: Column(children: [
          Text(vrijednost,
              style: const TextStyle(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          Text(opis, style: const TextStyle(color: Colors.white70)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final snima = _sub != null;
    final t = _vrijeme.elapsed;
    String dva(int n) => n.toString().padLeft(2, '0');
    final linija = [for (final p in _tacke) LatLng(p.latitude, p.longitude)];
    return PopScope(
      canPop: !snima, // prvo zaustaviti snimanje
      child: Scaffold(
        appBar: AppBar(title: const Text('Snimanje ture')),
        body: Column(children: [
          Container(
            color: bor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(children: [
              _broj((_metri / 1000).toStringAsFixed(2), 'km'),
              _broj('${_uspon.round()}', 'm uspona'),
              _broj('${t.inHours}:${dva(t.inMinutes % 60)}:${dva(t.inSeconds % 60)}',
                  'vrijeme'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              DropdownButton<Vrh>(
                value: _cilj,
                hint: const Text('Izaberite ciljni vrh'),
                items: [
                  for (final v in bazaVrhova)
                    DropdownMenuItem(value: v, child: Text(v.naziv)),
                ],
                onChanged: (v) {
                  setState(() => _cilj = v);
                  if (v != null) _mapa.move(LatLng(v.lat, v.lng), 13);
                },
              ),
              const Spacer(),
              if (_cilj != null && _tacke.isNotEmpty)
                Text(
                    'Još ${(Geolocator.distanceBetween(_tacke.last.latitude, _tacke.last.longitude, _cilj!.lat, _cilj!.lng) / 1000).toStringAsFixed(2)} km zračno'),
            ]),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapa,
              options: const MapOptions(
                  initialCenter: LatLng(44.2, 17.9), initialZoom: 11),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'ba.planinar.planinar_ba',
                ),
                if (linija.length > 1)
                  PolylineLayer(polylines: [
                    Polyline(points: linija, strokeWidth: 5, color: markacija),
                  ]),
                if (_cilj != null)
                  MarkerLayer(markers: [
                    Marker(
                        point: LatLng(_cilj!.lat, _cilj!.lng),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.flag, size: 36, color: bor)),
                  ]),
                if (linija.isNotEmpty)
                  MarkerLayer(markers: [
                    Marker(point: linija.last, child: const Markacija()),
                  ]),
                const SimpleAttributionWidget(
                    source: Text('OpenStreetMap contributors')),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Ostavite aplikaciju otvorenu dok snimate.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FilledButton(
                      onPressed: _pokrece ? null : (snima ? _zaustavi : _kreni),
                      child: Text(snima ? 'Zaustavi i spremi' : 'Kreni na rutu')),
                  if (!snima && _tacke.length > 1)
                    TextButton(
                        onPressed: _kopirajGpx, child: const Text('Kopiraj GPX')),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
