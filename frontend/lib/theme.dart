import 'package:flutter/material.dart';

const bor = Color(0xFF0F2A22);
const suma = Color(0xFF1F5C45);
const markacija = Color(0xFFD7362F);
const snijeg = Color(0xFFF2F5F3);

final _oblik = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

final tema = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: suma, primary: suma),
  scaffoldBackgroundColor: snijeg,
  appBarTheme: const AppBarTheme(backgroundColor: bor, foregroundColor: Colors.white),
  listTileTheme: const ListTileThemeData(
    tileColor: Colors.white,
    shape: Border(bottom: BorderSide(color: Color(0xFFDCE5E0))),
    iconColor: suma,
  ),
  filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: _oblik)),
  outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52), shape: _oblik)),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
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
