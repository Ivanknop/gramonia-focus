import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/sesion.dart';
import '../servicios/plataforma.dart';
import 'coleccion_pantalla.dart';
import 'controlador.dart';
import 'festejo_pantalla.dart';
import 'focus_pantalla.dart';
import 'gramonia_pantalla.dart';
import 'historias_pantalla.dart';
import 'pausa_pantalla.dart';
import 'perfil_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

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
      if (!mounted) return;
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
    // Que abajo quede el juego, y no otra pantalla que estaba abierta.
    final nav = Navigator.of(context)..popUntil((r) => r.isFirst);
    final que = await nav.push<EleccionPausa>(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => PausaPantalla(c: c, b: b),
      ),
    );
    if (!mounted) return;
    switch (que) {
      case EleccionPausa.pausar:
        await c.pausar();
      case EleccionPausa.suspender:
        await confirmarTerminar(context, c);
      case EleccionPausa.seguir || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nuevas = c.historiasNuevas;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // La casita queda siempre arriba, en todas las pestañas.
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: IconButton.filled(
                key: const ValueKey('ir-a-portada'),
                tooltip: Textos.irAPortada,
                icon: const Icon(Icons.home),
                onPressed: c.irAPortada,
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                sizing: StackFit.expand,
                children: [
                  FocusPantalla(c: c),
                  GramoniaPantalla(c: c),
                  ColeccionPantalla(c: c),
                  HistoriasPantalla(c: c),
                  PerfilPantalla(c: c),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: Textos.tabFocus,
          ),
          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: Textos.tabGramonia,
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: Textos.tabColeccion,
          ),
          // Si hay una parte nueva del cuento, la pestaña lo avisa.
          NavigationDestination(
            icon: Badge(
              key: const ValueKey('historias-novedad'),
              isLabelVisible: nuevas > 0,
              label: Text('$nuevas'),
              child: const Icon(Icons.auto_stories_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: nuevas > 0,
              label: Text('$nuevas'),
              child: const Icon(Icons.auto_stories),
            ),
            label: Textos.tabHistorias,
            tooltip: nuevas > 0 ? Textos.hayNovedad : null,
          ),
          const NavigationDestination(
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
      icon: const Dibujo(dibujoMagali, size: 96, icono: Icons.face),
      title: Text(
        titulo,
        textAlign: TextAlign.center,
        style: tema.textTheme.headlineSmall,
      ),
      actionsAlignment: MainAxisAlignment.center,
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

/// La primera vez: Magalí se presenta, pregunta cómo te llamás y cómo
/// hablarte, y después qué cuento querés empezar.
class Bienvenida extends StatefulWidget {
  const Bienvenida({super.key, required this.c});

  final Controlador c;

  @override
  State<Bienvenida> createState() => _BienvenidaState();
}

class _BienvenidaState extends State<Bienvenida> {
  final _nombre = TextEditingController();
  Genero? _genero;
  var _eligiendoCuento = false;

  Controlador get c => widget.c;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _aElegirCuento() {
    FocusScope.of(context).unfocus();
    setState(() => _eligiendoCuento = true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_eligiendoCuento,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) setState(() => _eligiendoCuento = false);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            key: ValueKey(_eligiendoCuento),
            padding: const EdgeInsets.all(24),
            children: _eligiendoCuento ? _cuentos(context) : _quien(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _quien(BuildContext context) {
    final tema = Theme.of(context);
    return [
      Center(
        child: OutlinedText(
          Textos.bienvenidaTitulo,
          style: tema.textTheme.displaySmall!.copyWith(color: Pastel.crema),
        ),
      ),
      const SizedBox(height: 16),
      const Center(child: Dibujo(dibujoMagali, size: 160, icono: Icons.face)),
      const SizedBox(height: 16),
      const Panel(
        child: Text(Textos.bienvenidaTexto, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 20),
      CampoNombre(
        key: const ValueKey('nombre'),
        controller: _nombre,
        etiqueta: Textos.tuNombre,
      ),
      const SizedBox(height: 16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final g in Genero.values)
            ChoiceChip(
              key: ValueKey('genero-${g.name}'),
              label: Text(Textos.genero(g)),
              selected: _genero == g,
              onSelected: (_) => setState(() => _genero = g),
            ),
        ],
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const ValueKey('bienvenida-seguir'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        onPressed: _genero == null ? null : _aElegirCuento,
        child: const Text(Textos.bienvenidaSeguir),
      ),
    ];
  }

  List<Widget> _cuentos(BuildContext context) {
    final tema = Theme.of(context);
    final nombre = _nombre.text.trim();
    return [
      if (nombre.isNotEmpty)
        Text(
          Textos.hola(nombre),
          textAlign: TextAlign.center,
          style: tema.textTheme.headlineSmall,
        ),
      const SizedBox(height: 8),
      Center(
        child: OutlinedText(
          Textos.queCuentoTitulo,
          style: tema.textTheme.headlineMedium!.copyWith(color: Pastel.crema),
        ),
      ),
      const SizedBox(height: 16),
      for (final a in c.motor.jugables(c.partida.inventario))
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Panel(
            child: Column(
              children: [
                if (c.motor.primerCuento(a.id)?.$2.imagen case final img?)
                  IlustracionCuento(img)
                else
                  Dibujo(a.imagen, size: 160),
                Text(
                  a.nombre,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(a.descripcion, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  key: ValueKey('cuento-${a.id}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: () => c.empezarPartida(
                    nombre: nombre,
                    genero: _genero!,
                    aventura: a,
                  ),
                  child: const Text(Textos.empezarCuento),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}
