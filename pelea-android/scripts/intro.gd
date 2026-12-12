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
	["escuelas", 6.5, "Hoy, tres academias forman a quienes quieren más: Easton, Walkis y Saint Ars."],
	["visionarios", 6.5, "Ocho Visionarios Divinos sostienen el reino. Pero se murmura que no todos son lo que parecen."],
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
