import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/focus_datos.dart';
import '../data/textos.dart';
import '../logica/sesion.dart';
import 'apps_pantalla.dart';
import 'controlador.dart';
import 'permisos_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

/// Pestaña Focus: elegir y empezar una sesión, o la sesión en curso.
class FocusPantalla extends StatelessWidget {
  const FocusPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final s = c.sesion;
        return FondoPastel(
          child: SafeArea(
            child: s == null || !s.estado(c.ahora).enCurso
                ? _Preparar(c: c)
                : _EnCurso(c: c, s: s),
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Antes de empezar
// ════════════════════════════════════════════════════════════════════════

/// Un botón grande y colorido, con letra oscura (se lee sobre el pastel).
ButtonStyle _botonGrande(Color color) => FilledButton.styleFrom(
  backgroundColor: color,
  foregroundColor: Pastel.tinta,
  minimumSize: const Size.fromHeight(60),
  textStyle: const TextStyle(
    fontFamily: textFont,
    fontSize: 20,
    fontWeight: FontWeight.w800,
  ),
);

/// Solo lo necesario: qué se junta, cuánto tiempo y empezar. Las apps que
/// descansan, los descansos y los permisos se cambian desde el Perfil.
class _Preparar extends StatelessWidget {
  const _Preparar({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    if (c.tutorialPendiente) return _Tutorial(c: c);
    final tema = Theme.of(context);
    final f = c.partida.focus;
    final pausaMax = f.minutos * 60 * 1000 * porcentajePausaMaxima ~/ 100;
    final sugeridas = [if (c.debug) 1, ...duracionesSugeridas];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: OutlinedText(
            Textos.focusTitulo,
            style: tema.textTheme.displaySmall!.copyWith(color: Pastel.crema),
          ),
        ),
        const SizedBox(height: 12),
        _QueJuntamos(c: c),
        const SizedBox(height: 16),
        Panel(
          color: Pastel.celeste,
          child: Column(
            children: [
              Text(
                Textos.cuantoTiempo,
                style: tema.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Pastel.papel,
                      foregroundColor: Pastel.tinta,
                    ),
                    tooltip: Textos.menosMinutos,
                    icon: const Icon(Icons.remove),
                    onPressed: f.minutos > c.minutosMinimoElegible
                        ? () => c.elegirMinutos(
                            _paso(f.minutos, -1, c.minutosMinimoElegible),
                          )
                        : null,
                  ),
                  SizedBox(
                    width: 150,
                    child: Text(
                      Textos.minutos(f.minutos),
                      key: const ValueKey('minutos'),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.headlineMedium!.copyWith(
                        color: Pastel.tinta,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Pastel.papel,
                      foregroundColor: Pastel.tinta,
                    ),
                    tooltip: Textos.masMinutos,
                    icon: const Icon(Icons.add),
                    onPressed: f.minutos < minutosMaximo
                        ? () => c.elegirMinutos(
                            _paso(f.minutos, 1, c.minutosMinimoElegible),
                          )
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, m) in sugeridas.indexed)
                    ChoiceChip(
                      label: Text(Textos.minutos(m)),
                      selected: f.minutos == m,
                      backgroundColor: Pastel.papel,
                      selectedColor: Pastel.globos[i % Pastel.globos.length],
                      onSelected: (_) => c.elegirMinutos(m),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${Textos.pausaAyuda} ${Textos.duracion(pausaMax)}.',
                style: tema.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        if (c.faltaPermiso) ...[
          const SizedBox(height: 12),
          _FaltanPermisos(c: c),
        ],
        const SizedBox(height: 20),
        _BotonEmpezar(c: c, texto: Textos.empezar),
        const SizedBox(height: 24),
      ],
    );
  }

  /// El múltiplo de 5 siguiente o anterior.
  static int _paso(int actual, int dir, int minimo) {
    final n = dir > 0
        ? (actual ~/ minutosPaso + 1) * minutosPaso
        : ((actual - 1) ~/ minutosPaso) * minutosPaso;
    return n.clamp(minimo, minutosMaximo);
  }
}

/// Si falta algo, lleva a donde se resuelve.
class _BotonEmpezar extends StatelessWidget {
  const _BotonEmpezar({required this.c, required this.texto});

  final Controlador c;
  final String texto;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    key: const ValueKey('empezar'),
    style: _botonGrande(Pastel.duraznoVivo),
    onPressed: c.faltaPermiso
        ? () => abrirPermisos(context, c)
        : c.faltanApps
        ? () => abrirApps(context, c)
        : c.puedeEmpezar
        ? c.empezar
        : null,
    icon: const Icon(Icons.play_arrow_rounded, size: 32),
    label: Text(texto),
  );
}

class _FaltanPermisos extends StatelessWidget {
  const _FaltanPermisos({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) => Panel(
    color: Pastel.rosa,
    child: Column(
      children: [
        const Text(Textos.faltanPermisos, textAlign: TextAlign.center),
        TextButton.icon(
          key: const ValueKey('ver-permisos'),
          onPressed: () => abrirPermisos(context, c),
          icon: const Icon(Icons.lock_open),
          label: const Text(Textos.verComo),
        ),
      ],
    ),
  );
}

/// La primera vez: Magalí explica, guía con los permisos y propone un focus
/// de prueba de 1 minuto.
class _Tutorial extends StatelessWidget {
  const _Tutorial({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final permisos = !c.faltaPermiso;
    final apps = !c.faltanApps;
    return ListView(
      key: const ValueKey('tutorial'),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: OutlinedText(
            Textos.tutorialTitulo,
            style: tema.textTheme.displaySmall!.copyWith(color: Pastel.crema),
          ),
        ),
        const SizedBox(height: 8),
        const Center(child: Dibujo(dibujoMagali, size: 130, icono: Icons.face)),
        Panel(
          color: Pastel.papel,
          child: Text(
            conGenero(Textos.tutorialTexto, c.partida.genero),
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 12),
        _PasoTutorial(
          numero: 1,
          color: Pastel.lila,
          titulo: Textos.tutorialPaso1,
          texto: permisos
              ? Textos.tutorialPaso1Listo
              : Textos.tutorialPaso1Falta,
          listo: permisos,
          boton: TextButton.icon(
            key: const ValueKey('tutorial-permisos'),
            onPressed: () => abrirPermisos(context, c),
            icon: const Icon(Icons.lock_open),
            label: const Text(Textos.tutorialVerPermisos),
          ),
        ),
        _PasoTutorial(
          numero: 2,
          color: Pastel.menta,
          titulo: Textos.tutorialPaso2,
          texto: apps ? Textos.tutorialPaso2Listo : null,
          listo: apps,
          boton: apps
              ? null
              : TextButton.icon(
                  key: const ValueKey('elegir-apps'),
                  onPressed: () => abrirApps(context, c),
                  icon: const Icon(Icons.apps),
                  label: const Text(Textos.tutorialElegirApps),
                ),
        ),
        _PasoTutorial(
          numero: 3,
          color: Pastel.amarillo,
          titulo: Textos.tutorialPaso3,
          texto: Textos.tutorialPaso3Texto,
          listo: false,
        ),
        const SizedBox(height: 12),
        _BotonEmpezar(c: c, texto: Textos.tutorialEmpezar),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _PasoTutorial extends StatelessWidget {
  const _PasoTutorial({
    required this.numero,
    required this.color,
    required this.titulo,
    required this.listo,
    this.texto,
    this.boton,
  });

  final int numero;
  final Color color;
  final String titulo;
  final String? texto;
  final bool listo;
  final Widget? boton;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        color: color,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Pastel.papel,
              foregroundColor: Pastel.tinta,
              child: listo
                  ? const Icon(Icons.check_rounded)
                  : Text('$numero', style: tema.textTheme.titleMedium),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: tema.textTheme.titleMedium),
                  if (texto != null) Text(texto!),
                  ?boton,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void abrirApps(BuildContext context, Controlador c) =>
    abrirPantalla(context, AppsPantalla(c: c));

void abrirPermisos(BuildContext context, Controlador c) =>
    abrirPantalla(context, PermisosPantalla(c: c));

/// Qué se va a juntar en la próxima sesión: la misión que sigue del cuento.
class _QueJuntamos extends StatelessWidget {
  const _QueJuntamos({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = c.proxima;
    if (p == null) {
      return const Panel(
        color: Pastel.menta,
        child: Text(Textos.nadaParaJuntar, textAlign: TextAlign.center),
      );
    }
    final (a, m) = p;
    final o = a.objeto(m.objetoId);
    final inv = c.enJuego;
    return Panel(
      color: Pastel.papel,
      child: Row(
        children: [
          Dibujo(o?.imagen, size: 72, icono: Icons.cake_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(Textos.queJuntamos, style: tema.textTheme.labelMedium),
                Text(m.titulo, style: tema.textTheme.titleMedium),
                const SizedBox(height: 4),
                Progreso(
                  c.motor.juntado(m, inv) / m.necesarios,
                  alto: 8,
                  color: Pastel.duraznoVivo,
                ),
                Text(
                  Textos.progresoMision(c.motor.juntado(m, inv), m.necesarios),
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Sesión en curso
// ════════════════════════════════════════════════════════════════════════

/// El reloj grande y lo justo: qué se junta, pausa y descanso.
class _EnCurso extends StatelessWidget {
  const _EnCurso({required this.c, required this.s});

  final Controlador c;
  final Sesion s;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final t = c.ahora;
    final estado = s.estado(t);
    final foco = estado == EstadoSesion.activa;
    final hecho = s.focoHecho(t);
    final prox = s.proximoDescanso(t);
    final mision = c.motor.aventura(s.aventuraId)?.mision(s.misionId ?? '');

    final (etiqueta, color) = switch (estado) {
      EstadoSesion.pausada => (Textos.estadoPausa, Pastel.lilaVivo),
      EstadoSesion.descanso => (Textos.estadoDescanso, Pastel.mentaViva),
      _ => (Textos.estadoActiva, Pastel.duraznoVivo),
    };
    final chico = tema.textTheme.bodyMedium!.copyWith(color: Pastel.tinta);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Chip(
            key: const ValueKey('estado'),
            label: Text(
              etiqueta,
              style: tema.textTheme.titleMedium!.copyWith(color: Pastel.tinta),
            ),
            backgroundColor: color,
            side: BorderSide.none,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 270,
            height: 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Pastel.papel,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: hecho / s.config.focoMs,
                    strokeWidth: 16,
                    strokeCap: StrokeCap.round,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.25),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Dibujo(dibujoMagali, size: 90, icono: Icons.face),
                    Text(
                      Textos.reloj(s.focoRestante(t)),
                      key: const ValueKey('reloj'),
                      style: tema.textTheme.displaySmall!.copyWith(
                        color: Pastel.tinta,
                      ),
                    ),
                    if (!foco)
                      Text(
                        Textos.vuelveEn(Textos.duracion(s.restanteDelTramo(t))),
                        style: chico,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (mision != null)
          Text(
            Textos.juntandoPara(mision.titulo),
            textAlign: TextAlign.center,
            style: tema.textTheme.titleMedium!.copyWith(color: Pastel.tinta),
          ),
        if (prox != null)
          Text(
            Textos.proximoDescanso(Textos.duracion(prox - t)),
            textAlign: TextAlign.center,
            style: chico,
          ),
        Text(
          s.pausaDisponible(t) > 0
              ? Textos.pausaQueda(Textos.duracion(s.pausaDisponible(t)))
              : Textos.sinPausa,
          textAlign: TextAlign.center,
          style: chico,
        ),
        const SizedBox(height: 20),
        switch (estado) {
          EstadoSesion.activa => Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('pausar'),
                  style: _botonGrande(Pastel.lila),
                  onPressed: s.puedePausar(t) ? c.pausar : null,
                  icon: const Icon(Icons.pause_rounded),
                  label: const Text(Textos.pausar),
                ),
              ),
              if (s.tieneDescansos) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('descansar'),
                    style: _botonGrande(Pastel.menta),
                    onPressed: s.puedeDescansar(t) ? c.descansar : null,
                    icon: const Icon(Icons.local_cafe_outlined),
                    label: const FittedBox(child: Text(Textos.descansarAhora)),
                  ),
                ),
              ],
            ],
          ),
          EstadoSesion.pausada => FilledButton.icon(
            key: const ValueKey('reanudar'),
            style: _botonGrande(Pastel.duraznoVivo),
            onPressed: c.reanudar,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text(Textos.reanudar),
          ),
          _ => FilledButton.icon(
            key: const ValueKey('volver-ya'),
            style: _botonGrande(Pastel.duraznoVivo),
            onPressed: c.reanudar,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text(Textos.volverYa),
          ),
        },
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            key: const ValueKey('terminar'),
            style: TextButton.styleFrom(foregroundColor: Pastel.tinta),
            onPressed: () => confirmarTerminar(context, c),
            icon: const Icon(Icons.stop_rounded),
            label: const Text(Textos.terminar),
          ),
        ),
        if (c.debug)
          Center(
            child: TextButton.icon(
              key: const ValueKey('adelantar-30'),
              style: TextButton.styleFrom(foregroundColor: Pastel.tinta),
              onPressed: c.adelantar30,
              icon: const Icon(Icons.fast_forward),
              label: const Text(Textos.adelantar30),
            ),
          ),
      ],
    );
  }
}

/// Las dos preguntas antes de terminar. El botón grande siempre es seguir.
Future<void> confirmarTerminar(BuildContext context, Controlador c) async {
  final s = c.sesion;
  if (s == null || !s.estado(c.ahora).enCurso) return;
  final quiere = await preguntar(
    context,
    clave: 'ya-te-vas',
    dibujo: const Dibujo(
      dibujoMagaliTriste,
      size: 200,
      icono: Icons.sentiment_dissatisfied,
    ),
    titulo: Textos.terminarTitulo,
    texto: Textos.terminarTexto(Textos.duracion(s.focoRestante(c.ahora))),
    grande: Textos.terminarSeguir,
    chico: Textos.terminarQuiero,
  );
  // Pudo completarse sola con la pregunta abierta.
  final sigue = c.sesion?.estado(c.ahora).enCurso ?? false;
  if (!quiere || !sigue || !context.mounted) return;
  final si = await preguntar(
    context,
    clave: 'seguro',
    titulo: Textos.seguroTitulo,
    texto: s.terminarPierdePremio
        ? Textos.seguroTexto
        : Textos.seguroTextoNormal,
    grande: Textos.seguroSeguir,
    chico: Textos.terminarSi,
  );
  if (si) await c.terminar();
}
