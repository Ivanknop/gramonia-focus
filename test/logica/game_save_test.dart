import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_core/logica.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/clasificacion.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/inventario.dart';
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

/// Una partida real de la versión 2 (app 0.2.0). Tampoco se cambia.
const partidaV2 = '''
{"version":2,"jugador":{"genero":"chico"},
 "focus":{"minutos":25,"descanso":"sin"},
 "sesionActual":null,
 "historial":[{"id":"s1","config":{"modo":"profundo","foco":1500000,"pausaMax":150000,"descansoCada":null,"descanso":0},
   "creada":1000000000000,"tramos":[{"t":"foco","d":1000000000000,"h":1000001500000}],
   "cortadaEn":null,"aventura":"torta_rocanon","mision":"torta_huevos","minimo":60000,"desfase":0,"sinPremio":false}],
 "inventario":[{"sesion":"s1","aventura":"torta_rocanon","mision":"torta_huevos","objeto":"huevos","cantidad":4500,"fecha":1000001500000}],
 "bloqueo":{"modo":"soloElegidas","bloqueadas":["com.google.android.youtube"],"permitidas":[],"aMano":["x"]},
 "eleccion":{"aventura":"torta_rocanon","mision":"torta_huevos"},
 "historiasLeidas":["torta_intro"],"primerCuentoVisto":true,"musica":false}
''';

/// Una partida de la versión 3 (app 0.4.0), con la torta completa. Tampoco
/// se cambia.
const partidaV3 = '''
{"version":3,"jugador":{"genero":"chica","nombre":"Regi"},
 "focus":{"minutos":25,"descanso":"sin"},
 "sesionActual":null,
 "historial":[{"id":"s1","config":{"modo":"profundo","foco":1500000,"pausaMax":150000,"descansoCada":null,"descanso":0},
   "creada":1000000000000,"tramos":[{"t":"foco","d":1000000000000,"h":1000001500000}],
   "cortadaEn":null,"aventura":"torta_rocanon","mision":"torta_velas","minimo":60000,"desfase":0,"sinPremio":false}],
 "inventario":[
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_huevos","objeto":"huevos","cantidad":18000,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_harina","objeto":"semillas","cantidad":2000,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_nectar","objeto":"nectar","cantidad":900,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_caracolas","objeto":"caracolas","cantidad":100,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_flores","objeto":"flores","cantidad":200,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_leche","objeto":"leche","cantidad":1000,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_chocolate","objeto":"chocolate","cantidad":50,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_rellenos","objeto":"rellenos","cantidad":130,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_pisos","objeto":"pisos_torta","cantidad":49,"fecha":1},
  {"sesion":"s1","aventura":"torta_rocanon","mision":"torta_velas","objeto":"velas","cantidad":4721,"fecha":2}],
 "bloqueo":{"modo":"soloElegidas","bloqueadas":["com.google.android.youtube"],"permitidas":[],"aMano":[]},
 "eleccion":{"aventura":"torta_rocanon","mision":"torta_velas"},
 "historiasLeidas":["torta_h_velas","torta_intro"],"primerCuentoVisto":true,"musica":true}
''';

GameSave leer(String? partida) =>
    GameSave.decode(partida, focusInicial: inicial);

