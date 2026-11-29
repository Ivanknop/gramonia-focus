/// Inventario: el registro de todas las recompensas recibidas.
///
/// El registro es la única fuente de verdad: cantidades, fechas y progreso
/// de misiones se calculan a partir de él. Cada recompensa lleva el id de la
/// sesión que la dio, y una sesión nunca da dos veces (aunque la app se
/// cierre a mitad de camino o se abra dos veces).
library;

/// Una recompensa recibida.
class Otorgamiento {
  const Otorgamiento({
    required this.sesionId,
    required this.aventuraId,
    required this.misionId,
    required this.objetoId,
    required this.cantidad,
    required this.fecha,
  });

  final String sesionId;
  final String aventuraId;
  final String misionId;
  final String objetoId;
  final int cantidad;

  /// Cuándo se recibió (ms desde 1970).
  final int fecha;

  Map<String, dynamic> toJson() => {
    'sesion': sesionId,
    'aventura': aventuraId,
    'mision': misionId,
    'objeto': objetoId,
    'cantidad': cantidad,
    'fecha': fecha,
  };

  factory Otorgamiento.fromJson(Map<String, dynamic> j) => Otorgamiento(
    sesionId: j['sesion'] as String,
    aventuraId: j['aventura'] as String,
    misionId: j['mision'] as String,
    objetoId: j['objeto'] as String,
    cantidad: j['cantidad'] as int,
    fecha: j['fecha'] as int,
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

  int? ultimaVez(String objetoId) {
    int? f;
    for (final o in registro) {
      if (o.objetoId == objetoId && o.cantidad > 0) f = o.fecha;
    }
    return f;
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
