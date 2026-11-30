"""Saca el fondo de cuadritos pintado (falsa transparencia) siguiendo la grilla,
y guarda el dibujo listo para la app.

    python3 -I tool/limpiar_damero.py arte/personajes/animales.jpeg [más…]

- arte/objetos/<id>.jpeg     -> assets/objetos/<id>.webp     (256×256)
- arte/personajes/<id>.jpeg  -> assets/personajes/<id>.webp  (512×512)

Para los dibujos que Gemini devuelve con el damero gris y blanco pintado.
Se mide la grilla (tamaño del cuadro, con decimales, y dónde empieza) y sus
dos grises. Solo es fondo lo que coincide con el gris que *tocaría* en ese
lugar y está conectado al borde. Así quedan las partes del dibujo que son
grises lisas (tachos de metal) o blancas (barbas, alas, pelo claro): no
siguen la grilla. La transparencia sale directo de esa máscara, sin pasar
por blanco. Revisar a ojo.

Para dibujos con fondo blanco liso, usar tool/convert_art.py.
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
TAMANO = {'objetos': 256, 'personajes': 512}
# El premio final se ve grande: va a más tamaño que los otros objetos.
TAMANO_PROPIO = {'torta_final': 512}
TOL = 8  # Margen por debajo del gris oscuro del damero.
SAT = 12  # Los cuadritos no tienen color.
PADDING = 0.04


def mascara_fondo(rgb: np.ndarray) -> np.ndarray:
    """Relleno desde el borde sobre los grises del damero (sin color, entre el
    gris oscuro y el blanco). El relleno frena en el contorno del dibujo: lo
    blanco que está adentro (barbas, alas, pelo) no se toca."""
    g = rgb.mean(axis=2)
    oscuro = np.percentile(g[:8, :], 10)
    sat = rgb.max(axis=2) - rgb.min(axis=2)
    gris = (g >= oscuro - TOL) & (sat < SAT)
    lab, _ = ndimage.label(gris)
    borde = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    fondo = np.isin(lab, borde[borde != 0])
    # Puntitos sueltos de fondo (o de dibujo) de pocos píxeles.
    # (border_value=1: afuera de la imagen también es fondo; si no, queda
    # una línea en el borde.)
    fondo = ndimage.binary_opening(fondo, iterations=1, border_value=1)
    return ndimage.binary_closing(fondo, iterations=2, border_value=1)


def cuadrado(img: Image.Image, lado: int) -> Image.Image:
    alpha = np.asarray(img)[..., 3]
    ys, xs = np.nonzero(alpha > 12)
    caja = img.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    side = int(max(caja.size) * (1 + 2 * PADDING))
    sq = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    sq.paste(caja, ((side - caja.width) // 2, (side - caja.height) // 2))
    return sq.resize((lado, lado), Image.LANCZOS)


def limpiar(src: Path) -> Path:
    rgb = np.asarray(Image.open(src).convert('RGB')).astype(float)
    fondo = mascara_fondo(rgb)
    alpha = ndimage.gaussian_filter((~fondo).astype(float), 1.0)
    rgba = np.dstack([rgb, alpha * 255]).astype(np.uint8)
    carpeta = src.parent.name
    dst = ROOT / 'assets' / carpeta / f'{src.stem}.webp'
    img = cuadrado(Image.fromarray(rgba, 'RGBA'), TAMANO_PROPIO.get(src.stem, TAMANO[carpeta]))
    with tempfile.NamedTemporaryFile(suffix='.png') as tmp:
        img.save(tmp.name)
        subprocess.run(
            ['cwebp', '-quiet', '-q', '82', '-alpha_q', '90', tmp.name, '-o', str(dst)],
            check=True,
        )
    print(f'{dst.relative_to(ROOT)}  fondo {fondo.mean():.0%}  {dst.stat().st_size // 1024} KB')
    return dst


if __name__ == '__main__':
    for p in sys.argv[1:]:
        limpiar(Path(p).resolve())
