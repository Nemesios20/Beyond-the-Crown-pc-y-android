extends Control
## Introducción animada: cómo se creó el mundo de Beyond the Crown y de qué trata el juego.
## Siete planos dibujados con código. Tocar la pantalla pasa al siguiente plano;
## el botón "Saltar" la termina.

signal termino

## [plano, segundos, texto]
const PLANOS := [
	["origen", 6.0, "Al principio, el dios de este mundo estaba solo, con todo su poder."],
	["lineas", 6.5, "Un día decidió repartirlo entre los humanos, en forma de líneas. Nadie sabe por qué eligió a quienes eligió."],
	["tres", 7.0, "Casi todos recibieron 1 línea. Unos pocos, 2: elegidos por un poder mayor. Y muy pocos, 3: elegidos por el mismo dios."],
	["reinos", 7.0, "Con los siglos, las líneas dieron forma a cinco reinos: Aurenmark, Valderach, Isla Brumosa, Cenizal y Mareluz."],
	["guerra", 7.0, "Durante años pelearon entre ellos por tierras y por poder. El cielo se llenó de fuego y de magia."],
	["tratado", 7.5, "Hasta que los cinco reyes se sentaron a la misma mesa y firmaron un tratado de paz."],
	["bajan", 8.5, "Al salir, vieron algo que nadie había visto jamás: quince varas bajaban del cielo, envueltas en luz. Nunca se había visto nada igual."],
	["guardan", 8.0, "Las guardaron en una cámara sellada, bajo la torre más alta. Pero la guerra dejó algo más: de tanto dolor nacieron ocho varas oscuras, malditas. Las encerraron lejos, en un santuario de la frontera."],
	["muros", 6.5, "En cada frontera levantaron muros, para no volver a cruzarlas con odio."],
	["primeros", 8.0, "Esos cinco reyes fueron los primeros Visionarios Divinos. Un Visionario puede venir de cualquier reino, pero jura respetar a los demás."],
	["marca", 7.0, "Pero la paz no curó todas las heridas. En algunos reinos quedó una marca que nunca se borró."],
	["escuelas", 6.5, "Hoy, tres academias forman a quienes quieren más: Easton, Walkis y Saint Ars."],
	["visionarios", 6.5, "Hoy son ocho Visionarios Divinos los que sostienen la paz. Pero se murmura que no todos son lo que parecen."],
	["varas", 7.5, "A las quince las llamaron Magic Canes. Solo eligen a quien nace con tres líneas: cuando llega su momento, la vara rompe su sello y vuela a buscarlo."],
	["tu", 8.0, "Esta es tu historia: crecerás desde niño, elegirás tu camino y pelearás por él. Más allá de la corona."],
]
## Versión corta (al empezar una historia nueva): lo esencial en unos 35 segundos.
## La completa se ve en el menú, en "Historia del mundo".
const PLANOS_CORTA := [
	["lineas", 5.0, "Hace siglos, el dios de este mundo repartió su poder entre los humanos en forma de líneas: una, dos o, muy pocas veces, tres."],
	["guerra", 4.5, "Con ese poder nacieron cinco reinos, que pelearon entre ellos durante años."],
	["tratado", 4.5, "Hasta que sus cinco reyes firmaron un tratado de paz y levantaron muros en cada frontera."],
	["bajan", 5.5, "Ese día bajaron del cielo quince varas de luz: las Magic Canes. Solo eligen a quien nace con tres líneas."],
	["primeros", 5.0, "Aquellos reyes fueron los primeros Visionarios Divinos. Hoy son ocho... y se murmura que no todos son lo que parecen."],
	["tu", 5.0, "Esta es tu historia: crecerás, elegirás tu camino y pelearás por él. Más allá de la corona."],
]
var planos: Array = PLANOS
const ORO := Color("#ffd65a")
const ESC := ["E", "W", "S"]
const GENTE := [
	{"genero": "M", "pelo": 0, "peinado": 1, "ojos": 0, "piel": 0},
	{"genero": "F", "pelo": 3, "peinado": 2, "ojos": 1, "piel": 2},
	{"genero": "M", "pelo": 5, "peinado": 0, "ojos": 2, "piel": 1},
]

const VEL_TEXTO := 32.0   # letras por segundo
const ESPERA_MAX := 2.0   # segundos que espera tu toque antes de seguir sola
var espera_t := 0.0
var esperando := false     # el plano terminó y espera a que toques
var saliendo := false
var aviso_seguir: Label
var n := 0          # plano actual
var t := 0.0        # segundos dentro del plano
var total := 0.0    # segundos desde el inicio
var texto: Label
var sacudida := 0.0
var rng := RandomNumberGenerator.new()
var personas: Array = []   # posiciones de la gente que recibe las líneas

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	rng.seed = 5
	for k in 11:
		personas.append([rng.randf_range(0.08, 0.92), rng.randf_range(0.0, 1.0), rng.randi_range(1, 3) if k % 4 == 0 else 1])
	# el texto, en una franja oscura abajo
	texto = Label.new()
	texto.anchor_left = 0; texto.anchor_right = 1; texto.anchor_top = 1; texto.anchor_bottom = 1
	texto.offset_left = 40; texto.offset_right = -40; texto.offset_top = -74; texto.offset_bottom = -12
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 16)
	texto.add_theme_color_override("font_color", Color("#f4eedd"))
	texto.add_theme_constant_override("outline_size", 6)
	texto.add_theme_color_override("font_outline_color", Color("#0a0612"))
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(texto)
	aviso_seguir = Label.new()
	aviso_seguir.text = "Toca para seguir ▸"
	aviso_seguir.anchor_left = 1; aviso_seguir.anchor_right = 1; aviso_seguir.anchor_top = 1; aviso_seguir.anchor_bottom = 1
	aviso_seguir.offset_left = -170; aviso_seguir.offset_right = -12; aviso_seguir.offset_top = -22; aviso_seguir.offset_bottom = -4
	aviso_seguir.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	aviso_seguir.add_theme_font_size_override("font_size", 12)
	aviso_seguir.add_theme_color_override("font_color", Color("#ffe38a"))
	aviso_seguir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aviso_seguir.visible = false
	add_child(aviso_seguir)
	var saltar := Button.new()
	saltar.text = "Saltar"
	saltar.anchor_left = 1; saltar.anchor_right = 1
	saltar.offset_left = -96; saltar.offset_right = -10; saltar.offset_top = 8; saltar.offset_bottom = 38
	saltar.add_theme_font_size_override("font_size", 13)
	saltar.pressed.connect(_terminar)
	add_child(saltar)
	Sonido.musica("intro")
	_empezar_plano()

