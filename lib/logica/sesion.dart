/// Motor del temporizador de Focus (Dart puro, sin Flutter).
///
/// La sesión no cuenta segundos: guarda su **plan**, una lista de tramos con
/// hora de inicio y fin (foco, pausa o descanso). El estado en cualquier
/// momento se calcula con la hora actual. Por eso sigue bien aunque se cierre
/// la app o se reinicie el celular, y el bloqueo de Android puede leer el
/// mismo plan sin que Gramonia esté abierta.
///
/// Cada acción de quien juega (pausar, reanudar, terminar) corta el plan en
/// ese momento y arma de nuevo lo que falta.
///
/// Las horas son milisegundos desde 1970 (`DateTime.millisecondsSinceEpoch`).
library;

/// Hasta la 0.1.1 había dos modos. Ahora toda sesión nueva es profunda (con
/// bloqueo); [normal] queda solo para leer partidas viejas.
enum ModoFocus { normal, profundo }

/// Estados de una sesión.
///
/// - [pendiente]: armada, todavía no empezó.
/// - [activa]: concentración en curso.
/// - [pausada]: pausa pedida por quien juega (sin bloqueo).
/// - [descanso]: descanso programado (sin bloqueo).
/// - [completada]: llegó al final del tiempo pedido.
/// - [interrumpida]: quien juega la terminó antes, con algo de foco hecho.
/// - [cancelada]: quien juega la terminó casi sin empezar.
enum EstadoSesion {
  pendiente,
  activa,
  pausada,
  descanso,
  completada,
  interrumpida,
  cancelada;

  bool get terminada =>
      this == completada || this == interrumpida || this == cancelada;
  bool get enCurso => this == activa || this == pausada || this == descanso;
}

enum TipoTramo { foco, pausa, descanso }

/// Un pedazo del plan: [desde] incluido, [hasta] no incluido.
class Tramo {
  const Tramo(this.tipo, this.desde, this.hasta);

  final TipoTramo tipo;
  final int desde;
  final int hasta;

  int get largo => hasta - desde;
  bool contiene(int t) => desde <= t && t < hasta;

  /// Cuánto de este tramo ya pasó a la hora [t].
  int pasadoA(int t) => (t.clamp(desde, hasta)) - desde;

  Map<String, dynamic> toJson() => {'t': tipo.name, 'd': desde, 'h': hasta};

  factory Tramo.fromJson(Map<String, dynamic> j) => Tramo(
    TipoTramo.values.byName(j['t'] as String),
    j['d'] as int,
    j['h'] as int,
  );

  @override
  bool operator ==(Object other) =>
      other is Tramo &&
      other.tipo == tipo &&
      other.desde == desde &&
      other.hasta == hasta;

  @override
  int get hashCode => Object.hash(tipo, desde, hasta);

  @override
  String toString() => 'Tramo(${tipo.name}, $desde–$hasta)';
}

/// Lo que se elige antes de empezar.
class ConfigSesion {
  const ConfigSesion({
    this.modo = ModoFocus.profundo,
    required this.focoMs,
    required this.pausaMaxMs,
    this.descansoCadaMs,
    this.descansoMs = 0,
  });

  /// Arma la configuración a partir de minutos y del porcentaje de pausa
  /// permitido (de `lib/data/focus_datos.dart`).
  factory ConfigSesion.minutos({
    required int minutos,
    required int porcentajePausa,
    int? descansoCadaMinutos,
    int descansoMinutos = 0,
  }) {
    final foco = minutos * _minuto;
    final conDescanso =
        descansoCadaMinutos != null &&
        descansoCadaMinutos > 0 &&
        descansoMinutos > 0;
    return ConfigSesion(
      focoMs: foco,
      pausaMaxMs: foco * porcentajePausa ~/ 100,
      descansoCadaMs: conDescanso ? descansoCadaMinutos * _minuto : null,
      descansoMs: conDescanso ? descansoMinutos * _minuto : 0,
    );
  }

  final ModoFocus modo;

  /// Tiempo de concentración pedido (sin contar pausas ni descansos).
  final int focoMs;

