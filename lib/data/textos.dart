/// TODOS los textos visibles de la app, en un solo lugar.
///
/// - Arriba, los textos de las pantallas (botones, avisos, permisos).
/// - Abajo, la aventura "La torta de cumpleaños del Rocanón".
///
/// Estilo (como los Cuentos de Gramonia, ver `canon/estilo/escritura.md`):
/// frases cortas, para primaria, con voseo. Lo que tiene género va con sus
/// tres variantes `{chico|chica|neutro}`; la neutra reformula.
library;

abstract final class Textos {
  static const appTitulo = 'Gramonia Focus';
  static const cargando = 'Cargando…';

  /// Abajo de la portada y en Perfil: "v0.1.0".
  static String versionLabel(String version) => 'v$version';
  static const basadoEn = 'Basado en los Cuentos de Gramonia';

  // ── Pestañas ───────────────────────────────────────────────────────────
  static const tabFocus = 'Focus';
  static const tabGramonia = 'Gramonia';
  static const tabColeccion = 'Colección';
  static const tabHistorias = 'Historias';
  static const tabPerfil = 'Perfil';

  // ── Bienvenida (primera vez) ───────────────────────────────────────────
  static const bienvenidaTitulo = 'Gramonia Focus';
  static const bienvenidaTexto =
      '¡Hola! Soy Sofía, una Caperucita aprendiz. '
      'En Gramonia hay mucho para hacer. '
      'Cada vez que te concentrás, yo junto cosas para nuestras aventuras. '
      '¿Cómo querés que te hable?';
  static const generoChico = 'Chico';
  static const generoChica = 'Chica';
  static const generoNeutro = 'Prefiero no decir';

  // ── Focus: antes de empezar ────────────────────────────────────────────
  static const focusTitulo = 'Focus';
  static const cuantoTiempo = '¿Cuánto tiempo te vas a concentrar?';
  static const menosMinutos = 'Menos minutos';
  static const masMinutos = 'Más minutos';
  static const queJuntamos = '¿Qué juntamos?';
  static const nadaParaJuntar = 'Ya juntaste todo. ¡Gracias por tanta ayuda!';
  static const cambiarMision = 'Cambiar';
  static const modoTitulo = 'Modo';
  static const modoNormal = 'Normal';
  static const modoProfundo = 'Profundo';
  static const modoNormalAyuda =
      'Cuenta el tiempo. Podés usar el celular como siempre.';
  static const modoProfundoAyuda =
      'Cuenta el tiempo y hace descansar las apps que elijas. '
      'Los premios se juntan al llegar al final.';
  static const descansosTitulo = 'Descansos';
  static const pausaAyuda = 'Podés pausar hasta';
  static const elegirApps = 'Elegir apps';
  static String appsElegidas(int n) => switch (n) {
    0 => 'Todavía no elegiste apps',
    1 => '1 app va a descansar',
    _ => '$n apps van a descansar',
  };
  static const todasMenosPermitidas = 'Descansan todas, menos las permitidas';
  static const faltanPermisos = 'Para el modo profundo faltan permisos.';
  static const verComo = 'Ver cómo';
  static const empezar = '¡A concentrarse!';

  // ── Focus: sesión en curso ─────────────────────────────────────────────
  static const estadoActiva = 'Concentración activa';
  static const estadoPausa = 'En pausa';
  static const estadoDescanso = 'Descanso';
  static const estadoTerminada = 'Sesión terminada';
  static const totalElegido = 'Elegiste';
  static const transcurrido = 'Pasaron';
  static const restante = 'Faltan';
  static String pausaQueda(String t) => 'Pausa disponible: $t';
  static const sinPausa = 'Ya usaste la pausa de esta sesión.';
  static String proximoDescanso(String t) => 'Próximo descanso en $t';
  static String vuelveEn(String t) => 'Volvemos en $t';
  static String appsDescansando(int n) =>
      n == 1 ? '1 app está descansando' : '$n apps están descansando';
  static const todasDescansando = 'Las apps están descansando';
  static const pausar = 'Pausar';
  static const reanudar = 'Reanudar';
  static const volverYa = 'Volver ya';
  static const descansarAhora = 'Descansar ahora';
  static const sinDescansos =
      'Para descansar en el medio, elegí descansos antes de empezar.';
  static const terminar = 'Terminar sesión';
  static const terminarTitulo = '¿Terminamos acá?';
  static const terminarTexto =
      'No pasa nada. Lo que ya te concentraste cuenta igual, '
      'y podés empezar otra sesión cuando quieras.';
  static const suspenderTexto =
      'Si suspendés ahora, lo de esta sesión no se junta. '
      'Lo que ya tenías sigue guardado.';
  static const suspenderSi = 'Sí, suspender';
  static const terminarSi = 'Sí, terminar';
  static const terminarNo = 'Seguir';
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
  static String juntaste(String cosas) => 'Sofía juntó $cosas.';
  static String misionCompleta(String mision) => '¡Completaste "$mision"!';
  static const historiaNueva = 'Hay una historia nueva para leer.';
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
  static const appBloqueadaTitulo = 'Esa app está descansando';
  static String appBloqueadaTexto(String falta) =>
      'Vuelve cuando termine la concentración. Faltan $falta. '
      '¿Qué querés hacer?';
  static const suspender = 'Suspender';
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

