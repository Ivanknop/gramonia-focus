/// Datos de la aventura "La torta de cumpleaños del Rocanón": ids,
/// cantidades y recompensas. Los textos están en `textos.dart`
/// (TextosTorta).
///
/// Cantidades y recompensa (decidido por Iván, 2026-11-29): se juntan las
/// cantidades del cuento, y cada bloque de 5 minutos de concentración da
/// entre el 5 y el 10 % de lo que pide la misión.
///
/// | Misión      | Hacen falta              | Por cada 5 min      | Tiempo  |
/// | ----------- | ------------------------ | ------------------- | ------- |
/// | Huevos      | 18.000 (más de 18.000)   | 900 (5 %)           | 100 min |
/// | Harina      | 2.000 kilos de semillas  | 100 kilos (5 %)     | 100 min |
/// | Néctar      | 900 litros               | 90 litros (10 %)    | 50 min  |
/// | Caracolas   | 100 *                    | 10 (10 %)           | 50 min  |
/// | Flores      | 200 *                    | 20 (10 %)           | 50 min  |
/// | Leche       | 1.000 litros (casi)      | 100 litros (10 %)   | 50 min  |
/// | Chocolate   | 50 barras *              | 5 (10 %)            | 50 min  |
/// | Rellenos    | 130 sabores (más de 127) | 13 (10 %)           | 50 min  |
/// | Pisos       | 49                       | 5 (10 %)            | 50 min  |
/// | Velas       | 4.721 (objetivo final)   | 237 (5 %)           | 100 min |
///
/// Total: 650 minutos (10 h 50 min), unas 26 sesiones de 25 minutos.
/// * El cuento no dice cuántas: cantidad elegida para el juego (confirmada por Iván, 2026-11-29).
///
/// Al completar las velas se abre el festejo: cuatro historias seguidas
/// (Anita, el deseo, la fiesta y el regreso al Árbol) y el premio final, la
/// torta del Rocanón.
library;

import '../logica/aventura.dart';
import 'textos.dart';

/// Un bloque cada 5 minutos de foco: una sesión de 25 minutos son 5 bloques.
const reglaTorta = ReglaRecompensa(minutosPorBloque: 5);

Objeto _objeto(String id, (String, String, String) t) => Objeto(
  id: id,
  nombre: t.$1,
  nombrePlural: t.$2,
  descripcion: t.$3,
  imagen: 'assets/objetos/$id.webp',
);

