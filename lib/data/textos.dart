/// TODOS los textos visibles de la app, en un solo lugar.
///
/// - Arriba, los textos de las pantallas (botones, avisos, permisos).
/// - Abajo, las aventuras: "La torta de cumpleaños del Rocanón" y "Aguas
///   misteriosas".
///
/// Estilo (como los Cuentos de Gramonia, ver `canon/estilo/escritura.md`):
/// frases cortas, para primaria, con voseo. Lo que tiene género va con sus
/// tres variantes `{chico|chica|neutro}`; la neutra reformula.
library;

import 'package:gramonia_core/logica.dart';

import '../logica/aventura.dart';

abstract final class Textos {
  static const appTitulo = 'Gramonia Focus';

  /// Abajo de la portada y en Perfil: "v0.1.0".
  static String versionLabel(String version) => 'v$version';
  static const basadoEn = 'Basado en los Cuentos de Gramonia';

  // ── Portada ────────────────────────────────────────────────────────────
  static const jugar = 'Jugar';
  static const seguirConcentrandome = 'Seguir concentrándome…';
  static const creditosBoton = 'Créditos';
  static String portadaEnCurso(String reloj) =>
      'Hay una concentración en curso\n$reloj';
  static const musica = 'Música';
  static const musicaApagar = 'Apagar la música';
  static const musicaPrender = 'Prender la música';

  // ── Pestañas ───────────────────────────────────────────────────────────
  static const tabFocus = 'Focus';
  static const tabGramonia = 'Gramonia';
  static const tabColeccion = 'Colección';
  static const tabHistorias = 'Historias';
  static const tabPerfil = 'Perfil';

  // ── Bienvenida (primera vez) ───────────────────────────────────────────
  static const bienvenidaTitulo = 'Gramonia Focus';
  static const bienvenidaTexto =
      '¡Hola! Soy Magalí, una niña que va a la escuela. '
      'En Gramonia hay mucho para hacer. '
      'Cada vez que te concentrás, yo junto cosas para nuestras aventuras. '
      '¿Cómo te llamás? ¿Y cómo querés que te hable?';
  static const tuNombre = 'Tu nombre (si querés)';
  static const bienvenidaSeguir = 'Seguir';
  static const queCuentoTitulo = '¿Qué cuento querés empezar?';
  static String hola(String nombre) => '¡Hola, $nombre!';
  static const empezarCuento = 'Empezar este cuento';
  static String genero(Genero g) => switch (g) {
    Genero.chico => 'Chico',
    Genero.chica => 'Chica',
    Genero.neutro => 'Prefiero no decir',
  };

  // ── Focus: antes de empezar ────────────────────────────────────────────
  static const focusTitulo = 'Focus';
  static const irAPortada = 'Volver a la portada';
  static const cuantoTiempo = '¿Cuánto tiempo te vas a concentrar?';
  static const menosMinutos = 'Menos minutos';
  static const masMinutos = 'Más minutos';
  static const queJuntamos = '¿Qué juntamos?';
  static const nadaParaJuntar = 'Ya juntaste todo. ¡Gracias por tanta ayuda!';
  static const descansosTitulo = 'Descansos';
  static const pausaAyuda = 'Podés pausar hasta';
  static const faltanPermisos = 'Para concentrarte faltan permisos.';
  static const verComo = 'Ver cómo';
  static const empezar = '¡A concentrarse!';

  // ── Tutorial: el primer focus ──────────────────────────────────────────
  static const tutorialTitulo = 'Tu primer focus';
  static const tutorialTexto =
      'Hola, soy Magalí. ¡Probemos {juntos|juntas|en equipo} un focus cortito, de 1 minuto!\n'
      'Mientras te concentrás, las apps que distraen se van a dormir un rato. '
      'Y cada minuto me ayuda a juntar cosas para la aventura.';
  static const tutorialPaso1 = 'Dale permiso a Gramonia';
  static const tutorialPaso1Listo = 'Los permisos están listos.';
  static const tutorialPaso1Falta =
      'Hacen falta dos permisos para que las apps descansen. '
      'Mejor con una persona grande.';
  static const tutorialVerPermisos = 'Ver la guía de permisos';
  static const tutorialPaso2 = 'Elegí qué apps descansan';
  static const tutorialPaso2Listo =
      'Ya están elegidas. Las podés cambiar desde tu Perfil.';
  static const tutorialElegirApps = 'Elegir apps';
  static const tutorialPaso3 = 'Probá 1 minuto';
  static const tutorialPaso3Texto =
      'Dejá el celular y respirá despacio. ¡En un ratito termina!';
  static const tutorialEmpezar = 'Probar 1 minuto';

  // ── Focus: sesión en curso ─────────────────────────────────────────────
  static const estadoActiva = 'Concentración activa';
  static const estadoPausa = 'En pausa';
  static const estadoDescanso = 'Descanso';
  static const estadoTerminada = 'Sesión terminada';
  static String pausaQueda(String t) => 'Pausa disponible: $t';
  static const sinPausa = 'Ya usaste la pausa de esta sesión.';
  static String proximoDescanso(String t) => 'Próximo descanso en $t';
  static String vuelveEn(String t) => 'Volvemos en $t';
  static const pausar = 'Pausar';

  /// Solo en la app de prueba (debug).
  static const adelantar30 = '+30 minutos (prueba)';
  static const reanudar = 'Reanudar';
  static const volverYa = 'Volver ya';
  static const descansarAhora = 'Descansar ahora';
  static const terminar = 'Terminar sesión';

  /// Las dos preguntas antes de terminar.
  static const terminarTitulo = '¿Ya te vas?';
  static String terminarTexto(String falta) =>
      'Magalí está tan cerca… Faltan $falta. ¡Vos podés!';
  static const terminarSeguir = 'Sigo con Magalí';
  static const terminarQuiero = 'Quiero terminar';
  static const seguroTitulo = '¿Seguro, seguro?';
  static const seguroTexto =
      'Lo de esta sesión no se junta. Lo que ya tenías sigue guardado.';

