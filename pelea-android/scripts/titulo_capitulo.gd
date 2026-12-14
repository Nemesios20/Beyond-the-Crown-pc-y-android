extends Control
## Pantalla de título de cada capítulo: el número aparece con un destello,
## el nombre se escribe letra a letra como con tinta de luz, salen chispas del color
## del capítulo y abajo una frase corta adelanta lo que viene.

signal seguir

## Una frase corta por capítulo (en el orden de Juego.CAPITULOS)
const FRASES := [
	"Todo empieza en casa.",
	"Tres escuelas. Un solo camino.",
	"Algo se mueve entre las linternas.",
	"De noche, todo se vende... hasta lo prohibido.",
	"Hay libros que no quieren ser leídos.",
	"Al otro lado del muro, el mundo es otro.",
	"Solo uno levantará la copa.",
	"Lo que se llevaron, hay que ir a buscarlo.",
	"Ser Visionario no es un premio: es un juramento.",
	"Siete días para estar listos.",
	"Lo último que resuena antes del final.",
]
## El color de las chispas de cada capítulo
const COLORES := ["#ffb870", "#8fb0ff", "#ffd65a", "#ff70b0", "#b080ff", "#ff8050", "#ffe38a", "#c070e0", "#fff0b0", "#a040ff", "#c070ff"]
const VEL := 20.0   # letras por segundo del nombre

var numero := 1
var nombre := ""
var edad := ""
var frase := ""
var color := Color.WHITE
var t := 0.0
var lab_num: Label
var lab_nombre: Label
var lab_edad: Label
var lab_frase: Label
var lab_seguir: Label
var listo := false
var chispas: Array = []   # [pos, vel, vida]

func preparar(n: int, nom: String, ed: String) -> void:
	numero = n
	nombre = nom
	edad = ed
	frase = FRASES[clampi(n - 1, 0, FRASES.size() - 1)]
	color = Color(COLORES[clampi(n - 1, 0, COLORES.size() - 1)])

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	lab_num = _lab("CAPÍTULO %d" % numero, 20, color.lightened(0.4))
	lab_nombre = _lab(nombre, 34, Color("#fff4d0"))
	lab_nombre.visible_characters = 0
	lab_edad = _lab(edad, 15, Color("#f4eedd"))
	lab_frase = _lab(frase, 14, color.lightened(0.55))
	lab_seguir = _lab("Toca para seguir ▸", 12, Color("#ffe38a"))
	for l in [lab_num, lab_edad, lab_frase, lab_seguir]:
		l.modulate.a = 0.0
	Sonido.tocar("poder", 1.3)

func _lab(texto: String, tam: int, col: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6 if tam > 20 else 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

## Dónde va cada texto (se recalcula por si cambia el tamaño de la pantalla)
func _colocar() -> void:
	var w := size.x
	var h := size.y
	var margen := 40.0
	var filas := [[lab_num, 0.30, 26], [lab_nombre, 0.44, 48], [lab_edad, 0.56, 22], [lab_frase, 0.68, 40], [lab_seguir, 0.9, 18]]
	for f in filas:
		var l: Label = f[0]
		l.position = Vector2(margen, h * f[1] - f[2] / 2.0)
		l.size = Vector2(w - margen * 2, f[2])

func _process(d: float) -> void:
	t += d
	_colocar()
	# el número entra grande y se asienta, con un destello
	var a: float = clamp(t / 0.35, 0.0, 1.0)
	lab_num.modulate.a = a
	var esc: float = lerp(1.6, 1.0, ease(a, 0.4))
	lab_num.pivot_offset = lab_num.size / 2
	lab_num.scale = Vector2(esc, esc)
	# el nombre se escribe letra a letra
	var letras := int(max(0.0, t - 0.6) * VEL)
	if letras > lab_nombre.visible_characters and letras <= nombre.length():
		if letras % 2 == 0:
			Sonido.tocar("texto", 1.0 + randf() * 0.2)
	lab_nombre.visible_characters = min(letras, nombre.length())
	var fin_nombre := 0.6 + nombre.length() / VEL
	lab_edad.modulate.a = clamp((t - fin_nombre) / 0.4, 0.0, 1.0)
	lab_frase.modulate.a = clamp((t - fin_nombre - 0.4) / 0.6, 0.0, 1.0)
	lab_seguir.modulate.a = (0.5 + 0.5 * sin(t * 4.0)) * clamp((t - 1.0) / 0.4, 0.0, 1.0)
	# chispas que suben del color del capítulo
	if chispas.size() < 60 and randf() < 0.6:
		chispas.append([Vector2(randf() * size.x, size.y + 4), Vector2(randf_range(-10, 10), randf_range(-50, -20)), randf_range(2.0, 4.5)])
	# cuando el nombre se está escribiendo, la "pluma" suelta chispas en la última letra
	for c in chispas:
		c[0] += c[1] * d
		c[2] -= d
	chispas = chispas.filter(func(c): return c[2] > 0)
	if t > 6.5:
		_seguir()
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	# rayos suaves que giran detrás del título
	var centro := Vector2(w / 2, h * 0.44)
	for k in 12:
		var ang := k * TAU / 12.0 + t * 0.15
		var p1 := centro + Vector2.from_angle(ang - 0.06) * w
		var p2 := centro + Vector2.from_angle(ang + 0.06) * w
		draw_colored_polygon(PackedVector2Array([centro, p1, p2]), Color(color, 0.05))
	# la línea de adorno se abre desde el centro, con un rombo en medio
	var abre: float = clamp((t - 0.35) / 0.5, 0.0, 1.0)
	var y := h * 0.36
	var ancho := w * 0.32 * ease(abre, 0.4)
	if ancho > 1:
		draw_line(Vector2(w / 2 - ancho, y), Vector2(w / 2 + ancho, y), Color(color, 0.8), 2.0)
		var y2 := h * 0.51
		draw_line(Vector2(w / 2 - ancho * 0.7, y2), Vector2(w / 2 + ancho * 0.7, y2), Color(color, 0.5), 1.0)
		for s in [-1, 1]:
			draw_circle(Vector2(w / 2 + s * ancho, y), 2.5, color.lightened(0.5))
	var rombo := PackedVector2Array([Vector2(w / 2, y - 6 * abre), Vector2(w / 2 + 6 * abre, y), Vector2(w / 2, y + 6 * abre), Vector2(w / 2 - 6 * abre, y)])
	if abre > 0:
		draw_colored_polygon(rombo, color.lightened(0.3))
	for c in chispas:
		var vida: float = c[2]
		draw_rect(Rect2(c[0], Vector2(2, 2)), Color(color.lightened(0.3), clamp(vida / 2.0, 0.0, 0.8)))
	# destello blanco del principio
	if t < 0.35:
		draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.7 * (1.0 - t / 0.35)))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		# primer toque: termina de escribir; segundo: sigue
		if lab_nombre.visible_characters < nombre.length():
			t = 0.6 + nombre.length() / VEL + 1.0
		elif t > 0.5:
			_seguir()

func _seguir() -> void:
	if listo:
		return
	listo = true
	seguir.emit()
