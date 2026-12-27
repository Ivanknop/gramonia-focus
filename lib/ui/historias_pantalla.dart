import 'dart:math' as math;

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

/// El libro de cuentos de una aventura, con las partes abiertas.
class LibroPantalla extends StatelessWidget {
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: TituloBarra(a.nombre)),
    body: FondoPastel(
      gradiente: Pastel.fondoCuentos,
      child: SafeArea(
        child: LibroCuento(
          c: c,
          a: a,
          historias: [
            for (final h in a.historias)
              if (c.motor.historiaAbierta(a, h, c.enJuego)) h,
          ],
          inicio: historia,
          alVer: (h) => c.marcarLeida(h.id),
        ),
      ),
    ),
  );
}

/// Una sola parte, como libro: el primer cuento, antes de jugar.
class HistoriaPantalla extends StatelessWidget {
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

  /// Si está, al final aparece un botón para seguir.
  final VoidCallback? alTerminar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: TituloBarra(a.nombre)),
    body: FondoPastel(
      gradiente: Pastel.fondoCuentos,
      child: SafeArea(
        child: LibroCuento(
          c: c,
          a: a,
          historias: [h],
          nuevas: true,
          alTerminar: alTerminar,
        ),
      ),
    ),
  );
}

/// Una hoja del libro: un pedazo de una parte del cuento, el que entra en la
/// pantalla sin bajar.
class Hoja {
  const Hoja(this.h, this.desde, this.hasta);

  final Historia h;

  /// Las líneas de la parte que van en esta hoja: de [desde] a [hasta]
  /// (sin incluirla).
  final int desde;
  final int hasta;

  bool get primera => desde == 0;
  bool get ultima => hasta >= h.lineas.length;
}

/// Reparte las partes en hojas que entren en [alto] sin bajar. [linea] dice
/// cuánto ocupa cada línea; [cabecera], el título (y la ilustración) de la
/// primera hoja de cada parte; [sigue], el encabezado de las demás. Abajo,
/// cada hoja deja [pie] (el aviso de tocar) y la última de cada parte,
/// [pieFinal] (el "Continuará…" o el FIN). Cada hoja
/// lleva al menos una línea, y las líneas de una parte se reparten parejo
/// entre sus hojas (para que no quede una sola línea en la última).
List<Hoja> paginar(
  List<Historia> partes, {
  required double alto,
  required double Function(Linea) linea,
  required double Function(Historia) cabecera,
  required double sigue,
  required double pie,
  required double pieFinal,
}) {
  List<Hoja> repartir(Historia h, double tope) {
    final r = <Hoja>[];
    var desde = 0;
    while (desde < h.lineas.length) {
      var usado = desde == 0 ? cabecera(h) : sigue;
      var hasta = desde;
      while (hasta < h.lineas.length) {
        final abajo = hasta == h.lineas.length - 1 ? pieFinal : pie;
        final n = linea(h.lineas[hasta]);
        if (hasta > desde && usado + n + abajo > tope) break;
        usado += n;
        hasta++;
      }
      r.add(Hoja(h, desde, hasta));
      desde = hasta;
    }
    return r;
  }

  final hojas = <Hoja>[];
  for (final h in partes) {
    final justas = repartir(h, alto);
    // El tope más bajo que da la misma cantidad de hojas: así quedan
    // parejas.
    var (abajo, arriba) = (0.0, alto);
    for (var i = 0; i < 24 && justas.length > 1; i++) {
      final medio = (abajo + arriba) / 2;
      if (repartir(h, medio).length <= justas.length) {
        arriba = medio;
      } else {
        abajo = medio;
      }
    }
    hojas.addAll(justas.length > 1 ? repartir(h, arriba) : justas);
  }
  return hojas;
}

/// Un libro de cuentos: cada parte se reparte en hojas que entran en la
/// pantalla. Las partes nuevas se leen tocando, de a una línea; cuando la
/// hoja se llena, tocar la pasa (decidido por Iván, 2026-12-27). Las hojas
/// también se pasan corriéndolas desde la esquina.
class LibroCuento extends StatefulWidget {
  const LibroCuento({
    super.key,
    required this.c,
    required this.a,
    required this.historias,
    this.inicio,
    this.alVer,
    this.alTerminar,
    this.nuevas = false,
  });

  final Controlador c;
  final Aventura a;
  final List<Historia> historias;

  /// En qué parte abre. Null: en la primera nueva (o en la primera).
  final String? inicio;