Mision _mision(
  String id,
  (String, String, String) t, {
  required String objeto,
  required int necesarios,
  required List<String> personajes,
  List<String> requiere = const [],
  required int porBloque,
  bool esFinal = false,
}) => Mision(
  id: id,
  titulo: t.$1,
  descripcion: t.$2,
  referencia: t.$3,
  objetoId: objeto,
  necesarios: necesarios,
  porBloque: porBloque,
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

/// Misiones de ingredientes: se pueden hacer en cualquier orden.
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
  imagen: 'assets/personajes/rocanon.webp',
  recompensa: reglaTorta,
  personajes: const [
    Personaje(
      id: 'magali',
      nombre: TextosTorta.magali,
      imagen: 'assets/personajes/magali.webp',
    ),
    Personaje(
      id: 'hada_madrina',
      nombre: TextosTorta.hadaMadrina,
      imagen: 'assets/personajes/hada_madrina.webp',
    ),
    Personaje(
      id: 'rocanon',
      nombre: TextosTorta.rocanon,
      imagen: 'assets/personajes/rocanon.webp',
    ),
    Personaje(
      id: 'dragones',
      nombre: TextosTorta.dragones,
      imagen: 'assets/personajes/dragones.webp',
    ),
    Personaje(
      id: 'caperucitas',
      nombre: TextosTorta.caperucitas,
      imagen: 'assets/personajes/caperucita_espalda.webp',
    ),
    Personaje(
      id: 'hadas',
      nombre: TextosTorta.hadas,
      imagen: 'assets/personajes/hadas.webp',
    ),
    Personaje(
      id: 'sirenahadas',
      nombre: TextosTorta.sirenaHadas,
      imagen: 'assets/personajes/sirenahadas.webp',
    ),
    Personaje(
      id: 'hormiguitas',
      nombre: TextosTorta.hormiguitas,
      imagen: 'assets/personajes/hormigas.webp',
    ),
    Personaje(
      id: 'animales',
      nombre: TextosTorta.animales,
      imagen: 'assets/personajes/animales.webp',
    ),
    Personaje(
      id: 'lobo_desierto',
      nombre: TextosTorta.loboDesierto,
      imagen: 'assets/personajes/lobo_desierto.webp',
    ),
    Personaje(
      id: 'lobos_rio_laguna',
      nombre: TextosTorta.lobosRioLaguna,
      imagen: 'assets/personajes/lobos_rio_laguna.webp',
    ),
    Personaje(
      id: 'vaca_toro',
      nombre: TextosTorta.vacaYToro,
      imagen: 'assets/personajes/vaca_toro.webp',
    ),
    Personaje(
      id: 'mono',
      nombre: TextosTorta.mono,
      imagen: 'assets/personajes/mono.webp',
    ),
    Personaje(
      id: 'anita',
      nombre: TextosTorta.anita,
      imagen: 'assets/personajes/anita.webp',
    ),
    Personaje(
      id: 'ancianos',
      nombre: TextosTorta.ancianos,
      imagen: 'assets/personajes/ancianos.webp',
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
  premio: _objeto('torta_gigante', TextosTorta.premio),
  misiones: [
    _mision(
      'torta_huevos',
      TextosTorta.mHuevos,
      objeto: 'huevos',
      necesarios: 18000,
      porBloque: 900,
      personajes: ['dragones'],
    ),
    _mision(
      'torta_harina',
      TextosTorta.mHarina,
      objeto: 'semillas',
      necesarios: 2000,
      porBloque: 100,
      personajes: ['caperucitas', 'magali'],
    ),
    _mision(
      'torta_nectar',
      TextosTorta.mNectar,
      objeto: 'nectar',
      necesarios: 900,
      porBloque: 90,
      personajes: ['hadas', 'hada_madrina'],
    ),
    _mision(
      'torta_caracolas',
      TextosTorta.mCaracolas,
      objeto: 'caracolas',
      necesarios: 100,
      porBloque: 10,
      personajes: ['sirenahadas'],
    ),
    _mision(
      'torta_flores',
      TextosTorta.mFlores,
      objeto: 'flores',
      necesarios: 200,
      porBloque: 20,
      personajes: ['hormiguitas'],
    ),
    _mision(
      'torta_leche',
      TextosTorta.mLeche,
      objeto: 'leche',
      necesarios: 1000,
      porBloque: 100,
      personajes: ['animales'],
    ),
    _mision(
      'torta_chocolate',
      TextosTorta.mChocolate,
      objeto: 'chocolate',
      necesarios: 50,
      porBloque: 5,
      personajes: ['lobo_desierto'],
    ),
    _mision(
      'torta_rellenos',
      TextosTorta.mRellenos,
      objeto: 'rellenos',
      necesarios: 130,
      porBloque: 13,
      personajes: ['lobos_rio_laguna'],
    ),
    _mision(
      'torta_pisos',
      TextosTorta.mPisos,
      objeto: 'pisos_torta',
      necesarios: 49,
      porBloque: 5,
      personajes: ['vaca_toro', 'mono', 'dragones'],
      requiere: _ingredientes,
    ),
    _mision(
      'torta_velas',
      TextosTorta.mVelas,
      objeto: 'velas',
      necesarios: 4721,
      porBloque: 237,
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
    // El festejo: se abre todo junto al completar las velas, en este orden.
    _historia(
      'torta_h_velas',
      TextosTorta.hVelasTitulo,
      const AlCompletar('torta_velas'),
      TextosTorta.hVelas,
    ),
    _historia(
      'torta_final',
      TextosTorta.hFinalTitulo,
      const AlCompletar('torta_velas'),
      TextosTorta.hFinal,
    ),
    _historia(
      'torta_fiesta',
      TextosTorta.hFiestaTitulo,
      const AlCompletar('torta_velas'),
      TextosTorta.hFiesta,
    ),
    _historia(
      'torta_regreso',
      TextosTorta.hRegresoTitulo,
      const AlCompletar('torta_velas'),
      TextosTorta.hRegreso,
    ),
  ],
);
