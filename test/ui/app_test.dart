import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_core/gramonia_core.dart';
import 'package:gramonia_focus/app.dart';
import 'package:gramonia_focus/data/aventuras.dart';
import 'package:gramonia_focus/data/focus_datos.dart';
import 'package:gramonia_focus/data/textos.dart';
import 'package:gramonia_focus/data/version.dart';
import 'package:gramonia_focus/logica/aventura.dart';
import 'package:gramonia_focus/logica/bloqueo.dart';
import 'package:gramonia_focus/logica/inventario.dart';
import 'package:gramonia_focus/logica/game_save.dart';
import 'package:gramonia_focus/logica/sesion.dart';
import 'package:gramonia_focus/servicios/almacen.dart';
import 'package:gramonia_focus/servicios/musica.dart';
import 'package:gramonia_focus/servicios/plataforma.dart';
import 'package:gramonia_focus/ui/controlador.dart';
import 'package:gramonia_focus/ui/historias_pantalla.dart';
import 'package:gramonia_focus/ui/portada.dart';
import 'package:gramonia_focus/ui/tema.dart';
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
    await presentarPortada(tester);
    await tocar(tester, 'jugar');
    await tester.pump();
  }
  return (c, almacen, plataforma, reloj);
}

/// El segundo del dibujo solo, y el título y los botones que aparecen.
Future<void> presentarPortada(WidgetTester tester) async {
  await tester.pump(portadaEspera);
  await tester.pump();
  await tester.pump(portadaAparece);
  await tester.pump();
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

/// Carga las tipografías del canon, para medir como en el celular.
Future<void> cargarFuentesDelCanon() async {
  Future<void> cargar(String familia, List<String> archivos) async {
    final l = FontLoader(familia);
    for (final f in archivos) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  const n = 'canon/assets/fuentes/Nunito/static';
  await cargar('Nunito', [
    '$n/Nunito-Regular.ttf',
    '$n/Nunito-Italic.ttf',
    '$n/Nunito-Bold.ttf',
    '$n/Nunito-ExtraBold.ttf',
  ]);
  await cargar('LuckiestGuy', [
    'canon/assets/fuentes/LuckiestGuy/LuckiestGuy-Regular.ttf',
  ]);
}

/// Lee el libro tocando (línea por línea y hoja por hoja) hasta que aparece
/// [hasta]. Devuelve los títulos de las partes que se vieron.
Future<Set<String>> leer(WidgetTester tester, Finder hasta) async {
  final titulos = <String>{};
  for (var i = 0; i < 300 && hasta.evaluate().isEmpty; i++) {
    for (final e in find.byType(OutlinedText).evaluate()) {
      titulos.add((e.widget as OutlinedText).text);
    }
    await tester.tap(find.byKey(const ValueKey('cuento-tocar')).first);
    await tester.pumpAndSettle();
  }
  expect(hasta, findsWidgets);
  return titulos;
}

/// El contador de hojas: "3 / 7" → (3, 7).
(int, int) contador(WidgetTester tester) {
  final t = tester
      .widgetList<Text>(find.byType(Text))
      .map((w) => w.data ?? '')
      .firstWhere((d) => RegExp(r'^\d+ / \d+$').hasMatch(d));
  final [a, b] = t.split(' / ').map(int.parse).toList();
  return (a, b);
}

/// Ya jugó una vez (el focus de prueba del tutorial está hecho).
const conGenero =
    '{"version":2,"jugador":{"genero":"chica"},"focus":{"minutos":25,"descanso":"sin"},'
    '"bloqueo":{"modo":"soloElegidas","bloqueadas":["com.ejemplo.juego"],"permitidas":[],"aMano":[]},'
    '"primerCuentoVisto":true,"historial":[{"id":"prueba","config":{"modo":"profundo",'
    '"foco":60000,"pausaMax":6000,"descansoCada":null,"descanso":0},"creada":1,'
    '"tramos":[{"t":"foco","d":1,"h":60001}],"cortadaEn":null,'
    '"aventura":"torta_rocanon","mision":"torta_huevos","minimo":60000}]}';

/// Recién empieza: todavía no hizo el tutorial.
final sinJugar = conGenero.replaceFirst(RegExp(r',"historial":.*\]\}$'), '}');

/// Una app que descansa.
const juego = AppBloqueada('com.ejemplo.juego', 'Juego');

Future<void> tocarYEsperar(WidgetTester tester, String clave) async {
  await tocar(tester, clave);
  await tester.pumpAndSettle();
}

/// Pasa el tiempo, y la app se entera.
Future<void> pasan(WidgetTester tester, Reloj reloj, int ms) async {
  reloj.t += ms;
  await tester.pump(const Duration(seconds: 1));
}

Future<void> abrirJuego(WidgetTester tester, PlataformaFalsa p) async {
  p.simularBloqueo(juego);
  await tester.pumpAndSettle();
}

GameSave guardada(AlmacenMemoria almacen) => GameSave.decode(
  almacen.contenido,
  focusInicial: const PreferenciasFocus(minutos: 25),
);

void main() {
  // Con las letras de verdad: la de los tests es mucho más ancha, y el libro
  // reparte las hojas según cuánto ocupa el texto.
  setUpAll(cargarFuentesDelCanon);

  testWidgets('la primera vez: portada, cómo hablarte, primer cuento y app', (
    tester,
  ) async {
    final (c, almacen, _, _) = await arrancar(tester, jugar: false);
    await presentarPortada(tester);
    expect(find.text('v$appVersion'), findsOneWidget);
    // Abajo a la derecha, sin pisar los créditos.
    final version = tester.getRect(find.byKey(const ValueKey('version')));
    final pantalla = tester.getRect(find.byType(Portada));
    expect(pantalla.right - version.right, lessThan(16));
    expect(pantalla.bottom - version.bottom, lessThan(16));
    expect(
      version.overlaps(tester.getRect(find.byKey(const ValueKey('creditos')))),
      isFalse,
    );
    expect(find.text(Textos.jugar), findsOneWidget);
    await tocar(tester, 'jugar');
    await tester.pump();
    expect(find.text(Textos.bienvenidaTexto), findsOneWidget);
    // Sin elegir cómo hablarte, no sigue.
    FilledButton seguir() =>
        tester.widget(find.byKey(const ValueKey('bienvenida-seguir')));
    expect(seguir().onPressed, isNull);
    await tester.enterText(find.byKey(const ValueKey('nombre')), ' Regi ');
    await tocar(tester, 'genero-chica');
    await tester.pump();
    await tocarYEsperar(tester, 'bienvenida-seguir');

    // Qué cuento empezar.
    expect(find.text(Textos.hola('Regi')), findsOneWidget);
    expect(find.text(Textos.queCuentoTitulo), findsWidgets);
    expect(c.partida.genero, isNull);
    await tocarYEsperar(tester, 'cuento-torta_rocanon');
    expect(c.partida.nombre, 'Regi');
    expect(c.partida.genero, Genero.chica);
    expect(c.partida.aventuraElegida, 'torta_rocanon');

    // El primer cuento, con su imagen. OutlinedText dibuja el título dos
    // veces (contorno y relleno).
    final (_, h) = c.motor.primerCuento()!;
    expect(find.text(h.titulo), findsWidgets);
    expect(find.byType(IlustracionCuento), findsOneWidget);
    await leer(tester, find.byKey(const ValueKey('cuento-seguir')));
    await tocar(tester, 'cuento-seguir');
    await tester.pump();
    // La primera vez, el tutorial.
    expect(find.byKey(const ValueKey('tutorial')), findsOneWidget);
    expect(c.partida.historiasLeidas, contains(h.id));

    // La próxima vez ya no aparece.
    final g = guardada(almacen);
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
    expect(find.text(Textos.seguirConcentrandome), findsOneWidget);
    expect(find.text(Textos.portadaEnCurso('25:00')), findsOneWidget);
    await pasan(tester, reloj, 5 * min);
    expect(find.text(Textos.portadaEnCurso('20:00')), findsOneWidget);
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // Se abre una app que descansa: va directo a Focus, con el aviso.
    await abrirJuego(tester, plataforma);
    expect(find.byKey(const ValueKey('magali-triste')), findsOneWidget);
    await tocarYEsperar(tester, 'aviso-seguir');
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
    await tocarYEsperar(tester, 'parte-torta_intro');
    // Nueva: se lee tocando, de a una línea; la hoja llena se pasa tocando.
    expect(contador(tester).$1, 1);
    await leer(tester, find.text(Textos.continuara).hitTestable());
    // Sigue: el FIN es solo de la última parte.
    expect(find.text(Textos.fin), findsNothing);
    // Las cerradas no están en el libro: es la última hoja.
    final (hoja, hojas) = contador(tester);
    expect(hoja, hojas);
    expect(hojas, greaterThan(1));
  });

  testWidgets('una parte nueva: aviso en la pestaña y se lee tocando', (
    tester,
  ) async {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    final huevos = torta.mision('torta_huevos')!;
    final g =
        GameSave.decode(
          conGenero,
          focusInicial: const PreferenciasFocus(minutos: 25),
        ).copyWith(
          historiasLeidas: {'torta_intro'},
          inventario: Inventario([
            Otorgamiento(
              sesionId: 'previa',
              aventuraId: torta.id,
              misionId: huevos.id,
              objetoId: huevos.objetoId,
              cantidad: huevos.necesarios,
              fecha: 1,
            ),
          ]),
        );
    final (c, _, _, _) = await arrancar(tester, partida: g.encode());
    expect(c.historiasNuevas, 1);
    final aviso = tester.widget<Badge>(
      find.byKey(const ValueKey('historias-novedad')),
    );
    expect(aviso.isLabelVisible, isTrue);
    await tester.tap(find.text(Textos.tabHistorias));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('libro-novedad')), findsOneWidget);
    await tocarYEsperar(tester, 'libro-torta_rocanon');
    // Abre en la parte nueva (después de las hojas de la primera), de a una
    // línea.
    final nueva = torta.historias[1];
    expect(find.text(nueva.titulo), findsWidgets);
    expect(contador(tester).$1, greaterThan(1));
    expect(find.text(Textos.tocaParaSeguir), findsOneWidget);
    await leer(tester, find.text(Textos.continuara).hitTestable());
    expect(find.text(Textos.tocaParaSeguir), findsNothing);
    expect(c.partida.historiasLeidas, contains(nueva.id));
    expect(c.historiasNuevas, 0);
    final (ultima, _) = contador(tester);
    // Hacia atrás, corriendo la hoja desde la esquina izquierda.
    final libro = tester.getRect(find.byKey(const ValueKey('cuento-tocar')));
    await tester.dragFrom(
      libro.bottomLeft + const Offset(10, -10),
      Offset(libro.width * 0.9, -20),
    );
    await tester.pumpAndSettle();
    expect(contador(tester).$1, ultima - 1);
    // Y hacia adelante, desde la esquina derecha.
    await tester.dragFrom(
      libro.bottomRight - const Offset(10, 10),
      Offset(-libro.width * 0.9, -20),
    );
    await tester.pumpAndSettle();
    expect(contador(tester).$1, ultima);
  });

  testWidgets('tutorial: permisos y un focus de prueba de 1 minuto', (
    tester,
  ) async {
    final (c, _, _, reloj) = await arrancar(tester, partida: sinJugar);
    expect(find.byKey(const ValueKey('tutorial')), findsOneWidget);
    expect(find.text(Textos.tutorialPaso1Listo), findsOneWidget);
    expect(find.text(Textos.cuantoTiempo), findsNothing);
    await empezar(tester);
    expect(find.text('01:00'), findsOneWidget);
    expect(c.sesion!.config.focoMs, min);
    await pasan(tester, reloj, min + 1000);
    await tester.pumpAndSettle();
    expect(find.text(Textos.completadaTitulo), findsOneWidget);
    expect(c.partida.inventario.cantidad('huevos'), greaterThan(0));
    await tocarYEsperar(tester, 'genial');
    // Después, la pantalla de siempre, con el tiempo elegido.
    expect(find.byKey(const ValueKey('tutorial')), findsNothing);
    expect(find.text(Textos.cuantoTiempo), findsOneWidget);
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
    await presentarPortada(tester);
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
    // Las apps se eligen desde el Perfil.
    await tester.tap(find.text(Textos.tabPerfil));
    await tester.pumpAndSettle();
    await tocarYEsperar(tester, 'perfil-apps');
    expect(find.text(Textos.appsPermitidas), findsOneWidget);
    expect(find.text(Textos.appsSiNecesitas), findsOneWidget);
    expect(find.text(Textos.appsDescansan), findsOneWidget);
    await tocarYEsperar(tester, 'app-com.whatsapp');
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

    await pasan(tester, reloj, 10 * min);
    expect(find.text('15:00'), findsOneWidget);

    await tocar(tester, 'pausar');
    await tester.pump();
    expect(find.text(Textos.estadoPausa), findsOneWidget);
    reloj.t += min;
    await tocar(tester, 'reanudar');
    await tester.pump();
    expect(find.text(Textos.estadoActiva), findsOneWidget);

    // La app "se cierra" y vuelve mucho después.
    await pasan(tester, reloj, 60 * min);
    await tester.pumpAndSettle();
    expect(find.text(Textos.completadaTitulo), findsOneWidget);
    final huevos = c.partida.inventario.cantidad('huevos');
    expect(huevos, inInclusiveRange(5 * 900, 5 * 1980));
    expect(find.textContaining('${miles(huevos)} huevos'), findsOneWidget);
    await tocarYEsperar(tester, 'genial');

    final g = guardada(almacen);
    expect(g.sesionActual, isNull);
    expect(g.inventario.cantidad('huevos'), huevos);
    expect(g.historial.last.estado(reloj.t), EstadoSesion.completada);
    expect(g.historial.last.config.modo, ModoFocus.profundo);
    // Al terminar, el plan de Android queda vacío.
    expect(jsonDecode(plataforma.ultimoPlan!)['avisos'], isEmpty);
  });

  testWidgets('terminar antes: dos preguntas, y en las dos se puede seguir', (
    tester,
  ) async {
    final (c, _, _, reloj) = await arrancar(tester, partida: conGenero);
    await empezar(tester);
    await pasan(tester, reloj, 12 * min);

    // Primera pregunta: seguir.
    await tocarYEsperar(tester, 'terminar');
    expect(find.text(Textos.terminarTitulo), findsOneWidget);
    expect(find.text(Textos.terminarTexto('13 min')), findsOneWidget);
    await tocarYEsperar(tester, 'ya-te-vas-seguir');
    expect(find.text(Textos.seguroTitulo), findsNothing);
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // Segunda pregunta: seguir.
    await tocarYEsperar(tester, 'terminar');
    await tocarYEsperar(tester, 'ya-te-vas-terminar');
    expect(find.text(Textos.seguroTexto), findsOneWidget);
    await tocarYEsperar(tester, 'seguro-seguir');
    expect(c.sesion!.estado(reloj.t), EstadoSesion.activa);

    // El botón de seguir es el más grande.
    await tocarYEsperar(tester, 'terminar');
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
    await tocarYEsperar(tester, 'ya-te-vas-terminar');
    await tocarYEsperar(tester, 'seguro-terminar');
    expect(find.text(Textos.suspendidaTexto), findsOneWidget);
    expect(c.partida.inventario.total, 0);
    expect(c.partida.historial.last.focoHecho(reloj.t), 12 * min);
  });

  testWidgets('sin permisos: el botón lleva a la guía', (tester) async {
    final (c, _, plataforma, _) = await arrancar(
      tester,
      partida: conGenero,
      permisos: const EstadoPermisos(sdk: 34),
    );
    expect(c.puedeEmpezar, isFalse);
    await tocarYEsperar(tester, 'empezar');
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

    await abrirJuego(tester, plataforma);
    // A pantalla completa, con Magalí triste. La sesión sigue, y las apps
    // siguen descansando mientras no se elija pausar.
    expect(find.text(Textos.quererPausar('')), findsWidgets);
    expect(find.byKey(const ValueKey('magali-triste')), findsOneWidget);
    expect(find.text('Sigo concentrada'), findsOneWidget);
    expect(find.byKey(const ValueKey('empezar')), findsNothing);
    expect(jsonDecode(plataforma.ultimoPlan!)['bloqueos'], hasLength(1));
    expect(c.sesion!.estado(c.ahora), EstadoSesion.activa);

    // Seguir: la sesión no cambia, y otro intento vuelve a avisar.
    await tocarYEsperar(tester, 'aviso-seguir');
    expect(find.text(Textos.estadoActiva), findsOneWidget);
    await abrirJuego(tester, plataforma);
    // Un intento con el aviso abierto no lo repite.
    plataforma.simularBloqueo(juego);
    await tocarYEsperar(tester, 'aviso-pausar');
    expect(find.text(Textos.estadoPausa), findsOneWidget);
    expect(find.byKey(const ValueKey('magali-triste')), findsNothing);
  });

  testWidgets('la pregunta de pausa queda arriba de cualquier pantalla', (
    tester,
  ) async {
    final (_, _, plataforma, _) = await arrancar(tester, partida: conGenero);
    await empezar(tester);
    await tester.tap(find.text(Textos.tabPerfil));
    await tester.pumpAndSettle();
    await tocarYEsperar(tester, 'perfil-apps');
    expect(find.text(Textos.appsTitulo), findsOneWidget);
    await abrirJuego(tester, plataforma);
    expect(find.byKey(const ValueKey('magali-triste')), findsOneWidget);
    await tocarYEsperar(tester, 'aviso-seguir');
    expect(find.text(Textos.estadoActiva), findsOneWidget);
  });

  testWidgets('si la sesión termina con la pregunta abierta, se cierra sola', (
    tester,
  ) async {
    final (_, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero,
    );
    await empezar(tester);
    await abrirJuego(tester, plataforma);
    await pasan(tester, reloj, 26 * min);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('magali-triste')), findsNothing);
    expect(find.text(Textos.completadaTitulo), findsOneWidget);
  });

  testWidgets('con la pausa agotada, no se puede pausar', (tester) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero,
    );
    await empezar(tester);
    await c.pausar();
    await pasan(tester, reloj, 3 * min);
    await abrirJuego(tester, plataforma);
    final b = tester.widget<FilledButton>(
      find.byKey(const ValueKey('aviso-pausar')),
    );
    expect(b.onPressed, isNull);
    expect(find.textContaining(Textos.sinPausa), findsWidgets);
  });

  testWidgets('portada: primero el dibujo solo, después aparece el resto', (
    tester,
  ) async {
    final (c, _, _, _) = await arrancar(
      tester,
      partida: conGenero,
      jugar: false,
    );
    double opacidad() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byKey(const ValueKey('jugar')),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    await tester.pump(const Duration(milliseconds: 900));
    expect(opacidad(), 0);
    // Todavía no se puede tocar lo que no se ve.
    await tester.tap(find.byKey(const ValueKey('jugar')), warnIfMissed: false);
    await tester.pump();
    expect(c.enPortada, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(opacidad(), 1);
    // El cuento que se está jugando, y los créditos.
    expect(find.text(Textos.seguirConcentrandome), findsOneWidget);
    expect(find.text(c.motor.aventuras.first.nombre), findsOneWidget);
    await tocarYEsperar(tester, 'creditos');
    expect(find.text(creditosBoton), findsOneWidget);
    expect(
      find.text(creditosHistoriaCon(Textos.creditosCoautores)),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocarYEsperar(tester, 'jugar');

    // La casita está en todas las pestañas, y al volver no hay que esperar.
    for (final t in [
      Textos.tabGramonia,
      Textos.tabColeccion,
      Textos.tabHistorias,
      Textos.tabPerfil,
    ]) {
      await tester.tap(find.text(t).last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('ir-a-portada')).hitTestable(),
        findsOneWidget,
      );
    }
    await tocar(tester, 'ir-a-portada');
    await tester.pump();
    expect(opacidad(), 1);
  });

  testWidgets('portada: tocando la pantalla aparece enseguida', (tester) async {
    await arrancar(tester, partida: conGenero, jugar: false);
    await tester.tapAt(const Offset(100, 200));
    await tester.pump();
    expect(find.byKey(const ValueKey('jugar')).hitTestable(), findsOneWidget);
  });

  testWidgets('terminar desde el aviso también pregunta dos veces', (
    tester,
  ) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero,
    );
    await empezar(tester);
    await pasan(tester, reloj, 12 * min);
    await abrirJuego(tester, plataforma);
    await tocarYEsperar(tester, 'aviso-suspender');
    await tocarYEsperar(tester, 'ya-te-vas-terminar');
    await tocarYEsperar(tester, 'seguro-terminar');
    expect(find.text(Textos.suspendidaTexto), findsOneWidget);
    expect(c.partida.inventario.total, 0);
  });

  testWidgets('descansar ahora y volver ya', (tester) async {
    final (c, _, plataforma, reloj) = await arrancar(
      tester,
      partida: conGenero.replaceFirst('"descanso":"sin"', '"descanso":"25_5"'),
    );
    await empezar(tester);
    await pasan(tester, reloj, 5 * min);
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
    await pasan(tester, reloj, 6 * min);
    await tester.pumpAndSettle();
    expect(find.text(Textos.aventuraCompleta), findsOneWidget);
    await tocarYEsperar(tester, 'genial');

    // El capítulo final, hoja por hoja.
    final vistos = await leer(
      tester,
      find.byKey(const ValueKey('cuento-seguir')),
    );
    expect(vistos, containsAll(torta.festejo.map((h) => h.titulo)));
    await tocarYEsperar(tester, 'cuento-seguir');
    // OutlinedText dibuja el título dos veces (contorno y relleno).
    expect(find.text(Textos.festejoTitulo), findsWidgets);
    await tocarYEsperar(tester, 'festejo-fin');
    expect(c.motor.fechaCompletada(torta, c.partida.inventario), isNotNull);
    expect(
      c.partida.historiasLeidas,
      containsAll(torta.festejo.map((h) => h.id)),
    );
  });

  testWidgets('después de la torta, Aguas: total en la Colección y festejo', (
    tester,
  ) async {
    // La torta completa y todo Aguas, menos una caracola de la Isla Morada.
    final torta = motorAventuras.aventura('torta_rocanon')!;
    final aguas = motorAventuras.aventura('aguas_misteriosas')!;
    final casi = GameSave(
      focus: const PreferenciasFocus(minutos: 5),
      genero: Genero.chica,
      primerCuentoVisto: true,
      aventuraElegida: torta.id,
      bloqueo: const PreferenciasBloqueo(bloqueadas: {'com.ejemplo.juego'}),
      inventario: Inventario([
        for (final a in [torta, aguas])
          for (final m in a.misiones)
            Otorgamiento(
              sesionId: 'previa-${m.id}',
              aventuraId: a.id,
              misionId: m.id,
              objetoId: m.objetoId,
              cantidad: a == aguas && m.esFinal
                  ? m.necesarios - 1
                  : m.necesarios,
              fecha: 1,
            ),
      ]),
    );
    final (c, almacen, _, reloj) = await arrancar(
      tester,
      partida: casi.encode(),
    );
    expect(c.proxima!.$2.id, 'aguas_isla_7');

    await tester.tap(find.text(Textos.tabColeccion));
    await tester.pumpAndSettle();
    final (n, total) = c.motor.unidades(aguas, c.partida.inventario);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('total-aguas_misteriosas')),
      200,
    );
    expect(
      find.text(Textos.totalReunido(TextosAguas.nombreTotal, (n, total))),
      findsOneWidget,
    );
    expect(n, total - 1);
    await tester.tap(find.text(Textos.tabFocus));
    await tester.pumpAndSettle();

    await empezar(tester);
    await pasan(tester, reloj, 6 * min);
    await tester.pumpAndSettle();
    expect(find.text(Textos.aventuraCompleta), findsOneWidget);
    await tocarYEsperar(tester, 'genial');

    // La Isla Morada y el misterio de la Isla Negra.
    expect(aguas.festejo, hasLength(2));
    final vistos = await leer(
      tester,
      find.byKey(const ValueKey('cuento-seguir')),
    );
    expect(vistos, containsAll(aguas.festejo.map((h) => h.titulo)));
    await tocarYEsperar(tester, 'cuento-seguir');
    expect(find.text(TextosAguas.festejoTitulo), findsWidgets);
    expect(find.text(Textos.festejoTitulo), findsNothing);
    expect(find.text(Textos.continuara), findsOneWidget);
    await tocarYEsperar(tester, 'festejo-fin');

    final g = guardada(almacen);
    expect(c.motor.fechaCompletada(aguas, g.inventario), isNotNull);
    expect(g.historiasLeidas, containsAll(aguas.festejo.map((h) => h.id)));
    for (final m in torta.misiones) {
      expect(g.inventario.cantidad(m.objetoId), m.necesarios);
    }
  });

  testWidgets('capítulos previos: la torta se guarda aparte y se rehace', (
    tester,
  ) async {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    final completa = GameSave(
      focus: const PreferenciasFocus(minutos: 5),
      genero: Genero.chica,
      primerCuentoVisto: true,
      aventuraElegida: torta.id,
      historiasLeidas: {for (final h in torta.historias) h.id},
      bloqueo: const PreferenciasBloqueo(bloqueadas: {'com.ejemplo.juego'}),
      inventario: Inventario([
        for (final m in torta.misiones)
          Otorgamiento(
            sesionId: 'previa-${m.id}',
            aventuraId: torta.id,
            misionId: m.id,
            objetoId: m.objetoId,
            cantidad: m.necesarios,
            fecha: 1,
          ),
      ]),
    );
    final (c, almacen, _, reloj) = await arrancar(
      tester,
      partida: completa.encode(),
    );
    expect(c.nivelActual.id, 'aguas_misteriosas');
    expect(c.capitulosPrevios.map((a) => a.id), ['torta_rocanon']);

    // Colección: solo lo de Aguas.
    await tester.tap(find.text(Textos.tabColeccion));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('objetos-aguas_misteriosas')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('objetos-torta_rocanon')), findsNothing);

    // Historias: el libro de Aguas y, aparte, la torta con sus objetos.
    await tester.tap(find.text(Textos.tabHistorias));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('libro-aguas_misteriosas')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('libro-torta_rocanon')), findsNothing);
    await tocarYEsperar(tester, 'capitulos-previos');
    expect(find.text(Textos.capitulosPreviosTitulo), findsOneWidget);
    expect(find.byKey(const ValueKey('libro-torta_rocanon')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('objetos-torta_rocanon')),
      200,
    );
    expect(find.byKey(const ValueKey('premio')), findsOneWidget);

    // Rehacer: pregunta primero; "Ahora no" no cambia nada.
    await tocarYEsperar(tester, 'rehacer-torta_rocanon');
    await tocarYEsperar(tester, 'rehacer-no');
    expect(c.partida.repeticion, isNull);
    await tocarYEsperar(tester, 'rehacer-torta_rocanon');
    await tocarYEsperar(tester, 'rehacer-si');
    expect(c.partida.repeticion!.numero, 1);
    expect(find.text(Textos.capitulosPreviosTitulo), findsNothing);
    expect(c.nivelActual.id, 'torta_rocanon');
    expect(c.proxima!.$2.id, 'torta_huevos');
    // El principio del cuento, otra vez para leer.
    expect(c.historiasNuevas, 1);
    expect(find.byKey(const ValueKey('rehaciendo')), findsOneWidget);
    expect(guardada(almacen).repeticion!.aventuraId, 'torta_rocanon');

    // Una sesión suma huevos a los de antes.
    await tester.tap(find.text(Textos.tabFocus));
    await tester.pumpAndSettle();
    await empezar(tester);
    await pasan(tester, reloj, 6 * min);
    await tester.pumpAndSettle();
    expect(c.partida.inventario.cantidad('huevos'), greaterThan(18000));
    expect(c.partida.repeticion, isNotNull);
  });

  testWidgets('con un capítulo a medias, la torta no se rehace', (
    tester,
  ) async {
    final torta = motorAventuras.aventura('torta_rocanon')!;
    final g = GameSave(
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
            cantidad: m.necesarios,
            fecha: 1,
          ),
        const Otorgamiento(
          sesionId: 'aguas',
          aventuraId: 'aguas_misteriosas',
          misionId: 'aguas_sirenas',
          objetoId: 'aguas_caracola_sirenas',
          cantidad: 10,
          fecha: 2,
        ),
      ]),
    );
    final (c, _, _, _) = await arrancar(tester, partida: g.encode());
    await tester.tap(find.text(Textos.tabHistorias));
    await tester.pumpAndSettle();
    await tocarYEsperar(tester, 'capitulos-previos');
    final boton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text(Textos.rehacer),
        matching: find.byWidgetPredicate((w) => w is OutlinedButton),
      ),
    );
    expect(boton.onPressed, isNull);
    expect(find.text(Textos.rehacerDespues), findsOneWidget);
    expect(c.puedeRehacer(torta), isFalse);
  });

  for (final (nombre, tam, dpr) in [
    ('celular', const Size(1080, 2400), 2.75),
    ('celular chico', const Size(720, 1280), 2.0),
  ]) {
    testWidgets('cada hoja del libro entra sin bajar ($nombre)', (
      tester,
    ) async {
      tester.view.physicalSize = tam;
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);
      final todo = Inventario([
        for (final a in motorAventuras.aventuras)
          for (final m in a.misiones)
            Otorgamiento(
              sesionId: 'p-${m.id}',
              aventuraId: a.id,
              misionId: m.id,
              objetoId: m.objetoId,
              cantidad: m.necesarios,
              fecha: 1,
            ),
      ]);
      final c = Controlador(
        almacen: AlmacenMemoria(
          GameSave(
            focus: const PreferenciasFocus(minutos: 25),
            genero: Genero.chica,
            primerCuentoVisto: true,
            inventario: todo,
            historiasLeidas: {
              for (final a in motorAventuras.aventuras)
                for (final h in a.historias) h.id,
            },
          ).encode(),
        ),
        plataforma: PlataformaFalsa(),
        debug: false,
      );
      c.cargar();
      await tester.pump();
      addTearDown(c.dispose);
      for (final a in motorAventuras.aventuras) {
        await tester.pumpWidget(
          MaterialApp(
            theme: temaFocus(),
            home: LibroPantalla(c: c, a: a),
          ),
        );
        await tester.pumpAndSettle();
        final (_, hojas) = contador(tester);
        for (var i = 1; i <= hojas; i++) {
          final scroll = tester.state<ScrollableState>(
            find.descendant(
              of: find.byKey(const ValueKey('hoja-scroll')),
              matching: find.byType(Scrollable),
            ),
          );
          expect(
            scroll.position.maxScrollExtent,
            0,
            reason: '${a.id}, hoja $i de $hojas',
          );
          if (i < hojas) {
            await tester.tap(find.byKey(const ValueKey('pagina-siguiente')));
            await tester.pumpAndSettle();
          }
        }
      }
    });
  }

  testWidgets('tocar una hoja llena la pasa', (tester) async {
    final (c, _, _, _) = await arrancar(tester, partida: conGenero);
    await tester.tap(find.text(Textos.tabHistorias));
    await tester.pumpAndSettle();
    await tocarYEsperar(tester, 'parte-torta_intro');
    final (_, hojas) = contador(tester);
    expect(hojas, greaterThan(1));
    await leer(tester, find.text(Textos.tocaParaPasar));
    expect(contador(tester).$1, 1);
    await tester.tap(find.byKey(const ValueKey('cuento-tocar')).first);
    await tester.pumpAndSettle();
    expect(contador(tester).$1, 2);
    // En la hoja nueva se ve su primera línea, y se sigue tocando.
    expect(find.text(Textos.tocaParaSeguir), findsOneWidget);
    expect(c.partida.historiasLeidas, contains('torta_intro'));
    // En la última hoja, leída entera, tocar no la cambia (ni a la izquierda).
    await leer(tester, find.text(Textos.continuara).hitTestable());
    final (hoja, hojas2) = contador(tester);
    expect(hoja, hojas2);
    final papel = tester.getRect(find.byKey(const ValueKey('cuento-tocar')));
    for (final x in [0.25, 0.5, 0.75]) {
      await tester.tapAt(Offset(papel.left + papel.width * x, papel.center.dy));
      await tester.pumpAndSettle();
      expect(contador(tester).$1, hojas2, reason: 'toque en $x');
    }
  });
}
