# Planinar.BA

Mobilna aplikacija za planinare, napravljena u Flutteru.
Predmet: Razvoj mobilnih aplikacija.

**Tim:** Edvin Bešlić, Ammar Puščul, Hanan Zahirović

## Funkcije

| Modul | Šta nudi |
|---|---|
| Zanimljiva mjesta | pretraga, filter, mapa, fotografije, recenzije, navigacija |
| Ture i izazovi | katalog staza, GPX rute, prijava, bedževi |
| Domovi i udruženja | kapaciteti, kontakti, cijene, rezervacija, profili društava |
| Vodiči | ocjene i bodovi, organizovane ture, učesnici, demo verifikacija |
| Sigurnost i pomoć | poziv GSS-a, SOS poruka s lokacijom, stanice po blizini, upute |
| Dnevnik i profil | GPS snimanje, rute, osvojeni vrhovi, statistika, bedževi |

## Pokretanje

    cd frontend
    flutter create --project-name planinar_ba .
    flutter pub get
    flutter run -d chrome --web-port=5000

Za telefon umjesto zadnje komande: `flutter run`.

## Struktura

    frontend/   Flutter aplikacija
    database/   SQL šema za Supabase
    backend/    opis backenda
    docs/       dokumentacija

Detalji su u [dokumentaciji](docs/DOKUMENTACIJA.md).
