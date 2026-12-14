import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/sesion.dart';
import '../servicios/plataforma.dart';
import 'controlador.dart';
import 'tema.dart';
import 'widgets.dart';

enum EleccionPausa { seguir, pausar, suspender }

/// Se abrió una app que descansa: Magalí, triste, pregunta si de verdad se
/// quiere pausar. Ocupa toda la pantalla, y las apps siguen descansando
/// hasta que se elija pausar.
class PausaPantalla extends StatefulWidget {
  const PausaPantalla({super.key, required this.c, required this.b});

  final Controlador c;
  final AppBloqueada b;

  @override
  State<PausaPantalla> createState() => _PausaPantallaState();
}

class _PausaPantallaState extends State<PausaPantalla> {
  var _salio = false;

  Controlador get c => widget.c;

  @override
  void initState() {
    super.initState();
    c.addListener(_mirar);
  }

  @override
  void dispose() {
    c.removeListener(_mirar);
    super.dispose();
  }

  /// Si la concentración terminó (o empezó un descanso), ya no hay nada que
  /// preguntar.
  void _mirar() {
    if (_salio) return;
    final s = c.sesion;
    if (s == null || s.estado(c.ahora) != EstadoSesion.activa) {
      _salir(EleccionPausa.seguir);
    } else {
      setState(() {});
    }
  }

  void _salir(EleccionPausa e) {
    if (_salio) return;
    _salio = true;
    Navigator.of(context).pop(e);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final s = c.sesion;
    final pausa = s?.pausaDisponible(c.ahora) ?? 0;
    return PopScope(
      onPopInvokedWithResult: (salio, _) {
        if (salio) _salio = true;
      },
      child: Scaffold(
        backgroundColor: azulNoche,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: Dibujo(
                      dibujoMagaliTriste,
                      key: ValueKey('magali-triste'),
                      size: 260,
                      icono: Icons.sentiment_dissatisfied,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedText(
                      Textos.quererPausar(c.partida.nombre),
                      style: tema.textTheme.headlineLarge!.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Panel(
                    child: Text(
                      [
                        Textos.appBloqueadaTexto(
                          widget.b.nombre,
                          Textos.duracion(s?.focoRestante(c.ahora) ?? 0),
                        ),
                        pausa > 0
                            ? Textos.pausaQueda(Textos.duracion(pausa))
                            : Textos.sinPausa,
                      ].join('\n\n'),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const ValueKey('aviso-seguir'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                    ),
                    onPressed: () => _salir(EleccionPausa.seguir),
                    child: Text(
                      conGenero(Textos.seguirConcentrado, c.partida.genero),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    key: const ValueKey('aviso-pausar'),
                    onPressed: pausa > 0
                        ? () => _salir(EleccionPausa.pausar)
                        : null,
                    child: const Text(Textos.pausarSi),
                  ),
                  TextButton(
                    key: const ValueKey('aviso-suspender'),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => _salir(EleccionPausa.suspender),
                    child: const Text(Textos.suspender),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
