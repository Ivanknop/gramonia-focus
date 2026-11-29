import 'package:material_ui/material_ui.dart';

import 'data/textos.dart';
import 'ui/controlador.dart';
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
          return c.partida.genero == null ? Bienvenida(c: c) : Principal(c: c);
        },
      ),
    );
  }
}
