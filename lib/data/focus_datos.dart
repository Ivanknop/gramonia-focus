/// Cifras de Focus: duraciones, pausas y descansos. Cambiarlas acá no
/// cambia la lógica.
library;

/// La portada: cuánto se ve solo el dibujo, y cuánto tardan en aparecer el
/// título y los botones (decidido por Iván: 1 segundo, y después despacio).
const portadaEspera = Duration(seconds: 1);
const portadaAparece = Duration(milliseconds: 2500);

/// Duraciones sugeridas (minutos), los botones rápidos de la pantalla Focus.
const duracionesSugeridas = [10, 15, 25, 45, 60];

/// Duración con la que arranca una partida nueva.
const duracionInicial = 25;

/// Límites de la duración personalizada y de cuánto suma cada botón +/-.
const minutosMinimo = 5;
const minutosMaximo = 180;
const minutosPaso = 5;

/// En la app de prueba (debug) se puede elegir 1 minuto, para probar rápido.
const minutosMinimoDebug = 1;

/// Pausa máxima en una sesión: este porcentaje del tiempo pedido
/// (decidido por Iván: 10 %).
const porcentajePausaMaxima = 10;

/// Con menos de estos minutos de foco, terminar la sesión la deja
/// "cancelada" (no "interrumpida").
const minutosParaContar = 1;

/// El focus de prueba del tutorial, la primera vez.
const minutosTutorial = 1;

/// Una forma de descansar durante la sesión.
class OpcionDescanso {
  const OpcionDescanso(this.id, {this.cadaMinutos, this.minutos = 0});

  /// Queda guardado en la partida: no se cambia.
  final String id;

  /// Cada cuántos minutos de foco. Null: sin descansos.
  final int? cadaMinutos;

  /// Cuánto dura cada descanso.
  final int minutos;
}

/// Las opciones de descanso programado. El texto de cada una está en
/// `Textos.descanso`.
const opcionesDescanso = [
  OpcionDescanso('sin'),
  OpcionDescanso('25_5', cadaMinutos: 25, minutos: 5),
  OpcionDescanso('50_10', cadaMinutos: 50, minutos: 10),
];

OpcionDescanso opcionDescanso(String id) => opcionesDescanso.firstWhere(
  (o) => o.id == id,
  orElse: () => opcionesDescanso.first,
);
