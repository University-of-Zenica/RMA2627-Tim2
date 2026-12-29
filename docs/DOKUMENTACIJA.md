# Planinar.BA: dokumentacija projekta

## 1. Cilj
Aplikacija na jednom mjestu okuplja informacije i alate za planinare:
mjesta, staze, domove, vodiče, sigurnost i lični dnevnik.

## 2. Tehnologije
| Tehnologija | Namjena |
|---|---|
| Flutter, Dart | korisnički interfejs i logika |
| Supabase | zajednička baza i REST API |
| shared_preferences | lokalno spremanje |
| flutter_map, OpenStreetMap | mape |
| geolocator | lokacija i snimanje rute |
| image_picker | fotografije |
| url_launcher | pozivi, poruke, navigacija |
| http | komunikacija s bazom |
| crypto | hash lozinke |

## 3. Arhitektura
    frontend/lib/
      main.dart    pokretanje aplikacije
      theme.dart   tema i zajedničke komponente
      models/      klase Mjesto i Tura
      data/        podaci, stanje (AppData), prijava (Auth), baza (Baza)
      screens/     ekrani
      widgets/     galerija i GPX ruta

Stanje dnevnika i bedževa drži klasa `AppData` (`ChangeNotifier`),
a ekrani se osvježavaju pomoću `ListenableBuilder`.

## 4. Podaci
**Na serveru (Supabase):**

| Tabela | Sadržaj |
|---|---|
| objave | organizovane ture |
| ucesnici | prijavljeni učesnici, veza na `objave` |
| recenzije | recenzije mjesta |

Pravila pristupa (Row Level Security) dopuštaju čitanje i dodavanje,
a ne dopuštaju izmjenu ni brisanje.

**Na uređaju:** račun, profil, rute, vrhovi, bedževi, rezervacije,
fotografije, GPX rute tura, recenzije vodiča i zahtjevi za verifikaciju.

**U kodu:** mjesta, ture, domovi, udruženja, vrhovi i GSS stanice.

## 5. Korištenje
1. Registrujte se emailom i lozinkom od najmanje 6 znakova.
2. Na početnoj izaberite modul ili **Kreni na rutu**.
3. Tokom snimanja prikazuju se kilometri, uspon i vrijeme.
   Bedž vrha dobija se na udaljenosti do 150 m od vrha.
4. U **Dnevniku** su rute i vrhovi, a na **Profilu** nivo i bedževi.

## 6. Ograničenja
- Prijava je lokalna, jedan račun po uređaju.
- Baza je demonstracijska: svako s javnim ključem može dodavati zapise.
- Rezervacija se sprema na uređaju i ne šalje se domu automatski.
- Verifikacija vodiča je demonstracija, a ponuđeni vodiči su probni.
- Cijena je poznata samo za jedan dom (podatak iz 2016).
- Udaljenost do GSS stanica je zračna, do centra grada.
- GPS visina i uspon su približni.

## 7. Planirani razvoj
- prijava preko Supabasea i sinhronizacija ličnih podataka
- prava verifikacija vodiča
- rezervacije koje dom potvrđuje
- unaprijed pripremljene GPX rute
- offline mape
