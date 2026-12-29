class Mjesto {
  final String naziv, opis, kategorija;
  final double? lat, lng;
  const Mjesto(this.naziv, this.opis, {this.lat, this.lng, this.kategorija = 'Ostalo'});
}

class Tura {
  final String naziv, tezina, opis;
  final double km;
  final int uspon;
  const Tura(this.naziv, this.tezina, this.km, this.uspon, this.opis);
}
