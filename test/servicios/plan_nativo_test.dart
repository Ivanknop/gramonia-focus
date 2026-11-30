import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/textos.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/sesion.dart';
import 'package:gramonia_focus/servicios/almacen.dart';
import 'package:gramonia_focus/servicios/plan_nativo.dart';

const min = 60 * 1000;
const t0 = 1000000000000;

Sesion sesion(ModoFocus modo) => Sesion(
  id: 's',
  creada: t0,
  config: ConfigSesion.fromJson({
    ...ConfigSesion.minutos(
      minutos: 60,
      porcentajePausa: 10,
      descansoCadaMinutos: 25,
      descansoMinutos: 5,
    ).toJson(),
    'modo': modo.name,
  }),
).iniciar(t0);

void main() {
  test('sin sesión: nada que bloquear ni avisar', () {
    final j = jsonDecode(planNativo(null, const PreferenciasBloqueo(), t0));
    expect(j['bloqueos'], isEmpty);
    expect(j['avisos'], isEmpty);
  });

  test('profundo: bloquea en el foco y avisa descansos y final', () {
    final b = const PreferenciasBloqueo().alternar('yt');
    final j = jsonDecode(planNativo(sesion(ModoFocus.profundo), b, t0 + min));
    expect(j['bloqueos'], [
      [t0, t0 + 25 * min],
      [t0 + 30 * min, t0 + 55 * min],
      [t0 + 60 * min, t0 + 70 * min],
    ]);
    expect(j['bloqueadas'], ['yt']);
    expect(j['modo'], 'soloElegidas');
    final titulos = [for (final a in j['avisos']) a['titulo']];
    expect(titulos, [
      Textos.notifDescansoTitulo,
      Textos.notifVueltaTitulo,
      Textos.notifDescansoTitulo,
      Textos.notifVueltaTitulo,
      Textos.notifTerminoTitulo,
    ]);
    expect(j['avisos'].last['cuando'], t0 + 70 * min);
  });

  test('normal: avisa pero no bloquea', () {
    final j = jsonDecode(
      planNativo(sesion(ModoFocus.normal), const PreferenciasBloqueo(), t0),
    );
    expect(j['bloqueos'], isEmpty);
    expect(j['avisos'], isNotEmpty);
  });

  test('pausa que se acaba sola: avisa que sigue', () {
    final s = sesion(ModoFocus.profundo).pausar(t0 + 5 * min);
    final titulos = [for (final a in avisos(s, t0 + 5 * min)) a['titulo']];
    expect(titulos.first, Textos.notifPausaTitulo);
  });

  test('sesión terminada antes: sin avisos', () {
    final s = sesion(ModoFocus.profundo).terminar(t0 + 5 * min);
    expect(avisos(s, t0 + 5 * min), isEmpty);
    expect(
      jsonDecode(
        planNativo(s, const PreferenciasBloqueo(), t0 + 5 * min),
      )['bloqueos'],
      isEmpty,
    );
  });

  test('el archivo de la partida se reemplaza entero', () async {
    final dir = await Directory.systemTemp.createTemp('gramonia');
    addTearDown(() => dir.delete(recursive: true));
    final a = AlmacenArchivo(carpeta: dir);
    expect(await a.leer(), isNull);
    await a.escribir('uno');
    await a.escribir('dos');
    expect(await a.leer(), 'dos');
    expect(File('${dir.path}/partida.json.tmp').existsSync(), isFalse);
  });

  test('si se cortó antes de renombrar, se lee el temporal', () async {
    final dir = await Directory.systemTemp.createTemp('gramonia');
    addTearDown(() => dir.delete(recursive: true));
    File('${dir.path}/partida.json.tmp').writeAsStringSync('casi');
    expect(await AlmacenArchivo(carpeta: dir).leer(), 'casi');
  });
}
