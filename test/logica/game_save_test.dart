import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/genero.dart';
import 'package:gramonia_focus/logica/sesion.dart';

const min = 60 * 1000;
const t0 = 1000000000000;
const inicial = PreferenciasFocus(minutos: 25);

/// Una partida real de la versión 1, tal como la guarda la app. No cambiar:
/// las versiones nuevas tienen que poder leerla sin perder nada.
const partidaV1 = '''
{"version":1,"jugador":{"genero":"chica"},
 "focus":{"minutos":45,"modo":"profundo","descanso":"25_5"},
 "sesionActual":null,
 "historial":[{"id":"s1","config":{"modo":"normal","foco":1500000,"pausaMax":150000,"descansoCada":null,"descanso":0},
   "creada":1000000000000,"tramos":[{"t":"foco","d":1000000000000,"h":1000001500000}],
   "cortadaEn":null,"aventura":"torta_rocanon","mision":"torta_huevos","minimo":60000}],
 "inventario":[{"sesion":"s1","aventura":"torta_rocanon","mision":"torta_huevos","objeto":"huevos","cantidad":5,"fecha":1000001500000}],
 "bloqueo":{"modo":"soloElegidas","bloqueadas":["com.google.android.youtube"],"permitidas":[]},
 "eleccion":{"aventura":"torta_rocanon","mision":"torta_huevos"},
 "historiasLeidas":["torta_intro"]}
''';

void main() {
  test('lee una partida de la versión 1 sin perder nada', () {
    final g = GameSave.decode(partidaV1, focusInicial: inicial);
    expect(g.genero, Genero.chica);
    expect(g.focus.minutos, 45);
    expect(g.focus.modo, ModoFocus.profundo);
    expect(g.historial.single.estado(t0 + 99 * min), EstadoSesion.completada);
    expect(g.inventario.cantidad('huevos'), 5);
    expect(g.bloqueo.bloqueadas, {'com.google.android.youtube'});
    expect(g.misionElegida, 'torta_huevos');
    expect(g.historiasLeidas, {'torta_intro'});
  });

  test('guardar y leer da lo mismo', () {
    final g = GameSave.decode(partidaV1, focusInicial: inicial);
    final otra = GameSave.decode(g.encode(), focusInicial: inicial);
    expect(otra.encode(), g.encode());
  });

  test('vacía o rota: partida nueva', () {
    expect(GameSave.decode(null, focusInicial: inicial).historial, isEmpty);
    expect(GameSave.decode('{roto', focusInicial: inicial).focus.minutos, 25);
  });

  test('una recompensa rota no borra las demás', () {
    final roto = partidaV1.replaceFirst(
      '"inventario":[',
      '"inventario":[{"sesion":3},',
    );
    expect(
      GameSave.decode(
        roto,
        focusInicial: inicial,
      ).inventario.cantidad('huevos'),
      5,
    );
  });

  test(
    'cerrar la sesión: recompensa e historial en un solo paso, una sola vez',
    () {
      final s = Sesion(
        id: 's2',
        creada: t0,
        aventuraId: 'torta_rocanon',
        misionId: 'torta_leche',
        config: ConfigSesion.minutos(
          modo: ModoFocus.profundo,
          minutos: 25,
          porcentajePausa: 10,
        ),
      ).iniciar(t0);
      final g = const GameSave(
        focus: inicial,
        bloqueo: PreferenciasBloqueo(),
      ).copyWith(sesionActual: s);
      // En curso: nada.
      expect(g.cerrarSesion(motorAventuras, t0 + 10 * min).$2, isEmpty);
      final (cerrada, nuevas) = g.cerrarSesion(motorAventuras, t0 + 30 * min);
      // 25 min = 5 bloques × 100 litros.
      expect(nuevas.single.cantidad, 500);
      expect(cerrada.sesionActual, isNull);
      expect(cerrada.historial.single.id, 's2');
      expect(cerrada.inventario.cantidad('leche'), 500);
      // Si se reabre la app con la misma sesión (por ejemplo, no se llegó a
      // borrar), no se duplica.
      final otraVez = cerrada
          .copyWith(sesionActual: s)
          .cerrarSesion(motorAventuras, t0 + 31 * min)
          .$1;
      expect(otraVez.inventario.cantidad('leche'), 500);
      expect(otraVez.historial, hasLength(1));
    },
  );
}
