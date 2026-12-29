import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/models.dart';
import 'mjesto_detalji_screen.dart';

class MapaScreen extends StatelessWidget {
  final List<Mjesto> mjesta;
  const MapaScreen(this.mjesta, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mapa mjesta')),
        body: FlutterMap(
          options: const MapOptions(
              initialCenter: LatLng(44.2, 17.9), initialZoom: 9),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ba.planinar.planinar_ba',
            ),
            MarkerLayer(markers: [
              for (final m in mjesta)
                if (m.lat != null && m.lng != null)
                  Marker(
                    point: LatLng(m.lat!, m.lng!),
                    width: 48,
                    height: 48,
                    child: IconButton(
                      tooltip: m.naziv,
                      icon: const Icon(Icons.place, size: 32, color: Colors.red),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => MjestoDetaljiScreen(m))),
                    ),
                  ),
            ]),
            const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors')),
          ],
        ),
      );
}
