/// Datos de la aventura "Aguas misteriosas": ids, cantidades y recompensas.
/// Los textos están en `textos.dart` (TextosAguas).
///
/// Se abre al completar la torta del Rocanón (decidido por Iván, 2026-12-27).
/// Usa la misma regla de recompensa que la torta ([reglaTorta]): cada bloque
/// de 5 minutos da al azar entre el 5 y el 11 % de lo que pide la misión.
///
/// | Misión                     | Hacen falta | Por cada 5 min |
/// | -------------------------- | ----------- | -------------- |
/// | El juego de las caracolas  | 100 *       | 5 a 11         |
/// | Cada una de las 7 islas    | 70 *        | 4 a 7          |
///
/// Cada misión lleva unos 13 bloques (unos 520 minutos en total). Ver
/// `MotorAventuras.minutosEstimados`.
/// * El cuento no dice cuántas: cantidad elegida para el juego (a confirmar).
///
/// Misiones en orden: primero las SirenHadas, después las islas, de la roja
/// a la morada. Al completar la Isla Morada se abren su historia y el
/// misterio de la Isla Negra (el festejo). Sin premio final.
///
/// Dibujos: la Caperucita Morado Arándano, el lorito y los duendecitos
/// todavía no tienen (se muestra un ícono). Las caracolas usan el dibujo de
/// las caracolas de la torta hasta tener los suyos (a confirmar).
library;

import '../logica/aventura.dart';
import 'aventura_torta.dart';
import 'textos.dart';

/// Ids de las islas, en orden. Nunca cambian: quedan en la partida.
const islasAguas = [
  'aguas_isla_1',
  'aguas_isla_2',
  'aguas_isla_3',
  'aguas_isla_4',
  'aguas_isla_5',
  'aguas_isla_6',
  'aguas_isla_7',
];

/// Cuántas caracolas pide cada misión.
const caracolasSirenas = 100;
const caracolasPorIsla = 70;

Objeto _caracola(String id, (String, String, String) t) => Objeto(
  id: id,
  nombre: t.$1,
  nombrePlural: t.$2,
  descripcion: t.$3,
  imagen: 'assets/objetos/caracolas.webp',
);

Historia _historia(
  String id,
  String titulo,
  Desbloqueo d,
  List<(String, String)> lineas,
) => Historia(
  id: id,
  titulo: titulo,
  desbloqueo: d,
  lineas: [for (final (q, t) in lineas) Linea(q, t)],
);

String _caracolaIsla(int i) => 'aguas_caracola_isla_${i + 1}';

final aventuraAguas = Aventura(
  id: 'aguas_misteriosas',
  nombre: TextosAguas.nombre,
  descripcion: TextosAguas.descripcion,
  cuentoDeOrigen: TextosAguas.cuento,
  imagen: 'canon/assets/personajes/sirenhadas.webp',
  recompensa: reglaTorta,
  requiere: const ['torta_rocanon'],
  nombreTotal: TextosAguas.nombreTotal,
  festejoTitulo: TextosAguas.festejoTitulo,
  festejoImagen: 'canon/assets/personajes/sirenhadas.webp',
  festejoBoton: TextosAguas.festejoBoton,
  festejoFin: Textos.continuara,
  personajes: const [
    Personaje(
      id: 'magali',
      nombre: TextosAguas.magali,
      imagen: 'canon/assets/personajes/magali.webp',
    ),
    Personaje(id: 'caperucita_arandano', nombre: TextosAguas.caperucita),
    Personaje(id: 'lorito', nombre: TextosAguas.lorito),
    Personaje(
      id: 'sirenhadas',
      nombre: TextosAguas.sirenHadas,
      imagen: 'canon/assets/personajes/sirenhadas.webp',
    ),
    Personaje(id: 'duendecitos', nombre: TextosAguas.duendecitos),
  ],
  objetos: [
    _caracola('aguas_caracola_sirenas', TextosAguas.caracolaSirenas),
    for (var i = 0; i < islasAguas.length; i++)
      _caracola(_caracolaIsla(i), TextosAguas.caracolasIslas[i]),
  ],
  misiones: [
    Mision(
      id: 'aguas_sirenas',
      titulo: TextosAguas.mSirenas.$1,
      descripcion: TextosAguas.mSirenas.$2,
      objetoId: 'aguas_caracola_sirenas',
      necesarios: caracolasSirenas,
      personajes: const ['caperucita_arandano', 'sirenhadas'],
    ),
    for (var i = 0; i < islasAguas.length; i++)
      Mision(
        id: islasAguas[i],
        titulo: TextosAguas.mIslas[i].$1,
        descripcion: TextosAguas.mIslas[i].$2,
        objetoId: _caracolaIsla(i),
        necesarios: caracolasPorIsla,
        personajes: const ['caperucita_arandano', 'sirenhadas', 'duendecitos'],
        requiere: [i == 0 ? 'aguas_sirenas' : islasAguas[i - 1]],
        esFinal: i == islasAguas.length - 1,
      ),
  ],
  historias: [
    _historia(
      'aguas_intro',
      TextosAguas.hIntroTitulo,
      const AlEmpezar(),
      TextosAguas.hIntro,
    ),
    _historia(
      'aguas_h_sirenas',
      TextosAguas.hSirenasTitulo,
      const AlCompletar('aguas_sirenas'),
      TextosAguas.hSirenas,
    ),
    for (var i = 0; i < islasAguas.length; i++)
      _historia(
        'aguas_h_isla_${i + 1}',
        TextosAguas.hIslasTitulos[i],
        AlCompletar(islasAguas[i]),
        TextosAguas.hIslas[i],
      ),
    // El misterio: se abre junto con la última isla, como segunda página del
    // festejo. La Isla Negra y Mututu quedan para otra aventura.
    _historia(
      'aguas_h_isla_negra',
      TextosAguas.hIslaNegraTitulo,
      AlCompletar(islasAguas.last),
      TextosAguas.hIslaNegra,
    ),
  ],
);
