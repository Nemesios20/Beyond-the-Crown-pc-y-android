extends Node
## Pixel art hecho con código: personajes, retratos, monstruos, efectos y fondos.
## No usa imágenes externas: todo se dibuja aquí, pixel a pixel.

const BORDE := Color("#1a1020")
var cache := {}

func _img(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(y, y + h):
		for i in range(x, x + w):
			if i >= 0 and j >= 0 and i < img.get_width() and j < img.get_height():
				img.set_pixel(i, j, c)

func _p(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

func _elipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for j in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for i in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (i + 0.5 - cx) / rx
			var dy := (j + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_p(img, i, j, c)

## Añade un borde oscuro alrededor de lo dibujado (da el look de pixel art)
func _contorno(img: Image, c: Color = BORDE) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var marcar := []
	for j in h:
		for i in w:
			if img.get_pixel(i, j).a > 0.1:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var x: int = i + d.x
				var y: int = j + d.y
				if x >= 0 and y >= 0 and x < w and y < h and img.get_pixel(x, y).a > 0.1 and img.get_pixel(x, y) != c:
					marcar.append(Vector2i(i, j))
					break
	for m in marcar:
		img.set_pixelv(m, c)

func _k(ap: Dictionary) -> String:
	return "%s%s-%s-%s%s-%s-%s%s-L%d%d%s" % [ap.get("genero", "M"), ap.get("pelo", 0), ap.get("peinado", 0), ap.get("ojos", 0), ap.get("piel", 0), ap.get("accesorio", 0), ap.get("estilo", 0), "A" if ap.get("adulto", false) else "", lineas_de(ap), simbolo_de(ap) * 6 + ruta_de(ap) * 2 + lados_de(ap) - 1, magia_de(ap) if lineas_de(ap) > 0 else ""]

## Cuántas líneas lleva en la cara (0 = no se dibujan, por ejemplo en monstruos o retratos viejos)
func lineas_de(ap: Dictionary) -> int:
	return clampi(int(ap.get("lineas", 0)), 0, 4)

## La forma de sus líneas (nunca puntos): 0 recta, 1 curva, 2 ola, 3 rayo, 4 llama, 5 espiral, 6 rama.
## Si no la tiene, sale de su nombre.
const FORMAS_LINEA := 7
func simbolo_de(ap: Dictionary) -> int:
	if ap.has("simbolo"):
		return int(ap["simbolo"]) % FORMAS_LINEA
	return absi(hash(str(ap.get("nombre", "")) + str(ap.get("apellido", "")))) % FORMAS_LINEA

## Por dónde pasan: 0 del ojo hacia el lado (en diagonal), 1 por el pómulo, 2 del ojo a la barbilla
func ruta_de(ap: Dictionary) -> int:
	if ap.has("ruta"):
		return int(ap["ruta"]) % 3
	return absi(hash(str(ap.get("apellido", "")) + "r" + str(ap.get("nombre", "")))) % 3

## En un lado de la cara o en los dos
func lados_de(ap: Dictionary) -> int:
	if ap.has("lados"):
		return 1 + int(ap["lados"]) % 2
	return 1 + absi(hash("l" + str(ap.get("nombre", "")))) % 2

## La magia de una persona (los que no tienen una apuntada la sacan de su nombre)
func magia_de(ap: Dictionary) -> String:
	if ap.has("magia"):
		return str(ap["magia"])
	return Mundo.MAGIAS[absi(hash("m" + str(ap.get("nombre", "")) + str(ap.get("apellido", "")))) % Mundo.MAGIAS.size()][0]

## Todas las líneas de una persona son del color de su magia (un poco más vivo para que se vea)
func color_lineas(ap: Dictionary) -> Color:
	var c := Color(Mundo.magia(magia_de(ap))[3])
	if c.get_luminance() < 0.35:
		c = c.lightened(0.3)
	return Color(c.r, c.g, c.b, 1.0)

## Recorrido de la línea k en el retrato (lado derecho de la cara; el izquierdo es su espejo).
## Las líneas son paralelas y entre una y otra quedan 2 píxeles libres.
func _ruta_retrato(ruta: int, k: int) -> Array:
	# El retrato mide 48x48: la cara va de x 14 a 34, el ojo derecho está en x 27-30, y 21-23,
	# la nariz en y 26 y la boca en y 29-31. Las líneas quedan a 3 píxeles unas de otras (2 de piel en medio).
	if k >= 3:
		# la cuarta línea (prohibida) cruza la barbilla
		return [Vector2(24, 33), Vector2(29, 32)]
	match ruta:
		0:
			# del ojo hacia el lado: en diagonal, desde debajo del rabillo del ojo hacia la oreja
			return [[Vector2(29, 25), Vector2(33, 29)], [Vector2(27, 27), Vector2(30, 30)], [Vector2(31, 23), Vector2(34, 26)]][k]  # diagonales exactas: no forman escalones que se toquen
		1:
			# por el pómulo: rayas casi horizontales que salen de debajo del ojo
			return [[Vector2(27, 25), Vector2(33, 24)], [Vector2(27, 28), Vector2(33, 27)], [Vector2(27, 31), Vector2(31, 30)]][k]
		_:
			# del ojo hacia la barbilla: rayas que bajan
			return [[Vector2(29, 25), Vector2(29, 31)], [Vector2(32, 25), Vector2(32, 30)], [Vector2(26, 26), Vector2(26, 29)]][k]

## ¿Este píxel es piel? (las líneas no se pintan sobre ojos, cejas, boca ni pelo)
func _es_piel(c: Color, piel: Color) -> bool:
	if c.a < 0.5:
		return false
	for k in 3:
		var p := piel.darkened(k * 0.1)
		if absf(c.r - p.r) + absf(c.g - p.g) + absf(c.b - p.b) < 0.09:
			return true
	return false

## Pinta una línea de un solo píxel de grueso siguiendo el recorrido, con su forma.
## La forma solo se aparta 1 píxel de la recta: así las líneas nunca se tocan entre ellas.
func _trazo(img: Image, pts: Array, forma: int, c: Color, espejo: bool, piel: Color) -> void:
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	var pasos := int(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	if pasos < 1:
		return
	var dir: Vector2 = (b - a).normalized()
	# hacia dónde se aparta la forma: siempre hacia abajo o hacia fuera de la cara
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	if perp.y < 0 or (absf(perp.y) < 0.1 and perp.x < 0):
		perp = -perp
	var puntos: Array = []
	for st in pasos + 1:
		var off := 0
		match forma:
			1: off = 1 if st > 0 and st < pasos else 0           # curva: el centro se arquea
			2: off = [0, 0, 1, 1][st % 4]                         # ola (solo hacia un lado, para no tocar a la vecina)
			3: off = 1 if st * 2 >= pasos else 0                  # rayo: un quiebro a la mitad
		puntos.append((a + (b - a) * float(st) / pasos + perp * off).round())
	var fin: Vector2 = b.round()
	match forma:
		4:  # llama: la punta se abre en dos
			puntos.append((fin + dir + perp).round())
			puntos.append((fin + dir - perp).round())
		5:  # espiral: la punta se enrosca hacia atrás
			puntos.append((fin + perp).round())
			puntos.append((fin + perp - dir).round())
		6:  # rama: una ramita sale del medio
			var m: Vector2 = (a + (b - a) * 0.5).round()
			puntos.append((m + perp + dir).round())
	for p in puntos:
		var x := int(p.x)
		var y := int(p.y)
		if espejo:
			x = 47 - x
		if x < 0 or y < 0 or x > 47 or y > 47:
			continue
		if _es_piel(img.get_pixel(x, y), piel):
			_p(img, x, y, c)

## Color de las líneas de quien no tiene magia (ya no se usa para las líneas)
func _color_marca(piel: Color, ropa: Color, adorno: Color) -> Color:
	if piel.get_luminance() > 0.55:
		return ropa.darkened(0.15) if ropa.get_luminance() > 0.25 else ropa.lightened(0.1)
	return adorno.lightened(0.35)

## El color de su magia, oscurecido o aclarado lo justo para que se vea sobre su piel
func _color_sobre_piel(c: Color, piel: Color) -> Color:
	var lp := piel.get_luminance()
	var lc := c.get_luminance()
	if absf(lp - lc) < 0.35:
		c = c.darkened(0.45) if lp > 0.45 else c.lightened(0.55)
	return c

## Las líneas de la cara están apagadas (el usuario pidió quitarlas en la 0.7.3: algunas parecían sangre).
## Para volver a verlas, pon LINEAS_EN_CARA en true.
const LINEAS_EN_CARA := false

func _marcas_cara(img: Image, x: int, y: int, ap: Dictionary, piel: Color, grande: bool) -> void:
	if not LINEAS_EN_CARA:
		return
	var n := lineas_de(ap)
	if n <= 0:
		return
	var col := _color_sobre_piel(color_lineas(ap), piel)
	var prohibida := Color("#a020ff")   # una cuarta línea solo puede ser prohibida
	var ruta := ruta_de(ap)
	var forma := simbolo_de(ap)
	var lados := lados_de(ap)
	for k in n:
		var c := col if k < 3 else prohibida
		if grande:
			var pts := _ruta_retrato(ruta, k)
			_trazo(img, pts, forma, c, false, piel)
			if lados == 2:
				_trazo(img, pts, forma, c, true, piel)
		else:
			# en el muñeco (cabeza de 8x9 que mira a la derecha): trazos de 3 píxeles con 1 libre entre ellos
			match ruta:
				0:   # del ojo hacia atrás, en filas
					var fy: int = [5, 7, 2, 0][k]
					_r(img, x - 1, y + fy - 5, 3, 1, c)
				1:   # de la frente hacia el ojo
					var fx: int = [x + 3, x + 1, x + 5, x - 1][k]
					_r(img, fx, y - 5, 1, 3, c)
				_:   # bajo el ojo, hacia la barbilla
					var fx2: int = [x + 5, x + 1, x - 1, x + 3][k]
					_r(img, fx2, y, 1, 3, c)

func _tex(img: Image) -> ImageTexture:
	# red de seguridad: si algún día se guardan demasiadas imágenes, se vacía el almacén
	if cache.size() > 2500:
		cache.clear()
	return ImageTexture.create_from_image(img)

## Dibuja una matriz de texto con una paleta (cada letra es un color)
func _matriz(filas: Array, paleta: Dictionary, escala: int = 1) -> Image:
	var img := _img(filas[0].length() * escala, filas.size() * escala)
	for j in filas.size():
		var fila: String = filas[j]
		for i in fila.length():
			var ch := fila[i]
			if paleta.has(ch):
				_r(img, i * escala, j * escala, escala, escala, paleta[ch])
	return img

# =========================================================
# PERSONAJES (24 x 32, mirando a la derecha, pies abajo al centro)
# =========================================================
## ap: aspecto (genero, pelo, peinado, ojos, piel). ropa/adorno: colores de la túnica.
## pose: quieto, camina, golpe1, golpe2, golpe3, salto, patada, magia, dolor, suelo, victoria
func personaje(ap: Dictionary, ropa: Color, adorno: Color, pose: String, fase: int = 0, extra: Dictionary = {}) -> ImageTexture:
	# el dibujo solo usa fase % 2 y fase % 4: sin esto, cada cuadro creaba una imagen nueva para siempre
	fase = posmod(fase, 4)
	var clave := "pj|%s|%s|%s|%s|%d|%s" % [_k(ap), ropa.to_html(), adorno.to_html(), pose, fase, str(extra)]
	if cache.has(clave):
		return cache[clave]
	var ex_cuerpo := extra
	if pose in ["rueda", "suelo"] and (extra.has("vara") or extra.has("varita")):
		# rodando o en el suelo la varita no se ve (y el dibujo usa el lienzo normal)
		ex_cuerpo = extra.duplicate()
		ex_cuerpo.erase("vara")
		ex_cuerpo.erase("varita")
	var img := _cuerpo(ap, ropa, adorno, "salto" if pose == "rueda" else pose, fase, ex_cuerpo)
	if pose == "rueda":
		# voltereta: el cuerpo encogido gira en 4 pasos
		var bola := img.get_region(Rect2i(4, 2, 18, 28))
		bola.resize(18, 20, Image.INTERPOLATE_NEAREST)
		match fase % 4:
			1: bola.rotate_90(CLOCKWISE)
			2: bola.rotate_180()
			3: bola.rotate_90(COUNTERCLOCKWISE)
		img = _img(24, 24)
		img.blit_rect(bola, Rect2i(0, 0, bola.get_width(), bola.get_height()), Vector2i((24 - bola.get_width()) / 2, 24 - bola.get_height()))
	if pose == "suelo":
		img.rotate_90(COUNTERCLOCKWISE)
		var img2 := _img(32, 32)
		img2.blit_rect(img, Rect2i(0, 0, 32, 24), Vector2i(0, 8))
		img = img2
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

func _cuerpo(ap: Dictionary, ropa: Color, adorno: Color, pose: String, fase: int, extra: Dictionary) -> Image:
	var img := _img(24, 32)
	var piel := Color(Mundo.PIELES[ap.get("piel", 0)][1])
	var pelo := Color(Mundo.PELOS[ap.get("pelo", 0)][1])
	var ojo := Color(Mundo.OJOS[ap.get("ojos", 0)][1])
	var peinado: int = ap.get("peinado", 0)
	var fem: bool = ap.get("genero", "M") == "F"
	var acc: int = ap.get("accesorio", 0) if not extra.has("capucha") else 0
	var estilo: int = ap.get("estilo", 0)
	var oscuro := ropa.darkened(0.3)
	var bota := Color("#3a2a2a")
	var pantalon := Color("#262634").lerp(ropa, 0.22)
	# las chicas llevan medias oscuras y botas altas; los chicos, pantalón
	if fem:
		pantalon = Color("#2a2230")
	var dx := 0      # inclinación del cuerpo
	var dy := 0      # subir/bajar (respirar, saltar)
	if pose == "quieto" and fase % 2 == 1:
		dy = 1
	if pose in ["golpe1", "golpe2", "magia", "gancho", "rodilla"]:
		dx = 1
	if pose == "embestida":
		dx = 2
	if pose in ["frontal", "alta"]:
		dx = -1
	if pose == "dolor":
		dx = -1
	if pose == "victoria":
		dy = 0

	# Capa (villano)
	if extra.has("capa"):
		var cc: Color = extra["capa"]
		_r(img, 6 + dx, 12 + dy, 5, 16, cc)
		_r(img, 5 + dx - (fase % 2), 20 + dy, 4, 9, cc.darkened(0.2))
		_p(img, 4 + dx - (fase % 2), 27 + dy, cc.darkened(0.2))

	# Capa corta del uniforme (estilo 1)
	if estilo == 1 and not extra.has("capa"):
		_r(img, 6 + dx, 12 + dy, 4, 9, ropa.darkened(0.45))
		_r(img, 5 + dx - (fase % 2), 15 + dy, 3, 6 + (fase % 2), ropa.darkened(0.55))
		_p(img, 4 + dx - (fase % 2), 20 + dy, ropa.darkened(0.55) if pose == "camina" else Color(0, 0, 0, 0))
	# Pelo largo / coleta / trenza por detrás
	if not extra.has("capucha"):
		var pd := pelo.darkened(0.15)
		match peinado:
			1:
				_r(img, 6 + dx, 4 + dy, 4, 11, pd)
				# 0.8.9 · la punta del pelo se mece
				_r(img, 5 + dx - (fase % 2), 13 + dy, 2, 2 + (fase % 2), pd.darkened(0.1))
			2, 6:
				_r(img, 5 + dx, 4 + dy, 3, 3, pd)
				_r(img, 4 + dx, 6 + dy, 3, 7 + (fase % 2), pd)
			5:
				for k in 6:
					_r(img, 5 + dx + (k % 2), 5 + dy + k * 2, 3, 2, pd if k % 2 == 0 else pd.darkened(0.15))
				_p(img, 6 + dx, 17 + dy, extra.get("adorno_pelo", adorno))

	# Brazo de atrás
	var b_atras := ropa.darkened(0.45)
	match pose:
		"golpe2":
			_r(img, 13 + dx, 14 + dy, 8, 2, b_atras)
			_r(img, 21 + dx, 13 + dy, 2, 3, piel.darkened(0.15))
		"magia":
			_r(img, 12 + dx, 15 + dy, 7, 2, b_atras)
			_r(img, 19 + dx, 15 + dy, 2, 2, piel.darkened(0.15))
		"dolor", "victoria":
			_r(img, 8 + dx, 8 + dy, 2, 6, b_atras)
			_r(img, 8 + dx, 7 + dy, 2, 2, piel.darkened(0.15))
		_:
			var sw := 0
			if pose == "camina":
				sw = [1, 0, -1, 0][fase % 4]
			_r(img, 9 + dx - sw, 13 + dy, 2, 6, b_atras)
			_r(img, 9 + dx - sw, 19 + dy, 2, 2, piel.darkened(0.15))

	# Piernas
	match pose:
		"salto":
			_r(img, 9, 21 + dy, 3, 4, pantalon)
			_r(img, 13, 22 + dy, 3, 4, pantalon)
			_r(img, 9, 25 + dy, 3, 2, bota)
			_r(img, 13, 26 + dy, 3, 2, bota)
		"patada":
			_r(img, 9, 21, 3, 5, pantalon)
			_r(img, 9, 26, 3, 2, bota)
			_r(img, 14, 21, 7, 3, pantalon)
			_r(img, 21, 20, 3, 4, bota)
		"golpe3", "frontal":
			_r(img, 8, 23, 3, 6, pantalon)
			_r(img, 8, 29, 3, 2, bota)
			_r(img, 14, 21, 7, 3, pantalon)
			_r(img, 21, 20, 3, 4, bota)
		"giro":
			_r(img, 9, 23, 3, 6, pantalon)
			_r(img, 9, 29, 3, 2, bota)
			_r(img, 14, 17, 7, 3, pantalon)
			_r(img, 21, 16, 3, 4, bota)
		"alta":
			_r(img, 9, 23, 3, 6, pantalon)
			_r(img, 9, 29, 3, 2, bota)
			_r(img, 14, 17, 3, 4, pantalon)
			_r(img, 16, 13, 3, 4, pantalon)
			_r(img, 18, 9, 3, 4, pantalon)
			_r(img, 20, 6, 3, 4, bota)
		"rodilla":
			_r(img, 9, 23, 3, 6, pantalon)
			_r(img, 9, 29, 3, 2, bota)
			_r(img, 14, 19, 6, 3, pantalon)
			_r(img, 17, 22, 3, 4, pantalon)
			_r(img, 17, 26, 3, 2, bota)
		"embestida":
			_r(img, 6, 24, 3, 5, pantalon.darkened(0.15))
			_r(img, 5, 29, 3, 2, bota)
			_r(img, 15, 23, 3, 6, pantalon)
			_r(img, 16, 29, 3, 2, bota)
		"pisoton":
			_r(img, 10, 22, 3, 7, pantalon.darkened(0.15))
			_r(img, 13, 22, 3, 7, pantalon)
			_r(img, 10, 29, 3, 2, bota)
			_r(img, 13, 29, 3, 2, bota)
		_:
			var a := 0
			var b := 0
			if pose == "camina":
				a = [2, 1, -2, -1][fase % 4]
				b = -a
			var gl := 2 if fem else 3
			_r(img, 9 + b + (1 if fem else 0), 23, gl, 6, pantalon.darkened(0.15))
			_r(img, 13 + a, 23, gl, 6, pantalon)
			_r(img, 9 + b, 29, 3, 2, bota)
			_r(img, 13 + a, 29, 3, 2, bota)
			if fem:
				_r(img, 9 + b + 1, 27, 2, 2, bota)
				_r(img, 13 + a, 27, 2, 2, bota)

	# Túnica: los chicos tienen hombros anchos; las chicas, cintura marcada y falda
	if fem:
		_r(img, 9 + dx, 12 + dy, 6, 7, ropa)
		_r(img, 8 + dx, 12 + dy, 8, 3, ropa)
		_r(img, 8 + dx, 12 + dy, 2, 3, oscuro)
		_r(img, 9 + dx, 15 + dy, 1, 4, oscuro)
		_r(img, 7 + dx, 19 + dy, 10, 5, ropa)
		_r(img, 7 + dx, 19 + dy, 2, 5, oscuro)
		_r(img, 7 + dx, 23 + dy, 10, 1, ropa.darkened(0.15))
		# 0.8.9 · la falda con pliegues y un ribete del color de la escuela
		for k in range(10 + dx, 17 + dx, 2):
			_r(img, k, 20 + dy, 1, 3, ropa.darkened(0.18))
		_r(img, 8 + dx, 23 + dy, 9, 1, adorno.darkened(0.1))
		_r(img, 9 + dx, 18 + dy, 6, 1, ropa.darkened(0.5))   # cinturón
		_p(img, 12 + dx, 18 + dy, adorno)                   # hebilla
	else:
		_r(img, 8 + dx, 12 + dy, 8, 11, ropa)
		_r(img, 7 + dx, 12 + dy, 10, 3, ropa)        # hombros anchos
		_r(img, 7 + dx, 12 + dy, 3, 3, oscuro)
		_r(img, 8 + dx, 15 + dy, 2, 8, oscuro)
		_r(img, 8 + dx, 18 + dy, 8, 1, ropa.darkened(0.5))   # cinturón
		_p(img, 12 + dx, 18 + dy, adorno)                   # hebilla
		_r(img, 10 + dx, 22 + dy, 6, 1, ropa.darkened(0.15))  # el bajo de la túnica
	# 0.8.9 · el uniforme con volumen: luz en el pecho, una solapa clara en el cuello y dos botones
	if not ap.get("adulto", false):
		_r(img, 15 + dx, 13 + dy, 1, 5, ropa.lightened(0.14))
		_p(img, 10 + dx, 13 + dy, Color("#ece4d4"))
		_p(img, 11 + dx, 14 + dy, ropa.darkened(0.3))
		_p(img, 11 + dx, 15 + dy, adorno)
		_p(img, 11 + dx, 17 + dy, adorno)
	match estilo:
		2:
			# chaleco sobre una camisa clara
			_r(img, 11 + dx, 12 + dy, 3, 6, Color("#ece4d4"))
			_p(img, 12 + dx, 14 + dy, adorno)
			_p(img, 12 + dx, 16 + dy, adorno)
		3:
			# abrigo largo hasta las rodillas
			_r(img, 8 + dx, 22 + dy, 8, 5, ropa.darkened(0.08))
			_r(img, 8 + dx, 22 + dy, 2, 5, oscuro)
			_r(img, 13 + dx, 23 + dy, 1, 4, ropa.darkened(0.35))
	# Los Visionarios Divinos ya son adultos: túnica larga de gala con bordes dorados
	if ap.get("adulto", false):
		var manto := ropa.darkened(0.45)
		var oro := Color("#e8c860")
		_r(img, 7 + dx, 12 + dy, 10, 14, manto)
		_r(img, 7 + dx, 12 + dy, 2, 14, manto.darkened(0.3))
		_r(img, 11 + dx, 15 + dy, 2, 11, oro.darkened(0.25))
		_r(img, 7 + dx, 25 + dy, 10, 1, oro)
		_r(img, 6 + dx, 12 + dy, 12, 3, ropa)
		_r(img, 6 + dx, 12 + dy, 2, 3, ropa.darkened(0.3))
		_r(img, 6 + dx, 14 + dy, 12, 1, oro)
		_p(img, 12 + dx, 17 + dy, oro.lightened(0.4))
	_r(img, 11 + dx, 12 + dy, 3, 1, adorno)         # cuello
	if extra.has("insignia"):
		_p(img, 14 + dx, 14 + dy, extra["insignia"])

	# Cabeza
	var hx := 8 + dx
	var hy := 3 + dy
	if pose == "dolor":
		hx -= 1
	_r(img, hx, hy, 8, 9, piel)
	_r(img, hx, hy, 1, 9, piel.darkened(0.12))
	# Ojos y boca
	if extra.has("mascara"):
		_r(img, hx + 1, hy + 5, 7, 4, extra["mascara"])
		_p(img, hx + 4, hy + 4, Color("#ff3050"))
		_p(img, hx + 6, hy + 4, Color("#ff3050"))
	else:
		_p(img, hx + 4, hy + 4, ojo)
		_p(img, hx + 6, hy + 4, ojo)
		if fem:
			# pestañas y labios
			_p(img, hx + 7, hy + 3, BORDE)
			_p(img, hx + 5, hy + 7, Color("#c84a5e") if pose != "victoria" else Color("#a03030"))
		else:
			# cejas marcadas
			_p(img, hx + 4, hy + 3, pelo.darkened(0.35))
			_p(img, hx + 6, hy + 3, pelo.darkened(0.35))
			_p(img, hx + 5, hy + 7, piel.darkened(0.3) if pose != "victoria" else Color("#a03030"))
		_marcas_cara(img, hx + 2, hy + 5, ap, piel, false)
		match acc:
			6: # cicatriz
				_p(img, hx + 5, hy + 5, Color("#a04040"))
				_p(img, hx + 6, hy + 6, Color("#a04040"))
			7: # pecas
				_p(img, hx + 4, hy + 6, piel.darkened(0.28))
				_p(img, hx + 7, hy + 6, piel.darkened(0.28))
	# Los adultos: barba (algunos hombres) o un mechón canoso
	if ap.get("adulto", false) and not extra.has("mascara"):
		if not fem and int(ap.get("pelo", 0)) % 2 == 0:
			_r(img, hx + 2, hy + 7, 6, 2, pelo.darkened(0.15))
			_p(img, hx + 5, hy + 7, piel.darkened(0.3))
	# Pelo / capucha
	if extra.has("capucha"):
		var cap: Color = extra["capucha"]
		if extra.has("mascara"):
			# 0.9.2 · capucha cerrada: la cabeza entera se ve, con la cara en sombra y los ojos rojos
			var borde_c: Color = cap.lightened(0.35)
			_r(img, hx - 2, hy - 2, 12, 12, borde_c)
			_r(img, hx - 1, hy - 1, 10, 11, cap)
			_r(img, hx + 1, hy + 2, 7, 7, extra["mascara"])
			_p(img, hx + 3, hy + 5, Color("#ff3050"))
			_p(img, hx + 6, hy + 5, Color("#ff3050"))
			_p(img, hx + 4, hy - 3, borde_c)
		else:
			_r(img, hx - 1, hy - 1, 10, 3, cap)
			_r(img, hx - 1, hy, 3, 10, cap)
			_r(img, hx + 7, hy, 2, 3, cap)
	elif peinado == 7:
		# rapado: solo una capa fina de pelo
		_r(img, hx, hy - 1, 8, 2, pelo.darkened(0.1))
		_r(img, hx, hy + 1, 2, 2, pelo.darkened(0.1))
	else:
		_r(img, hx - 1, hy - 1, 10, 3, pelo)
		_r(img, hx - 1, hy + 1, 3, 4 if not fem else 6, pelo)
		_r(img, hx + 5, hy + 2, 3, 1, pelo)
		_p(img, hx + 8, hy + 2, pelo)
		if fem:
			# mechón que enmarca la cara
			_r(img, hx + 8, hy + 2, 1, 4, pelo)
		match peinado:
			3:
				for k in 4:
					_p(img, hx + k * 2, hy - 2, pelo)
					_p(img, hx + k * 2 + 1, hy - 3, pelo.lightened(0.15))
			4:
				_r(img, hx + 1, hy - 4, 4, 3, pelo)
				_p(img, hx + 2, hy - 4, pelo.lightened(0.2))
			6:
				_r(img, hx + 8, hy + 1, 2, 7 + (fase % 2), pelo.darkened(0.1))
				_p(img, hx + 8, hy + 1, adorno)
			8:
				_r(img, hx + 3, hy + 1, 6, 2, pelo)
				_p(img, hx + 4, hy + 3, pelo)
				_p(img, hx + 7, hy + 3, pelo)
		_r(img, hx + 1, hy - 1, 5, 1, pelo.lightened(0.2))
	if not extra.has("capucha"):
		match acc:
			1: # cinta
				_r(img, hx - 1, hy + 1, 10, 1, adorno)
				_p(img, hx - 2, hy + 2, adorno)
				_p(img, hx - 3, hy + 3, adorno.darkened(0.2))
			2: # gafas
				_r(img, hx + 3, hy + 3, 5, 1, Color("#2a2a3a"))
				_p(img, hx + 3, hy + 4, Color("#2a2a3a"))
				_p(img, hx + 5, hy + 4, Color("#2a2a3a"))
			3: # aretes
				_p(img, hx + 2, hy + 6, Color("#ffd040"))
			4: # flor
				_r(img, hx, hy - 2, 3, 3, Color("#ff7aa8"))
				_p(img, hx + 1, hy - 1, Color("#ffe060"))
			5: # bufanda
				_r(img, 9 + dx, 11 + dy, 7, 2, adorno)
				_r(img, 8 + dx, 13 + dy, 2, 4 + (fase % 2), adorno.darkened(0.15))
			8: # diadema
				_r(img, hx + 1, hy - 1, 6, 1, Color("#ffd040"))
				_p(img, hx + 4, hy - 2, Color("#7af0ff"))
	if extra.has("sombrero"):
		var so: Color = extra["sombrero"]
		_r(img, hx - 2, hy - 1, 12, 1, so)
		_r(img, hx, hy - 5, 8, 4, so)
		_r(img, hx, hy - 2, 8, 1, adorno)
	if extra.has("corona"):
		var co: Color = extra["corona"]
		_r(img, hx, hy - 2, 8, 1, co)
		_p(img, hx + 1, hy - 3, co)
		_p(img, hx + 4, hy - 3, co)
		_p(img, hx + 7, hy - 3, co)

	# Brazo de delante (0.8.9: la manga, un poco más clara que el pecho)
	var manga := ropa.lightened(0.06)
	match pose:
		"golpe1":
			_r(img, 14 + dx, 14 + dy, 7, 2, manga)
			_r(img, 21 + dx, 13 + dy, 3, 3, piel)
		"golpe2":
			_r(img, 13 + dx, 13 + dy, 2, 5, manga)
			_r(img, 13 + dx, 18 + dy, 2, 2, piel)
		"golpe3", "patada", "frontal", "giro", "rodilla":
			_r(img, 12, 13, 2, 4, manga)
			_r(img, 10, 15, 3, 2, piel)
		"alta":
			_r(img, 11 + dx, 13 + dy, 2, 3, manga)
			_r(img, 8 + dx, 14 + dy, 4, 2, manga)
			_r(img, 6 + dx, 14 + dy, 2, 2, piel)
		"gancho":
			_r(img, 15 + dx, 9 + dy, 2, 6, manga)
			_r(img, 15 + dx, 6 + dy, 3, 3, piel)
		"embestida":
			_r(img, 14 + dx, 13 + dy, 3, 5, manga)
			_r(img, 16 + dx, 15 + dy, 2, 2, piel)
		"pisoton":
			_r(img, 15 + dx, 7 + dy, 2, 6, manga)
			_r(img, 15 + dx, 5 + dy, 2, 2, piel)
		"magia":
			_r(img, 14 + dx, 14 + dy, 6, 2, manga)
			_r(img, 20 + dx, 13 + dy, 2, 3, piel)
		"dolor":
			_r(img, 14 + dx, 9 + dy, 2, 5, manga)
			_r(img, 14 + dx, 8 + dy, 2, 2, piel)
		"victoria":
			_r(img, 14 + dx, 5 + dy, 2, 8, manga)
			_r(img, 14 + dx, 3 + dy, 2, 2, piel)
		"salto":
			_r(img, 14, 12 + dy, 4, 2, manga)
			_r(img, 17, 10 + dy, 2, 2, piel)
		_:
			var sw2 := 0
			if pose == "camina":
				sw2 = [-1, 0, 1, 0][fase % 4]
			_r(img, 13 + dx + sw2, 13 + dy, 2, 6, manga)
			_r(img, 12 + dx + sw2, 14 + dy, 1, 5, ropa.darkened(0.35))   # la sombra que separa el brazo del pecho
			_r(img, 13 + dx + sw2, 18 + dy, 2, 1, adorno)                 # el puño
			_r(img, 13 + dx + sw2, 19 + dy, 2, 2, piel)
			_p(img, 13 + dx + sw2, 20 + dy, piel.darkened(0.15))
	# 0.8.6 · Capa de viaje (de incógnito): un manto marrón con capucha caída a la espalda,
	# que tapa el uniforme y los brazos, con el borde gastado y un broche de latón
	if extra.has("viajero"):
		var cm := Color("#7a5434")
		var cmo := Color("#4e321c")
		var cmc := Color("#9a7048")
		_r(img, 5 + dx, 10 + dy, 4, 4, cmo)              # la capucha caída detrás del cuello
		_r(img, 6 + dx, 12 + dy, 12, 12, cm)             # el manto
		_r(img, 6 + dx, 12 + dy, 2, 12, cmo)             # sombra de la espalda
		_r(img, 12 + dx, 13 + dy, 1, 11, cmc)            # la abertura de delante
		_r(img, 7 + dx, 12 + dy, 10, 1, cmc)             # el borde de los hombros
		for k in 6:
			_p(img, 6 + dx + k * 2, 24 + dy, cm if k % 2 == 0 else Color(0, 0, 0, 0))   # borde deshilachado
		_p(img, 12 + dx, 13 + dy, Color("#e0b030"))      # el broche
		_r(img, 13 + dx, 20 + dy, 2, 2, piel)            # la mano asoma por la abertura
	# Varita de escuela, Magic Cane o vara maldita, en la mano de delante: cada una con su propia forma
	if extra.has("vara") or extra.has("varita"):
		# el lienzo crece 6 píxeles por cada lado para que la varita no se corte (el cuerpo sigue en el centro)
		var ancho := _img(24 + MARGEN_VARA * 2, 32)
		ancho.blit_rect(img, Rect2i(0, 0, 24, 32), Vector2i(MARGEN_VARA, 0))
		img = ancho
		_varita(img, _mano(pose, dx, dy, fase) + Vector2i(MARGEN_VARA, 0), pose == "magia", extra)
	return img

## ---------- Varitas: cada una tiene su propia cabeza y su propio mango ----------
## Cabezas: puntos (x hacia el lado, y hacia arriba desde el final del mango) y su tono.
## c = color de la magia, l = claro, w = blanco, d = oscuro, o = oro, n = negro, p = madera
const MARGEN_VARA := 8
const CABEZAS := {
	"orbe": [[0, 0, "c"], [0, 1, "l"]],
	"cristal": [[0, 0, "c"], [-1, 1, "c"], [0, 1, "l"], [1, 1, "c"], [0, 2, "w"]],
	"llama": [[0, 0, "c"], [-1, 1, "c"], [0, 1, "l"], [1, 2, "c"], [0, 2, "w"], [0, 3, "c"]],
	"rama": [[0, 0, "p"], [-1, 1, "p"], [1, 1, "p"], [-1, 2, "c"], [1, 2, "l"]],
	"rayo": [[0, 0, "c"], [1, 1, "c"], [0, 2, "l"], [1, 3, "w"]],
	"luna": [[0, 0, "c"], [-1, 1, "c"], [-1, 2, "c"], [0, 3, "l"], [1, 0, "d"]],
	"espiral": [[0, 0, "c"], [1, 1, "c"], [0, 2, "l"], [-1, 1, "c"], [0, 1, "w"]],
	"estrella": [[0, 0, "c"], [-1, 1, "c"], [0, 1, "w"], [1, 1, "c"], [0, 2, "c"]],
	"piedra": [[0, 0, "d"], [1, 0, "c"], [0, 1, "c"], [1, 1, "l"]],
	"gota": [[0, 0, "c"], [-1, 1, "c"], [0, 1, "l"], [1, 1, "c"], [0, 2, "c"]],
	"engranaje": [[-1, 0, "o"], [1, 0, "o"], [0, 1, "w"], [-1, 2, "o"], [1, 2, "o"], [0, 3, "c"]],
	# Magic Canes: más grandes y con adornos
	"alas": [[0, 0, "o"], [-2, 1, "l"], [-1, 1, "c"], [0, 1, "w"], [1, 1, "c"], [2, 1, "l"], [0, 2, "c"], [0, 3, "w"]],
	"reloj": [[-1, 0, "o"], [0, 0, "o"], [1, 0, "o"], [0, 1, "c"], [-1, 2, "l"], [0, 2, "w"], [1, 2, "l"], [-1, 3, "o"], [0, 3, "o"], [1, 3, "o"]],
	"eclipse": [[0, 0, "d"], [-1, 1, "c"], [1, 1, "n"], [-1, 2, "c"], [1, 2, "n"], [0, 3, "l"], [0, 1, "n"], [0, 2, "n"]],
	"brasa": [[-1, 0, "n"], [0, 0, "c"], [1, 0, "n"], [-1, 1, "c"], [0, 1, "w"], [1, 1, "c"], [0, 2, "l"], [-1, 3, "c"], [1, 3, "c"]],
	"galerna": [[0, 0, "c"], [1, 1, "l"], [0, 2, "c"], [-1, 2, "l"], [-1, 3, "w"], [1, 3, "c"]],
	"bastion": [[-1, 0, "d"], [0, 0, "c"], [1, 0, "d"], [-1, 1, "c"], [0, 1, "l"], [1, 1, "c"], [-1, 2, "d"], [1, 2, "d"]],
	"pulso": [[0, 0, "c"], [-2, 1, "c"], [2, 1, "c"], [0, 1, "w"], [-1, 2, "l"], [1, 2, "l"], [0, 3, "c"]],
	"sol": [[0, 0, "o"], [-1, 1, "c"], [0, 1, "w"], [1, 1, "c"], [0, 2, "c"], [-2, 1, "o"], [2, 1, "o"], [0, 3, "o"]],
	"guadana": [[0, 0, "c"], [0, 1, "c"], [0, 2, "c"], [1, 3, "c"], [2, 3, "l"], [3, 2, "w"]],
	"vortice": [[0, 0, "c"], [1, 0, "c"], [1, 1, "l"], [0, 2, "c"], [-1, 1, "c"], [-1, 2, "l"], [0, 1, "n"]],
	"arbol": [[0, 0, "p"], [-1, 1, "p"], [1, 1, "p"], [-2, 2, "c"], [-1, 2, "l"], [1, 2, "l"], [2, 2, "c"], [0, 3, "c"]],
	"relampago": [[0, 0, "c"], [1, 1, "w"], [0, 2, "c"], [1, 3, "l"], [0, 4, "w"]],
	"espejo": [[-1, 0, "o"], [1, 0, "o"], [-1, 1, "l"], [0, 1, "w"], [1, 1, "l"], [-1, 2, "o"], [0, 2, "c"], [1, 2, "o"]],
	"lanza": [[-1, 0, "d"], [0, 0, "c"], [1, 0, "d"], [0, 1, "l"], [0, 2, "w"]],
	"corona": [[-1, 0, "o"], [0, 0, "o"], [1, 0, "o"], [-1, 1, "o"], [0, 1, "c"], [1, 1, "o"], [-1, 2, "w"], [1, 2, "w"], [0, 2, "o"]],
	# los Visionarios Divinos: un anillo de oro con una piedra
	"visionario": [[-1, 0, "o"], [1, 0, "o"], [-1, 1, "o"], [0, 1, "c"], [1, 1, "o"], [0, 2, "o"], [0, 3, "w"]],
	# varas malditas: retorcidas, con una grieta y una luz que no debería estar ahí
	"ojo": [[-1, 0, "n"], [0, 0, "n"], [1, 0, "n"], [-1, 1, "n"], [0, 1, "c"], [1, 1, "n"], [0, 2, "n"]],
	"garra": [[0, 0, "n"], [-1, 1, "n"], [1, 1, "n"], [-1, 2, "c"], [1, 2, "c"], [0, 1, "c"]],
	"craneo": [[-1, 0, "w"], [0, 0, "n"], [1, 0, "w"], [-1, 1, "w"], [0, 1, "w"], [1, 1, "w"], [0, 2, "c"]],
	"espina": [[0, 0, "n"], [-1, 1, "c"], [0, 1, "n"], [1, 2, "c"], [0, 2, "n"], [0, 3, "c"]],
	# la del villano: un fragmento partido que flota sobre un mango roto
	"prohibida": [[0, 0, "n"], [-1, 1, "c"], [1, 1, "n"], [0, 2, "w"], [-1, 3, "n"], [1, 3, "c"], [0, 4, "c"], [2, 2, "l"]],
}
## Las 15 Magic Canes, en el orden de Mundo.VARAS: [cabeza, mango]
const CANES := [["alas", "anillos"], ["reloj", "anillos"], ["eclipse", "oscuro"], ["brasa", "retorcido"], ["galerna", "liso"],
	["bastion", "grueso"], ["pulso", "anillos"], ["sol", "anillos"], ["guadana", "oscuro"], ["vortice", "retorcido"],
	["arbol", "nudoso"], ["relampago", "liso"], ["espejo", "anillos"], ["lanza", "grueso"], ["corona", "anillos"]]
## La forma de la varita según la magia de quien la lleva
const POR_MAGIA := {"Escarcha": "cristal", "Raíces": "rama", "Sombra": "luna", "Trueno": "rayo", "Fuego": "llama",
	"Viento": "espiral", "Arena": "piedra", "Marea": "espiral", "Luz": "estrella", "Piedra": "piedra", "Espejo": "cristal",
	"Gravedad": "piedra", "Veneno": "gota", "Sueños": "luna", "Metal": "cristal", "Tiempo": "engranaje", "Vacío": "luna",
	"Sangre": "gota", "Almas": "gota", "Nacimiento de Estrellas": "estrella", "Voz del Origen": "estrella", "Reloj del Mundo": "engranaje"}
const MALDITAS := ["ojo", "garra", "craneo", "espina", "garra", "ojo", "espina", "craneo"]

## Qué varita es: [cabeza, mango, color, largo extra]
func forma_varita(extra: Dictionary) -> Array:
	var es_cane := extra.has("vara")
	var vc: Color = extra["vara"] if es_cane else extra["varita"]
	var est := str(extra.get("estilo_vara", ""))
	if est == "prohibida":
		return ["prohibida", "roto", vc, 3]
	if est == "visionario":
		return ["visionario", "anillos", vc, 2]
	if est.begins_with("maldita"):
		return [MALDITAS[int(est.substr(7)) % MALDITAS.size()], "retorcido", vc, 2]
	if es_cane:
		for i in Mundo.VARAS.size():
			if Color(Mundo.VARAS[i][6]).is_equal_approx(vc):
				return [CANES[i][0], CANES[i][1], vc, 3]
		return ["alas", "anillos", vc, 3]
	if est != "" and CABEZAS.has(est):
		return [est, "liso", vc, 0]
	for m in Mundo.MAGIAS:
		if Color(m[3]).is_equal_approx(vc):
			return [POR_MAGIA.get(m[0], "orbe"), "liso", vc, 0]
	return ["orbe", "liso", vc, 0]

## Dónde queda la punta de la varita, contada desde los pies del dibujo (en píxeles del dibujo, x hacia donde mira).
## Sirve para que la magia de las escenas salga justo de la varita.
func punta_varita(extra: Dictionary, pose := "magia") -> Vector2:
	var f := forma_varita(extra)
	var alto := 0
	for q in CABEZAS.get(f[0], CABEZAS["orbe"]):
		alto = maxi(alto, int(q[1]))
	var ancho := 24 + MARGEN_VARA * 2
	if pose == "magia":
		var mano := _mano("magia", 1, 0, 0) + Vector2i(MARGEN_VARA, 0)
		var largo := 3 + mini(int(f[3]), 1)
		return Vector2(mano.x + 1 + largo + alto + 0.5 - ancho / 2.0, mano.y + 0.5 - 32)
	var m2 := _mano(pose, 0, 0, 0) + Vector2i(MARGEN_VARA, 0)
	return Vector2(m2.x + 1.5 - ancho / 2.0, m2.y + 1 - (5 + int(f[3])) - alto - 32)

func _tono(k: String, vc: Color) -> Color:
	match k:
		"l": return vc.lightened(0.45)
		"w": return Color.WHITE
		"d": return vc.darkened(0.45)
		"o": return Color("#ffd24a")
		"n": return Color("#1a0e22")
		"p": return Color("#7a5236")
	return vc

## Dibuja la varita. De pie apunta hacia arriba; al lanzar magia, hacia delante (y la cabeza queda en la punta)
func _varita(img: Image, mano: Vector2i, adelante: bool, extra: Dictionary) -> void:
	var f := forma_varita(extra)
	var cab: Array = CABEZAS.get(f[0], CABEZAS["orbe"])
	var mango: String = f[1]
	var vc: Color = f[2]
	var largo: int = (3 + mini(int(f[3]), 1)) if adelante else (5 + int(f[3]))
	var madera := Color("#7a5236")
	match mango:
		"oscuro", "roto": madera = Color("#2a1a30")
		"grueso": madera = Color("#5a3a22")
		"anillos", "liso": madera = Color("#6a4428") if f[3] > 0 else madera
		"retorcido", "nudoso": madera = Color("#4a3020")
	# a: a lo largo del mango, b: de lado. Pinta un punto en esas coordenadas.
	var punto := func(a: int, b: int, c: Color) -> void:
		if adelante:
			_p(img, mano.x + 1 + a, mano.y - b, c)
		else:
			_p(img, mano.x + 1 + b, mano.y + 1 - a, c)
	for a in largo:
		var c := madera
		var b := 0
		match mango:
			"anillos":
				if a % 3 == 2: c = Color("#ffd24a")
			"retorcido":
				b = 1 if a % 4 == 2 else 0
				if a % 2 == 1: c = madera.lightened(0.2)
			"nudoso":
				if a % 3 == 1: punto.call(a, -1, madera)
			"grueso":
				punto.call(a, 1 if adelante else -1, madera.darkened(0.2))
			"roto":
				if a == largo / 2: continue  # el mango está partido: la cabeza flota
				if a % 2 == 0: c = Color("#6020a0")
		punto.call(a, b, c)
	for q in cab:
		var col := _tono(q[2], vc)
		if q[2] == "c" and mango == "roto" and (q[1] % 2 == 1):
			col = vc.lightened(0.2)
		punto.call(largo + int(q[1]), int(q[0]), col)

## Dónde queda la mano de delante en cada pose (para poner la varita)
func _mano(pose: String, dx: int, dy: int, fase: int) -> Vector2i:
	match pose:
		"golpe1": return Vector2i(22 + dx, 14 + dy)
		"magia": return Vector2i(20 + dx, 14 + dy)
		"golpe2": return Vector2i(14 + dx, 19 + dy)
		"golpe3", "patada", "frontal", "giro", "rodilla": return Vector2i(11, 16)
		"alta": return Vector2i(7 + dx, 15 + dy)
		"gancho": return Vector2i(16 + dx, 7 + dy)
		"embestida": return Vector2i(17 + dx, 16 + dy)
		"pisoton": return Vector2i(16 + dx, 6 + dy)
		"victoria": return Vector2i(15 + dx, 4 + dy)
		"dolor": return Vector2i(15 + dx, 9 + dy)
		"salto": return Vector2i(18, 11 + dy)
	var sw: int = [-1, 0, 1, 0][fase % 4] if pose == "camina" else 0
	return Vector2i(14 + dx + sw, 20 + dy)

## Retrato grande (48 x 48) para los diálogos
func retrato(ap: Dictionary, ropa: Color, adorno: Color, extra: Dictionary = {}) -> ImageTexture:
	var clave := "ret|%s|%s|%s|%s" % [_k(ap), ropa.to_html(), adorno.to_html(), str(extra)]
	if cache.has(clave):
		return cache[clave]
	var img := _img(48, 48)
	var piel := Color(Mundo.PIELES[ap.get("piel", 0)][1])
	var pelo := Color(Mundo.PELOS[ap.get("pelo", 0)][1])
	var ojo := Color(Mundo.OJOS[ap.get("ojos", 0)][1])
	var peinado: int = ap.get("peinado", 0)
	var fem: bool = ap.get("genero", "M") == "F"
	var acc: int = ap.get("accesorio", 0) if not extra.has("capucha") else 0
	var estilo: int = ap.get("estilo", 0)
	# pelo de atrás
	if not extra.has("capucha"):
		if peinado == 1:
			_r(img, 11, 12, 26, 30, pelo.darkened(0.15))
		elif peinado == 2:
			_r(img, 34, 14, 7, 22, pelo.darkened(0.15))
		elif peinado == 6:
			_r(img, 6, 15, 6, 20, pelo.darkened(0.15))
			_r(img, 36, 15, 6, 20, pelo.darkened(0.15))
			_r(img, 7, 15, 4, 2, adorno)
			_r(img, 37, 15, 4, 2, adorno)
	if extra.has("capa"):
		_r(img, 2, 34, 44, 14, extra["capa"])
	elif estilo == 1:
		_r(img, 3, 35, 42, 13, ropa.darkened(0.45))
	# hombros: anchos en los chicos, estrechos en las chicas
	var hx0 := 9 if fem else 4
	_r(img, hx0, 38, 48 - hx0 * 2, 10, ropa)
	_r(img, hx0, 38, 6, 10, ropa.darkened(0.3))
	_r(img, 18, 37, 12, 3, adorno)
	match estilo:
		2:
			_r(img, 19, 39, 10, 9, Color("#ece4d4"))
			_r(img, 23, 41, 2, 2, adorno)
			_r(img, 23, 45, 2, 2, adorno)
		3:
			_r(img, 14, 33, 6, 7, ropa.darkened(0.2))
			_r(img, 28, 33, 6, 7, ropa.darkened(0.2))
			_r(img, 22, 40, 4, 8, adorno.darkened(0.2))
		_:
			_r(img, 22, 40, 4, 8, adorno.darkened(0.2))
	if estilo == 1 and not extra.has("capa"):
		_r(img, 22, 37, 4, 3, Color("#ffd040"))
	if extra.has("insignia"):
		_r(img, 32, 41, 3, 3, extra["insignia"])
	# 0.8.6 · Capa de viaje (de incógnito): el manto marrón tapa los hombros y el uniforme,
	# con la capucha caída alrededor del cuello y un broche de latón
	if extra.has("viajero"):
		var cm := Color("#7a5434")
		var cmo := Color("#4e321c")
		var cmc := Color("#9a7048")
		for j in range(33, 48):
			var a: int = max(14 - (j - 33) * 3, 0)
			_r(img, a, j, 48 - a * 2, 1, cm)
		_r(img, 1, 42, 8, 6, cmo)
		_r(img, 39, 42, 8, 6, cmo)
		# la capucha caída: un rollo de tela grueso alrededor del cuello
		_r(img, 14, 31, 20, 5, cmc)
		_r(img, 14, 35, 20, 1, cmo)
		_r(img, 12, 33, 3, 4, cmo)
		_r(img, 33, 33, 3, 4, cmo)
		# la abertura de delante, con el broche
		_r(img, 23, 37, 2, 11, cmo)
		_r(img, 22, 37, 4, 3, Color("#e0b030"))
		_p(img, 23, 38, Color("#fff0a0"))
		# costuras
		for k in 5:
			_p(img, 8 + k * 8, 44, cmo)
	# cuello y cara
	_r(img, 20, 31, 8, 7, piel.darkened(0.15))
	_elipse(img, 24, 23, 10, 12, piel)
	if not fem:
		# mandíbula más cuadrada
		_r(img, 16, 27, 16, 6, piel)
		_r(img, 18, 33, 12, 1, piel.darkened(0.12))
	_r(img, 14, 22, 2, 6, piel.darkened(0.1))
	# ojos
	if extra.has("mascara"):
		_r(img, 14, 24, 20, 10, extra["mascara"])
		_r(img, 18, 21, 3, 2, Color("#ff3050"))
		_r(img, 27, 21, 3, 2, Color("#ff3050"))
	else:
		# expresión: "feliz", "enfado", "triste", "sorpresa" o normal
		var expr: String = extra.get("expr", "enfado" if extra.has("enfadado") else "")
		var cerrados: bool = extra.has("cerrados")   # parpadeo
		var habla: bool = extra.has("habla")         # boca abierta al hablar
		# cuánto suben (-) o bajan (+) las cejas: [lado de fuera, lado de dentro]
		var cejas: Array = {"enfado": [-1, 1], "triste": [1, -1], "sorpresa": [-2, -2], "feliz": [-1, -1]}.get(expr, [0, 0])
		var ceja_col := pelo.darkened(0.35)
		for ox in [17, 27]:
			var izq: bool = ox < 24
			if cerrados:
				_r(img, ox, 23, 4, 1, BORDE)
				if fem:
					_p(img, ox + (4 if not izq else -1), 22, BORDE)
			else:
				var ey := 21
				var eh := 3
				if expr == "sorpresa":
					ey = 20; eh = 4
				elif expr == "feliz":
					ey = 22; eh = 2
				_r(img, ox, ey, 4, eh, Color.WHITE)
				_r(img, ox + 1, ey, 2, eh, ojo)
				_p(img, ox + 1, ey, ojo.lightened(0.5))
				if fem:
					_r(img, ox, ey - 1, 4, 1, BORDE)
					_p(img, ox + (4 if not izq else -1), ey - 1, BORDE)
			# cejas en dos mitades, para que se inclinen según la expresión
			var cx0: int = ox - 1 if not fem else ox
			var cw: int = 5 if not fem else 4
			var ch: int = 2 if not fem else 1
			var mitad: int = cw / 2
			var fuera_dy: int = cejas[0]
			var dentro_dy: int = cejas[1]
			if izq:
				_r(img, cx0, 18 + fuera_dy, mitad, ch, ceja_col)
				_r(img, cx0 + mitad, 18 + dentro_dy, cw - mitad, ch, ceja_col)
			else:
				_r(img, cx0, 18 + dentro_dy, cw - mitad, ch, ceja_col)
				_r(img, cx0 + cw - mitad, 18 + fuera_dy, mitad, ch, ceja_col)
		if (fem or expr == "feliz") and (lineas_de(ap) == 0 or not LINEAS_EN_CARA):
			# el rubor solo si no tiene líneas (si no, taparía las líneas de la mejilla)
			_r(img, 15, 27, 3, 1, Color(1, 0.45, 0.5, 0.6))
			_r(img, 30, 27, 3, 1, Color(1, 0.45, 0.5, 0.6))
		# las líneas en la mejilla, bajo el ojo derecho
		_marcas_cara(img, 0, 0, ap, piel, true)
		if expr == "triste" and not cerrados:
			_r(img, 18, 25, 1, 2, Color("#9ad0ff"))
		_r(img, 23, 26, 2, 1, piel.darkened(0.25))
		# boca
		var labio: Color = piel.darkened(0.35) if not fem else Color("#c05060")
		var dentro := Color("#4a1a24")
		if expr == "sorpresa":
			_r(img, 22, 29, 4, 3, dentro)
			_r(img, 23, 31, 2, 1, Color("#c05060"))
		elif habla:
			var ancho: int = 6 if expr == "feliz" else 4
			_r(img, 24 - ancho / 2, 30, ancho, 2, dentro)
			_r(img, 23, 31, 2, 1, Color("#c05060"))
		elif expr == "feliz":
			_r(img, 22, 31, 4, 1, labio)
			_p(img, 21, 30, labio)
			_p(img, 26, 30, labio)
		elif expr == "enfado" or expr == "triste":
			_r(img, 22, 30, 4, 1, labio)
			_p(img, 21, 31, labio)
			_p(img, 26, 31, labio)
		else:
			_r(img, 22, 30, 4, 1, labio)
			if fem:
				_r(img, 23, 31, 2, 1, Color("#d06a78"))
		match acc:
			2: # gafas
				for ox in [17, 27]:
					_r(img, ox - 1, 20, 6, 1, Color("#2a2a3a"))
					_r(img, ox - 1, 24, 6, 1, Color("#2a2a3a"))
					_r(img, ox - 1, 20, 1, 5, Color("#2a2a3a"))
					_r(img, ox + 4, 20, 1, 5, Color("#2a2a3a"))
				_r(img, 22, 22, 4, 1, Color("#2a2a3a"))
			3: # aretes
				_r(img, 13, 27, 2, 3, Color("#ffd040"))
				_r(img, 33, 27, 2, 3, Color("#ffd040"))
			6: # cicatriz
				_linea(img, Vector2(29, 17), Vector2(31, 28), Color("#a04040"))
			7: # pecas
				for q in [[17, 26], [19, 27], [28, 26], [30, 27], [18, 28], [29, 28]]:
					_p(img, q[0], q[1], piel.darkened(0.3))
	# 0.9.2 · los adultos con barba también la llevan en el retrato (igual que en el muñeco)
	if ap.get("adulto", false) and not extra.has("mascara") and not fem and int(ap.get("pelo", 0)) % 2 == 0:
		var barba: Color = pelo.darkened(0.15)
		_r(img, 16, 28, 16, 4, barba)
		_r(img, 18, 32, 12, 3, barba)
		_r(img, 21, 35, 6, 2, barba)
		_r(img, 22, 30, 4, 1, piel.darkened(0.35))
	# pelo / capucha
	if extra.has("capucha"):
		var cap: Color = extra["capucha"]
		# 0.9.2 · un borde más claro para que se vea la forma de la cabeza
		_elipse(img, 24, 16, 15, 11, cap.lightened(0.35))
		_r(img, 9, 17, 7, 23, cap.lightened(0.35))
		_r(img, 32, 17, 7, 23, cap.lightened(0.35))
		_elipse(img, 24, 17, 14, 10, cap)
		_r(img, 10, 17, 5, 22, cap)
		_r(img, 33, 17, 5, 22, cap)
		if extra.has("mascara"):
			# la cara en sombra dentro de la capucha, con los ojos rojos encendidos
			_elipse(img, 24, 25, 9, 10, extra["mascara"])
			_r(img, 18, 23, 4, 2, Color("#ff3050"))
			_r(img, 27, 23, 4, 2, Color("#ff3050"))
			_p(img, 19, 23, Color("#ffc0c8"))
			_p(img, 28, 23, Color("#ffc0c8"))
	elif peinado == 7:
		_elipse(img, 24, 14, 11, 5, pelo.darkened(0.1))
		_r(img, 14, 14, 2, 5, pelo.darkened(0.1))
	else:
		_elipse(img, 24, 14, 12, 7, pelo)
		_r(img, 13, 13, 4, 12 if not fem else 17, pelo)
		_r(img, 31, 13, 4, 10 if not fem else 16, pelo)
		_r(img, 16, 14, 16, 3, pelo)
		_r(img, 18, 9, 10, 2, pelo.lightened(0.2))
		match peinado:
			4:
				_elipse(img, 24, 5, 6, 5, pelo)
				_r(img, 21, 3, 4, 2, pelo.lightened(0.2))
				_r(img, 19, 8, 10, 1, adorno)
			5:
				for k in 6:
					_r(img, 32 + (k % 2), 22 + k * 4, 5, 3, pelo if k % 2 == 0 else pelo.darkened(0.15))
				_r(img, 33, 46, 3, 2, adorno)
			8:
				_r(img, 15, 14, 18, 4, pelo)
				for k in 5:
					_r(img, 16 + k * 4, 18, 2, 2, pelo)
			0:
				_r(img, 26, 16, 6, 2, pelo)
			1:
				_r(img, 12, 16, 4, 24, pelo)
				_r(img, 32, 16, 4, 24, pelo)
			2:
				_r(img, 22, 7, 4, 2, adorno)
			3:
				for k in 6:
					_r(img, 13 + k * 4, 4 + (k % 2) * 2, 3, 5, pelo)
	if not extra.has("capucha"):
		match acc:
			1: # cinta
				_r(img, 12, 14, 24, 3, adorno)
				_r(img, 9, 16, 4, 6, adorno.darkened(0.2))
			4: # flor
				_elipse(img, 33, 10, 4, 4, Color("#ff7aa8"))
				_r(img, 32, 9, 2, 2, Color("#ffe060"))
			5: # bufanda
				_r(img, 12, 33, 24, 6, adorno)
				_r(img, 30, 37, 5, 10, adorno.darkened(0.15))
			8: # diadema
				_r(img, 16, 9, 16, 2, Color("#ffd040"))
				_r(img, 23, 6, 2, 3, Color("#7af0ff"))
	if extra.has("sombrero"):
		var so: Color = extra["sombrero"]
		_r(img, 6, 12, 36, 3, so)
		_r(img, 13, 2, 22, 10, so)
		_r(img, 13, 9, 22, 2, adorno)
	if extra.has("corona"):
		var co: Color = extra["corona"]
		_r(img, 15, 6, 18, 3, co)
		for k in 4:
			_r(img, 15 + k * 5, 3, 3, 3, co)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## El caballo del examen
func caballo() -> ImageTexture:
	if cache.has("caballo"):
		return cache["caballo"]
	var filas := [
		"..........mm............",
		".........mmmm...........",
		"........mmmmmww.........",
		".......mmmmmwwww........",
		"......mmmmmwwwwww.......",
		".....mmmmmwwwwwwww......",
		"....mmmmmwwwwweewww.....",
		"....mmmmwwwwwwwewwww....",
		"...mmmmwwwwwwwwwwwwww...",
		"...mmmwwwwwwwwwwwwwwww..",
		"..mmmmwwwwwwwwwwwwwwwww.",
		"..mmmwwwwwswwwwwwwwwwwww",
		".mmmmwwwwss..swwwwwwwnww",
		".mmmwwwwss....swwwwwwwww",
		".mmmwwwss......sswwwwwws",
		"mmmmwwss.........ssssss.",
		"mmmwwwss................",
		"mmmwwwws................",
		"mmwwwwws................",
		"mmwwwwwws...............",
		"mwwwwwwwws..............",
		"mwwwwwwwwws.............",
	]
	var img := _matriz(filas, {"m": Color("#7a4fd0"), "w": Color("#efe6d6"), "s": Color("#c2b29a"), "e": Color("#40d0ff"), "n": Color("#3a2a2a")}, 2)
	_contorno(img)
	var t := _tex(img)
	cache["caballo"] = t
	return t

# =========================================================
# MONSTRUOS
# =========================================================
func gelatina(color: Color, fase: int) -> ImageTexture:
	fase = posmod(fase, 4)
	var clave := "gel|%s|%d" % [color.to_html(), fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(24, 20)
	var aplast: int = [0, 1, 2, 1][fase % 4]
	var ry := 7.0 - aplast
	var rx := 9.0 + aplast
	_elipse(img, 12, 19 - ry, rx, ry, color)
	_elipse(img, 12, 19 - ry + 2, rx - 1, ry - 2, color.darkened(0.15))
	_elipse(img, 9, 19 - ry * 1.5, 2, 1.5, color.lightened(0.5))
	_r(img, 13, int(19 - ry) - 1, 2, 3, Color.WHITE)
	_r(img, 17, int(19 - ry) - 1, 2, 3, Color.WHITE)
	_p(img, 14, int(19 - ry), BORDE)
	_p(img, 18, int(19 - ry), BORDE)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

func diablillo(fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "diab|%d" % fase
	if cache.has(clave):
		return cache[clave]
	var alas_arriba := [
		"ww..h......h..ww",
		"www.hh....hh.www",
		"wwww.bbbbbb.wwww",
		".www.bbbbbbb.ww.",
		"..w.bbbbbebbe...",
	]
	var alas_abajo := [
		"....h......h....",
		"....hh....hh....",
		".....bbbbbb.....",
		"....bbbbbbbb....",
		"....bbbbbebbe...",
	]
	var resto := [
		"ww..bbbbbbbbb.ww",
		"wwwwbbbbbmmmbwww",
		".wwwbbbbbbbbbww.",
		"..w.dbbbbbbbd.w.",
		"....dbbbbbbbd...",
		".....bbbbbbb....",
		".....bb...bb....",
		"....dd....dd...t",
		"..............tt",
	]
	var filas: Array = (alas_arriba if fase % 2 == 0 else alas_abajo) + resto
	var img := _matriz(filas, {"b": Color("#d0405a"), "d": Color("#8a2040"), "h": Color("#f0e0c0"), "e": Color("#ffe040"), "w": Color("#5a2a70"), "m": Color("#2a0a10"), "t": Color("#d0405a")})
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## v0.7.12 · El animal mágico: pequeño, de pelo claro, ojos grandes y una cola de luz que termina en estrella.
## Flota a tu lado. "ataque" lo dibuja lanzándose con las orejas hacia atrás.
func mascota(fase: int, ataque: bool) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "masc|%d|%s" % [fase, ataque]
	if cache.has(clave):
		return cache[clave]
	var orejas := [
		"...o.....o......",
		"...oo...oo......",
	] if not ataque else [
		"................",
		".oo.....oo......",
	]
	var cuerpo := [
		"...bbbbbbb......",
		"..bbbbbbbbb.....",
		"..bweebweeb.....",
		"..bweebweeb.....",
		"..bbbbnbbbb..ss.",
		"...bbbbbbb..sls.",
		"..cbbbbbbbbcl...",
		"..cbbbbbbbbbc...",
		"...bbbbbbbbb....",
		"...bb.....bb....",
	] if fase == 0 else [
		"...bbbbbbb......",
		"..bbbbbbbbb.....",
		"..bweebweeb...s.",
		"..bweebweeb..sls",
		"..bbbbnbbbb...l.",
		"...bbbbbbb...l..",
		"..cbbbbbbbbcl...",
		"..cbbbbbbbbbc...",
		"...bbbbbbbbb....",
		"....bb...bb.....",
	]
	var img := _matriz(orejas + cuerpo, {"o": Color("#c8e8ff"), "b": Color("#eaf6ff"), "c": Color("#b0d8f0"), "w": Color("#1a2a48"), "e": Color("#80e0ff"), "n": Color("#ff90b0"), "l": Color("#a0f0ff"), "s": Color("#fff8a0")})
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Goblin: pequeño, verde, orejas puntiagudas y una daga. pose: "quieto", "camina" o "ataque"
## v0.8.2 · Los soldados de Aurenmark: casco de acero con cresta (morrión), jubón azul noche
## (el color de su bandera inventada) con una franja de oro y calzas oscuras. El lancero lleva una pica larga;
## el ballestero, una ballesta que dispara virotes.
func soldado(tipo: String, pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "soldado|%s|%s|%d" % [tipo, pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(34, 30)
	var acero := Color("#c8ccd8")
	var acero_o := Color("#7a8090")
	var piel := Color("#e0a878")
	var rojo := Color("#2a3a7a")    # 0.8.3 · azul noche de Aurenmark (antes rojo)
	var rojo_o := Color("#1a2450")
	var oro := Color("#e0b030")
	var calza := Color("#2a2a3a")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var bx := 11   # donde empieza el cuerpo
	# piernas y botas
	_r(img, bx + 2 - paso, 22, 3, 6, calza)
	_r(img, bx + 7 + paso, 22, 3, 6, calza)
	_r(img, bx + 1 - paso, 27, 4, 2, Color("#4a2e1e"))
	_r(img, bx + 6 + paso, 27, 4, 2, Color("#4a2e1e"))
	# jubón rojo con la franja de oro y el cinturón
	_r(img, bx + 1, 13, 10, 10, rojo)
	_r(img, bx + 1, 13, 2, 10, rojo_o)
	_r(img, bx + 5, 13, 2, 9, oro)
	_r(img, bx + 1, 20, 10, 1, Color("#3a2418"))
	_r(img, bx, 21, 12, 2, rojo_o)
	# gorguera blanca al cuello
	_r(img, bx + 2, 12, 8, 1, Color("#f4efe4"))
	# cara
	_r(img, bx + 3, 7, 7, 5, piel)
	_p(img, bx + 8, 9, BORDE)
	_r(img, bx + 6, 11, 3, 1, Color("#6a3a2a"))
	# morrión: casco con ala curva y cresta
	_r(img, bx + 2, 4, 9, 3, acero)
	_r(img, bx, 7, 13, 1, acero)
	_p(img, bx - 1, 6, acero)
	_p(img, bx + 13, 6, acero)
	_r(img, bx + 4, 1, 5, 3, acero)
	_r(img, bx + 5, 0, 3, 1, acero_o)
	_r(img, bx + 2, 6, 9, 1, acero_o)
	if tipo == "lancero":
		if pose == "ataque":
			# estocada: la pica sale hacia delante
			_r(img, bx + 9, 15, 4, 2, piel)
			_r(img, bx - 4, 15, 36, 1, Color("#7a5230"))
			_r(img, 31, 14, 3, 3, acero)
			_p(img, 33, 15, Color.WHITE)
		else:
			# la pica en alto, apoyada en el suelo
			_r(img, bx + 10, 14, 2, 4, piel)
			_r(img, bx + 12, 2, 1, 27, Color("#7a5230"))
			_r(img, bx + 11, 0, 3, 3, acero)
			_r(img, bx + 11, 3, 3, 1, rojo)
	else:
		# ballestero: la ballesta a la altura del pecho
		var adelante := 2 if pose in ["ataque", "magia"] else 0
		_r(img, bx + 8, 15, 4, 2, piel)
		_r(img, bx + 10 + adelante, 15, 9, 2, Color("#6a4226"))
		_r(img, bx + 17 + adelante, 11, 1, 10, Color("#4a3020"))
		_r(img, bx + 16 + adelante, 11, 1, 2, Color("#4a3020"))
		_r(img, bx + 16 + adelante, 19, 1, 2, Color("#4a3020"))
		if pose != "magia":
			_r(img, bx + 12 + adelante, 14, 6, 1, acero)
		# aljaba con virotes a la espalda
		_r(img, bx - 1, 12, 2, 8, Color("#5a3a22"))
		_p(img, bx - 1, 11, Color("#e8e0c8"))
		_p(img, bx, 10, Color("#e8e0c8"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## 0.8.3 · La gente de Valderach que sirve al villano: mineros y honderos de las montañas.
## Llevan gorro de lana verde pino (el color de su bandera inventada) y abrigo de cuero.
## El minero: casco con farol y un pico pesado. El hondero: una honda que lanza piedras.
func montanes(tipo: String, pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "montanes|%s|%s|%d" % [tipo, pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(34, 30)
	var piel := Color("#e8b890")
	var verde := Color("#1e5a3a")
	var verde_o := Color("#133a26")
	var cuero := Color("#7a5232")
	var cuero_o := Color("#4e321e")
	var lana := Color("#eef2f6")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var bx := 11
	# piernas con polainas y botas de montaña
	_r(img, bx + 2 - paso, 22, 3, 6, Color("#3a3a44"))
	_r(img, bx + 7 + paso, 22, 3, 6, Color("#3a3a44"))
	_r(img, bx + 1 - paso, 26, 4, 3, cuero_o)
	_r(img, bx + 6 + paso, 26, 4, 3, cuero_o)
	# abrigo de cuero con cuello de lana y cinturón
	_r(img, bx + 1, 13, 10, 10, cuero)
	_r(img, bx + 1, 13, 2, 10, cuero_o)
	_r(img, bx + 2, 12, 8, 2, lana)
	_r(img, bx + 1, 19, 10, 1, Color("#2a1a10"))
	_p(img, bx + 6, 19, Color("#c8c8d0"))
	_r(img, bx, 21, 12, 2, cuero_o)
	# cara con barba (el minero) o con bufanda verde (el hondero)
	_r(img, bx + 3, 7, 7, 5, piel)
	_p(img, bx + 8, 9, BORDE)
	if tipo == "minero":
		_r(img, bx + 3, 10, 7, 2, Color("#8a5a32"))
		_p(img, bx + 9, 12, Color("#8a5a32"))
		# casco de minero con farol encendido
		_r(img, bx + 2, 4, 9, 3, Color("#c8a040"))
		_r(img, bx + 1, 7, 11, 1, Color("#9a7a30"))
		_r(img, bx + 9, 4, 3, 3, Color("#fff2a0"))
		_p(img, bx + 12, 5, Color("#fff8d0"))
		if pose == "ataque":
			# el pico baja de golpe por delante
			_r(img, bx + 9, 15, 4, 2, piel)
			_linea(img, Vector2(bx + 11, 16), Vector2(bx + 22, 22), Color("#6a4426"))
			_linea(img, Vector2(bx + 18, 25), Vector2(bx + 25, 17), Color("#9aa0ac"), 2)
		elif pose == "carga":
			# levanta el pico por encima de la cabeza
			_r(img, bx + 9, 8, 3, 6, piel)
			_linea(img, Vector2(bx + 10, 9), Vector2(bx + 4, 0), Color("#6a4426"))
			_linea(img, Vector2(bx - 1, 3), Vector2(bx + 8, 0), Color("#9aa0ac"), 2)
		else:
			# el pico al hombro
			_r(img, bx + 9, 14, 3, 3, piel)
			_linea(img, Vector2(bx + 11, 15), Vector2(bx + 2, 4), Color("#6a4426"))
			_linea(img, Vector2(bx - 1, 7), Vector2(bx + 5, 1), Color("#9aa0ac"), 2)
	else:
		# gorro de lana verde con borla blanca y bufanda
		_r(img, bx + 2, 3, 9, 4, verde)
		_r(img, bx + 2, 6, 9, 1, verde_o)
		_r(img, bx + 5, 1, 3, 2, lana)
		_r(img, bx + 2, 11, 9, 2, verde)
		_r(img, bx + 1, 13, 2, 5, verde_o)
		# la honda: gira por encima de la cabeza y suelta la piedra al atacar
		if pose in ["magia", "ataque"]:
			_r(img, bx + 9, 13, 4, 2, piel)
			_linea(img, Vector2(bx + 12, 13), Vector2(bx + 20, 9), Color("#5a3a22"))
			_r(img, bx + 20, 8, 3, 3, Color("#9a9488"))
		else:
			var giro := fase * 4
			_r(img, bx + 9, 9, 2, 5, piel)
			_linea(img, Vector2(bx + 10, 9), Vector2(bx + 6 + giro, 1), Color("#5a3a22"))
			_r(img, bx + 5 + giro, 0, 3, 2, Color("#9a9488"))
		# zurrón de piedras a la cadera
		_r(img, bx - 1, 17, 3, 4, cuero_o)
		_p(img, bx - 1, 16, Color("#9a9488"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## 0.8.4 · La gente de Isla Brumosa que sirve al villano: arponeros y lanzabrumas.
## Llevan jersey de lana gruesa color crudo y capa verde mar (el color de su bandera).
## El arponero: gorro de pescador y un arpón largo. El lanzabruma: capucha y un farol que suelta niebla.
func isleno(tipo: String, pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "isleno|%s|%s|%d" % [tipo, pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(34, 30)
	var piel := Color("#f0c8a8")
	var lana := Color("#d8ccb0")
	var lana_o := Color("#a89c80")
	var mar := Color("#1f4a4a")
	var mar_o := Color("#123030")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var bx := 11
	# piernas y botas altas de goma
	_r(img, bx + 2 - paso, 22, 3, 6, Color("#3a3a44"))
	_r(img, bx + 7 + paso, 22, 3, 6, Color("#3a3a44"))
	_r(img, bx + 1 - paso, 25, 4, 4, Color("#2a3a30"))
	_r(img, bx + 6 + paso, 25, 4, 4, Color("#2a3a30"))
	# jersey de lana con trenzas y la capa verde mar a la espalda
	_r(img, bx - 1, 13, 3, 11, mar)
	_r(img, bx - 1, 22, 3, 2, mar_o)
	_r(img, bx + 1, 13, 10, 10, lana)
	for j in 4:
		_p(img, bx + 4, 14 + j * 2, lana_o)
		_p(img, bx + 8, 15 + j * 2, lana_o)
	_r(img, bx + 1, 21, 10, 2, lana_o)
	# cara con pecas
	_r(img, bx + 3, 7, 7, 5, piel)
	_p(img, bx + 8, 9, BORDE)
	_p(img, bx + 5, 10, Color("#c88a60"))
	_p(img, bx + 7, 10, Color("#c88a60"))
	if tipo == "arponero":
		# gorro de pescador y barba roja
		_r(img, bx + 2, 4, 9, 3, mar)
		_r(img, bx + 2, 6, 9, 1, mar_o)
		_r(img, bx + 3, 11, 7, 2, Color("#b05a2a"))
		var lanza := Color("#8a6a42")
		var punta := Color("#b8c0c8")
		if pose == "ataque":
			# lanza el arpón hacia delante
			_r(img, bx + 9, 15, 4, 2, piel)
			_r(img, bx - 3, 15, 34, 1, lanza)
			_r(img, 30, 14, 3, 3, punta)
			_p(img, 29, 13, punta)
			_p(img, 29, 17, punta)
		else:
			# el arpón apoyado, con un trozo de red colgando
			_r(img, bx + 10, 14, 2, 4, piel)
			_r(img, bx + 12, 1, 1, 28, lanza)
			_r(img, bx + 11, 0, 3, 2, punta)
			_p(img, bx + 10, 2, punta)
			_p(img, bx + 14, 2, punta)
			for j in 3:
				_p(img, bx + 13, 6 + j * 2, Color("#c8b890"))
				_p(img, bx + 14, 7 + j * 2, Color("#c8b890"))
	else:
		# capucha verde mar que tapa media cara
		_r(img, bx + 2, 3, 9, 5, mar)
		_r(img, bx + 1, 6, 2, 7, mar)
		_r(img, bx + 2, 7, 4, 1, mar_o)
		# un farol de hierro con luz pálida que suelta niebla
		var alto := 13 if pose in ["magia", "ataque"] else 16
		_r(img, bx + 9, alto, 3, 2, piel)
		_r(img, bx + 12, alto - 2, 4, 6, Color("#3a3a44"))
		_r(img, bx + 13, alto - 1, 2, 4, Color("#c8f0e8"))
		if pose in ["magia", "ataque"]:
			for k in 4:
				_p(img, bx + 17 + k * 2, alto - 3 + (k % 2) * 2, Color("#d8ece8"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## 0.8.6 · El retrato de un guardia de la frontera: casco y armadura del estilo de su reino,
## y una sobreveste con los colores de su bandera inventada
func retrato_guardia(ap: Dictionary, reino: String) -> ImageTexture:
	var clave := "guardia|%s|%s" % [_k(ap), reino]
	if cache.has(clave):
		return cache[clave]
	var cs: Array = Mundo.INFO_REINOS.get(reino, {}).get("bandera", ["#3a3a44", "#c8c8d0", "#888888"])
	var fondo_c := Color(cs[0])
	var dib := Color(cs[1])
	var img: Image = retrato(ap, fondo_c, dib).get_image().duplicate()
	var acero := Color("#b8bcc8")
	var acero_o := Color("#6a7080")
	var acero_c := Color("#e8ecf4")
	# armadura: hombreras redondas y peto
	_r(img, 3, 37, 42, 11, acero)
	_elipse(img, 8, 40, 6, 4, acero_c)
	_elipse(img, 40, 40, 6, 4, acero_c)
	_r(img, 3, 44, 42, 1, acero_o)
	# la sobreveste con los colores del reino y su emblema en el pecho
	_r(img, 15, 38, 18, 10, fondo_c)
	_r(img, 15, 38, 18, 1, dib)
	_r(img, 15, 38, 1, 10, dib)
	_r(img, 32, 38, 1, 10, dib)
	match reino:
		"Aurenmark":
			_elipse(img, 24, 42, 2, 2, dib)
			_r(img, 24, 45, 1, 3, dib)
		"Valderach":
			for j in 4:
				_r(img, 24 - j, 41 + j, j * 2 + 1, 1, dib)
		"Isla Brumosa":
			_r(img, 23, 40, 3, 5, dib)
			_r(img, 18, 46, 12, 1, dib)
		"Cenizal":
			for j in 4:
				_r(img, 24 - j, 41 + j, j * 2 + 1, 1, dib)
			_p(img, 24, 40, Color("#ffe080"))
		"Mareluz":
			_elipse(img, 24, 43, 3, 3, dib)
			_r(img, 23, 39, 3, 2, dib)
		_:
			_r(img, 22, 41, 4, 4, dib)
	# el casco, distinto en cada reino
	match reino:
		"Aurenmark":
			# morrión: ala curva y cresta
			_r(img, 13, 9, 22, 6, acero)
			_r(img, 9, 15, 30, 2, acero)
			_p(img, 8, 14, acero); _p(img, 39, 14, acero)
			_r(img, 20, 4, 8, 5, acero_c)
			_r(img, 21, 3, 6, 1, acero_o)
			_r(img, 13, 14, 22, 1, acero_o)
		"Valderach":
			# gorro de acero con borde de piel y una pluma verde
			_r(img, 13, 8, 22, 7, acero)
			_r(img, 11, 13, 26, 4, Color("#8a6a4a"))
			for k in 13:
				_p(img, 11 + k * 2, 13, Color("#b8946a"))
			_r(img, 33, 3, 2, 8, fondo_c.lightened(0.3))
			_r(img, 34, 2, 2, 3, fondo_c.lightened(0.45))
		"Isla Brumosa":
			# casco redondo con protector de nariz y penacho verde mar
			_elipse(img, 24, 13, 12, 7, acero)
			_r(img, 12, 14, 24, 3, acero_o)
			_r(img, 23, 15, 2, 9, acero)
			_r(img, 22, 2, 4, 6, fondo_c.lightened(0.25))
		"Cenizal":
			# yelmo con cresta de plumas rojas y naranjas
			_elipse(img, 24, 13, 12, 7, Color("#a8a0a0"))
			_r(img, 12, 15, 24, 2, Color("#6a6060"))
			for k in 9:
				_r(img, 16 + k * 2, 1 + (k % 2), 2, 8, Color("#e04020") if k % 2 == 0 else Color("#ff9040"))
		"Mareluz":
			# casco ligero con pañuelo azul y borde dorado
			_elipse(img, 24, 13, 12, 6, acero)
			_r(img, 12, 15, 24, 3, fondo_c)
			_r(img, 12, 15, 24, 1, dib)
			_r(img, 34, 15, 4, 7, fondo_c)
		_:
			_elipse(img, 24, 13, 12, 7, acero)
	var t := _tex(img)
	cache[clave] = t
	return t

## 0.8.6 · La gente de Cenizal que sirve al villano: forjadores y lanzaascuas.
## Llevan delantal de cuero, pañuelo granate al cuello (el color de su bandera) y la piel tiznada de ceniza.
## El forjador: un martillo de herrero enorme. El lanzaascuas: una pala de hierro con brasas.
func cenizano(tipo: String, pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "cenizano|%s|%s|%d" % [tipo, pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(34, 30)
	var piel := Color("#c8906a")
	var cuero := Color("#6a4028")
	var cuero_o := Color("#40261a")
	var granate := Color("#6a1a2a")
	var camisa := Color("#e8dcc8")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var bx := 11
	_r(img, bx + 2 - paso, 22, 3, 6, Color("#3a2e2a"))
	_r(img, bx + 7 + paso, 22, 3, 6, Color("#3a2e2a"))
	_r(img, bx + 1 - paso, 27, 4, 2, Color("#1a1210"))
	_r(img, bx + 6 + paso, 27, 4, 2, Color("#1a1210"))
	# camisa remangada y delantal de cuero chamuscado
	_r(img, bx + 1, 13, 10, 9, camisa)
	_r(img, bx + 3, 14, 7, 10, cuero)
	_r(img, bx + 3, 14, 1, 10, cuero_o)
	_p(img, bx + 6, 18, Color("#2a1810"))
	_p(img, bx + 8, 21, Color("#2a1810"))
	_r(img, bx + 2, 12, 8, 2, granate)
	_p(img, bx + 9, 13, granate)
	# cara tiznada, con bigote o cejas fuertes
	_r(img, bx + 3, 6, 7, 6, piel)
	_p(img, bx + 8, 8, BORDE)
	_p(img, bx + 4, 9, Color("#8a6a5a"))
	_p(img, bx + 6, 10, Color("#8a6a5a"))
	if tipo == "forjador":
		_r(img, bx + 6, 10, 4, 1, Color("#2a1a14"))
		_r(img, bx + 3, 4, 7, 2, Color("#2a1a14"))     # pelo rapado
		var mango := Color("#5a3a22")
		var hierro := Color("#4a4a52")
		if pose == "ataque":
			# el martillazo cae hacia delante
			_r(img, bx + 9, 15, 4, 2, piel)
			_linea(img, Vector2(bx + 11, 16), Vector2(bx + 20, 22), mango)
			_r(img, bx + 18, 20, 6, 7, hierro)
			_r(img, bx + 18, 20, 6, 1, Color("#8a8a92"))
			_p(img, bx + 23, 26, Color("#ff9040"))
		elif pose == "carga":
			# levanta el martillo por encima de la cabeza
			_r(img, bx + 8, 7, 3, 7, piel)
			_linea(img, Vector2(bx + 9, 8), Vector2(bx + 4, 0), mango)
			_r(img, bx - 1, 0, 7, 5, hierro)
		else:
			# el martillo apoyado en el hombro
			_r(img, bx + 9, 14, 3, 3, piel)
			_linea(img, Vector2(bx + 11, 15), Vector2(bx + 2, 5), mango)
			_r(img, bx - 2, 2, 6, 6, hierro)
			_r(img, bx - 2, 2, 6, 1, Color("#8a8a92"))
	else:
		# gorro de tela granate y una pala de hierro con brasas
		_r(img, bx + 2, 3, 9, 4, granate)
		_r(img, bx + 9, 2, 3, 2, granate)
		var alza := pose in ["magia", "ataque"]
		_r(img, bx + 9, 13 if alza else 15, 3, 2, piel)
		if alza:
			_linea(img, Vector2(bx + 11, 14), Vector2(bx + 20, 8), Color("#5a3a22"))
			_r(img, bx + 19, 5, 5, 4, Color("#4a4a52"))
			_r(img, bx + 20, 4, 3, 2, Color("#ff9040"))
			_p(img, bx + 22, 2, Color("#ffe080"))
		else:
			_linea(img, Vector2(bx + 11, 16), Vector2(bx + 18, 26), Color("#5a3a22"))
			_r(img, bx + 17, 25, 5, 3, Color("#4a4a52"))
			_r(img, bx + 18, 24, 3, 1, Color("#ff6020") if fase == 0 else Color("#ff9040"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## 0.8.7 · La gente de Mareluz que sirve al villano: corsarios y lanzadagas del puerto.
## Camisa blanca suelta, fajín azul mar (el color de su bandera) y pañuelo en la cabeza.
## El corsario: un sable curvo y rápido. El lanzadagas: un cinturón lleno de cuchillos que tira de lejos.
func mareno(tipo: String, pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "mareno|%s|%s|%d" % [tipo, pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(34, 30)
	var piel := Color("#a86a48") if tipo == "corsario" else Color("#7a4a32")
	var camisa := Color("#f4efe4")
	var azul := Color("#1a5a7a")
	var oro := Color("#f0d060")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var bx := 11
	# pantalón remangado y pies descalzos o con sandalias
	_r(img, bx + 2 - paso, 22, 3, 5, Color("#4a3a2a"))
	_r(img, bx + 7 + paso, 22, 3, 5, Color("#4a3a2a"))
	_r(img, bx + 2 - paso, 27, 3, 2, piel)
	_r(img, bx + 7 + paso, 27, 3, 2, piel)
	# camisa blanca suelta con el fajín azul
	_r(img, bx + 1, 13, 10, 9, camisa)
	_r(img, bx + 1, 13, 2, 9, Color("#c8c0b0"))
	_r(img, bx + 5, 13, 2, 3, piel)
	_r(img, bx, 19, 12, 3, azul)
	_r(img, bx - 1, 20, 2, 5, azul)
	# cara y pañuelo en la cabeza
	_r(img, bx + 3, 7, 7, 5, piel)
	_p(img, bx + 8, 9, BORDE)
	_r(img, bx + 2, 4, 9, 3, Color("#c83a3a") if tipo == "corsario" else azul)
	_r(img, bx + 1, 6, 2, 3, Color("#c83a3a") if tipo == "corsario" else azul)
	if tipo == "corsario":
		_p(img, bx + 9, 10, oro)          # un pendiente de oro
		var hoja := Color("#d0d4dc")
		if pose == "ataque":
			# el sablazo hacia delante, en arco
			_r(img, bx + 9, 15, 4, 2, piel)
			_linea(img, Vector2(bx + 13, 15), Vector2(bx + 22, 11), hoja, 2)
			_p(img, bx + 23, 10, Color.WHITE)
			_r(img, bx + 12, 14, 2, 3, oro)
		else:
			# el sable en alto, listo
			_r(img, bx + 10, 14, 2, 4, piel)
			_r(img, bx + 10, 13, 3, 2, oro)
			_linea(img, Vector2(bx + 12, 12), Vector2(bx + 16, 3), hoja, 2)
			_p(img, bx + 17, 2, hoja)
	else:
		# cinturón de cuchillos cruzado en el pecho
		_linea(img, Vector2(bx + 2, 13), Vector2(bx + 10, 20), Color("#5a3a22"))
		for k in 3:
			_p(img, bx + 4 + k * 2, 15 + k * 2, Color("#d0d4dc"))
		if pose in ["magia", "ataque"]:
			_r(img, bx + 9, 13, 5, 2, piel)
			_linea(img, Vector2(bx + 14, 13), Vector2(bx + 19, 12), Color("#d0d4dc"))
		else:
			_r(img, bx + 10, 15, 2, 4, piel)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

func goblin(pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "goblin|%s|%d" % [pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(24, 24)
	var piel := Color("#6aa84f")
	var piel_osc := Color("#3e7a30")
	var trapo := Color("#7a5a3a")
	var trapo_osc := Color("#4e3826")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	# piernas
	_r(img, 8 - paso, 19, 3, 5, piel_osc)
	_r(img, 13 + paso, 19, 3, 5, piel_osc)
	# túnica de trapo con borde roto
	_r(img, 7, 12, 10, 8, trapo)
	_r(img, 7, 18, 10, 2, trapo_osc)
	_p(img, 9, 20, trapo_osc)
	_p(img, 14, 20, trapo_osc)
	_r(img, 7, 14, 10, 1, Color("#3a2a1a"))
	# cabeza grande con orejas puntiagudas
	_r(img, 7, 4, 10, 8, piel)
	_r(img, 7, 10, 10, 2, piel_osc)
	_r(img, 3, 5, 4, 2, piel)
	_r(img, 1, 4, 2, 1, piel)
	_r(img, 17, 5, 4, 2, piel)
	_r(img, 21, 4, 2, 1, piel)
	# ojos amarillos y dientes
	_r(img, 12, 6, 2, 2, Color("#ffe040"))
	_r(img, 15, 6, 2, 2, Color("#ffe040"))
	_p(img, 13, 7, BORDE)
	_p(img, 16, 7, BORDE)
	_r(img, 12, 10, 4, 1, Color("#f0e8d0"))
	# brazo y daga
	if pose == "ataque":
		_r(img, 16, 13, 5, 2, piel)
		_r(img, 21, 12, 3, 1, Color("#d8d8e8"))
		_r(img, 20, 13, 1, 2, Color("#5a3a20"))
	else:
		_r(img, 16, 13, 2, 5, piel)
		_r(img, 17, 17, 1, 4, Color("#d8d8e8"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Orco: grande, con colmillos, armadura de cuero y un garrote
func orco(pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "orco|%s|%d" % [pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(36, 40)
	var piel := Color("#7d9a5e")
	var piel_osc := Color("#55703c")
	var cuero := Color("#5a4232")
	var hierro := Color("#8a8a98")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	# piernas gruesas y botas
	_r(img, 10 - paso, 30, 6, 8, cuero.darkened(0.3))
	_r(img, 19 + paso, 30, 6, 8, cuero.darkened(0.3))
	_r(img, 9 - paso, 37, 8, 3, BORDE)
	_r(img, 18 + paso, 37, 8, 3, BORDE)
	# cuerpo ancho con armadura
	_r(img, 7, 15, 22, 16, cuero)
	_r(img, 7, 15, 22, 3, hierro)
	_r(img, 16, 18, 4, 12, hierro.darkened(0.2))
	_r(img, 7, 28, 22, 3, Color("#3a2a20"))
	_r(img, 17, 28, 2, 3, Color("#d0a040"))
	# hombros de hierro
	_r(img, 4, 14, 6, 5, hierro)
	_r(img, 26, 14, 6, 5, hierro)
	# cabeza
	_r(img, 11, 4, 14, 11, piel)
	_r(img, 11, 12, 14, 3, piel_osc)
	_r(img, 11, 4, 14, 2, Color("#2a2a2a"))
	# cejas enfadadas y ojos rojos
	_r(img, 13, 7, 4, 1, BORDE)
	_r(img, 19, 7, 4, 1, BORDE)
	_r(img, 14, 8, 2, 2, Color("#ff4030"))
	_r(img, 20, 8, 2, 2, Color("#ff4030"))
	# colmillos
	_r(img, 13, 12, 2, 3, Color("#f4ecd8"))
	_r(img, 21, 12, 2, 3, Color("#f4ecd8"))
	# brazo con garrote
	if pose == "ataque":
		_r(img, 28, 16, 6, 4, piel)
		_r(img, 30, 2, 5, 15, Color("#7a5230"))
		_r(img, 29, 1, 7, 5, Color("#5a3a20"))
		_p(img, 30, 3, hierro)
		_p(img, 34, 4, hierro)
	else:
		_r(img, 28, 18, 5, 10, piel)
		_r(img, 30, 22, 5, 16, Color("#7a5230"))
		_r(img, 29, 32, 7, 6, Color("#5a3a20"))
	_r(img, 3, 18, 5, 10, piel)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## El Caudillo de la Grieta: un orco enorme con casco de cuernos, capa de piel y un hacha de dos manos
func caudillo(pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "caudillo|%s|%d" % [pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(48, 52)
	var piel := Color("#5e7a48")
	var piel_osc := Color("#3e5630")
	var cuero := Color("#4a3426")
	var hierro := Color("#7a7a8a")
	var hierro_cl := Color("#b0b0c0")
	var pelaje := Color("#6a5a48")
	var pintura := Color("#c02838")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var oy := 1 if (pose == "quieto" and fase == 1) else 0  # respira
	# capa de piel detrás
	_r(img, 9, 16 + oy, 26, 26, pelaje.darkened(0.25))
	for k in 6:
		_r(img, 9 + k * 4, 41 + oy + (k % 2), 3, 3, pelaje.darkened(0.35))
	# piernas
	_r(img, 15 - paso, 38, 7, 10, cuero.darkened(0.3))
	_r(img, 25 + paso, 38, 7, 10, cuero.darkened(0.3))
	_r(img, 14 - paso, 47, 9, 4, BORDE)
	_r(img, 24 + paso, 47, 9, 4, BORDE)
	# cuerpo con coraza
	_r(img, 12, 20 + oy, 24, 19, cuero)
	_r(img, 13, 21 + oy, 22, 8, hierro)
	_r(img, 13, 21 + oy, 22, 2, hierro_cl)
	_r(img, 23, 22 + oy, 2, 6, hierro.darkened(0.3))
	_r(img, 12, 34 + oy, 24, 3, Color("#2a1a14"))
	_r(img, 22, 34 + oy, 4, 3, Color("#e0b040"))  # hebilla
	# hombreras con pinchos
	_r(img, 7, 18 + oy, 9, 6, hierro)
	_r(img, 32, 18 + oy, 9, 6, hierro)
	_r(img, 8, 15 + oy, 2, 3, hierro_cl)
	_r(img, 12, 15 + oy, 2, 3, hierro_cl)
	_r(img, 34, 15 + oy, 2, 3, hierro_cl)
	_r(img, 38, 15 + oy, 2, 3, hierro_cl)
	# cabeza
	_r(img, 16, 6 + oy, 16, 13, piel)
	_r(img, 16, 15 + oy, 16, 4, piel_osc)
	# casco con cuernos
	_r(img, 15, 3 + oy, 18, 5, hierro)
	_r(img, 15, 3 + oy, 18, 1, hierro_cl)
	_r(img, 23, 7 + oy, 2, 4, hierro)
	_r(img, 11, 0 + oy, 3, 6, Color("#e8dcc0"))
	_r(img, 13, 4 + oy, 3, 2, Color("#e8dcc0"))
	_r(img, 34, 0 + oy, 3, 6, Color("#e8dcc0"))
	_r(img, 32, 4 + oy, 3, 2, Color("#e8dcc0"))
	# pintura de guerra y ojos
	_r(img, 17, 10 + oy, 14, 2, pintura)
	_r(img, 18, 10 + oy, 3, 2, Color("#ffe040"))
	_r(img, 27, 10 + oy, 3, 2, Color("#ffe040"))
	_r(img, 18, 9 + oy, 4, 1, BORDE)
	_r(img, 26, 9 + oy, 4, 1, BORDE)
	# colmillos grandes y barba trenzada
	_r(img, 18, 15 + oy, 2, 4, Color("#f4ecd8"))
	_r(img, 28, 15 + oy, 2, 4, Color("#f4ecd8"))
	_r(img, 22, 18 + oy, 4, 4, Color("#2a2a2a"))
	_p(img, 23, 22 + oy, Color("#e0b040"))
	# brazos y hacha de dos manos
	match pose:
		"carga":
			# el hacha arriba, lista para caer
			_r(img, 9, 8 + oy, 5, 12, piel)
			_r(img, 34, 8 + oy, 5, 12, piel)
			_r(img, 13, 6, 22, 3, Color("#6a4a2a"))
			_r(img, 4, 0, 10, 12, hierro)
			_r(img, 4, 0, 10, 2, hierro_cl)
			_r(img, 3, 2, 2, 8, hierro_cl)
		"ataque":
			# el hacha baja delante, golpeando el suelo
			_r(img, 34, 24 + oy, 8, 5, piel)
			_r(img, 38, 26, 3, 20, Color("#6a4a2a"))
			_r(img, 36, 40, 12, 11, hierro)
			_r(img, 36, 49, 12, 2, hierro_cl)
			_r(img, 46, 41, 2, 9, hierro_cl)
			_r(img, 6, 24 + oy, 6, 10, piel)
		_:
			# el hacha al hombro
			_r(img, 34, 22 + oy, 6, 12, piel)
			_r(img, 6, 22 + oy, 6, 12, piel)
			_r(img, 37, 6 + oy, 3, 30, Color("#6a4a2a"))
			_r(img, 39, 4 + oy, 9, 12, hierro)
			_r(img, 39, 4 + oy, 9, 2, hierro_cl)
			_r(img, 46, 6 + oy, 2, 8, hierro_cl)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## La primera mano del villano: un guerrero de armadura negra con un guantelete
## de cristal prohibido en el brazo. En su segunda fase ("abismo") el guantelete
## se come el brazo y crece, y le salen cristales de los hombros.
func mano1(pose: String, fase: int, abismo: bool) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "mano1|%s|%d|%s" % [pose, fase, abismo]
	if cache.has(clave):
		return cache[clave]
	var img := _img(52, 56)
	var piel := Color("#c08a6a")
	var piel_osc := Color("#8a5a44")
	var placa := Color("#2e2a3a")
	var placa_cl := Color("#4a4460")
	var costura := Color("#a040ff")
	var cristal := Color("#b060ff")
	var cristal_cl := Color("#e8c8ff")
	var cristal_os := Color("#5a1a9a")
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var oy := 1 if (pose == "quieto" and fase == 1) else 0
	# capa rota por detrás
	_r(img, 12, 18 + oy, 20, 26, Color("#3a1030"))
	for k in 5:
		_r(img, 12 + k * 4, 43 + oy + (k % 2) * 2, 3, 3, Color("#2a0a22"))
	# piernas con grebas
	_r(img, 17 - paso, 40, 7, 11, placa)
	_r(img, 27 + paso, 40, 7, 11, placa)
	_r(img, 17 - paso, 40, 7, 2, placa_cl)
	_r(img, 27 + paso, 40, 7, 2, placa_cl)
	_r(img, 16 - paso, 50, 9, 4, BORDE)
	_r(img, 26 + paso, 50, 9, 4, BORDE)
	# torso con coraza y costuras moradas
	_r(img, 15, 20 + oy, 22, 21, placa)
	_r(img, 16, 21 + oy, 20, 3, placa_cl)
	_r(img, 25, 24 + oy, 2, 14, costura.darkened(0.2))
	_r(img, 18, 30 + oy, 16, 1, costura.darkened(0.2))
	_r(img, 15, 37 + oy, 22, 3, Color("#1a1420"))
	_r(img, 24, 37 + oy, 4, 3, cristal)
	# hombrera izquierda (la de atrás)
	_r(img, 11, 18 + oy, 8, 6, placa_cl)
	_r(img, 11, 18 + oy, 8, 1, placa_cl.lightened(0.2))
	# brazo de atrás
	_r(img, 11, 24 + oy, 5, 12, piel_osc)
	_r(img, 11, 34 + oy, 5, 4, placa)
	# cabeza: rapada, con trenza y cicatriz
	_r(img, 19, 6 + oy, 14, 14, piel)
	_r(img, 19, 16 + oy, 14, 4, piel_osc)
	_r(img, 19, 6 + oy, 14, 3, Color("#3a2420"))
	_r(img, 16, 9 + oy, 4, 12, Color("#3a2420"))  # trenza
	_p(img, 17, 21 + oy, cristal)
	# ojos y cejas
	var ojo := Color("#ffe8d0") if not abismo else cristal_cl
	_r(img, 24, 11 + oy, 3, 1, BORDE)
	_r(img, 29, 11 + oy, 3, 1, BORDE)
	_r(img, 25, 12 + oy, 2, 2, ojo)
	_r(img, 30, 12 + oy, 2, 2, ojo)
	_p(img, 26, 13 + oy, BORDE if not abismo else cristal)
	_p(img, 31, 13 + oy, BORDE if not abismo else cristal)
	_r(img, 22, 8 + oy, 1, 8, Color("#e8c0a8"))  # cicatriz
	_r(img, 27, 17 + oy, 4, 1, Color("#5a2a2a"))
	if abismo:
		# grietas moradas en la piel y cristales en los hombros
		_p(img, 21, 14 + oy, cristal)
		_p(img, 20, 15 + oy, cristal)
		_p(img, 32, 9 + oy, cristal)
		for k in 4:
			_r(img, 10 + k * 2, 12 - k * 2 + oy, 2, 6 + k * 2, cristal if k % 2 else cristal_os)
		_p(img, 13, 8 + oy, cristal_cl)
	# el guantelete de cristal: brazo de delante
	var g := 1.0 if not abismo else 1.5
	match pose:
		"carga":
			# el puño en alto
			_r(img, 34, 10 + oy, 6, 12, placa)
			_r(img, 33, int(2 - 2 * g) + 2, int(9 * g), int(9 * g), cristal)
			_r(img, 33, 2, int(9 * g), 2, cristal_cl)
			_r(img, 33 + int(9 * g) - 2, 2, 2, int(9 * g), cristal_os)
		"ataque":
			# el puño enorme golpea hacia delante y abajo
			_r(img, 35, 24 + oy, 8, 6, placa)
			var gx := 41
			var gy := 30 if not abismo else 26
			var gw := int(10 * g)
			_r(img, gx, gy, gw, gw, cristal)
			_r(img, gx, gy, gw, 2, cristal_cl)
			_r(img, gx + gw - 2, gy, 2, gw, cristal_os)
			for k in 3:
				_r(img, gx + 2 + k * 3, gy + gw - 3, 2, 3, cristal_os)
		_:
			# el puño cerrado junto al cuerpo
			_r(img, 34, 22 + oy, 6, 10, placa)
			var gw2 := int(8 * g)
			_r(img, 35, 31 + oy, gw2, gw2, cristal)
			_r(img, 35, 31 + oy, gw2, 2, cristal_cl)
			_r(img, 35 + gw2 - 2, 31 + oy, 2, gw2, cristal_os)
	# hombrera de cristal (delante)
	_r(img, 32, 17 + oy, 9, 6, cristal if abismo else placa_cl)
	_r(img, 32, 17 + oy, 9, 1, cristal_cl if abismo else placa_cl.lightened(0.2))
	if abismo:
		_r(img, 36, 11 + oy, 2, 6, cristal)
		_r(img, 39, 13 + oy, 2, 4, cristal_os)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Sorel, la Mano Izquierda (v0.7.9): alta y delgada, pelo plateado muy largo,
## máscara de porcelana con una costura de hilo, vestido largo deshilachado y
## hilos que le cuelgan de los dedos. En su segunda forma (tejedora) la máscara
## está rota por la mitad, flota y le salen de la espalda alas hechas de hilos.
func sorel(pose: String, fase: int, tejedora: bool, sin_mascara := false) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "sorel|%s|%d|%s|%s" % [pose, fase, tejedora, sin_mascara]
	if cache.has(clave):
		return cache[clave]
	var img := _img(48, 62)
	var hilo := Color("#c890ff") if not tejedora else Color("#ff70c8")
	var hilo_cl := Color("#f0dcff") if not tejedora else Color("#ffd0ee")
	var tela := Color("#241838") if not tejedora else Color("#2c0c2c")
	var tela_cl := Color("#3c2a5c") if not tejedora else Color("#521a4a")
	var tela_os := Color("#140c22") if not tejedora else Color("#180618")
	var pelo := Color("#d8d8e8")
	var pelo_os := Color("#9a9ab8")
	var masc := Color("#f2eef6")
	var masc_os := Color("#c8c0d8")
	var piel := Color("#e8d0c8")
	var oy := 1 if (pose == "quieto" and fase == 1) else 0
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	# alas de hilos (solo la tejedora): abanicos detrás de la espalda
	if tejedora:
		for k in 6:
			var largo := 10 + k * 3
			var ang := -2.6 + k * 0.22
			var x0 := 18
			var y0 := 24 + oy
			for d in largo:
				var px := int(x0 + cos(ang) * d)
				var py := int(y0 + sin(ang) * d)
				if px >= 0 and py >= 0:
					_p(img, px, py, hilo if d % 4 != 0 else hilo_cl)
	# pelo largo por detrás, hasta la cintura
	_r(img, 15, 10 + oy, 12, 28, pelo_os)
	_r(img, 14, 14 + oy, 3, 22, pelo)
	for k in 4:
		_r(img, 15 + k * 3, 37 + oy + (k % 2), 2, 3, pelo_os)
	# vestido largo, acampanado, con el bajo deshilachado
	var bajo := 56 if not tejedora else 52
	for y in range(30, bajo):
		var ancho := 8 + int((y - 30) * 0.45)
		_r(img, 23 - ancho / 2 - paso, y + oy * 0, ancho, 1, tela)
	_r(img, 19, 30, 2, bajo - 30, tela_cl)
	_r(img, 26, 32, 1, bajo - 32, tela_os)
	for k in 7:
		var x := 13 + k * 3
		_r(img, x, bajo, 2, 2 + (k + fase) % 3, tela if k % 2 else tela_cl)
		if k % 2 == 0:
			_p(img, x, bajo + 4, hilo)
	if not tejedora:
		# los pies apenas asoman
		_r(img, 19 + paso, bajo + 2, 3, 2, BORDE)
		_r(img, 25 - paso, bajo + 2, 3, 2, BORDE)
	else:
		# flota: hilos sueltos debajo
		for k in 5:
			_r(img, 16 + k * 3, bajo + 3, 1, 3 + (k + fase) % 3, hilo)
	# torso estrecho con cuello alto
	_r(img, 18, 18 + oy, 10, 13, tela)
	_r(img, 18, 18 + oy, 10, 2, tela_cl)
	_r(img, 22, 20 + oy, 2, 10, hilo.darkened(0.35))  # costura del pecho
	_r(img, 19, 15 + oy, 8, 4, tela_cl)  # cuello alto
	# manto corto de hilos sobre los hombros
	_r(img, 15, 19 + oy, 16, 3, tela_os)
	for k in 8:
		_r(img, 15 + k * 2, 22 + oy, 1, 3 + (k % 3), hilo if k % 2 else tela_cl)
	# cabeza: máscara de porcelana con una costura de hilo
	# máscara ovalada: más ancha en la frente y estrecha en la barbilla
	var anchos := [6, 8, 10, 10, 10, 10, 10, 10, 9, 8, 6, 4]
	for k in anchos.size():
		var wk: int = anchos[k]
		_r(img, 23 - wk / 2, 4 + oy + k, wk, 1, (masc if k < 9 else masc_os) if not sin_mascara else (piel if k < 9 else piel.darkened(0.15)))
	if not sin_mascara:
		_r(img, 21, 4 + oy, 4, 1, Color.WHITE)
		_p(img, 19, 6 + oy, Color.WHITE)
	if sin_mascara:
		# 0.9.2 · sin la máscara: su cara de verdad, con los ojos abiertos
		for ex in [20, 25]:
			_r(img, ex, 9 + oy, 2, 2, Color.WHITE)
			_p(img, ex + (1 if ex < 23 else 0), 9 + oy, Color("#8a60c0"))
			_r(img, ex - 1, 7 + oy, 3, 1, pelo_os)
		_p(img, 23, 11 + oy, piel.darkened(0.25))
		_r(img, 22, 13 + oy, 3, 1, Color("#b06070"))
	elif not tejedora:
		# costura de hilo que baja por el centro, con puntadas
		for k in 5:
			_p(img, 23, 5 + oy + k * 2, hilo)
			_p(img, 22 + (k % 2) * 2, 6 + oy + k * 2, hilo.darkened(0.2))
		# ojos: dos rendijas inclinadas, oscuras, con un brillo violeta dentro
		_p(img, 20, 9 + oy, masc_os.darkened(0.5)); _p(img, 21, 10 + oy, masc_os.darkened(0.5))
		_p(img, 26, 9 + oy, masc_os.darkened(0.5)); _p(img, 25, 10 + oy, masc_os.darkened(0.5))
		_p(img, 21, 9 + oy, hilo); _p(img, 25, 9 + oy, hilo)
	else:
		# la mitad de delante de la máscara se rompió: se ve un ojo brillante
		_r(img, 23, 5 + oy, 5, 9, piel)
		_r(img, 23, 14 + oy, 3, 2, piel)
		_r(img, 23, 4 + oy, 1, 12, BORDE)
		_p(img, 24, 6 + oy, BORDE); _p(img, 23, 8 + oy, BORDE)
		_r(img, 25, 9 + oy, 2, 2, hilo_cl)
		_p(img, 26, 10 + oy, hilo)
		_r(img, 20, 9 + oy, 2, 1, masc_os)
		_r(img, 24, 13 + oy, 3, 1, Color("#a05060"))
	# flequillo y velo sobre la frente
	_r(img, 17, 2 + oy, 12, 3, pelo)
	_r(img, 16, 3 + oy, 2, 10, pelo)
	_r(img, 28, 3 + oy, 1, 6, pelo_os)
	_r(img, 17, 1 + oy, 12, 1, hilo_cl)  # diadema de hilo
	# brazos: delgados, con hilos en los dedos
	match pose:
		"ataque":
			# el brazo de delante estirado: un látigo de hilo
			_r(img, 27, 20 + oy, 8, 2, tela)
			_r(img, 35, 20 + oy, 2, 2, piel)
			for d in 10:
				_p(img, 37 + d, 21 + oy + int(sin(d * 0.9) * 1.5), hilo if d % 3 else hilo_cl)
			_r(img, 16, 21 + oy, 2, 9, tela)
		"magia", "carga":
			# los dos brazos en alto tejiendo; hilos que suben
			_r(img, 27, 10 + oy, 2, 10, tela)
			_r(img, 16, 10 + oy, 2, 10, tela)
			_r(img, 27, 8 + oy, 2, 2, piel)
			_r(img, 16, 8 + oy, 2, 2, piel)
			for d in 7:
				_p(img, 28 + (d % 2), 7 + oy - d, hilo)
				_p(img, 17 - (d % 2), 7 + oy - d, hilo)
			_r(img, 18, 0, 10, 1, hilo_cl)
		_:
			# brazos junto al cuerpo, hilos colgando de los dedos
			_r(img, 27, 20 + oy, 2, 10, tela)
			_r(img, 16, 20 + oy, 2, 10, tela)
			_r(img, 27, 30 + oy, 2, 2, piel)
			_r(img, 16, 30 + oy, 2, 2, piel)
			for d in 6 + fase:
				_p(img, 28, 32 + oy + d, hilo)
				_p(img, 17, 32 + oy + d, hilo)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## v0.7.10 · El villano verdadero, con su propio dibujo: la magia prohibida le cambió el cuerpo.
## Piel gris agrietada con luz por dentro, pelo blanco, una corona rota de esquirlas negras que
## flota sobre su cabeza, el abrigo de Visionario (antes dorado, ahora quemado) y su Magic Cane maldita.
## "prohibida" es su segunda forma: la línea prohibida en la cara, todo se vuelve rojo y flota.
func villano_final(pose: String, fase: int, prohibida: bool) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "vfinal|%s|%d|%s" % [pose, fase, prohibida]
	if cache.has(clave):
		return cache[clave]
	var img := _img(52, 66)
	var luz := Color("#b060ff") if not prohibida else Color("#ff3070")
	var luz_cl := Color("#e8c8ff") if not prohibida else Color("#ffc0d8")
	var abrigo := Color("#2a1838") if not prohibida else Color("#22080e")
	var abrigo_cl := Color("#44285a") if not prohibida else Color("#4a1020")
	var abrigo_os := Color("#160c20") if not prohibida else Color("#120408")
	var oro := Color("#b89040") if not prohibida else Color("#8a5a30")
	var piel := Color("#9a9aa8")
	var piel_os := Color("#6e6e80")
	var pelo := Color("#e8e8f0")
	var pelo_os := Color("#a8a8bc")
	var negro := Color("#0e0a14")
	var oy := 1 if (pose == "quieto" and fase == 1) else 0
	var paso := 1 if (pose == "camina" and fase == 1) else 0
	var cx := 25
	# segunda forma: un aura de chispas rojas alrededor y los pies no tocan el suelo
	if prohibida:
		for k in 10:
			var ang := TAU * k / 10.0 + fase * 0.3
			var px := int(cx + cos(ang) * 22)
			var py := int(34 + sin(ang) * 26)
			if px >= 0 and px < 52 and py >= 0 and py < 66:
				_p(img, px, py, luz if k % 2 else luz_cl)
	# capa larga por detrás, con el borde hecho jirones
	_r(img, cx - 10, 16 + oy, 20, 40, abrigo_os)
	for k in 7:
		_r(img, cx - 10 + k * 3, 56 + oy, 2, 2 + (k + fase) % 3, abrigo_os)
	# abrigo de Visionario hasta los tobillos, abierto por delante
	var bajo := 57 if not prohibida else 53
	for y in range(30, bajo):
		var ancho := 12 + int((y - 30) * 0.3)
		_r(img, cx - ancho / 2, y, ancho, 1, abrigo)
	_r(img, cx - 1, 30, 2, bajo - 30, negro)  # la abertura del abrigo
	_r(img, cx - 2, 30, 1, bajo - 30, oro)
	_r(img, cx + 1, 30, 1, bajo - 30, oro)
	_r(img, cx - 9, bajo - 1, 18, 1, oro.darkened(0.3))
	if not prohibida:
		_r(img, cx - 4 + paso, bajo, 3, 3, negro)
		_r(img, cx + 1 - paso, bajo, 3, 3, negro)
	else:
		for k in 4:
			_r(img, cx - 6 + k * 4, bajo + 1, 1, 3 + (k + fase) % 3, luz)
	# torso: pecho con un emblema de Visionario partido por la mitad
	_r(img, cx - 7, 18 + oy, 14, 13, abrigo)
	_r(img, cx - 7, 18 + oy, 14, 2, abrigo_cl)
	_r(img, cx - 2, 22 + oy, 4, 4, oro)
	_p(img, cx, 22 + oy, negro); _p(img, cx - 1, 23 + oy, negro); _p(img, cx, 24 + oy, negro); _p(img, cx + 1, 25 + oy, negro)
	_r(img, cx - 7, 29 + oy, 14, 1, oro.darkened(0.2))  # cinturón
	# hombreras altas en punta y cuello levantado
	_r(img, cx - 11, 17 + oy, 6, 4, abrigo_cl)
	_r(img, cx + 5, 17 + oy, 6, 4, abrigo_cl)
	_p(img, cx - 12, 16 + oy, abrigo_cl); _p(img, cx + 11, 16 + oy, abrigo_cl)
	_r(img, cx - 11, 20 + oy, 6, 1, oro)
	_r(img, cx + 5, 20 + oy, 6, 1, oro)
	_r(img, cx - 6, 13 + oy, 2, 6, abrigo_cl)
	_r(img, cx + 4, 13 + oy, 2, 6, abrigo_cl)
	# cabeza: piel gris con grietas de luz
	_r(img, cx - 4, 6 + oy, 9, 10, piel)
	_r(img, cx - 4, 14 + oy, 9, 2, piel_os)
	_r(img, cx - 3, 16 + oy, 7, 1, piel_os)
	# grietas que brillan (frente y mejilla de atrás)
	_p(img, cx - 2, 7 + oy, luz); _p(img, cx - 1, 8 + oy, luz); _p(img, cx - 2, 9 + oy, luz)
	_p(img, cx - 4, 12 + oy, luz); _p(img, cx - 3, 13 + oy, luz)
	# ojos: hundidos, con una luz en lugar de pupila
	_r(img, cx - 2, 10 + oy, 2, 1, negro)
	_r(img, cx + 2, 10 + oy, 2, 1, negro)
	_p(img, cx - 1, 10 + oy, luz_cl)
	_p(img, cx + 3, 10 + oy, luz_cl if not prohibida else Color.WHITE)
	_r(img, cx, 14 + oy, 3, 1, Color("#3a2030"))  # boca: una línea fina
	if prohibida:
		# la línea prohibida: un zigzag torcido que baja desde el ojo hasta la barbilla
		_p(img, cx + 3, 11 + oy, luz); _p(img, cx + 4, 12 + oy, luz); _p(img, cx + 3, 13 + oy, luz)
		_p(img, cx + 4, 14 + oy, luz); _p(img, cx + 3, 15 + oy, luz_cl)
	# pelo blanco, largo y despeinado, hasta los hombros
	_r(img, cx - 5, 4 + oy, 11, 3, pelo)
	_r(img, cx - 6, 5 + oy, 2, 12, pelo)
	_r(img, cx - 7, 9 + oy, 2, 9, pelo_os)
	_r(img, cx + 5, 5 + oy, 1, 5, pelo_os)
	_p(img, cx - 3, 7 + oy, pelo); _p(img, cx + 2, 7 + oy, pelo_os)
	for k in 4:
		_p(img, cx - 6 + k, 3 + oy - (k % 2), pelo)
	# la corona rota: esquirlas negras que flotan sobre la cabeza, con luz en la punta
	var esquirlas := 5 if not prohibida else 7
	for k in esquirlas:
		var ex: int = cx - 9 + k * (18 / max(1, esquirlas - 1))
		var alto := 3 + (k % 2) * 2 + (1 if prohibida else 0)
		var flota := fase if k % 2 == 0 else 1 - fase
		_r(img, ex, 1 + flota, 2, alto, negro)
		_p(img, ex, flota, luz)
	# brazos y la Magic Cane maldita: negra, con espinas y un cristal en la punta
	var vara_pt: Vector2i
	match pose:
		"ataque":
			_r(img, cx + 6, 20 + oy, 10, 3, abrigo)
			_r(img, cx + 16, 20 + oy, 2, 3, piel)
			vara_pt = Vector2i(cx + 18, 21 + oy)
			for d in 14:
				_p(img, vara_pt.x + d, vara_pt.y - d / 3, negro)
				if d % 4 == 2:
					_p(img, vara_pt.x + d, vara_pt.y - d / 3 - 1, luz.darkened(0.3))
			_r(img, vara_pt.x + 13, vara_pt.y - 7, 3, 3, luz)
			_p(img, vara_pt.x + 14, vara_pt.y - 6, luz_cl)
			_r(img, cx - 10, 21 + oy, 3, 9, abrigo)
		"magia", "carga":
			_r(img, cx + 7, 8 + oy, 3, 12, abrigo)
			_r(img, cx + 7, 6 + oy, 3, 2, piel)
			for d in 16:
				_p(img, cx + 8, 6 + oy - d / 2 + 8 - d, negro)
			_r(img, cx + 7, 0, 3, 3, luz)
			_p(img, cx + 8, 1, luz_cl)
			_r(img, cx - 10, 8 + oy, 3, 12, abrigo)
			_r(img, cx - 10, 6 + oy, 3, 2, piel)
			# la luz de la vara chisporrotea
			for k in 4:
				_p(img, cx + 6 + k * 2 - 2, 2 + (k + fase) % 3, luz_cl)
		_:
			_r(img, cx + 7, 20 + oy, 3, 10, abrigo)
			_r(img, cx + 7, 30 + oy, 3, 2, piel)
			_r(img, cx - 10, 20 + oy, 3, 10, abrigo)
			_r(img, cx - 10, 30 + oy, 3, 2, piel)
			# la vara, apoyada en el suelo como un bastón
			_r(img, cx + 10, 14 + oy, 1, 42, negro)
			for k in 6:
				_p(img, cx + 11 - (k % 2) * 2, 18 + oy + k * 6, luz.darkened(0.35))
			_r(img, cx + 9, 10 + oy, 3, 4, luz)
			_p(img, cx + 10, 11 + oy, luz_cl)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Lobo de sombra: oscuro, con ojos que brillan y humo en el lomo
func lobo(pose: String, fase: int) -> ImageTexture:
	fase = posmod(fase, 2)
	var clave := "lobo|%s|%d" % [pose, fase]
	if cache.has(clave):
		return cache[clave]
	var img := _img(32, 20)
	var pelo := Color("#3a3448")
	var pelo_osc := Color("#241f30")
	var pelo_claro := Color("#5a5070")
	var paso := 2 if fase == 1 else 0
	var ataque := pose == "ataque"
	# patas
	_r(img, 6 + paso, 14, 3, 6, pelo_osc)
	_r(img, 10 - paso, 14, 3, 6, pelo_osc)
	_r(img, 19 + paso, 14, 3, 6, pelo_osc)
	_r(img, 23 - paso, 14, 3, 6, pelo_osc)
	# cuerpo
	_r(img, 5, 8, 22, 7, pelo)
	_r(img, 5, 8, 22, 2, pelo_claro)
	# cola
	_r(img, 1, 6, 5, 3, pelo)
	_r(img, 0, 5, 2, 2, pelo_claro)
	# cabeza (más adelante si ataca, con la boca abierta)
	var hx := 25 if ataque else 23
	_r(img, hx, 5, 7, 6, pelo)
	_r(img, hx + 1, 2, 2, 3, pelo)
	_r(img, hx + 4, 2, 2, 3, pelo)
	_r(img, hx + 4, 6, 2, 1, Color("#ff3058"))
	if ataque:
		_r(img, hx + 3, 10, 4, 2, Color("#2a0a10"))
		_p(img, hx + 4, 10, Color("#f4ecd8"))
		_p(img, hx + 6, 10, Color("#f4ecd8"))
	else:
		_r(img, hx + 3, 10, 4, 1, pelo_osc)
	# humo de sombra sobre el lomo
	_p(img, 9, 7, Color(0.6, 0.5, 0.9, 0.6))
	_p(img, 14, 6, Color(0.6, 0.5, 0.9, 0.5))
	_p(img, 19, 7, Color(0.6, 0.5, 0.9, 0.6))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Gólem de musgo; con tinta = true es el Guardián de Tinta de la biblioteca
func golem(pose: String, fase: int, tinta: bool = false) -> ImageTexture:
	fase = posmod(fase, 6)
	var clave := "golem|%s|%d|%s" % [pose, fase, tinta]
	if cache.has(clave):
		return cache[clave]
	var img := _img(40, 44)
	var piedra := Color("#8a8478") if not tinta else Color("#2e2a52")
	var osc := Color("#5e594f") if not tinta else Color("#191632")
	var musgo := Color("#5fae4a") if not tinta else Color("#7a6cff")
	var dy := 1 if (pose == "quieto" and fase % 2 == 1) else 0
	# piernas
	_r(img, 10, 34, 7, 10, osc)
	_r(img, 23, 34, 7, 10, osc)
	# cuerpo
	_r(img, 7, 14 + dy, 26, 21, piedra)
	_r(img, 7, 14 + dy, 5, 21, osc)
	for k in 4:
		_r(img, 12 + k * 5, 20 + dy + (k % 2) * 6, 4, 1, osc)
	_r(img, 7, 13 + dy, 26, 3, musgo)
	_p(img, 10, 16 + dy, musgo)
	_p(img, 24, 16 + dy, musgo)
	# cabeza
	_r(img, 13, 3 + dy, 14, 11, piedra)
	_r(img, 13, 3 + dy, 14, 2, musgo)
	var ojo := Color("#80ffb0") if not tinta else Color("#e8e0ff")
	_r(img, 17, 8 + dy, 3, 2, ojo)
	_r(img, 23, 8 + dy, 3, 2, ojo)
	if tinta:
		# un libro abierto en el pecho y gotas de tinta
		_r(img, 14, 21 + dy, 12, 8, Color("#e8dcc0"))
		_r(img, 19, 21 + dy, 2, 8, Color("#8a6a48"))
		for k in 3:
			_r(img, 15, 23 + dy + k * 2, 3, 1, Color("#5a4a70"))
			_r(img, 22, 23 + dy + k * 2, 3, 1, Color("#5a4a70"))
		_r(img, 9, 35, 2, 3 + fase % 3, musgo)
		_r(img, 28, 33, 2, 2 + (fase + 1) % 3, musgo)
	# brazos
	if pose == "ataque":
		_r(img, 30, 10 + dy, 10, 7, piedra)
		_r(img, 34, 6 + dy, 6, 6, osc)
	elif pose == "carga":
		_r(img, 28, 0, 8, 14, piedra)
		_r(img, 28, 0, 8, 4, musgo)
	else:
		_r(img, 31, 16 + dy, 7, 16, piedra)
		_r(img, 31, 28 + dy, 8, 6, osc)
	_r(img, 1, 16 + dy, 7, 16, osc)
	if pose == "dolor":
		_r(img, 15, 12, 10, 1, Color("#ffffff"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## Libro volador de la biblioteca: abre y cierra las tapas como alas
func libro(fase: int, color: Color) -> ImageTexture:
	var clave := "libro|%d|%s" % [fase % 4, color.to_html()]
	if cache.has(clave):
		return cache[clave]
	var abierto := [
		"tt............tt",
		"ttt..........ttt",
		".tttpppppppptt..",
		"..ttpppppppptt..",
		"...tppleplepptt.",
		"...tpppppppppt..",
		"...tpplllllppt..",
		"....tppppppppt..",
		".....tttttttt...",
	]
	var medio := [
		"................",
		"...tt......tt...",
		"...tttpppptttt..",
		"....tppppppptt..",
		"....tppleplept..",
		"....tpppppppptt.",
		"....tpplllllpt..",
		".....tpppppppt..",
		"......tttttttt..",
	]
	var filas: Array = abierto if fase % 4 in [0, 1] else medio
	var img := _matriz(filas, {"t": color, "p": Color("#efe4c8"), "l": Color("#6a5a7a"), "e": Color("#ff4060")})
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

# =========================================================
# EFECTOS
# =========================================================
func orbe(color: Color, tam: int = 8) -> ImageTexture:
	var clave := "orbe|%s|%d" % [color.to_html(), tam]
	if cache.has(clave):
		return cache[clave]
	var img := _img(tam * 2, tam * 2)
	_elipse(img, tam, tam, tam, tam, Color(color, 0.35))
	_elipse(img, tam, tam, tam * 0.7, tam * 0.7, color)
	_elipse(img, tam - 1, tam - 1, tam * 0.3, tam * 0.3, Color.WHITE)
	var t := _tex(img)
	cache[clave] = t
	return t

func chispa(fase: int) -> ImageTexture:
	var clave := "chispa|%d" % fase
	if cache.has(clave):
		return cache[clave]
	var img := _img(16, 16)
	var r := 3 + fase * 2
	var c := Color("#fff6c0")
	for k in 8:
		var a := k * PI / 4.0
		var largo := r if k % 2 == 0 else r - 2
		for s in range(1, largo):
			_p(img, 8 + int(round(cos(a) * s)), 8 + int(round(sin(a) * s)), c if s < largo - 1 else Color("#ffb030"))
	_r(img, 7, 7, 2, 2, Color.WHITE)
	var t := _tex(img)
	cache[clave] = t
	return t

func sombra() -> ImageTexture:
	if cache.has("sombra"):
		return cache["sombra"]
	var img := _img(20, 6)
	_elipse(img, 10, 3, 10, 3, Color(0, 0, 0, 0.35))
	var t := _tex(img)
	cache["sombra"] = t
	return t

## Silueta gigante de la deidad para la Coronación
func deidad(color: Color) -> ImageTexture:
	var clave := "deidad|%s" % color.to_html()
	if cache.has(clave):
		return cache[clave]
	var img := _img(64, 80)
	var c := Color(color, 0.85)
	var c2 := Color(color.lightened(0.5), 0.95)
	# alas
	for k in 6:
		_elipse(img, 14 - k, 30 + k * 4, 12 - k, 4, Color(color, 0.5))
		_elipse(img, 50 + k, 30 + k * 4, 12 - k, 4, Color(color, 0.5))
	# cuerpo y cabeza
	_elipse(img, 32, 52, 12, 26, c)
	_elipse(img, 32, 20, 7, 8, c2)
	# corona
	for k in 5:
		_r(img, 24 + k * 4, 8, 2, 4, Color("#fff8d0"))
	_r(img, 24, 11, 18, 2, Color("#fff8d0"))
	# ojos
	_r(img, 28, 19, 2, 2, Color.WHITE)
	_r(img, 34, 19, 2, 2, Color.WHITE)
	var t := _tex(img)
	cache[clave] = t
	return t

# =========================================================
# FONDOS (cielo, capa lejana, capa media, suelo) por etapa
# =========================================================
## Infancia de clase normal: calle de ciudad con casas altas, tiendas y farolas
func _medio_ciudad(medio: Image, r: RandomNumberGenerator) -> void:
	var paredes := [Color("#8a6a5a"), Color("#6a6a7a"), Color("#9a7a5a"), Color("#7a5a6a"), Color("#6a7a6a")]
	var x := 0
	var k := 0
	while x < 320:
		var ancho := r.randi_range(44, 58)
		var pisos := r.randi_range(2, 3)
		var alto := 30 + pisos * 26
		var pared: Color = paredes[k % paredes.size()]
		_r(medio, x, 130 - alto, ancho, alto, pared)
		_r(medio, x, 130 - alto, ancho, 3, pared.darkened(0.3))
		_r(medio, x + ancho - 2, 130 - alto, 2, alto, pared.darkened(0.25))
		# ventanas por piso, con balcones de hierro
		for p in pisos:
			var vy := 130 - alto + 10 + p * 26
			for v in 3:
				var vx := x + 6 + v * ((ancho - 14) / 3)
				_r(medio, vx, vy, 8, 11, Color("#ffcf60") if r.randf() < 0.55 else Color("#2a2838"))
				_r(medio, vx + 3, vy, 1, 11, pared.darkened(0.3))
			_r(medio, x + 3, vy + 13, ancho - 6, 1, Color("#2a2a30"))
			for b in range(x + 4, x + ancho - 4, 3):
				_r(medio, b, vy + 13, 1, 4, Color("#2a2a30"))
		# tienda en la planta baja: toldo de rayas, escaparate y cartel
		var toldo: Color = [Color("#c0402a"), Color("#2f6fdf"), Color("#2a9a6a"), Color("#e8b000")][k % 4]
		for j in 8:
			_r(medio, x + 2 + j / 2, 108 + j, ancho - 4 - j, 1, toldo if (j / 2) % 2 == 0 else Color("#efe4c8"))
		_r(medio, x + 6, 118, ancho / 2 - 4, 12, Color("#ffe8a0"))
		_r(medio, x + ancho - 16, 116, 10, 14, Color("#3a2418"))
		_r(medio, x + ancho / 2 - 8, 100, 16, 6, Color("#4a3020"))
		_r(medio, x + ancho / 2 - 6, 102, 12, 2, Color("#e8c050"))
		x += ancho
		k += 1
	# farolas
	for f in 4:
		var fx := 20 + f * 80
		_r(medio, fx, 92, 2, 38, Color("#20202a"))
		_r(medio, fx - 3, 88, 8, 6, Color("#20202a"))
		_r(medio, fx - 2, 89, 6, 4, Color("#fff0b0"))

## Infancia noble: la mansión de tu familia, con verja, jardín y fuente
func _medio_mansion(medio: Image, r: RandomNumberGenerator) -> void:
	# la casa grande al fondo
	var piedra := Color("#d8ccb4")
	_r(medio, 20, 40, 280, 90, piedra)
	_r(medio, 20, 40, 280, 4, piedra.darkened(0.2))
	# tejado de pizarra con buhardillas
	for j in 14:
		_r(medio, 14 + j, 26 + j, 292 - j * 2, 1, Color("#3a3a5a"))
	for d in 5:
		var dx := 46 + d * 56
		_r(medio, dx, 20, 14, 12, piedra)
		for j in 7:
			_r(medio, dx - 2 + j, 13 + j, 18 - j * 2, 1, Color("#3a3a5a"))
		_r(medio, dx + 4, 23, 6, 7, Color("#ffcf60"))
	# dos filas de ventanas altas con luz
	for v in 10:
		var vx := 32 + v * 27
		for fila in 2:
			var vy := 50 + fila * 30
			_r(medio, vx, vy, 10, 18, Color("#ffcf60") if (v + fila) % 3 != 0 else Color("#3a3050"))
			_r(medio, vx - 1, vy - 2, 12, 2, piedra.darkened(0.25))
			_r(medio, vx + 4, vy, 2, 18, piedra.darkened(0.2))
	# columnas y puerta principal con escalones
	for c in 4:
		_r(medio, 132 + c * 18, 46, 6, 84, Color("#efe6d4"))
	_r(medio, 150, 98, 20, 32, Color("#5a3020"))
	_r(medio, 159, 98, 2, 32, Color("#3a2010"))
	for e in 3:
		_r(medio, 140 - e * 4, 124 + e * 2, 40 + e * 8, 2, Color("#c0b8a4"))
	# setos recortados y la fuente del jardín
	for h in 8:
		var hx := h * 40 + 4
		_elipse(medio, hx + 10, 120, 12, 8, Color("#2a5a30"))
		_elipse(medio, hx + 8, 118, 8, 5, Color("#3a7a40"))
	_elipse(medio, 60, 122, 18, 5, Color("#a0988a"))
	_elipse(medio, 60, 121, 15, 3, Color("#70a0d0"))
	_r(medio, 58, 104, 4, 16, Color("#b0a898"))
	_r(medio, 56, 102, 8, 3, Color("#b0a898"))
	_p(medio, 60, 99, Color("#c0e0ff"))
	# verja de hierro delante
	_r(medio, 0, 112, 320, 2, Color("#1a1a22"))
	for b in range(0, 320, 6):
		_r(medio, b, 106, 2, 24, Color("#1a1a22"))
		_p(medio, b, 105, Color("#c0a040"))

## 0.8.8 · Aurenmark al fondo: una meseta azulada con la capital lejana,
## y delante lomas de trigo con franjas de campos y molinos blancos grandes
func _lejos_aurenmark(lejos: Image, r: RandomNumberGenerator, col: Color) -> void:
	for i in 320:
		for j in 110:
			lejos.set_pixel(i, j, Color(0, 0, 0, 0))
	_elipse(lejos, 250, 20, 11, 11, Color("#fff2c0"))
	# la meseta lejana, azulada por la distancia
	var lejana := Color("#8e88a8")
	for i in 320:
		var h1: float = 44.0 + sin(i * 0.013) * 5.0
		if i > 190 and i < 300:
			h1 = 56.0
		elif i >= 180 and i <= 190:
			h1 = lerp(44.0 + sin(i * 0.013) * 5.0, 56.0, (i - 180) / 10.0)
		elif i >= 300 and i <= 310:
			h1 = lerp(56.0, 44.0 + sin(i * 0.013) * 5.0, (i - 300) / 10.0)
		_r(lejos, i, int(110 - h1), 1, int(h1), lejana)
		_p(lejos, i, int(110 - h1), lejana.lightened(0.12))
	# la capital sobre la meseta, en silueta: casas, murallas y una catedral con dos torres
	var sil := Color("#77729a")
	for k in 15:
		var cx := 196 + k * 7
		var alto := 5 + (k * 5) % 8
		_r(lejos, cx, 54 - alto, 7, alto, sil)
	_r(lejos, 236, 30, 22, 24, sil)
	for tx in [234, 254]:
		_r(lejos, tx, 22, 6, 32, sil)
		for j in 6:
			_r(lejos, tx + 3 - j / 2, 16 + j, 1 + (j / 2) * 2, 1, sil)
	# las lomas de trigo, más cerca, con franjas de campos
	for i in 320:
		var h2: float = 28.0 + sin(i * 0.021 + 1.0) * 7.0 + sin(i * 0.057) * 3.0
		var top := int(110 - h2)
		for j in range(top, 110):
			var franja := int((j - top) * 0.5 + i * 0.03) % 5
			_p(lejos, i, j, col if franja < 3 else col.darkened(0.1))
		_p(lejos, i, top, col.lightened(0.2))
	# molinos blancos sobre la loma, con su gorro oscuro y aspas con lona
	for mx in [36, 74, 130]:
		var my := 110 - int(28.0 + sin(mx * 0.021 + 1.0) * 7.0 + sin(mx * 0.057) * 3.0)
		for j in 18:
			var ancho := 8 + j / 6
			_r(lejos, mx - ancho / 2, my - 18 + j, ancho, 1, Color("#f4efe4"))
			_p(lejos, mx - ancho / 2, my - 18 + j, Color("#c8c0b0"))
		for j in 5:
			_r(lejos, mx - 1 - j, my - 23 + j, 3 + j * 2, 1, Color("#3a2e2e"))
		_r(lejos, mx - 1, my - 10, 3, 4, Color("#3a2e2e"))
		var eje := Vector2(mx, my - 17)
		for k in 4:
			var ang := k * PI / 2 + 0.5
			var punta := eje + Vector2(cos(ang), sin(ang)) * 14
			_linea(lejos, eje, punta, Color("#4a3a2e"))
			var lado := Vector2(-sin(ang), cos(ang)) * 3
			_linea(lejos, eje.lerp(punta, 0.35) + lado, punta + lado, Color("#e8e0d0"))
		_p(lejos, mx, my - 17, Color("#2a2020"))

## 0.8.8 · Las ruinas en Aurenmark, rehechas: un castillo castellano sobre una loma de roca
## (torre del homenaje rota y una torre pequeña), un arco de piedra y ladrillo que sigue en pie,
## olivos y matas de trigo. Todo bien apoyado en el suelo y con hueco en el medio para pelear.
func _medio_aurenmark(medio: Image, r: RandomNumberGenerator) -> void:
	var piedra := Color("#c4ad84")
	var sombra := Color("#93805e")
	var oscuro := Color("#5e4e3a")
	var ladrillo := Color("#a85a3a")
	# la torre del homenaje, con la esquina de arriba rota
	_r(medio, 32, 30, 44, 92, piedra)
	_r(medio, 32, 30, 9, 80, sombra)
	_r(medio, 32, 30, 1, 80, oscuro)
	_r(medio, 75, 30, 1, 80, oscuro)
	for k in 5:
		_r(medio, 32 + k * 9, 24, 6, 6, piedra)
		_r(medio, 32 + k * 9, 24, 6, 1, piedra.lightened(0.15))
	for j in 12:
		_r(medio, 64 + j, 24, 12 - j, j + 1, Color(0, 0, 0, 0))
		_p(medio, 64 + j, 24 + j, oscuro)
	for j in range(36, 104, 7):
		_r(medio, 41, j, 34, 1, sombra.lightened(0.1))
	_r(medio, 52, 44, 4, 12, Color("#2a2020"))
	_r(medio, 52, 72, 4, 12, Color("#2a2020"))
	# la muralla que la une con una torre más pequeña
	_r(medio, 76, 62, 26, 48, piedra.darkened(0.06))
	for k in 3:
		_r(medio, 77 + k * 9, 57, 5, 5, piedra.darkened(0.06))
	_r(medio, 102, 50, 22, 60, piedra)
	_r(medio, 102, 50, 5, 60, sombra)
	_r(medio, 123, 50, 1, 60, oscuro)
	for k in 3:
		_r(medio, 102 + k * 8, 45, 5, 5, piedra)
	_r(medio, 111, 62, 3, 9, Color("#2a2020"))
	# la loma de roca sobre la que está el castillo
	var roca := Color("#9a8258")
	for x in 170:
		var h: float = max(0.0, 32.0 - abs(x - 60.0) * 0.3)
		if h <= 0.0:
			continue
		var top := int(122 - h)
		_r(medio, x, top, 1, 130 - top, roca)
		_r(medio, x, top, 1, 2, Color("#c8a850"))
		if x % 13 == 0 and h > 6:
			_r(medio, x - 2, top - 2, 5, 3, Color("#6a7a3a"))
		if (x * 7) % 11 == 0:
			_r(medio, x, top + 4, 1, int(h * 0.6), roca.darkened(0.15))
	for k in 14:
		var px := r.randi() % 160
		var h2: float = max(0.0, 32.0 - abs(px - 60.0) * 0.3)
		if h2 > 8:
			_r(medio, px, int(122 - h2 + 4 + r.randi() % int(h2 - 6)), 3, 2, roca.lightened(0.12))
	# el arco que sigue en pie, a la derecha: dos pilares de piedra y la rosca de ladrillo encima
	for j in range(36, 62):
		for i in range(212, 270):
			var dx := (i + 0.5 - 240.0) / 28.0
			var dy := (j + 0.5 - 62.0) / 24.0
			var d := dx * dx + dy * dy
			var dxi := (i + 0.5 - 240.0) / 16.0
			var dyi := (j + 0.5 - 62.0) / 14.0
			if d <= 1.0 and dxi * dxi + dyi * dyi > 1.0:
				var ang := atan2(j + 0.5 - 62.0, i + 0.5 - 240.0)
				_p(medio, i, j, ladrillo if int((ang + PI) * 7.0) % 2 == 0 else ladrillo.darkened(0.15))
				if d > 0.86:
					_p(medio, i, j, piedra.lightened(0.1))
	for pxa in [212, 256]:
		_r(medio, pxa, 60, 12, 62, piedra)
		_r(medio, pxa, 60, 3, 62, sombra)
		_r(medio, pxa + 11, 60, 1, 62, oscuro)
		_r(medio, pxa - 1, 58, 14, 3, piedra.lightened(0.12))
		for j in range(64, 120, 8):
			_r(medio, pxa + 3, j, 8, 1, sombra.lightened(0.1))
	for j in 7:
		_r(medio, 255 + j, 36 + j, 14, 1, Color(0, 0, 0, 0))
	for k in 9:
		var bx := 204 + r.randi() % 72
		_r(medio, bx, 116 + r.randi() % 5, 4 + r.randi() % 4, 3, piedra if k % 2 else sombra)
	# olivos de copa redonda
	for ox in [182, 300]:
		_r(medio, ox - 1, 104, 3, 18, Color("#4a3624"))
		_r(medio, ox - 4, 112, 3, 2, Color("#4a3624"))
		_elipse(medio, ox, 98, 14, 9, Color("#4e5e2a"))
		_elipse(medio, ox - 3, 95, 10, 6, Color("#6a7a3a"))
		for k in 8:
			_p(medio, ox - 10 + r.randi() % 20, 91 + r.randi() % 12, Color("#8a9a50"))
	# estandarte rasgado del reino, con su bandera inventada
	_r(medio, 196, 46, 2, 76, Color("#4a3a2a"))
	bandera(medio, 198, 48, 18, 26, "Aurenmark")
	_p(medio, 215, 73, Color(0, 0, 0, 0))
	_p(medio, 214, 73, Color(0, 0, 0, 0))
	# matas de trigo al pie de todo
	for k in 40:
		var tx := r.randi() % 320
		var th := 4 + r.randi() % 6
		_r(medio, tx, 122 - th, 1, th, Color("#c89a40"))
		_p(medio, tx, 122 - th, Color("#f4dc80"))

## 0.8.3 · Las banderas inventadas de cada reino, pintadas en una imagen.
## Ninguna se parece a la de un país de verdad: los reinos solo se inspiran en lugares reales.
##   Aurenmark: azul noche, borde blanco, un sol de oro y una espiga de trigo
##   Valderach: verde pino, una montaña blanca de tres picos y una estrella de plata
##   Isla Brumosa: verde mar oscuro, una torre redonda blanca y tres olas debajo
##   Cenizal: granate casi negro, un volcán naranja con una chispa dorada encima
##   Mareluz: azul mar, una rosa de los vientos dorada y borde blanco
func bandera(img: Image, x: int, y: int, w: int, h: int, reino: String) -> void:
	var cs: Array = Mundo.INFO_REINOS.get(reino, {}).get("bandera", ["#444444", "#dddddd", "#888888"])
	var fondo_c := Color(cs[0])
	var dib := Color(cs[1])
	var borde := Color(cs[2])
	_r(img, x, y, w, h, borde)
	_r(img, x + 1, y + 1, w - 2, h - 2, fondo_c)
	var cx := x + w / 2
	var cy := y + h / 2
	match reino:
		"Aurenmark":
			_elipse(img, cx, cy - 4, 3, 3, dib)
			for k in 8:
				var a := k * PI / 4
				_p(img, cx + int(round(cos(a) * 5)), cy - 4 + int(round(sin(a) * 5)), dib)
			_r(img, cx, cy + 1, 1, 8, dib)
			for j in 3:
				_p(img, cx - 1, cy + 2 + j * 2, dib)
				_p(img, cx + 1, cy + 3 + j * 2, dib)
		"Valderach":
			for j in 7:
				_r(img, cx - j, cy + 1 + j, j * 2 + 1, 1, dib)
				_r(img, cx - 5 - j / 2, cy + 4 + j / 2, j + 1, 1, dib)
				_r(img, cx + 5 - j / 2, cy + 4 + j / 2, j + 1, 1, dib)
			_p(img, cx, cy - 6, borde.lightened(0.3))
			_r(img, cx - 1, cy - 6, 3, 1, borde.lightened(0.3))
			_r(img, cx, cy - 7, 1, 3, borde.lightened(0.3))
		"Mareluz":
			# la rosa de los vientos: cuatro puntas largas y cuatro cortas
			for k in 5:
				_p(img, cx, cy - 1 - k, dib); _p(img, cx, cy + 1 + k, dib)
				_p(img, cx - 1 - k, cy, dib); _p(img, cx + 1 + k, cy, dib)
			for k in 3:
				_p(img, cx - 1 - k, cy - 1 - k, dib); _p(img, cx + 1 + k, cy + 1 + k, dib)
				_p(img, cx + 1 + k, cy - 1 - k, dib); _p(img, cx - 1 - k, cy + 1 + k, dib)
			_p(img, cx, cy, borde)
		"Cenizal":
			# el volcán con su cráter y una chispa que sale
			for j in 8:
				_r(img, cx - 1 - j, cy - 2 + j, 3 + j * 2, 1, dib)
			_r(img, cx - 1, cy - 2, 3, 1, fondo_c)
			_p(img, cx, cy - 5, Color("#ffe080"))
			_p(img, cx - 1, cy - 7, Color("#ffe080"))
			_p(img, cx + 1, cy - 8, Color("#ffe080"))
		"Isla Brumosa":
			# la torre redonda con su tejado en punta
			_r(img, cx - 2, cy - 4, 5, 8, dib)
			for j in 3:
				_r(img, cx - j, cy - 7 + j, j * 2 + 1, 1, dib)
			_p(img, cx, cy - 1, fondo_c)
			# tres olas
			for k in 3:
				var oy := cy + 6 + k * 2
				if oy < y + h - 1:
					for i in range(x + 2, x + w - 2):
						if (i + k) % 4 < 2:
							_p(img, i, oy - ((i + k) % 4), dib)

## 0.8.3 · Valderach al fondo: picos nevados muy altos, bosques de pinos, un lago azul
## y chozas de madera con tejados muy inclinados
func _lejos_valderach(lejos: Image, r: RandomNumberGenerator, col: Color) -> void:
	for i in 320:
		for j in 110:
			lejos.set_pixel(i, j, Color(0, 0, 0, 0))
	# los picos: dientes altos y afilados, con mucha nieve
	for i in 320:
		var u := float(i)
		var hh: float = 58.0 + abs(sin(u * 0.031)) * 38.0 + sin(u * 0.11) * 4.0
		_r(lejos, i, int(110 - hh), 1, int(hh), col)
		_r(lejos, i, int(110 - hh), 1, int(hh * 0.45), Color("#f2f6fc"))
		_p(lejos, i, int(110 - hh * 0.55), Color("#c8d4e4"))
		if i % 3 == 0:
			_p(lejos, i, int(110 - hh * 0.62), Color("#c8d4e4"))
	# bosque de pinos oscuros por abajo
	for k in 70:
		var px := r.randi() % 320
		var ph := 8 + r.randi() % 10
		for j in ph:
			_r(lejos, px - j / 3, 110 - 14 - ph + j, 1 + (j / 3) * 2, 1, Color("#1c3a2c"))
	_r(lejos, 0, 96, 320, 14, Color("#1c3a2c"))
	# un lago azul que refleja el cielo
	_r(lejos, 120, 100, 110, 6, Color("#6aa8d8"))
	_r(lejos, 126, 101, 90, 1, Color("#c8e6ff"))
	# chozas de madera con tejado inclinado
	for cx in [40, 68, 250, 282]:
		_r(lejos, cx, 90, 12, 8, Color("#6a4226"))
		for j in 6:
			_r(lejos, cx - 2 + j, 84 + j, 16 - j * 2, 1, Color("#f2f6fc") if j < 2 else Color("#3a2418"))
		_r(lejos, cx + 4, 93, 3, 3, Color("#ffcf60"))

## 0.8.3 · Las ruinas en Valderach: una fortaleza de piedra gris caída sobre un risco,
## con la boca de una mina antigua, vías de vagoneta, faroles y nieve en todo
func _medio_valderach(medio: Image, r: RandomNumberGenerator) -> void:
	var roca := Color("#6a7080")
	var roca_o := Color("#4a505e")
	var nieve := Color("#f2f6fc")
	# el risco: una pared de roca que sube a la izquierda
	for x in 150:
		var alto := 120 - int(x * 0.45) - int(sin(x * 0.2) * 3.0)
		_r(medio, x, 130 - alto, 1, alto, roca)
		_r(medio, x, 130 - alto, 1, 3, nieve)
		if x % 7 == 0:
			_r(medio, x, 130 - alto + 10, 1, alto - 10, roca_o)
	# la fortaleza rota encima del risco: dos torres cuadradas y un muro caído
	_r(medio, 14, 2, 26, 30, Color("#8a8e98"))
	_r(medio, 14, 2, 5, 30, Color("#6a6e78"))
	for k in 3:
		_r(medio, 15 + k * 9, -2, 5, 4, Color("#8a8e98"))
	_r(medio, 24, 12, 6, 9, Color("#2a2430"))
	_r(medio, 14, 0, 26, 2, nieve)
	_r(medio, 52, 18, 20, 22, Color("#8a8e98"))
	for j in 8:
		_r(medio, 62 + j, 18 + j, 10 - j, 1, Color(0, 0, 0, 0))
	_r(medio, 52, 16, 10, 2, nieve)
	# la boca de la mina, con vigas de madera y oscuridad dentro
	_r(medio, 86, 82, 34, 48, Color("#14101a"))
	_elipse(medio, 103, 82, 17, 10, Color("#14101a"))
	_r(medio, 84, 80, 4, 50, Color("#6a4226"))
	_r(medio, 118, 80, 4, 50, Color("#6a4226"))
	_r(medio, 82, 76, 42, 5, Color("#7a5232"))
	_r(medio, 82, 74, 42, 2, nieve)
	# farol colgado en la entrada
	_r(medio, 122, 81, 1, 6, Color("#2a1a10"))
	_r(medio, 120, 87, 5, 6, Color("#3a3a44"))
	_r(medio, 121, 88, 3, 4, Color("#ffd060"))
	# vías de vagoneta que salen de la mina, y una vagoneta volcada
	for x in range(100, 320, 6):
		_r(medio, x, 126, 4, 2, Color("#5a3a22"))
	_r(medio, 100, 125, 220, 1, Color("#9aa0ac"))
	_r(medio, 196, 112, 18, 10, Color("#5a5e68"))
	_r(medio, 196, 112, 18, 2, Color("#7a7e88"))
	_elipse(medio, 199, 123, 2, 2, Color("#2a2a30"))
	_elipse(medio, 210, 123, 2, 2, Color("#2a2a30"))
	for k in 4:
		_r(medio, 214 + k * 3, 121 - k, 2, 2, Color("#6ab0e8"))   # cristales azules caídos
	# pinos nevados a la derecha
	for k in 5:
		var px := 236 + k * 18 + r.randi() % 6
		var ph := 34 + r.randi() % 26
		_r(medio, px - 1, 130 - 8, 3, 8, Color("#4a2e1e"))
		for j in ph:
			var ancho := 1 + j / 3
			_r(medio, px - ancho, 130 - 8 - ph + j, ancho * 2 + 1, 1, Color("#1c4a34") if (j % 7) > 1 else nieve)
	# estandarte rasgado del reino, con su bandera inventada
	_r(medio, 156, 40, 2, 70, Color("#4a3a2a"))
	bandera(medio, 158, 42, 18, 26, "Valderach")
	_p(medio, 175, 67, Color(0, 0, 0, 0))
	_p(medio, 174, 67, Color(0, 0, 0, 0))
	# copos que caen quietos en la imagen
	for k in 40:
		_p(medio, r.randi() % 320, r.randi() % 120, nieve)

## 0.8.8 · Isla Brumosa al fondo: el mar, colinas lejanas grises y colinas verdes cerca,
## con muros de piedra seca, un faro y casitas blancas. La niebla solo toca lo más lejano.
func _lejos_isla(lejos: Image, r: RandomNumberGenerator, col: Color) -> void:
	for i in 320:
		for j in 110:
			lejos.set_pixel(i, j, Color(0, 0, 0, 0))
	# el mar
	_r(lejos, 0, 66, 320, 44, Color("#4e7a84"))
	for k in 24:
		_r(lejos, r.randi() % 300, 68 + r.randi() % 30, 8, 1, Color("#8ab0b4"))
	# una isla lejana con un faro
	for i in range(240, 320):
		var hh: float = max(0.0, 14.0 - abs(i - 282.0) * 0.4)
		_r(lejos, i, int(66 - hh), 1, int(hh), Color("#7a9088"))
	_r(lejos, 280, 36, 5, 16, Color("#f0eee4"))
	_r(lejos, 280, 40, 5, 3, Color("#c03a2a"))
	_r(lejos, 280, 46, 5, 3, Color("#c03a2a"))
	_r(lejos, 279, 33, 7, 3, Color("#3a3a40"))
	_p(lejos, 282, 34, Color("#ffe080"))
	# colinas verdes que bajan hasta el mar
	for i in 320:
		var hh: float = 26.0 + sin(i * 0.018) * 12.0 + sin(i * 0.047 + 1.0) * 5.0
		if i > 200:
			hh -= (i - 200) * 0.18
		if hh < 2.0:
			continue
		_r(lejos, i, int(110 - hh), 1, int(hh), col)
		_r(lejos, i, int(110 - hh * 0.45), 1, int(hh * 0.45), col.darkened(0.1))
		_p(lejos, i, int(110 - hh), col.lightened(0.2))
	# muros de piedra seca que cruzan las colinas
	for k in 3:
		for i in range(0, 200, 2):
			var hh2: float = 26.0 + sin(i * 0.018) * 12.0 + sin(i * 0.047 + 1.0) * 5.0
			_p(lejos, i, int(110 - hh2 * (0.75 - k * 0.22)), Color("#b8b8a8"))
	# casitas blancas con tejado de paja
	for cx in [30, 64, 150]:
		var hh3: float = 26.0 + sin(cx * 0.018) * 12.0 + sin(cx * 0.047 + 1.0) * 5.0
		var cy := int(110 - hh3) + 4
		_r(lejos, cx, cy, 12, 7, Color("#f0eee4"))
		_r(lejos, cx - 1, cy - 4, 14, 4, Color("#a8884a"))
		_p(lejos, cx + 4, cy + 3, Color("#c03a2a"))
	# un poco de niebla solo sobre el mar y lo lejano
	for j in range(30, 72):
		for i in 320:
			var c0 := lejos.get_pixel(i, j)
			if c0.a > 0.5:
				lejos.set_pixel(i, j, c0.lerp(Color("#e8eef0"), 0.14))

## 0.8.8 · Las ruinas en Isla Brumosa, rehechas: una torre redonda alta sobre un montículo,
## una capilla sin tejado con ventanas en punta, una cruz de piedra en pie y un muro de piedra seca
func _medio_isla(medio: Image, r: RandomNumberGenerator) -> void:
	var musgo := Color("#4a7a3a")
	var cil := [Color("#4e524c"), Color("#6a6e68"), Color("#82867e"), Color("#9a9e96"), Color("#8a8e86"), Color("#6a6e68")]
	# la torre redonda: sombreada como un cilindro, con la punta rota
	for i in 24:
		var c: Color = cil[min(i / 4, 5)]
		var top := 26 + int(abs(sin(i * 0.9)) * 5.0) + (8 if i > 15 else 0)
		_r(medio, 30 + i, top, 1, 100 - top + 22, c)
	for j in range(34, 118, 6):
		for i in range(31, 53, 1):
			if (i + j / 6) % 5 == 0:
				_p(medio, i, j, Color("#5e625c"))
	_r(medio, 39, 58, 6, 10, Color("#1e1e22"))
	_elipse(medio, 42, 58, 3, 3, Color("#1e1e22"))
	_r(medio, 40, 36, 4, 7, Color("#1e1e22"))
	for k in 18:
		_p(medio, 30 + r.randi() % 24, 70 + r.randi() % 50, musgo)
	# el montículo de hierba bajo la torre
	for x in 120:
		var h: float = max(0.0, 16.0 - abs(x - 42.0) * 0.2)
		if h > 0.0:
			_r(medio, x, int(122 - h), 1, int(h) + 8, Color("#3e6e34"))
			_p(medio, x, int(122 - h), Color("#6aa050"))
	# la capilla sin tejado: un muro largo con ventanas en punta y el muro del fondo alto
	var piedra := Color("#8a8e86")
	var piedra_o := Color("#686c64")
	_r(medio, 140, 78, 80, 44, piedra)
	_r(medio, 140, 78, 80, 2, piedra.lightened(0.12))
	for j in range(84, 122, 6):
		_r(medio, 140, j, 80, 1, piedra_o)
	for k in 3:
		var ax := 150 + k * 22
		_r(medio, ax, 92, 10, 18, Color(0, 0, 0, 0))
		for j in 5:
			_r(medio, ax + j, 87 + j, 10 - j * 2, 1, Color(0, 0, 0, 0))
	_r(medio, 214, 66, 24, 56, piedra_o)
	_r(medio, 214, 66, 4, 56, piedra_o.darkened(0.15))
	for j in 12:
		_r(medio, 214 + j, 66 - j, 24 - j * 2, 1, piedra_o)
	_r(medio, 223, 74, 6, 14, Color(0, 0, 0, 0))
	for j in 3:
		_r(medio, 223 + j, 71 + j, 6 - j * 2, 1, Color(0, 0, 0, 0))
	for k in 34:
		var hx := 140 + r.randi() % 98
		var hy := 60 + r.randi() % 56
		if medio.get_pixel(hx, hy).a > 0.5:
			_r(medio, hx, hy, 1, 2 + r.randi() % 4, musgo)
	# una cruz de piedra con su anillo, en pie
	_r(medio, 264, 90, 4, 32, piedra)
	_r(medio, 257, 96, 18, 4, piedra)
	for k in 12:
		var a := k * PI / 6
		_p(medio, 266 + int(round(cos(a) * 6)), 98 + int(round(sin(a) * 6)), piedra_o)
	# un muro bajo de piedra seca
	for x in range(240, 320, 5):
		_r(medio, x, 112, 4, 4, piedra if x % 10 else piedra_o)
		_r(medio, x + 2, 116, 4, 6, piedra_o if x % 10 else piedra)
	# estandarte rasgado del reino, con su bandera inventada
	_r(medio, 112, 52, 2, 70, Color("#4a3a2a"))
	bandera(medio, 114, 54, 18, 26, "Isla Brumosa")
	_p(medio, 131, 79, Color(0, 0, 0, 0))
	_p(medio, 130, 79, Color(0, 0, 0, 0))
	# una niebla muy baja, solo a ras de suelo
	for j in range(112, 130):
		var a := (j - 112) / 18.0 * 0.22
		for i in 320:
			var c0 := medio.get_pixel(i, j)
			if c0.a > 0.5:
				medio.set_pixel(i, j, c0.lerp(Color("#e0e8e8"), a))

## 0.8.6 · El paso del Gran Muro: la puerta grande abierta, la barrera de madera,
## la caseta del guardia, banderas del reino al que entras y una fila de viajeros con carretas
func _medio_paso(medio: Image, r: RandomNumberGenerator, reino: String) -> void:
	var piedra := Color("#a09a8c")
	var piedra_o := Color("#7a7468")
	# el muro, alto y largo, con almenas
	_r(medio, 0, 30, 320, 100, piedra)
	for k in 40:
		_r(medio, k * 8, 24, 5, 6, piedra)
		_r(medio, k * 8 + (k % 3) * 2, 44 + (k % 5) * 14, 6, 1, piedra_o)
	# dos torres a los lados de la puerta, con la bandera del reino
	for tx in [96, 196]:
		_r(medio, tx, 6, 28, 124, piedra.lightened(0.06))
		_r(medio, tx, 6, 5, 124, piedra_o)
		for m in 4:
			_r(medio, tx + m * 7, 0, 5, 6, piedra.lightened(0.06))
		_r(medio, tx + 11, 20, 6, 10, Color("#2a2a30"))
		bandera(medio, tx + 5, 40, 18, 26, reino)
	# la puerta en arco, abierta, con el rastrillo subido
	_r(medio, 124, 50, 72, 80, Color("#2a2420"))
	_elipse(medio, 160, 52, 36, 22, Color("#2a2420"))
	for k in 9:
		_r(medio, 128 + k * 8, 34, 2, 10, Color("#5a5a60"))
	_r(medio, 124, 42, 72, 2, Color("#5a5a60"))
	# luz del otro lado del muro, por la puerta
	_r(medio, 132, 70, 56, 60, Color("#f0dca0"))
	_elipse(medio, 160, 70, 28, 14, Color("#f0dca0"))
	_r(medio, 132, 100, 56, 30, Color("#c8b888"))
	# la barrera de madera a rayas con los colores del reino
	var cs: Array = Mundo.INFO_REINOS.get(reino, {}).get("bandera", ["#8a2a2a", "#f0f0f0", "#888888"])
	_r(medio, 120, 104, 6, 26, Color("#5a3a22"))
	for k in 10:
		_r(medio, 126 + k * 8, 106, 8, 4, Color(cs[0]) if k % 2 == 0 else Color(cs[1]))
	# la caseta del guardia
	_r(medio, 232, 84, 34, 46, Color("#8a6a48"))
	for j in 10:
		_r(medio, 229 + j, 74 + j, 40 - j * 2, 1, Color(cs[0]))
	_r(medio, 240, 94, 16, 10, Color("#f0dca0"))
	_r(medio, 247, 94, 1, 10, Color("#5a3a22"))
	# la fila de viajeros: una carreta con sacos y un burro
	_r(medio, 20, 104, 44, 14, Color("#8a5a30"))
	_r(medio, 22, 96, 12, 8, Color("#d8c8a0"))
	_r(medio, 36, 94, 12, 10, Color("#c8b890"))
	_r(medio, 50, 98, 10, 6, Color("#d8c8a0"))
	_elipse(medio, 28, 120, 6, 6, Color("#4a3020"))
	_elipse(medio, 56, 120, 6, 6, Color("#4a3020"))
	_r(medio, 68, 104, 18, 9, Color("#8a8078"))
	_r(medio, 84, 98, 6, 8, Color("#8a8078"))
	_r(medio, 85, 95, 2, 4, Color("#8a8078"))
	for k in 4:
		_r(medio, 69 + k * 5, 113, 2, 9, Color("#6a6058"))
	# faroles en el muro
	for lx in [60, 270, 300]:
		_r(medio, lx, 60, 5, 7, Color("#3a3a44"))
		_r(medio, lx + 1, 61, 3, 5, Color("#ffd060"))

## 0.8.6 · Cenizal al fondo: el gran volcán humeante, la bahía y, en la ladera,
## la ciudad de casas de colores apiñadas con cúpulas y ropa tendida
func _lejos_cenizal(lejos: Image, r: RandomNumberGenerator, col: Color) -> void:
	for i in 320:
		for j in 110:
			lejos.set_pixel(i, j, Color(0, 0, 0, 0))
	# el mar de la bahía, abajo
	_r(lejos, 0, 92, 320, 18, Color("#3a5a7a"))
	for k in 14:
		_r(lejos, r.randi() % 300, 94 + r.randi() % 14, 8, 1, Color("#7a9ab8"))
	# el volcán: un cono ancho con dos cumbres y lava en las grietas
	for i in 320:
		var d: float = abs(i - 210.0)
		var hh: float = max(0.0, 92.0 - d * 0.62) + (6.0 if d < 30 else 0.0) - (8.0 if d < 10 else 0.0)
		if hh > 0:
			_r(lejos, i, int(100 - hh), 1, int(hh), col)
			_p(lejos, i, int(100 - hh), col.lightened(0.15))
	for k in 3:
		var lx := 200 + k * 9
		for j in 16:
			_p(lejos, lx + int(sin(j * 0.6 + k) * 2.0), 18 + j * 2, Color("#ff7030"))
	# el humo que sale del cráter
	for k in 6:
		_elipse(lejos, 210 + k * 7, 8 - k * 2, 8 + k * 2, 5 + k, Color(0.35, 0.3, 0.32, 0.75 - k * 0.08))
	# la ciudad en la ladera: casas de colores apiñadas, con cúpulas
	var colores := [Color("#e0a050"), Color("#d86a4a"), Color("#f0d080"), Color("#c8b090"), Color("#e88a70")]
	for k in 26:
		var cx := 4 + k * 6 + r.randi() % 3
		var alto := 10 + r.randi() % 14
		_r(lejos, cx, 96 - alto, 7, alto, colores[k % colores.size()])
		_p(lejos, cx + 2, 96 - alto + 4, Color("#3a2a2a"))
		_p(lejos, cx + 4, 96 - alto + 8, Color("#3a2a2a"))
	for dx in [30, 92]:
		_elipse(lejos, dx, 68, 6, 6, Color("#e8e0c8"))
		_r(lejos, dx - 6, 68, 13, 8, Color("#e8e0c8"))
		_p(lejos, dx, 61, Color("#e0b030"))

## 0.8.8 · Las ruinas en Cenizal, rehechas: un templo antiguo hundido en la ceniza
## (columnas del mismo alto con su viga, dos rotas y una caída) y un arco de ladrillo medio enterrado
func _medio_cenizal(medio: Image, r: RandomNumberGenerator) -> void:
	var marmol := Color("#cbbba0")
	var marmol_o := Color("#8e7c66")
	var oscuro := Color("#5e5048")
	# el basamento del templo, con escalones
	_r(medio, 18, 100, 154, 22, marmol_o)
	_r(medio, 22, 96, 146, 4, marmol)
	_r(medio, 26, 92, 138, 4, marmol.darkened(0.06))
	# cinco columnas: tres enteras, dos rotas
	var altos := [48, 48, 26, 48, 14]
	for k in 5:
		var cx := 30 + k * 28
		var alto: int = altos[k]
		var top := 92 - alto
		_r(medio, cx, top, 12, alto, marmol)
		_r(medio, cx, top, 3, alto, marmol_o)
		_r(medio, cx + 11, top, 1, alto, oscuro)
		for i in [5, 8]:
			_r(medio, cx + i, top, 1, alto, marmol_o.lightened(0.15))
		if alto == 48:
			_r(medio, cx - 2, top - 3, 16, 3, marmol.lightened(0.08))
		else:
			for i in 12:
				_p(medio, cx + i, top + (i * 5) % 3, Color(0, 0, 0, 0))
	# la viga que todavía une las dos primeras columnas, con un trozo de frontón
	_r(medio, 26, 36, 46, 7, marmol)
	_r(medio, 26, 42, 46, 1, oscuro)
	for j in 9:
		_r(medio, 30 + j * 2, 27 + j, 34 - j * 4 + 8, 1, marmol.darkened(0.04))
	for j in 9:
		_r(medio, 58 + j, 27 + j, 9 - j, 1, Color(0, 0, 0, 0))
	# una columna caída delante
	_r(medio, 110, 110, 40, 9, marmol)
	_r(medio, 110, 117, 40, 2, marmol_o)
	_elipse(medio, 150, 114, 3, 5, marmol_o)
	for i in range(114, 148, 6):
		_r(medio, i, 110, 1, 9, marmol_o.lightened(0.1))
	# el arco de ladrillo medio enterrado, a la derecha
	var lad := Color("#9a5034")
	_r(medio, 222, 66, 12, 56, lad)
	_r(medio, 270, 66, 12, 56, lad)
	_elipse(medio, 252, 68, 30, 16, lad)
	_elipse(medio, 252, 70, 18, 11, Color(0, 0, 0, 0))
	_r(medio, 234, 70, 36, 52, Color(0, 0, 0, 0))
	for j in range(70, 122, 5):
		_r(medio, 222, j, 12, 1, lad.darkened(0.2))
		_r(medio, 270, j, 12, 1, lad.darkened(0.2))
	_r(medio, 222, 66, 3, 56, lad.darkened(0.15))
	# la ceniza que lo cubre todo: más alta a la derecha, donde está el arco
	var ceniza := Color("#625a58")
	for i in 320:
		var hh := 10 + int(sin(i * 0.05) * 3.0 + sin(i * 0.13) * 2.0)
		if i > 200:
			hh += int(min(16.0, (i - 200) * 0.3))
		_r(medio, i, 122 - hh, 1, hh + 8, ceniza)
		_p(medio, i, 122 - hh, ceniza.lightened(0.18))
	# grietas de lava que brillan entre la ceniza
	for k in 6:
		var gx := 10 + k * 52 + r.randi() % 20
		for j in 7:
			_p(medio, gx + j * 2 + int(sin(j) * 2.0), 117 + (j % 3), Color("#ff6a20"))
			_p(medio, gx + j * 2 + 1, 117 + (j % 3), Color("#ffb040"))
	# estandarte rasgado del reino, con su bandera inventada
	_r(medio, 196, 46, 2, 70, Color("#4a3a2a"))
	bandera(medio, 198, 48, 18, 26, "Cenizal")
	_p(medio, 215, 73, Color(0, 0, 0, 0))
	_p(medio, 214, 73, Color(0, 0, 0, 0))
	# unas pocas brasas en el aire
	for k in 16:
		_p(medio, r.randi() % 320, 20 + r.randi() % 80, Color("#ff9040") if k % 2 == 0 else Color("#ffd080"))

## 0.8.7 · Mareluz al fondo: el mar Caribe turquesa, un puerto con barcos de vela,
## palmeras y la ciudad colonial con su catedral de piedra dorada
func _lejos_mareluz(lejos: Image, r: RandomNumberGenerator, col: Color) -> void:
	for i in 320:
		for j in 110:
			lejos.set_pixel(i, j, Color(0, 0, 0, 0))
	# el mar turquesa
	_r(lejos, 0, 74, 320, 36, Color("#2aa8b8"))
	_r(lejos, 0, 74, 320, 6, Color("#7ad8d8"))
	for k in 18:
		_r(lejos, r.randi() % 300, 80 + r.randi() % 28, 9, 1, Color("#b8f0f0"))
	# barcos de vela en el puerto
	for bx in [30, 120, 268]:
		_r(lejos, bx, 80, 26, 5, Color("#6a4226"))
		_r(lejos, bx + 3, 79, 20, 1, Color("#8a5a32"))
		_r(lejos, bx + 12, 54, 1, 26, Color("#4a2e1a"))
		_r(lejos, bx + 5, 58, 7, 12, Color("#f4efe4"))
		_r(lejos, bx + 14, 60, 7, 12, Color("#f4efe4"))
		_r(lejos, bx + 12, 52, 5, 3, Color("#1a5a7a"))
	# la ciudad colonial al otro lado de la bahía: casas bajas de colores y la catedral
	var colores := [Color("#f0d0a0"), Color("#e8a8a0"), Color("#a8d0c0"), Color("#f0e0b8"), Color("#d8b8e0")]
	for k in 20:
		var cx := 150 + k * 6
		var alto := 8 + (k * 5) % 7
		_r(lejos, cx, 74 - alto, 6, alto, colores[k % colores.size()])
		_r(lejos, cx, 74 - alto, 6, 1, Color("#b06a4a"))
	_r(lejos, 196, 44, 22, 30, Color("#e0c088"))
	_r(lejos, 200, 36, 6, 8, Color("#e0c088"))
	_elipse(lejos, 207, 52, 4, 5, Color("#4a3a2a"))
	# palmeras
	for px in [12, 96, 240, 304]:
		for j in 26:
			_p(lejos, px + j / 6, 100 - j, Color("#7a5a3a"))
		var top := Vector2(px + 4, 74)
		for k in 6:
			var ang := -PI + k * PI / 5
			_linea(lejos, top, top + Vector2(cos(ang) * 10, sin(ang) * 4 + 4), Color("#2a8a3a"))

## 0.8.8 · Un patio distinto para cada academia:
##   Easton (azul, águila): claustro luminoso con tejados de azulejo azul, un jardín de curación y un águila de piedra
##   Walkis (rojo, lobo): patio de entrenamiento de piedra oscura, muñecos de práctica, estacas y un lobo de hierro
##   Saint Ars (oro, orca): palacio de mármol blanco con remates dorados, setos recortados y una fuente con una orca
func _medio_patio(medio: Image, r: RandomNumberGenerator, esc: String) -> void:
	match esc:
		"W":
			_patio_walkis(medio, r)
		"S":
			_patio_saint_ars(medio, r)
		_:
			_patio_easton(medio, r)

func _patio_easton(medio: Image, r: RandomNumberGenerator) -> void:
	var pared := Color("#ece4d4")
	var sombra := Color("#c4b8a2")
	var azul := Color("#2f6fdf")
	var azul_o := Color("#1e4a9a")
	# el claustro: un muro claro con arcos y un tejado de azulejo azul encima
	_r(medio, 0, 62, 320, 60, pared)
	for x in 320:
		var y0 := 52 + (x % 4) / 2
		_r(medio, x, y0, 1, 10, azul if (x / 4) % 2 == 0 else azul_o)
	_r(medio, 0, 61, 320, 2, azul_o.darkened(0.2))
	for k in 8:
		var ax := k * 40 + 10
		_elipse(medio, ax + 10, 82, 10, 9, Color("#4a6a8a"))
		_r(medio, ax, 82, 20, 40, Color("#4a6a8a"))
		_r(medio, ax + 2, 92, 16, 30, Color("#5a7a9a"))
		_r(medio, ax - 4, 66, 4, 56, sombra)
	# la torre del reloj, en el centro, con su cúpula azul
	_r(medio, 140, 24, 40, 38, pared)
	_r(medio, 140, 24, 6, 38, sombra)
	_elipse(medio, 160, 24, 20, 12, azul)
	_elipse(medio, 156, 20, 8, 5, azul.lightened(0.25))
	_r(medio, 159, 6, 2, 8, Color("#d8b040"))
	_elipse(medio, 160, 40, 8, 8, Color("#fff6d8"))
	_elipse(medio, 160, 40, 6, 6, Color("#2a3a5a"))
	_r(medio, 160, 36, 1, 4, Color("#fff6d8"))
	_r(medio, 160, 40, 3, 1, Color("#fff6d8"))
	# estandartes azules con el águila
	for bx in [56, 256]:
		_r(medio, bx, 66, 14, 24, azul)
		_r(medio, bx, 90, 7, 3, azul)
		_r(medio, bx + 7, 90, 7, 2, azul)
		# un águila blanca con las alas abiertas
		for q in 5:
			_p(medio, bx + 2 + q, 72 + q / 2, Color.WHITE)
			_p(medio, bx + 11 - q, 72 + q / 2, Color.WHITE)
		_r(medio, bx + 6, 73, 2, 6, Color.WHITE)
		_p(medio, bx + 7, 72, Color("#e0a030"))
		_p(medio, bx + 5, 79, Color.WHITE)
		_p(medio, bx + 8, 79, Color.WHITE)
	# el jardín de curación: arriates con flores y plantas
	for k in 4:
		var jx := 12 + k * 82
		_r(medio, jx, 112, 42, 10, Color("#8a6a48"))
		_r(medio, jx, 112, 42, 2, Color("#a8886a"))
		for q in 7:
			_elipse(medio, jx + 4 + q * 6, 109, 4, 4, Color("#3e8a3a"))
			_p(medio, jx + 4 + q * 6, 107, [Color("#ff7aa8"), Color("#ffe060"), Color("#9ad0ff")][(q + k) % 3])
	# el águila de piedra sobre su pedestal
	_r(medio, 190, 96, 16, 26, sombra)
	_r(medio, 188, 94, 20, 3, pared)
	_r(medio, 195, 80, 6, 14, Color("#d0c8b8"))
	for j in 6:
		_r(medio, 184 + j, 78 + j, 8 - j, 1, Color("#d0c8b8"))
		_r(medio, 204 - j, 78 + j, 8 - j, 1, Color("#d0c8b8"))
	_r(medio, 196, 76, 4, 4, Color("#d0c8b8"))
	_p(medio, 200, 77, Color("#e0a030"))

func _patio_walkis(medio: Image, r: RandomNumberGenerator) -> void:
	var piedra := Color("#7a6e6a")
	var sombra := Color("#5a504e")
	var rojo := Color("#d33a3a")
	# un muro alto de piedra oscura, con almenas y antorchas
	_r(medio, 0, 58, 320, 64, piedra)
	for j in range(64, 122, 8):
		for x in range(((j / 8) % 2) * 9, 320, 18):
			_r(medio, x, j, 1, 8, sombra)
		_r(medio, 0, j, 320, 1, sombra)
	for k in 20:
		_r(medio, k * 16, 52, 10, 6, piedra)
	# una puerta grande de madera con herrajes
	_r(medio, 140, 72, 40, 50, Color("#4a2e1e"))
	_elipse(medio, 160, 72, 20, 12, Color("#4a2e1e"))
	for x in range(144, 178, 8):
		_r(medio, x, 66, 1, 56, Color("#2e1c12"))
	_r(medio, 140, 84, 40, 2, Color("#3a3a40"))
	_r(medio, 140, 104, 40, 2, Color("#3a3a40"))
	# estandartes rojos rasgados con el lobo
	for bx in [70, 236]:
		_r(medio, bx, 62, 16, 30, rojo)
		for q in 4:
			_r(medio, bx + q * 4, 92, 3, 2 + (q % 2) * 3, rojo)
		_r(medio, bx + 4, 70, 8, 6, Color("#2a2020"))
		_p(medio, bx + 4, 69, Color("#2a2020"))
		_p(medio, bx + 11, 69, Color("#2a2020"))
		_p(medio, bx + 6, 72, rojo)
	# antorchas
	for tx in [40, 120, 200, 280]:
		_r(medio, tx, 74, 3, 10, Color("#4a2e1e"))
		_elipse(medio, tx + 1, 71, 3, 4, Color("#ff9030"))
		_p(medio, tx + 1, 70, Color("#ffe080"))
	# muñecos de práctica de paja con su poste, y una valla de estacas
	for dx in [26, 214]:
		_r(medio, dx + 6, 92, 3, 30, Color("#6a4226"))
		_r(medio, dx, 96, 15, 3, Color("#6a4226"))
		_elipse(medio, dx + 7, 100, 6, 8, Color("#c8a050"))
		_elipse(medio, dx + 7, 88, 4, 4, Color("#c8a050"))
		_r(medio, dx + 2, 101, 10, 2, Color("#a83030"))
	for x in range(96, 132, 5):
		_r(medio, x, 106, 3, 16, Color("#5a3a22"))
		_p(medio, x + 1, 105, Color("#5a3a22"))
	_r(medio, 96, 110, 36, 2, Color("#4a2e1a"))
	# el lobo de hierro, aullando sobre una roca
	_r(medio, 262, 108, 30, 14, sombra)
	_r(medio, 266, 96, 18, 12, Color("#3a3a42"))
	_r(medio, 282, 86, 6, 12, Color("#3a3a42"))
	for j in 6:
		_r(medio, 284 + j / 2, 80 + j, 4, 1, Color("#3a3a42"))
	_p(medio, 285, 82, Color("#3a3a42"))
	_r(medio, 262, 98, 5, 3, Color("#3a3a42"))
	_p(medio, 285, 88, Color("#ff5040"))

func _patio_saint_ars(medio: Image, r: RandomNumberGenerator) -> void:
	var marmol := Color("#f4f0e8")
	var sombra := Color("#cfc6b6")
	var oro := Color("#e8b000")
	# la fachada del palacio: columnas de mármol, ventanas altas y una cornisa dorada
	_r(medio, 0, 50, 320, 72, marmol)
	_r(medio, 0, 46, 320, 4, oro)
	_r(medio, 0, 50, 320, 2, oro.darkened(0.2))
	for k in 11:
		var cx := 6 + k * 30
		_r(medio, cx, 54, 8, 68, Color("#fffaf0"))
		_r(medio, cx, 54, 2, 68, sombra)
		_r(medio, cx - 2, 52, 12, 3, oro)
		if k < 10:
			_r(medio, cx + 13, 62, 12, 26, Color("#5a7aa8"))
			_elipse(medio, cx + 19, 62, 6, 5, Color("#5a7aa8"))
			_r(medio, cx + 18, 58, 2, 30, marmol)
			_p(medio, cx + 15, 66, Color("#d8e8ff"))
	# un frontón en el centro con el escudo de la orca
	for j in 14:
		_r(medio, 130 + j * 2, 32 + j, 60 - j * 4, 1, marmol)
	_r(medio, 126, 44, 68, 2, oro)
	_elipse(medio, 160, 40, 5, 4, oro)
	# setos recortados con bolas
	for k in 6:
		var sx := 10 + k * 54
		_r(medio, sx, 108, 30, 14, Color("#2e6a34"))
		_r(medio, sx, 108, 30, 2, Color("#4a8a46"))
		_elipse(medio, sx + 15, 102, 6, 6, Color("#2e6a34"))
		_elipse(medio, sx + 13, 100, 3, 3, Color("#4a8a46"))
	# la fuente con la orca de mármol y agua que salta
	_r(medio, 132, 104, 56, 18, sombra)
	_r(medio, 132, 104, 56, 3, marmol)
	_r(medio, 136, 106, 48, 4, Color("#6ab0e8"))
	_r(medio, 154, 88, 12, 16, sombra)
	_r(medio, 154, 88, 3, 16, sombra.darkened(0.15))
	_r(medio, 152, 86, 16, 3, oro)
	_elipse(medio, 160, 82, 10, 5, Color("#2a2a34"))
	_elipse(medio, 158, 84, 6, 2, Color("#f4f0e8"))
	_r(medio, 166, 76, 3, 5, Color("#2a2a34"))
	_r(medio, 151, 82, 3, 4, Color("#2a2a34"))
	for k in 5:
		_p(medio, 160 - 6 + k * 3, 74 + abs(k - 2) * 2, Color("#9ad0ff"))
		_p(medio, 160 - 6 + k * 3, 76 + abs(k - 2) * 2, Color("#c8e8ff"))
	# estandartes dorados
	for bx in [62, 244]:
		_r(medio, bx, 58, 12, 22, oro)
		_r(medio, bx, 80, 6, 3, oro)
		_r(medio, bx + 3, 64, 6, 3, Color("#2a2a34"))

## 0.8.8 · El Salón del Consejo de los Visionarios, donde se hacen las Pruebas de Ascenso:
## al fondo, ventanales altos con las banderas de los cinco reinos; delante, columnas de mármol oscuro,
## el estrado con los ocho asientos de los Visionarios y lámparas de velas colgando
func oro_c() -> Color:
	return Color("#d8b040")

func _lejos_consejo(r: RandomNumberGenerator) -> Image:
	var lejos := _img(320, 110)
	var muro := Color("#2a2234")
	_r(lejos, 0, 0, 320, 110, muro)
	for j in range(0, 110, 10):
		_r(lejos, 0, j, 320, 1, muro.darkened(0.2))
	var reinos := ["Aurenmark", "Valderach", "Isla Brumosa", "Cenizal", "Mareluz"]
	for k in 5:
		var vx := 18 + k * 64
		# ventanal en punta con luz de luna
		_r(lejos, vx, 22, 28, 64, Color("#3a4a7a"))
		for j in 10:
			_r(lejos, vx + j, 12 + j, 28 - j * 2, 1, Color("#3a4a7a"))
		_r(lejos, vx + 13, 12, 2, 74, muro)
		_r(lejos, vx, 50, 28, 2, muro)
		_p(lejos, vx + 5, 28, Color("#c8d8ff"))
		_p(lejos, vx + 20, 60, Color("#c8d8ff"))
		# la bandera de cada reino colgada entre las ventanas
		_r(lejos, vx + 37, 24, 1, 4, oro_c())
		bandera(lejos, vx + 30, 28, 16, 22, reinos[k])
	return lejos

## 0.9.1 · El Gran Comedor de la academia: muro de piedra, ventanales, estandartes de las tres escuelas
func _lejos_comedor(r: RandomNumberGenerator) -> Image:
	var lejos := _img(320, 110)
	var muro := Color("#3a2a22")
	_r(lejos, 0, 0, 320, 110, muro)
	for j in range(0, 110, 8):
		for i in range(0, 320, 16):
			_r(lejos, i + (8 if (j / 8) % 2 == 1 else 0), j, 1, 8, muro.darkened(0.25))
		_r(lejos, 0, j, 320, 1, muro.darkened(0.25))
	var escuelas := ["E", "W", "S", "E", "W", "S"]
	for k in 6:
		var vx := 10 + k * 54
		# ventanal en arco, con la noche y estrellas
		_r(lejos, vx, 26, 22, 54, Color("#1e2a4a"))
		for j in 8:
			_r(lejos, vx + j, 18 + j, 22 - j * 2, 1, Color("#1e2a4a"))
		_r(lejos, vx + 10, 18, 2, 62, muro.darkened(0.1))
		_p(lejos, vx + 4, 30, Color("#e8e8ff"))
		_p(lejos, vx + 16, 44, Color("#e8e8ff"))
		# estandarte de una escuela entre ventanal y ventanal
		var col: Color = Mundo.ESCUELAS[escuelas[k]]["color"]
		_r(lejos, vx + 30, 22, 14, 34, col)
		for j in 5:
			_r(lejos, vx + 30 + j, 56 + j, 14 - j * 2, 1, col)
		_r(lejos, vx + 29, 20, 16, 2, oro_c())
		_r(lejos, vx + 35, 32, 4, 8, Color("#f4ecd8"))
	return lejos

func _medio_comedor(medio: Image, r: RandomNumberGenerator) -> void:
	var madera := Color("#6a4628")
	var madera_c := Color("#8a6038")
	# la mesa de los profesores al fondo, sobre una tarima
	_r(medio, 70, 98, 180, 6, Color("#4a3020"))
	_r(medio, 80, 88, 160, 10, madera_c)
	_r(medio, 80, 88, 160, 2, madera_c.lightened(0.2))
	for k in 7:
		_r(medio, 92 + k * 22, 80, 10, 8, Color("#5a2a3a"))
		_r(medio, 94 + k * 22, 76, 6, 4, Color("#5a2a3a"))
	# dos mesas largas de los alumnos, con platos y velas
	for fila in 2:
		var y := 104 + fila * 12
		_r(medio, 10, y, 300, 5, madera)
		_r(medio, 10, y, 300, 1, madera_c)
		for k in 15:
			var x := 18 + k * 20
			_r(medio, x, y - 1, 6, 1, Color("#e8e0d0"))
			if k % 3 == 1:
				_r(medio, x + 2, y - 6, 2, 5, Color("#f4ecd8"))
				_p(medio, x + 2, y - 8, Color("#ffd060"))
				_p(medio, x + 3, y - 7, Color("#ffa030"))
	# lámparas de velas colgando del techo
	for lx in [60, 160, 260]:
		_r(medio, lx, 18, 1, 24, Color("#2a2020"))
		_r(medio, lx - 12, 42, 25, 2, oro_c())
		for q in 5:
			_r(medio, lx - 11 + q * 6, 37, 2, 5, Color("#f4ecd8"))
			_p(medio, lx - 11 + q * 6, 35, Color("#ffd060"))
			_p(medio, lx - 10 + q * 6, 36, Color("#ffa030"))

func _medio_consejo(medio: Image, r: RandomNumberGenerator) -> void:
	var marmol := Color("#4a4258")
	var marmol_c := Color("#6a6080")
	var oro := Color("#d8b040")
	# el estrado al fondo con los ocho asientos, uno de ellos vacío y oscuro
	_r(medio, 40, 104, 240, 18, Color("#3a3048"))
	_r(medio, 40, 104, 240, 2, oro)
	for k in 8:
		var sx := 52 + k * 28
		var silla := Color("#5a2a3a") if k != 5 else Color("#2a2030")
		_r(medio, sx, 84, 16, 20, silla)
		_r(medio, sx + 2, 78, 12, 6, silla)
		_r(medio, sx, 84, 16, 1, oro)
		_elipse(medio, sx + 8, 78, 6, 4, silla)
		_p(medio, sx + 8, 75, oro)
	# columnas de mármol oscuro con capitel dorado
	for k in 6:
		var cx := 4 + k * 64
		_r(medio, cx, 26, 16, 96, marmol)
		_r(medio, cx, 26, 4, 96, marmol.darkened(0.2))
		_r(medio, cx + 9, 26, 2, 96, marmol_c)
		_r(medio, cx - 3, 22, 22, 4, oro)
		_r(medio, cx - 3, 118, 22, 4, oro.darkened(0.2))
	# lámparas de velas colgando
	for lx in [100, 228]:
		_r(medio, lx, 18, 1, 26, Color("#2a2020"))
		_r(medio, lx - 12, 44, 25, 2, oro)
		for q in 5:
			_r(medio, lx - 11 + q * 6, 39, 2, 5, Color("#f4ecd8"))
			_p(medio, lx - 11 + q * 6, 37, Color("#ffd060"))
			_p(medio, lx - 10 + q * 6, 38, Color("#ffa030"))


## 0.8.8 · Las ruinas en Mareluz, rehechas: el baluarte de la fortaleza con su garita redonda
## en la esquina, un cañón viejo, los arcos de un convento caído con buganvillas y una palmera
func _medio_mareluz(medio: Image, r: RandomNumberGenerator) -> void:
	var piedra := Color("#d4bc92")
	var sombra := Color("#a48c66")
	var oscuro := Color("#6e5c44")
	# el baluarte: muro grueso con su cordón y troneras arriba
	_r(medio, 0, 70, 112, 52, piedra)
	for j in range(78, 122, 7):
		_r(medio, 0, j, 112, 1, sombra)
	for x in range(0, 112, 14):
		_r(medio, x + (7 if ((x / 14) % 2) else 0), 78, 1, 44, sombra.lightened(0.08))
	_r(medio, 0, 70, 112, 3, piedra.lightened(0.12))
	_r(medio, 111, 70, 1, 52, oscuro)
	for k in 6:
		var mx := 2 + k * 18
		_r(medio, mx, 62, 12, 8, piedra)
		_r(medio, mx, 62, 12, 1, piedra.lightened(0.15))
		_r(medio, mx + 11, 62, 1, 8, sombra)
	# la garita redonda en la esquina, con su cúpula y su repisa
	var gar := [sombra, piedra, piedra.lightened(0.08), piedra, sombra]
	for i in 18:
		_r(medio, 102 + i, 40, 1, 24, gar[min(i / 4, 4)])
	_elipse(medio, 111, 40, 9, 8, piedra.lightened(0.05))
	_elipse(medio, 113, 38, 4, 3, piedra.lightened(0.18))
	_r(medio, 110, 30, 2, 3, oscuro)
	for j in 10:
		_r(medio, 103 + j / 2, 64 + j, 16 - j, 1, sombra)
	_r(medio, 110, 48, 3, 8, Color("#2a2020"))
	# un cañón viejo sobre su cureña, delante del muro
	_r(medio, 26, 106, 30, 6, Color("#3a3a42"))
	_r(medio, 54, 105, 4, 8, Color("#2a2a30"))
	_r(medio, 26, 106, 30, 1, Color("#5a5a64"))
	_r(medio, 30, 112, 22, 4, Color("#6a4226"))
	_elipse(medio, 34, 117, 4, 4, Color("#4a2e1a"))
	_elipse(medio, 48, 117, 4, 4, Color("#4a2e1a"))
	# los arcos del convento caído, a la derecha
	var cal := Color("#e8d8b8")
	_r(medio, 206, 58, 92, 64, cal)
	_r(medio, 206, 58, 92, 3, cal.lightened(0.1))
	for k in 2:
		var ax := 218 + k * 40
		_elipse(medio, ax + 14, 78, 14, 13, Color(0, 0, 0, 0))
		_r(medio, ax, 78, 28, 44, Color(0, 0, 0, 0))
		_r(medio, ax - 2, 120, 32, 2, Color(0, 0, 0, 0))
	for j in 14:
		_r(medio, 270 + j * 2, 58, 30 - j * 2, j + 2, Color(0, 0, 0, 0))
	for k in 9:
		var lx := 208 + r.randi() % 86
		var ly := 64 + r.randi() % 50
		if medio.get_pixel(lx, ly).a > 0.5:
			_r(medio, lx, ly, 5, 2, Color("#b0603a"))
			_r(medio, lx + 1, ly + 3, 5, 2, Color("#b0603a"))
	_r(medio, 206, 58, 1, 64, sombra)
	# buganvillas encima del muro del convento
	for k in 7:
		var bx := 208 + k * 9 + r.randi() % 4
		_elipse(medio, bx, 57, 6, 4, Color("#2a7a3a"))
		for q in 6:
			_p(medio, bx - 5 + r.randi() % 10, 54 + r.randi() % 7, Color("#e040a0") if q % 2 else Color("#ff70c0"))
	# una palmera de tronco curvo, con cocos
	var tronco := Color("#8a6a42")
	var cima := Vector2(170, 46)
	for j in 76:
		var tx := 164 + int(sin(j * 0.035) * 7.0)
		_r(medio, tx, 122 - j, 3, 1, tronco if j % 4 else tronco.darkened(0.25))
		if j == 75:
			cima = Vector2(tx + 1, 122 - j)
	for k in 8:
		var ang := -PI + k * PI / 7 + 0.1
		var mitad := cima + Vector2(cos(ang) * 12, sin(ang) * 6 - 3)
		var punta := cima + Vector2(cos(ang) * 24, sin(ang) * 6 + 10)
		_linea(medio, cima, mitad, Color("#2a8a3a"), 2)
		_linea(medio, mitad, punta, Color("#1e6a2e"), 2)
	_elipse(medio, cima.x - 2, cima.y + 3, 2, 2, Color("#6a4a2a"))
	_elipse(medio, cima.x + 2, cima.y + 4, 2, 2, Color("#6a4a2a"))
	# estandarte rasgado del reino, con su bandera inventada
	_r(medio, 136, 46, 2, 76, Color("#4a3a2a"))
	bandera(medio, 138, 48, 18, 26, "Mareluz")
	_p(medio, 155, 73, Color(0, 0, 0, 0))
	_p(medio, 154, 73, Color(0, 0, 0, 0))

func fondo(etapa: int) -> Dictionary:
	var clave := "fondo|%d" % etapa
	# el patio lleva los colores de tu escuela
	var col_escuela: Color = Mundo.ESCUELAS.get(Juego.heroe.get("escuela", "E"), Mundo.ESCUELAS["E"])["color"]
	if etapa == 4:
		clave += str(Juego.heroe.get("escuela", "E"))
	# la infancia: aldea, calle de ciudad o mansión, según tu clase
	var clase: String = str(Juego.heroe.get("clase", "Pueblerino"))
	if etapa == 3:
		clave += clase
	# v0.8.2 · las ruinas están en el reino del villano: cada reino tiene su propio paisaje
	var reino: String = str(Juego.heroe.get("villano", {}).get("reino", "")) if etapa in [2, 11] else ""
	if etapa in [2, 11]:
		clave += reino
	# las ruinas de cada reino (el paso del muro, etapa 11, solo usa el reino para la bandera)
	var aurenmark: bool = reino == "Aurenmark" and etapa == 2
	var valderach: bool = reino == "Valderach" and etapa == 2
	var isla: bool = reino == "Isla Brumosa" and etapa == 2
	var cenizal: bool = reino == "Cenizal" and etapa == 2
	var mareluz: bool = reino == "Mareluz" and etapa == 2
	var ciudad: bool = etapa == 3 and clase == "Clase normal"
	var mansion: bool = etapa == 3 and clase == "Noble"
	if cache.has(clave):
		return cache[clave]
	var r := RandomNumberGenerator.new()
	r.seed = 1234 + etapa
	var cielo_a: Color
	var cielo_b: Color
	var lejos_c: Color
	var suelo_a: Color
	var suelo_b: Color
	match etapa:
		0:
			cielo_a = Color("#2a1850"); cielo_b = Color("#ff9a5a")
			lejos_c = Color("#3a2a60"); suelo_a = Color("#3e6a3a"); suelo_b = Color("#7a5a3a")
		1:
			cielo_a = Color("#3a7ae0"); cielo_b = Color("#bfe6ff")
			lejos_c = Color("#6a8ab0"); suelo_a = Color("#9a96a0"); suelo_b = Color("#c8c0b4")
		3:
			# el pueblo de noche, con el resplandor de las antorchas
			cielo_a = Color("#0e0a28"); cielo_b = Color("#a04830")
			lejos_c = Color("#2a2040"); suelo_a = Color("#6a5038"); suelo_b = Color("#8a6a48")
			if ciudad:
				suelo_a = Color("#5a5660"); suelo_b = Color("#7a7480")
			elif mansion:
				cielo_b = Color("#7a4a6a")
				suelo_a = Color("#9a9080"); suelo_b = Color("#c0b8a4")
		4:
			# el patio de la academia, de día (cada escuela con su luz)
			cielo_a = Color("#58a8f0"); cielo_b = Color("#e8f6ff")
			lejos_c = Color("#7aa070"); suelo_a = Color("#4a8a3a"); suelo_b = Color("#6aa850")
			match str(Juego.heroe.get("escuela", "E")):
				"W":
					# Walkis: tarde rojiza, colinas secas y tierra de entrenamiento
					cielo_a = Color("#5a3a6a"); cielo_b = Color("#f0a070")
					lejos_c = Color("#6a5a4a"); suelo_a = Color("#7a5a3e"); suelo_b = Color("#9a7a54")
				"S":
					# Saint Ars: mañana dorada, jardines y césped muy cuidado
					cielo_a = Color("#6ab0f0"); cielo_b = Color("#fff4d8")
					lejos_c = Color("#8ab07a"); suelo_a = Color("#5a9a48"); suelo_b = Color("#7ab860")
		13:
			# 0.9.1 · el Gran Comedor de la academia: de noche, dentro, madera y velas
			cielo_a = Color("#1a1210"); cielo_b = Color("#3a2618")
			lejos_c = Color("#3a2a20"); suelo_a = Color("#5a3e28"); suelo_b = Color("#7a5634")
		12:
			# 0.8.8 · el Salón del Consejo: de noche, dentro, mármol oscuro
			cielo_a = Color("#140e1e"); cielo_b = Color("#2a2234")
			lejos_c = Color("#2a2234"); suelo_a = Color("#3a3048"); suelo_b = Color("#5a4e6a")
		5:
			# el mercado de noche: cielo azul oscuro y tejados de la ciudad
			cielo_a = Color("#080c2a"); cielo_b = Color("#3a2a6a")
			lejos_c = Color("#1c1a3a"); suelo_a = Color("#4a4258"); suelo_b = Color("#6a6070")
		6:
			# la biblioteca prohibida: paredes de madera, de noche
			cielo_a = Color("#140c10"); cielo_b = Color("#3a2418")
			lejos_c = Color("#24160e"); suelo_a = Color("#5a3a22"); suelo_b = Color("#7a5232")
		8:
			# la frontera al atardecer: cielo morado, montañas frías y tierra pedregosa
			cielo_a = Color("#24143a"); cielo_b = Color("#e07a5a")
			lejos_c = Color("#4a3a5a"); suelo_a = Color("#6a5e50"); suelo_b = Color("#8a7a62")
		11:
			# 0.8.6 · el paso del muro: mañana clara, el Gran Muro con su puerta y un camino de piedra
			cielo_a = Color("#4a8ad8"); cielo_b = Color("#f0e4c8")
			lejos_c = Color("#6a8a5a"); suelo_a = Color("#8a7a62"); suelo_b = Color("#a89878")
		10:
			# el castillo del cielo: noche morada por encima de las nubes
			cielo_a = Color("#0a0620"); cielo_b = Color("#5a2a7a")
			lejos_c = Color("#2a1a40"); suelo_a = Color("#3a3048"); suelo_b = Color("#4e4460")
		_:
			cielo_a = Color("#1a0a1a"); cielo_b = Color("#c0402a")
			lejos_c = Color("#40202a"); suelo_a = Color("#3a2a2a"); suelo_b = Color("#5a3a30")
			if aurenmark:
				# Aurenmark: cielo de tarde muy azul que se vuelve dorado, colinas de trigo y tierra ocre
				cielo_a = Color("#2a5ab8"); cielo_b = Color("#f6c27a")
				lejos_c = Color("#b08a44"); suelo_a = Color("#a8824a"); suelo_b = Color("#c8a464")
			elif valderach:
				# Valderach: cielo frío y limpio, montañas azuladas y suelo de nieve pisada
				cielo_a = Color("#2a5aa0"); cielo_b = Color("#d8ecff")
				lejos_c = Color("#6a7a98"); suelo_a = Color("#c8d4e0"); suelo_b = Color("#e8eef6")
			elif isla:
				# Isla Brumosa: cielo gris de niebla, colinas muy verdes y hierba mojada
				cielo_a = Color("#5e7890"); cielo_b = Color("#dce6e2")
				lejos_c = Color("#4a9450"); suelo_a = Color("#4a7a3e"); suelo_b = Color("#5e9050")
			elif cenizal:
				# Cenizal: atardecer naranja con humo, el volcán oscuro y el suelo de ceniza
				cielo_a = Color("#3a2030"); cielo_b = Color("#f0905a")
				lejos_c = Color("#4a3438"); suelo_a = Color("#5a5250"); suelo_b = Color("#7a6e6a")
			elif mareluz:
				# Mareluz: cielo tropical muy azul que se vuelve dorado, y suelo de adoquines de piedra
				cielo_a = Color("#1a6ac0"); cielo_b = Color("#ffd8a0")
				lejos_c = Color("#2a8a5a"); suelo_a = Color("#9a8a72"); suelo_b = Color("#b8a888")
	# cielo
	var cielo := _img(1, 120)
	for j in 120:
		cielo.set_pixel(0, j, cielo_a.lerp(cielo_b, pow(j / 119.0, 1.4)))
	# capa lejana: montañas / colinas
	var lejos := _img(320, 110)
	var hgt := 60.0
	for i in 320:
		hgt += r.randf_range(-2.2, 2.2)
		hgt = clamp(hgt, 30, 85)
		var hh := hgt + sin(i / 320.0 * TAU) * 6
		_r(lejos, i, int(110 - hh), 1, int(hh), lejos_c)
		_p(lejos, i, int(110 - hh), lejos_c.lightened(0.15))
	if etapa == 5 or ciudad:
		# tejados de la ciudad en vez de montañas
		lejos = _img(320, 110)
		var x := 0
		while x < 320:
			var ancho := r.randi_range(18, 34)
			var alto := r.randi_range(30, 70)
			_r(lejos, x, 110 - alto, ancho, alto, lejos_c)
			for j in 8:
				_r(lejos, x - 2 + j, 110 - alto - 8 + j, ancho + 4 - j * 2, 1, lejos_c.lightened(0.08))
			for v in 3:
				if r.randf() < 0.5:
					_r(lejos, x + 4 + v * 8, 110 - alto + 10 + (v % 2) * 12, 3, 4, Color("#ffd27a"))
			x += ancho + 2
	elif etapa == 6:
		# estanterías altas al fondo, en sombra
		lejos = _img(320, 110)
		for k in 10:
			var sx := k * 32
			_r(lejos, sx + 2, 10, 28, 100, lejos_c)
			for j in 6:
				_r(lejos, sx + 2, 22 + j * 15, 28, 2, lejos_c.lightened(0.1))
				for b in 6:
					_r(lejos, sx + 4 + b * 4, 12 + j * 15, 3, 10, lejos_c.lightened(0.04 + 0.03 * ((b + j + k) % 3)))
	if etapa == 10:
		# un mar de nubes abajo y rocas flotantes a lo lejos
		lejos = _img(320, 110)
		for k in 5:
			var fx := 20 + k * 64 + r.randi() % 20
			var fy := 20 + r.randi() % 36
			var fw := r.randi_range(14, 30)
			_r(lejos, fx, fy, fw, 5, lejos_c.lightened(0.1))
			for j in 7:
				_r(lejos, fx + j * 2, fy + 5 + j, max(1, fw - j * 4), 1, lejos_c)
			_p(lejos, fx + fw / 2, fy - 1, Color("#c080ff"))
		for i in 320:
			var nh := 18.0 + sin(i * 0.09) * 5.0 + sin(i * 0.23) * 3.0
			for j in int(nh):
				lejos.set_pixel(i, 109 - j, Color("#6a4a8a").lerp(Color("#b090c8"), j / nh))
		for k in 40:
			_p(lejos, r.randi() % 320, r.randi() % 50, Color("#fff8e0"))
	if etapa == 8:
		# nieve en las cumbres
		for i in 320:
			for j in 110:
				var c0 := lejos.get_pixel(i, j)
				if c0.a > 0.5:
					if lejos.get_pixel(i, max(j - 6, 0)).a < 0.5:
						lejos.set_pixel(i, j, Color("#e8e4f4"))
					break
	if aurenmark:
		_lejos_aurenmark(lejos, r, lejos_c)
	if valderach:
		_lejos_valderach(lejos, r, lejos_c)
	if isla:
		_lejos_isla(lejos, r, lejos_c)
	if cenizal:
		_lejos_cenizal(lejos, r, lejos_c)
	if mareluz:
		_lejos_mareluz(lejos, r, lejos_c)
	if etapa == 12:
		lejos = _lejos_consejo(r)
	if etapa == 13:
		lejos = _lejos_comedor(r)
	if etapa in [0, 3, 5, 8]:
		for k in 30:
			_p(lejos, r.randi() % 320, r.randi() % 40, Color("#fff8d0"))
	if etapa == 5:
		_elipse(lejos, 260, 16, 9, 9, Color("#f4ecc8"))
		_elipse(lejos, 263, 14, 7, 7, cielo_a.lerp(cielo_b, 0.1))
	# capa media
	var medio := _img(320, 130)
	match etapa:
		0:
			for k in 9:
				var x := k * 36 + r.randi() % 12
				var alto := r.randi_range(70, 110)
				_r(medio, x + 7, 130 - alto + 20, 5, alto - 20, Color("#3a2418"))
				_elipse(medio, x + 9, 130 - alto + 22, 15, 22, Color("#1f3a2a"))
				_elipse(medio, x + 7, 130 - alto + 18, 11, 15, Color("#2a5038"))
				# linterna colgante
				_r(medio, x + 18, 130 - alto + 34, 1, 8, Color("#2a1a10"))
				_r(medio, x + 15, 130 - alto + 41, 7, 8, Color("#8a5a20"))
				_r(medio, x + 16, 130 - alto + 42, 5, 6, Color("#ffd060"))
				_r(medio, x + 17, 130 - alto + 43, 3, 3, Color("#fff4c0"))
		1:
			# muralla y torres con estandartes de las 3 escuelas
			_r(medio, 0, 70, 320, 60, Color("#b8b0a8"))
			for k in 40:
				_r(medio, k * 8, 66, 5, 5, Color("#b8b0a8"))
				_r(medio, k * 8 + (k % 3) * 2, 80 + (k % 4) * 10, 6, 1, Color("#9a928a"))
			var colores := [Color("#2f6fdf"), Color("#d33a3a"), Color("#e8b000")]
			for k in 3:
				var tx := 30 + k * 105
				_r(medio, tx, 20, 34, 110, Color("#cfc8c0"))
				_r(medio, tx, 20, 6, 110, Color("#aaa29a"))
				for m in 5:
					_r(medio, tx + m * 7, 14, 5, 6, Color("#cfc8c0"))
				_r(medio, tx + 13, 50, 8, 12, Color("#40384a"))
				_r(medio, tx + 9, 26, 16, 22, colores[k])
				_r(medio, tx + 9, 46, 8, 4, colores[k])
				_r(medio, tx + 15, 32, 4, 4, Color.WHITE)
		11:
			_medio_paso(medio, r, reino)
		3 when ciudad:
			_medio_ciudad(medio, r)
		3 when mansion:
			_medio_mansion(medio, r)
		3:
			# casas del pueblo con ventanas encendidas y humo
			for k in 6:
				var x := k * 54 + r.randi() % 10
				var alto := r.randi_range(40, 60)
				var ancho := r.randi_range(34, 42)
				var pared: Color = [Color("#7a5a40"), Color("#8a6a4a"), Color("#6a5040")][k % 3]
				_r(medio, x, 130 - alto, ancho, alto, pared)
				_r(medio, x, 130 - alto, 3, alto, pared.darkened(0.2))
				# tejado triangular
				for j in 16:
					_r(medio, x - 3 + j, 130 - alto - 16 + j, ancho + 6 - j * 2, 1, Color("#5a2a24"))
				# ventanas con luz y puerta
				_r(medio, x + 6, 130 - alto + 10, 7, 7, Color("#ffcf60"))
				_r(medio, x + ancho - 13, 130 - alto + 10, 7, 7, Color("#ffcf60") if k % 2 == 0 else Color("#3a2a30"))
				_r(medio, x + ancho / 2 - 4, 130 - 16, 8, 16, Color("#3a2418"))
				# humo
				for j in 5:
					_elipse(medio, x + ancho - 6 + j * 2, 130 - alto - 20 - j * 9, 4 + j, 3 + j, Color(0.25, 0.22, 0.28, 0.6))
			# campanario
			_r(medio, 150, 10, 20, 120, Color("#9a8a70"))
			_r(medio, 155, 22, 10, 12, Color("#2a2030"))
			_r(medio, 158, 26, 4, 6, Color("#e8c050"))
			for j in 12:
				_r(medio, 147 + j, 10 - j, 26 - j * 2, 1, Color("#5a2a24"))
		4:
			_medio_patio(medio, r, str(Juego.heroe.get("escuela", "E")))
		12:
			_medio_consejo(medio, r)
		13:
			_medio_comedor(medio, r)
		5:
			# puestos del mercado con toldos de rayas, faroles de papel y cuerdas
			var toldos := [Color("#c0402a"), Color("#2f6fdf"), Color("#e8b000"), Color("#6a3aa0"), Color("#2a9a6a")]
			for k in 5:
				var x := k * 64 + 6
				var col: Color = toldos[k % toldos.size()]
				_r(medio, x + 2, 80, 4, 50, Color("#4a3020"))
				_r(medio, x + 50, 80, 4, 50, Color("#4a3020"))
				for j in 14:
					_r(medio, x - 4 + j / 2, 66 + j, 64 - j, 1, col if (j / 3) % 2 == 0 else Color("#efe4c8"))
				_r(medio, x + 4, 104, 48, 26, Color("#6a4a30"))
				_r(medio, x + 4, 104, 48, 3, Color("#8a6a48"))
				# cosas a la venta
				for m in 5:
					var c2: Color = [Color("#e05050"), Color("#f0c040"), Color("#70c060"), Color("#c070e0"), Color("#70a0ff")][(m + k) % 5]
					_elipse(medio, x + 10 + m * 9, 101, 3, 3, c2)
			# cuerda con faroles de papel
			for i in 320:
				var yy := 40 + int(sin(i / 320.0 * PI * 4) * 6)
				_p(medio, i, yy, Color("#2a2030"))
				if i % 26 == 13:
					_r(medio, i - 3, yy + 1, 7, 8, [Color("#ff7a40"), Color("#ffd060"), Color("#ff5070")][(i / 26) % 3])
					_r(medio, i - 1, yy + 3, 3, 4, Color("#fff4c0"))
		6:
			# estanterías llenas de libros, velas y ventanas con luz de luna
			for k in 5:
				var x := k * 64
				_r(medio, x + 2, 20, 44, 110, Color("#4a2e1a"))
				_r(medio, x + 2, 20, 4, 110, Color("#3a2212"))
				for j in 5:
					var yy := 28 + j * 20
					_r(medio, x + 6, yy + 16, 38, 3, Color("#6a4428"))
					var bx := x + 7
					while bx < x + 42:
						var bw := r.randi_range(2, 4)
						var bh := r.randi_range(10, 15)
						var c3: Color = [Color("#8a2a2a"), Color("#2a4a8a"), Color("#3a6a3a"), Color("#8a6a2a"), Color("#5a2a6a"), Color("#c8b890")][r.randi() % 6]
						_r(medio, bx, yy + 16 - bh, bw, bh, c3)
						_p(medio, bx, yy + 16 - bh + 2, c3.lightened(0.3))
						bx += bw + 1
				# ventana arqueada entre estanterías
				_r(medio, x + 50, 34, 12, 34, Color("#2a3a6a"))
				_elipse(medio, x + 56, 34, 6, 6, Color("#2a3a6a"))
				_r(medio, x + 55, 30, 2, 38, Color("#3a2212"))
				_r(medio, x + 50, 50, 12, 2, Color("#3a2212"))
				_p(medio, x + 52, 38, Color("#d8e4ff"))
				# vela
				_r(medio, x + 54, 92, 4, 8, Color("#efe4c8"))
				_r(medio, x + 55, 88, 2, 4, Color("#ffd060"))
				_p(medio, x + 55, 87, Color("#fff4c0"))
		10:
			# la muralla del castillo: arcos abiertos al cielo, cadenas y runas moradas
			_r(medio, 0, 20, 320, 110, Color("#2c2438"))
			_r(medio, 0, 20, 320, 3, Color("#443a56"))
			for k in 5:
				var ax := 12 + k * 64
				# arco abierto: se ve el cielo detrás
				_r(medio, ax, 44, 40, 86, Color(0, 0, 0, 0))
				_elipse(medio, ax + 20, 44, 20, 16, Color(0, 0, 0, 0))
				_r(medio, ax - 6, 30, 6, 100, Color("#3a3048"))
				_r(medio, ax + 40, 30, 6, 100, Color("#3a3048"))
				_r(medio, ax - 6, 30, 2, 100, Color("#4e4460"))
				# runa morada en cada pilar
				_r(medio, ax - 4, 60, 2, 8, Color("#a040ff"))
				_r(medio, ax - 5, 63, 4, 2, Color("#d8a0ff"))
				# cadena que cuelga del arco
				for j in 9:
					_r(medio, ax + 18 + (j % 2), 30 + j * 4, 3, 3, Color("#5a5068") if j % 2 else Color("#7a7088"))
			for k in 40:
				_r(medio, k * 8, 14, 5, 6, Color("#2c2438"))
		8:
			# el Gran Muro de la frontera, con torres de vigía y una grieta morada que brilla
			_r(medio, 0, 46, 320, 84, Color("#8a8494"))
			_r(medio, 0, 46, 320, 4, Color("#a8a2b2"))
			for k in 40:
				_r(medio, k * 8, 40, 5, 6, Color("#8a8494"))
			for j in 7:
				for k in 21:
					var ox := (j % 2) * 8
					_r(medio, k * 16 + ox, 54 + j * 11, 15, 1, Color("#76707e"))
					_r(medio, k * 16 + ox, 54 + j * 11, 1, 11, Color("#76707e"))
			# torres
			for tx in [24, 250]:
				_r(medio, tx, 8, 40, 122, Color("#9a94a4"))
				_r(medio, tx, 8, 6, 122, Color("#7a7484"))
				for m in 6:
					_r(medio, tx + m * 7, 2, 5, 6, Color("#9a94a4"))
				_r(medio, tx + 15, 30, 10, 14, Color("#2a2034"))
				_r(medio, tx + 17, 33, 6, 8, Color("#ffcf60"))
				# estandarte de la frontera
				_r(medio, tx + 14, 54, 12, 22, Color("#3a5a8a"))
				_r(medio, tx + 14, 76, 6, 4, Color("#3a5a8a"))
				_r(medio, tx + 18, 60, 4, 4, Color("#e8e4f4"))
			# la grieta: una raja morada que atraviesa el muro
			var gx := 150.0
			for j in range(46, 130):
				gx += r.randf_range(-2.0, 2.0)
				var ancho := 2 + int(abs(sin(j * 0.21)) * 4)
				_r(medio, int(gx) - ancho - 2, j, ancho * 2 + 4, 1, Color("#3a1a4a"))
				_r(medio, int(gx) - ancho, j, ancho * 2, 1, Color("#a050e0"))
				_r(medio, int(gx) - 1, j, 2, 1, Color("#f0c8ff"))
			for k in 14:
				_p(medio, 140 + r.randi() % 22, 30 + r.randi() % 40, Color("#d8a0ff"))
		_:
			if aurenmark:
				_medio_aurenmark(medio, r)
			if valderach:
				_medio_valderach(medio, r)
			if isla:
				_medio_isla(medio, r)
			if cenizal:
				_medio_cenizal(medio, r)
			if mareluz:
				_medio_mareluz(medio, r)
			for k in (0 if aurenmark or valderach or isla or cenizal or mareluz else 7):
				var x := k * 46 + r.randi() % 14
				var alto := r.randi_range(50, 100)
				var roto := r.randi_range(0, 12)
				_r(medio, x, 130 - alto, 14, alto, Color("#4a3a3a"))
				_r(medio, x, 130 - alto, 4, alto, Color("#3a2a2a"))
				_r(medio, x - 3, 130 - alto - 4 + roto, 20, 5, Color("#5a4545"))
				for e in 3:
					_p(medio, x + r.randi() % 14, 130 - alto + r.randi() % alto, Color("#ff8040"))
	# suelo (baldosa de 32 x 70)
	var suelo := _img(32, 70)
	for j in 70:
		for i in 32:
			var c := suelo_a.lerp(suelo_b, j / 69.0 * 0.5)
			if etapa == 1 and (i % 16 == 0 or j % 12 == 0):
				c = c.darkened(0.15)
			elif etapa == 5 and ((i + (j / 7) * 4) % 8 == 0 or j % 7 == 0):
				# adoquines
				c = c.darkened(0.2)
			elif etapa == 6:
				# tablones de madera y una alfombra roja en el medio
				if j >= 24 and j < 42:
					c = Color("#7a1e24") if j != 25 and j != 40 else Color("#c09040")
				elif j % 8 == 0 or (i + (j / 8) * 11) % 32 == 0:
					c = c.darkened(0.25)
			elif etapa == 13:
				# tablones de madera del comedor
				if j % 7 == 0 or (i + (j / 7) * 13) % 40 == 0:
					c = c.darkened(0.25)
			elif etapa == 12:
				# losas de mármol en damero, con una alfombra morada con borde de oro en el medio
				if j >= 24 and j < 42:
					c = Color("#5a2a6a") if j != 25 and j != 40 else Color("#d8b040")
				elif ((i / 16) + (j / 12)) % 2 == 0:
					c = c.darkened(0.25)
			elif etapa == 4 and j >= 22 and j < 40:
				# camino de piedra en el patio
				c = Color("#b0a898") if (i + (j / 6) * 5) % 12 != 0 and j % 6 != 0 else Color("#8a8478")
			elif r.randf() < 0.06:
				c = c.lightened(0.08)
			elif r.randf() < 0.05:
				c = c.darkened(0.1)
			suelo.set_pixel(i, j, c)
	if etapa == 8:
		# piedras sueltas y escarcha
		for k in 8:
			var px := r.randi() % 30
			var py := 4 + r.randi() % 62
			_r(suelo, px, py, 2 + r.randi() % 2, 2, suelo_a.darkened(0.25))
			_p(suelo, px, py, suelo_b.lightened(0.2))
		for k in 10:
			_p(suelo, r.randi() % 32, r.randi() % 70, Color("#dcd8ec"))
	if etapa == 10:
		# losas negras con una runa morada que brilla
		for j in 70:
			_p(suelo, 0, j, suelo_a.darkened(0.3))
		for i in 32:
			_p(suelo, i, 18, suelo_a.darkened(0.3))
			_p(suelo, i, 44, suelo_a.darkened(0.3))
		_r(suelo, 14, 28, 4, 2, Color("#8030c0"))
		_r(suelo, 15, 27, 2, 4, Color("#a050e0"))
	if aurenmark:
		# espigas de trigo y piedras del castillo caído
		for k in 12:
			var px := r.randi() % 31
			var py := 4 + r.randi() % 62
			_r(suelo, px, py, 1, 3, Color("#e8c060"))
			_p(suelo, px, py, Color("#fff0a0"))
		for k in 5:
			_r(suelo, r.randi() % 29, 6 + r.randi() % 58, 3, 2, Color("#9a8a78"))
	if valderach:
		# nieve pisada, con huellas y alguna piedra que asoma
		for k in 14:
			_p(suelo, r.randi() % 32, 4 + r.randi() % 64, Color("#ffffff"))
		for k in 4:
			_r(suelo, r.randi() % 29, 6 + r.randi() % 58, 3, 2, Color("#8a92a0"))
		for k in 3:
			_r(suelo, 6 + k * 9, 30 + (k % 2) * 8, 2, 3, Color("#a8b4c4"))
	if isla:
		# hierba mojada, tréboles y piedras planas
		for k in 16:
			_p(suelo, r.randi() % 32, 4 + r.randi() % 64, Color("#7ab060"))
		for k in 4:
			var tx := r.randi() % 30
			var ty := 6 + r.randi() % 58
			_p(suelo, tx, ty, Color("#8ac870"))
			_p(suelo, tx + 1, ty, Color("#8ac870"))
			_p(suelo, tx, ty + 1, Color("#8ac870"))
		for k in 3:
			_r(suelo, r.randi() % 28, 8 + r.randi() % 56, 4, 2, Color("#9a9a90"))
	if mareluz:
		# adoquines viejos de piedra, con arena y alguna flor caída
		for j in range(0, 70, 7):
			for i in range(-3 + (j / 7 % 2) * 5, 32, 10):
				_r(suelo, i, j, 9, 6, suelo_b)
				_r(suelo, i, j + 6, 9, 1, suelo_a.darkened(0.15))
		for k in 3:
			_p(suelo, r.randi() % 32, 4 + r.randi() % 64, Color("#e040a0"))
	if cenizal:
		# ceniza gris con piedrecitas de lava y algún trozo de mosaico
		for k in 14:
			_p(suelo, r.randi() % 32, 4 + r.randi() % 64, Color("#8a807c"))
		for k in 3:
			_p(suelo, r.randi() % 32, 6 + r.randi() % 60, Color("#ff7030"))
		var mx := r.randi() % 24
		var my := 10 + r.randi() % 50
		for a in 3:
			for b in 3:
				_p(suelo, mx + a * 2, my + b * 2, [Color("#e0c890"), Color("#3a6a8a"), Color("#c84a3a")][(a + b) % 3])
	if etapa == 11:
		# el camino de piedra que pasa por la puerta
		for j in range(0, 70, 8):
			for i in range(-4 + (j / 8 % 2) * 6, 32, 12):
				_r(suelo, i, j, 11, 7, suelo_b)
				_r(suelo, i, j + 7, 11, 1, suelo_a.darkened(0.2))
	if etapa in [0, 3]:
		_r(suelo, 0, 26, 32, 18, suelo_b)
		for k in 10:
			_p(suelo, r.randi() % 32, 26 + r.randi() % 18, suelo_b.darkened(0.15))
	_r(suelo, 0, 0, 32, 2, suelo_a.lightened(0.15))
	var res := {"cielo": _tex(cielo), "lejos": _tex(lejos), "medio": _tex(medio), "suelo": _tex(suelo)}
	cache[clave] = res
	return res

# ---------------------------------------------------------
# Proyectiles de magia: cada magia tiene su forma
# ---------------------------------------------------------
const FORMA_MAGIA := {
	"Escarcha": "cristal", "Raíces": "espina", "Sombra": "bruma", "Trueno": "rayo",
	"Fuego": "llama", "Viento": "media_luna", "Arena": "granos", "Marea": "gota",
	"Luz": "haz", "Piedra": "roca", "Espejo": "rombo", "Gravedad": "nucleo",
	"Veneno": "burbuja", "Sueños": "estrella", "Metal": "hoja", "Tiempo": "anillo",
	"Vacío": "nucleo", "Sangre": "media_luna", "Almas": "bruma",
	"Nacimiento de Estrellas": "estrella", "Voz del Origen": "anillo", "Reloj del Mundo": "anillo",
}
## Formas que giran mientras vuelan
const FORMAS_GIRAN := ["rombo", "estrella", "granos", "roca", "anillo"]

func forma_de(magia: String) -> String:
	return FORMA_MAGIA.get(magia, "orbe")

func _rombo(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for j in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for i in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if abs(i + 0.5 - cx) / rx + abs(j + 0.5 - cy) / ry <= 1.0:
				_p(img, i, j, c)

func _linea(img: Image, a: Vector2, b: Vector2, c: Color, grosor: int = 1) -> void:
	var n := int(max(abs(b.x - a.x), abs(b.y - a.y))) + 1
	for k in n + 1:
		var q := a.lerp(b, float(k) / n)
		_r(img, int(q.x), int(q.y), grosor, grosor, c)

## Dibuja el proyectil mirando a la derecha. u = tamaño base, fase = cuadro de animación (0-3)
func proyectil(forma: String, color: Color, u: int, fase: int) -> ImageTexture:
	var clave := "pr|%s|%s|%d|%d" % [forma, color.to_html(), u, fase]
	if cache.has(clave):
		return cache[clave]
	var w := u * 4
	var h := u * 2 + 2
	var img := _img(w, h)
	var cy := h / 2.0
	var cl := color.lightened(0.5)
	var cd := color.darkened(0.4)
	var rng := RandomNumberGenerator.new()
	rng.seed = fase * 31 + u
	match forma:
		"cristal":
			_rombo(img, w * 0.62, cy, w * 0.38, cy - 1, color)
			_rombo(img, w * 0.66, cy - 1, w * 0.2, cy * 0.45, cl)
			_p(img, int(w * 0.75), int(cy) - 2, Color.WHITE)
			for k in 3:
				_p(img, int(w * 0.1) + k * 3 + fase % 2, int(cy) + (k % 2) * 3 - 1, Color(cl, 0.8))
		"espina":
			_linea(img, Vector2(0, cy), Vector2(w - u, cy), cd, 2)
			for k in range(1, 4):
				var x := k * w / 4.0 - fase % 2
				_p(img, int(x), int(cy) - 2, color)
				_p(img, int(x) + 2, int(cy) + 2, color)
			_elipse(img, w - u, cy, u * 0.9, u * 0.6, color)
			_elipse(img, w - u + 1, cy - 1, u * 0.4, u * 0.25, cl)
		"bruma":
			for k in 4:
				var x := w * (0.25 + k * 0.17)
				var oy := sin((fase + k) * 1.6) * 2.0
				_elipse(img, x, cy + oy, u * (0.5 + k * 0.15), u * (0.5 + k * 0.12), Color(color, 0.35 + k * 0.12))
			_elipse(img, w * 0.78, cy, u * 0.45, u * 0.45, cd.darkened(0.3))
			_p(img, int(w * 0.8), int(cy) - 1, cl)
		"rayo":
			var pts: Array = [Vector2(0, cy)]
			for k in range(1, 5):
				pts.append(Vector2(k * w / 5.0, cy + rng.randf_range(-cy + 2, cy - 2)))
			pts.append(Vector2(w - 2, cy))
			for k in pts.size() - 1:
				_linea(img, pts[k], pts[k + 1], color, 2)
				_linea(img, pts[k], pts[k + 1], Color.WHITE, 1)
			_elipse(img, w - 3, cy, 3, 3, cl)
		"llama":
			for k in 4:
				var x := w * (0.15 + k * 0.17)
				var oy := sin((fase * 2 + k) * 1.3) * 1.5
				_elipse(img, x, cy + oy, u * (0.25 + k * 0.12), u * (0.25 + k * 0.1), Color(color.darkened(0.2 - k * 0.05), 0.4 + k * 0.15))
			_elipse(img, w * 0.74, cy, u * 0.95, u * 0.85, color)
			_elipse(img, w * 0.77, cy, u * 0.6, u * 0.5, Color("#ffd23a"))
			_elipse(img, w * 0.8, cy, u * 0.28, u * 0.25, Color.WHITE)
		"media_luna":
			_elipse(img, w * 0.6, cy, u * 1.1, cy - 0.5, color)
			_elipse(img, w * 0.6 - u * 0.6, cy, u * 1.0, cy - 1.5, Color(0, 0, 0, 0))
			_elipse(img, w * 0.6 + u * 0.75, cy, u * 0.25, cy * 0.5, cl)
			for k in 3:
				_p(img, int(w * 0.2) + k * 3, int(cy) + ((k + fase) % 3) - 1, Color(color, 0.6))
		"granos":
			for k in 14:
				var x := rng.randf_range(w * 0.2, w - 2)
				var y := rng.randf_range(2, h - 2)
				_r(img, int(x), int(y), 2 if k % 3 == 0 else 1, 2 if k % 3 == 0 else 1, color if k % 2 == 0 else cd)
			_elipse(img, w * 0.7, cy, u * 0.5, u * 0.5, color)
		"gota":
			_elipse(img, w * 0.68, cy, u * 0.95, u * 0.9, color)
			for k in int(w * 0.5):
				var hh := (k / (w * 0.5)) * u * 0.9
				_r(img, int(w * 0.18) + k, int(cy - hh), 1, int(hh * 2) + 1, color)
			_elipse(img, w * 0.74, cy - 2, u * 0.3, u * 0.25, cl)
			_p(img, int(w * 0.1) - fase % 2, int(cy) + 2, Color(cl, 0.8))
		"haz":
			for x in w:
				var a := float(x) / w
				_r(img, x, int(cy - u * 0.45), 1, int(u * 0.9) + 1, Color(color, a))
				_r(img, x, int(cy - 1), 1, 2, Color(Color.WHITE, a))
			_elipse(img, w - 3, cy, 3, u * 0.6, Color.WHITE)
		"roca":
			_elipse(img, w * 0.6, cy, u * 1.1, u * 0.95, cd)
			_elipse(img, w * 0.58, cy - 1, u * 0.85, u * 0.7, color)
			_r(img, int(w * 0.5), int(cy - u * 0.6), 3, 1, cl)
			_p(img, int(w * 0.66), int(cy + 1), cd)
		"rombo":
			_rombo(img, w * 0.55, cy, u * 1.2, cy - 0.5, color)
			_rombo(img, w * 0.55, cy, u * 0.6, cy * 0.5, cl)
			if fase % 2 == 0:
				_r(img, int(w * 0.55) - 1, 0, 2, h, Color(1, 1, 1, 0.8))
		"nucleo":
			_elipse(img, w * 0.6, cy, u * 1.1, u * 1.0, Color(color, 0.45))
			_elipse(img, w * 0.6, cy, u * 0.85, u * 0.8, color)
			_elipse(img, w * 0.6, cy, u * 0.55, u * 0.5, Color("#0a0612"))
			_p(img, int(w * 0.6) + [1, 0, -1, 0][fase], int(cy) - u + 1, Color.WHITE)
		"burbuja":
			_elipse(img, w * 0.68, cy, u, u, color)
			_elipse(img, w * 0.68, cy, u - 1.5, u - 1.5, Color(color.lightened(0.2), 0.45))
			_r(img, int(w * 0.68) - 2, int(cy) - 3, 2, 2, Color.WHITE)
			_elipse(img, w * 0.3, cy + (fase % 2) * 2 - 1, u * 0.35, u * 0.35, Color(color, 0.7))
			_elipse(img, w * 0.12, cy, u * 0.2, u * 0.2, Color(color, 0.5))
		"estrella":
			_rombo(img, w * 0.55, cy, u * 1.3, u * 0.35, color)
			_rombo(img, w * 0.55, cy, u * 0.35, cy - 0.5, color)
			_rombo(img, w * 0.55, cy, u * 0.7, u * 0.7, cl)
			_p(img, int(w * 0.55), int(cy), Color.WHITE)
		"hoja":
			for k in int(w * 0.8):
				var hh: float = (1.0 - float(k) / (w * 0.8)) * u * 0.7
				_r(img, int(w * 0.15) + k, int(cy - hh), 1, int(hh * 2) + 1, color)
			_linea(img, Vector2(w * 0.15, cy - 1), Vector2(w * 0.95, cy - 1), cl)
			_r(img, int(w * 0.05), int(cy - u * 0.5), 2, int(u) + 1, cd)
		"anillo":
			_elipse(img, w * 0.55, cy, u * 1.15, cy - 0.5, color)
			_elipse(img, w * 0.55, cy, u * 0.75, cy - 2.5, Color(0, 0, 0, 0))
			for k in 4:
				var a := k * PI / 2 + fase * PI / 8
				_r(img, int(w * 0.55 + cos(a) * u * 0.95), int(cy + sin(a) * (cy - 1.5)), 2, 2, cl)
			_p(img, int(w * 0.55), int(cy), Color.WHITE)
		_:
			_elipse(img, w * 0.6, cy, u, u, Color(color, 0.35))
			_elipse(img, w * 0.6, cy, u * 0.7, u * 0.7, color)
			_elipse(img, w * 0.6 - 1, cy - 1, u * 0.3, u * 0.3, Color.WHITE)
	var t := _tex(img)
	cache[clave] = t
	return t

## Círculo mágico que aparece al lanzar un hechizo
func circulo_magico(color: Color) -> ImageTexture:
	var clave := "circ|%s" % color.to_html()
	if cache.has(clave):
		return cache[clave]
	var img := _img(32, 32)
	var cl := color.lightened(0.4)
	_elipse(img, 16, 16, 15, 15, Color(color, 0.85))
	_elipse(img, 16, 16, 13, 13, Color(0, 0, 0, 0))
	_elipse(img, 16, 16, 9, 9, Color(cl, 0.8))
	_elipse(img, 16, 16, 7.5, 7.5, Color(0, 0, 0, 0))
	for k in 6:
		var a := k * TAU / 6
		_linea(img, Vector2(16 + cos(a) * 8, 16 + sin(a) * 8), Vector2(16 + cos(a + 2.1) * 8, 16 + sin(a + 2.1) * 8), Color(cl, 0.9))
		_r(img, int(16 + cos(a) * 14) - 1, int(16 + sin(a) * 14) - 1, 2, 2, Color.WHITE)
	var t := _tex(img)
	cache[clave] = t
	return t

# ---------------------------------------------------------
# Objetos que se rompen y cosas para recoger
# ---------------------------------------------------------
## Objetos del escenario: caja, barril y farol (golpe = parpadeo blanco)
func objeto(tipo: String, golpeado: bool = false) -> ImageTexture:
	var clave := "obj|%s|%s" % [tipo, golpeado]
	if cache.has(clave):
		return cache[clave]
	var img: Image
	match tipo:
		"caja":
			img = _img(16, 16)
			var m := Color("#a8743a")
			_r(img, 1, 2, 14, 13, m)
			_r(img, 1, 2, 14, 2, m.lightened(0.25))
			_r(img, 1, 13, 14, 2, m.darkened(0.3))
			_r(img, 1, 2, 2, 13, m.darkened(0.15))
			_r(img, 13, 2, 2, 13, m.darkened(0.15))
			for k in 10:
				_p(img, 3 + k, 4 + k, m.darkened(0.35))
				_p(img, 4 + k, 4 + k, m.darkened(0.2))
		"barril":
			img = _img(14, 18)
			var m2 := Color("#8a5a32")
			_elipse(img, 7, 9, 6.5, 8.5, m2)
			_r(img, 3, 1, 8, 16, m2)
			_r(img, 3, 1, 2, 16, m2.lightened(0.2))
			_r(img, 1, 4, 12, 2, Color("#4a4a52"))
			_r(img, 1, 12, 12, 2, Color("#4a4a52"))
			_r(img, 3, 1, 8, 1, m2.lightened(0.35))
		"farol":
			img = _img(10, 26)
			_r(img, 4, 8, 2, 18, Color("#3a2a22"))
			_r(img, 2, 24, 6, 2, Color("#3a2a22"))
			_r(img, 1, 1, 8, 8, Color("#2a2a34"))
			_r(img, 2, 2, 6, 6, Color("#ffd86a"))
			_r(img, 3, 3, 4, 4, Color("#fff4c0"))
			_r(img, 0, 0, 10, 1, Color("#2a2a34"))
	_contorno(img)
	if golpeado:
		for j in img.get_height():
			for i in img.get_width():
				var c := img.get_pixel(i, j)
				if c.a > 0:
					img.set_pixel(i, j, c.lerp(Color.WHITE, 0.7))
	var t := _tex(img)
	cache[clave] = t
	return t

## Cosas para recoger: "comida" (vida) y "cristal" (magia)
func recogible(tipo: String) -> ImageTexture:
	var clave := "rec|" + tipo
	if cache.has(clave):
		return cache[clave]
	var img := _img(12, 12)
	if tipo == "comida":
		# pan de miel redondo
		_elipse(img, 6, 7, 5.5, 4.5, Color("#d8903a"))
		_elipse(img, 6, 6, 4.5, 3, Color("#eab060"))
		_r(img, 4, 4, 2, 1, Color("#fff0c0"))
		_r(img, 3, 7, 6, 1, Color("#a8602a"))
		_p(img, 8, 5, Color("#ffd23a"))
	else:
		# cristal de maná
		_rombo(img, 6, 6, 4, 5.5, Color("#4ab0ff"))
		_rombo(img, 6, 5, 2, 3, Color("#b8e8ff"))
		_p(img, 5, 3, Color.WHITE)
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

# ---------------------------------------------------------
# Muñeco de práctica encantado (patio de la academia)
# ---------------------------------------------------------
func muneco(fase: int, golpeado: bool) -> ImageTexture:
	var clave := "muneco|%d|%s" % [fase % 2, golpeado]
	if cache.has(clave):
		return cache[clave]
	var img := _img(22, 34)
	var madera := Color("#a0703a")
	var paja := Color("#e8c860")
	if golpeado:
		madera = madera.lightened(0.3)
	var salto := fase % 2
	# poste y base
	_r(img, 9, 14 - salto, 4, 18, madera)
	_r(img, 5, 30, 12, 3, madera.darkened(0.25))
	# brazos (travesaño)
	_r(img, 2, 16 - salto, 18, 3, madera.darkened(0.1))
	_r(img, 1, 15 - salto, 3, 5, paja)
	_r(img, 18, 15 - salto, 3, 5, paja)
	# cuerpo de saco con diana
	_r(img, 5, 18 - salto, 12, 10, Color("#d8c8a0"))
	_elipse(img, 11, 23 - salto, 4, 4, Color("#c03030"))
	_elipse(img, 11, 23 - salto, 2, 2, Color("#f0e8d8"))
	# cabeza de paja con ojos brillantes (está encantado)
	_elipse(img, 11, 8 - salto, 6, 6, paja)
	_r(img, 5, 3 - salto, 12, 2, paja.darkened(0.15))
	_r(img, 8, 7 - salto, 2, 2, Color("#60e0ff"))
	_r(img, 13, 7 - salto, 2, 2, Color("#60e0ff"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

# =========================================================
# EMBLEMAS DE LAS ESCUELAS, ESTANDARTES Y LA CORONA (menú e introducción)
# =========================================================
const EMBLEMAS := {
	# Easton: un águila con las alas abiertas
	"E": [
		"XX..............XX",
		"XXX............XXX",
		".XXX....YY....XXX.",
		".XXXX..YYYY..XXXX.",
		"..XXXX.YYOY.XXXX..",
		"..XXXXXXYYXXXXXX..",
		"...XXXXXXXXXXXX...",
		"....XXXXXXXXXX....",
		".....XXXXXXXX.....",
		"......XXXXXX......",
		".....XX.XX.XX.....",
		"....X..........X..",
	],
	# Walkis: la cabeza de un lobo
	"W": [
		"X..........X",
		"XX........XX",
		"XXX......XXX",
		"XXXXXXXXXXXX",
		"XXOXXXXXXOXX",
		"XXXXXXXXXXXX",
		".XXXXYYXXXX.",
		"..XXYYYYXX..",
		"...XYKKYX...",
		"....YYYY....",
		".....YY.....",
	],
	# Saint Ars: una orca saltando
	"S": [
		".......X..........",
		"......XXX.........",
		".....XXXX.........",
		"...XXXXXXXXXXX....",
		"..XXOXXXXXXXXXXX.X",
		".XXYYXXXXXXXXXXXXX",
		".XYYYYYXXXYYXXXX.X",
		"..YYYYYYYYYXXX....",
		"....YYYYYY........",
	],
}

## El animal de cada escuela, en su color claro y con borde oscuro
func emblema(esc: String, escala: int = 3) -> ImageTexture:
	var clave := "emblema|%s|%d" % [esc, escala]
	if cache.has(clave):
		return cache[clave]
	var e: Dictionary = Mundo.ESCUELAS[esc]
	var pal := {"X": e["claro"], "Y": Color("#fff8e8"), "O": BORDE, "K": BORDE}
	var base := _matriz(EMBLEMAS[esc], pal, 1)
	var img := _img(base.get_width() + 2, base.get_height() + 2)
	img.blit_rect(base, Rect2i(0, 0, base.get_width(), base.get_height()), Vector2i(1, 1))
	_contorno(img)
	img.resize(img.get_width() * escala, img.get_height() * escala, Image.INTERPOLATE_NEAREST)
	var t := _tex(img)
	cache[clave] = t
	return t

## Un estandarte colgante (tela con picos abajo) del color de la escuela
func estandarte(esc: String) -> ImageTexture:
	var clave := "estandarte|" + esc
	if cache.has(clave):
		return cache[clave]
	var e: Dictionary = Mundo.ESCUELAS[esc]
	var col: Color = e["color"]
	var w := 46
	var h := 64
	var img := _img(w, h)
	for j in h:
		for i in w:
			# tres picos abajo
			var pico: float = 52 + 10 * (1.0 - abs(fposmod(i, w / 3.0) - w / 6.0) / (w / 6.0))
			if j > pico:
				continue
			var c := col
			if i < 3 or i >= w - 3:
				c = col.darkened(0.35)
			elif i < 5 or i >= w - 5:
				c = e["claro"]
			elif (i + j) % 7 == 0:
				c = col.lightened(0.08)
			_p(img, i, j, c)
	# barra de madera arriba
	_r(img, 0, 0, w, 3, Color("#6a4a2a"))
	_r(img, 0, 3, w, 1, Color("#3a2618"))
	_contorno(img)
	var t := _tex(img)
	cache[clave] = t
	return t

## La corona del título
func corona(escala: int = 3) -> ImageTexture:
	var clave := "corona|%d" % escala
	if cache.has(clave):
		return cache[clave]
	var filas := [
		"..A.....A.....A..",
		".AAA...AAA...AAA.",
		"..O.....R.....O..",
		"..OO...OOO...OO..",
		"..OOO.OOOOO.OOO..",
		"..OOOOOOOOOOOOO..",
		"..OOBOOOROOOBOO..",
		"..LLLLLLLLLLLLL..",
		"..OOOOOOOOOOOOO..",
	]
	var pal := {"A": Color("#fff2a8"), "O": Color("#f0b428"), "L": Color("#fff2a8"), "R": Color("#e0304a"), "B": Color("#3a7aff")}
	var base := _matriz(filas, pal, 1)
	_contorno(base)
	base.resize(base.get_width() * escala, base.get_height() * escala, Image.INTERPOLATE_NEAREST)
	var t := _tex(base)
	cache[clave] = t
	return t

## 0.9.2 · Primer plano para los diálogos: recorta la cabeza y los hombros de un dibujo
## de cuerpo entero y lo amplía, como los retratos de los demás personajes
func primer_plano(tex: Texture2D, lado := 28) -> ImageTexture:
	var clave := "pp|%d|%d" % [tex.get_instance_id(), lado]
	if cache.has(clave):
		return cache[clave]
	var src: Image = tex.get_image()
	var w := src.get_width()
	var h := src.get_height()
	var arriba := h
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.5:
				arriba = y
				break
		if arriba < h:
			break
	# el centro de la cabeza: el medio de lo que se ve en las primeras filas
	var suma := 0.0
	var n := 0
	for y in range(arriba, mini(arriba + 10, h)):
		for x in w:
			if src.get_pixel(x, y).a > 0.5:
				suma += x
				n += 1
	var cx := int(suma / maxi(n, 1))
	var x0 := clampi(cx - lado / 2, 0, maxi(w - lado, 0))
	var y0 := clampi(arriba - 2, 0, maxi(h - lado, 0))
	var out := _img(lado, lado)
	out.blit_rect(src, Rect2i(x0, y0, mini(lado, w), mini(lado, h)), Vector2i.ZERO)
	var t := ImageTexture.create_from_image(out)
	cache[clave] = t
	return t