func _empezar_plano() -> void:
	Sonido.cortar()
	t = 0.0
	saliendo = false
	texto.text = planos[n][2]
	texto.visible_characters = 0
	match planos[n][0]:
		"origen": Sonido.tocar("poder", 0.6)
		"lineas": Sonido.tocar("magia", 0.8)
		"escuelas": Sonido.tocar("logro", 0.9)
		"visionarios": Sonido.tocar("ko", 0.5)
		"guerra": Sonido.tocar("golpe_fuerte", 0.7)
		"tratado": Sonido.tocar("logro", 0.8)
		"bajan": Sonido.tocar("poder", 0.9)
		"guardan": Sonido.tocar("golpe_fuerte", 0.6)
		"marca": Sonido.tocar("alarma", 0.6)
		"tu":
			Sonido.tocar("poder", 1.2)
			sacudida = 0.4

func _process(delta: float) -> void:
	if n >= planos.size():
		return
	t += delta
	total += delta
	sacudida = max(0.0, sacudida - delta)
	_avanzar_tiempo(delta)
	queue_redraw()

## Duración real del plano: al menos lo que tarda en leerse el texto, con calma
func dur_plano() -> float:
	return max(float(planos[n][1]), texto.text.length() / VEL_TEXTO + 1.5)

## El plano se queda quieto al final hasta que tocas (en la prueba automática sigue solo)
func _avanzar_tiempo(delta: float) -> void:
	var d := dur_plano()
	esperando = false
	if not saliendo and not Juego.prueba and t >= d - 0.45:
		espera_t += delta
		if espera_t < ESPERA_MAX:
			t = d - 0.45
			esperando = true
	else:
		espera_t = 0.0
	texto.visible_characters = int(t * VEL_TEXTO)
	if aviso_seguir != null:
		# el aviso de seguir sale en cuanto el texto está escrito: no hace falta esperar a que acabe el plano
		aviso_seguir.visible = _texto_completo() and not Juego.prueba and fmod(total, 1.0) < 0.7
	if t >= d:
		_siguiente()

func _siguiente() -> void:
	n += 1
	if n >= planos.size():
		_terminar()
		return
	_empezar_plano()

func _terminar() -> void:
	if is_queued_for_deletion():
		return
	n = planos.size()
	set_process(false)
	termino.emit()
	queue_free()

## ¿Ya se escribió todo el texto del plano?
func _texto_completo() -> bool:
	return texto.visible_characters < 0 or texto.visible_characters >= texto.text.length()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		# primer toque: termina de escribir el texto; segundo: pasa al siguiente plano al momento
		if not _texto_completo():
			t = max(t, texto.text.length() / VEL_TEXTO + 0.05)
			texto.visible_characters = texto.text.length()
		else:
			_siguiente()

# ---------------------------------------------------------
# Dibujo de cada plano
# ---------------------------------------------------------
func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var h := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, h + 20), Color("#07040e"))
	match planos[n][0]:
		"origen": _origen(w, h)
		"lineas": _lineas(w, h)
		"tres": _tres(w, h)
		"escuelas": _escuelas(w, h)
		"visionarios": _visionarios(w, h)
		"varas": _varas(w, h)
		"reinos": _mapa(w, h, false)
		"guerra": _guerra(w, h)
		"tratado": _tratado(w, h)
		"bajan": _bajan(w, h)
		"guardan": _guardan(w, h)
		"muros": _muros(w, h)
		"primeros": _primeros(w, h)
		"marca": _mapa(w, h, true)
		"tu": _tu(w, h)
	draw_set_transform(Vector2.ZERO)
	# franja de cine arriba y abajo
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, h - 84, w, 84), Color(0, 0, 0, 0.55))
	# fundido al empezar y al terminar cada plano
	var dur: float = dur_plano()
	var a: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a > 0:
		draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, clamp(a, 0.0, 1.0)))

func _rayos(c: Vector2, largo: float, cant: int, col: Color, giro: float) -> void:
	for k in cant:
		var ang := TAU * k / cant + giro
		var a := c + Vector2(cos(ang), sin(ang)) * 10
		var b := c + Vector2(cos(ang), sin(ang)) * largo
		draw_line(a, b, col, 3.0 if k % 2 == 0 else 1.0)

## 1. Oscuridad, un punto de luz que crece y el dios aparece
func _origen(w: float, h: float) -> void:
	var c := Vector2(w / 2, h * 0.4)
	for k in 40:
		var r := RandomNumberGenerator.new()
		r.seed = k
		draw_rect(Rect2(r.randf() * w, r.randf() * h * 0.8, 1, 1), Color(1, 1, 1, 0.2 + 0.3 * sin(total * 2 + k)))
	var crece: float = clamp(t / 2.5, 0.0, 1.0)
	_rayos(c, 40 + 160 * crece, 16, Color(ORO, 0.25 * crece), total * 0.3)
	for r in [60.0, 40.0, 24.0, 12.0]:
		draw_circle(c, r * crece + 2, Color(ORO.lightened(0.3), 0.12 + 0.05 * sin(total * 3)))
	draw_circle(c, 4 + 6 * crece, Color("#fffbe8"))
	if t > 1.6:
		var a: float = clamp((t - 1.6) / 1.5, 0.0, 1.0)
		var d := Arte.deidad(ORO)
		var dw: float = d.get_width() * 2.2
		var dh: float = d.get_height() * 2.2
		draw_texture_rect(d, Rect2(c.x - dw / 2, c.y - dh / 2 + sin(total * 1.5) * 3, dw, dh), false, Color(1, 1, 1, a))

## 2. El dios reparte su poder: rayos de luz caen sobre la gente
func _lineas(w: float, h: float) -> void:
	var suelo := h * 0.68
	draw_rect(Rect2(0, suelo, w, h - suelo), Color("#1a1428"))
	draw_rect(Rect2(0, suelo, w, 2), Color("#3a2e58"))
	var d := Arte.deidad(ORO)
	draw_texture_rect(d, Rect2(w / 2 - 48, 10, 96, 120), false, Color(1, 1, 1, 0.9))
	var c := Vector2(w / 2, 60)
	for k in personas.size():
		var pe: Array = personas[k]
		var x: float = pe[0] * w
		var llega: float = 0.6 + pe[1] * 3.2
		var p := Vector2(x, suelo - 14)
		# la persona: una silueta sencilla
		var brillo: float = clamp((t - llega) / 0.6, 0.0, 1.0)
		var col := Color("#3a3050").lerp(ORO, brillo * 0.7)
		draw_rect(Rect2(p.x - 4, p.y - 4, 8, 18), col)
		draw_circle(Vector2(p.x, p.y - 8), 5, col)
		if t > llega - 0.6 and t < llega + 0.2:
			var u: float = clamp((t - (llega - 0.6)) / 0.6, 0.0, 1.0)
			draw_line(c, c.lerp(p, u), Color(ORO.lightened(0.4), 0.9), 2.0)
		if brillo > 0:
			for i in int(pe[2]):
				draw_rect(Rect2(p.x - 5 + i * 4, p.y - 22, 2, 7), Color(ORO, brillo))
			draw_circle(Vector2(p.x, p.y), 12, Color(ORO, 0.12 * brillo))

