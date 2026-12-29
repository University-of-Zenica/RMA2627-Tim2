import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

// Probni podaci. Vrijednosti su izmišljene i treba ih zamijeniti stvarnim.
const mjesta = [
  Mjesto('Primjer vidikovca', 'Probni opis vidikovca.', lat: 44.2, lng: 17.9),
  Mjesto('Primjer izvora', 'Probni opis izvora.', lat: 44.25, lng: 17.85),
];
const domovi = [Mjesto('Primjer doma', 'Kapacitet 20, kontakt i cijena.')];
const vodici = [Mjesto('Primjer vodiča', 'Verifikovan profil i ocjene.')];
const ture = [
  Tura('Probna tura A', 'Lahka', 6, 300, 'Kratka probna tura za početnike.'),
  Tura('Probna tura B', 'Srednja', 12, 750, 'Duža probna tura s većim usponom.'),
];

class AppData extends ChangeNotifier {
  final prijave = <Tura>{};
  final zavrsene = <Tura>{};

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    Iterable<Tura> nadji(String k) {
      final imena = p.getStringList(k) ?? [];
      return ture.where((t) => imena.contains(t.naziv));
    }

    prijave.addAll(nadji('prijave'));
    zavrsene.addAll(nadji('zavrsene'));
    notifyListeners();
  }

  Future<void> _spremi() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setStringList('prijave', [for (final t in prijave) t.naziv]);
    await p.setStringList('zavrsene', [for (final t in zavrsene) t.naziv]);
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

  double get km => zavrsene.fold(0, (s, t) => s + t.km);
  int get uspon => zavrsene.fold(0, (s, t) => s + t.uspon);
}

final appData = AppData();
