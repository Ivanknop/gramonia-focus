import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../data/version.dart';
import '../logica/genero.dart';
import '../logica/sesion.dart';
import '../servicios/plataforma.dart';
import 'coleccion_pantalla.dart';
import 'controlador.dart';
import 'festejo_pantalla.dart';
import 'focus_pantalla.dart';
import 'gramonia_pantalla.dart';
import 'historias_pantalla.dart';
import 'perfil_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

enum _Eleccion { seguir, pausar, suspender }

/// Las cinco pestañas, y los avisos que aparecen arriba de todo (fin de
/// sesión, app que descansa).
class Principal extends StatefulWidget {
  const Principal({super.key, required this.c});

  final Controlador c;

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  var _tab = 0;
  var _mostrando = false;

  Controlador get c => widget.c;

  @override
  void initState() {
    super.initState();
    c.addListener(_avisos);
    WidgetsBinding.instance.addPostFrameCallback((_) => _avisos());
  }

  @override
  void dispose() {
    c.removeListener(_avisos);
    super.dispose();
  }

  Future<void> _avisos() async {
    if (_mostrando || !mounted) return;
    final r = c.resultado;
    final b = c.appBloqueada;
    if (r == null && b == null) return;
    _mostrando = true;
    if (r != null) {
      c.resultadoVisto();
      setState(() => _tab = 0);
      final ver = await showDialog<bool>(
        context: context,
        builder: (context) => _Resultado(c: c, r: r),
      );
      if (!mounted) {
        _mostrando = false;
        return;
      }
      // Se completó una aventura: primero el festejo.
      for (final a in r.aventurasCompletas) {
        if (!mounted) break;
        await abrirFestejo(context, c, a);
      }
      if (ver == true && mounted) setState(() => _tab = 1);
    } else if (b != null) {
      await _appQueDescansa(b);
      // Los intentos repetidos con el aviso abierto no lo abren otra vez.
      c.avisoBloqueoVisto();
    }
    _mostrando = false;
    _avisos();
  }

  /// Se abrió una app que descansa: seguir, pausar o suspender.
  Future<void> _appQueDescansa(AppBloqueada b) async {
    final s = c.sesion;
    // El aviso pudo llegar justo al pausar o al terminar.
    if (s == null ||
        s.config.modo != ModoFocus.profundo ||
        s.estado(c.ahora) != EstadoSesion.activa) {
      return;
    }
    setState(() => _tab = 0);
    final pausa = s.pausaDisponible(c.ahora);
    final que = await showDialog<_Eleccion>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.do_not_disturb_on_outlined, size: 48),
        title: Text(
          '${b.nombre}\n${Textos.appBloqueadaTitulo}',
          textAlign: TextAlign.center,
        ),
        content: Text(
          [
            Textos.appBloqueadaTexto(Textos.duracion(s.focoRestante(c.ahora))),
            pausa > 0
                ? Textos.pausaQueda(Textos.duracion(pausa))
                : Textos.sinPausa,
          ].join('\n\n'),
          textAlign: TextAlign.center,
        ),
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            key: const ValueKey('aviso-suspender'),
            onPressed: () => Navigator.pop(context, _Eleccion.suspender),
            child: const Text(Textos.suspender),
          ),
          FilledButton.tonal(
            key: const ValueKey('aviso-pausar'),
            onPressed: pausa > 0
                ? () => Navigator.pop(context, _Eleccion.pausar)
                : null,
            child: const Text(Textos.pausar),
          ),
          FilledButton(
            key: const ValueKey('aviso-seguir'),
            onPressed: () => Navigator.pop(context, _Eleccion.seguir),
            child: Text(conGenero(Textos.seguirConcentrado, c.partida.genero)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (que) {
      case _Eleccion.pausar:
        await c.pausar();
      case _Eleccion.suspender:
        await confirmarTerminar(context, c);
      case _Eleccion.seguir || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          FocusPantalla(c: c),
          GramoniaPantalla(c: c),
          ColeccionPantalla(c: c),
          HistoriasPantalla(c: c),
          PerfilPantalla(c: c),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: Textos.tabFocus,
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: Textos.tabGramonia,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: Textos.tabColeccion,
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: Textos.tabHistorias,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: Textos.tabPerfil,
          ),
        ],
      ),
    );
  }
}

/// Lo que se juntó en la sesión.
class _Resultado extends StatelessWidget {
  const _Resultado({required this.c, required this.r});

  final Controlador c;
  final ResultadoSesion r;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cosas = [
      for (final o in r.recompensas)
        if (c.motor.aventura(o.aventuraId)?.objeto(o.objetoId) case final obj?)
          obj.cantidad(o.cantidad),
    ];
    final titulo = switch (r.estado) {
      EstadoSesion.completada => Textos.completadaTitulo,
      EstadoSesion.interrumpida => Textos.interrumpidaTitulo,
      _ => Textos.canceladaTitulo,
    };
    return AlertDialog(
      icon: const Dibujo(
        'assets/personajes/caperucita_animada.webp',
        size: 96,
        icono: Icons.face,
      ),
      title: Text(titulo, style: tema.textTheme.headlineSmall),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Chip(label: Text(Textos.estadoTerminada)),
          const SizedBox(height: 8),
          if (cosas.isNotEmpty)
            Text(
              Textos.juntaste(Textos.lista(cosas)),
              textAlign: TextAlign.center,
            )
          else
            Text(
              r.sinPremio
                  ? Textos.suspendidaTexto
                  : r.estado == EstadoSesion.cancelada
                  ? Textos.canceladaTexto
                  : Textos.sinRecompensaTexto,
              textAlign: TextAlign.center,
            ),
          for (final m in r.misionesCompletas)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                Textos.misionCompleta(m.titulo),
                style: tema.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          if (r.aventurasCompletas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                Textos.aventuraCompleta,
                style: tema.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          if (r.historiasNuevas > 0)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(Textos.historiaNueva, textAlign: TextAlign.center),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(Textos.verAventura),
        ),
        FilledButton(
          key: const ValueKey('genial'),
          onPressed: () => Navigator.pop(context, false),
          child: const Text(Textos.genial),
        ),
      ],
    );
  }
}

/// La primera vez: Sofía se presenta y pregunta cómo hablarte.
class Bienvenida extends StatelessWidget {
  const Bienvenida({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: OutlinedText(
                Textos.bienvenidaTitulo,
                style: tema.textTheme.displaySmall!.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Dibujo(
                'assets/personajes/caperucita_animada.webp',
                size: 180,
                icono: Icons.face,
              ),
            ),
            const SizedBox(height: 16),
            const Panel(
              child: Text(Textos.bienvenidaTexto, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            for (final (g, texto) in const [
              (Genero.chico, Textos.generoChico),
              (Genero.chica, Textos.generoChica),
              (Genero.neutro, Textos.generoNeutro),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton(
                  onPressed: () => c.elegirGenero(g),
                  child: Text(texto),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              Textos.basadoEn,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
            Text(
              Textos.versionLabel(appVersion),
              key: const ValueKey('version'),
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
