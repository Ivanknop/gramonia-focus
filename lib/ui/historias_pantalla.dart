import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import '../logica/motor_aventuras.dart';
import 'coleccion_pantalla.dart';
import 'controlador.dart';
import 'hojas.dart';
import 'tema.dart';
import 'widgets.dart';

/// Pestaña Historias: cada aventura es un libro de cuentos, con una página
/// por parte. Las partes se abren al avanzar. Se ve el libro del capítulo
/// actual; los completos, en "Ver capítulos previos" (decidido por Iván,
/// 2026-12-27).
class HistoriasPantalla extends StatelessWidget {
  const HistoriasPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final abiertas = {
          for (final (_, h) in c.motor.historiasAbiertas(c.enJuego)) h.id,
        };
        final a = c.nivelActual;
        final previos = c.capitulosPrevios;
        final hayLibro = a.historias.any((h) => abiertas.contains(h.id));
        return FondoPastel(
          gradiente: Pastel.fondoCuentos,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const TituloPestana(Textos.historiasTitulo),
                const SizedBox(height: 12),
                if (hayLibro)
                  TapaLibro(c: c, a: a, abiertas: abiertas)
                else if (previos.isEmpty)
                  const Panel(
                    child: Text(
                      Textos.historiasVacias,
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (previos.isNotEmpty)
                  OutlinedButton.icon(
                    key: const ValueKey('capitulos-previos'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Pastel.tinta,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () =>
                        abrirPantalla(context, CapitulosPreviosPantalla(c: c)),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text(Textos.verCapitulosPrevios),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Los capítulos completos: el libro de cada uno, sus objetos y el botón
/// para rehacerlo.
class CapitulosPreviosPantalla extends StatelessWidget {
  const CapitulosPreviosPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TituloBarra(Textos.capitulosPreviosTitulo)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final abiertas = {
            for (final (_, h) in c.motor.historiasAbiertas(c.enJuego)) h.id,
          };
          return FondoPastel(
            gradiente: Pastel.fondoCuentos,
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    Textos.capitulosPreviosTexto,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  for (final a in c.capitulosPrevios) ...[
                    TapaLibro(c: c, a: a, abiertas: abiertas),
                    Panel(
                      child: ObjetosCapitulo(c: c, a: a),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pregunta antes de rehacer el capítulo y, si se elige que sí, vuelve a la
/// pantalla principal con el capítulo otra vez en juego.
Future<void> preguntarRehacer(
  BuildContext context,
  Controlador c,
  Aventura a,
) async {
  final si = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text(Textos.rehacerTitulo, textAlign: TextAlign.center),
      content: const Text(
        '${Textos.rehacerTexto} ${Textos.rehacerEspera}',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          key: const ValueKey('rehacer-no'),
          onPressed: () => Navigator.pop(context, false),
          child: const Text(Textos.rehacerNo),
        ),
        FilledButton(
          key: const ValueKey('rehacer-si'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text(Textos.rehacerSi),
        ),
      ],
    ),
  );
  if (si != true || !context.mounted) return;
  await c.rehacer(a);
  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
}

/// La tapa del libro de una aventura y su índice. Si está completa, se
/// puede rehacer.
class TapaLibro extends StatelessWidget {
  const TapaLibro({
    super.key,
    required this.c,
    required this.a,
    required this.abiertas,
  });

  final Controlador c;
  final Aventura a;
  final Set<String> abiertas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nuevas = a.historias
        .where((h) => abiertas.contains(h.id) && !c.leida(h.id))
        .length;
    final completa =
        c.motor.estado(a, c.partida.inventario) == EstadoAventura.completada;
    final rehaciendo = c.partida.repeticion?.aventuraId == a.id;
    final imagen = c.motor.primerCuento(a.id)?.$2.imagen ?? a.imagen;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (imagen != null) IlustracionCuento(imagen, alto: 200),
            Text(
              a.nombre,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge!.copyWith(color: Pastel.tinta),
            ),
            Text(
              Textos.partesAbiertas(
                a.historias.where((h) => abiertas.contains(h.id)).length,
                a.historias.length,
              ),
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
            if (nuevas > 0)
              const Center(
                child: Chip(
                  key: ValueKey('libro-novedad'),
                  avatar: Icon(Icons.auto_awesome),
                  label: Text(Textos.hayNovedad),
                  backgroundColor: Pastel.durazno,
                  side: BorderSide.none,
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: ValueKey('libro-${a.id}'),
              style: FilledButton.styleFrom(
                backgroundColor: Pastel.duraznoVivo,
                foregroundColor: Pastel.tinta,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => abrirLibro(context, c, a),
              icon: const Icon(Icons.menu_book),
              label: const Text(Textos.abrirLibro),
            ),
            const SizedBox(height: 8),
            // El índice: las partes abiertas llevan a su página.
            for (final (i, h) in a.historias.indexed)
              _Indice(
                key: ValueKey('parte-${h.id}'),
                c: c,
                a: a,
                h: h,
                numero: i + 1,
                abierta: abiertas.contains(h.id),
                nueva: abiertas.contains(h.id) && !c.leida(h.id),
              ),
            if (rehaciendo)
              const Center(
                child: Chip(
                  key: ValueKey('rehaciendo'),
                  avatar: Icon(Icons.replay),
                  label: Text(Textos.rehaciendo),
                  backgroundColor: Pastel.menta,
                  side: BorderSide.none,
                ),
              )
            else if (completa) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: ValueKey('rehacer-${a.id}'),
                style: OutlinedButton.styleFrom(foregroundColor: Pastel.tinta),
                onPressed: c.puedeRehacer(a)
                    ? () => preguntarRehacer(context, c, a)
                    : null,
                icon: const Icon(Icons.replay),
                label: const Text(Textos.rehacer),
              ),
              if (!c.puedeRehacer(a))
                Text(
                  c.sesion != null
                      ? Textos.rehacerSinSesion
                      : Textos.rehacerDespues,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Indice extends StatelessWidget {
  const _Indice({
    super.key,
    required this.c,
    required this.a,
    required this.h,
    required this.numero,
    required this.abierta,
    required this.nueva,
  });

  final Controlador c;
  final Aventura a;
  final Historia h;
  final int numero;
  final bool abierta;
  final bool nueva;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListTile(
      dense: true,
      enabled: abierta,
      leading: CircleAvatar(
        backgroundColor: abierta
            ? Pastel.globos[(numero - 1) % Pastel.globos.length]
            : Pastel.arena,
        foregroundColor: Pastel.tinta,
        child: abierta
            ? Text('$numero')
            : const Icon(Icons.lock_outline, size: 18),
      ),
      title: Text(
        abierta ? h.titulo : Textos.parte(numero),
        style: tema.textTheme.titleSmall,
      ),
      trailing: nueva
          ? const Chip(
              label: Text(Textos.historiaNuevaMarca),
              backgroundColor: Pastel.durazno,
              side: BorderSide.none,
            )
          : null,
      onTap: abierta ? () => abrirLibro(context, c, a, historia: h.id) : null,
    );
  }
}

/// Abre el libro en la parte [historia]; si no, en la primera nueva (o en
/// la primera).
Future<void> abrirLibro(
  BuildContext context,
  Controlador c,
  Aventura a, {
  String? historia,
}) => abrirPantalla(context, LibroPantalla(c: c, a: a, historia: historia));

/// El libro de cuentos de una aventura: una página por parte abierta.
class LibroPantalla extends StatefulWidget {
  const LibroPantalla({
    super.key,
    required this.c,
    required this.a,
    this.historia,
  });

  final Controlador c;
  final Aventura a;
  final String? historia;

  @override
  State<LibroPantalla> createState() => _LibroPantallaState();
}

class _LibroPantallaState extends State<LibroPantalla> {
  final _hojas = GlobalKey<HojasState>();

  /// Las leídas al abrir el libro: esas se muestran enteras; las nuevas, de
  /// a una línea.
  late final Set<String> _leidasAntes = {
    for (final h in widget.a.historias)
      if (widget.c.leida(h.id)) h.id,
  };

  /// Cuántas líneas se ven de cada parte.
  final _vistas = <String, int>{};

  late final List<Historia> _abiertas = [
    for (final h in widget.a.historias)
      if (widget.c.motor.historiaAbierta(widget.a, h, widget.c.enJuego)) h,
  ];

  late var _pagina = () {
    final pedida = _abiertas.indexWhere((h) => h.id == widget.historia);
    if (pedida >= 0) return pedida;
    final nueva = _abiertas.indexWhere((h) => !_leidasAntes.contains(h.id));
    return nueva >= 0 ? nueva : 0;
  }();

  int get _cantidad => _abiertas.length;

  @override
  void initState() {
    super.initState();
    // Después del primer cuadro: marcarla avisa a las otras pantallas.
    WidgetsBinding.instance.addPostFrameCallback((_) => _marcar(_pagina));
  }

  void _marcar(int i) {
    if (i < _abiertas.length) widget.c.marcarLeida(_abiertas[i].id);
  }

  int _vistasDe(Historia h) => _vistas.putIfAbsent(
    h.id,
    () => _leidasAntes.contains(h.id) ? h.lineas.length : 1,
  );

  void _seguir(Historia h) {
    if (_vistasDe(h) < h.lineas.length) {
      setState(() => _vistas[h.id] = _vistasDe(h) + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: TituloBarra(widget.a.nombre)),
      body: FondoPastel(
        gradiente: Pastel.fondoCuentos,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Hojas(
                    key: _hojas,
                    cantidad: _cantidad,
                    actual: _pagina,
                    alCambiar: (i) {
                      setState(() => _pagina = i);
                      _marcar(i);
                    },
                    pagina: (context, i) => PaginaCuento(
                      key: ValueKey('pagina-${_abiertas[i].id}'),
                      c: widget.c,
                      a: widget.a,
                      h: _abiertas[i],
                      numero: widget.a.historias.indexOf(_abiertas[i]) + 1,
                      vistas: _vistasDe(_abiertas[i]),
                      alTocar: () => _seguir(_abiertas[i]),
                      hayMas: i < _cantidad - 1,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    key: const ValueKey('pagina-anterior'),
                    tooltip: Textos.volverPagina,
                    onPressed: _pagina > 0
                        ? () => _hojas.currentState?.anterior()
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    '${_pagina + 1} / $_cantidad',
                    style: tema.textTheme.titleSmall,
                  ),
                  IconButton(
                    key: const ValueKey('pagina-siguiente'),
                    tooltip: Textos.pasarPagina,
                    onPressed: _pagina < _cantidad - 1
                        ? () => _hojas.currentState?.siguiente()
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La hoja de papel de una página.
class _Papel extends StatelessWidget {
  const _Papel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Pastel.papel,
      borderRadius: const BorderRadius.horizontal(
        left: Radius.circular(6),
        right: Radius.circular(18),
      ),
      border: Border.all(color: Pastel.arenaOscura, width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 8,
          offset: Offset(2, 3),
        ),
      ],
    ),
    child: child,
  );
}

/// Una parte del cuento en su página: se toca para ver la línea siguiente.
class PaginaCuento extends StatefulWidget {
  const PaginaCuento({
    super.key,
    required this.c,
    required this.a,
    required this.h,
    required this.numero,
    required this.vistas,
    required this.alTocar,
    required this.hayMas,
    this.alTerminar,
  });

  final Controlador c;
  final Aventura a;
  final Historia h;
  final int numero;

  /// Cuántas líneas se ven.
  final int vistas;
  final VoidCallback alTocar;

  /// Si después hay otra página (para invitar a pasar la hoja).
  final bool hayMas;

  /// Si está, al final aparece un botón para seguir (el primer cuento).
  final VoidCallback? alTerminar;

  @override
  State<PaginaCuento> createState() => _PaginaCuentoState();
}

class _PaginaCuentoState extends State<PaginaCuento> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PaginaCuento old) {
    super.didUpdateWidget(old);
    // Apareció una línea nueva: se baja hasta ella.
    if (widget.vistas > old.vistas) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final h = widget.h;
    final todas = widget.vistas >= h.lineas.length;
    final fin = h.id == widget.a.historias.last.id;
    final chico = tema.textTheme.bodySmall!.copyWith(color: Pastel.tinta);
    return _Papel(
      child: GestureDetector(
        key: const ValueKey('cuento-tocar'),
        behavior: HitTestBehavior.opaque,
        onTap: todas ? null : widget.alTocar,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Textos.parte(widget.numero),
                textAlign: TextAlign.center,
                style: tema.textTheme.labelMedium!.copyWith(
                  color: Pastel.tinta,
                ),
              ),
              Center(
                child: OutlinedText(
                  h.titulo,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineSmall!.copyWith(
                    color: Pastel.duraznoVivo,
                  ),
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 8),
              if (h.imagen case final img?) IlustracionCuento(img, alto: 240),
              for (final l in h.lineas.take(widget.vistas))
                GloboLinea(linea: l, a: widget.a, c: widget.c),
              const SizedBox(height: 16),
              if (!todas)
                Text(
                  Textos.tocaParaSeguir,
                  textAlign: TextAlign.center,
                  style: chico,
                )
              else ...[
                Center(
                  child: Text(
                    // Cada historia es una parte del cuento: FIN, solo en la
                    // última.
                    fin ? Textos.fin : Textos.continuara,
                    style: tema.textTheme.headlineSmall!.copyWith(
                      color: Pastel.tinta,
                    ),
                  ),
                ),
                if (widget.hayMas && widget.alTerminar == null)
                  Text(
                    Textos.correLaHoja,
                    textAlign: TextAlign.center,
                    style: chico,
                  ),
              ],
              if (todas && widget.alTerminar != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: FilledButton(
                    key: const ValueKey('cuento-seguir'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Pastel.duraznoVivo,
                      foregroundColor: Pastel.tinta,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: widget.alTerminar,
                    child: const Text(Textos.siguiente),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Una sola parte, como página de libro: el primer cuento, antes de jugar.
class HistoriaPantalla extends StatefulWidget {
  const HistoriaPantalla({
    super.key,
    required this.c,
    required this.a,
    required this.h,
    this.alTerminar,
  });

  final Controlador c;
  final Aventura a;
  final Historia h;

  /// Si está, al final aparece un botón para seguir (el primer cuento).
  final VoidCallback? alTerminar;

  @override
  State<HistoriaPantalla> createState() => _HistoriaPantallaState();
}

class _HistoriaPantallaState extends State<HistoriaPantalla> {
  var _vistas = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TituloBarra(widget.a.nombre)),
      body: FondoPastel(
        gradiente: Pastel.fondoCuentos,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: PaginaCuento(
              c: widget.c,
              a: widget.a,
              h: widget.h,
              numero: widget.a.historias.indexOf(widget.h) + 1,
              vistas: _vistas,
              alTocar: () => setState(() => _vistas++),
              hayMas: false,
              alTerminar: widget.alTerminar,
            ),
          ),
        ),
      ),
    );
  }
}

/// La imagen de un cuento, arriba y centrada.
class IlustracionCuento extends StatelessWidget {
  const IlustracionCuento(this.asset, {super.key, this.alto = 340});

  final String asset;
  final double alto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          asset,
          height: alto,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

/// Una línea del cuento: la narración en cursiva, y cada personaje con su
/// globo de un color pastel.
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
          textAlign: TextAlign.center,
          style: tema.textTheme.bodyLarge!.copyWith(
            fontStyle: FontStyle.italic,
            color: Pastel.tinta,
          ),
        ),
      );
    }
    final p = a.personaje(linea.quien);
    final i = a.personajes.indexWhere((x) => x.id == linea.quien);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Dibujo(p?.imagen, size: 56, icono: Icons.face),
          const SizedBox(width: 8),
          Expanded(
            child: Panel(
              color: Pastel.globos[(i < 0 ? 0 : i) % Pastel.globos.length],
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p != null)
                    Text(
                      p.nombre,
                      style: tema.textTheme.labelLarge!.copyWith(
                        color: Pastel.tinta,
                      ),
                    ),
                  Text(
                    texto,
                    style: tema.textTheme.bodyLarge!.copyWith(
                      color: Pastel.tinta,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
