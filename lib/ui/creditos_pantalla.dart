import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/textos.dart';
import '../data/version.dart';

/// Los créditos de Gramonia, iguales en todos los juegos (gramonia_core),
/// con la coautora de este.
Future<void> abrirCreditos(BuildContext context) => CreditsScreen.show(
  context,
  gameName: Textos.appTitulo,
  version: appVersion,
  background: 'assets/fondos/portada.webp',
  coautores: Textos.creditosCoautores,
  openLink: (link) => launchUrl(link, mode: LaunchMode.externalApplication),
);
