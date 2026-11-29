import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Dónde se guarda la partida.
abstract interface class Almacen {
  Future<String?> leer();
  Future<void> escribir(String contenido);
}

/// Guarda la partida en un archivo del celular.
///
/// Escribe primero un archivo temporal y después lo renombra: si el celular
/// se apaga a mitad de camino, queda la partida anterior entera (nunca una
/// a medias).
class AlmacenArchivo implements Almacen {
  AlmacenArchivo({this.carpeta});

  /// Null: la carpeta de la app (se busca la primera vez).
  Directory? carpeta;
  static const nombre = 'partida.json';

  Future<File> _archivo([String extra = '']) async {
    carpeta ??= await getApplicationSupportDirectory();
    return File('${carpeta!.path}/$nombre$extra');
  }

  @override
  Future<String?> leer() async {
    final f = await _archivo();
    if (await f.exists()) return f.readAsString();
    // Si se cortó justo entre escribir y renombrar, queda el temporal.
    final tmp = await _archivo('.tmp');
    if (await tmp.exists()) return tmp.readAsString();
    return null;
  }

  @override
  Future<void> escribir(String contenido) async {
    final tmp = await _archivo('.tmp');
    await tmp.writeAsString(contenido, flush: true);
    await tmp.rename((await _archivo()).path);
  }
}

/// Para los tests: guarda en memoria.
class AlmacenMemoria implements Almacen {
  AlmacenMemoria([this.contenido]);

  String? contenido;

  @override
  Future<String?> leer() async => contenido;

  @override
  Future<void> escribir(String c) async => contenido = c;
}