  /// Cuando se ve una parte (para marcarla leída).
  final ValueChanged<Historia>? alVer;

  /// Si está, en la última hoja, leída entera, aparece el botón de seguir.
  final VoidCallback? alTerminar;

  /// Todas se leen como nuevas (el primer cuento y el festejo).
  final bool nuevas;

  @override
  State<LibroCuento> createState() => _LibroCuentoState();
}

class _LibroCuentoState extends State<LibroCuento> {
  final _hojas = GlobalKey<HojasState>();

  /// Las leídas al abrir el libro: esas se ven enteras; las nuevas, de a una
  /// línea.
  late final Set<String> _leidasAntes = widget.nuevas
      ? const {}
      : {
          for (final h in widget.historias)
            if (widget.c.leida(h.id)) h.id,
        };

  /// Cuántas líneas se ven de cada parte.
  final _vistas = <String, int>{};

  List<Hoja> _paginas = const [];
  Size? _tam;

  /// La hoja que se ve (Hojas la cambia al pasarla).
  var _pagina = 0;

  /// Dónde estaba la hoja que se ve, para no perderla si cambia el tamaño.
  (String, int)? _ancla;

  int _vistasDe(Historia h) => _vistas.putIfAbsent(
    h.id,
    () => _leidasAntes.contains(h.id) ? h.lineas.length : 1,
  );

