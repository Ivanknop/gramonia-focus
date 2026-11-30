import 'dart:async';

import 'package:flutter/services.dart';

/// Estado de los permisos.
class EstadoPermisos {
  const EstadoPermisos({
    this.sdk = 0,
    this.uso = false,
    this.encima = false,
    this.notificaciones = false,
    this.alarmas = false,
    this.bateria = false,
  });

  final int sdk;

  /// Acceso de uso: saber qué app está al frente.
  final bool uso;

  /// Mostrar sobre otras apps: poder volver a Gramonia.
  final bool encima;
  final bool notificaciones;
  final bool alarmas;
  final bool bateria;

  /// Para bloquear hacen falta los dos.
  bool get puedeBloquear => uso && encima;

  bool get todos => puedeBloquear && notificaciones && alarmas && bateria;

  /// En algunos celulares (Android 13 o más), estos permisos vienen
  /// restringidos en las apps instaladas desde un APK.
  bool get puedeEstarRestringido => sdk >= 33;
}

/// Los permisos que se pueden abrir desde la guía.
enum Permiso { uso, encima, infoApp, notificaciones, alarmas, bateria }

/// Una app instalada.
class AppInstalada {
  const AppInstalada({
    required this.paquete,
    required this.nombre,
    this.icono,
    this.libre = false,
    this.categoria,
    this.navegador = false,
  });

  final String paquete;
  final String nombre;
  final Uint8List? icono;

  /// Nunca se bloquea (teléfono, Ajustes…).
  final bool libre;

  /// La que trae la app: 'juego', 'video', 'audio'… Null: no dice.
  final String? categoria;

  /// Abre cualquier página web.
  final bool navegador;
}

/// Una app que se intentó abrir mientras descansaba.
class AppBloqueada {
  const AppBloqueada(this.paquete, this.nombre);
  final String paquete;
  final String nombre;
}

/// Lo que Gramonia necesita del celular. En los tests se usa
/// [PlataformaFalsa].
abstract interface class Plataforma {
  Future<EstadoPermisos> permisos();
  Future<void> abrirPermiso(Permiso p);

  /// Las apps instaladas. Sin íconos es más rápido (para clasificarlas).
  Future<List<AppInstalada>> apps({bool iconos = true});

  /// Manda el plan de bloqueo y avisos (ver plan_nativo.dart).
  Future<void> aplicarPlan(String plan);

  /// La app que se intentó abrir y llevó a abrir Gramonia (una sola vez).
  Future<AppBloqueada?> appBloqueadaPendiente();

  /// Cada vez que se intenta abrir una app que descansa.
  Stream<AppBloqueada> get appsBloqueadas;

  /// Si Gramonia se abrió tocando un aviso del celular (una sola vez).
  Future<bool> abiertaPorAviso();

  /// Cada vez que se toca un aviso con Gramonia ya abierta.
  Stream<void> get avisosTocados;

  /// Si otra app está haciendo sonar música.
  Future<bool> hayOtraMusica();
}

/// Android, por el canal "gramonia/focus" (ver MainActivity.kt).
class PlataformaAndroid implements Plataforma {
  PlataformaAndroid() {
    _canal.setMethodCallHandler((call) async {
      if (call.method == 'appBloqueada') {
        final a = _app(call.arguments);
        if (a != null) _bloqueadas.add(a);
      } else if (call.method == 'avisoTocado') {
        _tocados.add(null);
      }
    });
  }

  static const _canal = MethodChannel('gramonia/focus');
  final _tocados = StreamController<void>.broadcast();
  final _bloqueadas = StreamController<AppBloqueada>.broadcast();

  static AppBloqueada? _app(Object? m) {
    if (m is! Map) return null;
    return AppBloqueada(m['paquete'] as String, m['nombre'] as String);
  }

  @override
  Future<EstadoPermisos> permisos() async {
    try {
      final m = await _canal.invokeMapMethod<String, Object?>('permisos');
      if (m == null) return const EstadoPermisos();
      return EstadoPermisos(
        sdk: m['sdk'] as int? ?? 0,
        uso: m['uso'] == true,
        encima: m['encima'] == true,
        notificaciones: m['notificaciones'] == true,
        alarmas: m['alarmas'] == true,
        bateria: m['bateria'] == true,
      );
    } on MissingPluginException {
      return const EstadoPermisos();
    }
  }

  @override
  Future<void> abrirPermiso(Permiso p) =>
      _canal.invokeMethod('abrirPermiso', {'cual': p.name});

  @override
  Future<List<AppInstalada>> apps({bool iconos = true}) async {
    final lista =
        await _canal.invokeListMethod<Object?>('apps', {'iconos': iconos}) ??
        const [];
    return [
      for (final m in lista.whereType<Map>())
        AppInstalada(
          paquete: m['paquete'] as String,
          nombre: m['nombre'] as String,
          icono: m['icono'] as Uint8List?,
          libre: m['libre'] == true,
          categoria: m['categoria'] as String?,
          navegador: m['navegador'] == true,
        ),
    ];
  }

  @override
  Future<void> aplicarPlan(String plan) async {
    try {
      await _canal.invokeMethod('aplicarPlan', {'plan': plan});
    } on MissingPluginException {
      // Fuera de Android (por ejemplo, en los tests) no hay nada que hacer.
    }
  }

  @override
  Future<AppBloqueada?> appBloqueadaPendiente() async {
    try {
      return _app(await _canal.invokeMethod('appBloqueadaPendiente'));
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<AppBloqueada> get appsBloqueadas => _bloqueadas.stream;

  Future<bool> _si(String metodo) async {
    try {
      return await _canal.invokeMethod<bool>(metodo) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> abiertaPorAviso() => _si('abiertaPorAviso');

  @override
  Stream<void> get avisosTocados => _tocados.stream;

  @override
  Future<bool> hayOtraMusica() => _si('hayOtraMusica');
}

/// Para los tests y para probar la interfaz sin celular.
class PlataformaFalsa implements Plataforma {
  PlataformaFalsa({
    this.estado = const EstadoPermisos(),
    this.lista = const [],
  });

  EstadoPermisos estado;
  List<AppInstalada> lista;
  String? ultimoPlan;
  final abiertos = <Permiso>[];
  final _bloqueadas = StreamController<AppBloqueada>.broadcast();

  void simularBloqueo(AppBloqueada a) => _bloqueadas.add(a);

  var porAviso = false;
  var otraMusica = false;
  final _tocados = StreamController<void>.broadcast();
  void simularAvisoTocado() => _tocados.add(null);

  @override
  Future<bool> abiertaPorAviso() async => porAviso;

  @override
  Stream<void> get avisosTocados => _tocados.stream;

  @override
  Future<bool> hayOtraMusica() async => otraMusica;

  @override
  Future<EstadoPermisos> permisos() async => estado;

  @override
  Future<void> abrirPermiso(Permiso p) async => abiertos.add(p);

  @override
  Future<List<AppInstalada>> apps({bool iconos = true}) async => lista;

  @override
  Future<void> aplicarPlan(String plan) async => ultimoPlan = plan;

  @override
  Future<AppBloqueada?> appBloqueadaPendiente() async => null;

  @override
  Stream<AppBloqueada> get appsBloqueadas => _bloqueadas.stream;
}
