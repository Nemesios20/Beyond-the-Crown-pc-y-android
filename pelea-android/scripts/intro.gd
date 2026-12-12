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
	["muros", 6.5, "En cada frontera levantaron muros, para no volver a cruzarlas con odio."],
	["primeros", 8.0, "Esos cinco reyes fueron los primeros Visionarios Divinos. Un Visionario puede venir de cualquier reino, pero jura respetar a los demás."],
	["marca", 7.0, "Pero la paz no curó todas las heridas. En algunos reinos quedó una marca que nunca se borró."],
	["escuelas", 6.5, "Hoy, tres academias forman a quienes quieren más: Easton, Walkis y Saint Ars."],
	["visionarios", 6.5, "Hoy son ocho Visionarios Divinos los que sostienen la paz. Pero se murmura que no todos son lo que parecen."],
	["varas", 6.5, "Quince varas esperan a quien las merezca. Y hay otras, más oscuras, de las que nadie habla en voz alta."],
	["tu", 8.0, "Esta es tu historia: crecerás desde niño, elegirás tu camino y pelearás por él. Más allá de la corona."],
]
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
	t = 0.0
	saliendo = false
	texto.text = PLANOS[n][2]
	texto.visible_characters = 0
	match PLANOS[n][0]:
		"origen": Sonido.tocar("poder", 0.6)
		"lineas": Sonido.tocar("magia", 0.8)
		"escuelas": Sonido.tocar("logro", 0.9)
		"visionarios": Sonido.tocar("ko", 0.5)
		"guerra": Sonido.tocar("golpe_fuerte", 0.7)
		"tratado": Sonido.tocar("logro", 0.8)
		"marca": Sonido.tocar("alarma", 0.6)
		"tu":
			Sonido.tocar("poder", 1.2)
			sacudida = 0.4

func _process(delta: float) -> void:
	if n >= PLANOS.size():
		return
	t += delta
	total += delta
	sacudida = max(0.0, sacudida - delta)
	_avanzar_tiempo(delta)
	queue_redraw()

## Duración real del plano: al menos lo que tarda en leerse el texto, con calma
func dur_plano() -> float:
	return max(float(PLANOS[n][1]), texto.text.length() / VEL_TEXTO + 1.5)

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
		aviso_seguir.visible = esperando and fmod(total, 1.0) < 0.65
	if t >= d:
		_siguiente()

func _siguiente() -> void:
	n += 1
	if n >= PLANOS.size():
		_terminar()
		return
	_empezar_plano()

func _terminar() -> void:
	if is_queued_for_deletion():
		return
	n = PLANOS.size()
	set_process(false)
	termino.emit()
	queue_free()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		# primer toque: termina de escribir el texto; segundo: siguiente plano
		if texto.visible_characters < texto.text.length() and texto.visible_characters >= 0:
			t = max(t, texto.text.length() / VEL_TEXTO)
		else:
			saliendo = true

# ---------------------------------------------------------
# Dibujo de cada plano
# ---------------------------------------------------------
func _draw() -> void:
	if n >= PLANOS.size():
		return
	var w := size.x
	var h := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, h + 20), Color("#07040e"))
	match PLANOS[n][0]:
		"origen": _origen(w, h)
		"lineas": _lineas(w, h)
		"tres": _tres(w, h)
		"escuelas": _escuelas(w, h)
		"visionarios": _visionarios(w, h)
		"varas": _varas(w, h)
		"reinos": _mapa(w, h, false)
		"guerra": _guerra(w, h)
		"tratado": _tratado(w, h)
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

func _mancha(c: Vector2, r: float, col: Color, semilla: int) -> void:
	var pts := PackedVector2Array()
	var rr := RandomNumberGenerator.new()
	rr.seed = semilla
	for k in 14:
		var ang := TAU * k / 14
		pts.append(c + Vector2(cos(ang), sin(ang) * 0.75) * r * rr.randf_range(0.8, 1.15))
	draw_colored_polygon(pts, col)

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

