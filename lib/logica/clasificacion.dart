/// En qué grupo arranca cada app (Dart puro). Los datos de las apps conocidas
/// están en `lib/data/apps_conocidas.dart`.
library;

/// Los grupos de la pantalla de apps.
enum GrupoApp {
  /// Trabajo, estudio y utilidades del día a día: no se bloquean.
  permitida,

  /// Mensajería y música: se bloquean, pero se pueden permitir a mano.
  siNecesitas,

  /// Redes, video, juegos, navegadores y todo lo que no se conoce.
  descansa,
}

/// Las reglas, con sus datos. En orden, manda la primera que se cumple:
///
/// 1. El paquete es conocido.
/// 2. Es un navegador: descansa.
/// 3. La categoría que trae la app la hace descansar (juego, video, red…).
/// 4. La categoría es de música: solo si la necesitás.
/// 5. La categoría es de trabajo o utilidad, o una palabra del nombre lo dice
///    (banco, calculadora…): permitida.
/// 6. No se sabe: descansa.
class Clasificador {
  const Clasificador({
    required this.conocidas,
    required this.palabrasPermitidas,
  });

  /// Grupo de cada paquete conocido.
  final Map<String, GrupoApp> conocidas;

  /// Palabras enteras del nombre, en minúscula y sin tildes.
  final Set<String> palabrasPermitidas;

  static const _descansan = {'juego', 'video', 'social', 'noticias'};
  static const _permitidas = {
    'productividad',
    'mapas',
    'imagen',
    'accesibilidad',
  };

  GrupoApp grupo({
    required String paquete,
    String nombre = '',
    String? categoria,
    bool navegador = false,
  }) {
    final g = conocidas[paquete];
    if (g != null) return g;
    if (navegador || _descansan.contains(categoria)) return GrupoApp.descansa;
    if (categoria == 'audio') return GrupoApp.siNecesitas;
    if (_permitidas.contains(categoria)) return GrupoApp.permitida;
    final palabras = sinTildes(nombre).split(RegExp('[^a-z0-9]+'));
    if (palabras.any(palabrasPermitidas.contains)) return GrupoApp.permitida;
    return GrupoApp.descansa;
  }

  /// Dónde se muestra una app en la pantalla: las de "solo si las necesitás"
  /// quedan siempre juntas; las demás, según si hoy están permitidas.
  static GrupoApp mostrada(GrupoApp automatico, {required bool permitida}) =>
      automatico == GrupoApp.siNecesitas
      ? GrupoApp.siNecesitas
      : permitida
      ? GrupoApp.permitida
      : GrupoApp.descansa;
}

/// "Cámara" → "camara".
String sinTildes(String s) {
  const de = 'áéíóúüñ', a = 'aeiouun';
  var r = s.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], a[i]);
  }
  return r;
}
