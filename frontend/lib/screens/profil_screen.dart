import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/app_data.dart';
import '../data/auth.dart';
import '../theme.dart';
import 'login_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _State();
}

class _State extends State<ProfilScreen> {
  final _ime = TextEditingController();
  var _email = '';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _ime.text = p.getString('ime') ?? '';
        _email = p.getString('email') ?? '';
      });
    });
  }

  @override
  void dispose() {
    _ime.dispose();
    super.dispose();
  }

  Future<void> _odjava() async {
    await Auth.odjavi();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Widget _bedz(String naziv, String opis, bool osvojen) => Material(
        color: osvojen ? Colors.white : snijeg,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: rub)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Icon(osvojen ? Icons.military_tech : Icons.lock_outline,
                size: 36, color: osvojen ? markacija : Colors.grey),
            const SizedBox(height: 6),
            Text(naziv,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(osvojen ? 'Osvojen' : opis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: magla)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profil'), actions: [
          TextButton(onPressed: _odjava, child: const Text('Odjava')),
        ]),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) {
            final vrhova = appData.bedzevi.length;
            final (nivo, sljedece) = vrhova >= 3 || appData.km >= 200
                ? ('Alpinista', 'Najviši nivo je dostignut.')
                : vrhova >= 1 || appData.km >= 25
                    ? ('Planinar', 'Za nivo Alpinista: 3 GPS vrha ili 200 km.')
                    : ('Početnik', 'Za nivo Planinar: 1 GPS vrh ili 25 km.');
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Center(child: Markacija(velicina: 72)),
                const SizedBox(height: 12),
                Text(nivo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: bor)),
                Text(sljedece, textAlign: TextAlign.center, style: const TextStyle(color: magla)),
                if (_email.isNotEmpty)
                  Text(_email, textAlign: TextAlign.center, style: const TextStyle(color: magla)),
                const SizedBox(height: 16),
                TextField(
                  controller: _ime,
                  decoration: const InputDecoration(labelText: 'Ime i prezime'),
                  onChanged: (v) async =>
                      (await SharedPreferences.getInstance()).setString('ime', v),
                ),
                const SizedBox(height: 12),
                Kartica(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Broj(appData.km.toStringAsFixed(1), 'km'),
                      Broj('${appData.uspon}', 'm uspona'),
                      Broj('${appData.brojVrhova}', 'vrhova'),
                      Broj('${appData.brojBedzeva}', 'bedževa'),
                    ]),
                  ),
                ),
                const Naslov('Moji bedževi'),
                LayoutBuilder(
                  builder: (context, c) => Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final (naziv, opis, osvojen) in appData.kolekcija)
                      SizedBox(width: (c.maxWidth - 10) / 2, child: _bedz(naziv, opis, osvojen)),
                  ]),
                ),
              ],
            );
          },
        ),
      );
}
