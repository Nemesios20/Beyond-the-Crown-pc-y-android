# Propuesta de diseño nuevo para los personajes humanos (solo para ver, no va al juego).
# Estilo como los monstruos y el villano: contorno oscuro grueso, 3 tonos por color,
# cabeza grande y silueta clara. 26 x 36 píxeles, mirando a la derecha.
from PIL import Image, ImageDraw, ImageFont
import sys

def fila(s, w=26):
    s = s.ljust(w, '.')
    assert len(s) == w, (len(s), s)
    return s

CABEZA_CHICO = [
    "..........OOOOOO",
    "........OOLLLHHHOO",
    ".......OLLHHHHHHHHO",
    "......OLHHHHHHHHHHhO",
    "......OHHHHHHHHHHHhO",
    ".....OHHHhHHHHHHHHhhO",
    ".....OHHhSSSSHSSSSShO",
    ".....OHhSSSSSSSSSSSSO",
    ".....OhSSSSSSSKWSSKWO",
    ".....OhsSSSSSSKKSSKKO",
    "......OsSSSSSSSSSSSSO",
    "......OssSSSSSSSSmSO",
    ".......OssSSSSSSSSO",
    "........OOssssssOO",
]
CABEZA_CHICA = [
    "..........OOOOOO",
    "........OOLLLHHHOO",
    ".......OLLHHHHHHHHO",
    "......OLHHHHHHHHHHhO",
    ".....OHHHHHHHHHHHHhO",
    "....OHHHHhHHHHHHHHhhO",
    "....OHHHhSSSSHSSSSShO",
    "...OHHHhSSSSSSSSSSSSO",
    "...OHHhhSSSSSSSKWSSKWO",
    "...OHHhsSSSSSSSKKSSKKO",
    "...OHHhOsSSSSSrSSSSrSO",
    "...OHHhO.OssSSSSSSmSO",
    "...OHhhO..OssSSSSSSO",
    "....OOO....OOssssOO",
]
# cuerpo: túnica de escuela con capa corta, cinturón y botas; la mano de delante a la derecha
CUERPO_CHICO = [
    ".........OOOOOOOO",
    "........OAAAAAAAAO",
    ".......OCCDDDDDCCcO",
    "......OcCCDDDDDCCCcO",
    "......OcCCCAACCCCCcOOO",
    "......OcCCCAACCCCCOSSO",
    "......OcCCCCCCCCCcOSsO",
    "......OcCCCCCCCCCcO.O",
    "......OGGGGGGGGGGGO",
    "......OcCCCCCCCCCcO",
    ".......OCCCCCCCCcO",
    ".......OPPPOOPPPPO",
    ".......OPPpO.OPPpO",
    ".......OPPpO.OPPpO",
    "......OBBbbO.OBBbbO",
    "......OOOOOO.OOOOOO",
]
CUERPO_CHICA = [
    ".........OOOOOOOO",
    "........OAAAAAAAAO",
    ".......OCCDDDDDCCcO",
    "......OcCCDDDDDCCCcO",
    "......OcCCCAACCCCCcOOO",
    "......OcCCCAACCCCCOSSO",
    ".......OCCCCCCCCcOOSsO",
    ".......OGGGGGGGGGO.O",
    "......OcCCCCCCCCCcO",
    ".....OcCCCCCCCCCCCcO",
    ".....OccccccccccccO",
    "......OOPOOOOOPPOO",
    ".......OPpO..OPpO",
    ".......OBBO..OBBO",
    "......OBBbbO.OBBbbO",
    "......OOOOOO.OOOOOO",
]

def sprite(cab, cuerpo, pal, varita=None, capa=None):
    filas = [fila(r) for r in cab] + [fila(r) for r in cuerpo]
    alto = len(filas)
    img = Image.new('RGBA', (26, 36), (0, 0, 0, 0))
    off = 36 - alto
    if capa:
        # capa por detrás del cuerpo, del color de la escuela oscurecido
        for y in range(15, 30):
            for x in range(4, 8):
                img.putpixel((x, y + off - 1), capa if x > 4 else pal['O'])
    for y, r in enumerate(filas):
        for x, ch in enumerate(r):
            if ch in pal:
                img.putpixel((x, y + off), pal[ch])
    if varita:
        # varita en la mano de delante, hacia arriba, con cabeza propia
        mx, my = 20, 19 + off
        for k in range(6):
            img.putpixel((mx + 1, my - k), (122, 82, 54, 255))
        for (dx, dy, c) in varita:
            img.putpixel((mx + 1 + dx, my - 6 - dy), c)
    return img

def hexa(h, a=255):
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

def tonos(base):
    r, g, b, a = hexa(base)
    claro = tuple(min(255, int(v + (255 - v) * 0.35)) for v in (r, g, b)) + (255,)
    osc = tuple(int(v * 0.62) for v in (r, g, b)) + (255,)
    return claro, (r, g, b, 255), osc

def paleta(pelo, piel, ropa, adorno, pantalon="#2a2236", botas="#3a2a2a"):
    hl, hb, hs = tonos(pelo)
    sl, sb, ss = tonos(piel)
    cl, cb, cs = tonos(ropa)
    al, ab, as_ = tonos(adorno)
    pl, pb, ps = tonos(pantalon)
    bl, bb, bs = tonos(botas)
    return {
        'O': hexa('#160e1c'), 'L': hl, 'H': hb, 'h': hs,
        'S': sb, 's': ss, 'K': hexa('#1a1424'), 'W': hexa('#ffffff'),
        'm': hexa('#8a3a40'), 'r': hexa('#e07080'),
        'C': cb, 'c': cs, 'D': cl, 'A': ab, 'G': as_,
        'P': pb, 'p': ps, 'B': bb, 'b': bl,
    }

