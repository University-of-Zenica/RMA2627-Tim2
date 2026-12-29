# Planinar.BA
Flutter aplikacija za planinare (predmet Razvoj mobilnih aplikacija).
Tim: Edvin Bešlić, Ammar Puščul, Hanan Zahirović.

## Pokretanje
    cd frontend
    flutter create --project-name planinar_ba .
    flutter pub get
    flutter run

Web: `flutter run -d chrome --web-port=5000`

## Funkcije
- Lokalna registracija i prijava
- Mjesta: pretraga, filter po kategoriji, mapa, fotografije, recenzije, navigacija
- Domovi i udruženja: kontakti, kapaciteti, rezervacija, profili društava
- GSS: SOS poruka, dijeljenje lokacije, hitni brojevi, stanice po blizini, sigurnosne upute
- Ture: katalog, GPX ruta (lijepljenjem), prijava, bedževi
- Vodiči: recenzije i bodovi, objava tura i učesnici, demo verifikacija
- Dnevnik i profil: GPS snimanje, rute, osvojeni vrhovi, statistika, bedževi, nivo

## Ograničenja
- Nema servera: podaci se čuvaju samo na uređaju (shared_preferences).
- Rezervacija se ne šalje domu automatski; verifikacija vodiča je demonstracija.
- Vodiči su probni. Cijena je unesena samo za dom Paklarske stijene (podatak iz 2016), za ostale je na upit.
- Udaljenost do GSS stanica je zračna, do centra grada.
- Za lokaciju na Androidu potrebne su dozvole u AndroidManifest.xml.

## Android dozvole
INTERNET, ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, FOREGROUND_SERVICE,
FOREGROUND_SERVICE_LOCATION, WAKE_LOCK

## Struktura
    frontend/lib/data      podaci i stanje
    frontend/lib/models    modeli
    frontend/lib/screens   ekrani
    frontend/lib/widgets   galerija i GPX
    backend, database      plan za server
