import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import 'controlador.dart';
import 'widgets.dart';

/// Pestaña Colección: todo lo juntado, de todas las aventuras.
class ColeccionPantalla extends StatelessWidget {
  const ColeccionPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final inv = c.partida.inventario;
        return SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const TituloPestana(Textos.coleccionTitulo),
                      if (inv.total == 0)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                            Textos.coleccionVacia,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              for (final a in c.motor.aventuras) ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Text(
                          a.nombre,
                          textAlign: TextAlign.center,
                          style: tema.textTheme.titleMedium,
                        ),
                        if (a.nombreTotal case final nombre?)
                          Text(
                            Textos.totalReunido(
                              nombre,
                              c.motor.unidades(a, inv),
                            ),
                            key: ValueKey('total-${a.id}'),
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    // Wrap y no grilla: la última fila también va centrada.
                    child: LayoutBuilder(
                      builder: (context, caja) {
                        final ancho = (caja.maxWidth - 16) / 3 - 0.1;
                        Widget casilla(Widget w) => SizedBox(
                          width: ancho,
                          height: ancho / 0.8,
                          child: w,
                        );
                        return Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final o in a.objetos)
                              casilla(
                                _Casilla(
                                  objeto: o,
                                  cantidad: inv.cantidad(o.id),
                                  onTap: () => _detalle(context, a, o),
                                ),
                              ),
                            // El premio final: aparece al completar la
                            // aventura.
                            if (a.premio case final p?)
                              casilla(
                                _Casilla(
                                  key: const ValueKey('premio'),
                                  objeto: p,
                                  cantidad:
                                      c.motor.fechaCompletada(a, inv) == null
                                      ? 0
                                      : 1,
                                  onTap: () =>
                                      _detalle(context, a, p, premio: true),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _detalle(
    BuildContext context,
    Aventura a,
    Objeto o, {
    bool premio = false,
  }) {
    final inv = c.partida.inventario;
    final completada = c.motor.fechaCompletada(a, inv);
    final n = premio ? (completada == null ? 0 : 1) : inv.cantidad(o.id);
    final primera = premio ? completada : inv.primeraVez(o.id);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Dibujo(
          o.imagen,
          size: 96,
          apagado: n == 0,
          icono: Icons.cake_outlined,
        ),
        title: Text(o.nombrePlural, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (premio)
              const Text(Textos.premioFinal, textAlign: TextAlign.center),
            Text(o.descripcion, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              n == 0 ? Textos.todaviaNo : Textos.tenes(n),
              textAlign: TextAlign.center,
            ),
            if (primera != null)
              Text(
                Textos.conseguidoEl(
                  Textos.fecha(DateTime.fromMillisecondsSinceEpoch(primera)),
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(Textos.genial),
          ),
        ],
      ),
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({
    super.key,
    required this.objeto,
    required this.cantidad,
    required this.onTap,
  });

  final Objeto objeto;
  final int cantidad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Si el nombre ocupa dos líneas, el dibujo se achica.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Dibujo(
                    objeto.imagen,
                    size: 56,
                    apagado: cantidad == 0,
                    icono: Icons.cake_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                objeto.nombrePlural,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall,
              ),
              Text('×$cantidad', style: tema.textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
