import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';

void main() {
  test('solo las elegidas', () {
    expect(const PreferenciasBloqueo().tieneAlgo, isFalse);
    final p = const PreferenciasBloqueo().alternar('yt');
    expect(p.bloqueadas, {'yt'});
    expect(p.tieneAlgo, isTrue);
    expect(p.alternar('yt').bloqueadas, isEmpty);
  });

  test('todas menos las permitidas', () {
    final p = const PreferenciasBloqueo()
        .conModo(ModoLista.todasMenosPermitidas)
        .alternar('mapa');
    expect(p.permitidas, {'mapa'});
    expect(p.aMano, {'mapa'});
    expect(p.tieneAlgo, isTrue);
  });

  test('cada modo recuerda su lista', () {
    final p = const PreferenciasBloqueo()
        .alternar('yt')
        .conModo(ModoLista.todasMenosPermitidas)
        .alternar('mapa');
    final leida = PreferenciasBloqueo.fromJson(p.toJson());
    expect(leida.bloqueadas, {'yt'});
    expect(leida.permitidas, {'mapa'});
    expect(leida.modo, ModoLista.todasMenosPermitidas);
  });
}
