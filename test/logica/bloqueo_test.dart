import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';

void main() {
  test('solo las elegidas', () {
    final p = const PreferenciasBloqueo().alternar('yt');
    expect(p.bloquea('yt'), isTrue);
    expect(p.bloquea('mapa'), isFalse);
    expect(p.alternar('yt').bloquea('yt'), isFalse);
  });

  test('todas menos las permitidas', () {
    final p = const PreferenciasBloqueo()
        .conModo(ModoLista.todasMenosPermitidas)
        .alternar('mapa');
    expect(p.bloquea('yt'), isTrue);
    expect(p.bloquea('mapa'), isFalse);
    expect(p.tieneAlgo, isTrue);
  });

  test('las siempre libres nunca se bloquean', () {
    final p = const PreferenciasBloqueo(modo: ModoLista.todasMenosPermitidas);
    expect(p.bloquea('telefono', siempreLibres: {'telefono'}), isFalse);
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