  /// Una sesión de antes de la 0.2.0, en el modo normal que había.
  static const seguroTextoNormal =
      'Lo que ya te concentraste en esta sesión cuenta igual.';
  static const seguroSeguir = 'Mejor sigo';
  static const terminarSi = 'Sí, terminar';
  static String juntandoPara(String mision) => 'Juntando para: $mision';

  // ── Focus: al terminar ─────────────────────────────────────────────────
  static const completadaTitulo = '¡Lo lograste!';
  static const interrumpidaTitulo = '¡Buen rato!';
  static const canceladaTitulo = 'Sesión terminada';
  static const canceladaTexto =
      'Esta vez fue muy cortita para juntar algo. ¡La próxima seguro que sí!';
  static const suspendidaTexto =
      'Esta vez no juntamos nada. Lo que ya tenías sigue guardado. '
      'Cuando quieras, probamos de nuevo.';
  static const sinRecompensaTexto =
      'Te concentraste un ratito. Para juntar algo hacen falta unos minutos más.';
  static String juntaste(String cosas) => 'Magalí juntó $cosas.';
  static String misionCompleta(String mision) => '¡Completaste "$mision"!';
  static const historiaNueva = 'Hay una parte nueva del cuento para leer.';
  static const genial = '¡Genial!';
  static const verAventura = 'Ver la aventura';
  static const aventuraCompleta = '¡Completaste la aventura!';
  static const verFestejo = 'Ver el festejo';
  static const festejoTitulo = '¡Feliz cumpleaños, Rocanón!';
  static const premioEnColeccion =
      'La torta del Rocanón se sumó a tu Colección.';
  static const siguiente = 'Seguir';
  static const terminarFestejo = '¡Qué fiesta!';
  static const premioFinal = 'Premio final';

  // ── Aviso cuando se abre una app que descansa ─────────────────────────
  static String quererPausar(String nombre) => nombre.isEmpty
      ? '¿De verdad querés pausar?'
      : '$nombre, ¿de verdad querés pausar?';
  static String appBloqueadaTexto(String app, String falta) =>
      '$app está descansando. Faltan $falta.';
  static const pausarSi = 'Sí, quiero pausar';
  static const suspender = 'Terminar';

  /// La tapa: cubre la app que descansa hasta que aparece Gramonia.
  static const tapaTitulo = '¿De verdad querés pausar?';
  static const tapaTexto = 'Esta app está descansando. Magalí te espera.';
  static const tapaBoton = 'Ir a Gramonia';
  static const seguirConcentrado =
      '{Sigo concentrado|Sigo concentrada|Sigo con la concentración}';

  // ── Notificaciones del celular ─────────────────────────────────────────
  static const notifTerminoTitulo = '¡Terminaste!';
  static const notifTerminoTexto = 'Entrá a Gramonia a ver lo que juntaste.';
  static const notifDescansoTitulo = 'Hora de descansar';
  static const notifDescansoTexto = 'Las apps quedan libres un ratito.';
  static const notifVueltaTitulo = 'Seguimos';
  static const notifVueltaTexto = 'Se terminó el descanso. ¡A concentrarse!';
  static const notifPausaTitulo = 'Se terminó la pausa';
  static const notifPausaTexto = 'La concentración sigue sola.';
  static const notifCanal = 'Focus';

  /// La notificación fija durante la concentración.
  static const vigiaCanal = 'Concentración';
  static const vigiaTitulo = 'Concentración activa';
  static const vigiaTexto = 'Gramonia cuida que las apps descansen.';

  // ── Elegir apps ────────────────────────────────────────────────────────
  static const appsTitulo = 'Apps que descansan';
  static const appsModoElegidas = 'Descansan las que elijo';
  static const appsModoTodas = 'Descansan todas menos las permitidas';
  static const appsAyudaElegidas =
      'Activá las apps que te distraen. Durante la concentración no se van a poder abrir.';
  static const appsAyudaTodas =
      'Descansan todas menos las permitidas. '
      'La lista ya viene armada: cambiá la que quieras.';
  static const appsPermitidas = 'Permitidas';
  static const appsSiNecesitas = 'Solo si las necesitás';
  static const appsSiNecesitasAyuda =
      'Mensajes y música. Descansan, pero las podés permitir. '
      'La música que ya suena sigue sonando.';
  static const appsDescansan = 'Descansan';
  static const appsBuscar = 'Buscar una app';
  static const appsSiempreLibre = 'Siempre disponible';
  static const appsCargando = 'Buscando las apps del celular…';
  static const appsNinguna = 'No encontré apps.';
  static const appsSoloAndroid = 'Esto funciona en un celular Android.';

  // ── Permisos (guía paso a paso) ────────────────────────────────────────
  static const permisosTitulo = 'Permisos';
  static const permisosIntro =
      'Para que las apps descansen de verdad, Gramonia necesita algunos permisos. '
      'Te explico para qué sirve cada uno. Mejor hacerlo con una persona grande.';
  static const permisoNecesario = 'Necesario';
  static const permisoRecomendado = 'Recomendado';
  static const permisoListo = 'Listo';
  static const permisoFalta = 'Falta';
  static const permisoAbrir = 'Abrir ajustes';

  static const permisoUsoTitulo = '1. Acceso de uso';
  static const permisoUsoPara =
      'Sirve para que Gramonia se dé cuenta cuando se abre una app que descansa. '
      'No lee lo que escribís ni lo que ves: solo mira qué app se abrió.';
  static const permisoUsoPasos = [
    'Tocá "Abrir ajustes".',
    'Buscá "Gramonia Focus" y activalo.',
  ];
  static const permisoEncimaTitulo = '2. Mostrar sobre otras apps';
  static const permisoEncimaPara =
      'Sirve para que Gramonia vuelva a la pantalla cuando se abre una app que descansa.';
  static const permisoEncimaPasos = [
    'Tocá "Abrir ajustes".',
    'Buscá "Gramonia Focus" y activalo.',
  ];
  static const permisoRestringidoTitulo =
      '¿Aparece gris o dice "Configuración restringida"?';
  static const permisoRestringidoPasos = [
    'Es normal: Android lo hace con las apps que no vienen de la tienda.',
    'Tocá "Abrir info de la app".',
    'Arriba a la derecha, tocá los tres puntitos ⋮.',
    'Tocá "Permitir configuración restringida".',
    'Volvé acá y hacé el paso 1 de nuevo.',
  ];
  static const permisoAbrirInfo = 'Abrir info de la app';

