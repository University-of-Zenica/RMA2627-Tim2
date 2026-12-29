import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/dodaci.dart';

class TuraDetaljiScreen extends StatelessWidget {
  final Tura tura;
  const TuraDetaljiScreen(this.tura, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tura.naziv)),
        body: ListenableBuilder(
          listenable: appData,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Kartica(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Broj('${tura.km}', 'km'),
                    Broj('${tura.uspon}', 'm uspona'),
                    Broj(tura.tezina, 'težina'),
                  ]),
                ),
              ),
              Text(tura.opis),
              const Naslov('Ruta'),
              RutaTure(tura.naziv),
              const SizedBox(height: 24),
              if (appData.zavrsene.contains(tura))
                const Text('Tura je završena i bedž je dodan na vaš profil.')
              else if (appData.prijave.contains(tura)) ...[
                FilledButton(
                    onPressed: () => appData.zavrsi(tura),
                    child: const Text('Označi kao završenu')),
                TextButton(
                    onPressed: () => appData.odjavi(tura),
                    child: const Text('Odjavi se')),
              ] else
                FilledButton(
                    onPressed: () => appData.prijavi(tura),
                    child: const Text('Prijavi se')),
            ],
          ),
        ),
      );
}
