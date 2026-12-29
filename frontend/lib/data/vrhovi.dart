// Izvori: peakvisor.com (Maglić, Bjelašnica, Paljenik), Wikiwand (Smetovi).
class Vrh {
  final String naziv;
  final double lat, lng;
  final int visina;
  const Vrh(this.naziv, this.lat, this.lng, this.visina);
}

const bazaVrhova = [
  Vrh('Smetovi', 44.2447, 17.9658, 1025),
  Vrh('Paljenik (Vlašić)', 44.2925, 17.6366, 1933),
  Vrh('Bjelašnica', 43.7036, 18.2570, 2067),
  Vrh('Maglić', 43.2811, 18.7329, 2386),
];