  static const permisoNotifTitulo = '3. Notificaciones';
  static const permisoNotifPara =
      'Para avisarte cuando termina la concentración o el descanso.';
  static const permisoNotifPasos = [
    'Tocá "Abrir ajustes" y después "Permitir".',
  ];

  static const permisoAlarmasTitulo = '4. Alarmas a horario';
  static const permisoAlarmasPara =
      'Para que el aviso llegue justo a tiempo, aunque el celular duerma.';
  static const permisoAlarmasPasos = [
    'Tocá "Abrir ajustes" y activá "Gramonia Focus".',
  ];

  static const permisoBateriaTitulo = '5. Batería sin restricciones';
  static const permisoBateriaPara =
      'Algunos celulares apagan las apps para ahorrar batería. '
      'Así la concentración no se corta por la mitad.';
  static const permisoBateriaPasos = [
    'Tocá "Abrir ajustes" y elegí "Permitir".',
  ];

  static const permisosQuitar =
      'Los permisos se pueden quitar cuando quieras, desde los Ajustes del celular.';

  // ── Gramonia (aventuras) ───────────────────────────────────────────────
  static const gramoniaTitulo = 'Aventuras de Gramonia';
  static const estadoNoIniciada = 'Todavía no';
  static const estadoDisponible = 'Para empezar';
  static const estadoEnProgreso = 'En camino';
  static const estadoCompletada = '¡Completa!';
  static const misionesTitulo = 'Misiones';
  static const cuentoDeOrigen = 'Inspirada en el cuento';
  static const objetivoFinal = 'Objetivo final';
  static const misionAhora = 'Ahora juntamos esto';
  static String progresoMision(int hecho, int total) =>
      '${miles(hecho)} de ${miles(total)}';
  static String enElCuento(String ref) => 'En el cuento: $ref';

  // ── Colección ──────────────────────────────────────────────────────────
  static const coleccionTitulo = 'Colección';
  static const coleccionVacia =
      'Todavía no juntaste nada. ¡Empezá una sesión de Focus!';
  static String tenes(int n) => 'Tenés $n';
  static const todaviaNo = 'Todavía no lo conseguiste';
  static String totalReunido(String que, (int, int) n) =>
      '$que: ${miles(n.$1)} de ${miles(n.$2)}';
  static String conseguidoEl(String fecha) =>
      'Lo conseguiste por primera vez el $fecha';

  // ── Historias ──────────────────────────────────────────────────────────
  static const historiasTitulo = 'Historias';
  static const historiasVacias =
      'Los cuentos se descubren jugando las aventuras.';
  static const historiaNuevaMarca = 'Nueva';
  static const hayNovedad = 'Hay una parte nueva del cuento';
  static const abrirLibro = 'Leer el cuento';

  // Capítulos previos y rehacer.
  static const verCapitulosPrevios = 'Ver capítulos previos';
  static const capitulosPreviosTitulo = 'Capítulos previos';
  static const capitulosPreviosTexto =
      'Los capítulos que ya completaste, con sus cuentos y todo lo que juntaste.';
  static const rehacer = 'Rehacer este capítulo';
  static const rehacerTitulo = '¿Lo hacemos otra vez?';
  static const rehacerTexto =
      'Vamos a juntar todo de nuevo, desde la primera misión. '
      'Lo que ya juntaste se queda en tu Colección.';
  static const rehacerEspera =
      'Mientras tanto, el capítulo que sigue te espera.';
  static const rehacerSi = '¡Sí, otra vez!';
  static const rehacerNo = 'Ahora no';
  static const rehaciendo = 'Otra vez este capítulo';
  static const rehacerDespues =
      'Lo vas a poder rehacer cuando termines el capítulo que estás jugando.';
  static const rehacerSinSesion =
      'Lo vas a poder rehacer cuando termine esta sesión.';
  static const pasarPagina = 'Pasar la página';
  static const volverPagina = 'Volver a la página anterior';
  static const correLaHoja = 'Corré la hoja desde la esquina';
  static const tocaParaSeguir = 'Tocá para seguir';
  static const tocaParaPasar = 'Tocá para pasar la hoja';
  static const fin = 'FIN';
  static const continuara = 'Continuará...';
  static String parte(int n) => 'Parte $n';
  static String partesAbiertas(int n, int total) =>
      n == 1 ? '1 parte abierta de $total' : '$n partes abiertas de $total';

  // ── Perfil ─────────────────────────────────────────────────────────────
  static const perfilTitulo = 'Perfil';
  static const statFocoTotal = 'Tiempo concentrado';
  static const statCompletadas = 'Sesiones completas';
  static const statInterrumpidas = 'Sesiones cortadas antes';
  static const statObjetos = 'Cosas distintas juntadas';
  static const statUnidades = 'Unidades juntadas';
  static const statAventurasIniciadas = 'Aventuras empezadas';
  static const statAventurasCompletadas = 'Aventuras completas';
  static const statProgreso = 'Progreso general';
  static const historialTitulo = 'Historial';
  static const historialVacio = 'Acá van a aparecer tus sesiones.';
  static const comoTeHablo = 'Cómo te hablamos';
  static const nombrePerfil = 'Tu nombre';
  static const permisosBoton = 'Permisos';
  static const appsBoton = 'Apps que descansan';
  static const ajustesFocusTitulo = 'Ajustes del focus';

  /// Coautora de Gramonia Focus (decidido por Iván). El resto de los
  /// créditos es igual en todos los juegos y viene de gramonia_core.
  static const creditosCoautores = 'Lucía Girotti';

