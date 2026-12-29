import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'vrhovi.dart';

// Mjesta: koordinate s PeakVisor i Wikipedije (29.12.2026). Ture su ispod.
const mjesta = [
  Mjesto('Tvrđava Vranduk', 'Srednjovjekovna tvrđava iznad rijeke Bosne, nacionalni spomenik.', lat: 44.2915, lng: 17.9039, kategorija: 'Kultura'),
  Mjesto('Lisac', 'Planina kod Zenice. Planinarski dom je na 1012 m.', lat: 44.2608, lng: 17.8533, kategorija: 'Planina'),
  Mjesto('Prokoško jezero', 'Ledničko jezero na planini Vranici.', lat: 43.9573, lng: 17.7547, kategorija: 'Jezero'),
  Mjesto('Bijambare', 'Zaštićeno područje s pećinama između Sarajeva i Olova.', lat: 44.0892, lng: 18.5047, kategorija: 'Pećina'),
  // Izvori: Via Dinarica (Lisac), Wikiwand (Žuta tabija, Vrelo Bosne), Wikipedia (Vrelo Bune).
  Mjesto('Vidikovac Lisac', 'Vidikovac na Liscu. Pogled na Bjelašnicu, Vranicu i Vlašić, a na sjever na Konjuh i Tajan.', lat: 44.267057, lng: 17.851771, kategorija: 'Vidikovac'),
  Mjesto('Žuta tabija', 'Tvrđava iz 18. stoljeća na Jekovcu s pogledom na Sarajevo.', lat: 43.86148, lng: 18.437741, kategorija: 'Vidikovac'),
  Mjesto('Vrelo Bosne', 'Izvor rijeke Bosne pod Igmanom, zaštićeni spomenik prirode.', lat: 43.818867, lng: 18.269447, kategorija: 'Izvor'),
  Mjesto('Vrelo Bune', 'Kraško vrelo u Blagaju kod Mostara, uz tekiju iz 16. stoljeća.', lat: 43.257266, lng: 17.903581, kategorija: 'Izvor'),
];
// Izvor: trail.viadinarica.com (29.12.2026).
const ture = [
  Tura('Vranduk - Pepelari', 'Umjerena', 29.9, 1033, 'Silazak 1433 m. Podaci: Via Dinarica.'),
  Tura('Ovnak - Vranduk', 'Umjerena', 22.8, 696, 'Silazak 1105 m. Podaci: Via Dinarica.'),
  Tura('Jastrebac - Pašinac - Ovnak', 'Umjerena', 16.3, 527, 'Silazak 709 m. Podaci: Via Dinarica.'),
  Tura('Lisac - Vranduk', 'Lahka', 14, 145, 'Silazak 827 m. Podaci: Via Dinarica.'),
  Tura('Vranduk - Gladovići', 'Lahka', 20.6, 1047, 'Silazak 997 m. Podaci: Via Dinarica.'),
  Tura('Gladovići - Pepelari', 'Lahka', 14.3, 692, 'Silazak 650 m. Podaci: Via Dinarica.'),
  Tura('Pepelari - Ponijeri', 'Lahka', 30.1, 1155, 'Silazak 767 m. Podaci: Via Dinarica.'),
  Tura('Gladovići - Nemila', 'Nije navedena', 8.8, 431, 'Silazak 723 m. Podaci: Via Dinarica.'),
];

class AppData extends ChangeNotifier {
  final prijave = <Tura>{};
  final zavrsene = <Tura>{};

  var _snimKm = 0.0;
  var _snimUspon = 0;

  var rute = <String>[];
  var vrhovi = <String>[];
  var bedzevi = <String>[];

  Future<void> osvoji(String vrh) async {
    if (bedzevi.contains(vrh)) return;
    bedzevi = [...bedzevi, vrh];
    await _spremi();
  }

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
    bedzevi = p.getStringList('bedzevi') ?? [];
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
    await p.setStringList('bedzevi', bedzevi);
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

  // Vrhovi iz GPS bedževa i ručno upisani, bez dvostrukog brojanja.
  int get brojVrhova => {
        ...bedzevi,
        for (final s in vrhovi) jsonDecode(s)['naziv'] as String
      }.length;

  /// Svi bedževi: (naziv, kako se osvaja, osvojen).
  List<(String, String, bool)> get kolekcija => [
        for (final v in bazaVrhova)
          (v.naziv, 'Dođite na vrh dok snimate', bedzevi.contains(v.naziv)),
        ('Prvih 10 km', 'Pređite 10 km', km >= 10),
        ('100 km', 'Pređite 100 km', km >= 100),
        ('1000 m uspona', 'Skupite 1000 m uspona', uspon >= 1000),
        ('Prvi vrh', 'Zabilježite jedan vrh', brojVrhova >= 1),
        ('5 vrhova', 'Zabilježite pet vrhova', brojVrhova >= 5),
        for (final t in ture)
          if (zavrsene.contains(t)) (t.naziv, 'Završena tura', true),
      ];

  int get brojBedzeva => kolekcija.where((b) => b.$3).length;

  double get km => zavrsene.fold(_snimKm, (s, t) => s + t.km);
  int get uspon => zavrsene.fold(_snimUspon, (s, t) => s + t.uspon);
}

final appData = AppData();
