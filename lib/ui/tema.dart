// Lo propio de Gramonia Focus. El tema común, las tipografías y OutlinedText
// vienen de gramonia_core.
import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

/// El azul de la noche: portada, pregunta de pausa y arranque. En Android está
/// en `launch_background.xml` y en `Tapa.kt`.
const azulNoche = Color(0xFF12324A);

/// El tema de Gramonia, con los títulos de la barra centrados.
ThemeData temaFocus() {
  final base = gameTheme();
  return base.copyWith(
    appBarTheme: base.appBarTheme.copyWith(centerTitle: true),
  );
}
