/// Datos de la aventura "La torta de cumpleaños del Rocanón": ids,
/// cantidades y recompensas. Los textos están en `textos.dart`
/// (TextosTorta).
///
/// Cantidades del cuento. Cada bloque de 5 minutos de concentración da al azar
/// entre el 5 y el 11 % de lo que pide la misión (decidido por Iván,
/// 2026-12-26: un tercio menos de tiempo que con el 3 al 8 %), siempre en
/// números enteros.
///
/// | Misión      | Hacen falta              | Por cada 5 min |
/// | ----------- | ------------------------ | -------------- |
/// | Huevos      | 18.000 (más de 18.000)   | 900 a 1.980    |
/// | Harina      | 2.000 kilos de semillas  | 100 a 220      |
/// | Néctar      | 900 litros               | 45 a 99        |
/// | Caracolas   | 100 *                    | 5 a 11         |
/// | Flores      | 200 *                    | 10 a 22        |
/// | Leche       | 1.000 litros (casi)      | 50 a 110       |
/// | Chocolate   | 50 barras *              | 3 a 5          |
/// | Rellenos    | 130 sabores (más de 127) | 7 a 14         |
/// | Pisos       | 49                       | 3 a 5          |
/// | Velas       | 4.721 (objetivo final)   | 237 a 519      |
///
/// Cada misión lleva unos 13 bloques (unos 650 minutos en total). Ver
/// `MotorAventuras.minutosEstimados`.
/// * El cuento no dice cuántas: cantidad elegida para el juego (confirmada por Iván, 2026-11-29).
///
/// Al completar las velas se abre el festejo: el capítulo final (las velas,
/// el deseo, la fiesta y el regreso al Árbol) y el premio final, la torta del
/// Rocanón.
library;

import '../logica/aventura.dart';
import 'textos.dart';

/// Un bloque cada 5 minutos de foco: una sesión de 25 minutos son 5 bloques.
const reglaTorta = ReglaRecompensa(
  minutosPorBloque: 5,
  porcentajeMinimo: 5,
  porcentajeMaximo: 11,
);

Objeto _objeto(String id, (String, String, String) t, {String? dibujo}) =>
    Objeto(
      id: id,
      nombre: t.$1,
      nombrePlural: t.$2,
      descripcion: t.$3,
      imagen: 'assets/objetos/${dibujo ?? id}.webp',
    );

Mision _mision(
  String id,
  (String, String, String) t, {
  required String objeto,
  required int necesarios,
  required List<String> personajes,
  List<String> requiere = const [],
  bool esFinal = false,
}) => Mision(
  id: id,
  titulo: t.$1,
  descripcion: t.$2,
  referencia: t.$3,
  objetoId: objeto,
  necesarios: necesarios,
  personajes: personajes,
  requiere: requiere,
  esFinal: esFinal,
);

Historia _historia(
  String id,
  String titulo,
  Desbloqueo d,
  List<(String, String)> lineas, {
  String? imagen,
}) => Historia(
  id: id,
  titulo: titulo,
  desbloqueo: d,
  lineas: [for (final (q, t) in lineas) Linea(q, t)],
  imagen: imagen,
);

/// Misiones de ingredientes, en el orden del cuento: cada una se abre al
/// completar la anterior (decidido por Iván, 2026-12-26).
const _ingredientes = [
  'torta_huevos',
  'torta_harina',
  'torta_nectar',
  'torta_caracolas',
  'torta_flores',
  'torta_leche',
  'torta_chocolate',
  'torta_rellenos',
];

