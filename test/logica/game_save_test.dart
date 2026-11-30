import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/clasificacion.dart';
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
    // Ya jugaba: no vuelve al primer cuento. Música prendida.
    expect(g.primerCuentoVisto, isTrue);
    expect(g.musica, isTrue);
    expect(g.historial.single.estado(t0 + 99 * min), EstadoSesion.completada);
    expect(g.inventario.cantidad('huevos'), 5);
    expect(g.bloqueo.bloqueadas, {'com.google.android.youtube'});
    expect(g.misionElegida, 'torta_huevos');
    expect(g.historiasLeidas, {'torta_intro'});
  });

  test('v1 en modo normal, con una sesión normal en curso: no pierde nada', () {
    final v1 = partidaV1
        .replaceFirst('"modo":"profundo"', '"modo":"normal"')
        .replaceFirst(
          '"sesionActual":null',
          '"sesionActual":{"id":"s9","config":{"modo":"normal","foco":1500000,'
              '"pausaMax":150000,"descansoCada":null,"descanso":0},'
              '"creada":$t0,"tramos":[{"t":"foco","d":$t0,"h":${t0 + 25 * min}}],'
              '"cortadaEn":null,"aventura":"torta_rocanon",'
              '"mision":"torta_huevos","minimo":60000}',
        );
    final g = GameSave.decode(v1, focusInicial: inicial);
    expect(g.focus.minutos, 45);
    expect(g.focus.descansoId, '25_5');
    expect(g.historial.single.config.modo, ModoFocus.normal);
    expect(g.inventario.cantidad('huevos'), 5);
    final s = g.sesionActual!;
    expect(s.estado(t0 + 10 * min), EstadoSesion.activa);
    expect(s.bloqueos(t0), isEmpty);
    // Guardada en la versión nueva, sigue igual.
    final otra = GameSave.decode(g.encode(), focusInicial: inicial);
    expect(otra.sesionActual!.config.modo, ModoFocus.normal);
    expect(otra.encode(), g.encode());
    // Y terminada antes, da lo hecho como cuando empezó (2 bloques).
    final t = t0 + 12 * min;
    final (fin, _) = otra
        .copyWith(sesionActual: otra.sesionActual!.terminar(t))
        .cerrarSesion(motorAventuras, t);
    expect(fin.inventario.cantidad('huevos'), 5 + 1800);
  });

  test('v1: las permitidas elegidas a mano se respetan', () {
    final v1 = partidaV1.replaceFirst('"permitidas":[]', '"permitidas":["yt"]');
    final g = GameSave.decode(v1, focusInicial: inicial);
    final b = g.bloqueo.conAutomaticas({'yt': GrupoApp.descansa});
    expect(b.permitidas, {'yt'});
    expect(b.bloqueadas, {'com.google.android.youtube'});
  });

  test('una partida nueva todavía no vio el primer cuento', () {
    final g = GameSave.decode(null, focusInicial: inicial);
    expect(g.primerCuentoVisto, isFalse);
    // Una v1 que nunca llegó a elegir cómo hablarle, tampoco.
    final v1 = partidaV1.replaceFirst('"chica"', 'null');
    expect(
      GameSave.decode(v1, focusInicial: inicial).primerCuentoVisto,
      isFalse,
    );
  });

  test('la música y el cuento se guardan', () {
    final g = const GameSave(focus: inicial)
        .copyWith(musica: false, primerCuentoVisto: true);
    final l = GameSave.decode(g.encode(), focusInicial: inicial);
    expect(l.musica, isFalse);
    expect(l.primerCuentoVisto, isTrue);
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
        config: ConfigSesion.minutos(minutos: 25, porcentajePausa: 10),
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
