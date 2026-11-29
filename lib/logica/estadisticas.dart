/// Estadísticas, calculadas a partir del historial y el inventario. No se
/// guardan aparte: así nunca quedan desparejas.
library;

import 'inventario.dart';
import 'motor_aventuras.dart';
import 'sesion.dart';

class Estadisticas {
  const Estadisticas({
    required this.focoTotalMs,
    required this.completadas,
    required this.interrumpidas,
    required this.objetosDistintos,
    required this.unidades,
    required this.aventurasIniciadas,
    required this.aventurasCompletadas,
    required this.progresoGeneral,
  });

  factory Estadisticas.de(
    List<Sesion> historial,
    Inventario inv,
    MotorAventuras motor,
    int ahora,
  ) {
    var foco = 0, completas = 0, cortadas = 0;
    for (final s in historial) {
      foco += s.focoHecho(ahora);
      switch (s.estado(ahora)) {
        case EstadoSesion.completada:
          completas++;
        case EstadoSesion.interrumpida:
          cortadas++;
        default:
          break;
      }
    }
    var iniciadas = 0, terminadas = 0;
    for (final a in motor.aventuras) {
      switch (motor.estado(a, inv)) {
        case EstadoAventura.enProgreso:
          iniciadas++;
        case EstadoAventura.completada:
          iniciadas++;
          terminadas++;
        default:
          break;
      }
    }
    return Estadisticas(
      focoTotalMs: foco,
      completadas: completas,
      interrumpidas: cortadas,
      objetosDistintos: inv.distintos,
      unidades: inv.total,
      aventurasIniciadas: iniciadas,
      aventurasCompletadas: terminadas,
      progresoGeneral: motor.progresoGeneral(inv),
    );
  }

  final int focoTotalMs;
  final int completadas;
  final int interrumpidas;
  final int objetosDistintos;
  final int unidades;
  final int aventurasIniciadas;
  final int aventurasCompletadas;
  final double progresoGeneral;
}
