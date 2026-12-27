import 'package:flutter_test/flutter_test.dart';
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

List<Otorgamiento> completo(Aventura a, {int vuelta = 0, String id = 'p'}) => [
  for (final m in a.misiones)
    Otorgamiento(
      sesionId: '$id-${m.id}',
      aventuraId: a.id,
      misionId: m.id,
      objetoId: m.objetoId,
      cantidad: m.necesarios,
      fecha: 1,
      vuelta: vuelta,
    ),
];

Sesion sesion(String id, int minutos, String aventura) => Sesion(
  id: id,
  creada: t0,
  aventuraId: aventura,
  config: ConfigSesion.minutos(minutos: minutos, porcentajePausa: 10),
).iniciar(t0);

void main() {
  final tortaCompleta = Inventario(completo(torta));

  test('se rehace solo lo completo, sin otro capítulo a medias', () {
    expect(motorAventuras.puedeRehacer(torta, const Inventario()), isFalse);
    expect(motorAventuras.puedeRehacer(torta, tortaCompleta), isTrue);
    expect(motorAventuras.puedeRehacer(aguas, tortaCompleta), isFalse);
    // Con Aguas a medias, no.
    final aMedias = Inventario([
      ...tortaCompleta.registro,
      const Otorgamiento(
        sesionId: 'a',
        aventuraId: 'aguas_misteriosas',
        misionId: 'aguas_sirenas',
        objetoId: 'aguas_caracola_sirenas',
        cantidad: 10,
        fecha: 1,
      ),
    ]);
    expect(motorAventuras.puedeRehacer(torta, aMedias), isFalse);
    // Con las dos completas, cualquiera.
    final todo = Inventario([...tortaCompleta.registro, ...completo(aguas)]);
    expect(motorAventuras.puedeRehacer(torta, todo), isTrue);
    expect(motorAventuras.puedeRehacer(aguas, todo), isTrue);
  });

  test('cada vuelta tiene su número', () {
    expect(motorAventuras.nuevaVuelta(torta, tortaCompleta).numero, 1);
    final dos = Inventario([
      ...tortaCompleta.registro,
      ...completo(torta, vuelta: 1, id: 'v1'),
    ]);
    expect(motorAventuras.nuevaVuelta(torta, dos).numero, 2);
  });

  test('la vuelta cuenta desde cero, sin borrar nada', () {
    const v = Vuelta('torta_rocanon', 1);
    final vista = tortaCompleta.vista(v);
    expect(vista.registro, isEmpty);
    expect(motorAventuras.estado(torta, vista), EstadoAventura.disponible);
    expect(motorAventuras.elegibles(torta, vista).single.id, 'torta_huevos');
    // Del libro, solo el principio.
    expect(motorAventuras.historiasAbiertas(vista).map((ah) => ah.$2.id), [
      'torta_intro',
    ]);
    // Lo de antes sigue entero.
    expect(tortaCompleta.cantidad('huevos'), 18000);
    expect(
      motorAventuras.estado(torta, tortaCompleta),
      EstadoAventura.completada,
    );
  });

  test(
    'rehacer la torta: se suma lo nuevo, en orden, y después sigue Aguas',
    () {
      var g = GameSave(
        focus: const PreferenciasFocus(minutos: 25),
        inventario: tortaCompleta,
        aventuraElegida: 'torta_rocanon',
        repeticion: motorAventuras.nuevaVuelta(torta, tortaCompleta),
      );
      // Una sesión: huevos de la vuelta 1, sumados a los de antes.
      g = g.copyWith(sesionActual: sesion('r1', 25, 'torta_rocanon'));
      var (cerrada, nuevas) = g.cerrarSesion(motorAventuras, despues);
      expect(nuevas.single.misionId, 'torta_huevos');
      expect(nuevas.single.vuelta, 1);
      expect(
        cerrada.inventario.cantidad('huevos'),
        18000 + nuevas.single.cantidad,
      );
      expect(cerrada.repeticion, isNotNull);
      expect(
        motorAventuras.estado(torta, cerrada.enJuego),
        EstadoAventura.enProgreso,
      );
      // La misma sesión no da dos veces.
      expect(cerrada.cerrarSesion(motorAventuras, despues).$2, isEmpty);

      // Todo menos un poco de velas en la vuelta 1, y una sesión más.
      final casi = [
        for (final o in completo(torta, vuelta: 1, id: 'v1'))
          o.misionId == 'torta_velas'
              ? Otorgamiento(
                  sesionId: o.sesionId,
                  aventuraId: o.aventuraId,
                  misionId: o.misionId,
                  objetoId: o.objetoId,
                  cantidad: o.cantidad - 1,
                  fecha: 1,
                  vuelta: 1,
                )
              : o,
      ];
      g = cerrada.copyWith(
        inventario: Inventario([...cerrada.inventario.registro, ...casi]),
        sesionActual: sesion('r2', 5, 'torta_rocanon'),
      );
      (cerrada, nuevas) = g.cerrarSesion(motorAventuras, despues);
      expect(nuevas.single.misionId, 'torta_velas');
      // La vuelta terminó: ya no se rehace nada y sigue Aguas.
      expect(cerrada.repeticion, isNull);
      final (a, m) = motorAventuras.sugerida(
        cerrada.enJuego,
        aventuraId: cerrada.aventuraElegida,
      )!;
      expect((a.id, m.id), ('aguas_misteriosas', 'aguas_sirenas'));
      expect(
        motorAventuras.estado(aguas, cerrada.enJuego),
        EstadoAventura.disponible,
      );
    },
  );
}
