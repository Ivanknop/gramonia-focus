import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import 'tema.dart';

/// Páginas de un libro que se pasan corriendo la hoja desde la esquina.
///
/// Se arrastra desde la mitad derecha para pasar a la siguiente y desde la
/// izquierda para volver. La hoja se dobla siguiendo el dedo: la línea del
/// doblez es la mediatriz entre la esquina y el dedo. Lo que queda del otro
/// lado se refleja y se ve como el revés de la hoja.
class Hojas extends StatefulWidget {
  const Hojas({
    super.key,
    required this.cantidad,
    required this.actual,
    required this.pagina,
    required this.alCambiar,
  });

  final int cantidad;
  final int actual;
  final Widget Function(BuildContext context, int i) pagina;
  final ValueChanged<int> alCambiar;

  @override
  State<Hojas> createState() => HojasState();
}

class HojasState extends State<Hojas> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// A qué página se va mientras se dobla una hoja. Null: quieta.
  int? _destino;

  /// Dónde está la punta de la hoja que se dobla.
  var _punta = Offset.zero;

  /// La esquina de la que sale la hoja (abajo o arriba, a la derecha).
  var _esquina = Offset.zero;

  var _tam = Size.zero;

  /// Para la animación: de dónde a dónde va la punta.
  Offset _desde = Offset.zero, _hasta = Offset.zero;
  var _completa = false;

  bool get _adelante => (_destino ?? 0) > widget.actual;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      setState(() {
        final t = Curves.easeOut.transform(_anim.value);
        _punta = Offset.lerp(_desde, _hasta, t)!;
      });
    });
    _anim.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      final d = _destino;
      setState(() => _destino = null);
      if (_completa && d != null) widget.alCambiar(d);
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  bool get _hayDespues => widget.actual < widget.cantidad - 1;
  bool get _hayAntes => widget.actual > 0;

  /// La punta con la hoja sin doblar, y con la hoja ya pasada.
  Offset get _plana => _esquina;
  Offset get _pasada => Offset(-_tam.width, _esquina.dy);

  /// Pasa a la página siguiente, con la hoja doblándose sola.
  void siguiente() {
    if (_destino != null || !_hayDespues) return;
    _empezar(widget.actual + 1, abajo: true);
    _punta = _plana - const Offset(1, 1);
    _animar(completa: true);
  }

  /// Vuelve a la página anterior.
  void anterior() {
    if (_destino != null || !_hayAntes) return;
    _empezar(widget.actual - 1, abajo: true);
    _punta = _pasada;
    _animar(completa: true);
  }

  void _empezar(int destino, {required bool abajo}) {
    _esquina = Offset(_tam.width, abajo ? _tam.height : 0);
    setState(() => _destino = destino);
  }

  void _animar({required bool completa}) {
    _completa = completa;
    _desde = _punta;
    // Adelante, completar es pasar la hoja; atrás, es volverla a su lugar.
    _hasta = _adelante == completa ? _pasada : _plana;
    _anim.forward(from: 0);
  }

  void _alEmpezarArrastre(DragStartDetails d) {
    if (_destino != null) return;
    final x = d.localPosition.dx;
    final abajo = d.localPosition.dy > _tam.height * 0.35;
    if (x > _tam.width * 0.5 && _hayDespues) {
      _empezar(widget.actual + 1, abajo: abajo);
      _punta = _limitar(d.localPosition);
    } else if (x <= _tam.width * 0.5 && _hayAntes) {
      _empezar(widget.actual - 1, abajo: abajo);
      _punta = _limitar(_volviendo(d.localPosition));
    }
  }

  /// Hacia atrás, la hoja viene desde la izquierda: el dedo en el borde
  /// izquierdo es la hoja todavía pasada.
  Offset _volviendo(Offset dedo) =>
      Offset(-_tam.width + 2 * dedo.dx, dedo.dy);

  Offset _limitar(Offset p) => Offset(
    p.dx.clamp(-_tam.width, _tam.width - 1),
    p.dy.clamp(0, _tam.height),
  );

  void _alArrastrar(DragUpdateDetails d) {
    if (_destino == null || _anim.isAnimating) return;
    setState(
      () => _punta = _limitar(
        _adelante ? d.localPosition : _volviendo(d.localPosition),
      ),
    );
  }

  void _alSoltar(DragEndDetails d) {
    if (_destino == null || _anim.isAnimating) return;
    final v = d.primaryVelocity ?? 0;
    final completa = _adelante
        ? _punta.dx < _tam.width * 0.45 || v < -500
        : _punta.dx > -_tam.width * 0.45 || v > 500;
    _animar(completa: completa);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        _tam = box.biggest;
        final d = _destino;
        final Widget contenido;
        if (d == null) {
          contenido = Stack(
            fit: StackFit.expand,
            children: [
              widget.pagina(context, widget.actual),
              if (_hayDespues)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: _Orejita(alTocar: siguiente),
                ),
            ],
          );
        } else {
          // Adelante se dobla la actual sobre la siguiente; atrás, la
          // anterior vuelve sobre la actual.
          final abajo = _adelante ? d : widget.actual;
          final dobla = _adelante ? widget.actual : d;
          final doblez = Doblez(_tam, _esquina, _punta);
          contenido = Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              IgnorePointer(child: widget.pagina(context, abajo)),
              IgnorePointer(
                child: ClipPath(
                  clipper: _Recorte(doblez.queda),
                  child: widget.pagina(context, dobla),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(painter: _Reves(doblez)),
              ),
            ],
          );
        }
        return GestureDetector(
          onHorizontalDragStart: _alEmpezarArrastre,
          onHorizontalDragUpdate: _alArrastrar,
          onHorizontalDragEnd: _alSoltar,
          child: ClipRect(child: contenido),
        );
      },
    );
  }
}

