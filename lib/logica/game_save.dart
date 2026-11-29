import 'dart:convert';

import 'bloqueo.dart';
import 'genero.dart';
import 'inventario.dart';
import 'motor_aventuras.dart';
import 'sesion.dart';

/// Lo que se eligió en la pantalla de Focus (se recuerda para la próxima).
class PreferenciasFocus {
  const PreferenciasFocus({
    required this.minutos,
    this.modo = ModoFocus.normal,
    this.descansoId = 'sin',
  });

  final int minutos;
  final ModoFocus modo;

  /// Id de una opción de descanso de `lib/data/focus_datos.dart`.
  final String descansoId;

  PreferenciasFocus copyWith({
    int? minutos,
    ModoFocus? modo,
    String? descansoId,
  }) => PreferenciasFocus(
    minutos: minutos ?? this.minutos,
    modo: modo ?? this.modo,
    descansoId: descansoId ?? this.descansoId,
  );

  Map<String, dynamic> toJson() => {
    'minutos': minutos,
    'modo': modo.name,
    'descanso': descansoId,
  };

  factory PreferenciasFocus.fromJson(Map<String, dynamic> j) =>
      PreferenciasFocus(
        minutos: j['minutos'] as int,
        modo: ModoFocus.values.byName(j['modo'] as String),
        descansoId: j['descanso'] as String? ?? 'sin',
      );
}

/// Toda la partida guardada en el celular.
///
/// Ninguna actualización puede perder progreso: si cambia lo que se guarda,
/// subir [version] y convertir la partida vieja en [decode], con un test que
/// cargue una partida real de la versión anterior (ver
/// `test/logica/game_save_test.dart`).
class GameSave {
  const GameSave({
    required this.focus,
    this.genero,
    this.sesionActual,
    this.historial = const [],
    this.inventario = const Inventario(),
    this.bloqueo = const PreferenciasBloqueo(),
    this.aventuraElegida,
    this.misionElegida,
    this.historiasLeidas = const {},
  });

  /// Versión del formato guardado (no es la versión de la app).
  ///
  /// - 1: primera versión (Focus, inventario por registro, aventura de la
  ///   torta).
  static const int version = 1;

  /// Chico, chica o "prefiero no decir". Null: todavía no se preguntó.
  final Genero? genero;
  final PreferenciasFocus focus;

  /// La sesión en curso (o recién terminada, todavía sin cerrar).
  final Sesion? sesionActual;

  /// Sesiones terminadas, de la más vieja a la más nueva.
  final List<Sesion> historial;
  final Inventario inventario;
  final PreferenciasBloqueo bloqueo;
  final String? aventuraElegida;
  final String? misionElegida;

  /// Ids de historias ya leídas (para marcar las nuevas).
  final Set<String> historiasLeidas;

  GameSave copyWith({
    Genero? genero,
    PreferenciasFocus? focus,
    Sesion? sesionActual,
    bool sinSesion = false,
    List<Sesion>? historial,
    Inventario? inventario,
    PreferenciasBloqueo? bloqueo,
    String? aventuraElegida,
    String? misionElegida,
    Set<String>? historiasLeidas,
  }) => GameSave(
    genero: genero ?? this.genero,
    focus: focus ?? this.focus,
    sesionActual: sinSesion ? null : (sesionActual ?? this.sesionActual),
    historial: historial ?? this.historial,
    inventario: inventario ?? this.inventario,
    bloqueo: bloqueo ?? this.bloqueo,
    aventuraElegida: aventuraElegida ?? this.aventuraElegida,
    misionElegida: misionElegida ?? this.misionElegida,
    historiasLeidas: historiasLeidas ?? this.historiasLeidas,
  );

  /// Si la sesión actual terminó: suma sus recompensas al inventario y la
  /// pasa al historial, todo en un solo paso (se guarda junto). Devuelve las
  /// recompensas nuevas (vacío si no había nada que cerrar).
  (GameSave, List<Otorgamiento>) cerrarSesion(MotorAventuras motor, int ahora) {
    final s = sesionActual;
    if (s == null || !s.estado(ahora).terminada) return (this, const []);
    final nuevas = motor.recompensas(s, inventario, ahora);
    final yaEsta = historial.any((h) => h.id == s.id);
    return (
      copyWith(
        sinSesion: true,
        inventario: inventario.sumar(nuevas),
        historial: yaEsta ? historial : [...historial, s],
      ),
      nuevas,
    );
  }

  String encode() => jsonEncode({
    'version': version,
    'jugador': {'genero': genero?.name},
    'focus': focus.toJson(),
    'sesionActual': sesionActual?.toJson(),
    'historial': [for (final s in historial) s.toJson()],
    'inventario': inventario.toJson(),
    'bloqueo': bloqueo.toJson(),
    'eleccion': {'aventura': aventuraElegida, 'mision': misionElegida},
    'historiasLeidas': historiasLeidas.toList()..sort(),
  });

  /// Lee la partida. Lo que falte o esté roto toma el valor inicial, sin
  /// perder el resto. Una partida vacía o ilegible da una partida nueva.
  static GameSave decode(
    String? source, {
    required PreferenciasFocus focusInicial,
  }) {
    final j = _tryDecodeMap(source);
    if (j == null) return GameSave(focus: focusInicial);
    // Versión 1: no hay nada que convertir todavía. Las versiones nuevas
    // convierten acá lo de las viejas, según j['version'].
    return GameSave(
      genero: _try(
        () => Genero.values.byName((j['jugador'] as Map)['genero'] as String),
      ),
      focus:
          _try(() => PreferenciasFocus.fromJson(_map(j['focus']))) ??
          focusInicial,
      sesionActual: _try(() => Sesion.fromJson(_map(j['sesionActual']))),
      // Cada sesión y cada recompensa se leen por separado: si una está rota,
      // se saltea y las demás quedan.
      historial: _lista(j['historial'], (s) => Sesion.fromJson(_map(s))),
      inventario: Inventario(
        _lista(j['inventario'], (o) => Otorgamiento.fromJson(_map(o))),
      ),
      bloqueo:
          _try(() => PreferenciasBloqueo.fromJson(_map(j['bloqueo']))) ??
          const PreferenciasBloqueo(),
      aventuraElegida: _try<String?>(
        () => (j['eleccion'] as Map)['aventura'] as String?,
      ),
      misionElegida: _try<String?>(
        () => (j['eleccion'] as Map)['mision'] as String?,
      ),
      historiasLeidas:
          _try(
            () => {for (final h in j['historiasLeidas'] as List) h as String},
          ) ??
          const {},
    );
  }
}

Map<String, dynamic>? _tryDecodeMap(String? source) {
  if (source == null || source.isEmpty) return null;
  try {
    return jsonDecode(source) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

List<T> _lista<T>(Object? lista, T Function(Object?) leer) => [
  if (lista is List)
    for (final x in lista)
      if (_try(() => leer(x)) case final T v) v,
];

Map<String, dynamic> _map(Object? v) => v as Map<String, dynamic>;

T? _try<T>(T Function() f) {
  try {
    return f();
  } catch (_) {
    return null;
  }
}
