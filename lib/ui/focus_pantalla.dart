import 'package:material_ui/material_ui.dart';

import '../data/focus_datos.dart';
import '../data/textos.dart';
import '../logica/aventura.dart';
import '../logica/bloqueo.dart';
import '../logica/genero.dart';
import '../logica/motor_aventuras.dart';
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
        return SafeArea(
          child: s == null || !s.estado(c.ahora).enCurso
              ? _Preparar(c: c)
              : _EnCurso(c: c, s: s),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Antes de empezar
// ════════════════════════════════════════════════════════════════════════

class _Preparar extends StatelessWidget {
  const _Preparar({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final f = c.partida.focus;
    final pausaMax = f.minutos * 60 * 1000 * porcentajePausaMaxima ~/ 100;
    final sugeridas = [if (c.debug) 1, ...duracionesSugeridas];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Arriba(
          c: c,
          child: OutlinedText(
            Textos.focusTitulo,
            style: tema.textTheme.displaySmall!.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        _QueJuntamos(c: c),
        const SizedBox(height: 16),

        // Duración.
        Panel(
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
                  IconButton.filledTonal(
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
                      style: tema.textTheme.headlineMedium,
                    ),
                  ),
                  IconButton.filledTonal(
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
                  for (final m in sugeridas)
                    ChoiceChip(
                      label: Text(Textos.minutos(m)),
                      selected: f.minutos == m,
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
        const SizedBox(height: 16),

        // Apps que descansan y permisos.
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Textos.appsPanelTitulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(Textos.focusAyuda, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                _resumenApps(c.partida.bloqueo),
                textAlign: TextAlign.center,
                style: tema.textTheme.titleSmall,
              ),
              Center(
                child: TextButton.icon(
                  key: const ValueKey('elegir-apps'),
                  onPressed: () => abrirApps(context, c),
                  icon: const Icon(Icons.apps),
                  label: const Text(Textos.elegirApps),
                ),
              ),
              if (c.faltaPermiso) ...[
                Text(
                  Textos.faltanPermisos,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tema.colorScheme.error),
                ),
                Center(
                  child: TextButton.icon(
                    key: const ValueKey('ver-permisos'),
                    onPressed: () => abrirPermisos(context, c),
                    icon: const Icon(Icons.lock_open),
                    label: const Text(Textos.verComo),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Descansos.
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Textos.descansosTitulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              for (final o in opcionesDescanso)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: ChoiceChip(
                      label: Text(Textos.descanso(o.id)),
                      selected: f.descansoId == o.id,
                      onSelected: (_) => c.elegirDescanso(o.id),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const ValueKey('empezar'),
          // Si falta algo, lleva a donde se resuelve.
          onPressed: c.faltaPermiso
              ? () => abrirPermisos(context, c)
              : c.faltanApps
              ? () => abrirApps(context, c)
              : c.puedeEmpezar
              ? c.empezar
              : null,
          icon: const Icon(Icons.play_arrow),
          label: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(Textos.empezar),
          ),
        ),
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

String _resumenApps(PreferenciasBloqueo b) =>
    b.modo == ModoLista.todasMenosPermitidas
    ? Textos.todasMenosPermitidas
    : Textos.appsElegidas(b.bloqueadas.length);

void abrirApps(BuildContext context, Controlador c) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => AppsPantalla(c: c)));

void abrirPermisos(BuildContext context, Controlador c) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => PermisosPantalla(c: c)));

/// Qué se va a juntar en la próxima sesión.
class _QueJuntamos extends StatelessWidget {
  const _QueJuntamos({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = c.proxima;
    if (p == null) {
      return const Panel(
        child: Text(Textos.nadaParaJuntar, textAlign: TextAlign.center),
      );
    }
    final (a, m) = p;
    final o = a.objeto(m.objetoId);
    final inv = c.partida.inventario;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            Textos.queJuntamos,
            textAlign: TextAlign.center,
            style: tema.textTheme.labelMedium,
          ),
          const SizedBox(height: 4),
          Center(
            child: Dibujo(o?.imagen, size: 72, icono: Icons.cake_outlined),
          ),
          Text(
            m.titulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleMedium,
          ),
          Text(
            a.nombre,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Progreso(c.motor.juntado(m, inv) / m.necesarios, alto: 6),
          Text(
            Textos.progresoMision(c.motor.juntado(m, inv), m.necesarios),
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
          Center(
            child: TextButton(
              onPressed: () => elegirMision(context, c),
              child: const Text(Textos.cambiarMision),
            ),
          ),
        ],
      ),
    );
  }
}

/// La casita para volver a la portada, con algo centrado al lado.
class _Arriba extends StatelessWidget {
  const _Arriba({required this.c, required this.child});

  final Controlador c;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        key: const ValueKey('ir-a-portada'),
        tooltip: Textos.irAPortada,
        icon: const Icon(Icons.home_outlined),
        onPressed: c.irAPortada,
      ),
      Expanded(child: Center(child: child)),
      // Lo mismo que la casita, para que quede bien al medio.
      const SizedBox(width: 48),
    ],
  );
}

/// Lista de misiones que se pueden elegir, de todas las aventuras.
Future<void> elegirMision(BuildContext context, Controlador c) {
  final inv = c.partida.inventario;
  final opciones = <(Aventura, Mision)>[
    for (final a in c.motor.aventuras)
      if (c.motor.estado(a, inv)
          case EstadoAventura.disponible || EstadoAventura.enProgreso)
        for (final m in c.motor.elegibles(a, inv)) (a, m),
  ];
  final actual = c.proxima;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => ListView(
      shrinkWrap: true,
      children: [
        for (final (a, m) in opciones)
          ListTile(
            leading: Dibujo(
              a.objeto(m.objetoId)?.imagen,
              size: 40,
              icono: Icons.cake_outlined,
            ),
            title: Text(m.titulo),
            subtitle: Text(
              '${a.nombre} · ${Textos.progresoMision(c.motor.juntado(m, inv), m.necesarios)}',
            ),
            trailing: actual?.$2.id == m.id ? const Icon(Icons.check) : null,
            onTap: () {
              c.elegirMision(a, m);
              Navigator.of(context).pop();
            },
          ),
      ],
    ),
  );
}