## El mapa de los cinco reinos; con "herida", una grieta roja se extiende por uno de ellos
func _mapa(w: float, h: float, herida: bool) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0a1428"))
	for k in 8:
		draw_line(Vector2(0, h * 0.1 * k + fmod(total * 6, h * 0.1)), Vector2(w, h * 0.1 * k + fmod(total * 6, h * 0.1)), Color(1, 1, 1, 0.03), 1)
	var f := get_theme_default_font()
	for k in REINOS_MAPA.size():
		var r: Array = REINOS_MAPA[k]
		var c: Vector2 = r[2] * Vector2(w, h * 0.86)
		var a: float = 1.0 if herida else clamp((t - 0.5 - k * 0.8) / 0.5, 0.0, 1.0)
		if a <= 0:
			continue
		var col: Color = r[1]
		_mancha(c, 70, Color(col.darkened(0.45), a), k)
		_mancha(c, 58, Color(col.darkened(0.2), a), k + 10)
		_icono_reino(r[3], c + Vector2(0, -6), Color(col, a))
		draw_string_outline(f, Vector2(c.x - 70, c.y + 32), r[0], HORIZONTAL_ALIGNMENT_CENTER, 140, 14, 5, Color(0, 0, 0, a))
		draw_string(f, Vector2(c.x - 70, c.y + 32), r[0], HORIZONTAL_ALIGNMENT_CENTER, 140, 14, Color(col.lightened(0.4), a))
	if herida:
		# la herida que no cicatrizó: una grieta roja que late y humo oscuro
		var b: float = clamp((t - 1.0) / 2.5, 0.0, 1.0)
		var rr := RandomNumberGenerator.new()
		rr.seed = 7
		# la herida quedó en más de un reino: nadie sabe de cuál vendrá el peligro
		var pulso := 0.6 + 0.4 * sin(total * 5)
		for idx in [1, 3]:
			var centro: Vector2 = REINOS_MAPA[idx][2] * Vector2(w, h * 0.86) + Vector2(0, -10)
			var p := centro
			for k in int(12 * b):
				var q := p + Vector2(rr.randf_range(-24, 24), rr.randf_range(-14, 14))
				draw_line(p, q, Color("#ff2848", pulso), 2)
				p = q
			for k in 8:
				var sube := fmod(total * 0.5 + k * 0.12, 1.0)
				draw_circle(centro + Vector2(sin(k * 2.0) * 26, -sube * 60), 5 + sube * 12, Color("#2a0a18", 0.5 * b * (1.0 - sube)))
		if t > 4.0:
			# unos ojos rojos que miran desde la oscuridad, entre los reinos
			var e: float = clamp((t - 4.0) / 0.8, 0.0, 1.0)
			draw_rect(Rect2(w * 0.5 - 10, h * 0.7, 6, 3), Color("#ff3048", e * pulso))
			draw_rect(Rect2(w * 0.5 + 4, h * 0.7, 6, 3), Color("#ff3048", e * pulso))

## La guerra: dos ejércitos chocan bajo un cielo rojo
func _guerra(w: float, h: float) -> void:
	for k in 10:
		draw_rect(Rect2(0, h * 0.07 * k, w, h * 0.07 + 1), Color("#1a0608").lerp(Color("#a8301a"), k / 10.0))
	var suelo := h * 0.7
	draw_rect(Rect2(0, suelo, w, h - suelo), Color("#1a0e10"))
	var avance: float = clamp(t / 2.0, 0.0, 1.0)
	var lados := [[REINOS_MAPA[0][1], -1], [REINOS_MAPA[3][1], 1]]
	for lado in lados:
		var col: Color = lado[0]
		var sgn: int = lado[1]
		for k in 9:
			var x: float = w * 0.5 + sgn * (w * 0.45 - avance * w * 0.33 + (k % 3) * 22 + (k / 3) * 8)
			var y: float = suelo - 10 - (k / 3) * 8 + sin(total * 8 + k) * 1.5
			draw_rect(Rect2(x - 4, y - 14, 8, 14), col.darkened(0.5))
			draw_circle(Vector2(x, y - 18), 4, col.darkened(0.5))
			draw_line(Vector2(x, y - 30), Vector2(x, y - 6), Color("#8a8a90"), 1)
		# su estandarte
		var bx: float = w * 0.5 + sgn * (w * 0.48 - avance * w * 0.3)
		draw_line(Vector2(bx, suelo - 70), Vector2(bx, suelo), Color("#5a4030"), 2)
		draw_rect(Rect2(bx - (16 if sgn > 0 else 0), suelo - 70, 16, 12), col)
	if t > 1.6:
		# rayos de magia que cruzan el cielo
		for k in 6:
			var u := fmod(total * 0.9 + k * 0.17, 1.0)
			var a := Vector2(w * (0.15 + 0.12 * k), suelo - 40)
			var b := Vector2(w * (0.85 - 0.1 * k), h * 0.1)
			draw_line(a, a.lerp(b, u), Color([Color("#ffd23a"), Color("#ff6a3a"), Color("#8fe3ff")][k % 3], 0.8 * (1.0 - u)), 2)
		draw_circle(Vector2(w * 0.5, suelo - 20), 20 + 10 * sin(total * 12), Color(1, 0.8, 0.4, 0.35))
		sacudida = max(sacudida, 0.08)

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

