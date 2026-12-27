/// Cómo se describe una aventura (los datos viven en `lib/data/`).
///
/// Para sumar una aventura nueva alcanza con escribir otra [Aventura] en un
/// archivo de datos y agregarla a la lista de `lib/data/aventuras.dart`: el
/// motor, el inventario y las pantallas no cambian.
library;

import 'dart:math';

/// Quién habla en una línea de historia. Los ids de personajes son los de
/// `canon/universo/personajes.md` (y el nombre del dibujo en
/// `canon/assets/personajes/`).
class Linea {
  const Linea(this.quien, this.texto);

  /// Sin personaje: la voz que narra.
  static const narracion = 'narracion';

  final String quien;
  final String texto;
}

/// Un personaje que aparece en la aventura.
class Personaje {
  const Personaje({required this.id, required this.nombre, this.imagen});

  final String id;
  final String nombre;

  /// Dibujo (del canon: `canon/assets/personajes/`). Null: todavía no tiene.
  final String? imagen;
}

/// Un objeto que se junta (ingrediente, coleccionable…).
class Objeto {
  const Objeto({
    required this.id,
    required this.nombre,
    required this.nombrePlural,
    required this.descripcion,
    this.imagen,
  });

  /// Único entre todas las aventuras: queda guardado en la partida.
  final String id;

  /// "bolsa de semillas" / "bolsas de semillas".
  final String nombre;
  final String nombrePlural;
  final String descripcion;

  /// Dibujo en `assets/objetos/`. Null: se muestra un ícono.
  final String? imagen;

  /// "1 huevo", "18.000 huevos".
  String cantidad(int n) => '${miles(n)} ${n == 1 ? nombre : nombrePlural}';
}

/// Cuándo se abre una historia.
sealed class Desbloqueo {
  const Desbloqueo();
}

/// Al empezar la aventura (la primera recompensa que llega).
class AlEmpezar extends Desbloqueo {
  const AlEmpezar();
}

/// Al completar una misión.
class AlCompletar extends Desbloqueo {
  const AlCompletar(this.misionId);
  final String misionId;
}

/// Una historia nueva que se descubre jugando.
class Historia {
  const Historia({
    required this.id,
    required this.titulo,
    required this.desbloqueo,
    required this.lineas,
    this.imagen,
  });

  final String id;
  final String titulo;
  final Desbloqueo desbloqueo;
  final List<Linea> lineas;

  /// Ilustración en `assets/fondos/`, arriba del cuento. Opcional.
  final String? imagen;
}