  static String estadoSesion(String nombre) => switch (nombre) {
    'completada' => 'Completa',
    'interrumpida' => 'Cortada antes',
    'cancelada' => 'Cancelada',
    _ => '',
  };

  /// Para las sesiones viejas del historial: antes había dos modos.
  static const modoNormal = 'Modo normal';

  /// Texto de cada opción de descanso (ids de `focus_datos.dart`).
  static String descanso(String id) => switch (id) {
    '25_5' => 'Cada 25 min, 5 min de descanso',
    '50_10' => 'Cada 50 min, 10 min de descanso',
    _ => 'Sin descansos',
  };

  // ── Formatos ───────────────────────────────────────────────────────────

  /// "25 min", "1 h", "1 h 10 min".
  static String minutos(int m) {
    if (m < 60) return '$m min';
    final h = m ~/ 60, r = m % 60;
    return r == 0 ? '$h h' : '$h h $r min';
  }

  /// "4 min 30 s", "1 h 5 min", "20 s".
  static String duracion(int ms) {
    final s = (ms / 1000).ceil();
    if (s < 60) return '$s s';
    final m = s ~/ 60;
    if (m < 60) return s % 60 == 0 ? '$m min' : '$m min ${s % 60} s';
    return minutos(m);
  }

  /// Reloj: "24:59" o "1:04:59".
  static String reloj(int ms) {
    final s = (ms / 1000).ceil();
    String dos(int n) => n.toString().padLeft(2, '0');
    final h = s ~/ 3600, m = (s % 3600) ~/ 60, r = s % 60;
    return h > 0 ? '$h:${dos(m)}:${dos(r)}' : '${dos(m)}:${dos(r)}';
  }

  /// "29/11/2026".
  static String fecha(DateTime d) => '${d.day}/${d.month}/${d.year}';

  /// "29/11 14:05".
  static String fechaHora(DateTime d) =>
      '${d.day}/${d.month} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  /// "5 bolsas de semillas y 2 canastas de huevos".
  static String lista(List<String> cosas) {
    if (cosas.length <= 1) return cosas.join();
    return '${cosas.sublist(0, cosas.length - 1).join(', ')} y ${cosas.last}';
  }
}

// ════════════════════════════════════════════════════════════════════════
// AVENTURA: LA TORTA DE CUMPLEAÑOS DEL ROCANÓN
// Inspirada en "El cumpleaños más esperado", de Iván Knopoff. Es una
// historia nueva: Magalí ayuda a cada grupo a juntar su parte de la torta.
// Ingredientes y cantidades, como en el cuento.
// ════════════════════════════════════════════════════════════════════════

abstract final class TextosTorta {
  static const nombre = 'La torta de cumpleaños del Rocanón';
  static const descripcion =
      'El Rocanón le da luz a todo Gramonia, pero nunca tuvo una torta de cumpleaños. '
      'Este año va a tener la más grande de todas. '
      'Ayudá a Magalí a juntar los ingredientes.';
  static const cuento = 'El cumpleaños más esperado, de Iván Knopoff';

  // Personajes.
  static const magali = 'Magalí';
  static const hadaMadrina = 'Hada Madrina';
  static const rocanon = 'Rocanón';
  static const anita = 'Anita';
  static const ancianos = 'Los Ancianos';
  static const vacaYToro = 'Vaca y Toro';
  static const mono = 'Mono';
  static const dragones = 'Los dragones';
  static const caperucitas = 'Las Caperucitas';
  static const hadas = 'Las Hadas';
  static const sirenaHadas = 'Las SirenHadas';
  static const hormiguitas = 'Las Hormiguitas';
  static const animales = 'Los Animales';
  static const loboDesierto = 'El Lobo del Desierto';
  static const lobosRioLaguna = 'Los Lobos del Río y de la Laguna';

  // Objetos (singular, plural, descripción).
  static const semillas = (
    'kilo de semillas',
    'kilos de semillas',
    'Semillas para moler y hacer harina. Las Caperucitas las muelen: ras, ras, ras.',
  );
  static const huevos = (
    'huevo',
    'huevos',
    'Huevos bien cuidados por los dragones.',
  );
  static const nectar = (
    'litro de néctar',
    'litros de néctar',
    'Néctar de fruta silvestre, juntado por las Hadas.',
  );
  static const caracolas = (
    'caracola',
    'caracolas',
    'Caracolas de todos los colores, de la costa y del fondo del mar.',
  );
  static const flores = (
    'flor',
    'flores',
    'Flores para decorar la torta. Las traen las Hormiguitas.',
  );
  static const leche = (
    'litro de leche',
    'litros de leche',
    'Leche fresca del Reino Animal.',
  );
  static const chocolate = (
    'barra de chocolate',
    'barras de chocolate',
    'Chocolate del Desierto. Huele riquísimo.',
  );
  static const rellenos = (
    'sabor de relleno',
    'sabores de relleno',
    'Cada uno distinto. Los preparan los Lobos del Río y de la Laguna.',
  );
  static const pisos = (
    'piso de torta',
    'pisos de torta',
    'Horneados en el corazón de la Montaña Dragón.',
  );

  // Misiones (título, descripción, referencia del cuento).
  static const mHuevos = (
    'Los huevos',
    'Los dragones juntan los huevos. Magalí los ayuda a contar.',
    'más de 18.000 huevos',
  );
  static const mHarina = (
    'La harina',
    'Las Caperucitas muelen semillas para hacer harina.',
    '2.000 kilos de semillas',
  );
  static const mNectar = (
    'El néctar',
    'Las Hadas juntan néctar de fruta silvestre.',
    '900 litros de néctar',
  );
  static const mCaracolas = (
    'Las caracolas',
    'Las SirenHadas buscan caracolas de colores.',
    'caracolas de todos los colores',
  );
  static const mFlores = (
    'Las flores',
    'Las Hormiguitas traen flores para decorar.',
    'flores para decorar',
  );
  static const mLeche = (
    'La leche',
    'Los Animales compran la leche.',
    'casi 1.000 litros de leche',
  );
  static const mChocolate = (
    'El chocolate',
    'El Lobo del Desierto consigue el chocolate.',
    'chocolate',
  );
  static const mRellenos = (
    'Los rellenos',
    'Los Lobos del Río y de la Laguna preparan los rellenos.',
    'más de 127 sabores de relleno',
  );
  static const mPisos = (
    'Los 49 pisos',
    'Vaca y Toro dirigen la cocina. Cada piso se hornea en la Montaña Dragón.',
    '49 pisos de torta',
  );

