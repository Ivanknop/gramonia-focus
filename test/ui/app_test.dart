import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/app.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/data/textos.dart';
import 'package:gramonia_focus/logica/genero.dart';
import 'package:gramonia_focus/logica/inventario.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/sesion.dart';
import 'package:gramonia_focus/servicios/almacen.dart';
import 'package:gramonia_focus/servicios/plataforma.dart';
import 'package:gramonia_focus/ui/controlador.dart';
import 'package:material_ui/material_ui.dart';

const min = 60 * 1000;

class Reloj {
  int t = 1000000000000;
  int call() => t;
}

Future<(Controlador, AlmacenMemoria, PlataformaFalsa, Reloj)> arrancar(
  WidgetTester tester, {
  String? partida,
  EstadoPermisos permisos = const EstadoPermisos(sdk: 34),
}) async {
  // Pantalla de celular.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final almacen = AlmacenMemoria(partida);
  final plataforma = PlataformaFalsa(estado: permisos);
  final reloj = Reloj();
  final c = Controlador(
    almacen: almacen,
    plataforma: plataforma,
    reloj: reloj.call,
    debug: false,
  );
  c.cargar();
  await tester.pump();
  await tester.pumpWidget(GramoniaFocusApp(c: c));
  await tester.pump();
  addTearDown(c.dispose);
  return (c, almacen, plataforma, reloj);
}

Future<void> empezar(WidgetTester tester) async {
  await tocar(tester, 'empezar');
  await tester.pump();
}

/// Lleva el botón a la vista y lo toca.
Future<void> tocar(WidgetTester tester, String clave) async {
  final f = find.byKey(ValueKey(clave));
  // Las listas arman sus filas recién cuando se ven: si no está, se baja.
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
}

const conGenero =
    '{"version":1,"jugador":{"genero":"chica"},"focus":{"minutos":25,"modo":"normal","descanso":"sin"}}';

