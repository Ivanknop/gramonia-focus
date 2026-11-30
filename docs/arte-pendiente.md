# Dibujos de la aventura de la torta

Mientras un dibujo no esté, la app muestra un ícono en su lugar (no se rompe nada).

## Lo que falta

| Archivo | Prompt |
| --- | --- |
| `objetos/torta_gigante.webp` | La torta gigante terminada: muchos pisos, decorada con caracolas de colores y flores, llena de velitas encendidas. Es el premio final del festejo. |
| `personajes/caperucita_triste.webp` | Magalí triste, con los ojos llorosos y los hombros caídos, mismo estilo que la imagen adjunta, fondo blanco liso, sin texto. Va en la pregunta "¿Ya te vas?". Adjuntar `magali.webp`, para que sea la misma nena. (El pedido original decía "capa caída", pero Magalí no lleva capa.) |

**Provisorios** (sacados de gramonia-steps; cambiarlos si querés uno propio):

- `objetos/flores.webp` = `ramo_flores_amarillas.webp`, el ramo de flores amarillas.
- `objetos/rellenos.webp` = `mermelada.webp`, el frasco de mermelada (sirve como frasco de relleno).

## Cómo pedirlos

1. Abrí en Gemini uno de los dibujos que ya hay (por ejemplo `assets/objetos/huevos.webp` o `assets/personajes/rocanon.webp`) y adjuntalo, para que copie el estilo.
2. Pegá el **prompt base** y después el del dibujo.
3. Guardá el original en `arte/objetos/<id>.jpeg` o `arte/personajes/<id>.jpeg` (el nombre es el `id` de la tabla).

**Prompt base:**

> Ilustración para un juego infantil, mismo estilo que la imagen adjunta: pintura digital suave, colores cálidos, contorno delicado, brillitos alrededor y un resplandor suave detrás. Un solo objeto centrado, fondo blanco liso, sin texto.

Mejor **fondo blanco liso** que "fondo transparente": Gemini no hace transparencia de verdad y pinta un damero gris y blanco, más difícil de sacar. Y mejor brillitos de color (dorados) que blancos.

## Cómo convertirlos

- **Cualquier fondo (blanco liso o damero pintado):**
  `python3 -I tool/limpiar_damero.py arte/personajes/<id>.jpeg`
  Rellena el fondo desde el borde y frena en el contorno: no les saca a los personajes lo blanco de adentro (barbas, alas, pelo).
- **Fondo blanco liso y nada blanco pegado al borde del dibujo:** también sirve `python3 -I tool/convert_art.py <id>` (el de gramonia-steps).
- Los dos dejan el `.webp` en `assets/objetos/` (256 × 256) o `assets/personajes/` (512 × 512). Revisalo a ojo sobre un fondo oscuro.
- Si es un personaje del canon, copialo también a `canon/assets/personajes/`.

## Ya están

- **Objetos:** huevos, semillas, néctar, caracolas, leche, chocolate, pisos de la torta, velas.
- **Magalí** (la protagonista): `magali.webp`.
- **Personajes del canon:** Caperucitas, Hada Madrina, Rocanón, dragones, hormigas.
- **Personajes nuevos** (también sumados a `canon/assets/personajes/`): Vaca y Toro, Mono, Hadas, SirenaHadas, Animales, Lobo del Desierto, Lobos del Río y de la Laguna, Anita, Ancianos.
- **Ícono de la app** (`assets/icon/icon.png`, 1024 × 1024): armado con `rocanon.webp` y la torta de pisos (`arte/objetos/pisos_torta.jpeg`) sobre el celeste `#60AFE1`. Para regenerarlo: `dart run flutter_launcher_icons`. Si después hay un dibujo propio del Rocanón con la torta, reemplazar ese archivo.
- **Ícono de las notificaciones** (`android/app/src/main/res/drawable-*/ic_notificacion.png`): la silueta blanca del Rocanón.
- Originales en `arte/` (no va a git). De los Ancianos se usó la segunda versión (fondo blanco); la primera quedó como `arte/personajes/ancianos_damero.jpeg`.
