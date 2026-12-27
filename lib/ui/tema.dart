// Lo propio de Gramonia Focus. El tema común, las tipografías y OutlinedText
// vienen de gramonia_core.
import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

/// El azul de la noche: portada, pregunta de pausa y arranque. En Android está
/// en `launch_background.xml` y en `Tapa.kt`.
const azulNoche = Color(0xFF12324A);

/// Colores pastel de cuento (decidido por Iván, 2026-12-26): arena, durazno y
/// otros suaves, para Focus e Historias.
abstract final class Pastel {
  static const arena = Color(0xFFF7E9CF);
  static const arenaOscura = Color(0xFFE8D2A6);
  static const durazno = Color(0xFFFFD6BA);
  static const duraznoVivo = Color(0xFFFFA987);
  static const rosa = Color(0xFFFFD1DC);
  static const menta = Color(0xFFC4EBD9);
  static const mentaViva = Color(0xFF7FD1B0);
  static const celeste = Color(0xFFCDE8F6);
  static const lila = Color(0xFFE2D4F5);
  static const lilaVivo = Color(0xFFB79CE6);
  static const amarillo = Color(0xFFFFEDAF);

  /// Amarillo crema: el relleno de los títulos con contorno (decidido por
  /// Iván, 2026-12-27).
  static const crema = Color(0xFFFFF1BD);

  /// El papel de las páginas del libro.
  static const papel = Color(0xFFFFF8EA);

  /// El revés de la hoja que se dobla.
  static const papelReves = Color(0xFFF3E3C3);

  /// La tinta: textos sobre los fondos pastel.
  static const tinta = Color(0xFF5A4330);

  /// Para los globos de diálogo, uno por personaje.
  static const globos = [durazno, menta, celeste, lila, rosa, amarillo];

  /// Fondo de las pestañas: de arriba (durazno) hacia abajo (arena).
  static const fondo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [durazno, arena],
  );

  /// Fondo de Historias, más de cuento.
  static const fondoCuentos = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [rosa, arena, menta],
    stops: [0, 0.55, 1],
  );
}

/// El tema de Gramonia, con los títulos de la barra centrados y los colores
/// pastel de Focus.
ThemeData temaFocus() {
  final base = gameTheme();
  return base.copyWith(
    scaffoldBackgroundColor: Pastel.arena,
    appBarTheme: base.appBarTheme.copyWith(
      centerTitle: true,
      backgroundColor: Pastel.durazno,
      foregroundColor: Pastel.tinta,
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      backgroundColor: Pastel.papel,
      indicatorColor: Pastel.durazno,
    ),
    cardTheme: base.cardTheme.copyWith(color: Pastel.papel),
  );
}

/// Un fondo pastel que ocupa todo.
class FondoPastel extends StatelessWidget {
  const FondoPastel({
    super.key,
    required this.child,
    this.gradiente = Pastel.fondo,
  });

  final Widget child;
  final Gradient gradiente;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: gradiente),
    child: child,
  );
}