final aventuraTorta = Aventura(
  id: 'torta_rocanon',
  nombre: TextosTorta.nombre,
  descripcion: TextosTorta.descripcion,
  cuentoDeOrigen: TextosTorta.cuento,
  imagen: 'canon/assets/personajes/rocanon.webp',
  recompensa: reglaTorta,
  personajes: const [
    Personaje(
      id: 'magali',
      nombre: TextosTorta.magali,
      imagen: 'canon/assets/personajes/magali.webp',
    ),
    Personaje(
      id: 'hada_madrina',
      nombre: TextosTorta.hadaMadrina,
      imagen: 'canon/assets/personajes/hada_madrina.webp',
    ),
    Personaje(
      id: 'rocanon',
      nombre: TextosTorta.rocanon,
      imagen: 'canon/assets/personajes/rocanon.webp',
    ),
    Personaje(
      id: 'dragones',
      nombre: TextosTorta.dragones,
      imagen: 'canon/assets/personajes/dragones.webp',
    ),
    Personaje(
      id: 'caperucitas',
      nombre: TextosTorta.caperucitas,
      imagen: 'canon/assets/personajes/caperucita_espalda.webp',
    ),
    Personaje(
      id: 'hadas',
      nombre: TextosTorta.hadas,
      imagen: 'canon/assets/personajes/hadas.webp',
    ),
    Personaje(
      id: 'sirenhadas',
      nombre: TextosTorta.sirenaHadas,
      imagen: 'canon/assets/personajes/sirenhadas.webp',
    ),
    Personaje(
      id: 'hormiguitas',
      nombre: TextosTorta.hormiguitas,
      imagen: 'canon/assets/personajes/hormigas.webp',
    ),
    Personaje(
      id: 'animales',
      nombre: TextosTorta.animales,
      imagen: 'canon/assets/personajes/animales.webp',
    ),
    Personaje(
      id: 'lobo_desierto',
      nombre: TextosTorta.loboDesierto,
      imagen: 'canon/assets/personajes/lobo_desierto.webp',
    ),
    Personaje(
      id: 'lobos_rio_laguna',
      nombre: TextosTorta.lobosRioLaguna,
      imagen: 'canon/assets/personajes/lobos_rio_laguna.webp',
    ),
    Personaje(
      id: 'vaca_toro',
      nombre: TextosTorta.vacaYToro,
      imagen: 'canon/assets/personajes/vaca_toro.webp',
    ),
    Personaje(
      id: 'mono',
      nombre: TextosTorta.mono,
      imagen: 'canon/assets/personajes/mono.webp',
    ),
    Personaje(
      id: 'anita',
      nombre: TextosTorta.anita,
      imagen: 'canon/assets/personajes/anita.webp',
    ),
    Personaje(
      id: 'ancianos',
      nombre: TextosTorta.ancianos,
      imagen: 'canon/assets/personajes/ancianos.webp',
    ),
  ],
  objetos: [
    _objeto('huevos', TextosTorta.huevos),
    _objeto('semillas', TextosTorta.semillas),
    _objeto('nectar', TextosTorta.nectar),
    _objeto('caracolas', TextosTorta.caracolas),
    _objeto('flores', TextosTorta.flores),
    _objeto('leche', TextosTorta.leche),
    _objeto('chocolate', TextosTorta.chocolate),
    _objeto('rellenos', TextosTorta.rellenos),
    _objeto('pisos_torta', TextosTorta.pisos),
    _objeto('velas', TextosTorta.velas),
  ],
  premio: _objeto('torta_gigante', TextosTorta.premio, dibujo: 'torta_final'),
  misiones: [
    _mision(
      'torta_huevos',
      TextosTorta.mHuevos,
      objeto: 'huevos',
      necesarios: 18000,
      personajes: ['dragones'],
    ),
    _mision(
      'torta_harina',
      TextosTorta.mHarina,
      objeto: 'semillas',
      necesarios: 2000,
      personajes: ['caperucitas', 'magali'],
      requiere: ['torta_huevos'],
    ),
    _mision(
      'torta_nectar',
      TextosTorta.mNectar,
      objeto: 'nectar',
      necesarios: 900,
      personajes: ['hadas', 'hada_madrina'],
      requiere: ['torta_harina'],
    ),
    _mision(
      'torta_caracolas',
      TextosTorta.mCaracolas,
      objeto: 'caracolas',
      necesarios: 100,
      personajes: ['sirenhadas'],
      requiere: ['torta_nectar'],
    ),
    _mision(
      'torta_flores',
      TextosTorta.mFlores,
      objeto: 'flores',
      necesarios: 200,
      personajes: ['hormiguitas'],
      requiere: ['torta_caracolas'],
    ),
    _mision(
      'torta_leche',
      TextosTorta.mLeche,
      objeto: 'leche',
      necesarios: 1000,
      personajes: ['animales'],
      requiere: ['torta_flores'],
    ),
    _mision(
      'torta_chocolate',
      TextosTorta.mChocolate,
      objeto: 'chocolate',
      necesarios: 50,
      personajes: ['lobo_desierto'],
      requiere: ['torta_leche'],
    ),
    _mision(
      'torta_rellenos',
      TextosTorta.mRellenos,
      objeto: 'rellenos',
      necesarios: 130,
      personajes: ['lobos_rio_laguna'],
      requiere: ['torta_chocolate'],
    ),
    _mision(
      'torta_pisos',
      TextosTorta.mPisos,
      objeto: 'pisos_torta',
      necesarios: 49,
      personajes: ['vaca_toro', 'mono', 'dragones'],
      requiere: _ingredientes,
    ),
    _mision(
      'torta_velas',
      TextosTorta.mVelas,
      objeto: 'velas',
      necesarios: 4721,
      personajes: ['anita', 'hada_madrina'],
      requiere: ['torta_pisos'],
      esFinal: true,
    ),
  ],
  historias: [
    _historia(
      'torta_intro',
      TextosTorta.hIntroTitulo,
      const AlEmpezar(),
      TextosTorta.hIntro,
      imagen: 'assets/fondos/cumple-del-rocanon.webp',
    ),
    _historia(
      'torta_h_huevos',
      TextosTorta.hHuevosTitulo,
      const AlCompletar('torta_huevos'),
      TextosTorta.hHuevos,
    ),
    _historia(
      'torta_h_harina',
      TextosTorta.hHarinaTitulo,
      const AlCompletar('torta_harina'),
      TextosTorta.hHarina,
    ),
    _historia(
      'torta_h_nectar',
      TextosTorta.hNectarTitulo,
      const AlCompletar('torta_nectar'),
      TextosTorta.hNectar,
    ),
    _historia(
      'torta_h_caracolas',
      TextosTorta.hCaracolasTitulo,
      const AlCompletar('torta_caracolas'),
      TextosTorta.hCaracolas,
    ),
    _historia(
      'torta_h_flores',
      TextosTorta.hFloresTitulo,
      const AlCompletar('torta_flores'),
      TextosTorta.hFlores,
    ),
    _historia(
      'torta_h_leche',
      TextosTorta.hLecheTitulo,
      const AlCompletar('torta_leche'),
      TextosTorta.hLeche,
    ),
    _historia(
      'torta_h_chocolate',
      TextosTorta.hChocolateTitulo,
      const AlCompletar('torta_chocolate'),
      TextosTorta.hChocolate,
    ),
    _historia(
      'torta_h_rellenos',
      TextosTorta.hRellenosTitulo,
      const AlCompletar('torta_rellenos'),
      TextosTorta.hRellenos,
    ),
    _historia(
      'torta_h_pisos',
      TextosTorta.hPisosTitulo,
      const AlCompletar('torta_pisos'),
      TextosTorta.hPisos,
    ),
    // El capítulo final: se abre al completar las velas.
    _historia(
      'torta_h_velas',
      TextosTorta.capituloFinalTitulo,
      const AlCompletar('torta_velas'),
      [
        ...TextosTorta.hVelas,
        ...TextosTorta.hFinal,
        ...TextosTorta.hFiesta,
        ...TextosTorta.hRegreso,
      ],
    ),
  ],
);
