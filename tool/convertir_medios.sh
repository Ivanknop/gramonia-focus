#!/usr/bin/env bash
# Copia fondos y música de arte/ (fuera de git) a assets/, livianos.
# Los fondos van enteros: convert_art.py no sirve, porque les saca el blanco.
# Necesita cwebp, gif2webp y ffmpeg.
#
#   bash tool/convertir_medios.sh
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/fondos assets/musica
for f in arte/fondos/*.jp*g; do
  id=$(basename "${f%.*}")
  cwebp -quiet -q 76 -m 6 -resize 1080 0 "$f" -o "assets/fondos/$id.webp"
done
# Fondos animados (la portada): WebP animado.
for f in arte/fondos/*.gif; do
  id=$(basename "${f%.*}")
  gif2webp -quiet -lossy -q 72 -m 6 "$f" -o "assets/fondos/$id.webp"
done
# Música: OGG de unos 96 kbps (como en canon/estilo/visual.md).
for f in arte/musica/*.mp3; do
  id=$(basename "${f%.*}" | tr '[:upper:]' '[:lower:]')
  ffmpeg -loglevel error -y -i "$f" -map 0:a -map_metadata -1 -c:a libvorbis -b:a 96k "assets/musica/$id.ogg"
done
ls -la assets/fondos assets/musica