  // ── Historias ──────────────────────────────────────────────────────────

  static const hIntroTitulo = 'Un cumpleaños sin torta';
  static const hIntro = [
    (
      'narracion',
      'Cada vez que el Rocanón da una vuelta, en Gramonia pasa un año.',
    ),
    (
      'narracion',
      'Y una vez por año se reúnen los Ancianos, los primeros habitantes de Gramonia.',
    ),
    ('hada_madrina', 'Tengo que contarles algo triste.'),
    (
      'hada_madrina',
      'El Rocanón nos da luz a todos, nos acompaña cada día... ¡Y nunca, nunca tuvo una torta de cumpleaños!',
    ),
    ('narracion', 'Todos se quedaron callados. ¡Qué tristeza!'),
    (
      'magali',
      '¿Nunca? ¿Ni una velita? ¡Entonces tenemos que hacerle una! ¡La más grande de Gramonia!',
    ),
    (
      'hada_madrina',
      '¡Me encanta la idea! Pero vamos a necesitar la ayuda de todos. Cada grupo va a traer una parte. Magalí, ¿vos nos ayudás?',
    ),
    (
      'magali',
      '¡Sí! ¡Vamos a necesitar muchísimos ingredientes! Y vos también podés ayudar: cada vez que te concentrás, yo junto un poquito más.',
    ),
    ('magali', '¡Shhh! No puedo contar más. ¡Es una sorpresa!'),
  ];

  static const hHuevosTitulo = 'Dieciocho mil huevos';
  static const hHuevos = [
    (
      'dragones',
      '¡Misión cumplida! ¡Dieciocho mil huevos! Los contamos dos veces para estar seguros.',
    ),
    ('magali', '¡Dieciocho mil! ¿Y por qué sale humito de la canasta?'),
    (
      'dragones',
      'Bueno... la primera vez nos equivocamos contando. ¡Y nos sorprendimos bastante!',
    ),
    (
      'magali',
      '¡Jajaja! ¡Gracias, dragones! Los vamos a llevar con mucho cuidado.',
    ),
  ];

  static const hHarinaTitulo = 'Dos mil kilos de semillas';
  static const hHarina = [
    (
      'narracion',
      'Las Caperucitas molieron y molieron. ¡Ras, ras, ras! ¡No pararon ni un segundo!',
    ),
    (
      'magali',
      '¡Dos mil kilos de semillas! ¡Ahora tenemos harina para una torta gigante!',
    ),
    ('magali', '¡Uy! Tengo el vestido todo blanco. ¡Parezco un fantasmita!'),
    ('magali', '¡Gracias por la ayuda! Sin ustedes, todavía estaría moliendo.'),
  ];

  static const hNectarTitulo = 'Novecientos litros';
  static const hNectar = [
    (
      'narracion',
      'Las Hadas volaron de flor en flor y de fruta en fruta, juntando el néctar más rico.',
    ),
    (
      'hada_madrina',
      '¡Novecientos litros de néctar de fruta silvestre! Ni una gota menos.',
    ),
    (
      'magali',
      '¿Puedo probar un poquito? ¡Es para asegurarme de que esté rico!',
    ),
    ('hada_madrina', '¡Un poquito nada más!'),
    ('magali', '¡Ñam! ¡Está riquísimo!'),
  ];

  static const hCaracolasTitulo = 'Una torta con colores';
  static const hCaracolas = [
    (
      'narracion',
      'Las SirenHadas recorrieron la costa y se sumergieron hasta el fondo del mar en busca de los adornos más bonitos.',
    ),
    (
      'narracion',
      'Encontraron caracolas rojas, verdes, celestes, lilas y de colores tan extraños que todavía nadie les puso nombre.',
    ),
    (
      'magali',
      '¡Qué maravilla! ¡Una torta sin colores no es una torta! ¡Va a quedar preciosa!',
    ),
  ];

  static const hFloresTitulo = 'El baile de las flores';
  static const hFlores = [
    (
      'narracion',
      'Las Hormiguitas llegaron en una larga fila. ¡Cada una traía una flor!',
    ),
    ('narracion', 'Después bailaron tres vueltas y un saltito.'),
    (
      'magali',
      '¡En hormigués eso quiere decir «misión cumplida»! ¡Gracias, Hormiguitas!',
    ),
  ];

  static const hLecheTitulo = 'Casi mil litros';
  static const hLeche = [
    (
      'narracion',
      'Los Animales fueron hasta el mercado del Reino Animal y volvieron cargadísimos.',
    ),
    ('narracion', 'Traían tachos y más tachos de leche. ¡Casi mil litros!'),
    (
      'magali',
      '¡Glu, glu! ¡Con esto alcanza para la torta y para preparar una chocolatada para todo Gramonia!',
    ),
  ];

  static const hChocolateTitulo = 'El chocolate del Desierto';
  static const hChocolate = [
    (
      'narracion',
      'Entre las dunas apareció el Lobo del Desierto. Traía un enorme cargamento de chocolate.',
    ),
    ('lobo_desierto', 'Chocolate. Para el Rocanón.'),
    ('magali', '¡Muchas gracias, Lobo! ¿Te vas a quedar para la fiesta?'),
    ('lobo_desierto', 'Tal vez. Si hay torta.'),
    ('magali', '¡Jajaja! ¡Te guardamos una porción!'),
  ];

