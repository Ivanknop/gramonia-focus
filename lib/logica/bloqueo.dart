/// Reglas del bloqueo de apps (Dart puro). Es un módulo aparte: el
/// temporizador solo le pasa los intervalos de foco; qué apps se bloquean se
/// decide acá y en `android/.../Bloqueo.kt`.
library;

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
  });

  final ModoLista modo;

  /// Paquetes de Android (por ejemplo `com.google.android.youtube`).
  final Set<String> bloqueadas;
  final Set<String> permitidas;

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
  );

  /// Activa o desactiva una app en la lista del modo actual.
  PreferenciasBloqueo alternar(String paquete) {
    Set<String> cambiar(Set<String> s) =>
        s.contains(paquete) ? ({...s}..remove(paquete)) : {...s, paquete};
    return switch (modo) {
      ModoLista.soloElegidas => PreferenciasBloqueo(
        modo: modo,
        bloqueadas: cambiar(bloqueadas),
        permitidas: permitidas,
      ),
      ModoLista.todasMenosPermitidas => PreferenciasBloqueo(
        modo: modo,
        bloqueadas: bloqueadas,
        permitidas: cambiar(permitidas),
      ),
    };
  }

  Map<String, dynamic> toJson() => {
    'modo': modo.name,
    'bloqueadas': bloqueadas.toList()..sort(),
    'permitidas': permitidas.toList()..sort(),
  };

  factory PreferenciasBloqueo.fromJson(Map<String, dynamic> j) =>
      PreferenciasBloqueo(
        modo: ModoLista.values.byName(j['modo'] as String),
        bloqueadas: {for (final p in j['bloqueadas'] as List) p as String},
        permitidas: {for (final p in j['permitidas'] as List) p as String},
      );
}
