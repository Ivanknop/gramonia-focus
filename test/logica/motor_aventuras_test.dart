import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/logica/aventura.dart';
import 'package:gramonia_focus/logica/inventario.dart';
import 'package:gramonia_focus/logica/motor_aventuras.dart';
import 'package:gramonia_focus/logica/sesion.dart';

const min = 60 * 1000;
const t0 = 1000000000000;

const objeto = Objeto(
  id: 'o',
  nombre: 'o',
  nombrePlural: 'os',
  descripcion: '',
);
const aventuraA = Aventura(
  id: 'a',
  nombre: 'A',
  descripcion: '',
  cuentoDeOrigen: '',
  personajes: [],
  objetos: [
    Objeto(id: 'x', nombre: 'x', nombrePlural: 'xs', descripcion: ''),
    Objeto(id: 'y', nombre: 'y', nombrePlural: 'ys', descripcion: ''),
    Objeto(id: 'z', nombre: 'z', nombrePlural: 'zs', descripcion: ''),
  ],
  misiones: [
    Mision(id: 'mx', titulo: '', descripcion: '', objetoId: 'x', necesarios: 4),
    Mision(id: 'my', titulo: '', descripcion: '', objetoId: 'y', necesarios: 3),
    Mision(
      id: 'mz',
      titulo: '',
      descripcion: '',
      objetoId: 'z',
      necesarios: 2,
      requiere: ['mx', 'my'],
      esFinal: true,
    ),
  ],
  historias: [
    Historia(id: 'h0', titulo: '', desbloqueo: AlEmpezar(), lineas: []),
    Historia(id: 'hx', titulo: '', desbloqueo: AlCompletar('mx'), lineas: []),
  ],
  recompensa: ReglaRecompensa(minutosPorBloque: 5),
);
const aventuraB = Aventura(
  id: 'b',
  nombre: 'B',
  descripcion: '',
  cuentoDeOrigen: '',
  personajes: [],
  objetos: [objeto],
  misiones: [
    Mision(id: 'mo', titulo: '', descripcion: '', objetoId: 'o', necesarios: 1),
  ],
  historias: [],
  recompensa: ReglaRecompensa(minutosPorBloque: 10),
  requiere: ['a'],
);
const motor = MotorAventuras([aventuraA, aventuraB]);

Sesion sesion(String id, int minutos, {String? mision, int? cortarEn}) {
  var s = Sesion(
    id: id,
    creada: t0,
    aventuraId: 'a',
    misionId: mision,
    // Normal (de una partida vieja): terminar antes da lo hecho.
    config: ConfigSesion(
      modo: ModoFocus.normal,
      focoMs: minutos * min,
      pausaMaxMs: minutos * min ~/ 10,
    ),
  ).iniciar(t0);
  if (cortarEn != null) s = s.terminar(t0 + cortarEn * min);
  return s;
}

const despues = t0 + 1000 * min;

