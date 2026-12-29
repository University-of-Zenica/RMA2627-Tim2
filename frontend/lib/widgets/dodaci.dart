import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';

/// Do tri fotografije po mjestu, spremljene na uređaju.
class Galerija extends StatefulWidget {
  final String kljuc;
  const Galerija(this.kljuc, {super.key});

  @override
  State<Galerija> createState() => _Galerija();
}

class _Galerija extends State<Galerija> {
  var _slike = <String>[];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _slike = p.getStringList('foto_${widget.kljuc}') ?? []);
    });
  }

  Future<void> _dodaj(ImageSource izvor) async {
    try {
      final f = await ImagePicker()
          .pickImage(source: izvor, maxWidth: 800, imageQuality: 60);
      if (f == null) return;
      final s = base64Encode(await f.readAsBytes());
      if (!mounted) return;
      setState(() => _slike = [..._slike, s]);
      final p = await SharedPreferences.getInstance();
      await p.setStringList('foto_${widget.kljuc}', _slike);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fotografija nije dodana.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final s in _slike)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(base64Decode(s),
                  height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
          ),
        if (_slike.length < 3)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton.icon(
                onPressed: () => _dodaj(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Slikaj')),
            TextButton.icon(
                onPressed: () => _dodaj(ImageSource.gallery),
                icon: const Icon(Icons.photo),
                label: const Text('Iz galerije')),
          ]),
      ]);
}

/// Ruta ture: korisnik kopira sadržaj GPX fajla i zalijepi ga ovdje.
class RutaTure extends StatefulWidget {
  final String naziv;
  const RutaTure(this.naziv, {super.key});

  @override
  State<RutaTure> createState() => _RutaTure();
}

class _RutaTure extends State<RutaTure> {
  var _tacke = <LatLng>[];

  static List<LatLng> _citaj(String gpx) {
    final rezultat = <LatLng>[];
    for (final m in RegExp(r'<(?:trkpt|rtept)\b[^>]*>').allMatches(gpx)) {
      final tag = m.group(0)!;
      double? broj(String ime) => double.tryParse(
          RegExp('\\b$ime=["\']([^"\']+)').firstMatch(tag)?.group(1) ?? '');
      final lat = broj('lat'), lon = broj('lon');
      if (lat != null && lon != null) rezultat.add(LatLng(lat, lon));
    }
    return rezultat;
  }

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final t = _citaj(p.getString('gpx_${widget.naziv}') ?? '');
      if (mounted) setState(() => _tacke = t);
    });
  }

  Future<void> _zalijepi() async {
    final gpx = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    final t = _citaj(gpx);
    if (!mounted) return;
    if (t.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Prvo kopirajte sadržaj GPX fajla.')));
      return;
    }
    setState(() => _tacke = t);
    final p = await SharedPreferences.getInstance();
    await p.setString('gpx_${widget.naziv}', gpx);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        if (_tacke.length > 1)
          SizedBox(
            height: 240,
            child: FlutterMap(
              key: ValueKey(_tacke),
              options: MapOptions(initialCenter: _tacke.first, initialZoom: 13),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'ba.planinar.planinar_ba',
                ),
                PolylineLayer(polylines: [
                  Polyline(points: _tacke, strokeWidth: 5, color: markacija),
                ]),
                const SimpleAttributionWidget(
                    source: Text('OpenStreetMap contributors')),
              ],
            ),
          ),
        TextButton.icon(
            onPressed: _zalijepi,
            icon: const Icon(Icons.content_paste),
            label: const Text('Zalijepi GPX rutu')),
      ]);
}
