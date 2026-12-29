import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class Dom {
  final String naziv, telefon, adresa, napomena;
  final String? email, cijena;
  final int kapacitet;
  const Dom(this.naziv, this.telefon, this.adresa, this.napomena,
      this.kapacitet, {this.email, this.cijena});
}

// Izvori: psbih.ba, rekreacija.ba, Via Dinarica (provjereno 29.12.2026).
const domovi = [
  Dom('Planinarski dom Smet', '061824070', 'Smetovi, Zenica',
      'PD Željezara, 964 m. Dostupan vozilom.', 70, email: 'ramo_seper@hotmail.com'),
  Dom('Planinarski dom Lisac', '032407124', 'Planina Lisac, Zenica',
      'PD Tajan, 1012 m. Dolazi se samo pješice, otvoren cijele godine. Domar: 063 426 294.', 68),
  // Izvor: novabila.info, članak od 14.7.2016.
  Dom('Planinarski dom Paklarske stijene', '', 'Galica, Nova Bila',
      'Na planini Galici. Cijena uključuje tuš i kuhinju.', 30,
      cijena: '15 KM, članovi 10 KM, stranci 12 KM (podatak iz 2016)'),
];

class Udruzenje {
  final String naziv, telefon, opis;
  final String? adresa;
  const Udruzenje(this.naziv, this.telefon, this.opis, {this.adresa});
}

// Izvori: prepustise.com, planinarenje.ba, psbih.ba (29.12.2026).
const udruzenja = [
  Udruzenje(
      'PD Tajan Zenica',
      '032407124',
      'Osnovano 1949, najstarije planinarsko društvo u Zenici. Vodi dom na Liscu. '
          'Manifestacije: Planinarska čimburijada, Decembarsko sijelo, Tajanov pohod.',
      adresa: 'Bulevar Kralja Tvrtka I 13, Zenica'),
  Udruzenje('PD Željezara Zenica', '061824070', 'Vodi planinarski dom Smet.',
      adresa: 'Fra Ivana Jukića 1, Zenica'),
  Udruzenje('PD ABC Zenica', '061744696', 'Planinarsko društvo iz Zenice.'),
];

class DomoviScreen extends StatelessWidget {
  const DomoviScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Domovi i udruženja')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final d in domovi)
              Stavka(Icons.cabin_outlined, d.naziv,
                  opis: '${d.kapacitet} ležaja. ${d.adresa}',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => DomDetaljiScreen(d)))),
            const Naslov('Planinarska udruženja'),
            for (final u in udruzenja)
              Kartica(
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(u.naziv),
                  children: [
                    ListTile(title: Text(u.opis)),
                    if (u.adresa != null)
                      ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(u.adresa!)),
                    ListTile(
                        leading: const Icon(Icons.call),
                        title: Text(u.telefon),
                        onTap: () =>
                            launchUrl(Uri(scheme: 'tel', path: u.telefon))),
                  ],
                ),
              ),
          ],
        ),
      );
}

class DomDetaljiScreen extends StatefulWidget {
  final Dom dom;
  const DomDetaljiScreen(this.dom, {super.key});

  @override
  State<DomDetaljiScreen> createState() => _State();
}

class _State extends State<DomDetaljiScreen> {
  String? _rezervacija;

  String get _kljuc => 'rezervacija_${widget.dom.naziv}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _rezervacija = p.getString(_kljuc));
    });
  }

  Future<void> _rezervisi() async {
    final danas = DateTime.now();
    final d = await showDatePicker(
        context: context,
        initialDate: danas,
        firstDate: danas,
        lastDate: danas.add(const Duration(days: 180)));
    if (d == null) return;
    final datum = '${d.day}.${d.month}.${d.year}.';
    final p = await SharedPreferences.getInstance();
    await p.setString(_kljuc, datum);
    if (mounted) setState(() => _rezervacija = datum);
  }

  Future<void> _otkazi() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kljuc);
    if (mounted) setState(() => _rezervacija = null);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dom;
    return Scaffold(
      appBar: AppBar(title: Text(d.naziv)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Kapacitet: ${d.kapacitet}'),
          Text(d.napomena),
          Text('Cijena noćenja: ${d.cijena ?? 'na upit'}'),
          const Text('Cijenu i slobodna mjesta provjerite kod doma.'),
          if (d.telefon.isNotEmpty) Text('Telefon: ${d.telefon}'),
          if (d.telefon.isNotEmpty)
            TextButton.icon(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: d.telefon)),
              icon: const Icon(Icons.call),
              label: const Text('Pozovi dom')),
          TextButton.icon(
              onPressed: () => launchUrl(Uri.https('www.google.com',
                  '/maps/search/', {'api': '1', 'query': '${d.naziv}, ${d.adresa}'})),
              icon: const Icon(Icons.map),
              label: const Text('Prikaži lokaciju')),
          const SizedBox(height: 24),
          if (_rezervacija == null)
            FilledButton(
                onPressed: _rezervisi, child: const Text('Rezerviši'))
          else ...[
            Text('Vaša rezervacija: $_rezervacija'),
            TextButton(
                onPressed: _otkazi, child: const Text('Otkaži rezervaciju')),
            if (d.email != null)
              OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(
                      'mailto:${d.email}?subject=${Uri.encodeComponent('Upit za rezervaciju')}'
                      '&body=${Uri.encodeComponent('Poštovani, želim rezervisati noćenje za $_rezervacija')}')),
                  icon: const Icon(Icons.email),
                  label: const Text('Pošalji upit domu')),
          ],
        ],
      ),
    );
  }
}
