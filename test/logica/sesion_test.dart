import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/logica/sesion.dart';

const min = 60 * 1000;
const t0 = 1000000000000;

Sesion nueva({
  int minutos = 30,
  ModoFocus modo = ModoFocus.profundo,
  int? descansoCada,
  int descanso = 0,
}) => Sesion(
  id: 's1',
  creada: t0,
  config: ConfigSesion.fromJson({
    ...ConfigSesion.minutos(
      minutos: minutos,
      porcentajePausa: 10,
      descansoCadaMinutos: descansoCada,
      descansoMinutos: descanso,
    ).toJson(),
    // Los modos solo se leen de partidas viejas.
    'modo': modo.name,
  }),
);

void main() {
  test('pendiente hasta que empieza', () {
    final s = nueva();
    expect(s.estado(t0), EstadoSesion.pendiente);
    expect(s.focoRestante(t0), 30 * min);
  });

  test('cuenta el tiempo con la hora, sin depender de la app abierta', () {
    final s = nueva().iniciar(t0);
    expect(s.estado(t0 + 10 * min), EstadoSesion.activa);
    expect(s.focoHecho(t0 + 10 * min), 10 * min);
    expect(s.focoRestante(t0 + 10 * min), 20 * min);
    expect(s.transcurrido(t0 + 10 * min), 10 * min);
    // Mucho después (app cerrada, celular reiniciado): completa.
    expect(s.estado(t0 + 3 * 24 * 60 * min), EstadoSesion.completada);
    expect(s.focoHecho(t0 + 3 * 24 * 60 * min), 30 * min);
    expect(s.fin, t0 + 30 * min);
  });

  test('la pausa máxima es el 10 % del tiempo pedido', () {
    final s = nueva(minutos: 30);
    expect(s.config.pausaMaxMs, 3 * min);
  });

  test('pausar detiene el foco y corre el final', () {
    final s = nueva().iniciar(t0).pausar(t0 + 10 * min);
    expect(s.estado(t0 + 11 * min), EstadoSesion.pausada);
    expect(s.focoHecho(t0 + 11 * min), 10 * min);
    expect(s.pausaDisponible(t0 + 11 * min), 2 * min);
    final r = s.reanudar(t0 + 11 * min);
    expect(r.estado(t0 + 11 * min), EstadoSesion.activa);
    expect(r.fin, t0 + 31 * min);
    expect(r.pausaDisponible(t0 + 20 * min), 2 * min);
  });

  test('si no se reanuda, la pausa termina sola al agotarse', () {
    final s = nueva().iniciar(t0).pausar(t0 + 10 * min);
    expect(s.estado(t0 + 13 * min), EstadoSesion.activa);
    expect(s.pausaDisponible(t0 + 13 * min), 0);
    expect(s.puedePausar(t0 + 14 * min), isFalse);
    expect(s.pausar(t0 + 14 * min), same(s));
    expect(s.fin, t0 + 33 * min);
  });

  test('las pausas se suman: entre todas no pasan del máximo', () {
    var s = nueva().iniciar(t0);
    s = s.pausar(t0 + 5 * min).reanudar(t0 + 7 * min); // 2 min
    s = s.pausar(t0 + 10 * min); // queda 1 min
    expect(s.estado(t0 + 11 * min + 1), EstadoSesion.activa);
    expect(s.pausaUsada(t0 + 20 * min), 3 * min);
  });

  test('descansos programados, sin descanso al final', () {
    final s = nueva(minutos: 60, descansoCada: 25, descanso: 5).iniciar(t0);
    expect(s.tramos.map((t) => t.tipo).toList(), [
      TipoTramo.foco,
      TipoTramo.descanso,
      TipoTramo.foco,
      TipoTramo.descanso,
      TipoTramo.foco,
    ]);
    expect(s.estado(t0 + 26 * min), EstadoSesion.descanso);
    expect(s.proximoDescanso(t0), t0 + 25 * min);
    // Al terminar el descanso, sigue sola.
    expect(s.estado(t0 + 31 * min), EstadoSesion.activa);
    expect(s.fin, t0 + 70 * min);
  });

  test('si la sesión dura justo un múltiplo, no hay descanso al final', () {
    final s = nueva(minutos: 50, descansoCada: 25, descanso: 5).iniciar(t0);
    expect(s.tramos.where((t) => t.tipo == TipoTramo.descanso), hasLength(1));
    expect(s.fin, t0 + 55 * min);
  });

  test('volver antes de un descanso', () {
    final s = nueva(
      minutos: 60,
      descansoCada: 25,
      descanso: 5,
    ).iniciar(t0).reanudar(t0 + 27 * min);
    expect(s.estado(t0 + 27 * min), EstadoSesion.activa);
    expect(s.proximoDescanso(t0 + 27 * min), t0 + 52 * min);
    expect(s.fin, t0 + 67 * min);
  });

  test('descansar ahora: adelanta el descanso y corre el siguiente', () {
    final s = nueva(minutos: 60, descansoCada: 25, descanso: 5).iniciar(t0);
    expect(s.puedeDescansar(t0 + 10 * min), isTrue);
    final d = s.descansarAhora(t0 + 10 * min);
    expect(d.estado(t0 + 11 * min), EstadoSesion.descanso);
    expect(d.bloqueos(t0 + 10 * min).first.desde, t0 + 15 * min);
    // El próximo descanso llega 25 min de foco después de este, no antes.
    expect(d.proximoDescanso(t0 + 16 * min), t0 + 40 * min);
    // No se suman descansos: con 60 min de foco hay 2, igual que antes.
    expect(d.tramos.where((x) => x.tipo == TipoTramo.descanso), hasLength(2));
    expect(d.fin, t0 + 70 * min);
    // Sigue después de leerla guardada.
    final leida = Sesion.fromJson(d.toJson());
    expect(leida.desfaseMs, 10 * min);
    expect(
      leida.reanudar(t0 + 12 * min).proximoDescanso(t0 + 12 * min),
      t0 + 37 * min,
    );
  });

  test('sin descansos elegidos no se puede descansar', () {
    final s = nueva().iniciar(t0);
    expect(s.puedeDescansar(t0 + min), isFalse);
    expect(s.descansarAhora(t0 + min), same(s));
  });

  test('una sesión guardada sin desfase (versión anterior) se lee igual', () {
    final j = nueva().iniciar(t0).toJson()..remove('desfase');
    expect(Sesion.fromJson(j).desfaseMs, 0);
  });

  test('no se puede pausar en un descanso', () {
    final s = nueva(minutos: 60, descansoCada: 25, descanso: 5).iniciar(t0);
    expect(s.puedePausar(t0 + 26 * min), isFalse);
  });

  test('terminar antes: interrumpida, o cancelada si casi no empezó', () {
    final s = nueva().iniciar(t0);
    final cortada = s.terminar(t0 + 12 * min);
    expect(cortada.estado(t0 + 12 * min), EstadoSesion.interrumpida);
    expect(cortada.estado(t0 + 99 * min), EstadoSesion.interrumpida);
    expect(cortada.focoHecho(t0 + 99 * min), 12 * min);
    expect(cortada.bloqueos(t0 + 12 * min), isEmpty);
    expect(s.terminar(t0 + 20 * 1000).estado(t0 + min), EstadoSesion.cancelada);
  });

  test('toda sesión nueva es profunda', () {
    final c = ConfigSesion.minutos(minutos: 25, porcentajePausa: 10);
    expect(c.modo, ModoFocus.profundo);
  });

  test('terminar en profundo pierde el premio; en normal no', () {
    final p = nueva(modo: ModoFocus.profundo).iniciar(t0);
    expect(p.terminar(t0 + 12 * min).sinPremio, isTrue);
    final n = nueva(modo: ModoFocus.normal).iniciar(t0);
    expect(n.terminar(t0 + 12 * min).sinPremio, isFalse);
    // Se guarda; y una sesión de una versión anterior conserva su premio.
    final j = p.terminar(t0 + 12 * min).toJson();
    expect(Sesion.fromJson(j).sinPremio, isTrue);
    expect(Sesion.fromJson(j..remove('sinPremio')).sinPremio, isFalse);
  });

  test('una sesión terminada ya no cambia', () {
    final s = nueva().iniciar(t0);
    final c = s.terminar(t0 + 12 * min);
    expect(c.terminar(t0 + 13 * min), same(c));
    expect(c.pausar(t0 + 13 * min), same(c));
    expect(s.reanudar(t0 + 40 * min), same(s));
  });

  test('bloqueos: solo profundo, solo foco y solo lo que falta', () {
    final s = nueva(minutos: 60, descansoCada: 25, descanso: 5).iniciar(t0);
    final b = s.bloqueos(t0 + 26 * min);
    expect(b.map((t) => (t.desde, t.hasta)), [
      (t0 + 30 * min, t0 + 55 * min),
      (t0 + 60 * min, t0 + 70 * min),
    ]);
    expect(nueva(modo: ModoFocus.normal).iniciar(t0).bloqueos(t0), isEmpty);
    // En pausa no se bloquea.
    final p = s.pausar(t0 + 5 * min);
    expect(p.bloqueos(t0 + 5 * min).first.desde, t0 + 11 * min);
  });

  test('se guarda y se lee igual', () {
    final s = nueva(
      descansoCada: 25,
      descanso: 5,
    ).iniciar(t0).pausar(t0 + 3 * min);
    final leida = Sesion.fromJson(s.toJson());
    expect(leida.tramos, s.tramos);
    expect(leida.estado(t0 + 4 * min), EstadoSesion.pausada);
    expect(leida.config.descansoCadaMs, 25 * min);
  });

  test('adelantar (prueba) suma foco y puede completar la sesión', () {
    final s = nueva(minutos: 60).iniciar(t0);
    final a = s.adelantar(30 * min, t0 + 5 * min);
    expect(a.focoHecho(t0 + 5 * min), 35 * min);
    expect(a.estado(t0 + 5 * min), EstadoSesion.activa);
    final b = a.adelantar(30 * min, t0 + 5 * min);
    expect(b.estado(t0 + 5 * min), EstadoSesion.completada);
    expect(b.focoHecho(t0 + 5 * min), 60 * min);
    expect(identical(b.adelantar(30 * min, t0 + 5 * min), b), isTrue);
  });
}
