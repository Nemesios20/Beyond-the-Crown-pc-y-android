extends Node2D
## Controles táctiles: palanca a la izquierda y 4 botones a la derecha (varios dedos a la vez).

var pelea
var activo := false
var fuente: Font
var joy_idx := -1
var joy_origen := Vector2.ZERO
var joy_vec := Vector2.ZERO
var toques := {}   # índice de dedo -> acción

func _ready() -> void:
	fuente = ThemeDB.fallback_font
	activo = Juego.datos.get("tactil", DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"))

## Botones en arco alrededor del pulgar derecho: [acción, texto, centro, radio, color]
func _botones() -> Array:
	var t := get_viewport_rect().size
	return [
		["golpe", "GOLPE", Vector2(t.x - 58, t.y - 52), 26.0, Color("#e04848")],
		["salto", "SALTO", Vector2(t.x - 118, t.y - 32), 20.0, Color("#58b0e0")],
		["esquive", "ESQUIVA", Vector2(t.x - 124, t.y - 88), 18.0, Color("#5ad08a")],
		["magia", "", Vector2(t.x - 80, t.y - 118), 23.0, _color_magia()],
		["especial", "ESPECIAL", Vector2(t.x - 28, t.y - 108), 20.0, Color("#ffd23a")],
		["pausa", "II", Vector2(t.x - 22, 22), 14.0, Color("#40385a")],
	]

func _heroe():
	if pelea and pelea.heroe and is_instance_valid(pelea.heroe):
		return pelea.heroe
	return null

func _color_magia() -> Color:
	var h = _heroe()
	if h != null and not h.magia_info.is_empty():
		return Color(h.magia_info[3])
	return Color("#9a60e0")

func _joy_base() -> Vector2:
	return Vector2(76, get_viewport_rect().size.y - 70)

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not activo:
		return
	var base := joy_origen if joy_idx >= 0 else _joy_base()
	var usando := joy_idx >= 0
	draw_circle(base, 38, Color(1, 1, 1, 0.06 if usando else 0.03))
	draw_arc(base, 38, 0, TAU, 40, Color(1, 1, 1, 0.22 if usando else 0.12), 1.5)
	for k in 4:  # flechitas guía
		var ang := k * PI / 2
		var punta := base + Vector2.from_angle(ang) * 32
		draw_colored_polygon([punta, punta + Vector2.from_angle(ang + 2.5) * 5, punta + Vector2.from_angle(ang - 2.5) * 5], Color(1, 1, 1, 0.16))
	draw_circle(base + joy_vec * 26, 15, Color(1, 1, 1, 0.22 if usando else 0.12))
	draw_arc(base + joy_vec * 26, 15, 0, TAU, 24, Color(1, 1, 1, 0.3), 1.5)
	var h = _heroe()
	var t := Time.get_ticks_msec() / 1000.0
	for b in _botones():
		var pulsado: bool = b[0] in toques.values()
		var c: Color = b[4]
		var centro: Vector2 = b[2]
		var r: float = b[3] * (0.92 if pulsado else 1.0)
		if b[0] == "magia":
			_dibujar_magia(centro, r, c, h, pulsado, t)
			continue
		var listo := true
		var progreso := 1.0
		if h != null and b[0] == "esquive":
			progreso = 1.0 - h.cd_rueda / 0.9
			listo = h.cd_rueda <= 0
		if h != null and b[0] == "especial":
			var meta := 50.0 if Juego.heroe["lineas"] == 1 else 100.0
			progreso = clamp(h.linea / meta, 0.0, 1.0)
			listo = h.especial_listo() != ""
		var alfa := 0.45 if pulsado else (0.16 if listo else 0.07)
		draw_circle(centro, r, Color(c.darkened(0.2), alfa))
		draw_arc(centro, r, 0, TAU, 32, Color(c.lightened(0.4), 0.45 if listo else 0.18), 1.5)
		if progreso < 1.0 or b[0] == "especial":
			draw_arc(centro, r - 2.5, -PI / 2, -PI / 2 + TAU * progreso, 32, Color(c.lightened(0.3), 0.8), 3)
		if listo and b[0] == "especial":
			draw_arc(centro, r + 3 + sin(t * 6) * 1.5, 0, TAU, 32, Color(c, 0.6), 2)
		var texto: String = b[1]
		if h != null and b[0] == "especial":
			texto = _texto_especial(h)
			if texto == "INVOCAR":
				# la Coronación lista: el botón cambia al color de tu Magic Cane
				var cv := Color(Mundo.VARAS[Juego.heroe["vara"]][6])
				draw_circle(centro, r, Color(cv, 0.35 + sin(t * 8) * 0.1))
				draw_arc(centro, r + 5 + sin(t * 6) * 2, 0, TAU, 32, cv, 2.5)
		var tinta := Color(1, 1, 1, 0.9 if listo else 0.35)
		_icono(b[0], texto, centro, r, tinta)
		if b[0] == "especial":
			# el especial cambia, así que lleva su nombre pequeñito debajo
			draw_string(fuente, centro + Vector2(-34, r + 10), texto, HORIZONTAL_ALIGNMENT_CENTER, 68, 7, Color(1, 1, 1, 0.7 if listo else 0.35))

## Dibujo de cada botón: puño, salto, voltereta y el especial (estrella, llama o corona)
func _icono(accion: String, texto: String, c: Vector2, r: float, col: Color) -> void:
	var u := r / 20.0
	match accion:
		"golpe":
			# un puño: cuatro nudillos, la palma y el pulgar
			var base := c + Vector2(-8, -6) * u
			for k in 4:
				draw_rect(Rect2(base + Vector2(k * 4.2, 0) * u, Vector2(3.8, 5) * u), col)
			draw_rect(Rect2(c + Vector2(-8, -1) * u, Vector2(16.6, 9) * u), col)
			draw_rect(Rect2(c + Vector2(-11, 0) * u, Vector2(4, 6) * u), col)
			draw_rect(Rect2(c + Vector2(-5, 8) * u, Vector2(10, 3) * u), Color(col, col.a * 0.7))
			# líneas de golpe
			for k in 3:
				var y := (-6 + k * 6) * u
				draw_line(c + Vector2(11 * u, y), c + Vector2(15 * u, y), col, 1.2)
		"salto":
			# dos flechas hacia arriba y el suelo
			for k in 2:
				var y := (-7 + k * 7) * u
				draw_polyline([c + Vector2(-7, y + 5) * Vector2(u, 1), c + Vector2(0, y), c + Vector2(7, y + 5) * Vector2(u, 1)], col, 2.2 * u)
			draw_line(c + Vector2(-8, 9) * u, c + Vector2(8, 9) * u, Color(col, col.a * 0.6), 1.5)
		"esquive":
			# flecha que da la vuelta (voltereta)
			draw_arc(c, 8 * u, -PI * 0.9, PI * 0.6, 18, col, 2.2 * u)
			var punta := c + Vector2.from_angle(PI * 0.6) * 8 * u
			draw_colored_polygon([punta + Vector2(4, -2) * u, punta + Vector2(-3, -4) * u, punta + Vector2(-1, 4) * u], col)
		"pausa":
			draw_rect(Rect2(c + Vector2(-5, -6) * u, Vector2(3.5, 12) * u), col)
			draw_rect(Rect2(c + Vector2(1.5, -6) * u, Vector2(3.5, 12) * u), col)
		"especial":
			if texto == "INVOCAR":
				# una corona
				var pts := PackedVector2Array([c + Vector2(-10, 6) * u, c + Vector2(-10, -6) * u, c + Vector2(-5, 0) * u, c + Vector2(0, -9) * u, c + Vector2(5, 0) * u, c + Vector2(10, -6) * u, c + Vector2(10, 6) * u])
				draw_colored_polygon(pts, col)
			elif texto == "2ª PIEL":
				# una llama
				var pts := PackedVector2Array([c + Vector2(0, -11) * u, c + Vector2(6, -2) * u, c + Vector2(7, 5) * u, c + Vector2(0, 10) * u, c + Vector2(-7, 5) * u, c + Vector2(-6, -2) * u, c + Vector2(-2, 0) * u])
				draw_colored_polygon(pts, col)
				draw_circle(c + Vector2(0, 4) * u, 3 * u, Color(0, 0, 0, 0.25))
			else:
				# una estrella (golpe de escuela)
				var pts := PackedVector2Array()
				for k in 10:
					var rr := (10.0 if k % 2 == 0 else 4.2) * u
					pts.append(c + Vector2.from_angle(-PI / 2 + k * TAU / 10) * rr)
				draw_colored_polygon(pts, col)

## Botón de magia: runa del color de tu magia, se llena con el maná y brilla cuando está listo
func _dibujar_magia(c: Vector2, r: float, col: Color, h, pulsado: bool, t: float) -> void:
	var mana: float = h.mana if h != null else 100.0
	var coste: float = h.coste_magia() if h != null else 25.0
	var listo := mana >= coste
	draw_circle(c, r, Color(0.06, 0.04, 0.12, 0.18))
	# relleno según el maná que falta para el próximo hechizo
	var lleno: float = clamp(mana / coste, 0.0, 1.0)
	draw_circle(c, r * lleno, Color(col, 0.18 if not pulsado else 0.4))
	# anillo exterior con marcas
	draw_arc(c, r, 0, TAU, 40, Color(col.lightened(0.3), 0.75 if listo else 0.3), 2)
	for k in 8:
		var a := k * TAU / 8 + t * 0.6
		draw_line(c + Vector2.from_angle(a) * (r - 4), c + Vector2.from_angle(a) * (r + 1), Color(col.lightened(0.4), 0.5 if listo else 0.2), 1.5)
	# runa: rombo con estrella interior
	var giro := t * (1.5 if listo else 0.3)
	var pts: PackedVector2Array = []
	for k in 8:
		var rr := r * (0.55 if k % 2 == 0 else 0.22)
		pts.append(c + Vector2.from_angle(giro + k * TAU / 8) * rr)
	draw_colored_polygon(pts, Color(col.lightened(0.5), 0.85 if listo else 0.3))
	draw_circle(c, r * 0.12, Color(1, 1, 1, 0.9 if listo else 0.3))
	if listo:
		draw_arc(c, r + 3 + sin(t * 5) * 1.5, 0, TAU, 40, Color(col, 0.5), 2)
	# cuántos hechizos tienes
	var cargas := int(mana / coste)
	for k in cargas:
		draw_circle(c + Vector2(-r * 0.5 + k * 7, r + 7), 2.2, Color(col.lightened(0.4), 0.9))

func _input(ev: InputEvent) -> void:
	if not activo or pelea == null or pelea.pausado:
		if ev is InputEventScreenTouch and not ev.pressed:
			_soltar(ev.index)
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			for b in _botones():
				if ev.position.distance_to(b[2]) <= b[3] * 1.4:
					if b[0] == "pausa":
						pelea.mostrar_pausa()
					else:
						toques[ev.index] = b[0]
						Input.action_press(b[0])
					get_viewport().set_input_as_handled()
					return
			if ev.position.x < get_viewport_rect().size.x * 0.45 and joy_idx < 0:
				joy_idx = ev.index
				joy_origen = ev.position
				joy_vec = Vector2.ZERO
				get_viewport().set_input_as_handled()
		else:
			_soltar(ev.index)
	elif ev is InputEventScreenDrag and ev.index == joy_idx:
		joy_vec = ((ev.position - joy_origen) / 50.0).limit_length(1.0)
		_aplicar_joy()
		get_viewport().set_input_as_handled()

func _soltar(idx: int) -> void:
	if idx == joy_idx:
		joy_idx = -1
		joy_vec = Vector2.ZERO
		_aplicar_joy()
	if toques.has(idx):
		var acc: String = toques[idx]
		toques.erase(idx)
		if not acc in toques.values():
			Input.action_release(acc)

func _aplicar_joy() -> void:
	var pares := [["der", joy_vec.x], ["izq", -joy_vec.x], ["aba", joy_vec.y], ["arr", -joy_vec.y]]
	for par in pares:
		if par[1] > 0.25:
			Input.action_press(par[0], par[1])
		else:
			Input.action_release(par[0])

## Qué dice el botón especial según tus líneas y lo que tienes listo
func _texto_especial(h) -> String:
	var lineas: int = Juego.heroe["lineas"]
	if lineas == 1:
		return "ESCUELA"
	if lineas == 3 and h.piel_t > 0:
		return "INVOCAR"
	return "2ª PIEL"
