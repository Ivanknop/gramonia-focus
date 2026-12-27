@canon/CLAUDE.md

# gramonia-focus

Te concentrás, descansan las apps que elijas, y cada sesión le da a Magalí cosas para las aventuras de Gramonia. Pasa en la **Línea de los cuentos**, el presente de Gramonia (decidido por Iván, 2026-12-13): la primera aventura es la torta del Rocanón, de "El cumpleaños más esperado".

Es una app hecha por Iván: explicá los pasos en español simple.

## Stack y entorno

- Flutter (Dart) + Android SDK de línea de comandos + JDK 17, dentro del devcontainer de `.devcontainer/`. Sin Android Studio.
- Solo Android. Sin servidor: todo se guarda en el celular.
- El canon de Gramonia está en `canon/` (submódulo). Sus skills se enlazan en `.claude/skills/` con `bash canon/tool/enlazar-skills.sh` (el devcontainer lo hace solo).

## Reglas

- Las reglas comunes (textos en `lib/data/textos.dart`, partidas que no se pierden, keystore, `flutter analyze` y `flutter test` antes de terminar) están en el canon: `canon/juegos.md`, "Stack común".
- La lógica del juego en Dart puro, sin Flutter, con tests unitarios. De `gramonia_core`, la lógica importa solo `package:gramonia_core/logica.dart` (reloj y género).
- **Personajes y tipografías salen del canon** (`canon/assets/personajes/`, `canon/assets/fuentes/`), sin copias en `assets/`. Cada dibujo se declara uno por uno en el pubspec, para que el APK lleve solo los que se usan (`test/data/dibujos_canon_test.dart`). Un personaje nuevo se suma primero al canon.
- Lo común viene de `gramonia_core` (`canon/packages/gramonia_core`): género, tema, `OutlinedText` y créditos. `lib/ui/tema.dart` tiene solo lo propio de Focus (`azulNoche`, `Pastel`, `temaFocus`). Créditos: los del canon, con Lucía Girotti como coautora (decidido por Iván, 2026-12-13).

## Reglas propias de este juego