## 3. Una, dos y tres líneas
func _tres(w: float, h: float) -> void:
	var suelo := h * 0.66
	draw_rect(Rect2(0, suelo, w, h - suelo), Color("#1a1428"))
	for k in 3:
		var x := w / 2 + (k - 1) * 150
		var aparece := 0.4 + k * 1.8
		var a: float = clamp((t - aparece) / 0.6, 0.0, 1.0)
		if a <= 0:
			continue
		var lineas := k + 1
		var col: Color = [Color("#7a8aa0"), Color("#8a5cf0"), ORO][k]
		# aura según las líneas
		for r in range(lineas):
			draw_circle(Vector2(x, suelo - 40), 30 + r * 14 + sin(total * 3 + r) * 2, Color(col, 0.08 * a))
		var pj := Arte.personaje(GENTE[k], Color("#5a4a6a"), Color("#c0b0d0"), "victoria" if k == 2 else "quieto")
		var pw: float = pj.get_width() * 2.6
		var ph: float = pj.get_height() * 2.6
		draw_texture_rect(pj, Rect2(x - pw / 2, suelo - ph, pw, ph), false, Color(1, 1, 1, a))
		# las líneas: barras de luz encima de la cabeza
		for i in lineas:
			var bx := x - (lineas - 1) * 7 + i * 14
			var by := suelo - ph - 34 + sin(total * 4 + i) * 2
			draw_rect(Rect2(bx - 3, by, 6, 22), Color(col.lightened(0.3), a))
			draw_rect(Rect2(bx - 1, by + 2, 2, 18), Color(1, 1, 1, a * 0.8))
		var etiqueta: String = ["1 línea", "2 líneas", "3 líneas"][k]
		draw_string(get_theme_default_font(), Vector2(x - 40, suelo + 22), etiqueta, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(col.lightened(0.4), a))
	if t > 4.2:
		# la de 3 líneas brilla como el dios
		var b: float = clamp((t - 4.2) / 0.8, 0.0, 1.0)
		_rayos(Vector2(w / 2 + 150, suelo - 40), 90, 12, Color(ORO, 0.3 * b), total * 0.5)

# ---------------------------------------------------------
# La historia del mundo: cinco reinos, la guerra, el tratado y la marca
# ---------------------------------------------------------
## Cada reino: nombre, color, posición en el mapa (0-1) y su dibujo
const REINOS_MAPA := [
	["Aurenmark", Color("#e8b84a"), Vector2(0.5, 0.42), "castillo"],
	["Valderach", Color("#c8d8f0"), Vector2(0.24, 0.3), "montes"],
	["Isla Brumosa", Color("#5fbf7a"), Vector2(0.16, 0.66), "isla"],
	["Cenizal", Color("#ff6a3a"), Vector2(0.8, 0.3), "volcan"],
	["Mareluz", Color("#4ad0d0"), Vector2(0.78, 0.66), "barco"],
]

## El continente: un solo territorio dividido en cinco reinos que comparten fronteras.
## Puntos de la costa (C) y del reino del centro (A), en proporción de la pantalla.
const COSTA := [Vector2(0.50, 0.07), Vector2(0.68, 0.09), Vector2(0.84, 0.19), Vector2(0.90, 0.40), Vector2(0.86, 0.62),
	Vector2(0.74, 0.79), Vector2(0.55, 0.85), Vector2(0.36, 0.83), Vector2(0.19, 0.74), Vector2(0.11, 0.54), Vector2(0.15, 0.31), Vector2(0.30, 0.13)]
const CENTRO := [Vector2(0.41, 0.29), Vector2(0.58, 0.27), Vector2(0.65, 0.45), Vector2(0.58, 0.62), Vector2(0.42, 0.63), Vector2(0.35, 0.46)]
## Cada reino es una lista de esquinas: "c3" es un punto de la costa, "a2" uno del centro.
## Va en el mismo orden que REINOS_MAPA.
const REGIONES := [
	["a0", "a1", "a2", "a3", "a4", "a5"],
	["a5", "a0", "a1", "c0", "c11", "c10"],
	["a3", "a4", "a5", "c10", "c9", "c8", "c7", "c6"],
	["a1", "c0", "c1", "c2", "c3", "a2"],
	["a2", "c3", "c4", "c5", "c6", "a3"],
]
## Las fronteras entre reinos (donde se levantan los muros)
const FRONTERAS := [["a1", "c0"], ["a2", "c3"], ["a3", "c6"], ["a5", "c10"],
	["a0", "a1"], ["a1", "a2"], ["a2", "a3"], ["a3", "a4"], ["a4", "a5"], ["a5", "a0"]]

func _punto(id: String, w: float, h: float) -> Vector2:
	var lista: Array = COSTA if id[0] == "c" else CENTRO
	return lista[int(id.substr(1))] * Vector2(w, h * 0.92)

func _es_costa(a: String, b: String) -> bool:
	return a[0] == "c" and b[0] == "c"

## El borde entre dos esquinas, con curvas: siempre el mismo para los dos reinos que lo comparten
func _borde(a: String, b: String, w: float, h: float) -> PackedVector2Array:
	var invertido := a > b
	var p := _punto(b if invertido else a, w, h)
	var q := _punto(a if invertido else b, w, h)
	var rr := RandomNumberGenerator.new()
	rr.seed = hash(a + b) if not invertido else hash(b + a)
	var fuerza := 9.0 if _es_costa(a, b) else 5.0
	var pasos := 7
	var pts := PackedVector2Array()
	var normal := (q - p).orthogonal().normalized()
	for k in pasos + 1:
		var u := float(k) / pasos
		var desv := 0.0 if k == 0 or k == pasos else rr.randf_range(-fuerza, fuerza) * sin(u * PI)
		pts.append(p.lerp(q, u) + normal * desv)
	if invertido:
		pts.reverse()
	return pts

func _poligono_region(k: int, w: float, h: float) -> PackedVector2Array:
	var esq: Array = REGIONES[k]
	var pts := PackedVector2Array()
	for i in esq.size():
		var tramo := _borde(esq[i], esq[(i + 1) % esq.size()], w, h)
		tramo.remove_at(tramo.size() - 1)
		pts.append_array(tramo)
	return pts

func _centro_region(k: int, w: float, h: float) -> Vector2:
	var esq: Array = REGIONES[k]
	var c := Vector2.ZERO
	for e in esq:
		c += _punto(e, w, h)
	c /= esq.size()
	if k == 2:
		c += Vector2(-w * 0.03, h * 0.02)
	return c

