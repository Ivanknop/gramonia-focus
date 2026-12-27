import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import 'controlador.dart';
import 'historias_pantalla.dart';
import 'widgets.dart';

/// El festejo al completar una aventura: sus historias finales, una detrás
/// de otra, y al final el premio.
class FestejoPantalla extends StatefulWidget {
  const FestejoPantalla({super.key, required this.c, required this.a});

  final Controlador c;
  final Aventura a;

  @override
  State<FestejoPantalla> createState() => _FestejoPantallaState();
}

class _FestejoPantallaState extends State<FestejoPantalla> {
  var _historia = 0;
  var _lineas = 1;

  List<Historia> get _festejo => widget.a.festejo;

  @override
  void initState() {
    super.initState();
    // Después del primer cuadro: marcarlas avisa a las otras pantallas.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.c.marcarLeidas(_festejo.map((h) => h.id)),
    );
  }

  bool get _enPremio => _historia >= _festejo.length;

  void _seguir() {
    setState(() {
      final h = _festejo[_historia];
      if (_lineas < h.lineas.length) {
        _lineas++;
      } else {
        _historia++;
        _lineas = 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (_enPremio) return _premio(context);
    final h = _festejo[_historia];
    final ultimaLinea = _lineas >= h.lineas.length;
    return Scaffold(
      appBar: AppBar(title: TituloBarra(h.titulo)),
      body: GestureDetector(
        key: const ValueKey('festejo-tocar'),
        behavior: HitTestBehavior.opaque,
        onTap: _seguir,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (h.imagen case final img?) IlustracionCuento(img),
            for (final l in h.lineas.take(_lineas))
              GloboLinea(linea: l, a: widget.a, c: widget.c),
            const SizedBox(height: 16),
            Center(
              child: ultimaLinea
                  ? FilledButton(
                      key: const ValueKey('festejo-seguir'),
                      onPressed: _seguir,
                      child: const Text(Textos.siguiente),
                    )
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
                  color: Colors.white,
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
