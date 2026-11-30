import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import '../logica/genero.dart';
import 'controlador.dart';
import 'tema.dart';
import 'widgets.dart';

/// Pestaña Historias: cada aventura es un cuento en partes, que se abren al
/// avanzar.
class HistoriasPantalla extends StatelessWidget {
  const HistoriasPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final inv = c.partida.inventario;
        final abiertas = {
          for (final (_, h) in c.motor.historiasAbiertas(inv)) h.id,
        };
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: OutlinedText(
                  Textos.historiasTitulo,
                  style: tema.textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (abiertas.isEmpty)
                const Text(Textos.historiasVacias, textAlign: TextAlign.center),
              for (final a in c.motor.aventuras)
                // Una aventura que todavía no empezó no se muestra.
                if (a.historias.any((h) => abiertas.contains(h.id))) ...[
                  Text(
                    a.nombre,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.titleLarge,
                  ),
                  Text(
                    Textos.partesAbiertas(
                      a.historias.where((h) => abiertas.contains(h.id)).length,
                      a.historias.length,
                    ),
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  for (final (i, h) in a.historias.indexed)
                    _Parte(
                      key: ValueKey('parte-${h.id}'),
                      c: c,
                      a: a,
                      h: h,
                      numero: i + 1,
                      abierta: abiertas.contains(h.id),
                    ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        );
      },
    );
  }
}

/// Una parte del cuento. Cerrada, dice cómo se abre (sin adelantar nada).
class _Parte extends StatelessWidget {
  const _Parte({
    super.key,
    required this.c,
    required this.a,
    required this.h,
    required this.numero,
    required this.abierta,
  });

  final Controlador c;
  final Aventura a;
  final Historia h;
  final int numero;
  final bool abierta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nueva = abierta && !c.partida.historiasLeidas.contains(h.id);
    final mision = switch (h.desbloqueo) {
      AlCompletar(:final misionId) => a.mision(misionId)?.titulo,
      AlEmpezar() => null,
    };
    final contenido = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(abierta ? Icons.auto_stories : Icons.lock_outline),
          Text(
            Textos.parte(numero),
            textAlign: TextAlign.center,
            style: tema.textTheme.labelMedium,
          ),
          if (abierta)
            Text(
              h.titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            )
          else if (mision != null)
            Text(
              Textos.parteCerrada(mision),
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          if (nueva)
            const Center(child: Chip(label: Text(Textos.historiaNuevaMarca))),
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: abierta
          ? InkWell(
              onTap: () {
                c.marcarLeida(h.id);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HistoriaPantalla(c: c, a: a, h: h),
                  ),
                );
              },
              child: contenido,
            )
          : Opacity(opacity: 0.6, child: contenido),
    );
  }
}

/// Una historia, línea por línea: se toca para seguir.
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
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Muestra la línea siguiente y baja hasta ella.
  void _seguir() {
    setState(() => _vistas++);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lineas = widget.h.lineas;
    final todas = _vistas >= lineas.length;
    return Scaffold(
      appBar: AppBar(title: TituloBarra(widget.h.titulo)),
      body: GestureDetector(
        key: const ValueKey('cuento-tocar'),
        behavior: HitTestBehavior.opaque,
        onTap: todas ? null : _seguir,
        child: SizedBox.expand(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.h.imagen case final img?) IlustracionCuento(img),
                for (final l in lineas.take(_vistas))
                  GloboLinea(linea: l, a: widget.a, c: widget.c),
                const SizedBox(height: 16),
                Center(
                  child: todas
                      // Cada historia es una parte del cuento: FIN, solo en la
                      // última.
                      ? Text(
                          widget.h.id == widget.a.historias.last.id
                              ? Textos.fin
                              : Textos.continuara,
                          style: tema.textTheme.headlineSmall,
                        )
                      : Text(
                          Textos.tocaParaSeguir,
                          style: tema.textTheme.bodySmall,
                        ),
                ),
                if (todas && widget.alTerminar != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: FilledButton(
                      key: const ValueKey('cuento-seguir'),
                      onPressed: widget.alTerminar,
                      child: const Text(Textos.siguiente),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La imagen de un cuento, arriba y centrada.
class IlustracionCuento extends StatelessWidget {
  const IlustracionCuento(this.asset, {super.key});

  final String asset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          asset,
          height: 340,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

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
          ),
        ),
      );
    }
    final p = a.personaje(linea.quien);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Dibujo(p?.imagen, size: 56, icono: Icons.face),
          const SizedBox(width: 8),
          Expanded(
            child: Panel(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p != null)
                    Text(p.nombre, style: tema.textTheme.labelLarge),
                  Text(texto, style: tema.textTheme.bodyLarge),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
