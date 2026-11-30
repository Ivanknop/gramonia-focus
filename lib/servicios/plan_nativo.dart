import 'dart:convert';

import '../data/textos.dart';
import '../logica/bloqueo.dart';
import '../logica/sesion.dart';

/// Arma el plan que se le manda a Android: cuándo bloquear, qué apps y
/// qué avisos dar. Sin sesión, un plan vacío (libera todo y cancela avisos).
String planNativo(Sesion? s, PreferenciasBloqueo bloqueo, int ahora) {
  final bloqueos = s == null ? const <Tramo>[] : s.bloqueos(ahora);
  return jsonEncode({
    'bloqueos': [
      for (final t in bloqueos) [t.desde, t.hasta],
    ],
    'modo': bloqueo.modo.name,
    'bloqueadas': bloqueo.bloqueadas.toList()..sort(),
    'permitidas': bloqueo.permitidas.toList()..sort(),
    'avisos': s == null ? const [] : avisos(s, ahora),
    'canal': Textos.notifCanal,
    // La notificación fija mientras Gramonia cuida la concentración.
    'vigia': {
      'canal': Textos.vigiaCanal,
      'titulo': Textos.vigiaTitulo,
      'texto': Textos.vigiaTexto,
    },
    // Lo que cubre la app que descansa hasta que aparece Gramonia.
    'tapa': {
      'titulo': Textos.tapaTitulo,
      'texto': Textos.tapaTexto,
      'boton': Textos.tapaBoton,
    },
  });
}

/// Avisos del celular que faltan: al empezar un descanso, al terminar un
/// descanso o una pausa, y al final.
List<Map<String, Object>> avisos(Sesion s, int ahora) {
  if (s.cortadaEn != null) return const [];
  final lista = <Map<String, Object>>[];
  void sumar(int cuando, String titulo, String texto) {
    if (cuando <= ahora) return;
    lista.add({
      'id': 1000 + lista.length,
      'cuando': cuando,
      'titulo': titulo,
      'texto': texto,
    });
  }

  for (var i = 0; i < s.tramos.length; i++) {
    final t = s.tramos[i];
    final antes = i == 0 ? null : s.tramos[i - 1].tipo;
    switch ((t.tipo, antes)) {
      case (TipoTramo.descanso, _):
        sumar(t.desde, Textos.notifDescansoTitulo, Textos.notifDescansoTexto);
      case (TipoTramo.foco, TipoTramo.descanso):
        sumar(t.desde, Textos.notifVueltaTitulo, Textos.notifVueltaTexto);
      case (TipoTramo.foco, TipoTramo.pausa):
        sumar(t.desde, Textos.notifPausaTitulo, Textos.notifPausaTexto);
      default:
        break;
    }
  }
  if (s.tramos.isNotEmpty) {
    sumar(
      s.tramos.last.hasta,
      Textos.notifTerminoTitulo,
      Textos.notifTerminoTexto,
    );
  }
  return lista;
}