ESCUELAS = {'E': ('#2f5fbf', '#9ad0ff'), 'W': ('#bf3a34', '#ffd0a0'), 'S': ('#d8a020', '#fff2b0')}
VARITA_FUEGO = [(0, 0, hexa('#ff6a2a')), (-1, 1, hexa('#ff6a2a')), (0, 1, hexa('#ffd0a0')), (1, 2, hexa('#ff6a2a')), (0, 2, hexa('#ffffff'))]
VARITA_HIELO = [(0, 0, hexa('#8fe3ff')), (-1, 1, hexa('#8fe3ff')), (0, 1, hexa('#e0f8ff')), (1, 1, hexa('#8fe3ff')), (0, 2, hexa('#ffffff'))]
VARITA_TRUENO = [(0, 0, hexa('#ffe14a')), (1, 1, hexa('#ffe14a')), (0, 2, hexa('#fff3b0')), (1, 3, hexa('#ffffff'))]

CABEZA_RIVAL = [
    "........O.OO.O.O",
    ".......OLOLLOHOHO",
    "......OLLHHHHHHHHO",
    ".....OLHHHHHHHHHHhO",
    "......OHHHHHHHHHHHhO",
    ".....OHHHhHHHHHHHHhhO",
    ".....OHHhSSSSKKSSKKhO",
    ".....OHhSSSSSSSSSSSSO",
    ".....OhSSSSSSSKWSSKWO",
    ".....OhsSSSSSSKKSSKKO",
    "......OsSSSSSSSSSSSSO",
    "......OssSSSSSSSmmSO",
    ".......OssSSSSSSSSO",
    "........OOssssssOO",
]
CABEZA_MENTOR = [
    "..........OOOOOO",
    "........OOLLLHHHOO",
    ".......OLLHHHHHHHHO",
    "......OLHHHHHHHHHHhO",
    "......OHHHHHHHHHHHhO",
    ".....OHHHhHHHHHHHHhhO",
    ".....OHHhSSSSKKSSKKhO",
    ".....OHhSSSSSSSSSSSSO",
    ".....OhSSSSSSSKWSSKWO",
    ".....OhsSSSSSSKKSSKKO",
    "......OsSSSHHHHHHHHO",
    "......OsHHHHHHmmHHHO",
    ".......OHHHHHHHHHHO",
    "........OOHHHHHHOO",
]
CUERPO_MENTOR = [
    ".........OOOOOOOO",
    "........OAAAAAAAAO",
    ".......OCCDDDDDCCcO",
    "......OcCCDDDDDCCCcO",
    "......OcCCCAACCCCCcOOO",
    "......OcCCCAACCCCCOSSO",
    "......OcCCCCCCCCCcOSsO",
    "......OGGGGGGGGGGGO.O",
    "......OcCCCCCCCCCcO",
    ".....OcCCCCCCCCCCCcO",
    ".....OcCCCCCCCCCCCcO",
    ".....OcCCCCCCCCCCCcO",
    ".....OccccccccccccO",
    "......OOOOOOOOOOOO",
    ".......OBBbbOBBbbO",
    "......OOOOOOOOOOOO",
]
GENTE = [
    ("Tú (chico)", CABEZA_CHICO, CUERPO_CHICO, paleta('#3a2a22', '#e8b890', *ESCUELAS['E']), VARITA_HIELO),
    ("Tú (chica)", CABEZA_CHICA, CUERPO_CHICA, paleta('#d84a3a', '#f0d0b0', *ESCUELAS['W']), VARITA_FUEGO),
    ("Tu amigo", CABEZA_CHICO, CUERPO_CHICO, paleta('#e0c050', '#a06a48', *ESCUELAS['S']), VARITA_TRUENO),
    ("Tu rival", CABEZA_RIVAL, CUERPO_CHICO, paleta('#4a3a8a', '#c89070', *ESCUELAS['W']), VARITA_FUEGO),
    ("Tu mentor", CABEZA_MENTOR, CUERPO_MENTOR, paleta('#c8c8d0', '#d0a080', '#e8e0c8', '#ffd700'), VARITA_TRUENO),
]

FUENTE = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
FUENTE_G = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)

def main(salida, antes=None):
    esc = 4
    ancho = 26 * esc + 30
    fondo = (34, 52, 40, 255)
    lienzo = Image.new('RGBA', (ancho * len(GENTE), 36 * esc + 60), (20, 16, 30, 255))
    d = ImageDraw.Draw(lienzo)
    for k, (nombre, cab, cue, pal, var) in enumerate(GENTE):
        capa = tonos('#' + '%02x%02x%02x' % pal['C'][:3])[2]
        sp = sprite(cab, cue, pal, var, capa)
        x = k * ancho
        d.rectangle([x + 8, 30, x + ancho - 8, 30 + 36 * esc + 16], fill=fondo)
        lienzo.alpha_composite(sp.resize((26 * esc, 36 * esc), Image.NEAREST), (x + 15, 38))
        d.text((x + 12, 6), nombre, fill=(255, 238, 200, 255), font=FUENTE)
    if antes:
        # los de ahora, a la misma escala, para comparar
        a = Image.open(antes).convert('RGBA')
        total = Image.new('RGBA', (lienzo.width, lienzo.height * 2 + 60), (20, 16, 30, 255))
        dd = ImageDraw.Draw(total)
        dd.text((12, 8), "AHORA", fill=(200, 190, 230, 255), font=FUENTE_G)
        total.alpha_composite(a, (0, 34))
        dd.text((12, lienzo.height + 34), "PROPUESTA (solo para ver, no está en el juego)", fill=(255, 220, 120, 255), font=FUENTE_G)
        total.alpha_composite(lienzo, (0, lienzo.height + 60))
        lienzo = total
    lienzo.save(salida)

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
