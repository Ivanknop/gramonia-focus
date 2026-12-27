/// Motor de aventuras y recompensas: progreso, estados y reparto de lo que
/// da cada sesión. Todo se calcula a partir del inventario.
library;

import 'dart:math' as math;

import 'aventura.dart';
import 'inventario.dart';
import 'sesion.dart';

/// Estados de una aventura.
///
/// - [noIniciada]: todavía no se puede jugar (falta completar otra antes).
/// - [disponible]: se puede jugar y todavía no tiene nada juntado.
/// - [enProgreso]: ya tiene algo juntado.
/// - [completada]: todas sus misiones están completas.
enum EstadoAventura { noIniciada, disponible, enProgreso, completada }

class MotorAventuras {
  const MotorAventuras(this.aventuras);

  /// En el orden en que se muestran (configurable en `lib/data/aventuras.dart`).
  final List<Aventura> aventuras;

  Aventura? aventura(String? id) {
    for (final a in aventuras) {
      if (a.id == id) return a;
    }
    return null;
  }

  // ── Misiones ───────────────────────────────────────────────────────────

  /// Cuánto se juntó para la misión (nunca más de lo necesario).
  int juntado(Mision m, Inventario inv) =>
      math.min(inv.cantidad(m.objetoId), m.necesarios);

  bool completa(Mision m, Inventario inv) => juntado(m, inv) >= m.necesarios;

  /// Se puede jugar: las misiones que pide antes están completas.
  bool misionDisponible(Aventura a, Mision m, Inventario inv) =>
      m.requiere.every((id) {
        final r = a.mision(id);
        return r == null || completa(r, inv);
      });

  /// Misiones que se pueden elegir ahora (disponibles y sin completar).
  List<Mision> elegibles(Aventura a, Inventario inv) => [
    for (final m in a.misiones)
      if (misionDisponible(a, m, inv) && !completa(m, inv)) m,
  ];

  // ── Aventuras ──────────────────────────────────────────────────────────

  EstadoAventura estado(Aventura a, Inventario inv) {
    if (a.misiones.every((m) => completa(m, inv))) {
      return EstadoAventura.completada;
    }
    final abierta = a.requiere.every((id) {
      final r = aventura(id);
      return r == null || estado(r, inv) == EstadoAventura.completada;
    });
    if (!abierta) return EstadoAventura.noIniciada;
    final algo = a.misiones.any((m) => inv.cantidad(m.objetoId) > 0);
    return algo ? EstadoAventura.enProgreso : EstadoAventura.disponible;
  }

  /// Progreso de 0 a 1: unidades juntadas sobre unidades necesarias.
  double progreso(Aventura a, Inventario inv) => _progreso([a], inv);

  /// Progreso de todas las aventuras juntas, de 0 a 1.
  double progresoGeneral(Inventario inv) => _progreso(aventuras, inv);

  double _progreso(List<Aventura> cuales, Inventario inv) {
    final (hecho, total) = _unidades(cuales, inv);
    return total == 0 ? 0 : hecho / total;
  }

  /// Unidades juntadas y necesarias de la aventura (para el total reunido).
  (int, int) unidades(Aventura a, Inventario inv) => _unidades([a], inv);

  (int, int) _unidades(List<Aventura> cuales, Inventario inv) {
    var hecho = 0, total = 0;
    for (final m in cuales.expand((a) => a.misiones)) {
      hecho += juntado(m, inv);
      total += m.necesarios;
    }
    return (hecho, total);
  }

  /// Cuándo se completó la aventura: la fecha de la recompensa que terminó
  /// su última misión. Null si no está completa.
  int? fechaCompletada(Aventura a, Inventario inv) {
    if (estado(a, inv) != EstadoAventura.completada) return null;
    int? f;
    for (final o in inv.registro) {
      if (o.aventuraId == a.id && (f == null || o.fecha > f)) f = o.fecha;
    }
    return f;
  }

  /// Minutos de concentración que pide la aventura completa, más o menos:
  /// con cada bloque en el medio de su rango (lo que da es al azar).
  int minutosEstimados(Aventura a) {
    var bloques = 0;
    for (final m in a.misiones) {
      final (minimo, maximo) = a.recompensa.rango(m.necesarios);
      bloques += (m.necesarios * 2 / (minimo + maximo)).ceil();
    }
    return bloques * a.recompensa.minutosPorBloque;
  }

  /// La aventura y misión que se proponen para la próxima sesión: la elegida
  /// si todavía se puede, si no la primera que se pueda jugar.
  (Aventura, Mision)? sugerida(
    Inventario inv, {
    String? aventuraId,
    String? misionId,
  }) {
    final elegida = aventura(aventuraId);
    if (elegida != null && jugable(elegida, inv)) {
      final libres = elegibles(elegida, inv);
      for (final m in libres) {
        if (m.id == misionId) return (elegida, m);
      }
      if (libres.isNotEmpty) return (elegida, libres.first);
    }
    for (final a in aventuras) {
      if (!jugable(a, inv)) continue;
      final libres = elegibles(a, inv);
      if (libres.isNotEmpty) return (a, libres.first);
    }
    return null;
  }

