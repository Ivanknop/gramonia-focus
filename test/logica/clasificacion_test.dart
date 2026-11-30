import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/apps_conocidas.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/clasificacion.dart';

GrupoApp g(
  String paquete, {
  String nombre = '',
  String? categoria,
  bool navegador = false,
}) => clasificador.grupo(
  paquete: paquete,
  nombre: nombre,
  categoria: categoria,
  navegador: navegador,
);

void main() {
  test('apps conocidas', () {
    for (final p in [
      'com.google.android.gm',
      'com.google.android.calendar',
      'com.google.android.keep',
      'com.google.android.apps.maps',
      'com.mercadopago.wallet',
    ]) {
      expect(g(p), GrupoApp.permitida, reason: p);
    }
    for (final p in [
      'com.instagram.android',
      'com.zhiliaoapp.musically',
      'com.google.android.youtube',
      'com.netflix.mediaclient',
      'com.android.chrome',
    ]) {
      expect(g(p), GrupoApp.descansa, reason: p);
    }
    for (final p in ['com.whatsapp', 'com.spotify.music']) {
      expect(g(p), GrupoApp.siNecesitas, reason: p);
    }
  });

  test('por categoría', () {
    for (final c in ['juego', 'video', 'social', 'noticias']) {
      expect(g('x', categoria: c), GrupoApp.descansa, reason: c);
    }
    for (final c in ['productividad', 'mapas', 'imagen']) {
      expect(g('x', categoria: c), GrupoApp.permitida, reason: c);
    }
    expect(g('x', categoria: 'audio'), GrupoApp.siNecesitas);
    expect(g('x'), GrupoApp.descansa, reason: 'no se sabe');
  });

  test('lo conocido manda sobre la categoría', () {
    expect(g('com.whatsapp', categoria: 'social'), GrupoApp.siNecesitas);
    expect(
      g('com.google.android.youtube', categoria: 'productividad'),
      GrupoApp.descansa,
    );
  });

  test('un navegador descansa aunque diga productividad', () {
    expect(
      g('x', categoria: 'productividad', navegador: true),
      GrupoApp.descansa,
    );
  });

  test('por palabra entera del nombre, con o sin tilde', () {
    expect(g('x', nombre: 'Cámara'), GrupoApp.permitida);
    expect(g('x', nombre: 'Banco Provincia'), GrupoApp.permitida);
    expect(g('x', nombre: 'Cuenta DNI'), GrupoApp.permitida);
    expect(g('x', nombre: 'Bancolandia'), GrupoApp.descansa);
    // Un juego no se permite por su nombre.
    expect(
      g('x', nombre: 'Bank Robber', categoria: 'juego'),
      GrupoApp.descansa,
    );
  });

  test('la lista se arma sola y respeta lo cambiado a mano', () {
    const grupos = {
      'mapa': GrupoApp.permitida,
      'notas': GrupoApp.permitida,
      'chat': GrupoApp.siNecesitas,
      'juego': GrupoApp.descansa,
    };
    var b = const PreferenciasBloqueo()
        .conModo(ModoLista.todasMenosPermitidas)
        .conAutomaticas(grupos);
    expect(b.permitidas, {'mapa', 'notas'});
    // Sin cambios, es la misma (no se guarda de más).
    expect(b.conAutomaticas(grupos), same(b));
    // A mano: permite el chat y saca el mapa.
    b = b.alternar('chat').alternar('mapa');
    b = PreferenciasBloqueo.fromJson(b.toJson()).conAutomaticas(grupos);
    expect(b.permitidas, {'notas', 'chat'});
    expect(b.permitidas, isNot(contains('mapa')));
    // Una app nueva se suma sola.
    b = b.conAutomaticas({...grupos, 'banco': GrupoApp.permitida});
    expect(b.permitidas, {'notas', 'chat', 'banco'});
  });

  test('dónde se muestra cada app', () {
    expect(
      Clasificador.mostrada(GrupoApp.siNecesitas, permitida: true),
      GrupoApp.siNecesitas,
    );
    expect(
      Clasificador.mostrada(GrupoApp.descansa, permitida: true),
      GrupoApp.permitida,
    );
    expect(
      Clasificador.mostrada(GrupoApp.permitida, permitida: false),
      GrupoApp.descansa,
    );
  });
}
