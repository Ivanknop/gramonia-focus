import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/app.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/data/textos.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/genero.dart';
import 'package:gramonia_focus/logica/inventario.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/sesion.dart';
import 'package:gramonia_focus/servicios/almacen.dart';
import 'package:gramonia_focus/servicios/musica.dart';
import 'package:gramonia_focus/servicios/plataforma.dart';
import 'package:gramonia_focus/ui/controlador.dart';
import 'package:gramonia_focus/ui/historias_pantalla.dart';
import 'package:material_ui/material_ui.dart';

const min = 60 * 1000;

class Reloj {
  int t = 1000000000000;
  int call() => t;
}

Future<(Controlador, AlmacenMemoria, PlataformaFalsa, Reloj)> arrancar(
  WidgetTester tester, {
  String? partida,
  EstadoPermisos permisos = const EstadoPermisos(
    sdk: 34,
    uso: true,
    encima: true,
  ),
  List<AppInstalada> apps = const [],
  bool jugar = true,
  bool porAviso = false,
  MusicaFalsa? musica,
}) async {
  // Pantalla de celular.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final almacen = AlmacenMemoria(partida);
  final plataforma = PlataformaFalsa(estado: permisos, lista: apps)
    ..porAviso = porAviso;
  final reloj = Reloj();
  final c = Controlador(
    almacen: almacen,
    plataforma: plataforma,
    musica: musica,
    reloj: reloj.call,
    debug: false,
  );
  c.cargar();
  await tester.pump();
  await tester.pumpWidget(GramoniaFocusApp(c: c));
  await tester.pump();
  addTearDown(c.dispose);
  if (jugar) {
    await tocar(tester, 'jugar');
    await tester.pump();
  }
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
    '{"version":2,"jugador":{"genero":"chica"},"focus":{"minutos":25,"descanso":"sin"},'
    '"bloqueo":{"modo":"soloElegidas","bloqueadas":["com.ejemplo.juego"],"permitidas":[],"aMano":[]},'
    '"primerCuentoVisto":true}';

/// Los tres botones del aviso de Android, con una app que descansa.
const juego = AppBloqueada('com.ejemplo.juego', 'Juego');

void main() {
  testWidgets('la primera vez: portada, cómo hablarte, primer cuento y app', (
    tester,
  ) async {
    final (c, almacen, _, _) = await arrancar(tester, jugar: false);
    expect(find.text('v0.2.0'), findsOneWidget);
    expect(find.text(Textos.jugar), findsOneWidget);
    await tocar(tester, 'jugar');
    await tester.pump();
    expect(find.text(Textos.bienvenidaTexto), findsOneWidget);
    await tester.tap(find.text(Textos.generoChica));
    await tester.pump();

    // El primer cuento, con su imagen.
    final (_, h) = c.motor.primerCuento!;
    expect(find.text(h.titulo), findsOneWidget);
    expect(find.byType(IlustracionCuento), findsOneWidget);
    for (var i = 1; i < h.lineas.length; i++) {
      await tester.tap(find.byKey(const ValueKey('cuento-tocar')));
      await tester.pumpAndSettle();
    }
    await tocar(tester, 'cuento-seguir');
    await tester.pump();
    expect(find.text(Textos.cuantoTiempo), findsOneWidget);
    expect(c.partida.historiasLeidas, contains(h.id));

    // La próxima vez ya no aparece.
    final g = GameSave.decode(
      almacen.contenido,
      focusInicial: const PreferenciasFocus(minutos: 25),
    );
    expect(g.primerCuentoVisto, isTrue);
    c.irAPortada();
    await tester.pump();
    await tocar(tester, 'jugar');
    await tester.pump();
    expect(find.text(h.titulo), findsNothing);
  });

  testWidgets('el primer cuento no se repite al abrir otra vez', (
    tester,
  ) async {
    await arrancar(tester, partida: conGenero);
    expect(find.text(Textos.cuantoTiempo), findsOneWidget);
    expect(find.byType(IlustracionCuento), findsNothing);
  });

  testWidgets('volver a la portada no corta la sesión', (tester) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero,
    );
    await empezar(tester);
    await tocar(tester, 'ir-a-portada');
    await tester.pump();
    expect(find.text(Textos.seguir), findsOneWidget);
    expect(find.text(Textos.portadaEnCurso('25:00')), findsOneWidget);
    reloj.t += 5 * min;
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(Textos.portadaEnCurso('20:00')), findsOneWidget);
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // Se abre una app que descansa: va directo a Focus, con el aviso.
    plataforma.simularBloqueo(juego);
    await tester.pumpAndSettle();
    expect(find.textContaining(Textos.appBloqueadaTitulo), findsOneWidget);
    await tocar(tester, 'aviso-seguir');
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoActiva), findsOneWidget);

    // Y tocando un aviso del celular, también.
    c.irAPortada();
    await tester.pump();
    plataforma.simularAvisoTocado();
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoActiva), findsOneWidget);
  });

  testWidgets('un solo cuento en partes: la primera abierta, las demás no', (
    tester,
  ) async {
    final (c, _, _, _) = await arrancar(tester, partida: conGenero);
    await tester.tap(find.text(Textos.tabHistorias));
    await tester.pumpAndSettle();
    final a = c.motor.aventuras.first;
    expect(find.text(Textos.partesAbiertas(1, a.historias.length)), findsOne);
    expect(find.text(a.historias[0].titulo), findsOneWidget);
    expect(find.text(a.historias[1].titulo), findsNothing);
    expect(find.text(Textos.parteCerrada('Los huevos')), findsOneWidget);
    await tocar(tester, 'parte-torta_intro');
    await tester.pumpAndSettle();
    for (var i = 1; i < a.historias[0].lineas.length; i++) {
      await tester.tap(find.byKey(const ValueKey('cuento-tocar')));
      await tester.pumpAndSettle();
    }
    // Sigue: el FIN es solo de la última parte.
    expect(find.text(Textos.continuara).hitTestable(), findsOneWidget);
    expect(find.text(Textos.fin), findsNothing);
  });

  testWidgets('abierta desde un aviso: sin portada', (tester) async {
    await arrancar(tester, partida: conGenero, jugar: false, porAviso: true);
    expect(find.text(Textos.cuantoTiempo), findsOneWidget);
  });

  testWidgets('música: a la vista suena; atrás o apagada, no', (tester) async {
    final m = MusicaFalsa();
    final (c, almacen, plataforma, _) = await arrancar(
      tester,
      partida: conGenero,
      jugar: false,
      musica: m,
    );
    expect(m.suena, isTrue);
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(m.suena, isFalse);
    // Con música de otra app, la de Gramonia no arranca.
    plataforma.otraMusica = true;
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(m.suena, isFalse);
    plataforma.otraMusica = false;
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(m.suena, isTrue);
    await tocar(tester, 'portada-musica');
    await tester.pump();
    expect(m.suena, isFalse);
    expect(jsonDecode(almacen.contenido!)['musica'], isFalse);
  });

  testWidgets('apps: lista armada sola, en grupos, y se cambia a mano', (
    tester,
  ) async {
    final (c, _, _, _) = await arrancar(
      tester,
      partida: conGenero,
      apps: const [
        AppInstalada(paquete: 'com.whatsapp', nombre: 'WhatsApp'),
        AppInstalada(paquete: 'com.ejemplo.juego', nombre: 'Juego'),
        AppInstalada(paquete: 'com.google.android.keep', nombre: 'Notas'),
        AppInstalada(paquete: 'tel', nombre: 'Teléfono', libre: true),
      ],
    );
    c.cambiarBloqueo(c.partida.bloqueo.conModo(ModoLista.todasMenosPermitidas));
    await tester.pump();
    expect(c.partida.bloqueo.permitidas, {'com.google.android.keep'});
    await tocar(tester, 'elegir-apps');
    await tester.pumpAndSettle();
    expect(find.text(Textos.appsPermitidas), findsOneWidget);
    expect(find.text(Textos.appsSiNecesitas), findsOneWidget);
    expect(find.text(Textos.appsDescansan), findsOneWidget);
    await tocar(tester, 'app-com.whatsapp');
    await tester.pumpAndSettle();
    await c.clasificarApps();
    expect(c.partida.bloqueo.permitidas, contains('com.whatsapp'));
  });

  testWidgets('sesión: empezar, pausar, reanudar y completar con recompensa', (
    tester,
  ) async {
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
    expect(g.historial.single.config.modo, ModoFocus.profundo);
    // Al terminar, el plan de Android queda vacío.
    expect(jsonDecode(plataforma.ultimoPlan!)['avisos'], isEmpty);
  });

  testWidgets('terminar antes: dos preguntas, y en las dos se puede seguir', (
    tester,
  ) async {
    final (c, _, _, reloj) = await arrancar(tester, partida: conGenero);
    await empezar(tester);
    reloj.t += 12 * min;
    await tester.pump(const Duration(seconds: 1));

    // Primera pregunta: seguir.
    await tocar(tester, 'terminar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.terminarTitulo), findsOneWidget);
    expect(find.text(Textos.terminarTexto('13 min')), findsOneWidget);
    await tocar(tester, 'ya-te-vas-seguir');
    await tester.pumpAndSettle();
    expect(find.text(Textos.seguroTitulo), findsNothing);
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // Segunda pregunta: seguir.
    await tocar(tester, 'terminar');
    await tester.pumpAndSettle();
    await tocar(tester, 'ya-te-vas-terminar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.seguroTexto), findsOneWidget);
    await tocar(tester, 'seguro-seguir');
    await tester.pumpAndSettle();
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // El botón de seguir es el más grande.
    await tocar(tester, 'terminar');
    await tester.pumpAndSettle();
    final grande = tester.getSize(
      find.byKey(const ValueKey('ya-te-vas-seguir')),
    );
    final chico = tester.getSize(
      find.byKey(const ValueKey('ya-te-vas-terminar')),
    );
    expect(
      grande.width * grande.height,
      greaterThan(chico.width * chico.height),
    );

    // Las dos: termina y no junta nada, pero el tiempo cuenta.
    await tocar(tester, 'ya-te-vas-terminar');
    await tester.pumpAndSettle();
    await tocar(tester, 'seguro-terminar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.suspendidaTexto), findsOneWidget);
    expect(c.partida.inventario.total, 0);
    expect(c.partida.historial.single.focoHecho(reloj.t), 12 * min);
  });

  testWidgets('sin permisos: el botón lleva a la guía', (tester) async {
    final (c, _, plataforma, _) = await arrancar(
      tester,
      partida: conGenero,
      permisos: const EstadoPermisos(sdk: 34),
    );
    expect(c.puedeEmpezar, isFalse);
    await tocar(tester, 'empezar');
    await tester.pumpAndSettle();
    expect(c.sesion, isNull);
    expect(find.text(Textos.permisoUsoTitulo), findsOneWidget);
    expect(find.text(Textos.permisoRestringidoTitulo), findsWidgets);
    await tester.tap(find.text(Textos.permisoAbrir).first);
    expect(plataforma.abiertos, [Permiso.uso]);
  });

  testWidgets('manda el bloqueo a Android y avisa al abrir una app', (
    tester,
  ) async {
    final (c, _, plataforma, _) = await arrancar(tester, partida: conGenero);
    await empezar(tester);
    final plan = jsonDecode(plataforma.ultimoPlan!);
    expect(plan['bloqueos'], hasLength(1));
    expect(plan['bloqueadas'], ['com.ejemplo.juego']);
    expect(find.text(Textos.appsDescansando(1)), findsOneWidget);

    plataforma.simularBloqueo(juego);
    await tester.pumpAndSettle();
    expect(find.textContaining(Textos.appBloqueadaTitulo), findsOneWidget);
    expect(find.text('Sigo concentrada'), findsOneWidget);

    // Seguir: la sesión no cambia, y otro intento vuelve a avisar.
    await tocar(tester, 'aviso-seguir');
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoActiva), findsOneWidget);
    plataforma.simularBloqueo(juego);
    await tester.pumpAndSettle();
    // Un intento con el aviso abierto no lo repite.
    plataforma.simularBloqueo(juego);
    await tocar(tester, 'aviso-pausar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.estadoPausa), findsOneWidget);
    expect(find.textContaining(Textos.appBloqueadaTitulo), findsNothing);
  });

  testWidgets('terminar desde el aviso también pregunta dos veces', (
    tester,
  ) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero,
    );
    await empezar(tester);
    reloj.t += 12 * min;
    await tester.pump(const Duration(seconds: 1));
    plataforma.simularBloqueo(juego);
    await tester.pumpAndSettle();
    await tocar(tester, 'aviso-suspender');
    await tester.pumpAndSettle();
    await tocar(tester, 'ya-te-vas-terminar');
    await tester.pumpAndSettle();
    await tocar(tester, 'seguro-terminar');
    await tester.pumpAndSettle();
    expect(find.text(Textos.suspendidaTexto), findsOneWidget);
    expect(c.partida.inventario.total, 0);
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
      primerCuentoVisto: true,
      bloqueo: const PreferenciasBloqueo(bloqueadas: {'com.ejemplo.juego'}),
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
