@canon/CLAUDE.md

# gramonia-focus

Te concentrás (modo normal: solo temporizador; modo profundo: además descansan las apps que elijas) y cada sesión le da a Sofía cosas para las aventuras de Gramonia. Pasa en la **Línea del cumpleaños** (confirmada por Iván, 2026-11-29): la primera aventura es la torta del Rocanón, de "El cumpleaños más esperado".

Es una app hecha por Iván: explicá los pasos en español simple.

## Stack y entorno

- Flutter (Dart) + Android SDK de línea de comandos + JDK 17, dentro del devcontainer de `.devcontainer/`. Sin Android Studio.
- Solo Android. Sin servidor: todo se guarda en el celular.
- El canon de Gramonia está en `canon/` (submódulo). Sus skills se enlazan en `.claude/skills/` con `bash canon/tool/enlazar-skills.sh` (el devcontainer lo hace solo).

## Reglas

- Todos los textos visibles en `lib/data/textos.dart`. Cifras e `id` en un archivo de datos en `lib/data/`.
- La lógica del juego en Dart puro, sin Flutter, con tests unitarios.
- Antes de terminar una tarea: `flutter analyze` y `flutter test` sin errores.
- Ninguna actualización puede perder el progreso guardado: `GameSave.version` y migración con test.
- Nunca subir al repo la keystore ni `key.properties`.

## Reglas propias de este juego

- **Arquitectura:** `lib/logica/` (Dart puro, con tests): `sesion.dart` (temporizador), `aventura.dart` + `motor_aventuras.dart` (aventuras y recompensas), `inventario.dart`, `bloqueo.dart`, `estadisticas.dart`, `game_save.dart`. `lib/servicios/`: guardado, canal con Android y plan de bloqueo. `lib/ui/`: pantallas. Android: `android/app/src/main/kotlin/.../` (`VigiaService`, `Bloqueo`, `Plan`, `Avisos`).
- **El temporizador guarda horas, no cuenta segundos.** La sesión es una lista de tramos (foco, pausa, descanso) con hora de inicio y fin; el estado se calcula con la hora actual. Cada acción corta el plan y arma lo que falta.
- **Android decide solo si bloquear**, con el plan que le manda Dart (`plan_nativo.dart`). Así funciona con Gramonia cerrada. Al cambiar la sesión, siempre se manda el plan nuevo.
- **Bloqueo sin Accesibilidad** (Play Protect impedía instalar; decidido por Iván, 2026-11-29): `VigiaService` ve con Acceso de uso qué app está al frente; si descansa, pone Gramonia adelante (Mostrar sobre otras apps) y pregunta seguir, pausar o suspender. No volver a declarar Accesibilidad, SMS ni lectura de notificaciones. Nunca se bloquean Gramonia, el inicio, el teléfono, Ajustes ni el teclado.
- **Pausa: máximo 10 % del tiempo pedido** (decidido por Iván).
- **Recompensa proporcional** (decidido por Iván): se juntan las cantidades del cuento; cada bloque de 5 minutos da entre el 5 y el 10 % de lo que pide la misión (`Mision.porBloque`). La aventura de la torta: 650 minutos. Ver la tabla en `lib/data/aventura_torta.dart`. Si no se reanuda, sigue sola al agotarse.
- **Recompensas por registro:** el inventario es la lista de recompensas, cada una con el id de su sesión; una sesión nunca da dos veces. Lo que sobra de una misión va a la siguiente.
- **Aventura nueva = archivo de datos nuevo** en `lib/data/` + sumarla a `aventuras.dart`. Ids únicos y que nunca cambian (quedan en la partida). `test/data/aventuras_test.dart` revisa los datos.
- **Nada punitivo:** sin retos ni mensajes que culpen. En normal, terminar antes cuenta lo hecho. En profundo, suspender pierde el premio de esa sesión (decidido por Iván, 2026-11-29), avisando antes; el tiempo y lo anterior quedan (`Sesion.sinPremio`).
- Protagonista: Sofía.

## Comandos útiles

- Conectar el celular por WiFi: `adb pair IP:PUERTO` y `adb connect IP:PUERTO`; verificar con `adb devices`.
- Correr en el celular: `flutter run`
- Traer lo nuevo del canon: `git submodule update --remote canon`
- APK de release: `flutter build apk --release --split-per-abi` (al release se sube `app-arm64-v8a-release.apk`). **Siempre con `--split-per-abi`, desde la primera versión:** le suma 2000 al código de versión del APK de arm64. Si una versión sale con la opción y la siguiente sin ella, el código baja y Android no deja actualizar ("paquete no válido"). Pasó en gramonia-steps 1.2.1.
