# Propuesta 3 de diseño (solo para ver, no va al juego).
# Personajes grandes y detallados, como en los beat 'em up de arcade:
# cuerpo de unos 120 píxeles de alto, sombras por volumen, luz desde arriba a la izquierda,
# contorno oscuro por fuera y líneas más oscuras donde una parte tapa a otra.
# Todos en guardia de pelea, mirando a la derecha.
from PIL import Image, ImageDraw, ImageFont
import math, sys

W, H = 110, 134


def hx(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mez(c, o, t):
    return tuple(int(c[i] + (o[i] - c[i]) * t) for i in range(3))


def osc(c, t=0.3):
    return mez(c, (24, 14, 40), t)


def cla(c, t=0.3):
    return mez(c, (255, 248, 230), t)


class Figura:
    def __init__(self):
        self.px = {}   # (x, y) -> [color, parte]
        self.n = 0

    def _mascara(self, dibujar):
        m = Image.new('L', (W, H), 0)
        dibujar(ImageDraw.Draw(m))
        return {(x, y) for y in range(H) for x in range(W) if m.getpixel((x, y))}

    def parte(self, dibujar, color, sombra=True):
        """Pinta una parte con volumen: brillo a la izquierda y sombra a la derecha de cada fila."""
        self.n += 1
        pts = self._mascara(dibujar)
        filas = {}
        for x, y in pts:
            filas.setdefault(y, []).append(x)
        ys = sorted(filas)
        for x, y in pts:
            xl, xr = min(filas[y]), max(filas[y])
            rel = 1.0 - (x - xl) / max(1, xr - xl)   # la luz viene de delante (derecha)
            c = color
            if sombra:
                if rel > 0.86 and xr - xl > 3:
                    c = osc(color, 0.48)
                elif rel > 0.6:
                    c = osc(color, 0.26)
                elif rel < 0.2 or (y == ys[0] and rel < 0.6):
                    c = cla(color, 0.28)
            self.px[(x, y)] = [c, self.n]
        return pts

    def capsula(self, a, b, r1, r2, color, sombra=True):
        def d(dr):
            ang = math.atan2(b[1] - a[1], b[0] - a[0]) + math.pi / 2
            ca, sa = math.cos(ang), math.sin(ang)
            dr.polygon([(a[0] + ca * r1, a[1] + sa * r1), (b[0] + ca * r2, b[1] + sa * r2),
                        (b[0] - ca * r2, b[1] - sa * r2), (a[0] - ca * r1, a[1] - sa * r1)], fill=255)
            dr.ellipse([a[0] - r1, a[1] - r1, a[0] + r1, a[1] + r1], fill=255)
            dr.ellipse([b[0] - r2, b[1] - r2, b[0] + r2, b[1] + r2], fill=255)
        return self.parte(d, color, sombra)

    def poli(self, puntos, color, sombra=True):
        return self.parte(lambda dr: dr.polygon(puntos, fill=255), color, sombra)

    def elipse(self, caja, color, sombra=True):
        return self.parte(lambda dr: dr.ellipse(caja, fill=255), color, sombra)

    def p(self, x, y, c):
        if (x, y) in self.px:
            self.px[(x, y)][0] = c
        else:
            self.n += 1
            self.px[(x, y)] = [c, self.n]

    def linea(self, a, b, c):
        n = max(abs(b[0] - a[0]), abs(b[1] - a[1]), 1)
        for k in range(n + 1):
            self.p(round(a[0] + (b[0] - a[0]) * k / n), round(a[1] + (b[1] - a[1]) * k / n), c)

    def imagen(self, borde=(26, 16, 36)):
        im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        for (x, y), (c, n) in self.px.items():
            col = c
            # línea interior: donde esta parte tapa a otra que está detrás
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                v = self.px.get((x + dx, y + dy))
                if v and v[1] < n - 0 and v[1] != n and abs(v[1] - n) < 999:
                    if v[1] < n and _distinto(v[0], c):
                        col = mez(c, borde, 0.55)
                        break
            im.putpixel((x, y), col + (255,))
        # contorno de fuera
        out = im.copy()
        for y in range(H):
            for x in range(W):
                if im.getpixel((x, y))[3] == 0:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        xx, yy = x + dx, y + dy
                        if 0 <= xx < W and 0 <= yy < H and im.getpixel((xx, yy))[3]:
                            out.putpixel((x, y), borde + (255,))
                            break
        return out


def _distinto(a, b):
    return sum(abs(a[i] - b[i]) for i in range(3)) > 60


def personaje(o):
    f = Figura()
    piel, pelo = hx(o['piel']), hx(o['pelo'])
    ropa, ribete = hx(o['ropa']), hx(o['ribete'])
    pant, bota = hx(o['pantalon']), hx(o['bota'])
    chica = o['chica']
    sh = 0 if not chica else 3          # hombros más estrechos
    # --- lo que está detrás: pelo largo, capa, pierna y brazo de atrás ---
    if o.get('abrigo'):
        f.poli([(41, 44), (30, 104), (24, 112), (40, 106), (48, 80)], osc(ropa, 0.15))
    if o['peinado'] == 'coleta':
        f.capsula((40, 20), (24, 44), 6, 3, osc(pelo, 0.1))
        f.capsula((24, 44), (18, 60), 3, 2, osc(pelo, 0.15))
    if o['peinado'] == 'largo':
        f.poli([(38, 14), (60, 14), (58, 50), (34, 52)], osc(pelo, 0.12))
    # pierna de atrás
    f.capsula((45, 76), (37, 98), 6, 5, osc(pant, 0.12))
    f.capsula((37, 98), (31, 117), 5, 4, osc(pant, 0.12))
    f.poli([(25, 114), (38, 114), (39, 125), (22, 125), (22, 120)], osc(bota, 0.12))
    # brazo de atrás (guardia, puño frente a la cara)
    f.capsula((44 + sh, 46), (38, 62), 5, 4, osc(ropa, 0.15))
    f.capsula((38, 62), (49, 54), 4, 4, osc(ropa, 0.15))
    f.elipse([46, 48, 56, 58], osc(hx(o['guante']), 0.1))
    # --- pierna de delante ---
    f.capsula((57, 76), (66, 97), 7, 5, pant)
    f.capsula((66, 97), (70, 117), 5, 4, pant)
    f.poli([(63, 113), (76, 113), (82, 120), (82, 125), (63, 125)], bota)
    f.linea((63, 117), (76, 117), osc(bota, 0.4))
    # --- cuerpo ---
    if chica:
        f.poli([(40, 41), (62, 41), (59, 60), (56, 70), (46, 70), (43, 60)], ropa)
        f.poli([(42, 70), (61, 70), (66, 86), (38, 86)], ropa)      # falda
        f.linea((38, 85), (66, 85), ribete)
    else:
        f.poli([(37, 41), (65, 41), (61, 62), (59, 74), (43, 74), (41, 62)], ropa)
    # cuello de la chaqueta y ribete
    f.poli([(45, 41), (52, 41), (51, 58), (48, 58)], osc(ropa, 0.35), sombra=False)
    f.linea((52, 41), (55, 66 if not chica else 60), ribete)
    f.linea((45, 41), (47, 50), ribete)
    # cinturón con hebilla
    yc = 72 if not chica else 69
    f.poli([(41, yc), (61, yc), (61, yc + 4), (41, yc + 4)], hx('#3a2a22'))
    f.poli([(53, yc), (57, yc), (57, yc + 4), (53, yc + 4)], hx('#e8c050'), sombra=False)
    # insignia de la escuela en el pecho
    f.elipse([56, 47, 61, 52], ribete)
    if o.get('bufanda'):
        f.poli([(42, 36), (60, 36), (61, 44), (41, 44)], hx(o['bufanda']))
        f.capsula((44, 42), (30, 52), 3, 2, hx(o['bufanda']))
    # --- cuello y cabeza ---
    f.poli([(47, 33), (55, 33), (55, 42), (47, 42)], osc(piel, 0.25), sombra=False)
    cab = [39, 9, 63, 37] if not chica else [40, 10, 62, 36]
    # cabeza y mandíbula en una sola pieza (vista de 3/4 hacia la derecha)
    f.parte(lambda dr: (dr.ellipse(cab, fill=255), dr.polygon([(56, 22), (64, 26), (62, 33), (54, 36)], fill=255)), piel)
    f.p(64, 25, osc(piel, 0.2)); f.p(65, 26, osc(piel, 0.35))
    # oreja
    f.elipse([43, 21, 47, 27], osc(piel, 0.2), sombra=False)
    f.p(45, 24, osc(piel, 0.45))
    # ojo: blanco, iris y brillo; ceja
    f.poli([(56, 21), (61, 21), (61, 24), (56, 24)], (245, 242, 235), sombra=False)
    f.poli([(58, 21), (60, 21), (60, 24), (58, 24)], hx(o['ojos']), sombra=False)
    f.p(59, 23, osc(hx(o['ojos']), 0.5))
    f.p(58, 21, (255, 255, 255))
    f.linea((56, 20), (61, 20), (40, 24, 34))
    f.linea((55, 19), (62, 18) if not chica else (61, 18), osc(pelo, 0.3))
    if chica:
        f.p(61, 20, (40, 24, 30)); f.p(62, 20, (40, 24, 30))   # pestañas
        f.linea((58, 30), (61, 30), hx('#c0505a'))             # labios
    else:
        f.linea((58, 31), (61, 30), osc(piel, 0.45))
    # mejilla en sombra
    f.p(55, 29, osc(piel, 0.15)); f.p(56, 30, osc(piel, 0.15))
    # pelo
    pe = o['peinado']
    if pe == 'punta':
        f.poli([(37, 20), (40, 7), (46, 3), (52, 1), (58, 4), (64, 9), (66, 17), (60, 13), (57, 17), (52, 12), (49, 18), (44, 16), (43, 27), (38, 26)], pelo)
        f.poli([(52, 1), (58, -2), (56, 5)], pelo)
    elif pe == 'coleta':
        f.poli([(38, 22), (40, 9), (48, 4), (57, 5), (63, 10), (64, 18), (58, 15), (52, 17), (46, 14), (44, 24), (40, 30)], pelo)
        f.elipse([36, 15, 44, 23], hx(o['ribete']))                     # lazo de la coleta
        f.poli([(61, 15), (64, 18), (64, 26), (61, 22)], pelo)          # mechón delante de la oreja
    elif pe == 'corto':
        f.poli([(38, 22), (39, 10), (46, 5), (56, 5), (63, 10), (64, 16), (55, 13), (47, 14), (44, 22)], pelo)
    elif pe == 'largo':
        f.poli([(38, 26), (39, 10), (47, 4), (57, 5), (64, 11), (65, 19), (60, 14), (54, 12), (49, 15), (45, 13), (44, 32), (40, 40)], pelo)
        f.linea((47, 8), (55, 6), cla(pelo, 0.45))
    # --- brazo de delante (golpe) ---
    f.capsula((61 - sh, 46), (72, 55), 6, 5, ropa)
    f.capsula((72, 55), (84, 48), 5, 4, ropa)
    f.linea((80, 46), (81, 52), ribete)       # puño de la manga
    gu = hx(o['guante'])
    f.elipse([82, 42, 93, 53], gu)
    f.linea((88, 43), (88, 52), osc(gu, 0.4))
    f.linea((85, 45), (85, 51), osc(gu, 0.3))
    if o.get('varita'):
        f.capsula((86, 40), (96, 26), 1.2, 1.2, hx('#6a4024'))
        f.elipse([94, 21, 100, 27], hx(o['varita']), sombra=False)
        f.p(96, 22, (255, 255, 255))
    return f.imagen()


PERSONAJES = [
    ("Protagonista (chico)", "Easton", dict(chica=False, piel='#e0a878', pelo='#4a2e22', ropa='#2f5fb8', ribete='#f0c848',
     pantalon='#2a2640', bota='#6a4028', guante='#e0d6c8', ojos='#3a6ad0', peinado='punta', varita='#7ab0ff')),
    ("Protagonista (chica)", "Saint Ars", dict(chica=True, piel='#c58a5c', pelo='#e8609e', ropa='#e8b020', ribete='#fff4d8',
     pantalon='#3a2a3a', bota='#7a3a2a', guante='#fff4d8', ojos='#2a9a6a', peinado='coleta', varita='#ffe070')),
    ("Amigo", "Walkis", dict(chica=False, piel='#f0c090', pelo='#e8c048', ropa='#c0303c', ribete='#f4e0c0',
     pantalon='#3a2a2a', bota='#4a3024', guante='#4a3024', ojos='#6a4020', peinado='corto', bufanda='#f0a020')),
    ("Rival", "Easton", dict(chica=False, piel='#d8b4a0', pelo='#d0d8e8', ropa='#2a3a78', ribete='#a8c0ff',
     pantalon='#1e1e30', bota='#2a2030', guante='#1e1e30', ojos='#a02848', peinado='largo', abrigo=True, varita='#a8c0ff')),
]


def fuente(t):
    for n in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        try:
            return ImageFont.truetype(n, t)
        except OSError:
            pass
    return ImageFont.load_default()


def main(salida):
    esc = 4
    ancho = len(PERSONAJES) * W * esc + 40
    alto = H * esc + 150
    lam = Image.new('RGBA', (ancho, alto), (30, 22, 44, 255))
    d = ImageDraw.Draw(lam)
    for y in range(alto):
        t = y / alto
        d.line([(0, y), (ancho, y)], fill=mez((44, 34, 70), (16, 12, 24), t) + (255,))
    d.rectangle([0, 60 + (H - 8) * esc, ancho, alto], fill=(52, 44, 60, 255))
    d.text((20, 14), "Propuesta 3 · personajes grandes y detallados (solo para ver)", fill=(240, 230, 210), font=fuente(26))
    for k, (nombre, escuela, o) in enumerate(PERSONAJES):
        im = personaje(o).resize((W * esc, H * esc), Image.NEAREST)
        x = 20 + k * W * esc
        # sombra en el suelo
        d.ellipse([x + 26 * esc, 60 + (H - 11) * esc, x + 82 * esc, 60 + (H - 5) * esc], fill=(30, 24, 36, 255))
        lam.alpha_composite(im, (x, 60))
        d.text((x + 40, 60 + H * esc + 14), nombre, fill=(250, 240, 220), font=fuente(24))
        d.text((x + 40, 60 + H * esc + 46), "Escuela: " + escuela, fill=(190, 180, 210), font=fuente(20))
    lam.convert('RGB').save(salida)
    # al tamaño real de la pantalla del juego (640x360, ampliada x2 para verla)
    pant = Image.new('RGBA', (640, 360), (0, 0, 0, 255))
    dp = ImageDraw.Draw(pant)
    for y in range(360):
        dp.line([(0, y), (640, y)], fill=mez((70, 60, 110), (30, 24, 40), y / 360) + (255,))
    dp.rectangle([0, 250, 640, 360], fill=(70, 60, 74, 255))
    for k, (_, _, o) in enumerate(PERSONAJES):
        pant.alpha_composite(personaje(o), (40 + k * 140, 250 - H + 22))
    pant.resize((1280, 720), Image.NEAREST).convert('RGB').save(salida.replace('.png', '_en_pantalla.png'))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'propuesta3.png')