/// Un objetivo de la aventura: juntar [necesarios] de un [objetoId].
/// Varias sesiones van sumando hasta completarla.
class Mision {
  const Mision({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.objetoId,
    required this.necesarios,
    this.referencia,
    this.personajes = const [],
    this.requiere = const [],
    this.esFinal = false,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final String objetoId;
  final int necesarios;

  /// La cantidad del cuento original, como referencia narrativa
  /// ("2.000 kilos de semillas"). No se usa para contar.
  final String? referencia;

  /// Ids de [Personaje] que ayudan en esta misión.
  final List<String> personajes;

  /// Misiones que tienen que estar completas antes.
  final List<String> requiere;

  /// El objetivo final de la aventura.
  final bool esFinal;
}

/// Cómo se reparte la recompensa: por bloques de concentración.
///
/// Cada [minutosPorBloque] minutos de foco son un bloque. Cada bloque da al
/// azar entre [porcentajeMinimo] y [porcentajeMaximo] de lo que pide la misión
/// (del 3 al 8 %, decidido por Iván): así todas llevan un tiempo parecido, sin
/// importar si piden 49 pisos o 18.000 huevos.
class ReglaRecompensa {
  const ReglaRecompensa({
    this.minutosPorBloque = 5,
    this.minimoAlCompletar = 1,
    this.porcentajeMinimo = 3,
    this.porcentajeMaximo = 8,
  });

  final int minutosPorBloque;
  final int porcentajeMinimo;
  final int porcentajeMaximo;

  /// Lo menos y lo más que puede dar un bloque a una misión que pide
  /// [necesarios]. Siempre números enteros dentro del porcentaje, y al
  /// menos 1 (si pide muy poquito).
  (int, int) rango(int necesarios) {
    final minimo = (necesarios * porcentajeMinimo / 100).ceil();
    final maximo = necesarios * porcentajeMaximo ~/ 100;
    final m = minimo < 1 ? 1 : minimo;
    return (m, maximo < m ? m : maximo);
  }

  /// Lo que da un bloque.
  int porBloque(int necesarios, Random azar) {
    final (minimo, maximo) = rango(necesarios);
    return minimo + azar.nextInt(maximo - minimo + 1);
  }

  /// Una sesión completa da al menos estos bloques, aunque haya sido corta.
  final int minimoAlCompletar;

  /// Bloques por [minutosFoco] minutos de concentración.
  int bloques(int minutosFoco, {required bool completada}) {
    final n = minutosFoco ~/ minutosPorBloque;
    if (completada && n < minimoAlCompletar) return minimoAlCompletar;
    return n;
  }
}

/// Una aventura de Gramonia.
class Aventura {
  const Aventura({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.cuentoDeOrigen,
    required this.personajes,
    required this.objetos,
    required this.misiones,
    required this.historias,
    required this.recompensa,
    this.imagen,
    this.requiere = const [],
    this.premio,
    this.nombreTotal,
    this.festejoTitulo,
    this.festejoImagen,
    this.festejoBoton,
    this.festejoFin,
  });

  /// Único: queda guardado en la partida. No se cambia nunca.
  final String id;
  final String nombre;
  final String descripcion;

  /// El cuento de Gramonia en el que se inspira (no se desbloquea: es una
  /// historia nueva).
  final String cuentoDeOrigen;
  final List<Personaje> personajes;
  final List<Objeto> objetos;
  final List<Mision> misiones;
  final List<Historia> historias;
  final ReglaRecompensa recompensa;
  final String? imagen;

  /// Aventuras que tienen que estar completas antes. Vacío: se puede jugar
  /// desde el principio, en cualquier orden.
  final List<String> requiere;

  /// El premio por completar toda la aventura (por ejemplo, la torta
  /// terminada). No se junta en sesiones: aparece en la Colección cuando la
  /// aventura se completa. Su id también tiene que ser único.
  final Objeto? premio;

  /// Cómo se llama todo lo que se junta, si es una sola cosa ("Caracolas"):
  /// la Colección muestra el total reunido. Null: no se muestra (la torta
  /// junta cosas distintas, que no se suman).
  final String? nombreTotal;

  /// La pantalla final del festejo: título, dibujo, la palabra del final y
  /// el botón. Null: los de la torta (`Textos.festejoTitulo`…).
  final String? festejoTitulo;
  final String? festejoImagen;
  final String? festejoBoton;
  final String? festejoFin;

  /// El objetivo final.
  Mision? get misionFinal {
    for (final m in misiones) {
      if (m.esFinal) return m;
    }
    return null;
  }

  /// Las historias del festejo: las que se abren al completar el objetivo
  /// final, en orden.
  List<Historia> get festejo {
    final f = misionFinal;
    if (f == null) return const [];
    return [
      for (final h in historias)
        if (h.desbloqueo case AlCompletar(:final misionId)
            when misionId == f.id)
          h,
    ];
  }

  Mision? mision(String id) {
    for (final m in misiones) {
      if (m.id == id) return m;
    }
    return null;
  }

  Objeto? objeto(String id) {
    for (final o in objetos) {
      if (o.id == id) return o;
    }
    return null;
  }

  Personaje? personaje(String id) {
    for (final p in personajes) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// "18000" → "18.000".
String miles(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}
