import 'package:flutter/foundation.dart';
import '../models/models.dart';

// Probni podaci. Vrijednosti su izmišljene i treba ih zamijeniti stvarnim.
const mjesta = [
  Mjesto('Primjer vidikovca', 'Opis, GPS i fotografije.'),
  Mjesto('Primjer izvora', 'Pitka voda uz stazu.'),
];
const domovi = [Mjesto('Primjer doma', 'Kapacitet 20, kontakt i cijena.')];
const vodici = [Mjesto('Primjer vodiča', 'Verifikovan profil i ocjene.')];
const ture = [
  Tura('Probna tura A', 'Lahka', 6, 300),
  Tura('Probna tura B', 'Srednja', 12, 750),
];

class AppData extends ChangeNotifier {
  final prijave = <Tura>{};
  final zavrsene = <Tura>{};

  void prijavi(Tura t) {
    prijave.add(t);
    notifyListeners();
  }

  void zavrsi(Tura t) {
    zavrsene.add(t);
    notifyListeners();
  }

  double get km => zavrsene.fold(0, (s, t) => s + t.km);
  int get uspon => zavrsene.fold(0, (s, t) => s + t.uspon);
}

final appData = AppData();