  void _armar(Size tam, TextScaler escala, ThemeData tema) {
    if (tam == _tam) return;
    _tam = tam;
    // Lo que ocupa cada cosa, medido con las letras de la hoja
    // (ver _HojaCuento y GloboLinea).
    final ancho = tam.width - 36 - 3;
    final genero = widget.c.partida.genero;
    double medir(String t, TextStyle? st, double w, {bool centro = false}) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: st),
        textAlign: centro ? TextAlign.center : TextAlign.start,
        textDirection: TextDirection.ltr,
        textScaler: escala,
      )..layout(maxWidth: w);
      final alto = tp.height;
      tp.dispose();
      return alto;
    }

    final cuerpo = tema.textTheme.bodyLarge;
    final etiqueta = medir('Parte 1', tema.textTheme.labelMedium, ancho);
    final chico = medir(Textos.correLaHoja, tema.textTheme.bodySmall, ancho);
    double linea(Linea l) {
      final t = conGenero(l.texto, genero);
      if (l.quien == Linea.narracion) {
        return medir(
              t,
              cuerpo?.copyWith(fontStyle: FontStyle.italic),
              ancho,
              centro: true,
            ) +
            16;
      }
      final w = ancho - 56 - 8 - 24;
      final nombre = widget.a.personaje(l.quien)?.nombre;
      final texto =
          24 +
          (nombre == null ? 0 : medir(nombre, tema.textTheme.labelLarge, w)) +
          medir(t, cuerpo, w);
      return math.max(56.0, texto) + 12;
    }

    double cabecera(Historia h) =>
        etiqueta +
        medir(h.titulo, tema.textTheme.headlineSmall, ancho, centro: true) +
        8 +
        (h.imagen == null ? 0 : 252);

    _paginas = paginar(
      widget.historias,
      alto: tam.height - 16 - 24 - 3,
      linea: linea,
      cabecera: cabecera,
      sigue: etiqueta,
      // El aviso de abajo; al final de la parte, el FIN y, si hay, el botón.
      pie: 16 + chico,
      pieFinal:
          16 +
          medir(Textos.fin, tema.textTheme.headlineSmall, ancho) +
          chico +
          (widget.alTerminar == null ? 0 : 68),
    );
    final ancla = _ancla;
    if (ancla == null) {
      // La primera vez: la parte pedida, o la primera nueva.
      var i = _paginas.indexWhere((p) => p.primera && p.h.id == widget.inicio);
      if (i < 0) {
        i = _paginas.indexWhere((p) => !_leidasAntes.contains(p.h.id));
      }
      _pagina = i < 0 ? 0 : i;
      WidgetsBinding.instance.addPostFrameCallback((_) => _ver(_pagina));
    } else {
      final i = _paginas.indexWhere(
        (p) => p.h.id == ancla.$1 && p.desde <= ancla.$2 && ancla.$2 < p.hasta,
      );
      _pagina = i < 0 ? 0 : i;
    }
    _anclar();
    // Las hojas se arman al medir, después de dibujar el contador: se
    // vuelve a dibujar con la cantidad nueva.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _anclar() {
    if (_pagina < _paginas.length) {
      _ancla = (_paginas[_pagina].h.id, _paginas[_pagina].desde);
    }
  }

  /// Llega a una hoja: se ve al menos su primera línea, y la parte cuenta
  /// como vista.
  void _ver(int i) {
    if (!mounted || i >= _paginas.length) return;
    final p = _paginas[i];
    if (_vistasDe(p.h) <= p.desde) {
      setState(() => _vistas[p.h.id] = p.desde + 1);
    }
    widget.alVer?.call(p.h);
  }

  /// Tocar: la línea que sigue; si la hoja ya está completa, la hoja que
  /// sigue.
  void _tocar() {
    final p = _paginas[_pagina];
    if (_vistasDe(p.h) < p.hasta) {
      setState(() => _vistas[p.h.id] = _vistasDe(p.h) + 1);
    } else {
      _hojas.currentState?.siguiente();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final escala = MediaQuery.textScalerOf(context);
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: LayoutBuilder(
              builder: (context, box) {
                _armar(box.biggest, escala, tema);
                return Hojas(
                  key: _hojas,
                  cantidad: _paginas.length,
                  actual: _pagina,
                  alCambiar: (i) {
                    setState(() => _pagina = i);
                    _anclar();
                    _ver(i);
                  },
                  pagina: (context, i) {
                    final p = _paginas[i];
                    final ultimaDelLibro = i == _paginas.length - 1;
                    return _HojaCuento(
                      key: ValueKey('pagina-${p.h.id}-${p.desde}'),
                      c: widget.c,
                      a: widget.a,
                      hoja: p,
                      vistas: _vistasDe(p.h).clamp(p.desde, p.hasta),
                      alTocar: _tocar,
                      hayMas: !ultimaDelLibro,
                      alTerminar: ultimaDelLibro ? widget.alTerminar : null,
                    );
                  },
                );
              },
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
              '${_pagina + 1} / ${_paginas.length}',
              style: tema.textTheme.titleSmall,
            ),
            IconButton(
              key: const ValueKey('pagina-siguiente'),
              tooltip: Textos.pasarPagina,
              onPressed: _pagina < _paginas.length - 1
                  ? () => _hojas.currentState?.siguiente()
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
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

/// Una hoja del libro: se toca para ver la línea siguiente o pasar la hoja.
class _HojaCuento extends StatelessWidget {
  const _HojaCuento({
    super.key,
    required this.c,
    required this.a,
    required this.hoja,
    required this.vistas,
    required this.alTocar,
    required this.hayMas,
    this.alTerminar,
  });

  final Controlador c;
  final Aventura a;
  final Hoja hoja;

  /// Hasta qué línea de la parte se ve.
  final int vistas;
  final VoidCallback alTocar;

  /// Si después hay otra hoja.
  final bool hayMas;
  final VoidCallback? alTerminar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final h = hoja.h;
    final completa = vistas >= hoja.hasta;
    final fin = h.id == a.historias.last.id;
    final chico = tema.textTheme.bodySmall!.copyWith(color: Pastel.tinta);
    final numero = a.historias.indexOf(h) + 1;
    return _Papel(
      child: GestureDetector(
        key: const ValueKey('cuento-tocar'),
        behavior: HitTestBehavior.opaque,
        // Siempre con toque (al final no hace nada): sin él, un toque se
        // tomaría como un arrastre cortito y pasaría la hoja para atrás.
        onTap: alTocar,
        // Por si en un celular muy chico no entra: se puede bajar igual.
        child: SingleChildScrollView(
          key: const ValueKey('hoja-scroll'),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Textos.parte(numero),
                textAlign: TextAlign.center,
                style: tema.textTheme.labelMedium!.copyWith(
                  color: Pastel.tinta,
                ),
              ),
              if (hoja.primera) ...[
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
              ],
              for (final l in h.lineas.sublist(hoja.desde, vistas))
                GloboLinea(linea: l, a: a, c: c),
              const SizedBox(height: 16),
              if (!completa)
                Text(
                  Textos.tocaParaSeguir,
                  textAlign: TextAlign.center,
                  style: chico,
                )
              else if (!hoja.ultima)
                Text(
                  Textos.tocaParaPasar,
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
                if (hayMas)
                  Text(
                    Textos.correLaHoja,
                    textAlign: TextAlign.center,
                    style: chico,
                  ),
              ],
              if (completa && alTerminar != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: FilledButton(
                    key: const ValueKey('cuento-seguir'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Pastel.duraznoVivo,
                      foregroundColor: Pastel.tinta,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: alTerminar,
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