## El continente entero: el mar, la costa con espuma y los cinco reinos
func _continente(w: float, h: float, aparecer: Array, oscuro: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0a1a34"))
	for k in 9:
		var y := h * 0.1 * k + fmod(total * 6, h * 0.1)
		draw_line(Vector2(0, y), Vector2(w, y), Color(1, 1, 1, 0.03), 1)
	# la costa: una sombra y una línea de espuma alrededor de todo el continente
	var costa := PackedVector2Array()
	for i in COSTA.size():
		var tramo := _borde("c%d" % i, "c%d" % ((i + 1) % COSTA.size()), w, h)
		tramo.remove_at(tramo.size() - 1)
		costa.append_array(tramo)
	var sombra := PackedVector2Array()
	for p in costa:
		sombra.append(p + Vector2(0, 6))
	draw_colored_polygon(sombra, Color("#050c1a"))
	var espuma := costa.duplicate()
	espuma.append(costa[0])
	draw_polyline(espuma, Color(0.7, 0.9, 1.0, 0.25 + 0.1 * sin(total * 2)), 7)
	draw_colored_polygon(costa, Color("#3a3428"))
	for k in REINOS_MAPA.size():
		var a: float = aparecer[k]
		if a <= 0:
			continue
		var col: Color = Color(REINOS_MAPA[k][1]).darkened(0.2 + oscuro)
		draw_colored_polygon(_poligono_region(k, w, h), Color(col, a))
	# fronteras finas (los muros se dibujan aparte)
	for fr in FRONTERAS:
		draw_polyline(_borde(fr[0], fr[1], w, h), Color(0, 0, 0, 0.35), 1.5)
	draw_polyline(espuma, Color("#1a1410"), 2)

func _nombres(w: float, h: float, aparecer: Array, oscuro: float) -> void:
	var f := get_theme_default_font()
	for k in REINOS_MAPA.size():
		var a: float = aparecer[k]
		if a <= 0:
			continue
		var r: Array = REINOS_MAPA[k]
		var c := _centro_region(k, w, h)
		var col: Color = r[1]
		_icono_reino(r[3], c + Vector2(0, -8), Color(col.darkened(oscuro), a))
		if oscuro < 0.3:
			draw_string_outline(f, Vector2(c.x - 70, c.y + 22), r[0], HORIZONTAL_ALIGNMENT_CENTER, 140, 13, 5, Color(0, 0, 0, a))
			draw_string(f, Vector2(c.x - 70, c.y + 22), r[0], HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color(col.lightened(0.45), a))

func _icono_reino(tipo: String, c: Vector2, col: Color) -> void:
	var o := col.darkened(0.55)
	match tipo:
		"castillo":
			draw_rect(Rect2(c.x - 12, c.y - 8, 24, 14), o)
			for k in 3:
				draw_rect(Rect2(c.x - 12 + k * 9, c.y - 14, 6, 6), o)
		"montes":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-18, 8), c + Vector2(-6, -12), c + Vector2(6, 8)]), o)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-2, 8), c + Vector2(10, -8), c + Vector2(20, 8)]), o)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -7), c + Vector2(-6, -12), c + Vector2(-3, -7)]), Color.WHITE)
		"isla":
			draw_circle(c, 9, o)
			for k in 3:
				draw_circle(c + Vector2(-14 + k * 14, -10), 6, Color(1, 1, 1, 0.25))
		"volcan":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 8), c + Vector2(-5, -10), c + Vector2(5, -10), c + Vector2(16, 8)]), o)
			draw_circle(c + Vector2(0, -14 - fmod(total * 10, 8)), 3, Color("#ffb040"))
		"barco":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 2), c + Vector2(14, 2), c + Vector2(9, 9), c + Vector2(-9, 9)]), o)
			draw_line(c + Vector2(0, 2), c + Vector2(0, -14), o, 2)
			draw_colored_polygon(PackedVector2Array([c + Vector2(1, -14), c + Vector2(11, -2), c + Vector2(1, -2)]), Color(1, 1, 1, 0.8))

## El mapa de los cinco reinos; con "herida", una grieta roja se extiende por dos de ellos
func _mapa(w: float, h: float, herida: bool) -> void:
	var aparecer := []
	for k in REINOS_MAPA.size():
		aparecer.append(1.0 if herida else clamp((t - 0.5 - k * 0.8) / 0.5, 0.0, 1.0))
	_continente(w, h, aparecer, 0.0)
	_nombres(w, h, aparecer, 0.0)
	if herida:
		var b: float = clamp((t - 1.0) / 2.5, 0.0, 1.0)
		var rr := RandomNumberGenerator.new()
		rr.seed = 7
		var pulso := 0.6 + 0.4 * sin(total * 5)
		for idx in [1, 3]:
			var centro := _centro_region(idx, w, h) + Vector2(0, -10)
			var p := centro
			for k in int(12 * b):
				var q := p + Vector2(rr.randf_range(-22, 22), rr.randf_range(-12, 12))
				draw_line(p, q, Color("#ff2848", pulso), 2)
				p = q
			for k in 8:
				var sube := fmod(total * 0.5 + k * 0.12, 1.0)
				draw_circle(centro + Vector2(sin(k * 2.0) * 24, -sube * 50), 5 + sube * 10, Color("#2a0a18", 0.5 * b * (1.0 - sube)))
		if t > 4.0:
			# unos ojos rojos que miran desde el mar oscuro
			var e: float = clamp((t - 4.0) / 0.8, 0.0, 1.0)
			draw_rect(Rect2(w * 0.94 - 10, h * 0.58, 6, 3), Color("#ff3048", e * pulso))
			draw_rect(Rect2(w * 0.94 + 4, h * 0.58, 6, 3), Color("#ff3048", e * pulso))

## La guerra: dos ejércitos chocan bajo un cielo rojo, con magos que lanzan hechizos
func _soldado(x0: float, y0: float, col: Color, sgn: int, fase: float, lucha: bool) -> void:
	# se dibuja en pequeño alrededor de (0, 0) y se agranda 1.7 veces
	draw_set_transform(Vector2(x0, y0), 0.0, Vector2(1.7, 1.7))
	var x := 0.0
	var y := 0.0
	var paso := sin(fase) * 2.0
	var sombra := Color(0, 0, 0, 0.35)
	draw_rect(Rect2(x - 6, y - 1, 12, 3), sombra)
	# piernas
	draw_rect(Rect2(x - 4, y - 8, 3, 8 + (paso if paso > 0 else 0)), Color("#2a2028"))
	draw_rect(Rect2(x + 1, y - 8, 3, 8 + (-paso if paso < 0 else 0)), Color("#2a2028"))
	# cuerpo con el color del reino
	draw_rect(Rect2(x - 5, y - 18, 10, 11), col.darkened(0.25))
	draw_rect(Rect2(x - 5, y - 13, 10, 2), col.lightened(0.2))
	# cabeza y casco
	draw_rect(Rect2(x - 3, y - 24, 7, 6), Color("#e0b898"))
	draw_rect(Rect2(x - 4, y - 26, 9, 3), Color("#8a8a98"))
	# escudo hacia el enemigo y lanza
	draw_rect(Rect2(x + sgn * 4 - (0 if sgn > 0 else 5), y - 19, 5, 9), col)
	draw_rect(Rect2(x + sgn * 4 - (0 if sgn > 0 else 5), y - 19, 5, 2), col.lightened(0.4))
	var golpe := (sin(fase * 3.0) * 6.0) if lucha else 0.0
	var mano := Vector2(x - sgn * 3, y - 15)
	draw_line(mano, mano + Vector2(sgn * (16 + golpe), -10 + golpe * 0.3), Color("#b0a890"), 1.5)
	draw_rect(Rect2(mano.x + sgn * (16 + golpe) - 1, mano.y - 11 + golpe * 0.3, 3, 3), Color("#e8e8f0"))
	draw_set_transform(Vector2.ZERO)