  /// Las aventuras que se pueden jugar ahora.
  List<Aventura> jugables(Inventario inv) => [
    for (final a in aventuras)
      if (jugable(a, inv)) a,
  ];

  /// Se puede jugar ahora: abierta y sin completar.
  bool jugable(Aventura a, Inventario inv) {
    final e = estado(a, inv);
    return e == EstadoAventura.disponible || e == EstadoAventura.enProgreso;
  }

  // ── Rehacer ────────────────────────────────────────────────────────────

  /// Se puede rehacer: está completa y no hay otra aventura a medias
  /// (decidido por Iván, 2026-12-27).
  bool puedeRehacer(Aventura a, Inventario inv) =>
      estado(a, inv) == EstadoAventura.completada &&
      !aventuras.any((x) => estado(x, inv) == EstadoAventura.enProgreso);

  /// La vuelta que sigue de la aventura.
  Vuelta nuevaVuelta(Aventura a, Inventario inv) =>
      Vuelta(a.id, inv.ultimaVuelta(a.id) + 1);

  // ── Recompensas ────────────────────────────────────────────────────────

  /// Lo que da una sesión terminada. Va a la misión elegida; si sobra, a las
  /// siguientes misiones que se puedan jugar de la misma aventura. Una sesión
  /// en curso, cancelada, suspendida o que ya dio recompensa, no
  /// da nada.
  List<Otorgamiento> recompensas(Sesion s, Inventario inv, int ahora) {
    final estado = s.estado(ahora);
    if (!estado.terminada || s.sinPremio || inv.yaRecibida(s.id)) {
      return const [];
    }
    final sugerencia = sugerida(
      inv,
      aventuraId: s.aventuraId,
      misionId: s.misionId,
    );
    if (sugerencia == null) return const [];
    final (a, primera) = sugerencia;
    final minutos = s.focoHecho(ahora) ~/ (60 * 1000);
    var quedan = a.recompensa.bloques(
      minutos,
      completada: estado == EstadoSesion.completada,
    );

    // Se reparte por bloques: cada uno da al azar un porcentaje de lo que pide
    // la misión. Los bloques que sobran pasan a la misión siguiente. El azar
    // sale del id de la sesión: si se calcula dos veces, da lo mismo.
    final azar = math.Random(_semilla(s.id));
    final dadas = <Otorgamiento>[];
    var simulado = inv;
    Mision? m = primera;
    while (quedan > 0 && m != null) {
      final cabe = m.necesarios - juntado(m, simulado);
      var cantidad = 0;
      while (quedan > 0 && cantidad < cabe) {
        cantidad += a.recompensa.porBloque(m.necesarios, azar);
        quedan--;
      }
      final o = Otorgamiento(
        sesionId: s.id,
        aventuraId: a.id,
        misionId: m.id,
        objetoId: m.objetoId,
        cantidad: math.min(cabe, cantidad),
        fecha: ahora,
      );
      dadas.add(o);
      // Simula sin el control de sesión repetida, para seguir repartiendo.
      simulado = Inventario([...simulado.registro, o]);
      final libres = elegibles(a, simulado);
      m = libres.isEmpty ? null : libres.first;
    }
    return dadas;
  }

  /// Un número fijo para cada id de sesión.
  static int _semilla(String id) =>
      id.codeUnits.fold(17, (n, c) => (n * 31 + c) & 0x7fffffff);

  // ── Historias ──────────────────────────────────────────────────────────

  /// El cuento del principio de la aventura elegida (si no hay elegida, de la
  /// primera): la historia que se abre al empezar.
  (Aventura, Historia)? primerCuento([String? aventuraId]) {
    final elegida = aventura(aventuraId);
    for (final a in [?elegida, ...aventuras]) {
      for (final h in a.historias) {
        if (h.desbloqueo is AlEmpezar) return (a, h);
      }
    }
    return null;
  }

  bool historiaAbierta(Aventura a, Historia h, Inventario inv) =>
      switch (h.desbloqueo) {
        AlEmpezar() => estado(a, inv) != EstadoAventura.noIniciada,
        AlCompletar(:final misionId) => switch (a.mision(misionId)) {
          final m? => completa(m, inv),
          null => false,
        },
      };

  /// Historias descubiertas, de todas las aventuras, en orden.
  List<(Aventura, Historia)> historiasAbiertas(Inventario inv) => [
    for (final a in aventuras)
      for (final h in a.historias)
        if (historiaAbierta(a, h, inv)) (a, h),
  ];
}
