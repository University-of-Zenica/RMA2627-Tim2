import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/auth.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'dnevnik_screen.dart';
import 'domovi_screen.dart';
import 'gss_screen.dart';
import 'lista_screen.dart';
import 'profil_screen.dart';
import 'snimanje_screen.dart';
import 'ture_screen.dart';
import 'vodici_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _otvori(BuildContext context, Widget ekran) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => ekran));

  @override
  Widget build(BuildContext context) {
    final moduli = <(String, IconData, Widget)>[
      ('Zanimljiva mjesta', Icons.place, const ListaScreen('Zanimljiva mjesta', mjesta)),
      ('Ture i izazovi', Icons.hiking, const TureScreen()),
      ('Domovi i udruženja', Icons.cabin, const DomoviScreen()),
      ('Vodiči', Icons.badge, const VodiciScreen()),
      ('Moj dnevnik', Icons.book, const DnevnikScreen()),
      ('Sigurnost i pomoć', Icons.sos, const GssScreen()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Planinar.BA'), actions: [
        IconButton(
            tooltip: 'Moj profil',
            icon: const Icon(Icons.person),
            onPressed: () => _otvori(context, const ProfilScreen())),
        IconButton(
            tooltip: 'Odjava',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Auth.odjavi();
              if (!context.mounted) return;
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()));
            }),
      ]),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomPaint(
              painter: _Planine(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 72),
                child: ListenableBuilder(
                  listenable: appData,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Markacija(velicina: 36),
                      const SizedBox(height: 16),
                      const Text('Kuda danas?',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(
                          'Prešli ste ${appData.km.toStringAsFixed(1)} km i ${appData.uspon} m uspona',
                          style: const TextStyle(color: Colors.white70, fontSize: 16)),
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
                  LayoutBuilder(
                    builder: (context, c) => Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final (naziv, ikona, ekran) in moduli)
                          SizedBox(
                            width: (c.maxWidth - 12) / 2,
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _otvori(context, ekran),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(ikona, size: 32, color: suma),
                                      const SizedBox(height: 20),
                                      Text(naziv,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