// ════════════════════════════════════════════════════════════════════════
// Sesión en curso
// ════════════════════════════════════════════════════════════════════════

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
    // Una sesión vieja en modo normal no bloquea nada.
    final bloquea = s.config.modo == ModoFocus.profundo;
    final hecho = s.focoHecho(t);
    final prox = s.proximoDescanso(t);
    final mision = c.motor.aventura(s.aventuraId)?.mision(s.misionId ?? '');

    final (etiqueta, color) = switch (estado) {
      EstadoSesion.pausada => (Textos.estadoPausa, tema.colorScheme.tertiary),
      EstadoSesion.descanso => (
        Textos.estadoDescanso,
        tema.colorScheme.secondary,
      ),
      _ => (Textos.estadoActiva, tema.colorScheme.primary),
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Arriba(
          c: c,
          child: Chip(
            key: const ValueKey('estado'),
            label: Text(
              etiqueta,
              style: tema.textTheme.titleMedium!.copyWith(
                color: tema.colorScheme.onPrimary,
              ),
            ),
            backgroundColor: color,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: hecho / s.config.focoMs,
                    strokeWidth: 14,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.2),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Dibujo(
                      'assets/personajes/magali.webp',
                      size: 90,
                      icono: Icons.face,
                    ),
                    Text(
                      Textos.reloj(s.focoRestante(t)),
                      key: const ValueKey('reloj'),
                      style: tema.textTheme.displaySmall,
                    ),
                    if (!foco)
                      Text(
                        Textos.vuelveEn(Textos.duracion(s.restanteDelTramo(t))),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _Dato(
                  Textos.totalElegido,
                  Textos.duracion(s.config.focoMs),
                ),
              ),
              Expanded(
                child: _Dato(
                  Textos.transcurrido,
                  Textos.duracion(s.transcurrido(t)),
                ),
              ),
              Expanded(
                child: _Dato(
                  Textos.restante,
                  Textos.duracion(s.focoRestante(t)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (mision != null)
          Text(Textos.juntandoPara(mision.titulo), textAlign: TextAlign.center),
        if (bloquea && foco)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: ActionChip(
                avatar: const Icon(Icons.do_not_disturb_on_outlined),
                label: Text(
                  c.partida.bloqueo.modo == ModoLista.todasMenosPermitidas
                      ? Textos.todasDescansando
                      : Textos.appsDescansando(
                          c.partida.bloqueo.bloqueadas.length,
                        ),
                ),
                onPressed: () => abrirApps(context, c),
              ),
            ),
          ),
        if (prox != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              Textos.proximoDescanso(Textos.duracion(prox - t)),
              textAlign: TextAlign.center,
            ),
          ),
        if (!s.tieneDescansos && foco)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              Textos.sinDescansos,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            s.pausaDisponible(t) > 0
                ? Textos.pausaQueda(Textos.duracion(s.pausaDisponible(t)))
                : Textos.sinPausa,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 20),
        switch (estado) {
          EstadoSesion.activa => Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const ValueKey('pausar'),
                  onPressed: s.puedePausar(t) ? c.pausar : null,
                  icon: const Icon(Icons.pause),
                  label: const Text(Textos.pausar),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const ValueKey('descansar'),
                  onPressed: s.puedeDescansar(t) ? c.descansar : null,
                  icon: const Icon(Icons.local_cafe_outlined),
                  label: const Text(Textos.descansarAhora),
                ),
              ),
            ],
          ),
          EstadoSesion.pausada => FilledButton.icon(
            key: const ValueKey('reanudar'),
            onPressed: c.reanudar,
            icon: const Icon(Icons.play_arrow),
            label: const Text(Textos.reanudar),
          ),
          _ => FilledButton.icon(
            key: const ValueKey('volver-ya'),
            onPressed: c.reanudar,
            icon: const Icon(Icons.play_arrow),
            label: const Text(Textos.volverYa),
          ),
        },
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey('terminar'),
          onPressed: () => confirmarTerminar(context, c),
          icon: const Icon(Icons.stop),
          label: const Text(Textos.terminar),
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
      'assets/personajes/caperucita_triste.webp',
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

class _Dato extends StatelessWidget {
  const _Dato(this.titulo, this.valor);

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: tema.textTheme.labelMedium,
        ),
        Text(
          valor,
          textAlign: TextAlign.center,
          style: tema.textTheme.titleMedium,
        ),
      ],
    );
  }
}

/// Texto con el género de quien juega.
String paraVos(Controlador c, String texto) =>
    conGenero(texto, c.partida.genero);
