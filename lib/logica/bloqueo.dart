/// Reglas del bloqueo de apps (Dart puro). Es un módulo aparte: el
/// temporizador solo le pasa los intervalos de foco; qué apps se bloquean se
/// decide acá y en `android/.../Bloqueo.kt`.
library;

import 'clasificacion.dart';

/// Cómo se arma la lista.
enum ModoLista {
  /// Se bloquean solo las apps elegidas.
  soloElegidas,

  /// Se bloquean todas menos las permitidas (lista de permitidas).
  todasMenosPermitidas,
}

/// Preferencias de bloqueo de quien juega.
class PreferenciasBloqueo {
  const PreferenciasBloqueo({
    this.modo = ModoLista.soloElegidas,
    this.bloqueadas = const {},
    this.permitidas = const {},
    this.aMano = const {},
  });

  final ModoLista modo;

  /// Paquetes de Android (por ejemplo `com.google.android.youtube`).
  final Set<String> bloqueadas;
  final Set<String> permitidas;

  /// Apps que la persona cambió a mano en la lista de permitidas: la
  /// clasificación automática no las toca más.
  final Set<String> aMano;

  /// Si con esta configuración se bloquea [paquete]. Las [siempreLibres]
  /// (teléfono, Ajustes, Gramonia…) nunca se bloquean.
  bool bloquea(String paquete, {Set<String> siempreLibres = const {}}) {
    if (siempreLibres.contains(paquete)) return false;
    return switch (modo) {
      ModoLista.soloElegidas => bloqueadas.contains(paquete),
      ModoLista.todasMenosPermitidas => !permitidas.contains(paquete),
    };
  }

  /// Si hay algo para bloquear.
  bool get tieneAlgo =>
      modo == ModoLista.todasMenosPermitidas || bloqueadas.isNotEmpty;

  PreferenciasBloqueo conModo(ModoLista m) => PreferenciasBloqueo(
    modo: m,
    bloqueadas: bloqueadas,
    permitidas: permitidas,
    aMano: aMano,
  );

  /// La lista de permitidas, armada sola según el grupo de cada app
  /// instalada. Lo cambiado a mano y lo que no está en [grupos] queda igual.
  PreferenciasBloqueo conAutomaticas(Map<String, GrupoApp> grupos) {
    final nuevas = {...permitidas};
    var cambio = false;
    for (final MapEntry(key: paquete, value: grupo) in grupos.entries) {
      if (aMano.contains(paquete)) continue;
      cambio =
          (grupo == GrupoApp.permitida
              ? nuevas.add(paquete)
              : nuevas.remove(paquete)) ||
          cambio;
    }
    if (!cambio) return this;
    return PreferenciasBloqueo(
      modo: modo,
      bloqueadas: bloqueadas,
      permitidas: nuevas,
      aMano: aMano,
    );
  }

  /// Activa o desactiva una app en la lista del modo actual.
  PreferenciasBloqueo alternar(String paquete) {
    Set<String> cambiar(Set<String> s) =>
        s.contains(paquete) ? ({...s}..remove(paquete)) : {...s, paquete};
    return switch (modo) {
      ModoLista.soloElegidas => PreferenciasBloqueo(
        modo: modo,
        bloqueadas: cambiar(bloqueadas),
        permitidas: permitidas,
        aMano: aMano,
      ),
      ModoLista.todasMenosPermitidas => PreferenciasBloqueo(
        modo: modo,
        bloqueadas: bloqueadas,
        permitidas: cambiar(permitidas),
        aMano: {...aMano, paquete},
      ),
    };
  }

  Map<String, dynamic> toJson() => {
    'modo': modo.name,
    'bloqueadas': bloqueadas.toList()..sort(),
    'permitidas': permitidas.toList()..sort(),
    'aMano': aMano.toList()..sort(),
  };

  factory PreferenciasBloqueo.fromJson(Map<String, dynamic> j) =>
      PreferenciasBloqueo(
        modo: ModoLista.values.byName(j['modo'] as String),
        bloqueadas: {for (final p in j['bloqueadas'] as List) p as String},
        permitidas: {for (final p in j['permitidas'] as List) p as String},
        // Hasta la versión 1 del guardado, toda permitida se elegía a mano.
        aMano: {
          for (final p in (j['aMano'] ?? j['permitidas']) as List) p as String,
        },
      );
}