  /// Máximo de pausa en toda la sesión (10 % del tiempo pedido).
  final int pausaMaxMs;

  /// Cada cuánto foco hay un descanso programado. Null: sin descansos.
  final int? descansoCadaMs;

  /// Cuánto dura cada descanso programado.
  final int descansoMs;

  Map<String, dynamic> toJson() => {
    'modo': modo.name,
    'foco': focoMs,
    'pausaMax': pausaMaxMs,
    'descansoCada': descansoCadaMs,
    'descanso': descansoMs,
  };

  factory ConfigSesion.fromJson(Map<String, dynamic> j) => ConfigSesion(
    modo: ModoFocus.values.byName(j['modo'] as String),
    focoMs: j['foco'] as int,
    pausaMaxMs: j['pausaMax'] as int,
    descansoCadaMs: j['descansoCada'] as int?,
    descansoMs: j['descanso'] as int? ?? 0,
  );
}

const _minuto = 60 * 1000;

/// Una sesión de Focus.
class Sesion {
  const Sesion({
    required this.id,
    required this.config,
    required this.creada,
    this.tramos = const [],
    this.cortadaEn,
    this.aventuraId,
    this.misionId,
    this.minimoParaContarMs = _minuto,
    this.desfaseMs = 0,
    this.sinPremio = false,
  });

  /// Identificador único. Se usa para no dar dos veces la misma recompensa.
  final String id;
  final ConfigSesion config;

  /// Cuándo se armó.
  final int creada;

  /// El plan: lo que ya pasó y lo que falta, en orden y sin huecos.
  final List<Tramo> tramos;

  /// Si quien juega la terminó antes, cuándo.
  final int? cortadaEn;

  /// Para qué aventura y misión se junta la recompensa.
  final String? aventuraId;
  final String? misionId;

  /// Con menos foco que esto, terminar la sesión la deja "cancelada".
  final int minimoParaContarMs;

  /// Desde qué foco hecho se cuentan los descansos programados. Empieza en
  /// 0; si se descansa antes de tiempo, pasa a ese momento y el próximo
  /// descanso llega un intervalo completo después.
  final int desfaseMs;

  /// Se suspendió una sesión profunda: el tiempo cuenta, pero no da premio.
  /// Se guarda al terminar, así las sesiones viejas no cambian.
  final bool sinPremio;

  // ── Consultas ──────────────────────────────────────────────────────────

  int? get inicio => tramos.isEmpty ? null : tramos.first.desde;

  /// Cuándo termina (o terminó) la sesión, según el plan.
  int? get fin => cortadaEn ?? (tramos.isEmpty ? null : tramos.last.hasta);

  /// La hora que cuenta: nunca después del fin.
  int _hasta(int ahora) {
    final f = fin;
    return f == null || ahora < f ? ahora : f;
  }

  EstadoSesion estado(int ahora) {
    if (tramos.isEmpty) return EstadoSesion.pendiente;
    if (cortadaEn != null) {
      return focoHecho(ahora) >= minimoParaContarMs
          ? EstadoSesion.interrumpida
          : EstadoSesion.cancelada;
    }
    if (ahora >= tramos.last.hasta) return EstadoSesion.completada;
    final t = tramoEn(ahora);
    return switch (t?.tipo) {
      TipoTramo.pausa => EstadoSesion.pausada,
      TipoTramo.descanso => EstadoSesion.descanso,
      // Si la hora del celular quedó antes del inicio, cuenta como activa.
      TipoTramo.foco || null => EstadoSesion.activa,
    };
  }

  /// El tramo que está pasando a la hora [ahora].
  Tramo? tramoEn(int ahora) {
    for (final t in tramos) {
      if (t.contiene(ahora)) return t;
    }
    return null;
  }

  int _suma(TipoTramo tipo, int ahora) {
    final h = _hasta(ahora);
    var total = 0;
    for (final t in tramos) {
      if (t.tipo == tipo) total += t.pasadoA(h);
    }
    return total;
  }

  /// Tiempo de concentración ya hecho.
  int focoHecho(int ahora) =>
      _suma(TipoTramo.foco, ahora).clamp(0, config.focoMs);

