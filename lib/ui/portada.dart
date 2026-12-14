import 'dart:async';

import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/focus_datos.dart';
import '../data/textos.dart';
import '../data/version.dart';
import 'controlador.dart';
import 'creditos_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

/// La portada: la app abre siempre acá. Primero se ve solo el dibujo, y
/// después aparecen despacio el título y los botones (una vez cada vez que se
/// abre la app; tocando la pantalla aparecen enseguida).
class Portada extends StatefulWidget {
  const Portada({super.key, required this.c});

  static const fondo = 'assets/fondos/portada.webp';

  final Controlador c;

  @override
  State<Portada> createState() => _PortadaState();
}

class _PortadaState extends State<Portada> with SingleTickerProviderStateMixin {
  late final _aparece = AnimationController(
    vsync: this,
    duration: portadaAparece,
    value: c.portadaPresentada ? 1 : 0,
  );
  Timer? _espera;

  Controlador get c => widget.c;

  @override
  void initState() {
    super.initState();
    if (c.portadaPresentada) return;
    _espera = Timer(portadaEspera, () {
      c.portadaPresentada = true;
      _aparece.forward();
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _aparece.dispose();
    super.dispose();
  }

  void _apurar() {
    _espera?.cancel();
    c.portadaPresentada = true;
    _aparece.value = 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulNoche,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _apurar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              Portada.fondo,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            if (c.cargada)
              AnimatedBuilder(
                animation: _aparece,
                // Lo que todavía no se ve, no se puede tocar.
                builder: (context, hijo) => IgnorePointer(
                  ignoring: _aparece.value < 0.5,
                  child: FadeTransition(opacity: _aparece, child: hijo),
                ),
                child: SafeArea(child: _contenido(context)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _contenido(BuildContext context) {
    final tema = Theme.of(context);
    final s = c.sesion;
    final enCurso = s != null && s.estado(c.ahora).enCurso;
    final aventura = c.aventuraEnJuego;
    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedText(
                  Textos.appTitulo,
                  style: tema.textTheme.displayMedium!.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                if (aventura != null) ...[
                  Panel(
                    child: Column(
                      children: [
                        Text(
                          aventura.nombre,
                          key: const ValueKey('portada-aventura'),
                          textAlign: TextAlign.center,
                          style: tema.textTheme.titleMedium,
                        ),
                        if (enCurso)
                          Text(
                            Textos.portadaEnCurso(
                              Textos.reloj(s.focoRestante(c.ahora)),
                            ),
                            key: const ValueKey('portada-en-curso'),
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  key: const ValueKey('jugar'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(220, 64),
                  ),
                  onPressed: c.entrar,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      aventura != null || enCurso
                          ? Textos.seguirConcentrandome
                          : Textos.jugar,
                      style: tema.textTheme.headlineSmall!.copyWith(
                        color: tema.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Textos.basadoEn,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall,
                  ),
                  TextButton(
                    key: const ValueKey('creditos'),
                    onPressed: () => abrirCreditos(context),
                    child: const Text(Textos.creditosBoton),
                  ),
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              Textos.versionLabel(appVersion),
              key: const ValueKey('version'),
              style: tema.textTheme.labelSmall!.copyWith(
                color: Colors.white,
                shadows: OutlinedText.shadows,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filledTonal(
              key: const ValueKey('portada-musica'),
              tooltip: c.partida.musica
                  ? Textos.musicaApagar
                  : Textos.musicaPrender,
              icon: Icon(c.partida.musica ? Icons.music_note : Icons.music_off),
              onPressed: () => c.cambiarMusica(!c.partida.musica),
            ),
          ),
        ),
      ],
    );
  }
}