  /// La notificación fija del modo profundo.
  static const vigiaCanal = 'Modo profundo';
  static const vigiaTitulo = 'Concentración profunda';
  static const vigiaTexto = 'Gramonia cuida que las apps descansen.';

  // ── Elegir apps ────────────────────────────────────────────────────────
  static const appsTitulo = 'Apps que descansan';
  static const appsModoElegidas = 'Descansan las que elijo';
  static const appsModoTodas = 'Descansan todas menos las permitidas';
  static const appsAyudaElegidas =
      'Activá las apps que te distraen. Durante el modo profundo no se van a poder abrir.';
  static const appsAyudaTodas =
      'Activá las apps que querés tener a mano. Todas las demás descansan.';
  static const appsBuscar = 'Buscar una app';
  static const appsSiempreLibre = 'Siempre disponible';
  static const appsCargando = 'Buscando las apps del celular…';
  static const appsNinguna = 'No encontré apps.';
  static const appsSoloAndroid = 'Esto funciona en un celular Android.';

  // ── Permisos (guía paso a paso) ────────────────────────────────────────
  static const permisosTitulo = 'Permisos del modo profundo';
  static const permisosIntro =
      'Para que las apps descansen de verdad, Gramonia necesita algunos permisos. '
      'Te explico para qué sirve cada uno. Mejor hacerlo con una persona grande.';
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
      'Así el modo profundo no se corta en medio de la concentración.';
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
  static const personajesTitulo = 'Quiénes ayudan';
  static const cuentoDeOrigen = 'Inspirada en el cuento';
  static const objetivoFinal = 'Objetivo final';
  static const juntarEsta = 'Juntar esto en la próxima sesión';
  static const elegida = 'Elegida para la próxima sesión';
  static const misionBloqueada = 'Se abre cuando juntes todo lo demás.';
  static String progresoMision(int hecho, int total) =>
      '${numero(hecho)} de ${numero(total)}';
  static String enElCuento(String ref) => 'En el cuento: $ref';

  // ── Colección ──────────────────────────────────────────────────────────
  static const coleccionTitulo = 'Colección';
  static const coleccionVacia =
      'Todavía no juntaste nada. ¡Empezá una sesión de Focus!';
  static String tenes(int n) => 'Tenés $n';
  static const todaviaNo = 'Todavía no lo conseguiste';
  static String conseguidoEl(String fecha) =>
      'Lo conseguiste por primera vez el $fecha';
  static String deLaAventura(String aventura) => 'De la aventura: $aventura';

  // ── Historias ──────────────────────────────────────────────────────────
  static const historiasTitulo = 'Historias';
  static const historiasVacias =
      'Las historias se descubren jugando las aventuras.';
  static const historiaNuevaMarca = 'Nueva';
  static const tocaParaSeguir = 'Tocá para seguir';
  static const fin = 'FIN';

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
  static const permisosBoton = 'Permisos del modo profundo';
  static const appsBoton = 'Apps que descansan';
  static const licencias = 'Licencias';
  static const creditos =
      'Basado en los Cuentos de Gramonia, de Iván y Regi. '
      'Dibujos generados con Google Gemini.';

  static String estadoSesion(String nombre) => switch (nombre) {
    'completada' => 'Completa',
    'interrumpida' => 'Cortada antes',
    'cancelada' => 'Cancelada',
    _ => '',
  };

  static String modo(String nombre) =>
      nombre == 'profundo' ? modoProfundo : modoNormal;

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