  /// Tiempo de concentración que falta.
  int focoRestante(int ahora) => config.focoMs - focoHecho(ahora);

  /// Tiempo desde que empezó (con pausas y descansos).
  int transcurrido(int ahora) {
    final i = inicio;
    if (i == null) return 0;
    return (_hasta(ahora) - i).clamp(0, 1 << 52);
  }

  int pausaUsada(int ahora) => _suma(TipoTramo.pausa, ahora);

  int pausaDisponible(int ahora) =>
      (config.pausaMaxMs - pausaUsada(ahora)).clamp(0, config.pausaMaxMs);

  /// Cuánto falta para que termine el tramo actual (pausa, descanso o foco).
  int restanteDelTramo(int ahora) {
    final t = tramoEn(ahora);
    return t == null ? 0 : t.hasta - ahora;
  }

  /// Cuándo empieza el próximo descanso programado, si hay.
  int? proximoDescanso(int ahora) {
    for (final t in tramos) {
      if (t.tipo == TipoTramo.descanso && t.desde > ahora) return t.desde;
    }
    return null;
  }

  /// Intervalos en los que hay que bloquear apps (solo concentración
  /// profunda, solo foco, solo lo que no pasó todavía).
  List<Tramo> bloqueos(int ahora) {
    if (config.modo != ModoFocus.profundo || cortadaEn != null) return const [];
    return [
      for (final t in tramos)
        if (t.tipo == TipoTramo.foco && t.hasta > ahora) t,
    ];
  }

  bool puedePausar(int ahora) =>
      estado(ahora) == EstadoSesion.activa && pausaDisponible(ahora) > 0;

  /// Si la sesión tiene descansos programados.
  bool get tieneDescansos =>
      config.descansoCadaMs != null && config.descansoMs > 0;

  /// Se puede adelantar el descanso: hay descansos y se está en foco.
  bool puedeDescansar(int ahora) =>
      tieneDescansos && estado(ahora) == EstadoSesion.activa;

  // ── Acciones ───────────────────────────────────────────────────────────

  Sesion iniciar(int ahora) {
    assert(tramos.isEmpty, 'La sesión ya empezó');
    return _copia(tramos: _proyectar(config, ahora, 0, desfaseMs));
  }

  /// Pausa hasta agotar lo que queda de pausa. Si quien juega no reanuda,
  /// la sesión sigue sola cuando se acaba.
  Sesion pausar(int ahora) {
    if (!puedePausar(ahora)) return this;
    final hecho = focoHecho(ahora);
    final fin = ahora + pausaDisponible(ahora);
    return _copia(
      tramos: [
        ..._cortar(ahora),
        Tramo(TipoTramo.pausa, ahora, fin),
        ..._proyectar(config, fin, hecho, desfaseMs),
      ],
    );
  }

  /// Empieza el descanso programado ahora, sin esperar. El próximo llega un
  /// intervalo completo después de este (no se suman descansos de más).
  Sesion descansarAhora(int ahora) {
    if (!puedeDescansar(ahora)) return this;
    final hecho = focoHecho(ahora);
    final fin = ahora + config.descansoMs;
    return _copia(
      desfaseMs: hecho,
      tramos: [
        ..._cortar(ahora),
        Tramo(TipoTramo.descanso, ahora, fin),
        ..._proyectar(config, fin, hecho, hecho),
      ],
    );
  }

  /// Sigue el foco desde ahora (termina una pausa o un descanso antes).
  Sesion reanudar(int ahora) {
    final e = estado(ahora);
    if (e != EstadoSesion.pausada && e != EstadoSesion.descanso) return this;
    final hecho = focoHecho(ahora);
    return _copia(
      tramos: [
        ..._cortar(ahora),
        ..._proyectar(config, ahora, hecho, desfaseMs),
      ],
    );
  }