func _guerra(w: float, h: float) -> void:
	# cielo rojo con humo
	for k in 12:
		draw_rect(Rect2(0, h * 0.06 * k, w, h * 0.06 + 1), Color("#1a0608").lerp(Color("#c8481a"), k / 12.0))
	var suelo := h * 0.5
	# montañas y castillos lejanos, uno de cada bando
	draw_colored_polygon(PackedVector2Array([Vector2(0, suelo), Vector2(w * 0.12, suelo - 50), Vector2(w * 0.3, suelo - 20), Vector2(w * 0.5, suelo - 60),
		Vector2(w * 0.72, suelo - 25), Vector2(w * 0.88, suelo - 55), Vector2(w, suelo - 30), Vector2(w, suelo)]), Color("#3a1410"))
	for lado in [[0.08, -1], [0.92, 1]]:
		var cx: float = w * lado[0]
		draw_rect(Rect2(cx - 18, suelo - 46, 36, 46), Color("#24100e"))
		for i in 3:
			draw_rect(Rect2(cx - 18 + i * 14, suelo - 52, 8, 6), Color("#24100e"))
	for k in 6:
		var sube := fmod(total * 0.15 + k * 0.17, 1.0)
		draw_circle(Vector2(w * (0.1 + k * 0.16), suelo - 30 - sube * 120), 18 + sube * 30, Color(0.1, 0.05, 0.05, 0.35 * (1.0 - sube)))
	draw_rect(Rect2(0, suelo, w, h - suelo), Color("#2a1810"))
	draw_rect(Rect2(0, suelo, w, 3), Color("#4a2a18"))
	# dos bandos: a la izquierda Aurenmark, Valderach e Isla Brumosa; a la derecha Cenizal y Mareluz
	var izquierda := [REINOS_MAPA[0][1], REINOS_MAPA[1][1], REINOS_MAPA[2][1]]
	var derecha := [REINOS_MAPA[3][1], REINOS_MAPA[4][1]]
	var avance: float = clamp(t / 2.2, 0.0, 1.0)
	var lucha := avance >= 1.0
	for lado in [[izquierda, -1], [derecha, 1]]:
		var cols: Array = lado[0]
		var sgn: int = lado[1]
		for fila in 3:
			for k in 4:
				var col: Color = cols[(k + fila) % cols.size()]
				var x: float = w * 0.5 + sgn * (20 + k * 34 + fila * 12 + (1.0 - avance) * w * 0.32)
				var y: float = suelo + 26 + fila * 22
				_soldado(x, y, col, -sgn, total * 9 + k + fila, lucha and k == 0)
		# estandartes
		for b in 2:
			var bx: float = w * 0.5 + sgn * (90 + b * 60 + (1.0 - avance) * w * 0.32)
			var ondea := sin(total * 6 + b) * 2
			draw_line(Vector2(bx, suelo - 26), Vector2(bx, suelo + 8), Color("#5a4030"), 2)
			draw_colored_polygon(PackedVector2Array([Vector2(bx, suelo - 26), Vector2(bx - sgn * 18, suelo - 24 + ondea),
				Vector2(bx - sgn * 18, suelo - 12 + ondea), Vector2(bx, suelo - 14)]), cols[b % cols.size()])
	if lucha:
		# chispas donde chocan los ejércitos
		for k in 5:
			var u := fmod(total * 3 + k * 0.21, 1.0)
			draw_circle(Vector2(w * 0.5 + sin(k * 7.0 + total) * 10, suelo + 6 + k * 14 - u * 14), 4 * (1.0 - u), Color("#fff0a0", 1.0 - u))
		sacudida = max(sacudida, 0.06)
	if t > 1.2:
		# magos en la retaguardia lanzan bolas de magia en arco que explotan
		for k in 6:
			var desde_izq := k % 2 == 0
			var u := fmod(total * 0.55 + k * 0.29, 1.0)
			var a := Vector2(w * (0.12 if desde_izq else 0.88), suelo + 4)
			var b := Vector2(w * (0.62 if desde_izq else 0.38) + sin(k * 3.0) * 30, suelo + 40)
			var col: Color = (izquierda if desde_izq else derecha)[k % 2]
			if u < 0.8:
				var v := u / 0.8
				var p := a.lerp(b, v) + Vector2(0, -sin(v * PI) * h * 0.4)
				for e in 4:
					var v2: float = max(0.0, v - e * 0.03)
					var p2 := a.lerp(b, v2) + Vector2(0, -sin(v2 * PI) * h * 0.4)
					draw_circle(p2, 4 - e, Color(col.lightened(0.3), 0.6 - e * 0.13))
				draw_circle(p, 5, col.lightened(0.5))
			else:
				var v3 := (u - 0.8) / 0.2
				draw_circle(b, 6 + v3 * 22, Color(col.lightened(0.4), 0.7 * (1.0 - v3)))
				draw_circle(b, 4 + v3 * 10, Color(1, 1, 1, 0.8 * (1.0 - v3)))

