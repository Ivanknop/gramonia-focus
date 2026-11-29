/// Variantes de género en los textos (como en gramonia-steps).
library;

/// Cómo prefiere quien juega que le hablen. [neutro] es "prefiero no
/// decir": los textos quedan sin género.
enum Genero { chico, chica, neutro }

/// Variantes con género dentro de un texto: `{chico|chica|neutro}`, por
/// ejemplo `{Bienvenido|Bienvenida|Qué alegría tenerte}`.
final _variantes = RegExp(r'\{([^{}|]*)\|([^{}|]*)\|([^{}|]*)\}');

/// Elige la variante de género de cada `{chico|chica|neutro}` del texto.
/// Sin respuesta (null), la neutra.
String conGenero(String texto, Genero? genero) => texto.replaceAllMapped(
  _variantes,
  (m) => switch (genero) {
    Genero.chico => m[1]!,
    Genero.chica => m[2]!,
    Genero.neutro || null => m[3]!,
  },
);
