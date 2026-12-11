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

func _botones() -> Array:
	var t := get_viewport_rect().size
	var esp: String = ""
	if pelea and pelea.heroe and is_instance_valid(pelea.heroe):
		esp = pelea.heroe.especial_listo()
	return [
		["golpe", "GOLPE", Vector2(t.x - 86, t.y - 78), 42.0, Color("#e04848")],
		["salto", "SALTO", Vector2(t.x - 186, t.y - 52), 33.0, Color("#58b0e0")],
		["magia", "MAGIA", Vector2(t.x - 70, t.y - 180), 33.0, Color("#9a60e0")],
		["especial", "ESPECIAL", Vector2(t.x - 172, t.y - 146), 33.0, Color("#ffd23a") if esp != "" else Color("#6a6050")],
		["pausa", "II", Vector2(t.x - 32, 30), 22.0, Color("#40385a")],
	]

func _joy_base() -> Vector2:
	return Vector2(110, get_viewport_rect().size.y - 100)

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not activo:
		return
	var base := joy_origen if joy_idx >= 0 else _joy_base()
	draw_circle(base, 58, Color(1, 1, 1, 0.12))
	draw_arc(base, 58, 0, TAU, 40, Color(1, 1, 1, 0.35), 3)
	draw_circle(base + joy_vec * 40, 26, Color(1, 1, 1, 0.4))
	for b in _botones():
		var pulsado: bool = b[0] in toques.values()
		var c: Color = b[4]
		draw_circle(b[2], b[3], Color(c, 0.75 if pulsado else 0.45))
		draw_arc(b[2], b[3], 0, TAU, 32, Color(1, 1, 1, 0.6), 2)
		var tam := 13 if b[1].length() > 5 else 15
		draw_string(fuente, b[2] + Vector2(-b[3], 5), b[1], HORIZONTAL_ALIGNMENT_CENTER, b[3] * 2, tam, Color.WHITE)

func _input(ev: InputEvent) -> void:
	if not activo or pelea == null or pelea.pausado:
		if ev is InputEventScreenTouch and not ev.pressed:
			_soltar(ev.index)
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			for b in _botones():
				if ev.position.distance_to(b[2]) <= b[3] * 1.25:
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