## El tratado: cinco reyes alrededor de una mesa y un pergamino que brilla
func _tratado(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#140c08"))
	var c := Vector2(w / 2, h * 0.5)
	var luz: float = clamp((t - 3.0) / 1.5, 0.0, 1.0)
	_rayos(c + Vector2(0, -10), 60 + 160 * luz, 18, Color(ORO, 0.2 * luz), total * 0.2)
	draw_circle(c + Vector2(0, -30), 120, Color("#ffcf7a", 0.06 + 0.08 * luz))
	# la mesa
	draw_rect(Rect2(c.x - 150, c.y + 10, 300, 14), Color("#5a3820"))
	draw_rect(Rect2(c.x - 150, c.y + 24, 300, 4), Color("#2a1a10"))
	# el pergamino
	draw_rect(Rect2(c.x - 26, c.y - 2, 52, 14), Color("#efe0b8").lerp(Color.WHITE, luz))
	for k in 3:
		draw_line(Vector2(c.x - 18, c.y + 2 + k * 3), Vector2(c.x + 18 - k * 6, c.y + 2 + k * 3), Color("#7a6040"), 1)
	# los cinco reyes, cada uno con el color de su reino
	for k in 5:
		var r: Array = REINOS_MAPA[k]
		var x := c.x - 130 + k * 65
		var a: float = clamp((t - 0.3 - k * 0.35) / 0.5, 0.0, 1.0)
		var col: Color = r[1]
		draw_rect(Rect2(x - 10, c.y - 34, 20, 44), Color(col.darkened(0.5), a))
		draw_rect(Rect2(x - 10, c.y - 34, 20, 4), Color(col, a))
		draw_circle(Vector2(x, c.y - 44), 8, Color("#e8c0a0", a))
		# corona
		draw_rect(Rect2(x - 7, c.y - 56, 14, 4), Color(ORO, a))
		for i in 3:
			draw_rect(Rect2(x - 7 + i * 5, c.y - 60, 3, 4), Color(ORO, a))
		# firman uno tras otro: chispa dorada en el pergamino
		if t > 1.8 + k * 0.3 and t < 2.3 + k * 0.3:
			draw_line(Vector2(x, c.y - 20), c + Vector2(-20 + k * 10, 4), Color(ORO, 0.9), 2)

## Después del tratado: quince varas de luz bajan del cielo y los cinco reyes las miran
func _bajan(w: float, h: float) -> void:
	var noche: float = clamp(t / 2.0, 0.0, 1.0)
	draw_rect(Rect2(0, 0, w, h), Color("#1a1030").lerp(Color("#0c0a24"), noche))
	for k in 30:
		var r := RandomNumberGenerator.new()
		r.seed = k * 7 + 3
		draw_rect(Rect2(r.randf() * w, r.randf() * h * 0.5, 2, 2), Color(1, 1, 0.9, 0.3 + 0.3 * sin(total * 2 + k)))
	var colores := ["#ff6a2a", "#8fe3ff", "#5fbf4a", "#ffe14a", "#c070e0", "#ff9dc0", "#70a0ff", "#ffffff"]
	var suelo := h * 0.7
	for k in 15:
		var r := RandomNumberGenerator.new()
		r.seed = k * 31 + 5
		var x: float = w * (0.08 + 0.84 * k / 14.0) + r.randf_range(-10, 10)
		var arranque: float = 0.6 + r.randf() * 2.2
		var u: float = clamp((t - arranque) / 3.2, 0.0, 1.0)
		if u <= 0.0:
			continue
		var y: float = lerp(-40.0, h * (0.18 + r.randf() * 0.2), ease(u, 0.5))
		var col := Color(colores[k % colores.size()])
		# estela de luz que deja al bajar
		draw_line(Vector2(x, y - 60 * (1.0 - u * 0.6)), Vector2(x, y), Color(col, 0.25), 6)
		draw_circle(Vector2(x, y), 14 + 4 * sin(total * 4 + k), Color(col, 0.18))
		draw_line(Vector2(x, y), Vector2(x, y + 26), Color("#e8d8b0"), 3)
		draw_circle(Vector2(x, y), 5, col.lightened(0.3))
	# 0.9.0 · las malditas ya no bajan del cielo: nacieron del dolor de la guerra
	for k in 0:
		var r2 := RandomNumberGenerator.new()
		r2.seed = k * 53 + 11
		var x2: float = w * (0.14 + 0.72 * k / 7.0) + r2.randf_range(-14, 14)
		var u2: float = clamp((t - 3.6 - r2.randf() * 1.2) / 2.6, 0.0, 1.0)
		if u2 <= 0.0:
			continue
		var y2: float = lerp(-40.0, h * (0.08 + r2.randf() * 0.12), ease(u2, 0.5))
		var roja := Color("#c01838")
		# no dejan luz: dejan humo
		for i in 4:
			draw_circle(Vector2(x2 + sin(total * 3 + i + k) * 3, y2 - 14 - i * 10), 5 - i, Color(0.08, 0.02, 0.1, 0.5))
		draw_circle(Vector2(x2, y2), 11 + 3 * sin(total * 7 + k), Color(roja, 0.22))
		draw_line(Vector2(x2, y2), Vector2(x2 + 2, y2 + 24), Color("#1a0e22"), 3)
		draw_circle(Vector2(x2, y2), 4, roja)
		draw_circle(Vector2(x2, y2), 1.5, Color("#ffb0b0"))
	# el suelo y los cinco reyes, de espaldas, mirando arriba
	draw_rect(Rect2(0, suelo, w, h - suelo), Color("#1a1428"))
	for k in 5:
		var rr: Array = REINOS_MAPA[k]
		var x := w / 2 - 130 + k * 65
		var col: Color = rr[1]
		draw_rect(Rect2(x - 10, suelo - 40, 20, 40), col.darkened(0.55))
		draw_circle(Vector2(x, suelo - 48), 8, Color("#3a2a24"))
		draw_rect(Rect2(x - 7, suelo - 60, 14, 4), ORO)
		for i in 3:
			draw_rect(Rect2(x - 7 + i * 5, suelo - 64, 3, 4), ORO)
		# la luz de las varas les ilumina la espalda
		draw_rect(Rect2(x - 10, suelo - 40, 20, 3), Color(1, 0.95, 0.7, 0.5 * clamp((t - 2.0) / 2.0, 0.0, 1.0)))

## Dónde las guardaron: a la izquierda la torre con la cámara de las quince, a la derecha el santuario de las ocho
func _guardan(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0c0a1e"))
	var suelo := h * 0.46   # alto: debajo va la cámara, y abajo del todo el texto
	var mitad := w / 2
	# --- izquierda: la torre más alta y, debajo, la cámara sellada ---
	draw_rect(Rect2(0, 0, mitad, h), Color("#141030"))
	var tx := mitad * 0.5
	draw_rect(Rect2(tx - 22, suelo - 150, 44, 150), Color("#3a3458"))
	draw_colored_polygon(PackedVector2Array([Vector2(tx - 28, suelo - 150), Vector2(tx + 28, suelo - 150), Vector2(tx, suelo - 190)]), Color("#2a2448"))
	draw_rect(Rect2(tx - 5, suelo - 130, 10, 14), Color("#ffd65a", 0.8))
	draw_rect(Rect2(0, suelo, mitad, h - suelo), Color("#1e1a34"))
	# la cámara bajo tierra, con las quince en fila
	var cam := Rect2(mitad * 0.08, suelo + 12, mitad * 0.84, h * 0.72 - suelo - 16)
	draw_rect(cam, Color("#0a0818"))
	draw_rect(cam, Color("#5a5080"), false, 2.0)
	var entran: float = clamp(t / 3.0, 0.0, 1.0)
	var colores := ["#ff6a2a", "#8fe3ff", "#5fbf4a", "#ffe14a", "#c070e0", "#ff9dc0", "#70a0ff", "#ffffff"]
	for k in 15:
		if float(k) / 15.0 > entran:
			break
		var x := cam.position.x + 8 + k * (cam.size.x - 16) / 14.0
		var y := cam.position.y + cam.size.y - 6
		var col := Color(colores[k % colores.size()])
		draw_line(Vector2(x, y), Vector2(x, y - 16), Color("#e8d8b0"), 2)
		draw_circle(Vector2(x, y - 18), 3 + sin(total * 4 + k) * 0.6, col.lightened(0.3))
		draw_circle(Vector2(x, y - 18), 7, Color(col, 0.18))
	# el sello se cierra sobre la cámara
	var sello: float = clamp((t - 3.2) / 1.2, 0.0, 1.0)
	if sello > 0:
		draw_rect(Rect2(cam.position.x, cam.position.y, cam.size.x, 3), Color("#ffd65a", sello))
		draw_arc(Vector2(cam.get_center().x, cam.position.y), 10 * sello, 0, TAU, 24, Color("#ffd65a", sello), 2.0)
	# --- derecha: el santuario de la frontera, con las ocho encadenadas ---
	draw_rect(Rect2(mitad, 0, mitad, h), Color("#1a0c14"))
	draw_rect(Rect2(mitad, suelo, mitad, h - suelo), Color("#24121a"))
	# un muro de la frontera al fondo
	for i in 12:
		draw_rect(Rect2(mitad + i * mitad / 12.0, suelo - 34 - (i % 2) * 4, mitad / 12.0 - 2, 34 + (i % 2) * 4), Color("#4a3a44"))
	# el santuario: arco de piedra
	var sx := mitad + mitad * 0.5
	draw_rect(Rect2(sx - 70, suelo - 80, 14, 80), Color("#5a4450"))
	draw_rect(Rect2(sx + 56, suelo - 80, 14, 80), Color("#5a4450"))
	draw_arc(Vector2(sx, suelo - 80), 63, PI, TAU, 24, Color("#5a4450"), 14.0)
	draw_rect(Rect2(sx - 56, suelo - 80, 112, 80), Color("#120810"))
	var llegan: float = clamp((t - 0.8) / 3.0, 0.0, 1.0)
	for k in 8:
		if float(k) / 8.0 > llegan:
			break
		var x := sx - 46 + k * 13.1
		var y := suelo - 6
		draw_line(Vector2(x, y), Vector2(x + 2, y - 34), Color("#3a2030"), 3)
		draw_circle(Vector2(x + 2, y - 37), 10 + sin(total * 6 + k) * 2, Color("#c01838", 0.2))
		draw_circle(Vector2(x + 2, y - 37), 4.5, Color("#c01838"))
		draw_circle(Vector2(x + 2, y - 37), 1.5, Color("#ffb0b0"))
	# cadenas que las atan
	var atan: float = clamp((t - 3.4) / 1.4, 0.0, 1.0)
	if atan > 0:
		for j in 2:
			var yy := suelo - 14 - j * 14
			var x0 := sx - 56
			var x1: float = lerp(x0, sx + 56, atan)
			var x: float = x0
			while x < x1:
				draw_arc(Vector2(x, yy), 2.5, 0, TAU, 8, Color("#9a8aa0", 0.85), 1.2)
				x += 7
	# la línea que separa los dos lugares: están lejos el uno del otro
	draw_line(Vector2(mitad, 0), Vector2(mitad, h), Color("#ffd65a", 0.35), 2)

## Los muros: crecen murallas de piedra sobre cada frontera
func _muros(w: float, h: float) -> void:
	_mapa_quieto(w, h)
	for k in FRONTERAS.size():
		var linea := _borde(FRONTERAS[k][0], FRONTERAS[k][1], w, h)
		var crece: float = clamp((t - 0.4 - k * 0.35) / 0.8, 0.0, 1.0)
		if crece <= 0:
			continue
		# el muro avanza a lo largo de la frontera
		var largo_total := 0.0
		for i in linea.size() - 1:
			largo_total += linea[i].distance_to(linea[i + 1])
		var hecho := largo_total * crece
		var recorrido := 0.0
		var bloque := 0
		for i in linea.size() - 1:
			var a := linea[i]
			var b := linea[i + 1]
			var seg := a.distance_to(b)
			var d := 0.0
			while d < seg and recorrido + d < hecho:
				var p := a.lerp(b, d / seg)
				draw_rect(Rect2(p.x - 3, p.y - 7, 6, 8), Color("#b0a8bc").darkened(0.18 * (bloque % 2)))
				if bloque % 2 == 0:
					draw_rect(Rect2(p.x - 3, p.y - 10, 3, 3), Color("#c8c0d4"))
				bloque += 1
				d += 5.0
			recorrido += seg
		if crece < 1.0:
			sacudida = max(sacudida, 0.05)

func _mapa_quieto(w: float, h: float) -> void:
	_continente(w, h, [1.0, 1.0, 1.0, 1.0, 1.0], 0.3)
	_nombres(w, h, [1.0, 1.0, 1.0, 1.0, 1.0], 0.3)

## Los primeros Visionarios: los cinco reyes forman una estrella y juran respeto
func _primeros(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0c0a1a"))
	for k in 40:
		var rr := RandomNumberGenerator.new()
		rr.seed = k * 31
		draw_rect(Rect2(rr.randf() * w, rr.randf() * h * 0.7, 2, 2), Color(1, 1, 1, 0.3 + 0.3 * sin(total * 2 + k)))
	var c := Vector2(w / 2, h * 0.4)
	var radio := h * 0.27
	var luz: float = clamp((t - 1.0) / 2.0, 0.0, 1.0)
	var puntas := []
	for k in 5:
		var ang := -PI / 2 + TAU * k / 5.0
		puntas.append(c + Vector2(cos(ang), sin(ang)) * radio)
	# la estrella: cada rey se une con el que está dos puestos más allá
	if t > 2.5:
		var j: float = clamp((t - 2.5) / 2.0, 0.0, 1.0)
		for k in 5:
			var parte: float = clamp(j * 5.0 - k, 0.0, 1.0)
			if parte <= 0:
				continue
			var a: Vector2 = puntas[k]
			var b: Vector2 = puntas[(k + 2) % 5]
			draw_line(a, a.lerp(b, parte), Color(ORO, 0.25), 6)
			draw_line(a, a.lerp(b, parte), Color(ORO, 0.9), 2)
		if j >= 1.0:
			var brillo := 0.5 + 0.5 * sin(total * 3)
			draw_circle(c, 18 + 4 * brillo, Color(ORO, 0.25))
			draw_circle(c, 8, Color(1, 0.95, 0.7, 0.8))
	for k in 5:
		var r: Array = REINOS_MAPA[k]
		var p: Vector2 = puntas[k]
		var a: float = clamp((t - 0.2 - k * 0.25) / 0.5, 0.0, 1.0)
		var col: Color = Color(r[1]).lerp(ORO, luz * 0.5)
		draw_circle(p, 20 + 6 * luz, Color(col, (0.15 + 0.15 * luz) * a))
		# rey con túnica que se vuelve de Visionario
		draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 14), p + Vector2(0, -8), p + Vector2(9, 14)]), Color(col.darkened(0.35 * (1.0 - luz)), a))
		draw_circle(p + Vector2(0, -11), 6, Color(col.lightened(0.25), a))
		var cor: float = (1.0 - luz) * a
		if cor > 0:
			draw_rect(Rect2(p.x - 5, p.y - 20, 10, 3), Color(ORO, cor))
	if t > 4.8:
		var a2: float = clamp((t - 4.8) / 0.8, 0.0, 1.0)
		var f := get_theme_default_font()
		draw_string_outline(f, Vector2(0, h * 0.8 - 12), "«Respeto a los cinco reinos»", HORIZONTAL_ALIGNMENT_CENTER, w, 18, 6, Color(0, 0, 0, a2))
		draw_string(f, Vector2(0, h * 0.8 - 12), "«Respeto a los cinco reinos»", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(ORO, a2))

