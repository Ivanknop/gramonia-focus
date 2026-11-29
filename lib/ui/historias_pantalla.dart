import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import '../logica/genero.dart';
import 'controlador.dart';
import 'tema.dart';
import 'widgets.dart';

/// Pestaña Historias: lo que se fue descubriendo en las aventuras.
class HistoriasPantalla extends StatelessWidget {
  const HistoriasPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final abiertas = c.motor.historiasAbiertas(c.partida.inventario);
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: OutlinedText(
                  Textos.historiasTitulo,
                  style: tema.textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (abiertas.isEmpty)
                const Text(Textos.historiasVacias, textAlign: TextAlign.center),
              for (final (a, h) in abiertas)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.auto_stories),
                    title: Text(h.titulo),
                    subtitle: Text(a.nombre),
                    trailing: c.partida.historiasLeidas.contains(h.id)
                        ? null
                        : const Chip(label: Text(Textos.historiaNuevaMarca)),
                    onTap: () {
                      c.marcarLeida(h.id);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HistoriaPantalla(c: c, a: a, h: h),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Una historia, línea por línea: se toca para seguir.
class HistoriaPantalla extends StatefulWidget {
  const HistoriaPantalla({
    super.key,
    required this.c,
    required this.a,
    required this.h,
  });

  final Controlador c;
  final Aventura a;
  final Historia h;

  @override
  State<HistoriaPantalla> createState() => _HistoriaPantallaState();
}

class _HistoriaPantallaState extends State<HistoriaPantalla> {
  var _vistas = 1;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lineas = widget.h.lineas;
    final todas = _vistas >= lineas.length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.h.titulo)),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: todas ? null : () => setState(() => _vistas++),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final l in lineas.take(_vistas))
              GloboLinea(linea: l, a: widget.a, c: widget.c),
            const SizedBox(height: 16),
            Center(
              child: todas
                  ? Text(Textos.fin, style: tema.textTheme.headlineSmall)
                  : Text(
                      Textos.tocaParaSeguir,
                      style: tema.textTheme.bodySmall,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class GloboLinea extends StatelessWidget {
  const GloboLinea({
    super.key,
    required this.linea,
    required this.a,
    required this.c,
  });

  final Linea linea;
  final Aventura a;
  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final texto = conGenero(linea.texto, c.partida.genero);
    if (linea.quien == Linea.narracion) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          texto,
          style: tema.textTheme.bodyLarge!.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }
    final p = a.personaje(linea.quien);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Dibujo(p?.imagen, size: 56, icono: Icons.face),
          const SizedBox(width: 8),
          Expanded(
            child: Panel(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p != null)
                    Text(p.nombre, style: tema.textTheme.labelLarge),
                  Text(texto, style: tema.textTheme.bodyLarge),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
