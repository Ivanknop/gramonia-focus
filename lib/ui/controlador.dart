import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gramonia_core/gramonia_core.dart';

import '../data/apps_conocidas.dart';
import '../data/aventuras.dart';
import '../data/focus_datos.dart';
import '../logica/aventura.dart';
import '../logica/bloqueo.dart';
import '../logica/clasificacion.dart';
import '../logica/game_save.dart';
import '../logica/inventario.dart';
import '../logica/motor_aventuras.dart';
import '../logica/sesion.dart';
import '../servicios/almacen.dart';
import '../servicios/musica.dart';
import '../servicios/plan_nativo.dart';
import '../servicios/plataforma.dart';

/// Lo que pasó al terminar una sesión, para mostrarlo una vez.
class ResultadoSesion {
  const ResultadoSesion({
    required this.estado,
    required this.recompensas,
    required this.misionesCompletas,
    required this.historiasNuevas,
    this.sinPremio = false,
    this.aventurasCompletas = const [],
  });

  final EstadoSesion estado;
  final List<Otorgamiento> recompensas;
  final List<Mision> misionesCompletas;
  final int historiasNuevas;

  /// Se terminó antes: no da premio.
  final bool sinPremio;

  /// Aventuras que se completaron con esta sesión (para mostrar el festejo).
  final List<Aventura> aventurasCompletas;
}

/// Une la partida, el reloj y el celular. Las pantallas leen de acá y
/// llaman a sus acciones.
class Controlador extends ChangeNotifier with WidgetsBindingObserver {
  Controlador({
    required this.almacen,
    required this.plataforma,
    Musica? musica,
    MotorAventuras? motor,
    int Function()? reloj,
    this.debug = kDebugMode,
  }) : motor = motor ?? motorAventuras,
       musica = musica ?? MusicaFalsa(),
       _reloj = reloj ?? (() => DateTime.now().millisecondsSinceEpoch);

  final Almacen almacen;
  final Plataforma plataforma;
  final Musica musica;
  final MotorAventuras motor;
  final int Function() _reloj;

  /// En la app de prueba se puede elegir 1 minuto.
  final bool debug;

  GameSave? _partida;
  EstadoPermisos permisos = const EstadoPermisos();

  /// El resultado de la última sesión, hasta que se muestra.
  ResultadoSesion? resultado;

  /// La última app que se intentó abrir mientras descansaba.
  AppBloqueada? appBloqueada;

  /// Si se está mostrando la portada. La app abre siempre ahí, salvo que se
  /// vuelva desde un aviso.
  bool enPortada = true;

  /// Si la portada ya se presentó (el dibujo solo y después los botones). Es
  /// una vez cada vez que se abre la app.
  bool portadaPresentada = false;

  /// Si Gramonia está a la vista (para la música).
  var _aLaVista = true;

  Timer? _tic;
  StreamSubscription<AppBloqueada>? _sub;
  StreamSubscription<void>? _subAvisos;

  /// La escritura anterior, para guardar de a una y en orden.
  Future<void>? _escribiendo;
  final _azar = Random();

  int get ahora => _reloj();
  bool get cargada => _partida != null;
  GameSave get partida => _partida!;
  Sesion? get sesion => _partida?.sesionActual;
  int get minutosMinimoElegible => debug ? minutosMinimoDebug : minutosMinimo;

  // ── Arranque ───────────────────────────────────────────────────────────

