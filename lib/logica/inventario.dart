/// Inventario: el registro de todas las recompensas recibidas.
///
/// El registro es la única fuente de verdad: cantidades, fechas y progreso
/// de misiones se calculan a partir de él. Cada recompensa lleva el id de la
/// sesión que la dio, y una sesión nunca da dos veces (aunque la app se
/// cierre a mitad de camino o se abra dos veces).
library;

/// Una vez que se rehace una aventura ya completa. La primera vez que se
/// juega es la vuelta 0; cada vez que se rehace, la que sigue.
class Vuelta {
  const Vuelta(this.aventuraId, this.numero);

  final String aventuraId;
  final int numero;

  Map<String, dynamic> toJson() => {'aventura': aventuraId, 'vuelta': numero};

  factory Vuelta.fromJson(Map<String, dynamic> j) =>
      Vuelta(j['aventura'] as String, j['vuelta'] as int);
}

/// Una recompensa recibida.
class Otorgamiento {
  const Otorgamiento({
    required this.sesionId,
    required this.aventuraId,
    required this.misionId,
    required this.objetoId,
    required this.cantidad,
    required this.fecha,
    this.vuelta = 0,
  });

  final String sesionId;
  final String aventuraId;
  final String misionId;
  final String objetoId;
  final int cantidad;

  /// Cuándo se recibió (ms desde 1970).
  final int fecha;

  /// En qué vuelta de la aventura (ver [Vuelta]). 0: la primera.
  final int vuelta;

  /// La misma recompensa, en la vuelta [n].
  Otorgamiento enVuelta(int n) => Otorgamiento(
    sesionId: sesionId,
    aventuraId: aventuraId,
    misionId: misionId,
    objetoId: objetoId,
    cantidad: cantidad,
    fecha: fecha,
    vuelta: n,
  );

  Map<String, dynamic> toJson() => {
    'sesion': sesionId,
    'aventura': aventuraId,
    'mision': misionId,
    'objeto': objetoId,
    'cantidad': cantidad,
    'fecha': fecha,
    if (vuelta != 0) 'vuelta': vuelta,
  };

  factory Otorgamiento.fromJson(Map<String, dynamic> j) => Otorgamiento(
    sesionId: j['sesion'] as String,
    aventuraId: j['aventura'] as String,
    misionId: j['mision'] as String,
    objetoId: j['objeto'] as String,
    cantidad: j['cantidad'] as int,
    fecha: j['fecha'] as int,
    vuelta: j['vuelta'] as int? ?? 0,
  );
}

class Inventario {
  const Inventario([this.registro = const []]);

  final List<Otorgamiento> registro;

  bool yaRecibida(String sesionId) =>
      registro.any((o) => o.sesionId == sesionId);

  /// Suma las recompensas de una sesión. Si esa sesión ya dio recompensas,
  /// no hace nada.
  Inventario sumar(List<Otorgamiento> nuevas) {
    if (nuevas.isEmpty) return this;
    final ids = {for (final o in nuevas) o.sesionId};
    if (ids.any(yaRecibida)) return this;
    return Inventario([...registro, ...nuevas]);
  }

  /// Lo que se ve al rehacer [v]: de esa aventura, solo lo de esa vuelta; de
  /// las demás, todo. Sin vuelta, todo. Sirve para que el motor cuente la
  /// vuelta nueva desde cero sin borrar nada.
  Inventario vista(Vuelta? v) => v == null
      ? this
      : Inventario([
          for (final o in registro)
            if (o.aventuraId != v.aventuraId || o.vuelta == v.numero) o,
        ]);

  /// La última vuelta de la aventura con algo juntado (0: nunca se rehízo).
  int ultimaVuelta(String aventuraId) {
    var n = 0;
    for (final o in registro) {
      if (o.aventuraId == aventuraId && o.vuelta > n) n = o.vuelta;
    }
    return n;
  }

  int cantidad(String objetoId) {
    var n = 0;
    for (final o in registro) {
      if (o.objetoId == objetoId) n += o.cantidad;
    }
    return n;
  }

  /// Cuándo se consiguió por primera vez. Null: todavía no.
  int? primeraVez(String objetoId) {
    for (final o in registro) {
      if (o.objetoId == objetoId && o.cantidad > 0) return o.fecha;
    }
    return null;
  }

  /// Objetos distintos conseguidos.
  int get distintos => {
    for (final o in registro)
      if (o.cantidad > 0) o.objetoId,
  }.length;

  /// Total de unidades conseguidas.
  int get total => registro.fold(0, (n, o) => n + o.cantidad);

  List<Map<String, dynamic>> toJson() => [for (final o in registro) o.toJson()];

  factory Inventario.fromJson(List<dynamic> j) => Inventario([
    for (final o in j) Otorgamiento.fromJson(o as Map<String, dynamic>),
  ]);
}