/// La geometría de una hoja doblada: qué queda plano y qué se dio vuelta.
class Doblez {
  Doblez(Size tam, this.esquina, this.punta) {
    final hoja = [
      Offset.zero,
      Offset(tam.width, 0),
      Offset(tam.width, tam.height),
      Offset(0, tam.height),
    ];
    _n = esquina - punta;
    _medio = (esquina + punta) / 2;
    if (_n.distanceSquared < 1) {
      queda = hoja;
      reves = const [];
      return;
    }
    queda = _cortar(hoja, (p) => _lado(p) <= 0);
    reves = [for (final p in _cortar(hoja, (p) => _lado(p) > 0)) _reflejar(p)];
  }

  final Offset esquina;
  final Offset punta;
  late final Offset _n;
  late final Offset _medio;

  /// La parte de la hoja que sigue plana.
  late final List<Offset> queda;

  /// La parte doblada, ya dada vuelta (la que se ve del revés).
  late final List<Offset> reves;

  /// Los dos extremos de la línea del doblez, si hay doblez.
  (Offset, Offset)? get linea {
    final puntos = [
      for (final p in queda)
        if (_lado(p).abs() < 0.5) p,
    ];
    return puntos.length >= 2 ? (puntos.first, puntos.last) : null;
  }

  double _lado(Offset p) {
    final d = p - _medio;
    return d.dx * _n.dx + d.dy * _n.dy;
  }

  Offset _reflejar(Offset p) => p - _n * (2 * _lado(p) / _n.distanceSquared);

  /// Recorta un polígono y deja los puntos de un lado de la línea.
  List<Offset> _cortar(List<Offset> poli, bool Function(Offset) adentro) {
    final r = <Offset>[];
    for (var i = 0; i < poli.length; i++) {
      final a = poli[i], b = poli[(i + 1) % poli.length];
      final aa = adentro(a), bb = adentro(b);
      if (aa) r.add(a);
      if (aa != bb) {
        final fa = _lado(a), fb = _lado(b);
        r.add(a + (b - a) * (fa / (fa - fb)));
      }
    }
    return r;
  }
}

class _Recorte extends CustomClipper<Path> {
  _Recorte(this.puntos);

  final List<Offset> puntos;

  @override
  Path getClip(Size size) => Path()..addPolygon(puntos, true);

  @override
  bool shouldReclip(_Recorte old) => true;
}

/// El revés de la hoja doblada, con su sombra.
class _Reves extends CustomPainter {
  _Reves(this.d);

  final Doblez d;

  @override
  void paint(Canvas canvas, Size size) {
    if (d.reves.length < 3) return;
    final path = Path()..addPolygon(d.reves, true);
    canvas.drawShadow(path, Colors.black, 6, false);
    final linea = d.linea;
    final paint = Paint()..color = Pastel.papelReves;
    if (linea != null) {
      // Más oscuro junto al doblez, como una hoja que se curva.
      final medio = (linea.$1 + linea.$2) / 2;
      if ((d.punta - medio).distanceSquared > 1) {
        paint.shader = ui.Gradient.linear(
          medio,
          d.punta,
          [
            Color.lerp(Pastel.papelReves, Pastel.arenaOscura, 0.8)!,
            Pastel.papelReves,
            Pastel.papel,
          ],
          const [0, 0.35, 1],
        );
      }
    }
    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Pastel.arenaOscura,
    );
  }

  @override
  bool shouldRepaint(_Reves old) => true;
}

/// La puntita doblada de la esquina: invita a pasar la hoja. Tocarla también
/// la pasa.
class _Orejita extends StatelessWidget {
  const _Orejita({required this.alTocar});

  final VoidCallback alTocar;

  static const _lado = 56.0;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: Textos.pasarPagina,
    child: GestureDetector(
      key: const ValueKey('pasar-pagina'),
      behavior: HitTestBehavior.opaque,
      onTap: alTocar,
      child: const SizedBox(
        width: _lado,
        height: _lado,
        child: CustomPaint(painter: _PintaOrejita()),
      ),
    ),
  );
}

class _PintaOrejita extends CustomPainter {
  const _PintaOrejita();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // Lo que se ve debajo (la página siguiente asomando).
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.45)
        ..lineTo(w, h)
        ..lineTo(w * 0.45, h)
        ..close(),
      Paint()..color = Pastel.arena,
    );
    // La punta doblada.
    final punta = Path()
      ..moveTo(w, h * 0.45)
      ..lineTo(w * 0.45, h)
      ..lineTo(w * 0.5, h * 0.5)
      ..close();
    canvas.drawShadow(punta, Colors.black, 3, false);
    canvas.drawPath(
      punta,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Pastel.papel, Pastel.papelReves, Pastel.arenaOscura],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_PintaOrejita old) => false;
}
