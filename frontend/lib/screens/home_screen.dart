import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../theme.dart';
import 'dnevnik_screen.dart';
import 'domovi_screen.dart';
import 'gss_screen.dart';
import 'lista_screen.dart';
import 'profil_screen.dart';
import 'snimanje_screen.dart';
import 'ture_screen.dart';
import 'vodici_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _State();
}

class _State extends State<HomeScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: const [_Pocetna(), DnevnikScreen(), ProfilScreen()][_tab],
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Početna'),
            NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book), label: 'Dnevnik'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      );
}

class _Pocetna extends StatelessWidget {
  const _Pocetna();

  void _otvori(BuildContext context, Widget ekran) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => ekran));

  @override
  Widget build(BuildContext context) {
    final moduli = <(String, String, IconData, Widget)>[
      ('Zanimljiva mjesta', 'Vidikovci, izvori, znamenitosti', Icons.place_outlined, const ListaScreen('Zanimljiva mjesta', mjesta)),
      ('Ture i izazovi', 'Staze, rute i bedževi', Icons.hiking, const TureScreen()),
      ('Domovi i udruženja', 'Smještaj i kontakti', Icons.cabin_outlined, const DomoviScreen()),
      ('Vodiči', 'Profili i organizovane ture', Icons.badge_outlined, const VodiciScreen()),
      ('Sigurnost i pomoć', 'SOS, GSS i upute', Icons.health_and_safety_outlined, const GssScreen()),
    ];
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CustomPaint(
            painter: _Planine(),
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Markacija(velicina: 26),
                      SizedBox(width: 10),
                      Text('Planinar.BA', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    ]),
                    SizedBox(height: 14),
                    Text('Kuda danas?', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: markacija),
                    onPressed: () => _otvori(context, const SnimanjeScreen()),
                    icon: const Icon(Icons.route),
                    label: const Text('Kreni na rutu')),
                const SizedBox(height: 16),
                for (final (naziv, opis, ikona, ekran) in moduli)
                  Stavka(ikona, naziv, opis: opis, onTap: () => _otvori(context, ekran)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Planine extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = bor);
    void greben(List<double> y, Color boja) {
      final p = Path()..moveTo(0, s.height);
      for (var i = 0; i < y.length; i++) {
        p.lineTo(s.width * i / (y.length - 1), s.height - y[i]);
      }
      p
        ..lineTo(s.width, s.height)
        ..close();
      canvas.drawPath(p, Paint()..color = boja);
    }

    greben([30, 70, 45, 95, 55, 80, 40], suma);
    greben([15, 35, 55, 25, 45, 20, 50], const Color(0xFF17463A));
    greben([8, 18, 10, 26, 12, 22, 8], snijeg);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
