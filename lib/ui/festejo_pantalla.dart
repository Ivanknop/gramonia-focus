import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import 'controlador.dart';
import 'historias_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

/// El festejo al completar una aventura: sus historias finales, como libro
/// de hojas, y al final el premio.
class FestejoPantalla extends StatefulWidget {
  const FestejoPantalla({super.key, required this.c, required this.a});

  final Controlador c;
  final Aventura a;

  @override
  State<FestejoPantalla> createState() => _FestejoPantallaState();
}

class _FestejoPantallaState extends State<FestejoPantalla> {
  var _enPremio = false;

  @override
  Widget build(BuildContext context) {
    if (_enPremio) return _premio(context);
    final a = widget.a;
    return Scaffold(
      appBar: AppBar(title: TituloBarra(a.nombre)),
      body: FondoPastel(
        gradiente: Pastel.fondoCuentos,
        child: SafeArea(
          child: LibroCuento(
            c: widget.c,
            a: a,
            historias: a.festejo,
            nuevas: true,
            alVer: (h) => widget.c.marcarLeida(h.id),
            alTerminar: () => setState(() => _enPremio = true),
          ),
        ),
      ),
    );
  }

  Widget _premio(BuildContext context) {
    final tema = Theme.of(context);
    final p = widget.a.premio;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: OutlinedText(
                widget.a.festejoTitulo ?? Textos.festejoTitulo,
                style: tema.textTheme.displaySmall!.copyWith(
                  color: Pastel.crema,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Dibujo(
                widget.a.festejoImagen ??
                    'canon/assets/personajes/rocanon_animado.webp',
                size: 160,
              ),
            ),
            if (p != null) ...[
              Center(child: Dibujo(p.imagen, size: 180, icono: Icons.cake)),
              Text(p.descripcion, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(Textos.premioEnColeccion, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 8),
            Text(
              widget.a.festejoFin ?? Textos.fin,
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('festejo-fin'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(widget.a.festejoBoton ?? Textos.terminarFestejo),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> abrirFestejo(BuildContext context, Controlador c, Aventura a) =>
    abrirPantalla(context, FestejoPantalla(c: c, a: a));
