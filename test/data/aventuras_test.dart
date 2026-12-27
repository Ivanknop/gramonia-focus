import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/data/focus_datos.dart';
import 'package:gramonia_focus/data/textos.dart';
import 'package:gramonia_focus/logica/aventura.dart';
import 'package:gramonia_focus/logica/inventario.dart';

void main() {
  test('ids únicos entre todas las aventuras', () {
    final ids = <String>[];
    for (final a in aventuras) {
      ids
        ..add('aventura:${a.id}')
        ..addAll(a.misiones.map((m) => 'mision:${m.id}'))
        ..addAll(a.objetos.map((o) => 'objeto:${o.id}'))
        ..addAll(a.historias.map((h) => 'historia:${h.id}'))
        ..addAll([if (a.premio case final p?) 'objeto:${p.id}']);
    }
    expect(ids.toSet(), hasLength(ids.length));
  });

  for (final a in aventuras) {
    group(a.id, () {
      test('cada misión junta un objeto que existe, y cada objeto es de una sola misión', () {
        final usados = [for (final m in a.misiones) m.objetoId];
        expect(usados.toSet(), hasLength(usados.length));
        for (final id in usados) {
          expect(a.objeto(id), isNotNull, reason: id);
        }
      });

      test(
        'requisitos, personajes e historias apuntan a cosas que existen',
        () {
          for (final m in a.misiones) {
            for (final r in m.requiere) {
              expect(a.mision(r), isNotNull, reason: r);
            }
            for (final p in m.personajes) {
              expect(a.personaje(p), isNotNull, reason: p);
            }
            expect(m.necesarios, greaterThan(0));
          }
          for (final h in a.historias) {
            if (h.desbloqueo case AlCompletar(:final misionId)) {
              expect(a.mision(misionId), isNotNull, reason: misionId);
            }
          }
          for (final r in a.requiere) {
            expect(motorAventuras.aventura(r), isNotNull, reason: r);
          }
        },
      );

      test('quien habla en cada historia es de la aventura', () {
        for (final h in a.historias) {
          for (final l in h.lineas) {
            if (l.quien == Linea.narracion) continue;
            expect(
              a.personaje(l.quien),
              isNotNull,
              reason: '${h.id}: ${l.quien}',
            );
          }
        }
      });

      test('cada misión abre una historia', () {
        for (final m in a.misiones) {
          expect(
            a.historias.where(
              (h) => switch (h.desbloqueo) {
                AlCompletar(:final misionId) => misionId == m.id,
                _ => false,
              },
            ),
            isNotEmpty,
            reason: m.id,
          );
        }
      });

      test('tiene un objetivo final', () {
        expect(a.misiones.where((m) => m.esFinal), hasLength(1));
      });
    });
  }

  test('la torta: ingredientes del cuento', () {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    expect(torta.objetos.map((o) => o.id), [
      'huevos',
      'semillas',
      'nectar',
      'caracolas',
      'flores',
      'leche',
      'chocolate',
      'rellenos',
      'pisos_torta',
      'velas',
    ]);
    expect(
      torta.requiere,
      isEmpty,
      reason: 'no depende del orden de las demás',
    );
  });

  test('los dibujos del premio y de Magalí triste están', () {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    for (final f in [
      torta.premio!.imagen!,
      'canon/assets/personajes/magali_triste.webp',
      'assets/fondos/portada.webp',
    ]) {
      expect(File(f).existsSync(), isTrue, reason: f);
    }
  });

  test('opciones de descanso con ids únicos', () {
    final ids = opcionesDescanso.map((o) => o.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(
      duracionesSugeridas.every(
        (m) => m >= minutosMinimo && m <= minutosMaximo,
      ),
      isTrue,
    );
  });

  test('la torta: las misiones van en orden, de a una', () {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    var inv = const Inventario();
    final orden = <String>[];
    for (
      var libres = motorAventuras.elegibles(torta, inv);
      libres.isNotEmpty;
      libres = motorAventuras.elegibles(torta, inv)
    ) {
      expect(libres, hasLength(1));
      final m = libres.single;
      orden.add(m.id);
      inv = Inventario([
        ...inv.registro,
        Otorgamiento(
          sesionId: m.id,
          aventuraId: torta.id,
          misionId: m.id,
          objetoId: m.objetoId,
          cantidad: m.necesarios,
          fecha: 0,
        ),
      ]);
    }
    expect(orden, [for (final m in torta.misiones) m.id]);
  });

  test('la torta: el festejo completo, en orden', () {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    expect(torta.misionFinal!.id, 'torta_velas');
    expect(torta.mision('torta_velas')!.requiere, ['torta_pisos']);
    // Un solo capítulo final.
    expect(torta.festejo.map((h) => h.id), ['torta_h_velas']);
    expect(torta.festejo.single.titulo, TextosTorta.capituloFinalTitulo);
    expect(torta.premio, isNotNull);
    // Tiempo total de concentración de la aventura completa.
    expect(motorAventuras.minutosEstimados(torta), inInclusiveRange(600, 680));
    expect(torta.premio!.id, 'torta_gigante');
    // Cada bloque de 5 minutos da entre el 5 y el 11 % de cada misión.
    expect(torta.recompensa.minutosPorBloque, 5);
    for (final m in torta.misiones) {
      final (minimo, maximo) = torta.recompensa.rango(m.necesarios);
      expect(minimo, lessThan(maximo), reason: m.id);
      for (final n in [minimo, maximo]) {
        expect(n / m.necesarios, inInclusiveRange(0.05, 0.11), reason: m.id);
      }
    }
  });
}