void main() {
  test('una sesión completa da una unidad cada 5 minutos', () {
    final r = motor.recompensas(
      sesion('s', 10, mision: 'my'),
      const Inventario(),
      despues,
    );
    expect(r, hasLength(1));
    expect(r.single.objetoId, 'y');
    expect(r.single.cantidad, 2);
  });

  test('una sesión completa y corta da al menos 1', () {
    final r = motor.recompensas(sesion('s', 2), const Inventario(), despues);
    expect(r.single.cantidad, 1);
  });

  test('cortada antes: cuenta los minutos hechos', () {
    final r = motor.recompensas(
      sesion('s', 30, cortarEn: 12),
      const Inventario(),
      despues,
    );
    expect(r.single.cantidad, 2);
    expect(
      motor.recompensas(
        sesion('s', 30, cortarEn: 3),
        const Inventario(),
        despues,
      ),
      isEmpty,
    );
  });

  test('en curso no da nada', () {
    expect(
      motor.recompensas(sesion('s', 30), const Inventario(), t0 + 10 * min),
      isEmpty,
    );
  });

  test('lo que sobra pasa a la siguiente misión, y se abre la final', () {
    // 45 min = 9 unidades: 4 x, 3 y, 2 z.
    final r = motor.recompensas(
      sesion('s', 45, mision: 'mx'),
      const Inventario(),
      despues,
    );
    expect(
      [for (final o in r) (o.misionId, o.cantidad)],
      [('mx', 4), ('my', 3), ('mz', 2)],
    );
    final inv = const Inventario().sumar(r);
    expect(motor.estado(aventuraA, inv), EstadoAventura.completada);
    expect(motor.estado(aventuraB, inv), EstadoAventura.disponible);
  });

  test('una misma sesión nunca da dos veces', () {
    final s = sesion('s', 10);
    final r = motor.recompensas(s, const Inventario(), despues);
    final inv = const Inventario().sumar(r);
    expect(motor.recompensas(s, inv, despues), isEmpty);
    expect(inv.sumar(r).registro, hasLength(1));
  });

  test('una misión necesita varias sesiones', () {
    var inv = const Inventario();
    inv = inv.sumar(
      motor.recompensas(sesion('1', 10, mision: 'mx'), inv, despues),
    );
    expect(motor.completa(aventuraA.misiones[0], inv), isFalse);
    expect(motor.estado(aventuraA, inv), EstadoAventura.enProgreso);
    inv = inv.sumar(
      motor.recompensas(sesion('2', 10, mision: 'mx'), inv, despues),
    );
    expect(motor.completa(aventuraA.misiones[0], inv), isTrue);
    expect(inv.cantidad('x'), 4);
  });

  test('estados y orden de aventuras', () {
    expect(
      motor.estado(aventuraA, const Inventario()),
      EstadoAventura.disponible,
    );
    expect(
      motor.estado(aventuraB, const Inventario()),
      EstadoAventura.noIniciada,
    );
  });

  test('la misión final espera a las demás', () {
    final final_ = aventuraA.misiones[2];
    expect(
      motor.misionDisponible(aventuraA, final_, const Inventario()),
      isFalse,
    );
    expect(motor.elegibles(aventuraA, const Inventario()).map((m) => m.id), [
      'mx',
      'my',
    ]);
  });

  test('sugerida: la elegida, si no la primera que se pueda', () {
    expect(
      motor
          .sugerida(const Inventario(), aventuraId: 'a', misionId: 'my')!
          .$2
          .id,
      'my',
    );
    expect(motor.sugerida(const Inventario(), aventuraId: 'b')!.$2.id, 'mx');
    expect(motor.sugerida(const Inventario())!.$2.id, 'mx');
  });

  test('historias se abren al empezar y al completar misiones', () {
    expect(motor.historiasAbiertas(const Inventario()).map((e) => e.$2.id), [
      'h0',
    ]);
    final inv = const Inventario().sumar(
      motor.recompensas(
        sesion('s', 20, mision: 'mx'),
        const Inventario(),
        despues,
      ),
    );
    expect(motor.historiasAbiertas(inv).map((e) => e.$2.id), ['h0', 'hx']);
  });

  test('inventario: fechas y totales', () {
    final inv = const Inventario()
        .sumar([
          const Otorgamiento(
            sesionId: '1',
            aventuraId: 'a',
            misionId: 'mx',
            objetoId: 'x',
            cantidad: 2,
            fecha: 5,
          ),
        ])
        .sumar([
          const Otorgamiento(
            sesionId: '2',
            aventuraId: 'a',
            misionId: 'mx',
            objetoId: 'x',
            cantidad: 1,
            fecha: 9,
          ),
        ]);
    expect(inv.cantidad('x'), 3);
    expect(inv.primeraVez('x'), 5);
    expect(inv.primeraVez('y'), isNull);
    expect(inv.distintos, 1);
    expect(inv.total, 3);
  });

  test('fecha en que se completó la aventura', () {
    expect(motor.fechaCompletada(aventuraA, const Inventario()), isNull);
    final r = motor.recompensas(
      sesion('s', 45, mision: 'mx'),
      const Inventario(),
      despues,
    );
    expect(
      motor.fechaCompletada(aventuraA, const Inventario().sumar(r)),
      despues,
    );
  });

  test('festejo: las historias del objetivo final', () {
    expect(aventuraA.misionFinal!.id, 'mz');
    expect(aventuraA.festejo, isEmpty);
  });

  group('al azar: cada bloque da entre el 3 y el 8 %', () {
    const a = Aventura(
      id: 'p',
      nombre: '',
      descripcion: '',
      cuentoDeOrigen: '',
      personajes: [],
      objetos: [
        Objeto(
          id: 'h',
          nombre: 'huevo',
          nombrePlural: 'huevos',
          descripcion: '',
        ),
        Objeto(id: 'v', nombre: 'vela', nombrePlural: 'velas', descripcion: ''),
      ],
      misiones: [
        Mision(
          id: 'mh',
          titulo: '',
          descripcion: '',
          objetoId: 'h',
          necesarios: 1000,
        ),
        Mision(
          id: 'mv',
          titulo: '',
          descripcion: '',
          objetoId: 'v',
          necesarios: 49,
        ),
      ],
      historias: [],
      recompensa: ReglaRecompensa(),
    );
    const m = MotorAventuras([a]);
    Sesion de(String id, int minutos) => Sesion(
      id: id,
      creada: t0,
      aventuraId: 'p',
      misionId: 'mh',
      config: ConfigSesion.minutos(minutos: minutos, porcentajePausa: 10),
    ).iniciar(t0);
    int huevos(String id, int minutos) => m
        .recompensas(de(id, minutos), const Inventario(), despues)
        .first
        .cantidad;

    test('un bloque, siempre dentro del rango y no siempre lo mismo', () {
      final vistos = {for (var i = 0; i < 2000; i++) huevos('$t0-$i', 5)};
      expect(vistos.reduce(math.min), greaterThanOrEqualTo(30));
      expect(vistos.reduce(math.max), lessThanOrEqualTo(80));
      // Salen también los dos extremos.
      expect(vistos, containsAll([30, 80]));
    });

    test('varios bloques se suman, cada uno con su azar', () {
      for (var i = 0; i < 200; i++) {
        expect(huevos('s$i', 25), inInclusiveRange(5 * 30, 5 * 80));
      }
    });

    test('la misma sesión da siempre lo mismo', () {
      expect(huevos('igual', 25), huevos('igual', 25));
    });

    test('lo que sobra pasa a la otra misión, sin pasarse nunca', () {
      final r = m.recompensas(de('3', 1000), const Inventario(), despues);
      expect(
        [for (final o in r) (o.objetoId, o.cantidad)],
        [('h', 1000), ('v', 49)],
      );
    });

    test('con números chicos, enteros dentro del rango y al menos 1', () {
      const r = ReglaRecompensa();
      expect(r.rango(1000), (30, 80));
      expect(r.rango(49), (2, 3));
      expect(r.rango(4), (1, 1));
    });

    test('tiempo estimado', () {
      // 1000 / 55 → 19 bloques; 49 / 2,5 → 20 bloques.
      expect(m.minutosEstimados(a), 39 * 5);
    });
  });

  test('el primer cuento es la primera historia que se abre al empezar', () {
    expect(motor.primerCuento()!.$2.id, 'h0');
    expect(motor.primerCuento('a')!.$2.id, 'h0');
    expect(motor.primerCuento('no existe')!.$2.id, 'h0');
  });

  test('se puede elegir cualquier aventura que no espere a otra', () {
    expect(motor.jugables(const Inventario()).map((a) => a.id), ['a']);
  });

  test('miles', () {
    expect(miles(18000), '18.000');
    expect(miles(4721), '4.721');
    expect(miles(900), '900');
  });
}