## 4. Las tres academias: caen sus estandartes
func _escuelas(w: float, h: float) -> void:
	draw_rect(Rect2(0, h * 0.7, w, h * 0.3), Color("#1a1428"))
	for k in 3:
		var e: String = ESC[k]
		var x := w / 2 + (k - 1) * 170
		var cae: float = clamp((t - 0.3 - k * 0.9) / 0.5, 0.0, 1.0)
		if cae <= 0:
			continue
		var y := -140 + 170 * (1.0 - pow(1.0 - cae, 3))
		var col: Color = Mundo.ESCUELAS[e]["color"]
		draw_circle(Vector2(x, y + 70), 70, Color(col, 0.10))
		var ban := Arte.estandarte(e)
		draw_texture_rect(ban, Rect2(x - 46, y, 92, 128), false)
		var em := Arte.emblema(e, 1)
		var ew: float = em.get_width() * 2
		var eh: float = em.get_height() * 2
		draw_texture_rect(em, Rect2(x - ew / 2, y + 44 - eh / 2, ew, eh), false)
		if cae >= 1.0:
			var nombre: String = Mundo.ESCUELAS[e]["corto"]
			draw_string(get_theme_default_font(), Vector2(x - 60, y + 150), nombre, HORIZONTAL_ALIGNMENT_CENTER, 120, 18, Mundo.ESCUELAS[e]["claro"])
			var animal: String = "el " + str(Mundo.ESCUELAS[e]["animal"]) if e != "E" else "el águila"
			if e == "S":
				animal = "la orca"
			draw_string(get_theme_default_font(), Vector2(x - 60, y + 168), animal, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color("#b8acd8"))

