import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/aventura_aguas.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/logica/aventura.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/inventario.dart';
import 'package:gramonia_focus/logica/motor_aventuras.dart';
import 'package:gramonia_focus/logica/sesion.dart';

const min = 60 * 1000;
const t0 = 1000000000000;
const despues = t0 + 1000 * min;

final torta = motorAventuras.aventura('torta_rocanon')!;
final aguas = motorAventuras.aventura('aguas_misteriosas')!;

/// Todo lo de [a] juntado (o lo de las misiones que se nombran).
List<Otorgamiento> completo(Aventura a, {Set<String>? solo}) => [
  for (final m in a.misiones)
    if (solo == null || solo.contains(m.id))
      Otorgamiento(
        sesionId: 'previa-${m.id}',
        aventuraId: a.id,
        misionId: m.id,
        objetoId: m.objetoId,
        cantidad: m.necesarios,
        fecha: 1,
      ),
];

final tortaCompleta = Inventario(completo(torta));

Sesion sesion(String id, int minutos, {String? aventura, String? mision}) =>
    Sesion(
      id: id,
      creada: t0,
      aventuraId: aventura,
      misionId: mision,
      config: ConfigSesion.minutos(minutos: minutos, porcentajePausa: 10),
    ).iniciar(t0);

void main() {
  test('es una aventura aparte, que se abre al completar la torta', () {
    expect(aventuras.map((a) => a.id), ['torta_rocanon', 'aguas_misteriosas']);
    expect(aguas.requiere, ['torta_rocanon']);
    final nada = const Inventario();
    expect(motorAventuras.estado(aguas, nada), EstadoAventura.noIniciada);
    expect(motorAventuras.jugables(nada).map((a) => a.id), ['torta_rocanon']);
    expect(
      motorAventuras.historiasAbiertas(nada).map((ah) => ah.$1.id),
      isNot(contains('aguas_misteriosas')),
    );
    // Con la torta casi completa, todavía no.
    final casi = Inventario(
      completo(
        torta,
        solo: {
          for (final m in torta.misiones)
            if (!m.esFinal) m.id,
        },
      ),
    );
    expect(motorAventuras.estado(aguas, casi), EstadoAventura.noIniciada);

    expect(
      motorAventuras.estado(aguas, tortaCompleta),
      EstadoAventura.disponible,
    );
    // Quien venía con la torta sigue sola con Aguas.
    final (a, m) = motorAventuras.sugerida(
      tortaCompleta,
      aventuraId: 'torta_rocanon',
      misionId: 'torta_velas',
    )!;
    expect((a.id, m.id), ('aguas_misteriosas', 'aguas_sirenas'));
    // Se abre la historia del principio (los preparativos).
    expect(
      [
        for (final (av, h) in motorAventuras.historiasAbiertas(tortaCompleta))
          if (av.id == aguas.id) h.id,
      ],
      ['aguas_intro'],
    );
  });

  test('protagonista, SirenHadas y lorito; parche y garfio no se juntan', () {
    expect(
      aguas.personaje('caperucita_arandano')!.nombre,
      'Caperucita Morado Arándano',
    );
    expect(aguas.personaje('sirenhadas'), isNotNull);
    expect(aguas.personaje('lorito'), isNotNull);
    for (final o in aguas.objetos) {
      expect(o.id, startsWith('aguas_caracola_'));
    }
    // Las SirenHadas guían cada misión.
    for (final m in aguas.misiones) {
      expect(m.personajes, containsAll(['caperucita_arandano', 'sirenhadas']));
    }
    // Y aparecen en todas las historias.
    for (final h in aguas.historias) {
      expect(
        h.lineas.map((l) => l.quien),
        contains('sirenhadas'),
        reason: h.id,
      );
    }
  });

  test('SirenHadas y siete islas, en orden, de a una', () {
    var inv = tortaCompleta;
    final orden = <String>[];
    final abiertas = <List<String>>[];
    List<String> historias(Inventario i) => [
      for (final (a, h) in motorAventuras.historiasAbiertas(i))
        if (a.id == aguas.id) h.id,
    ];
    for (
      var libres = motorAventuras.elegibles(aguas, inv);
      libres.isNotEmpty;
      libres = motorAventuras.elegibles(aguas, inv)
    ) {
      expect(libres, hasLength(1));
      final m = libres.single;
      orden.add(m.id);
      final antes = historias(inv);
      inv = Inventario([
        ...inv.registro,
        ...completo(aguas, solo: {m.id}),
      ]);
      abiertas.add(historias(inv).where((h) => !antes.contains(h)).toList());
    }
    expect(orden, ['aguas_sirenas', ...islasAguas]);
    expect(abiertas, [
      ['aguas_h_sirenas'],
      for (var i = 1; i <= 6; i++) ['aguas_h_isla_$i'],
      ['aguas_h_isla_7', 'aguas_h_isla_negra'],
    ]);
    expect(motorAventuras.estado(aguas, inv), EstadoAventura.completada);
    // La torta no cambió.
    for (final m in torta.misiones) {
      expect(motorAventuras.completa(m, inv), isTrue);
      expect(inv.cantidad(m.objetoId), m.necesarios);
    }
  });

  test('el festejo: la Isla Morada y el misterio de la Isla Negra', () {
    expect(aguas.misionFinal!.id, 'aguas_isla_7');
    expect(aguas.festejo.map((h) => h.id), [
      'aguas_h_isla_7',
      'aguas_h_isla_negra',
    ]);
    expect(aguas.premio, isNull);
    expect(aguas.festejoTitulo, isNotNull);
  });

  test('cantidades y tiempo, con la misma regla que la torta', () {
    expect(aguas.recompensa, same(torta.recompensa));
    expect(aguas.mision('aguas_sirenas')!.necesarios, caracolasSirenas);
    for (final id in islasAguas) {
      expect(aguas.mision(id)!.necesarios, caracolasPorIsla);
    }
    expect(motorAventuras.unidades(aguas, const Inventario()), (
      0,
      caracolasSirenas + 7 * caracolasPorIsla,
    ));
    expect(motorAventuras.minutosEstimados(aguas), inInclusiveRange(480, 560));
    for (final m in aguas.misiones) {
      final (minimo, maximo) = aguas.recompensa.rango(m.necesarios);
      expect(minimo, lessThan(maximo), reason: m.id);
    }
  });

  test('una sesión de Focus da caracolas de Aguas, una sola vez', () {
    final s = sesion('s1', 25, aventura: 'aguas_misteriosas');
    final r = motorAventuras.recompensas(s, tortaCompleta, despues);
    expect(r, hasLength(1));
    expect(r.single.objetoId, 'aguas_caracola_sirenas');
    expect(r.single.aventuraId, 'aguas_misteriosas');
    // 5 bloques, cada uno entre 5 y 11 caracolas.
    expect(r.single.cantidad, inInclusiveRange(25, 55));
    // Calcularlo otra vez da lo mismo.
    expect(
      motorAventuras.recompensas(s, tortaCompleta, despues).single.cantidad,
      r.single.cantidad,
    );
    final inv = tortaCompleta.sumar(r);
    expect(motorAventuras.recompensas(s, inv, despues), isEmpty);
    expect(inv.sumar(r).registro, hasLength(inv.registro.length));
    // Las caracolas de la torta siguen igual.
    expect(inv.cantidad('caracolas'), 100);
    expect(motorAventuras.estado(aguas, inv), EstadoAventura.enProgreso);
  });

  test('lo que sobra de las SirenHadas pasa a la Isla Roja', () {
    final inv = Inventario([
      ...tortaCompleta.registro,
      const Otorgamiento(
        sesionId: 'p',
        aventuraId: 'aguas_misteriosas',
        misionId: 'aguas_sirenas',
        objetoId: 'aguas_caracola_sirenas',
        cantidad: caracolasSirenas - 1,
        fecha: 1,
      ),
    ]);
    final r = motorAventuras.recompensas(
      sesion('s2', 25, aventura: 'aguas_misteriosas'),
      inv,
      despues,
    );
    expect(r.map((o) => o.misionId), ['aguas_sirenas', 'aguas_isla_1']);
    expect(r.first.cantidad, 1);
    expect(r.last.objetoId, 'aguas_caracola_isla_1');
  });

  test('el progreso de Aguas se guarda y se lee sin tocar la torta', () {
    var g = GameSave(
      focus: const PreferenciasFocus(minutos: 25),
      inventario: tortaCompleta,
      aventuraElegida: 'torta_rocanon',
      historiasLeidas: const {'torta_intro', 'torta_h_velas'},
      primerCuentoVisto: true,
    );
    // Una sesión que termina con la torta completa va a Aguas.
    g = g.copyWith(
      sesionActual: sesion('s3', 25, aventura: 'aguas_misteriosas'),
    );
    final (cerrada, nuevas) = g.cerrarSesion(motorAventuras, despues);
    expect(nuevas.single.objetoId, 'aguas_caracola_sirenas');
    final leida = GameSave.decode(
      cerrada
          .copyWith(
            historiasLeidas: {...cerrada.historiasLeidas, 'aguas_intro'},
          )
          .encode(),
      focusInicial: const PreferenciasFocus(minutos: 25),
    );
    expect(
      leida.inventario.cantidad('aguas_caracola_sirenas'),
      nuevas.single.cantidad,
    );
    expect(leida.historiasLeidas, contains('aguas_intro'));
    expect(leida.historial.map((s) => s.id), ['s3']);
    for (final m in torta.misiones) {
      expect(leida.inventario.cantidad(m.objetoId), m.necesarios);
    }
    expect(
      motorAventuras.estado(aguas, leida.inventario),
      EstadoAventura.enProgreso,
    );
    expect(
      motorAventuras.estado(torta, leida.inventario),
      EstadoAventura.completada,
    );
  });
}
