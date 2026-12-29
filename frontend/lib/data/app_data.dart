import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

// Probni podaci. Vrijednosti su izmišljene i treba ih zamijeniti stvarnim.
const mjesta = [
  Mjesto('Primjer vidikovca', 'Probni opis vidikovca.', lat: 44.2, lng: 17.9, kategorija: 'Vidikovac'),
  Mjesto('Primjer izvora', 'Probni opis izvora.', lat: 44.25, lng: 17.85, kategorija: 'Izvor'),
];
const ture = [
  Tura('Probna tura A', 'Lahka', 6, 300, 'Kratka probna tura za početnike.'),
  Tura('Probna tura B', 'Srednja', 12, 750, 'Duža probna tura s većim usponom.'),
];

class AppData extends ChangeNotifier {
  final prijave = <Tura>{};
  final zavrsene = <Tura>{};

  var _snimKm = 0.0;
  var _snimUspon = 0;

  var rute = <String>[];
  var vrhovi = <String>[];

  Future<void> dodajVrh(String vrh) async {
    vrhovi = [...vrhovi, vrh];
    await _spremi();
  }

  Future<void> dodajSnimak(double km, int uspon, List<List<double>> tacke) async {
    final d = DateTime.now();
    rute = [
      ...rute,
      jsonEncode({'datum': '${d.day}.${d.month}.${d.year}.', 'km': km, 'uspon': uspon, 'tacke': tacke})
    ];
    _snimKm += km;
    _snimUspon += uspon;
    await _spremi();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    Iterable<Tura> nadji(String k) {
      final imena = p.getStringList(k) ?? [];
      return ture.where((t) => imena.contains(t.naziv));
    }

    prijave.addAll(nadji('prijave'));
    zavrsene.addAll(nadji('zavrsene'));
    rute = p.getStringList('rute') ?? [];
    vrhovi = p.getStringList('vrhovi') ?? [];
    _snimKm = p.getDouble('snimKm') ?? 0;
    _snimUspon = p.getInt('snimUspon') ?? 0;
    notifyListeners();
  }

  Future<void> _spremi() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setStringList('prijave', [for (final t in prijave) t.naziv]);
    await p.setStringList('zavrsene', [for (final t in zavrsene) t.naziv]);
    await p.setStringList('rute', rute);
    await p.setStringList('vrhovi', vrhovi);
    await p.setDouble('snimKm', _snimKm);
    await p.setInt('snimUspon', _snimUspon);
  }

  void prijavi(Tura t) {
    prijave.add(t);
    _spremi();
  }

  void odjavi(Tura t) {
    prijave.remove(t);
    _spremi();
  }

  void zavrsi(Tura t) {
    zavrsene.add(t);
    _spremi();
  }

  double get km => zavrsene.fold(_snimKm, (s, t) => s + t.km);
  int get uspon => zavrsene.fold(_snimUspon, (s, t) => s + t.uspon);
}

final appData = AppData();