## 5. Los ocho Visionarios, encapuchados; uno tiene los ojos rojos
func _visionarios(w: float, h: float) -> void:
	var c := Vector2(w / 2, h * 0.64)
	draw_circle(Vector2(w / 2, h * 0.3), 50, Color("#3a2a60", 0.4))
	for k in 8:
		var ang := PI + PI * (k + 0.5) / 8.0
		var p := c + Vector2(cos(ang) * w * 0.38, sin(ang) * h * 0.42)
		var a: float = clamp((t - k * 0.25) / 0.5, 0.0, 1.0)
		var col := Color("#2a2040", a)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-16, 30), p + Vector2(0, -16), p + Vector2(16, 30)]), col)
		draw_circle(p + Vector2(0, -12), 10, col)
		var ojos := Color("#bfe0ff", a)
		if k == 5 and t > 3.0:
			ojos = Color("#ff3048", a * (0.5 + 0.5 * sin(total * 10)))
		draw_rect(Rect2(p.x - 5, p.y - 13, 3, 2), ojos)
		draw_rect(Rect2(p.x + 2, p.y - 13, 3, 2), ojos)

## 6. Quince varas flotando, y una oscura
func _varas(w: float, h: float) -> void:
	var colores := ["#ff6a2a", "#8fe3ff", "#5fbf4a", "#ffe14a", "#c070e0", "#ff9dc0", "#70a0ff", "#ffffff"]
	for k in 15:
		var ang := PI * 1.1 + PI * 0.8 * k / 14.0
		var p := Vector2(w / 2, h * 0.75) + Vector2(cos(ang) * w * 0.4, sin(ang) * h * 0.5)
		p.y += sin(total * 2 + k) * 3
		var a: float = clamp((t - k * 0.12) / 0.4, 0.0, 1.0)
		var col := Color(colores[k % colores.size()])
		draw_line(p, p + Vector2(0, 34), Color("#8a6a48", a), 3.0)
		draw_circle(p, 5, Color(col, a))
		draw_circle(p, 9, Color(col, 0.2 * a))
	if t > 3.2:
		# la vara oscura, abajo, con humo morado
		var b: float = clamp((t - 3.2) / 1.0, 0.0, 1.0)
		var p := Vector2(w / 2, h * 0.5)
		for k in 8:
			var r := RandomNumberGenerator.new()
			r.seed = k
			var sube := fmod(total * 0.6 + r.randf(), 1.0)
			draw_circle(p + Vector2(r.randf_range(-14, 14), -sube * 50), 6 + sube * 8, Color("#5a2a80", 0.35 * b * (1.0 - sube)))
		draw_line(p, p + Vector2(0, 46), Color("#1a1020", b), 4.0)
		draw_circle(p, 7, Color("#7a1a3a", b))
		draw_circle(p, 3, Color("#ff3048", b))

## 7. La corona, un destello y el título
func _tu(w: float, h: float) -> void:
	var c := Vector2(w / 2, h * 0.34)
	_rayos(c, 260, 20, Color(ORO, 0.18), total * 0.2)
	for k in 3:
		var col: Color = Mundo.ESCUELAS[ESC[k]]["claro"]
		draw_circle(c + Vector2((k - 1) * 120, 30), 40, Color(col, 0.06))
	var cor := Arte.corona(1)
	var crece: float = clamp(t / 0.8, 0.0, 1.0)
	var esc := 4.0 + 1.0 * (1.0 - crece)
	var cw: float = cor.get_width() * esc
	var ch: float = cor.get_height() * esc
	draw_texture_rect(cor, Rect2(c.x - cw / 2, c.y - ch / 2 - 20 + sin(total * 1.5) * 2, cw, ch), false, Color(1, 1, 1, crece))
	if t > 1.2:
		var a: float = clamp((t - 1.2) / 0.8, 0.0, 1.0)
		var f := get_theme_default_font()
		draw_string_outline(f, Vector2(0, c.y + 52), "BEYOND THE CROWN", HORIZONTAL_ALIGNMENT_CENTER, w, 40, 10, Color("#140f24", a))
		draw_string(f, Vector2(0, c.y + 52), "BEYOND THE CROWN", HORIZONTAL_ALIGNMENT_CENTER, w, 40, Color("#ffe38a", a))
	# destello blanco al principio
	if t < 0.6:
		draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.8 * (1.0 - t / 0.6)))
