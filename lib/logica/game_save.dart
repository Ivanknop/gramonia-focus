import 'dart:convert';

import 'package:gramonia_core/logica.dart';

import 'bloqueo.dart';
import 'inventario.dart';
import 'motor_aventuras.dart';
import 'sesion.dart';

/// Lo que se eligió en la pantalla de Focus (se recuerda para la próxima).
class PreferenciasFocus {
  const PreferenciasFocus({required this.minutos, this.descansoId = 'sin'});

  final int minutos;

  /// Id de una opción de descanso de `lib/data/focus_datos.dart`.
  final String descansoId;

  PreferenciasFocus copyWith({int? minutos, String? descansoId}) =>
      PreferenciasFocus(
        minutos: minutos ?? this.minutos,
        descansoId: descansoId ?? this.descansoId,
      );

  Map<String, dynamic> toJson() => {'minutos': minutos, 'descanso': descansoId};

  factory PreferenciasFocus.fromJson(Map<String, dynamic> j) =>
      PreferenciasFocus(
        minutos: j['minutos'] as int,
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
    this.nombre = '',
    this.sesionActual,
    this.historial = const [],
    this.inventario = const Inventario(),
    this.bloqueo = const PreferenciasBloqueo(),
    this.aventuraElegida,
    this.misionElegida,
    this.historiasLeidas = const {},
    this.primerCuentoVisto = false,
    this.musica = true,
    this.repeticion,
  });

  /// Versión del formato guardado (no es la versión de la app).
  ///
  /// - 1: primera versión (Focus, inventario por registro, aventura de la
  ///   torta).
  /// - 2: un solo modo de focus, primer cuento, música y apps cambiadas a
  ///   mano.
  /// - 3: el nombre de quien juega (opcional).
  /// - 4: rehacer aventuras (la vuelta de cada recompensa y la que se está
  ///   rehaciendo).
  static const int version = 4;

  /// Letras que puede tener el nombre.
  static const int largoNombre = 20;

  /// Chico, chica o "prefiero no decir". Null: todavía no se preguntó.
  final Genero? genero;

  /// Cómo se llama quien juega. Vacío: no lo dijo. Queda solo en el celular.
  final String nombre;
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

  /// Si ya se mostró el cuento del principio (una sola vez).
  final bool primerCuentoVisto;

  /// Si suena la música.
  final bool musica;

  /// La aventura que se está rehaciendo. Null: ninguna.
  final Vuelta? repeticion;

  /// El inventario como lo ve el juego: si se rehace una aventura, de ella
  /// solo cuenta lo de esta vuelta (ver [Inventario.vista]).
  Inventario get enJuego => inventario.vista(repeticion);

  GameSave copyWith({
    Genero? genero,
    String? nombre,
    PreferenciasFocus? focus,
    Sesion? sesionActual,
    bool sinSesion = false,
    List<Sesion>? historial,
    Inventario? inventario,
    PreferenciasBloqueo? bloqueo,
    String? aventuraElegida,
    String? misionElegida,
    Set<String>? historiasLeidas,
    bool? primerCuentoVisto,
    bool? musica,
    Vuelta? repeticion,
    bool sinRepeticion = false,
  }) => GameSave(
    genero: genero ?? this.genero,
    nombre: nombre ?? this.nombre,
    focus: focus ?? this.focus,
    sesionActual: sinSesion ? null : (sesionActual ?? this.sesionActual),
    historial: historial ?? this.historial,
    inventario: inventario ?? this.inventario,
    bloqueo: bloqueo ?? this.bloqueo,
    aventuraElegida: aventuraElegida ?? this.aventuraElegida,
    misionElegida: misionElegida ?? this.misionElegida,
    historiasLeidas: historiasLeidas ?? this.historiasLeidas,
    primerCuentoVisto: primerCuentoVisto ?? this.primerCuentoVisto,
    musica: musica ?? this.musica,
    repeticion: sinRepeticion ? null : (repeticion ?? this.repeticion),
  );

  /// Si la sesión actual terminó: suma sus recompensas al inventario y la
  /// pasa al historial, todo en un solo paso (se guarda junto). Devuelve las
  /// recompensas nuevas (vacío si no había nada que cerrar).
  (GameSave, List<Otorgamiento>) cerrarSesion(MotorAventuras motor, int ahora) {
    final s = sesionActual;
    if (s == null || !s.estado(ahora).terminada) return (this, const []);
    final v = repeticion;
    final nuevas = [
      for (final o in motor.recompensas(s, enJuego, ahora))
        v != null && o.aventuraId == v.aventuraId ? o.enVuelta(v.numero) : o,
    ];
    final yaEsta = historial.any((h) => h.id == s.id);
    final inv = inventario.sumar(nuevas);
    // La vuelta termina cuando la aventura queda completa otra vez.
    final a = motor.aventura(v?.aventuraId);
    final termino =
        a != null && motor.estado(a, inv.vista(v)) == EstadoAventura.completada;
    return (
      copyWith(
        sinSesion: true,
        inventario: inv,
        historial: yaEsta ? historial : [...historial, s],
        sinRepeticion: termino,
      ),
      nuevas,
    );
  }

  String encode() => jsonEncode({
    'version': version,
    'jugador': {'genero': genero?.name, 'nombre': nombre},
    'focus': focus.toJson(),
    'sesionActual': sesionActual?.toJson(),
    'historial': [for (final s in historial) s.toJson()],
    'inventario': inventario.toJson(),
    'bloqueo': bloqueo.toJson(),
    'eleccion': {'aventura': aventuraElegida, 'mision': misionElegida},
    'historiasLeidas': historiasLeidas.toList()..sort(),
    'primerCuentoVisto': primerCuentoVisto,
    'musica': musica,
    'repeticion': repeticion?.toJson(),
  });

  /// Lee la partida. Lo que falte o esté roto toma el valor inicial, sin
  /// perder el resto. Una partida vacía o ilegible da una partida nueva.
  static GameSave decode(
    String? source, {
    required PreferenciasFocus focusInicial,
  }) {
    final j = _tryDecodeMap(source);
    if (j == null) return GameSave(focus: focusInicial);
    final version = _try(() => j['version'] as int) ?? 1;
    final genero = _try(
      () => Genero.values.byName((j['jugador'] as Map)['genero'] as String),
    );
    // De la 1 a la 2:
    // - el modo de 'focus' se ignora: toda sesión nueva es profunda. Las
    //   sesiones guardadas (también la que está en curso) conservan el suyo.
    // - quien ya jugaba no vuelve a empezar por el primer cuento.
    // - las permitidas que había se eligieron a mano (ver
    //   PreferenciasBloqueo.fromJson).
    // De la 2 a la 3: sin nombre, queda vacío (se puede poner en Perfil).
    // De la 3 a la 4: ninguna aventura se está rehaciendo, y todas las
    // recompensas son de la primera vuelta.
    return GameSave(
      genero: genero,
      nombre: _try(() => (j['jugador'] as Map)['nombre'] as String) ?? '',
      primerCuentoVisto:
          _try(() => j['primerCuentoVisto'] as bool) ??
          (version < 2 && genero != null),
      musica: _try(() => j['musica'] as bool) ?? true,
      repeticion: _try(() => Vuelta.fromJson(_map(j['repeticion']))),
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