  /// "1.000", "18.000".
  static String numero(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// "5 bolsas de semillas y 2 canastas de huevos".
  static String lista(List<String> cosas) {
    if (cosas.length <= 1) return cosas.join();
    return '${cosas.sublist(0, cosas.length - 1).join(', ')} y ${cosas.last}';
  }
}

// ════════════════════════════════════════════════════════════════════════
// AVENTURA: LA TORTA DE CUMPLEAÑOS DEL ROCANÓN
// Inspirada en "El cumpleaños más esperado", de Iván Knopoff. Es una
// historia nueva: Sofía ayuda a cada grupo a juntar su parte de la torta.
// Ingredientes y cantidades, como en el cuento.
// ════════════════════════════════════════════════════════════════════════

abstract final class TextosTorta {
  static const nombre = 'La torta de cumpleaños del Rocanón';
  static const descripcion =
      'El Rocanón le da luz a todo Gramonia, pero nunca tuvo una torta de cumpleaños. '
      'Este año va a tener la más grande de todas. '
      'Ayudá a Sofía a juntar los ingredientes.';
  static const cuento = 'El cumpleaños más esperado, de Iván Knopoff';

  // Personajes.
  static const sofia = 'Sofía';
  static const hadaMadrina = 'Hada Madrina';
  static const rocanon = 'Rocanón';
  static const anita = 'Anita';
  static const ancianos = 'Los Ancianos';
  static const vacaYToro = 'Vaca y Toro';
  static const mono = 'Mono';
  static const dragones = 'Los dragones';
  static const caperucitas = 'Las Caperucitas';
  static const hadas = 'Las Hadas';
  static const sirenaHadas = 'Las SirenaHadas';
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
    'Los dragones juntan los huevos. Sofía los ayuda a contar.',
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
    'Las SirenaHadas buscan caracolas de colores.',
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
      'El Rocanón nos da luz a todos. Y nunca, nunca, tuvo una torta de cumpleaños.',
    ),
    ('narracion', 'Todos se quedaron callados. Qué tristeza.'),
    (
      'sofia',
      '¿Nunca? ¿Ni una vela? ¡Entonces le hacemos una! La más grande de Gramonia.',
    ),
    (
      'hada_madrina',
      'Cada grupo va a traer una parte. Sofía, ¿vos ayudás a todos?',
    ),
    (
      'sofia',
      '¡Sí! Y vos también, ¿no? Cada vez que te concentrás, yo junto ingredientes.',
    ),
    ('sofia', '¡Shhh! Es una sorpresa.'),
  ];

  static const hHuevosTitulo = 'Dieciocho mil huevos';
  static const hHuevos = [
    (
      'dragones',
      '¡Ya está! Más de dieciocho mil huevos. Los contamos dos veces.',
    ),
    ('sofia', '¿Y por qué sale humito?'),
    ('dragones', 'Porque nos equivocamos la primera vez. Y nos sorprendimos.'),
    ('sofia', '¡Gracias! Los vamos a llevar con mucho cuidado.'),
  ];

  static const hHarinaTitulo = 'Dos mil kilos de semillas';
  static const hHarina = [
    ('narracion', 'Las Caperucitas molieron y molieron. Ras, ras, ras.'),
    ('sofia', 'Dos mil kilos de semillas. ¡Ahora es harina!'),
    ('sofia', 'Tengo la caperuza lila toda blanca. Parezco un fantasmita.'),
    ('sofia', '¡Gracias por la ayuda! Sin vos, todavía estaría moliendo.'),
  ];

  static const hNectarTitulo = 'Novecientos litros';
  static const hNectar = [
    ('narracion', 'Las Hadas volaron de flor en flor y de fruta en fruta.'),
    (
      'hada_madrina',
      'Novecientos litros de néctar de fruta silvestre. Ni una gota menos.',
    ),
    ('sofia', '¿Puedo probar un poquito?'),
    ('hada_madrina', 'Un poquito. ¡Ñam!'),
  ];

  static const hCaracolasTitulo = 'Una torta con colores';
  static const hCaracolas = [
    (
      'narracion',
      'Las SirenaHadas buscaron en la costa y en el fondo del mar.',
    ),
    (
      'narracion',
      'Trajeron caracolas rojas, verdes, celestes, lilas y de colores que no tienen nombre.',
    ),
    ('sofia', 'Una torta sin colores no es una torta. ¡Ahora sí!'),
  ];

  static const hFloresTitulo = 'El baile de las flores';
  static const hFlores = [
    ('narracion', 'Las Hormiguitas llegaron en fila, cada una con una flor.'),
    ('narracion', 'Bailaron tres vueltas y un saltito.'),
    ('sofia', 'En hormigués eso quiere decir "listo". ¡Gracias, Hormiguitas!'),
  ];

  static const hLecheTitulo = 'Casi mil litros';
  static const hLeche = [
    ('narracion', 'Los Animales fueron al mercado del Reino Animal.'),
    (
      'narracion',
      'Volvieron con tachos y tachos y tachos de leche. Casi mil litros.',
    ),
    ('sofia', '¡Glu, glu! Alcanza para la torta y para una chocolatada.'),
  ];

  static const hChocolateTitulo = 'El chocolate del Desierto';
  static const hChocolate = [
    ('narracion', 'El Lobo del Desierto apareció entre la arena.'),
    ('lobo_desierto', 'Chocolate. Para el Rocanón.'),
    ('sofia', '¡Gracias, Lobo! ¿Querés venir a la fiesta?'),
    ('lobo_desierto', 'Tal vez. Si hay torta.'),
  ];

  static const hRellenosTitulo = 'Ciento veintisiete sabores';
  static const hRellenos = [
    ('narracion', 'Los Lobos del Río y de la Laguna prepararon los rellenos.'),
    ('sofia', '¿Cuántos sabores son?'),
    ('lobos_rio_laguna', 'Más de ciento veintisiete.'),
    ('sofia', '¿Y cuál es el más rico?'),
    ('lobos_rio_laguna', 'Todos.'),
  ];

  static const hPisosTitulo = 'Manos a la masa';
  static const hPisos = [
    ('narracion', 'Vaca y Toro se pusieron los gorros de cocineros.'),
    ('vaca_toro', '¡A batir, a mezclar y a amasar!'),
    (
      'narracion',
      'Mono y las personas amasaron y amasaron. Mono terminó con harina hasta en las orejas.',
    ),
    (
      'narracion',
      'Cada piso se horneó en el corazón de la Montaña Dragón, el lugar más caliente de Gramonia.',
    ),
    (
      'narracion',
      'Después apilaron los 49 pisos. Los rellenaron con los 127 sabores y los decoraron con caracolas y flores.',
    ),
    ('sofia', '¡Es la torta más alta que vi en mi vida! Casi llega al cielo.'),
    ('sofia', 'Ahora faltan las velas.'),
  ];

  static const hVelasTitulo = 'Cuatro mil setecientas veintiuna velas';
  static const hVelas = [
    (
      'narracion',
      'Ya casi era de noche. Pusieron las velas una por una. Cuatro mil setecientas veintiuna.',
    ),
    ('sofia', '¿Y quién las prende? ¡Son un montón!'),
    ('hada_madrina', 'Anita. Es el Hada que sabe prender velas.'),
    ('anita', '¡Allá voy!'),
    (
      'narracion',
      'Anita voló alrededor de la torta y las prendió todas, una por una.',
    ),
    (
      'narracion',
      'Entonces bajó el Rocanón, envuelto en un abrigo grande, para no encandilar a nadie con sus alas.',
    ),
    ('rocanon', '¿Todo esto… es para mí?'),
    (
      'narracion',
      'Al Rocanón se le cayeron unas lágrimas grandes como gotas de lluvia.',
    ),
    (
      'narracion',
      'Y todo Gramonia le cantó, por primera vez: "¡Que los cumplas feliz!"',
    ),
  ];

  static const hFinalTitulo = 'El deseo';
  static const hFinal = [
    (
      'narracion',
      'El Rocanón tomó aire y sopló. ¡Fuuuuuu! Se apagaron las 4.721 velas.',
    ),
    ('sofia', 'Rocanón, ¿qué deseo pediste?'),
    ('rocanon', 'Ninguno, Sofía.'),
    ('rocanon', 'Mi deseo más grande se acaba de cumplir.'),
    ('sofia', '¡La hicimos entre todos! Y vos ayudaste un montón.'),
  ];

  static const hFiestaTitulo = 'La fiesta';
  static const hFiesta = [
    ('narracion', 'Después, todos jugaron, se rieron y cantaron.'),
    (
      'narracion',
      'Corrieron para acá y para allá, saltaron y comieron torta, caramelos y más torta.',
    ),
    ('dragones', '¿Queda otra porción? Es para un amigo. El amigo soy yo.'),
    (
      'narracion',
      'Las Hormiguitas bailaron tres vueltas y un saltito. Y otras tres. Y otras tres.',
    ),
    (
      'narracion',
      'Al final, todos terminaron agotados, con la panza llena y una sonrisa enorme.',
    ),
  ];

  static const hRegresoTitulo = 'Más feliz que nunca';
  static const hRegreso = [
    (
      'narracion',
      'Muy tarde, cuando ya nadie podía ni bostezar, el Rocanón se despidió.',
    ),
    ('rocanon', 'Gracias a todos. Y gracias a vos, que te concentraste tanto.'),
    ('narracion', 'Voló hasta la copa del Árbol Mágico, más feliz que nunca.'),
    ('sofia', 'Feliz cumpleaños, Rocanón.'),
    ('narracion', 'Y listo.'),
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