  static const hRellenosTitulo = 'Ciento veintisiete sabores';
  static const hRellenos = [
    (
      'narracion',
      'Los Lobos del Río y de la Laguna se pusieron manos a la obra para preparar los rellenos.',
    ),
    ('magali', '¿Cuántos sabores tenemos?'),
    ('lobos_rio_laguna', '¡Más de ciento veintisiete!'),
    ('magali', '¡¿Tantos?! ¿Y cuál es el más rico?'),
    ('lobos_rio_laguna', '¡Todos!'),
    ('magali', '¡Entonces vamos a tener que probarlos todos!'),
  ];

  static const hPisosTitulo = 'Manos a la masa';
  static const hPisos = [
    (
      'narracion',
      '¡Llegó el gran día! Vaca y Toro se pusieron sus gorros de cocineros.',
    ),
    ('vaca_toro', '¡A batir, a mezclar y a amasar!'),
    (
      'narracion',
      'Mono y las personas amasaron sin parar. ¡Mono terminó con harina hasta en las orejas!',
    ),
    (
      'narracion',
      'Los pisos se hornearon en el corazón de la Montaña Dragón, el lugar más caliente de Gramonia.',
    ),
    (
      'narracion',
      'Después apilaron los 49 pisos, los rellenaron con los 127 sabores y los decoraron con caracolas y flores.',
    ),
    (
      'magali',
      '¡Es la torta más alta que vi en mi vida! ¡Casi toca las nubes!',
    ),
    ('magali', 'Pero todavía falta algo... ¡Las velas!'),
  ];

  /// El final del cuento: una sola parte, que se abre al completar las velas
  /// (decidido por Iván, 2026-12-26). Junta las velas, el deseo, la fiesta y
  /// el regreso.
  static const capituloFinalTitulo = 'Capítulo final';
  static const hVelas = [
    (
      'narracion',
      'Ya estaba oscureciendo. Llegó el momento de poner las velas. ¡Una por una! Cuatro mil setecientas veintiuna.',
    ),
    (
      'magali',
      '¿Y ahora quién las prende? ¡Son un montón! ¡Vamos a tardar hasta el próximo cumpleaños!',
    ),
    (
      'hada_madrina',
      '¡Para eso tenemos a Anita! Es el Hada que mejor sabe prender velas.',
    ),
    ('anita', '¡Allá voy! ¡Prepárense!'),
    (
      'narracion',
      'Anita voló alrededor de la torta y, una por una, encendió las cuatro mil setecientas veintiuna velas.',
    ),
    (
      'narracion',
      'Entonces, desde lo alto, apareció el Rocanón. Venía envuelto en un enorme abrigo para no encandilar a nadie con sus alas.',
    ),
    ('rocanon', '¿Todo esto... es para mí?'),
    (
      'narracion',
      'Al Rocanón se le escaparon unas lágrimas grandes como gotas de lluvia.',
    ),
    (
      'narracion',
      'Y todos los habitantes de Gramonia comenzaron a cantar, por primera vez: «¡Que los cumplas feliz!».',
    ),
  ];

  static const hFinal = [
    (
      'narracion',
      'El Rocanón tomó mucho aire y sopló. ¡Fuuuuuu! Las cuatro mil setecientas veintiuna velas se apagaron de un solo soplido.',
    ),
    ('magali', '¡Guau! ¡Qué soplido! Rocanón, ¿qué deseo pediste?'),
    ('rocanon', 'Ninguno, Magalí.'),
    (
      'rocanon',
      'Mi deseo más grande se acaba de cumplir. Nunca imaginé que tantos amigos prepararían algo tan hermoso para mí.',
    ),
    (
      'magali',
      '¡La hicimos entre todos! ¡Y vos nos diste la luz para poder hacerlo!',
    ),
  ];

  static const hFiesta = [
    (
      'narracion',
      '¡Y entonces empezó la fiesta! Todos jugaron, se rieron y cantaron.',
    ),
    (
      'narracion',
      'Corrieron de acá para allá, saltaron y comieron torta, caramelos... ¡y más torta!',
    ),
    ('dragones', '¿Queda otra porción? Es para un amigo. ¡El amigo soy yo!'),
    (
      'narracion',
      'Las Hormiguitas bailaron tres vueltas y un saltito. Y otras tres. Y otras tres más.',
    ),
    (
      'narracion',
      'Al final, todos terminaron agotados, con la panza llena y una sonrisa enorme.',
    ),
  ];

  static const hRegreso = [
    (
      'narracion',
      'Muy tarde, cuando ya nadie podía ni dar un paso más, llegó el momento de despedirse.',
    ),
    (
      'rocanon',
      '¡Gracias a todos! ¡Y gracias a vos, que te concentraste tanto para ayudar a preparar mi cumpleaños!',
    ),
    (
      'narracion',
      'El Rocanón voló hasta la copa del Árbol Mágico. Nunca se había sentido tan querido.',
    ),
    ('magali', '¡Feliz cumpleaños, Rocanón!'),
    (
      'narracion',
      'Y mientras Gramonia se quedaba dormida, el Rocanón siguió brillando. Esta vez, un poquito más feliz que nunca.',
    ),
  ];

  // Las velas y el premio final.
  static const velas = (
    'vela',
    'velas',
    'Velitas de colores. Anita las va a prender una por una.',
  );
  static const mVelas = (
    'Las velas',
    'Anita prepara las velas para la torta. Hay que ponerlas una por una.',
    '4.721 velas',
  );
  static const premio = (
    'torta del Rocanón',
    'tortas del Rocanón',
    'La torta más grande de Gramonia: 49 pisos, 127 sabores y 4.721 velas. La hicieron entre todos.',
  );
}

// ════════════════════════════════════════════════════════════════════════
// AVENTURA: AGUAS MISTERIOSAS
// Inspirada en "Aguas misteriosas", de Iván Knopoff. En el presente, las
// SirenHadas le cuentan a Magalí la historia de hace muchos años de la
// Caperucita Morado Arándano (decidido por Iván, 2026-12-27). Las islas, en
// orden: roja, naranja, amarilla, verde, celeste, azul y morada (decidido
// por Iván, 2026-12-27). Todo lo que no sale del cuento es (a confirmar):
// los textos de las historias, las misiones y las caracolas de cada isla.
// ════════════════════════════════════════════════════════════════════════

