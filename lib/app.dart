import 'package:material_ui/material_ui.dart';

import 'data/textos.dart';
import 'ui/controlador.dart';
import 'ui/historias_pantalla.dart';
import 'ui/portada.dart';
import 'ui/principal.dart';
import 'ui/tema.dart';

class GramoniaFocusApp extends StatelessWidget {
  const GramoniaFocusApp({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Textos.appTitulo,
      debugShowCheckedModeBanner: false,
      theme: gameTheme(),
      home: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          if (!c.cargada) {
            return const Scaffold(body: Center(child: Text(Textos.cargando)));
          }
          if (c.enPortada) return Portada(c: c);
          if (c.partida.genero == null) return Bienvenida(c: c);
          // La primera vez, antes de jugar: el cuento del principio.
          if (c.cuentoPendiente case (final a, final h)) {
            return HistoriaPantalla(
              c: c,
              a: a,
              h: h,
              alTerminar: c.cuentoVisto,
            );
          }
          return Principal(c: c);
        },
      ),
    );
  }
}
