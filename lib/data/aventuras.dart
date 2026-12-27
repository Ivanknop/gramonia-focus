/// Todas las aventuras, en el orden en que se muestran.
///
/// Para sumar una: crear su archivo de datos (como `aventura_torta.dart`),
/// sumarla a esta lista y, si tiene que esperar a otra, ponerle `requiere`.
/// El orden de la lista es solo cómo se muestran: ninguna aventura depende
/// de la posición de otra.
library;

import '../logica/aventura.dart';
import '../logica/motor_aventuras.dart';
import 'aventura_aguas.dart';
import 'aventura_torta.dart';

final aventuras = <Aventura>[aventuraTorta, aventuraAguas];

final motorAventuras = MotorAventuras(aventuras);
