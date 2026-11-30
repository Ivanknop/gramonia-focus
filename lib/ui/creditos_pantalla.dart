import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../data/version.dart';
import 'widgets.dart';

/// Quiénes hicieron el juego.
class CreditosPantalla extends StatelessWidget {
  const CreditosPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const TituloBarra(Textos.creditosTitulo)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            Textos.appTitulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineMedium,
          ),
          Text(
            Textos.versionLabel(appVersion),
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          for (final (titulo, texto) in Textos.creditos)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(texto, textAlign: TextAlign.center),
                ],
              ),
            ),
          const SelectableText(Textos.creditosWeb, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: Textos.appTitulo,
              ),
              child: const Text(Textos.licencias),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> abrirCreditos(BuildContext context) =>
    abrirPantalla(context, const CreditosPantalla());