abstract final class TextosAguas {
  static const nombre = 'Aguas misteriosas';
  static const descripcion =
      'Hace muchos años, la Caperucita Morado Arándano navegó hasta las siete Islas Arcoíris. '
      'Las SirenHadas le cuentan su historia a Magalí. '
      'Ayudá a Magalí a juntar caracolas para escucharla entera.';
  static const cuento = 'Aguas misteriosas, de Iván Knopoff';
  static const nombreTotal = 'Caracolas';

  // Personajes.
  static const magali = 'Magalí';
  static const caperucita = 'Caperucita Morado Arándano';
  static const lorito = 'El lorito';
  static const sirenHadas = 'Las SirenHadas';
  static const duendecitos = 'Los duendecitos';

  // Objetos (singular, plural, descripción). Una caracola distinta por etapa.
  static const caracolaSirenas = (
    'caracola de las SirenHadas',
    'caracolas de las SirenHadas',
    'Las caracolas del juego de las SirenHadas. ¿Quién encuentra más?',
  );
  static const caracolasIslas = [
    (
      'caracola de la Isla Roja',
      'caracolas de la Isla Roja',
      'Caracolas de la primera isla. Las cuidan los duendecitos rojos.',
    ),
    (
      'caracola de la Isla Naranja',
      'caracolas de la Isla Naranja',
      'Caracolas de la segunda isla. Las cuidan los duendecitos naranjas.',
    ),
    (
      'caracola de la Isla Amarilla',
      'caracolas de la Isla Amarilla',
      'Caracolas de la tercera isla. Las cuidan los duendecitos amarillos.',
    ),
    (
      'caracola de la Isla Verde',
      'caracolas de la Isla Verde',
      'Caracolas de la cuarta isla. Las cuidan los duendecitos verdes.',
    ),
    (
      'caracola de la Isla Celeste',
      'caracolas de la Isla Celeste',
      'Caracolas de la quinta isla. Las cuidan los duendecitos celestes.',
    ),
    (
      'caracola de la Isla Azul',
      'caracolas de la Isla Azul',
      'Caracolas de la sexta isla. Las cuidan los duendecitos azules.',
    ),
    (
      'caracola de la Isla Morada',
      'caracolas de la Isla Morada',
      'Caracolas de la séptima isla. Las cuidan los duendecitos morados.',
    ),
  ];

  // Misiones (título, descripción).
  static const mSirenas = (
    'El juego de las caracolas',
    'Afuera de la costa, las SirenHadas invitan a la Caperucita a jugar: ¿quién encuentra más caracolas?',
  );
  static const mIslas = [
    (
      'La Isla Roja',
      'Las SirenHadas guían el barco hasta la primera isla. Juntá sus caracolas.',
    ),
    (
      'La Isla Naranja',
      'Las SirenHadas nadan adelante del barco hasta la segunda isla. Juntá sus caracolas.',
    ),
    (
      'La Isla Amarilla',
      'Las SirenHadas conocen los caminos del arrecife. Juntá las caracolas de la tercera isla.',
    ),
    (
      'La Isla Verde',
      'Alguien golpea el barco antes de llegar a la cuarta isla. Juntá sus caracolas.',
    ),
    (
      'La Isla Celeste',
      'En la quinta isla, el cielo y el agua son del mismo color. Juntá sus caracolas.',
    ),
    (
      'La Isla Azul',
      'Los duendecitos de la sexta isla saben algo. Juntá sus caracolas.',
    ),
    (
      'La Isla Morada',
      'La última isla, del color de la caperuza de la Caperucita. Juntá sus caracolas.',
    ),
  ];

  // ── Historias ──────────────────────────────────────────────────────────

  static const hIntroTitulo = 'Una historia en el mar';
  static const hIntro = [
    ('narracion', 'Una tarde, Magalí fue a la Costa a mirar el mar.'),
    (
      'sirenhadas',
      '¡Hola, Magalí! ¿Querés escuchar una historia? Pasó hace muchos, muchos años.',
    ),
    ('magali', '¡Sí! ¡Me encantan las historias!'),
    (
      'narracion',
      'Cuando el Árbol Mágico medía apenas treinta o cuarenta metros, una Caperucita se subió a un barco y navegó. Navegó lejos, muy lejos.',
    ),
    (
      'narracion',
      'Era la Caperucita Morado Arándano. Tenía un parche morado, un lorito chiquitito y, en la mano izquierda, un garfio de bronce. Y listo: ¡era pirata!',
    ),
    (
      'caperucita_arandano',
      '¿Qué habrá más allá de la costa de Gramonia? ¡Quiero verlo todo!',
    ),
    ('lorito', '¡Todo, todo!'),
    (
      'sirenhadas',
      'La historia es larga, Magalí. Para contarla entera, vamos a necesitar muchas caracolas.',
    ),
    (
      'magali',
      '¡Yo las junto! Y vos también podés ayudar: cada vez que te concentrás, yo junto un poquito más.',
    ),
  ];

  static const hSirenasTitulo = 'El juego de las SirenHadas';
  static const hSirenas = [
    (
      'narracion',
      'Afuera de la costa, el barco se encontró con las SirenHadas, las habitantes más vistosas de esas aguas.',
    ),
    ('sirenhadas', '¿Jugás con nosotras a buscar la caracola?'),
    ('caperucita_arandano', '¡Sí! ¡A la una, a las dos y a las tres!'),
    (
      'narracion',
      'Buscaron arriba de las olas, abajo de las olas y entre las algas. ¡Splash, splash, splash!',
    ),
    ('lorito', '¡Caracola! ¡Caracola!'),
    (
      'sirenhadas',
      'Allá lejos hay siete islas, cada una de un color diferente: las Islas Arcoíris. ¿Te guiamos?',
    ),
    ('caperucita_arandano', '¡Rumbo a las Islas Arcoíris!'),
  ];