void main() {
  testWidgets('la primera vez pregunta cómo hablarte', (tester) async {
    await arrancar(tester);
    expect(find.text(Textos.bienvenidaTexto), findsOneWidget);
    expect(find.text('v0.1.1'), findsOneWidget);
    await tester.tap(find.text(Textos.generoChica));
    await tester.pump();
    expect(find.text(Textos.focusTitulo), findsWidgets);
  });

  testWidgets(
    'sesión normal: empezar, pausar, reanudar y completar con recompensa',
    (tester) async {
      final (c, almacen, plataforma, reloj) = await arrancar(
        tester,
        partida: conGenero,
      );
      await empezar(tester);
      expect(find.text(Textos.estadoActiva), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);

      reloj.t += 10 * min;
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('15:00'), findsOneWidget);

      await tocar(tester, 'pausar');
      await tester.pump();
      expect(find.text(Textos.estadoPausa), findsOneWidget);
      reloj.t += min;
      await tocar(tester, 'reanudar');
      await tester.pump();
      expect(find.text(Textos.estadoActiva), findsOneWidget);

      // La app "se cierra" y vuelve mucho después.
      reloj.t += 60 * min;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(Textos.completadaTitulo), findsOneWidget);
      expect(find.textContaining('4.500 huevos'), findsOneWidget);
      await tocar(tester, 'genial');
      await tester.pumpAndSettle();

      final g = GameSave.decode(
        almacen.contenido,
        focusInicial: const PreferenciasFocus(minutos: 25),
      );
      expect(g.sesionActual, isNull);
      expect(g.inventario.cantidad('huevos'), 4500);
      expect(g.historial.single.estado(reloj.t), EstadoSesion.completada);
      // Al terminar, el plan de Android queda vacío.
      expect(jsonDecode(plataforma.ultimoPlan!)['avisos'], isEmpty);
    },
  );

  testWidgets('terminar antes pide confirmación y no culpa', (tester) async {
    final (c, almacen, _, reloj) = await arrancar(tester, partida: conGenero);
    await empezar(tester);
    reloj.t += 12 * min;
    await tester.pump(const Duration(seconds: 1));
    await tocar(tester, 'terminar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.terminarTexto), findsOneWidget);
    await tocar(tester, 'terminar-si');
    await tester.pumpAndSettle();
    expect(find.text(Textos.interrumpidaTitulo), findsOneWidget);
    expect(find.textContaining('1.800 huevos'), findsOneWidget);
  });

  testWidgets('modo profundo sin permiso: no empieza y muestra la guía', (
    tester,
  ) async {
    final (c, _, plataforma, _) = await arrancar(
      tester,
      partida: conGenero.replaceFirst('"normal"', '"profundo"'),
    );
    expect(c.puedeEmpezar, isFalse);
    await tocar(tester, 'ver-permisos');
    await tester.pumpAndSettle();
    expect(find.text(Textos.permisoUsoTitulo), findsOneWidget);
    expect(find.text(Textos.permisoRestringidoTitulo), findsWidgets);
    await tester.tap(find.text(Textos.permisoAbrir).first);
    expect(plataforma.abiertos, [Permiso.uso]);
  });

  testWidgets('modo profundo con permiso y apps: manda el bloqueo a Android', (
    tester,
  ) async {
    final (c, _, plataforma, _) = await arrancar(
      tester,
      partida: conGenero.replaceFirst('"normal"', '"profundo"'),
      permisos: const EstadoPermisos(sdk: 34, uso: true, encima: true),
    );
    c.cambiarBloqueo(c.partida.bloqueo.alternar('com.ejemplo.juego'));
    await tester.pump();
    expect(c.puedeEmpezar, isTrue);
    await empezar(tester);
    final plan = jsonDecode(plataforma.ultimoPlan!);
    expect(plan['bloqueos'], hasLength(1));
    expect(plan['bloqueadas'], ['com.ejemplo.juego']);
    expect(find.text(Textos.appsDescansando(1)), findsOneWidget);

    // Se intentó abrir una app que descansa.
    plataforma.simularBloqueo(const AppBloqueada('com.ejemplo.juego', 'Juego'));
    await tester.pumpAndSettle();
    expect(find.textContaining(Textos.appBloqueadaTitulo), findsOneWidget);
    expect(find.text('Sigo concentrada'), findsOneWidget);

    // Seguir: la sesión no cambia, y otro intento vuelve a avisar.
    await tocar(tester, 'aviso-seguir');
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoActiva), findsOneWidget);
    plataforma.simularBloqueo(const AppBloqueada('com.ejemplo.juego', 'Juego'));
    await tester.pumpAndSettle();
    // Un intento con el aviso abierto no lo repite.
    plataforma.simularBloqueo(const AppBloqueada('com.ejemplo.juego', 'Juego'));
    await tocar(tester, 'aviso-pausar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoPausa), findsOneWidget);
    expect(find.textContaining(Textos.appBloqueadaTitulo), findsNothing);
  });

  testWidgets('modo profundo: suspender desde el aviso pierde el premio', (
    tester,
  ) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero.replaceFirst('"normal"', '"profundo"'),
      permisos: const EstadoPermisos(sdk: 34, uso: true, encima: true),
    );
    c.cambiarBloqueo(c.partida.bloqueo.alternar('com.ejemplo.juego'));
    await tester.pump();
    await empezar(tester);
    reloj.t += 12 * min;
    await tester.pump(const Duration(seconds: 1));
    plataforma.simularBloqueo(const AppBloqueada('com.ejemplo.juego', 'Juego'));
    await tester.pumpAndSettle();
    await tocar(tester, 'aviso-suspender');
    await tester.pumpAndSettle();
    // Antes de perder nada, se avisa y se puede seguir.
    expect(find.text(Textos.suspenderTexto), findsOneWidget);
    await tocar(tester, 'terminar-si');
    await tester.pumpAndSettle();
    expect(find.text(Textos.suspendidaTexto), findsOneWidget);
    expect(c.partida.inventario.total, 0);
    expect(c.partida.historial.single.focoHecho(reloj.t), 12 * min);
  });

  testWidgets('descansar ahora y volver ya', (tester) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero.replaceFirst('"descanso":"sin"', '"descanso":"25_5"'),
    );
    await empezar(tester);
    reloj.t += 5 * min;
    await tester.pump(const Duration(seconds: 1));
    await tocar(tester, 'descansar');
    await tester.pump();
    expect(find.text(Textos.estadoDescanso), findsOneWidget);
    // El aviso de fin de descanso queda programado en Android.
    final titulos = [
      for (final a in jsonDecode(plataforma.ultimoPlan!)['avisos']) a['titulo'],
    ];
    expect(titulos.first, Textos.notifVueltaTitulo);
    await tocar(tester, 'volver-ya');
    await tester.pump();
    expect(find.text(Textos.estadoActiva), findsOneWidget);
  });

  testWidgets('completar la aventura abre el festejo y da el premio', (
    tester,
  ) async {
    // Todo juntado, menos la última tanda de velas.
    final torta = motorAventuras.aventura('torta_rocanon')!;
    final casi = GameSave(
      focus: const PreferenciasFocus(minutos: 5),
      genero: Genero.chico,
      inventario: Inventario([
        for (final m in torta.misiones)
          Otorgamiento(
            sesionId: 'previa-${m.id}',
            aventuraId: torta.id,
            misionId: m.id,
            objetoId: m.objetoId,
            cantidad: m.esFinal ? m.necesarios - 1 : m.necesarios,
            fecha: 1,
          ),
      ]),
    );
    final (c, _, _, reloj) = await arrancar(tester, partida: casi.encode());
    await empezar(tester);
    reloj.t += 6 * min;
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(Textos.aventuraCompleta), findsOneWidget);
    await tocar(tester, 'genial');
    await tester.pumpAndSettle();

    // Las cuatro historias del festejo, en orden.
    for (final h in torta.festejo) {
      expect(find.text(h.titulo), findsOneWidget);
      for (var i = 1; i < h.lineas.length; i++) {
        await tester.tap(find.byKey(const ValueKey('festejo-tocar')));
        await tester.pump();
      }
      await tocar(tester, 'festejo-seguir');
      await tester.pumpAndSettle();
    }
    // OutlinedText dibuja el título dos veces (contorno y relleno).
    expect(find.text(Textos.festejoTitulo), findsWidgets);
    await tocar(tester, 'festejo-fin');
    await tester.pumpAndSettle();
    expect(c.motor.fechaCompletada(torta, c.partida.inventario), isNotNull);
    expect(
      c.partida.historiasLeidas,
      containsAll(torta.festejo.map((h) => h.id)),
    );
  });
}