  Future<void> cargar() async {
    WidgetsBinding.instance.addObserver(this);
    _partida = GameSave.decode(
      await almacen.leer(),
      focusInicial: const PreferenciasFocus(minutos: duracionInicial),
    );
    _sub = plataforma.appsBloqueadas.listen(_alBloquear);
    final pendiente = await plataforma.appBloqueadaPendiente();
    if (pendiente != null) {
      appBloqueada = pendiente;
      enPortada = false;
    }
    _subAvisos = plataforma.avisosTocados.listen((_) => entrar());
    if (await plataforma.abiertaPorAviso()) enPortada = false;
    await refrescarPermisos();
    await _revisar(guardarSiempre: true);
    unawaited(_ajustarMusica());
    unawaited(clasificarApps());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _aLaVista = true;
        refrescarPermisos();
        _revisar();
        clasificarApps();
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        _aLaVista = false;
      case AppLifecycleState.inactive:
        // Por ejemplo, al bajar las notificaciones: sigue a la vista.
        return;
    }
    _ajustarMusica();
  }

  var _cerrado = false;

  @override
  void dispose() {
    _cerrado = true;
    WidgetsBinding.instance.removeObserver(this);
    _tic?.cancel();
    _sub?.cancel();
    _subAvisos?.cancel();
    musica.cerrar();
    super.dispose();
  }

  Future<void> refrescarPermisos() async {
    permisos = await plataforma.permisos();
    notifyListeners();
  }

  void _alBloquear(AppBloqueada a) {
    appBloqueada = a;
    entrar();
  }

  // ── Portada, cuento y música ───────────────────────────────────────────

  /// De la portada a la app.
  void entrar() {
    enPortada = false;
    notifyListeners();
  }

  /// A la portada. No corta la sesión.
  void irAPortada() {
    enPortada = true;
    notifyListeners();
  }

  /// El cuento del principio, si todavía no se mostró.
  (Aventura, Historia)? get cuentoPendiente => partida.primerCuentoVisto
      ? null
      : motor.primerCuento(partida.aventuraElegida);

  Future<void> cuentoVisto() {
    final h = cuentoPendiente?.$2.id;
    return _cambiar(
      partida.copyWith(
        primerCuentoVisto: true,
        historiasLeidas: {...partida.historiasLeidas, ?h},
      ),
    );
  }

  Future<void> cambiarMusica(bool si) async {
    final guardado = _cambiar(partida.copyWith(musica: si));
    await _ajustarMusica();
    await guardado;
  }

  bool get _quiereMusica => cargada && partida.musica && _aLaVista;
  var _suena = false;

  Future<void> _ajustarMusica() async {
    if (!_quiereMusica) {
      _suena = false;
      return musica.callar();
    }
    if (_suena) return;
    // Si ya suena otra app, la de Gramonia espera a la próxima vez.
    if (await plataforma.hayOtraMusica()) return;
    if (!_quiereMusica || _suena) return;
    _suena = true;
    await musica.sonar();
  }

  /// En qué grupo va una app, según la clasificación automática.
  GrupoApp grupoDe(AppInstalada a) => clasificador.grupo(
    paquete: a.paquete,
    nombre: a.nombre,
    categoria: a.categoria,
    navegador: a.navegador,
  );

  /// Pone al día la lista de permitidas (también por las apps nuevas).
  Future<void> clasificarApps([List<AppInstalada>? instaladas]) async {
    if (!cargada) return;
    final List<AppInstalada> apps;
    try {
      apps = instaladas ?? await plataforma.apps(iconos: false);
    } catch (_) {
      return; // Fuera de Android no hay apps que mirar.
    }
    if (_cerrado) return;
    final antes = partida.bloqueo;
    final b = antes.conAutomaticas({
      for (final a in apps) a.paquete: grupoDe(a),
    });
    if (!identical(b, antes)) await cambiarBloqueo(b);
  }

  void avisoBloqueoVisto() {
    appBloqueada = null;
    notifyListeners();
  }

  void resultadoVisto() {
    resultado = null;
    notifyListeners();
  }

  // ── Reloj ──────────────────────────────────────────────────────────────

  /// Si la sesión terminó (aunque haya sido con la app cerrada), da sus
  /// recompensas y la guarda en el historial.
  Future<void> _revisar({bool guardarSiempre = false}) async {
    final g = _partida;
    if (g == null) return;
    final s = g.sesionActual;
    if (s != null && s.estado(ahora).terminada) {
      await _cerrar();
    } else if (guardarSiempre) {
      await _guardar(g);
    }
    _ajustarTic();
    notifyListeners();
  }

  void _ajustarTic() {
    final enCurso = sesion?.estado(ahora).enCurso ?? false;
    if (enCurso && _tic == null) {
      _tic = Timer.periodic(const Duration(seconds: 1), (_) => _revisar());
    } else if (!enCurso) {
      _tic?.cancel();
      _tic = null;
    }
  }

  Future<void> _cerrar() async {
    final antes = partida;
    final s = antes.sesionActual!;
    final t = ahora;
    final estado = s.estado(t);
    // Si se rehace una aventura, todo se compara dentro de esa vuelta.
    final v = antes.repeticion;
    final invAntes = antes.inventario.vista(v);
    final historiasAntes = motor.historiasAbiertas(invAntes).length;
    final (despues, nuevas) = antes.cerrarSesion(motor, t);
    final invDespues = despues.inventario.vista(v);
    final completas = <Mision>[];
    for (final o in nuevas) {
      final m = motor.aventura(o.aventuraId)?.mision(o.misionId);
      if (m != null &&
          !motor.completa(m, invAntes) &&
          motor.completa(m, invDespues) &&
          !completas.contains(m)) {
        completas.add(m);
      }
    }
    resultado = ResultadoSesion(
      estado: estado,
      sinPremio: s.sinPremio,
      recompensas: nuevas,
      misionesCompletas: completas,
      aventurasCompletas: [
        for (final a in motor.aventuras)
          if (motor.estado(a, invAntes) != EstadoAventura.completada &&
              motor.estado(a, invDespues) == EstadoAventura.completada)
            a,
      ],
      historiasNuevas:
          motor.historiasAbiertas(invDespues).length - historiasAntes,
    );
    await _guardar(despues);
  }

  /// Guarda la partida y le avisa a Android el plan nuevo. Una escritura por
  /// vez, en orden.
  Future<void> _guardar(GameSave g) {
    _partida = g;
    final texto = g.encode();
    final plan = planNativo(g.sesionActual, g.bloqueo, ahora);
    Future<void> escribir() async {
      await almacen.escribir(texto);
      await plataforma.aplicarPlan(plan);
    }

    final antes = _escribiendo;
    return _escribiendo = antes == null
        ? escribir()
        : antes.then((_) => escribir());
  }

  /// La pantalla cambia en el momento; el guardado sigue atrás.
  Future<void> _cambiar(GameSave g) {
    final guardado = _guardar(g);
    _ajustarTic();
    notifyListeners();
    return guardado;
  }

  // ── Antes de empezar ───────────────────────────────────────────────────

  /// Aventura y misión de la próxima sesión.
  (Aventura, Mision)? get proxima => motor.sugerida(
    enJuego,
    aventuraId: partida.aventuraElegida,
    misionId: partida.misionElegida,
  );

  Future<void> elegirMinutos(int minutos) => _cambiar(
    partida.copyWith(
      focus: partida.focus.copyWith(
        minutos: minutos.clamp(minutosMinimoElegible, minutosMaximo),
      ),
    ),
  );

  Future<void> elegirDescanso(String id) =>
      _cambiar(partida.copyWith(focus: partida.focus.copyWith(descansoId: id)));

  /// La primera vez: quién juega y qué cuento empieza.
  Future<void> empezarPartida({
    required String nombre,
    required Genero genero,
    required Aventura aventura,
  }) => _cambiar(
    partida.copyWith(
      nombre: nombre.trim(),
      genero: genero,
      aventuraElegida: aventura.id,
    ),
  );

  Future<void> cambiarNombre(String n) =>
      _cambiar(partida.copyWith(nombre: n.trim()));

  /// La aventura que se está jugando. Null: todavía no empezó ninguna, o ya
  /// están todas completas.
  Aventura? get aventuraEnJuego {
    if (partida.genero == null) return null;
    final s = sesion;
    if (s != null && s.estado(ahora).enCurso) {
      if (motor.aventura(s.aventuraId) case final a?) return a;
    }
    return proxima?.$1;
  }

  Future<void> elegirGenero(Genero g) => _cambiar(partida.copyWith(genero: g));

  Future<void> cambiarBloqueo(PreferenciasBloqueo b) =>
      _cambiar(partida.copyWith(bloqueo: b));

  /// El inventario como lo ve el juego (ver [GameSave.enJuego]).
  Inventario get enJuego => partida.enJuego;

  /// Partes del cuento abiertas que todavía no se leyeron.
  int get historiasNuevas =>
      motor.historiasAbiertas(enJuego).where((ah) => !leida(ah.$2.id)).length;

  /// Cómo se guarda que se leyó la historia: al rehacer una aventura, cada
  /// vuelta se lee de nuevo ("torta_h_huevos#1").
  String _claveLeida(String historiaId) {
    final v = partida.repeticion;
    final a = motor.aventura(v?.aventuraId);
    if (v == null || a == null || !a.historias.any((h) => h.id == historiaId)) {
      return historiaId;
    }
    return '$historiaId#${v.numero}';
  }

  bool leida(String historiaId) =>
      partida.historiasLeidas.contains(_claveLeida(historiaId));

  Future<void> marcarLeida(String historiaId) => marcarLeidas([historiaId]);

  Future<void> marcarLeidas(Iterable<String> ids) => _cambiar(
    partida.copyWith(
      historiasLeidas: {...partida.historiasLeidas, ...ids.map(_claveLeida)},
    ),
  );

  // ── Capítulos ──────────────────────────────────────────────────────────

  /// El capítulo que se juega ahora: el que se rehace, si no el que sigue.
  /// Si ya están todos completos, el último.
  Aventura get nivelActual {
    if (motor.aventura(partida.repeticion?.aventuraId) case final a?) return a;
    if (proxima case (final a, _)) return a;
    final completas = [
      for (final a in motor.aventuras)
        if (motor.estado(a, partida.inventario) == EstadoAventura.completada) a,
    ];
    return completas.isEmpty ? motor.aventuras.first : completas.last;
  }

  /// Los capítulos completos que no son el actual: se guardan aparte, para
  /// no llenar la pantalla.
  List<Aventura> get capitulosPrevios {
    final actual = nivelActual;
    return [
      for (final a in motor.aventuras)
        if (a != actual &&
            motor.estado(a, partida.inventario) == EstadoAventura.completada)
          a,
    ];
  }

  /// Se puede rehacer: sin sesión, sin otra vuelta y sin otro capítulo a
  /// medias.
  bool puedeRehacer(Aventura a) =>
      sesion == null &&
      partida.repeticion == null &&
      motor.puedeRehacer(a, partida.inventario);

  /// Empieza otra vuelta del capítulo: se junta todo de nuevo, en orden. Lo
  /// que ya se juntó queda.
  Future<void> rehacer(Aventura a) async {
    if (!puedeRehacer(a)) return;
    await _cambiar(
      partida.copyWith(
        repeticion: motor.nuevaVuelta(a, partida.inventario),
        aventuraElegida: a.id,
      ),
    );
  }

  /// Por qué todavía no se puede empezar.
  bool get faltaPermiso => !permisos.puedeBloquear;
  bool get faltanApps => !partida.bloqueo.tieneAlgo;
  bool get puedeEmpezar => sesion == null && !faltaPermiso && !faltanApps;

  /// La primera vez, antes de cualquier sesión: el tutorial, con un focus de
  /// prueba de [minutosTutorial] minuto.
  bool get tutorialPendiente =>
      partida.historial.isEmpty && partida.inventario.registro.isEmpty;

  // ── Sesión ─────────────────────────────────────────────────────────────

  /// Empieza una sesión. En el tutorial dura [minutosTutorial] y no tiene
  /// descansos.
  Future<void> empezar() async {
    if (!puedeEmpezar) return;
    final t = ahora;
    final tutorial = tutorialPendiente;
    final f = tutorial
        ? const PreferenciasFocus(minutos: minutosTutorial)
        : partida.focus;
    final d = opcionDescanso(f.descansoId);
    final p = proxima;
    final s = Sesion(
      id: '$t-${_azar.nextInt(1 << 32).toRadixString(36)}',
      creada: t,
      aventuraId: p?.$1.id,
      misionId: p?.$2.id,
      minimoParaContarMs: minutosParaContar * 60 * 1000,
      config: ConfigSesion.minutos(
        minutos: f.minutos,
        porcentajePausa: porcentajePausaMaxima,
        descansoCadaMinutos: d.cadaMinutos,
        descansoMinutos: d.minutos,
      ),
    ).iniciar(t);
    await _cambiar(partida.copyWith(sesionActual: s));
  }

  Future<void> pausar() => _accion((s, t) => s.pausar(t));
  Future<void> reanudar() => _accion((s, t) => s.reanudar(t));
  Future<void> descansar() => _accion((s, t) => s.descansarAhora(t));

  /// Solo en la app de prueba: suma 30 minutos a la sesión.
  Future<void> adelantar30() async {
    if (!debug) return;
    await _accion((s, t) => s.adelantar(30 * 60 * 1000, t));
    await _revisar();
  }

  Future<void> terminar() async {
    await _accion((s, t) => s.terminar(t));
    await _revisar();
  }

  Future<void> _accion(Sesion Function(Sesion, int) f) async {
    final s = sesion;
    if (s == null) return;
    final nueva = f(s, ahora);
    if (identical(nueva, s)) return;
    await _cambiar(partida.copyWith(sesionActual: nueva));
  }
}