  static const hIslasTitulos = [
    'Los primeros habitantes',
    'Un descubrimiento entre colores',
    'Los secretos del arrecife',
    'Una visita inesperada',
    'Un cielo en el agua',
    'Una nueva pista',
    'El final de la expedición',
  ];
  static const hIslas = [
    [
      (
        'narracion',
        'La primera isla era roja, roja como una frutilla. ¡Era la Isla Roja!',
      ),
      ('duendecitos', '¡Hola, Caperucita! ¿Viniste en barco? ¡Qué valiente!'),
      (
        'caperucita_arandano',
        '¡Qué lindos son! ¡Y son rojos, igual que su isla!',
      ),
      (
        'sirenhadas',
        'Cada isla tiene sus duendecitos, del mismo color. Ya vas a ver.',
      ),
    ],
    [
      (
        'narracion',
        'Las SirenHadas nadaron adelante del barco hasta la Isla Naranja.',
      ),
      (
        'duendecitos',
        '¿Jugamos a la escondida? Acá todo es naranja. ¡Nadie nos encuentra!',
      ),
      (
        'narracion',
        'La Caperucita buscó atrás de una piedra naranja, abajo de una hoja naranja… ¡y adentro de una caracola naranja!',
      ),
      ('lorito', '¡Encontrado! ¡Encontrado!'),
      ('duendecitos', '¡Jajaja! ¡Sos muy buena buscando!'),
      (
        'sirenhadas',
        '¡Es que jugó con nosotras a buscar caracolas! Tiene mucha práctica.',
      ),
    ],
    [
      (
        'sirenhadas',
        'Las siete islas forman un arrecife. Abajo del agua hay caminos que solo conocemos nosotras.',
      ),
      (
        'narracion',
        'Las SirenHadas guiaron el barco entre las rocas, despacito, despacito, hasta la Isla Amarilla.',
      ),
      (
        'duendecitos',
        '¡Qué bien que vinieron con las SirenHadas! Ellas conocen cada roca.',
      ),
      ('caperucita_arandano', '¡Gracias, amigas! ¡Sin ustedes no llegaba!'),
    ],
    [
      (
        'narracion',
        'Antes de llegar a la Isla Verde, alguien golpeó el barco. ¡Toc, toc, toc!',
      ),
      ('caperucita_arandano', '¿Quién anda ahí?'),
      (
        'duendecitos',
        '¡Somos nosotros! Vinimos nadando a saludarte. ¡No aguantábamos más!',
      ),
      ('lorito', '¡Visita! ¡Visita!'),
      (
        'narracion',
        'Los duendecitos verdes subieron al barco y la acompañaron hasta su isla, cantando.',
      ),
      ('sirenhadas', '¡Y nosotras cantamos con ellos! Glu, glu, la, la, laaa.'),
    ],
    [
      (
        'narracion',
        'La Isla Celeste era tan celeste que no se sabía dónde terminaba el cielo y dónde empezaba el agua.',
      ),
      ('duendecitos', 'Acá nos encanta mirar las nubes. ¿Te quedás un ratito?'),
      (
        'narracion',
        'Y se quedaron panza arriba, mirando nubes. Una nube tenía forma de lorito.',
      ),
      ('lorito', '¡Lorito! ¡Lorito!'),
      (
        'sirenhadas',
        'Descansá, Caperucita. Mañana te llevamos a la isla que sigue.',
      ),
    ],
    [
      (
        'narracion',
        'En la Isla Azul, los duendecitos azules miraban el mar, muy callados.',
      ),
      ('caperucita_arandano', '¿Qué miran?'),
      (
        'duendecitos',
        'Cuando llegues a la última isla, mirá más allá. Los duendecitos morados saben un secreto.',
      ),
      (
        'sirenhadas',
        'Nosotras te acompañamos hasta la última isla. Pero más lejos, no.',
      ),
    ],
    [
      (
        'narracion',
        'Por fin llegaron a la séptima isla: la Isla Morada. ¡Morada como la caperuza de la Caperucita!',
      ),
      ('caperucita_arandano', '¡Es de mi color! ¡Igual que mi parche!'),
      (
        'duendecitos',
        '¡Bienvenida! Recorriste las siete Islas Arcoíris. ¡Llegaste lejísimos!',
      ),
      ('sirenhadas', '¡Lo lograste! Y nosotras te acompañamos en cada isla.'),
      (
        'caperucita_arandano',
        '¡Gracias, amigas! ¡Ahora sí soy una pirata de verdad!',
      ),
    ],
  ];

  static const hIslaNegraTitulo = 'El misterio de la Isla Negra';
  static const hIslaNegra = [
    (
      'narracion',
      'Pasando la Isla Morada, la Caperucita vio algo raro: un manchón negro, lejos, en el mar.',
    ),
    ('caperucita_arandano', '¿Qué es eso? ¡Vamos a ver!'),
    (
      'narracion',
      'Pero las aguas se agitaron. Las olas subían y bajaban, y el barco crujía: crac, crac, crac.',
    ),
    ('lorito', '¡Volvamos! ¡Volvamos!'),
    (
      'duendecitos',
      'Esa es la Isla Negra. Nadie puede ir hasta allá. El mar no deja.',
    ),
    ('caperucita_arandano', '¿Y quién vive ahí?'),
    ('duendecitos', 'Ahí vive Mututu. Pero eso… es otra historia.'),
    (
      'narracion',
      'La Caperucita siguió viajando de isla en isla con los duendecitos. Y muchas Caperucitas la imitaron: se pusieron parches del color de sus caperuzas y se hicieron navegantes. ¡Las Caperucitas-Piratas!',
    ),
    ('sirenhadas', 'Y así termina nuestra historia, Magalí. Bueno… por ahora.'),
    ('magali', '¿Por ahora? ¿Qué habrá en la Isla Negra?'),
  ];

  // El final del festejo.
  static const festejoTitulo = '¡Siete islas, siete colores!';
  static const festejoBoton = '¡Qué viaje!';
}