  /// Solo para la app de prueba: corre todo el plan [ms] hacia atrás, como
  /// si la sesión hubiera empezado antes. Si pasa el fin, queda completada.
  Sesion adelantar(int ms, int ahora) {
    if (!estado(ahora).enCurso || ms <= 0) return this;
    return _copia(
      tramos: [
        for (final t in tramos) Tramo(t.tipo, t.desde - ms, t.hasta - ms),
      ],
    );
  }

  /// Si terminar ahora pierde lo juntado en esta sesión. Siempre, salvo en
  /// una sesión normal que quedó en curso de una versión vieja.
  bool get terminarPierdePremio => config.modo == ModoFocus.profundo;

  /// Quien juega termina la sesión antes de tiempo. Se pierde el
  /// premio de esta sesión (nunca lo de las anteriores).
  Sesion terminar(int ahora) {
    if (!estado(ahora).enCurso) return this;
    return _copia(
      tramos: _cortar(ahora),
      cortadaEn: ahora,
      sinPremio: terminarPierdePremio,
    );
  }

  /// Lo que ya pasó del plan, cortado en [ahora].
  List<Tramo> _cortar(int ahora) => [
    for (final t in tramos)
      if (t.desde < ahora)
        Tramo(t.tipo, t.desde, t.hasta < ahora ? t.hasta : ahora),
  ];

  /// Una copia con cambios. Los tramos vacíos se sacan.
  Sesion _copia({
    List<Tramo>? tramos,
    int? cortadaEn,
    int? desfaseMs,
    bool? sinPremio,
  }) => Sesion(
    id: id,
    config: config,
    creada: creada,
    tramos: [
      for (final t in tramos ?? this.tramos)
        if (t.largo > 0) t,
    ],
    cortadaEn: cortadaEn ?? this.cortadaEn,
    aventuraId: aventuraId,
    misionId: misionId,
    minimoParaContarMs: minimoParaContarMs,
    desfaseMs: desfaseMs ?? this.desfaseMs,
    sinPremio: sinPremio ?? this.sinPremio,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'config': config.toJson(),
    'creada': creada,
    'tramos': [for (final t in tramos) t.toJson()],
    'cortadaEn': cortadaEn,
    'aventura': aventuraId,
    'mision': misionId,
    'minimo': minimoParaContarMs,
    'desfase': desfaseMs,
    'sinPremio': sinPremio,
  };

  factory Sesion.fromJson(Map<String, dynamic> j) => Sesion(
    id: j['id'] as String,
    config: ConfigSesion.fromJson(j['config'] as Map<String, dynamic>),
    creada: j['creada'] as int,
    tramos: [
      for (final t in j['tramos'] as List)
        Tramo.fromJson(t as Map<String, dynamic>),
    ],
    cortadaEn: j['cortadaEn'] as int?,
    aventuraId: j['aventura'] as String?,
    misionId: j['mision'] as String?,
    minimoParaContarMs: j['minimo'] as int? ?? _minuto,
    // Campo nuevo y opcional: las partidas que no lo tienen siguen igual.
    desfaseMs: j['desfase'] as int? ?? 0,
    sinPremio: j['sinPremio'] as bool? ?? false,
  );
}

/// Arma el plan desde [desde], con [hecho] de foco ya cumplido: foco hasta
/// el próximo descanso, descanso, foco… hasta completar el tiempo pedido.
/// No hay descanso al final. Los descansos caen cada `descansoCadaMs` de
/// foco contados desde [desfase].
List<Tramo> _proyectar(ConfigSesion c, int desde, int hecho, int desfase) {
  final plan = <Tramo>[];
  var t = desde;
  var h = hecho;
  final cada = c.descansoCadaMs;
  while (h < c.focoMs) {
    var objetivo = c.focoMs;
    if (cada != null && cada > 0) {
      final corte = desfase + ((h - desfase) ~/ cada + 1) * cada;
      if (corte < c.focoMs) objetivo = corte;
    }
    plan.add(Tramo(TipoTramo.foco, t, t + objetivo - h));
    t += objetivo - h;
    h = objetivo;
    if (h < c.focoMs && c.descansoMs > 0) {
      plan.add(Tramo(TipoTramo.descanso, t, t + c.descansoMs));
      t += c.descansoMs;
    }
  }
  return plan;
}