void main() {
  test('lee una partida de la versión 2 sin perder nada', () {
    final g = leer(partidaV2);
    expect(g.genero, Genero.chico);
    expect(g.nombre, '');
    expect(g.inventario.cantidad('huevos'), 4500);
    expect(g.historial, hasLength(1));
    expect(g.bloqueo.bloqueadas, {'com.google.android.youtube'});
    expect(g.aventuraElegida, 'torta_rocanon');
    expect(g.primerCuentoVisto, isTrue);
    expect(g.musica, isFalse);
    // Lo ya juntado no cambia con la regla nueva de recompensas.
    final otra = leer(g.encode());
    expect(otra.inventario.cantidad('huevos'), 4500);
  });

  test('lee una partida de la versión 3 sin perder nada', () {
    final g = leer(partidaV3);
    expect(g.nombre, 'Regi');
    expect(g.inventario.registro, hasLength(10));
    expect(g.inventario.registro.every((o) => o.vuelta == 0), isTrue);
    expect(g.inventario.cantidad('velas'), 4721);
    expect(g.repeticion, isNull);
    expect(g.historiasLeidas, {'torta_h_velas', 'torta_intro'});
    // Guardada otra vez, las recompensas se escriben igual que antes.
    final j = jsonDecode(g.encode()) as Map<String, dynamic>;
    expect(j['version'], GameSave.version);
    expect((j['inventario'] as List).first, isNot(contains('vuelta')));
    expect(leer(g.encode()).inventario.cantidad('velas'), 4721);
  });

  test('la vuelta que se rehace y la de cada recompensa se guardan', () {
    final g = const GameSave(focus: inicial).copyWith(
      repeticion: const Vuelta('torta_rocanon', 2),
      inventario: const Inventario([
        Otorgamiento(
          sesionId: 'r',
          aventuraId: 'torta_rocanon',
          misionId: 'torta_huevos',
          objetoId: 'huevos',
          cantidad: 900,
          fecha: 1,
          vuelta: 2,
        ),
      ]),
    );
    final otra = leer(g.encode());
    expect(otra.repeticion!.aventuraId, 'torta_rocanon');
    expect(otra.repeticion!.numero, 2);
    expect(otra.inventario.registro.single.vuelta, 2);
    expect(otra.copyWith(sinRepeticion: true).repeticion, isNull);
  });

  test('el nombre se guarda', () {
    final g = const GameSave(focus: inicial).copyWith(nombre: 'Regi');
    expect(leer(g.encode()).nombre, 'Regi');
  });

  test('lee una partida de la versión 1 sin perder nada', () {
    final g = leer(partidaV1);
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
    final g = leer(v1);
    expect(g.focus.minutos, 45);
    expect(g.focus.descansoId, '25_5');
    expect(g.historial.single.config.modo, ModoFocus.normal);
    expect(g.inventario.cantidad('huevos'), 5);
    final s = g.sesionActual!;
    expect(s.estado(t0 + 10 * min), EstadoSesion.activa);
    expect(s.bloqueos(t0), isEmpty);
    // Guardada en la versión nueva, sigue igual.
    final otra = leer(g.encode());
    expect(otra.sesionActual!.config.modo, ModoFocus.normal);
    expect(otra.encode(), g.encode());
    // Y terminada antes, da lo hecho (2 bloques), con la regla de hoy.
    final t = t0 + 12 * min;
    final (fin, _) = otra
        .copyWith(sesionActual: otra.sesionActual!.terminar(t))
        .cerrarSesion(motorAventuras, t);
    expect(
      fin.inventario.cantidad('huevos') - 5,
      inInclusiveRange(2 * 900, 2 * 1980),
    );
  });

  test('v1: las permitidas elegidas a mano se respetan', () {
    final v1 = partidaV1.replaceFirst('"permitidas":[]', '"permitidas":["yt"]');
    final g = leer(v1);
    final b = g.bloqueo.conAutomaticas({'yt': GrupoApp.descansa});
    expect(b.permitidas, {'yt'});
    expect(b.bloqueadas, {'com.google.android.youtube'});
  });

  test('una partida nueva todavía no vio el primer cuento', () {
    final g = leer(null);
    expect(g.primerCuentoVisto, isFalse);
    // Una v1 que nunca llegó a elegir cómo hablarle, tampoco.
    final v1 = partidaV1.replaceFirst('"chica"', 'null');
    expect(leer(v1).primerCuentoVisto, isFalse);
  });

  test('la música y el cuento se guardan', () {
    final g = const GameSave(focus: inicial)
        .copyWith(musica: false, primerCuentoVisto: true);
    final l = leer(g.encode());
    expect(l.musica, isFalse);
    expect(l.primerCuentoVisto, isTrue);
  });

  test('guardar y leer da lo mismo', () {
    final g = leer(partidaV1);
    final otra = leer(g.encode());
    expect(otra.encode(), g.encode());
  });

  test('vacía o rota: partida nueva', () {
    expect(leer(null).historial, isEmpty);
    expect(leer('{roto').focus.minutos, 25);
  });

  test('una recompensa rota no borra las demás', () {
    final roto = partidaV1.replaceFirst(
      '"inventario":[',
      '"inventario":[{"sesion":3},',
    );
    expect(leer(roto).inventario.cantidad('huevos'), 5);
  });

  test(
    'cerrar la sesión: recompensa e historial en un solo paso, una sola vez',
    () {
      final s = Sesion(
        id: 's2',
        creada: t0,
        aventuraId: 'torta_rocanon',
        misionId: 'torta_huevos',
        config: ConfigSesion.minutos(minutos: 25, porcentajePausa: 10),
      ).iniciar(t0);
      final g = const GameSave(
        focus: inicial,
        bloqueo: PreferenciasBloqueo(),
      ).copyWith(sesionActual: s);
      // En curso: nada.
      expect(g.cerrarSesion(motorAventuras, t0 + 10 * min).$2, isEmpty);
      final (cerrada, nuevas) = g.cerrarSesion(motorAventuras, t0 + 30 * min);
      // 25 min = 5 bloques de 900 a 1.980 huevos.
      final huevos = nuevas.single.cantidad;
      expect(huevos, inInclusiveRange(4500, 9900));
      expect(cerrada.sesionActual, isNull);
      expect(cerrada.historial.single.id, 's2');
      expect(cerrada.inventario.cantidad('huevos'), huevos);
      // Si se reabre la app con la misma sesión (por ejemplo, no se llegó a
      // borrar), no se duplica.
      final otraVez = cerrada
          .copyWith(sesionActual: s)
          .cerrarSesion(motorAventuras, t0 + 31 * min)
          .$1;
      expect(otraVez.inventario.cantidad('huevos'), huevos);
      expect(otraVez.historial, hasLength(1));
    },
  );
}
