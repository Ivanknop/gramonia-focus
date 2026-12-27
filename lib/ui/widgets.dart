import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logica/game_save.dart';
import 'tema.dart';

const dibujoMagali = 'canon/assets/personajes/magali.webp';
const dibujoMagaliTriste = 'canon/assets/personajes/magali_triste.webp';

Future<void> abrirPantalla(BuildContext context, Widget pantalla) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));

/// El título de una pestaña, centrado.
class TituloPestana extends StatelessWidget {
  const TituloPestana(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Center(
    child: OutlinedText(
      texto,
      style: Theme.of(context).textTheme.headlineMedium!
          .copyWith(color: Pastel.crema),
    ),
  );
}

/// Donde se escribe el nombre de quien juega.
class CampoNombre extends StatelessWidget {
  const CampoNombre({
    super.key,
    required this.controller,
    required this.etiqueta,
    this.onChanged,
  });

  final TextEditingController controller;
  final String etiqueta;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: GameSave.largoNombre,
    textAlign: TextAlign.center,
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(
      labelText: etiqueta,
      border: const OutlineInputBorder(),
      counterText: '',
    ),
    onChanged: onChanged,
  );
}

/// Panel de color pastel con bordes redondeados. Sin [color], papel.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Material (no DecoratedBox): así los ListTile de adentro muestran
    // su efecto al tocarlos.
    return Material(
      color: (color ?? Pastel.papel).withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(20),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Dibujo de un personaje u objeto. Si el archivo no existe (todavía no
/// tiene dibujo), muestra un ícono. Con [apagado], se ve en gris (lo que
/// todavía falta).
class Dibujo extends StatelessWidget {
  const Dibujo(
    this.asset, {
    super.key,
    required this.size,
    this.apagado = false,
    this.icono = Icons.auto_awesome,
  });

  final String? asset;
  final double size;
  final bool apagado;
  final IconData icono;

  static const _gris = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    Widget falta(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: Icon(
        icono,
        key: const ValueKey('sin-dibujo'),
        size: size * 0.7,
        color: Theme.of(context).colorScheme.tertiary,
      ),
    );
    final a = asset;
    Widget img = a == null
        ? falta(context)
        : Image.asset(
            a,
            width: size,
            height: size,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => falta(context),
          );
    if (apagado) {
      img = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: _gris, child: img),
      );
    }
    return img;
  }
}

/// Título de una barra de arriba: si es largo, se achica (no se corta).
class TituloBarra extends StatelessWidget {
  const TituloBarra(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(texto));
}

/// Barra de progreso con bordes redondeados.
class Progreso extends StatelessWidget {
  const Progreso(this.valor, {super.key, this.alto = 10, this.color});

  final double valor;
  final double alto;
  final Color? color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(alto),
    child: LinearProgressIndicator(
      value: valor.clamp(0, 1),
      minHeight: alto,
      color: color,
      backgroundColor: color?.withValues(alpha: 0.25),
    ),
  );
}

/// Una pregunta con todo centrado: el botón grande sigue, el chico no.
/// Devuelve true si se eligió el botón chico.
Future<bool> preguntar(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String grande,
  required String chico,
  required String clave,
  Widget? dibujo,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(titulo, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dibujo != null) Center(child: dibujo),
            const SizedBox(height: 8),
            Text(texto, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              key: ValueKey('$clave-seguir'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.pop(context, false),
              child: Text(grande, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                key: ValueKey('$clave-terminar'),
                style: TextButton.styleFrom(
                  textStyle: Theme.of(context).textTheme.bodySmall,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(chico),
              ),
            ),
          ],
        ),
      ),
    ) ??
    false;
