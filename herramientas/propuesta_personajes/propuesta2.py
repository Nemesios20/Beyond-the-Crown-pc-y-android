# Propuesta 2 de diseño para los personajes humanos (solo para ver, no va al juego).
# Tres estilos distintos, dibujados con código, para comparar con los de ahora:
#   A · Aventurero: proporción de héroe (cabeza = 1/3), contorno del color de la ropa, sombras.
#   B · Clásico de consola: sin contorno negro, ojos grandes con brillo, colores planos.
#   C · Estilizado: más alto y delgado, contorno fino oscuro, capa o bufanda al viento.
# Todos miran a la derecha (vista de 3/4), como en la pelea.
from PIL import Image, ImageDraw, ImageFont
import sys


def hexc(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def mezcla(c, o, t):
    return tuple(int(c[i] + (o[i] - c[i]) * t) for i in range(3)) + (255,)


def oscuro(c, t=0.35):
    return mezcla(c, (20, 12, 30), t)


def claro(c, t=0.35):
    return mezcla(c, (255, 250, 235), t)


class Lienzo:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = {}

    def p(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[(x, y)] = c

    def r(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.p(x, y, c)

    def contorno(self, color_fijo=None, fuerza=0.65):
        nuevo = {}
        for (x, y), c in self.px.items():
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (x + dx, y + dy)
                if q not in self.px and 0 <= q[0] < self.w and 0 <= q[1] < self.h:
                    nuevo[q] = color_fijo if color_fijo else oscuro(c, fuerza)
        self.px.update(nuevo)

    def imagen(self):
        im = Image.new('RGBA', (self.w, self.h), (0, 0, 0, 0))
        for (x, y), c in self.px.items():
            im.putpixel((x, y), c)
        return im


# ---------------------------------------------------------------
# Personajes: pelo, piel, ropa (color de escuela), detalle y varita
# ---------------------------------------------------------------
GENTE = [
    {"nombre": "Tú (chico)", "chica": False, "pelo": "#5a3a28", "piel": "#e8b890", "ropa": "#3a70d0", "det": "#a8d0ff", "vara": "#c8f0ff", "peinado": "punta", "extra": "bufanda"},
    {"nombre": "Tú (chica)", "chica": True, "pelo": "#d0483a", "piel": "#f0d0b0", "ropa": "#d03a3a", "det": "#ffb070", "vara": "#ff9040", "peinado": "coleta", "extra": "capa"},
    {"nombre": "Tu amigo", "chica": False, "pelo": "#e8c858", "piel": "#9a6444", "ropa": "#e0a820", "det": "#fff0a0", "vara": "#fff060", "peinado": "corto", "extra": ""},
    {"nombre": "Tu rival", "chica": False, "pelo": "#2a2240", "piel": "#c89070", "ropa": "#b02838", "det": "#ff7080", "vara": "#ff6040", "peinado": "peinado_atras", "extra": "capa"},
]

OJO = hexc("#1a1024")
BLANCO = hexc("#fff8f0")
BOCA = hexc("#8a4038")
BOTA = hexc("#4a3028")
PANTALON = hexc("#2a2a44")
MADERA = hexc("#8a5a30")


def _pelo(L, g, x0, y0, ancho, alto, estilo, detras):
    """Pelo sobre una cabeza en (x0,y0) de ancho x alto, mirando a la derecha."""
    P = hexc(g["pelo"])
    Pl, Po = claro(P, 0.3), oscuro(P, 0.3)
    x1 = x0 + ancho - 1
    pe = g["peinado"]
    if detras:
        if pe == "coleta":
            # coleta larga que cae por detrás
            for k in range(alto + 6):
                xx = x0 - 2 - (1 if k > 4 else 0) - (1 if k > 9 else 0)
                L.r(xx, y0 + 2 + k, xx + 2, y0 + 2 + k, P if k % 4 else Po)
            L.r(x0 - 1, y0 + 1, x0 + 1, y0 + 3, hexc(g["det"]))
        if g["chica"]:
            L.r(x0, y0 + 2, x0 + 2, y0 + alto + 1, Po)
        return
    # casquete
    L.r(x0, y0, x1, y0 + 3, P)
    L.r(x0 + 1, y0 - 1, x1 - 1, y0 - 1, P)
    L.r(x0 + 2, y0 - 1, x1 - 3, y0 - 1, Pl)
    L.r(x0, y0 + 4, x0 + 2, y0 + alto - 3, P)  # nuca
    L.r(x0, y0 + 4, x0, y0 + alto - 3, Po)
    # flequillo sobre la frente (lado derecho)
    for k in range(ancho - 4):
        largo = 1 + (k % 3 == 1)
        L.r(x0 + 3 + k, y0 + 4, x0 + 3 + k, y0 + 3 + largo, P)
    if pe == "punta":
        for k, (dx, dy) in enumerate([(1, -3), (4, -4), (7, -3), (10, -2), (-1, 0)]):
            L.r(x0 + dx, y0 + dy, x0 + dx + 1, y0, Pl if k % 2 else P)
        L.p(x1 + 1, y0 + 3, P)
    elif pe == "corto":
        L.r(x0, y0 - 1, x1, y0, P)
        L.p(x1, y0 + 4, Po)
    elif pe == "peinado_atras":
        # todo hacia atrás, con un mechón que cae
        L.r(x0 - 2, y0, x0, y0 + 5, P)
        L.r(x0 - 3, y0 + 2, x0 - 1, y0 + 4, Po)
        for k in range(ancho - 4):
            L.p(x0 + 3 + k, y0 + 5, (0, 0, 0, 0))
        L.px.pop((x1 - 2, y0 + 5), None)
        L.r(x1 - 3, y0 + 4, x1 - 3, y0 + 7, P)
    elif pe == "coleta":
        L.r(x1 - 1, y0 + 4, x1, y0 + 8, P)  # mechón delante de la oreja
    # quitar los "huecos" transparentes que puse arriba
    for q in [q for q, c in L.px.items() if c[3] == 0]:
        del L.px[q]


def _cara(L, g, x0, y0, ancho, alto, estilo):
    S = hexc(g["piel"])
    So = oscuro(S, 0.25)
    x1 = x0 + ancho - 1
    L.r(x0 + 1, y0 + 1, x1, y0 + alto - 2, S)
    L.r(x0 + 2, y0 + alto - 1, x1 - 1, y0 + alto - 1, S)
    L.r(x0 + 1, y0 + alto - 3, x0 + 3, y0 + alto - 1, So)  # sombra de la mandíbula
    L.p(x1 + 1, y0 + alto // 2 + 1, S)  # nariz
    ye = y0 + alto // 2 - 1
    if estilo == "B":
        # ojos grandes con brillo
        for ex in (x1 - 6, x1 - 2):
            L.r(ex, ye - 1, ex + 1, ye + 1, OJO)
            L.p(ex + 1, ye - 1, BLANCO)
        if g["chica"]:
            L.p(x1 - 7, ye - 2, OJO)
            L.p(x1 - 3, ye - 2, OJO)
        L.r(x1 - 7, ye + 2, x1 - 6, ye + 2, mezcla(S, hexc("#ff7080"), 0.5))
        L.p(x1 - 1, ye + 3, BOCA)
    else:
        for ex in (x1 - 5, x1 - 2):
            L.r(ex, ye, ex, ye + 1, OJO)
        if estilo == "A":
            L.p(x1 - 5, ye - 1, oscuro(hexc(g["pelo"]), 0.2))
            L.p(x1 - 2, ye - 1, oscuro(hexc(g["pelo"]), 0.2))
        if g["chica"]:
            L.p(x1 - 6, ye, OJO)
            L.p(x1 - 3, ye, OJO)
        L.r(x1 - 2, ye + 3, x1 - 1, ye + 3, BOCA)


def personaje(g, estilo):
    """Devuelve una imagen RGBA del personaje en el estilo A, B o C."""
    C = hexc(g["ropa"])
    Co, Cl = oscuro(C, 0.32), claro(C, 0.25)
    D = hexc(g["det"])
    S = hexc(g["piel"])
    if estilo == "A":
        W, H = 30, 44
        cab = (10, 4, 13, 12)        # x, y, ancho, alto de la cabeza
        torso = (11, 16, 21, 29)     # x0, y0, x1, y1
        pierna_y1 = 39
    elif estilo == "B":
        W, H = 30, 40
        cab = (8, 3, 16, 14)
        torso = (11, 17, 21, 28)
        pierna_y1 = 35
    else:
        W, H = 30, 50
        cab = (11, 4, 11, 11)
        torso = (12, 15, 20, 31)
        pierna_y1 = 45
    L = Lienzo(W, H)
    cx, cy, ca, ch = cab
    tx0, ty0, tx1, ty1 = torso
    # capa por detrás
    if g["extra"] == "capa":
        Cc = oscuro(C, 0.45)
        for y in range(ty0, ty1 + 6):
            sale = (y - ty0) // 3
            L.r(tx0 - 1 - sale, y, tx0 + 3, y, Cc)
        if estilo == "C":
            for y in range(ty0 + 2, ty1 + 10):
                L.p(tx0 - 3 - (y - ty0) // 2, y, Cc)
    _pelo(L, g, cx, cy, ca, ch, estilo, detras=True)
    # piernas y botas
    largo_paso = 1
    for k, xx in enumerate((tx0 + 1, tx1 - 4)):
        col = PANTALON if not (g["chica"] and estilo != "C") else oscuro(S, 0.1)
        L.r(xx + (k * largo_paso), ty1 + 1, xx + 2 + (k * largo_paso), pierna_y1 - 3, col)
        L.r(xx + (k * largo_paso), pierna_y1 - 3, xx + 3 + (k * largo_paso), pierna_y1, BOTA)
        L.r(xx + (k * largo_paso), pierna_y1 - 3, xx + 3 + (k * largo_paso), pierna_y1 - 3, claro(BOTA, 0.25))
    # brazo de atrás
    L.r(tx0 - 1, ty0 + 2, tx0 + 1, ty0 + 9, Co)
    L.r(tx0 - 1, ty0 + 10, tx0 + 1, ty0 + 11, oscuro(S, 0.15))
    # torso: túnica con sombra a la izquierda y luz a la derecha
    L.r(tx0, ty0, tx1, ty1, C)
    L.r(tx0, ty0, tx0 + 2, ty1, Co)
    L.r(tx1 - 1, ty0 + 1, tx1, ty1 - 3, Cl)
    # falda o faldón de la túnica
    if g["chica"]:
        L.r(tx0 - 1, ty1 - 3, tx1 + 1, ty1 + 2, C)
        L.r(tx0 - 1, ty1 - 3, tx0 + 1, ty1 + 2, Co)
        L.r(tx0 - 1, ty1 + 2, tx1 + 1, ty1 + 2, D)
    # cinturón y cuello
    L.r(tx0, ty0 + 8, tx1, ty0 + 8, oscuro(D, 0.4))
    L.r(tx1 - 4, ty0 + 8, tx1 - 3, ty0 + 8, D)
    L.r(tx0 + 3, ty0, tx1 - 2, ty0, D)
    # emblema de la escuela
    L.r(tx0 + 5, ty0 + 3, tx0 + 6, ty0 + 4, D)
    # bufanda
    if g["extra"] == "bufanda":
        B = hexc("#e8e0d0")
        L.r(tx0, ty0 - 1, tx1, ty0 + 1, B)
        for k in range(6):
            L.r(tx0 - 2 - k, ty0 + k // 2, tx0 - k, ty0 + 1 + k // 2, B if k % 2 else oscuro(B, 0.15))
    # cabeza
    _cara(L, g, cx, cy, ca, ch, estilo)
    _pelo(L, g, cx, cy, ca, ch, estilo, detras=False)
    # brazo de delante con la varita, hacia delante
    L.r(tx1 - 2, ty0 + 2, tx1, ty0 + 7, C)
    L.r(tx1 + 1, ty0 + 6, tx1 + 3, ty0 + 8, C)
    L.r(tx1 + 4, ty0 + 6, tx1 + 5, ty0 + 8, S)
    V = hexc(g["vara"])
    for k in range(7):
        L.p(tx1 + 6 + k // 2, ty0 + 7 - k, MADERA)
    L.p(tx1 + 9, ty0, V)
    L.p(tx1 + 10, ty0 - 1, claro(V, 0.5))
    L.p(tx1 + 9, ty0 - 2, V)
    L.p(tx1 + 11, ty0 + 1, V)
    # contorno según el estilo
    if estilo == "A":
        L.contorno(fuerza=0.62)
    elif estilo == "C":
        L.contorno(color_fijo=hexc("#120c1a"))
    return L.imagen()


FUENTE = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
FUENTE_G = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18)
FUENTE_P = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 13)

ESTILOS = [
    ("A", "A · Aventurero", "Cuerpo de héroe, sombras y contorno del color de la ropa (como el villano)."),
    ("B", "B · Clásico de consola", "Sin contorno negro, cabeza grande, ojos grandes con brillo."),
    ("C", "C · Estilizado", "Más alto y delgado, contorno fino y oscuro, capa larga."),
]


def main(salida, antes=None, salida_pequena=None):
    esc = 4
    celda = 34 * esc
    alto_fila = 52 * esc + 70
    cols = len(GENTE)
    filas = len(ESTILOS) + (1 if antes else 0)
    lienzo = Image.new('RGBA', (cols * celda + 40, filas * alto_fila + 20), (20, 16, 30, 255))
    d = ImageDraw.Draw(lienzo)
    fondo = (34, 52, 40, 255)
    fila = 0
    if antes:
        a = Image.open(antes).convert('RGBA')
        d.text((16, 10), "AHORA (en el juego)", fill=(200, 190, 230, 255), font=FUENTE_G)
        lienzo.alpha_composite(a.crop((0, 0, min(a.width, lienzo.width), min(a.height, alto_fila - 40))), (0, 40))
        fila = 1
    for (clave, titulo, nota) in ESTILOS:
        y = fila * alto_fila + 10
        d.text((16, y), titulo, fill=(255, 220, 120, 255), font=FUENTE_G)
        d.text((16, y + 24), nota, fill=(210, 200, 235, 255), font=FUENTE_P)
        for k, g in enumerate(GENTE):
            x = 20 + k * celda
            d.rectangle([x, y + 46, x + celda - 10, y + 46 + 52 * esc + 8], fill=fondo)
            sp = personaje(g, clave)
            big = sp.resize((sp.width * esc, sp.height * esc), Image.NEAREST)
            lienzo.alpha_composite(big, (x + (celda - 10 - big.width) // 2, y + 46 + 52 * esc + 4 - big.height))
            d.text((x + 6, y + 50), g["nombre"], fill=(255, 238, 200, 255), font=FUENTE_P)
        fila += 1
    lienzo.save(salida)
    if salida_pequena:
        # a tamaño real del juego (x2), sobre el fondo del bosque, para ver si se leen de lejos
        esc2 = 2
        im = Image.new('RGBA', (640, 3 * 120 + 30), (24, 40, 34, 255))
        dd = ImageDraw.Draw(im)
        for j, (clave, titulo, _n) in enumerate(ESTILOS):
            y = 10 + j * 120
            dd.rectangle([0, y + 98, 640, y + 118], fill=(52, 70, 44, 255))
            dd.text((8, y), titulo + "  (tamaño de la pelea)", fill=(255, 230, 150, 255), font=FUENTE_P)
            for k, g in enumerate(GENTE):
                sp = personaje(g, clave)
                sp = sp.resize((sp.width * esc2, sp.height * esc2), Image.NEAREST)
                im.alpha_composite(sp, (40 + k * 140, y + 108 - sp.height))
        im.save(salida_pequena)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] != '-' else None, sys.argv[3] if len(sys.argv) > 3 else None)