## Los muros: crecen murallas de piedra en las fronteras del mapa
func _muros(w: float, h: float) -> void:
	_mapa_quieto(w, h)
	var fronteras := [[Vector2(0.37, 0.2), Vector2(0.37, 0.62)], [Vector2(0.63, 0.2), Vector2(0.63, 0.62)], [Vector2(0.2, 0.5), Vector2(0.4, 0.5)], [Vector2(0.6, 0.5), Vector2(0.82, 0.5)]]
	for k in fronteras.size():
		var a: Vector2 = fronteras[k][0] * Vector2(w, h)
		var b: Vector2 = fronteras[k][1] * Vector2(w, h)
		var crece: float = clamp((t - 0.5 - k * 0.6) / 0.9, 0.0, 1.0)
		var largo := a.distance_to(b)
		var dirv := (b - a).normalized()
		var bloques := int(largo / 10)
		for i in bloques:
			var p := a + dirv * (i * 10 + 5)
			var alto := 14.0 * crece
			draw_rect(Rect2(p.x - 5, p.y - alto, 10, alto), Color("#9a90a8").darkened(0.15 * (i % 2)))
			if i % 2 == 0 and crece >= 1.0:
				draw_rect(Rect2(p.x - 5, p.y - alto - 4, 4, 4), Color("#9a90a8"))
		if crece > 0 and crece < 1.0:
			sacudida = max(sacudida, 0.05)

func _mapa_quieto(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0a1428"))
	for k in REINOS_MAPA.size():
		var r: Array = REINOS_MAPA[k]
		var c: Vector2 = r[2] * Vector2(w, h * 0.86)
		_mancha(c, 70, Color(r[1]).darkened(0.55), k)
		_icono_reino(r[3], c + Vector2(0, -6), Color(r[1]).darkened(0.2))

## Los primeros Visionarios: los cinco reyes se vuelven siluetas de luz y juran respeto
func _primeros(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), Color("#0c0a1a"))
	var c := Vector2(w / 2, h * 0.56)
	var luz: float = clamp((t - 1.5) / 2.0, 0.0, 1.0)
	for k in 5:
		var r: Array = REINOS_MAPA[k]
		var ang := PI + PI * (k + 0.5) / 5.0
		var p := c + Vector2(cos(ang) * w * 0.3, sin(ang) * h * 0.32)
		var col: Color = Color(r[1]).lerp(ORO, luz * 0.6)
		draw_circle(p + Vector2(0, -6), 26 + 8 * luz, Color(col, 0.12 + 0.1 * luz))
		# de rey a Visionario: la túnica se alarga
		draw_colored_polygon(PackedVector2Array([p + Vector2(-12, 26), p + Vector2(0, -12), p + Vector2(12, 26)]), col.darkened(0.3 * (1.0 - luz)))
		draw_circle(p + Vector2(0, -16), 8, col.lightened(0.2))
		if luz < 0.6:
			draw_rect(Rect2(p.x - 6, p.y - 28, 12, 4), Color(ORO, 1.0 - luz))
		# los hilos del juramento, de cada uno a todos los demás
		if t > 3.5:
			var j: float = clamp((t - 3.5) / 1.5, 0.0, 1.0)
			for k2 in range(k + 1, 5):
				var ang2 := PI + PI * (k2 + 0.5) / 5.0
				var p2 := c + Vector2(cos(ang2) * w * 0.3, sin(ang2) * h * 0.32)
				draw_line(p + Vector2(0, -16), p + Vector2(0, -16) + (p2 - p) * j, Color(ORO, 0.5), 1.5)
	if t > 5.0:
		var a: float = clamp((t - 5.0) / 0.8, 0.0, 1.0)
		var f := get_theme_default_font()
		draw_string_outline(f, Vector2(0, c.y + 26), "«Respeto a los cinco reinos»", HORIZONTAL_ALIGNMENT_CENTER, w, 18, 6, Color(0, 0, 0, a))
		draw_string(f, Vector2(0, c.y + 26), "«Respeto a los cinco reinos»", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(ORO, a))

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
