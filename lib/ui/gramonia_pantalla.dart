import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/aventura.dart';
import '../logica/motor_aventuras.dart';
import 'controlador.dart';
import 'festejo_pantalla.dart';
import 'tema.dart';
import 'widgets.dart';

String textoEstado(EstadoAventura e) => switch (e) {
  EstadoAventura.noIniciada => Textos.estadoNoIniciada,
  EstadoAventura.disponible => Textos.estadoDisponible,
  EstadoAventura.enProgreso => Textos.estadoEnProgreso,
  EstadoAventura.completada => Textos.estadoCompletada,
};

/// Pestaña Gramonia: las aventuras y su progreso.
class GramoniaPantalla extends StatelessWidget {
  const GramoniaPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final inv = c.partida.inventario;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const TituloPestana(Textos.gramoniaTitulo),
              const SizedBox(height: 16),
              for (final a in c.motor.aventuras)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        abrirPantalla(context, AventuraPantalla(c: c, a: a)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Dibujo(
                              a.imagen,
                              size: 96,
                              apagado:
                                  c.motor.estado(a, inv) ==
                                  EstadoAventura.noIniciada,
                            ),
                          ),
                          Text(
                            a.nombre,
                            textAlign: TextAlign.center,
                            style: tema.textTheme.titleMedium,
                          ),
                          Text(
                            textoEstado(c.motor.estado(a, inv)),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Progreso(c.motor.progreso(a, inv)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Una aventura: historia, misiones con su progreso y personajes.
class AventuraPantalla extends StatelessWidget {
  const AventuraPantalla({super.key, required this.c, required this.a});

  final Controlador c;
  final Aventura a;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: TituloBarra(a.nombre)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final inv = c.partida.inventario;
          final estado = c.motor.estado(a, inv);
          final ahora = c.motor.jugable(a, inv) ? c.proxima?.$2.id : null;
          final misiones = [
            ...a.misiones.where((m) => !m.esFinal),
            ...a.misiones.where((m) => m.esFinal),
          ];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: Dibujo(a.imagen, size: 140)),
              const SizedBox(height: 8),
              Text(a.descripcion, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(
                '${Textos.cuentoDeOrigen}: ${a.cuentoDeOrigen}',
                style: tema.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Progreso(c.motor.progreso(a, inv), alto: 14),
              Text(textoEstado(estado), textAlign: TextAlign.center),
              if (estado == EstadoAventura.completada && a.festejo.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton.icon(
                    key: const ValueKey('ver-festejo'),
                    onPressed: () => abrirFestejo(context, c, a),
                    icon: const Icon(Icons.celebration),
                    label: const Text(Textos.verFestejo),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                Textos.misionesTitulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge,
              ),
              for (final m in misiones)
                _Mision(
                  c: c,
                  a: a,
                  m: m,
                  ahora: ahora == m.id,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Mision extends StatelessWidget {
  const _Mision({
    required this.c,
    required this.a,
    required this.m,
    required this.ahora,
  });

  final Controlador c;
  final Aventura a;
  final Mision m;

  /// Es la que se junta en la próxima sesión.
  final bool ahora;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final inv = c.partida.inventario;
    final hecho = c.motor.juntado(m, inv);
    final completa = c.motor.completa(m, inv);
    final o = a.objeto(m.objetoId);
    return Card(
      color: completa
          ? Pastel.menta
          : ahora
          ? Pastel.durazno
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Dibujo(
                o?.imagen,
                size: 64,
                apagado: hecho == 0,
                icono: Icons.cake_outlined,
              ),
            ),
            if (m.esFinal)
              Text(
                Textos.objetivoFinal,
                textAlign: TextAlign.center,
                style: tema.textTheme.labelMedium,
              ),
            Text(
              m.titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            Text(m.descripcion, textAlign: TextAlign.center),
            if (completa) const Center(child: Icon(Icons.check_circle)),
            const SizedBox(height: 8),
            Progreso(hecho / m.necesarios),
            Text(
              '${Textos.progresoMision(hecho, m.necesarios)} ${o?.nombrePlural ?? ''}',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
            if (m.referencia != null)
              Text(
                Textos.enElCuento(m.referencia!),
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            if (ahora)
              const Center(
                child: Chip(
                  avatar: Icon(Icons.auto_awesome),
                  label: Text(Textos.misionAhora),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