- **Arquitectura:** `lib/logica/` (Dart puro, con tests): `sesion.dart` (temporizador), `aventura.dart` + `motor_aventuras.dart` (aventuras y recompensas), `inventario.dart`, `bloqueo.dart`, `estadisticas.dart`, `game_save.dart`. `lib/servicios/`: guardado, canal con Android y plan de bloqueo. `lib/ui/`: pantallas. Android: `android/app/src/main/kotlin/.../` (`VigiaService`, `Bloqueo`, `Plan`, `Avisos`).
- **El temporizador guarda horas, no cuenta segundos.** La sesión es una lista de tramos (foco, pausa, descanso) con hora de inicio y fin; el estado se calcula con la hora actual. Cada acción corta el plan y arma lo que falta.
- **Android decide solo si bloquear**, con el plan que le manda Dart (`plan_nativo.dart`). Así funciona con Gramonia cerrada. Al cambiar la sesión, siempre se manda el plan nuevo.
- **Bloqueo sin Accesibilidad** (Play Protect impedía instalar; decidido por Iván, 2026-11-29): `VigiaService` ve con Acceso de uso qué app está al frente; si descansa, la cubre en el momento con una ventana propia (`Tapa.kt`) y pone Gramonia adelante (las dos cosas, con Mostrar sobre otras apps). Gramonia pregunta a pantalla completa, con Magalí triste (`pausa_pantalla.dart`), si de verdad se quiere pausar; hasta elegir pausar, las apps siguen descansando y el reloj sigue. La tapa tiene que estar aunque Android no deje abrir Gramonia desde atrás, y nunca sobre una app que no descansa. No volver a declarar Accesibilidad, SMS ni lectura de notificaciones. Nunca se bloquean Gramonia, el inicio, el teléfono, Ajustes ni el teclado.
- **Pausa: máximo 10 % del tiempo pedido** (decidido por Iván).
- **Recompensa proporcional** (decidido por Iván): se juntan las cantidades del cuento; cada bloque de 5 minutos da al azar entre el 5 y el 11 % de lo que pide la misión (`ReglaRecompensa`; era del 3 al 8 %, bajado un tercio por Iván, 2026-12-26). El azar sale del id de la sesión: recalcular da lo mismo. La aventura de la torta: unos 650 minutos. Ver la tabla en `lib/data/aventura_torta.dart`. Si no se reanuda, sigue sola al agotarse.
- **Misiones en orden** (decidido por Iván, 2026-12-26): no se eligen. Cada una se abre al completar la anterior (`requiere` en los datos), en el orden del cuento.
- **Recompensas por registro:** el inventario es la lista de recompensas, cada una con el id de su sesión; una sesión nunca da dos veces. Lo que sobra de una misión va a la siguiente.
- **Aventura nueva = archivo de datos nuevo** en `lib/data/` + sumarla a `aventuras.dart`. Ids únicos y que nunca cambian (quedan en la partida). `test/data/aventuras_test.dart` revisa los datos.
- **Nada punitivo:** sin retos ni mensajes que culpen. Terminar antes pierde el premio de esa sesión (decidido por Iván, 2026-11-29), avisando antes con dos preguntas (el botón grande siempre es seguir); el tiempo y lo anterior quedan (`Sesion.sinPremio`).
- **Un solo modo** (decidido por Iván, 2026-11-30): toda sesión nueva bloquea. `ModoFocus.normal` queda solo para leer partidas de antes de la 0.2.0.
- **Pantalla de Focus simple** (decidido por Iván, 2026-12-26): solo qué se junta, el tiempo y empezar. Apps que descansan, descansos y permisos se cambian desde el Perfil. La primera vez (historial vacío) hay un tutorial: guía de permisos y un focus de prueba de 1 minuto (`minutosTutorial`).
- **Colores pastel de cuento** (decidido por Iván, 2026-12-26): arena, durazno y otros suaves (`Pastel` en `tema.dart`), con letra oscura (`Pastel.tinta`) Los títulos con contorno van rellenos de amarillo crema (`Pastel.crema`; decidido por Iván, 2026-12-27). Todo texto usa las tipografías del canon (también los botones).
- **Historias como libro de cuentos** (decidido por Iván, 2026-12-26 y 2026-12-27): cada parte se reparte en hojas que entran en la pantalla sin bajar (`paginar` y `LibroCuento`, en `historias_pantalla.dart`), parejas entre sí. Tocando aparece la línea siguiente; con la hoja llena, tocar la pasa, y también se pasa corriéndola desde la esquina (`hojas.dart`). El libro, el primer cuento y el festejo usan `LibroCuento`. La pestaña avisa con un número las partes nuevas sin leer. Como el orden es obligatorio, las partes cerradas no dicen cómo se abren ni están en el libro. Lo que se abre al completar las velas es un solo "Capítulo final" (id `torta_h_velas`; decidido por Iván, 2026-12-26).
- **Apps permitidas automáticas:** la regla está en `lib/logica/clasificacion.dart` y los paquetes conocidos en `lib/data/apps_conocidas.dart`. Lo que se cambia a mano (`PreferenciasBloqueo.aMano`) no se vuelve a pisar. Navegadores: bloqueados enteros (ni Accesibilidad ni VPN).
- **Portada:** la app abre siempre ahí, salvo que se vuelva desde un aviso. Primero el dibujo animado solo (1 segundo) y después aparecen despacio el título y los botones. La primera vez se pregunta nombre (opcional, queda en el celular), cómo hablarle y qué cuento empezar. Cada aventura es un solo cuento en partes (`Historia`), que se abren al avanzar. La primera parte se muestra sola una sola vez (`GameSave.primerCuentoVisto`).
- **Música** (`lib/servicios/musica.dart`): no pide el foco de audio, para no cortar la de otra app. Los fondos se convierten con `python3 -I canon/tool/convert_art.py <id>` (solo los que se nombran) y la música con `python3 -I canon/tool/make_loops.py` (temas en `tool/loops.json`, enteros). El tema de fondo es `arte/musica/musica.mp3` (decidido por Iván, 2026-12-26).
- **Aguas misteriosas** (`lib/data/aventura_aguas.dart`; decidido por Iván, 2026-12-27): se abre al completar la torta. En el presente, las SirenHadas le cuentan a Magalí la historia de hace muchos años de la Caperucita Morado Arándano. Misiones: el juego de las caracolas y las siete Islas Arcoíris, en orden roja, naranja, amarilla, verde, celeste, azul y morada; cada una con su caracola (`aguas_caracola_*`, nunca `caracolas`, que es de la torta). Al completar la Isla Morada se abre el misterio de la Isla Negra: Mututu solo se nombra, queda para otra aventura. Textos y cantidades (a confirmar).
- **Capítulos previos** (decidido por Iván, 2026-12-27): la Colección y la pestaña Historias muestran solo el capítulo actual (`Controlador.nivelActual`: el que se rehace, si no el que sigue; si están todos completos, el último). Los completos (libro, objetos y premio) quedan en Historias → "Ver capítulos previos" (`CapitulosPreviosPantalla`).
- **Rehacer un capítulo** (decidido por Iván, 2026-12-27): un capítulo completo se rehace entero, desde la primera misión, solo si no hay sesión ni otro capítulo a medias. Cada recompensa guarda su vuelta (`Otorgamiento.vuelta`, 0 la primera) y la partida, cuál se rehace (`GameSave.repeticion`). El juego mira `GameSave.enJuego` (`Inventario.vista`): de ese capítulo, solo lo de la vuelta; nada se borra y la Colección suma todo. Las historias leídas de cada vuelta se guardan como `id#vuelta`. Al completar la vuelta hay festejo y se sigue con el capítulo que tocaba.
- Protagonista: Magalí, una niña que va a la escuela; no es Caperucita (antes Sofía; decidido por Iván, 2026-11-30). Su dibujo: `canon/assets/personajes/magali.webp`.

## Comandos útiles

- Conectar el celular por WiFi: `adb pair IP:PUERTO` y `adb connect IP:PUERTO`; verificar con `adb devices`.
- Correr en el celular: `flutter run`
- Traer lo nuevo del canon: `git submodule update --remote canon`
- APK: `bash canon/tool/build_apk.sh debug` o `bash canon/tool/build_apk.sh release` (no `flutter build apk` a mano: por qué, en `canon/juegos.md`, "Stack común"). Quedan en `apk/`; al release se sube el de 64 bits. Ojo: las versiones anteriores se publicaron como `app-arm64-v8a-release.apk` (mismo código de versión, así que se actualizan igual).
