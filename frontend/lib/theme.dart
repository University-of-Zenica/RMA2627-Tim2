import 'package:flutter/material.dart';

const bor = Color(0xFF0F2A22);
const suma = Color(0xFF1F5C45);
const markacija = Color(0xFFD7362F);
const snijeg = Color(0xFFF4F6F5);
const magla = Color(0xFF5F6F69);
const rub = Color(0xFFE0E7E3);

final _oblik = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

final tema = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: suma, primary: suma, surface: Colors.white),
  scaffoldBackgroundColor: snijeg,
  appBarTheme: const AppBarTheme(
      backgroundColor: snijeg,
      foregroundColor: bor,
      elevation: 0,
      scrolledUnderElevation: 0),
  listTileTheme: const ListTileThemeData(iconColor: suma),
  filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: _oblik)),
  outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52), shape: _oblik)),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: rub)),
  ),
);

/// Planinarska markacija: bijeli krug u crvenom prstenu.
class Markacija extends StatelessWidget {
  final double velicina;
  const Markacija({super.key, this.velicina = 28});

  @override
  Widget build(BuildContext context) => Container(
        width: velicina,
        height: velicina,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: markacija, width: velicina * 0.25),
        ),
      );
}

/// Bijela kartica s tankim rubom, ista na svim ekranima.
class Kartica extends StatelessWidget {
  final Widget child;
  const Kartica({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: rub)),
          child: child,
        ),
      );
}

class Naslov extends StatelessWidget {
  final String tekst;
  const Naslov(this.tekst, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
        child: Text(tekst,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w700, color: bor)),
      );
}

/// Jedan red liste u kartici.
class Stavka extends StatelessWidget {
  final IconData ikona;
  final String naslov;
  final String? opis;
  final VoidCallback? onTap;
  final Widget? kraj;
  const Stavka(this.ikona, this.naslov,
      {super.key, this.opis, this.onTap, this.kraj});

  @override
  Widget build(BuildContext context) => Kartica(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(ikona),
          title: Text(naslov, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: opis == null
              ? null
              : Text(opis!, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: kraj ?? (onTap == null ? null : const Icon(Icons.chevron_right)),
          onTap: onTap,
        ),
      );
}

/// Velika brojka s opisom, za statistiku.
class Broj extends StatelessWidget {
  final String vrijednost, opis;
  const Broj(this.vrijednost, this.opis, {super.key});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          FittedBox(
            child: Text(vrijednost,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: bor)),
          ),
          Text(opis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: magla)),
        ]),
      );
}

/// Ocjena od 1 do 5 jednim dodirom.
class Zvjezdice extends StatelessWidget {
  final int ocjena;
  final ValueChanged<int> onChanged;
  const Zvjezdice(this.ocjena, this.onChanged, {super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: 'Ocjena $i',
            onPressed: () => onChanged(i),
            icon: Icon(i <= ocjena ? Icons.star : Icons.star_border,
                color: const Color(0xFFE0A100), size: 30),
          ),
      ]);
}
