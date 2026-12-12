extends Control
## Entrenamiento con "quick time events": van saliendo órdenes y hay que
## cumplirlas antes de que se cierre el anillo de tiempo.
##   toca     -> tocar el círculo
##   desliza  -> deslizar el dedo en la dirección de la flecha
##   manten   -> mantener el dedo y soltarlo cuando el anillo llegue a la zona dorada
##   rafaga   -> tocar muchas veces seguidas
## Al terminar emite terminado(true) si lo lograste o terminado(false) si te rendiste.

signal terminado(exito: bool)

const ORDENES_TIPOS := ["toca", "desliza", "manten", "rafaga"]

var modo := "piel"          # "piel", "invocar" o "invocar2" (segunda oportunidad)
var color := Color("#ffd23a")
var titulo := ""
var puede_rendirse := false

var total := 8              # órdenes que hay que cumplir
var fallos_max := 2         # fallos permitidos (con uno más, pierdes)
var t_orden := 1.8          # segundos para cada orden
var veces_rafaga := 5

var n := 0
var fallos := 0
var t := 0.0
var total_t := 0.0
var estado := "cuenta"      # cuenta, orden, pausa, ganado, perdido
var actual := {}
var pulsando := false
var pos_pulsar := Vector2.ZERO
var t_pulsar := 0.0
var avisos := []            # textos que suben: [texto, pos, tiempo, color]
var intentos := 0
var botones: Control = null
var fuente: Font
var demo := false           # solo para capturas: enseña los cuatro tipos de orden seguidos

func preparar(m: String, col: Color, nombre: String) -> void:
	modo = m
	color = col
	titulo = nombre
	var dif: int = Juego.dificultad()
	match modo:
		"piel":
			total = 8
			fallos_max = [3, 2, 2][dif]
			t_orden = [2.5, 1.9, 1.6][dif]
			veces_rafaga = [4, 6, 7][dif]
			puede_rendirse = false
		"invocar":
			total = 15
			fallos_max = [2, 1, 1][dif]
			t_orden = [1.8, 1.3, 1.1][dif]
			veces_rafaga = [6, 9, 10][dif]
			puede_rendirse = true
		_:
			total = 18
			fallos_max = [2, 1, 1][dif]
			t_orden = [1.6, 1.15, 1.0][dif]
			veces_rafaga = [7, 10, 11][dif]
			puede_rendirse = true

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	fuente = get_theme_default_font()
	_empezar()

func _empezar() -> void:
	intentos += 1
	n = 0
	fallos = 0
	t = 0.0
	estado = "cuenta"
	actual = {}
	pulsando = false
	if botones != null:
		botones.queue_free()
		botones = null

func _vista() -> Vector2:
	return get_viewport_rect().size

func _nueva_orden() -> void:
	var v := _vista()
	var tipo: String = ORDENES_TIPOS[randi() % ORDENES_TIPOS.size()]
	# la primera orden siempre es un toque, para empezar con calma
	if n == 0:
		tipo = "toca"
	if demo:
		tipo = ORDENES_TIPOS[(int(total_t / 2.2)) % ORDENES_TIPOS.size()]
	actual = {"tipo": tipo, "pos": Vector2(randf_range(110, v.x - 170), randf_range(150, v.y - 80)), "cuenta": 0, "lleno": 0.0}
	match tipo:
		"desliza":
			actual["dir"] = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN][randi() % 4]
			actual["pos"] = v * 0.5 + Vector2(-30, 10)
		"manten":
			actual["zona"] = randf_range(0.62, 0.8)
		"rafaga":
			actual["pos"] = v * 0.5 + Vector2(-30, 10)
	t = 0.0
	estado = "orden"

func _process(delta: float) -> void:
	total_t += delta
	t += delta
	for a in avisos:
		a[2] += delta
	avisos = avisos.filter(func(a): return a[2] < 0.9)
	match estado:
		"cuenta":
			if t >= (1.8 if not Juego.prueba else 0.1):
				_nueva_orden()
		"orden":
			var limite := t_orden * (1.6 if actual["tipo"] == "rafaga" else 1.0) * (1.35 if actual["tipo"] == "manten" else 1.0)
			if actual["tipo"] == "manten" and pulsando:
				actual["lleno"] += delta / 1.1
				if actual["lleno"] > 1.0:
					_fallo("¡Muy tarde!")
			elif t >= limite:
				if demo:
					_nueva_orden()
				else:
					_fallo("¡Tiempo!")
			elif Juego.prueba and t >= 0.25:
				_jugar_solo()
		"pausa":
			if t >= (0.35 if not Juego.prueba else 0.02):
				if n >= total:
					_ganar()
				else:
					_nueva_orden()
		"ganado":
			if t >= (1.8 if not Juego.prueba else 0.05):
				set_process(false)
				terminado.emit(true)
				queue_free()
		"perdido":
			if Juego.prueba and t >= 0.05:
				_decidir_solo()
	queue_redraw()

## El jugador automático de las pruebas: acierta casi siempre, no siempre
func _jugar_solo() -> void:
	var prob: float = {"piel": 0.93, "invocar": 0.9, "invocar2": 0.88}[modo]
	if randf() < prob:
		_acierto()
	else:
		_fallo("¡Fallo!")

func _decidir_solo() -> void:
	Juego.partida["qte_fallidos"] = Juego.partida.get("qte_fallidos", 0) + 1
	# en el INVOCAR se rinde al segundo intento, para probar ese camino
	if puede_rendirse and intentos >= 2:
		_rendirse()
	else:
		_empezar()

func _acierto() -> void:
	n += 1
	_aviso("¡Bien!", actual.get("pos", _vista() * 0.5), Color("#9cff9c"))
	Sonido.tocar("cursor", 1.2)
	estado = "pausa"
	t = 0.0

func _fallo(texto: String) -> void:
	fallos += 1
	pulsando = false
	_aviso(texto, actual.get("pos", _vista() * 0.5), Color("#ff7a7a"))
	Sonido.tocar("dano", 0.7)
	if fallos > fallos_max:
		_perder()
		return
	estado = "pausa"
	t = 0.0

func _ganar() -> void:
	estado = "ganado"
	t = 0.0
	Sonido.tocar("logro")

func _perder() -> void:
	estado = "perdido"
	t = 0.0
	Sonido.tocar("ko", 0.6)
	if Juego.prueba:
		return
	botones = VBoxContainer.new()
	botones.add_theme_constant_override("separation", 8)
	add_child(botones)
	var v := _vista()
	botones.position = Vector2(v.x * 0.5 - 110, v.y * 0.5 + 10)
	botones.custom_minimum_size = Vector2(220, 0)
	var b := Button.new()
	b.text = "Reintentar"
	b.custom_minimum_size = Vector2(220, 42)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(_empezar)
	botones.add_child(b)
	if puede_rendirse:
		var r := Button.new()
		r.text = "Rendirse"
		r.custom_minimum_size = Vector2(220, 38)
		r.add_theme_font_size_override("font_size", 15)
		r.pressed.connect(_rendirse)
		botones.add_child(r)

func _rendirse() -> void:
	set_process(false)
	terminado.emit(false)
	queue_free()

func _aviso(texto: String, pos: Vector2, col: Color) -> void:
	avisos.append([texto, pos, 0.0, col])

# ---------------------------------------------------------
# Toques y deslizamientos
# ---------------------------------------------------------
func _gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT):
		if ev is InputEventMouseMotion and pulsando and estado == "orden" and actual["tipo"] == "desliza":
			_revisar_desliz(ev.position)
		return
	accept_event()
	if estado != "orden":
		return
	var tipo: String = actual["tipo"]
	if ev.pressed:
		pulsando = true
		pos_pulsar = ev.position
		t_pulsar = t
		match tipo:
			"toca":
				if ev.position.distance_to(actual["pos"]) < 44:
					_acierto()
				else:
					_fallo("¡Ahí no!")
			"rafaga":
				actual["cuenta"] += 1
				Sonido.tocar("cursor", 0.6 + actual["cuenta"] * 0.08)
				if actual["cuenta"] >= veces_rafaga:
					_acierto()
			"manten":
				if ev.position.distance_to(actual["pos"]) > 50:
					pulsando = false
					_fallo("¡Ahí no!")
	else:
		var estaba := pulsando
		pulsando = false
		if tipo == "manten" and estaba:
			var ll: float = actual["lleno"]
			if ll >= actual["zona"] and ll <= actual["zona"] + 0.22:
				_acierto()
			else:
				_fallo("¡Muy pronto!" if ll < actual["zona"] else "¡Muy tarde!")
		elif tipo == "desliza" and estaba:
			_revisar_desliz(ev.position, true)

func _revisar_desliz(pos: Vector2, al_soltar := false) -> void:
	var mov := pos - pos_pulsar
	if mov.length() < 40:
		if al_soltar:
			_fallo("¡Desliza!")
		return
	pulsando = false
	if mov.normalized().dot(actual["dir"]) > 0.7:
		_acierto()
	else:
		_fallo("¡Al otro lado!")

# ---------------------------------------------------------
# Dibujo
# ---------------------------------------------------------
func _draw() -> void:
	var v := _vista()
	draw_rect(Rect2(Vector2.ZERO, v), Color(0.03, 0.02, 0.07, 0.94))
	# un brillo suave del color del poder que late
	var pulso := 0.5 + 0.5 * sin(total_t * 2.2)
	for k in 5:
		draw_circle(v * 0.5, 260 - k * 45, Color(color, 0.025 + 0.012 * pulso))
	_texto(Vector2(0, 30), titulo, 22, color.lightened(0.3), v.x)
	# barra de progreso
	var ancho := 260.0
	var x0 := v.x * 0.5 - ancho * 0.5
	draw_rect(Rect2(x0, 42, ancho, 7), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(x0, 42, ancho * float(n) / total, 7), color)
	_texto(Vector2(0, 66), "%d / %d" % [n, total], 13, Color("#d8cfee"), v.x)
	# fallos permitidos
	for k in fallos_max + 1:
		var c := Vector2(v.x * 0.5 - fallos_max * 11 + k * 22, 80)
		var usado := k < fallos
		draw_circle(c, 6, Color("#ff6060") if usado else Color(1, 1, 1, 0.18))
		if usado:
			draw_line(c + Vector2(-4, -4), c + Vector2(4, 4), Color.WHITE, 2)
			draw_line(c + Vector2(4, -4), c + Vector2(-4, 4), Color.WHITE, 2)
	match estado:
		"cuenta":
			var num := 3 - int(t / 0.6)
			_texto(Vector2(0, v.y * 0.5 + 10), str(max(num, 1)) if t < 1.8 else "¡YA!", 46, Color.WHITE, v.x)
			_texto(Vector2(0, v.y * 0.5 + 50), "Cumple cada orden antes de que se cierre el anillo", 14, Color("#d8cfee"), v.x)
		"orden", "pausa":
			if not actual.is_empty() and estado == "orden":
				_dibujar_orden(v)
		"ganado":
			_texto(Vector2(0, v.y * 0.5), "¡LO LOGRASTE!", 40, color.lightened(0.4), v.x)
			for k in 16:
				var a := k * TAU / 16 + total_t
				draw_line(v * 0.5 + Vector2.from_angle(a) * 40, v * 0.5 + Vector2.from_angle(a) * (90 + t * 160), Color(color, 0.6), 2)
		"perdido":
			_texto(Vector2(0, v.y * 0.5 - 40), "Esta vez no…", 30, Color("#ff9a9a"), v.x)
			if not puede_rendirse:
				_texto(Vector2(0, v.y * 0.5 - 14), "Respira y vuelve a intentarlo.", 14, Color("#d8cfee"), v.x)
			else:
				_texto(Vector2(0, v.y * 0.5 - 14), "Puedes intentarlo otra vez o rendirte.", 14, Color("#d8cfee"), v.x)
	for a in avisos:
		_texto(Vector2(a[1].x - 100, a[1].y - 50 - a[2] * 30), a[0], 18, Color(a[3], 1.0 - a[2]), 200)

func _dibujar_orden(v: Vector2) -> void:
	var tipo: String = actual["tipo"]
	var p: Vector2 = actual["pos"]
	var limite := t_orden * (1.6 if tipo == "rafaga" else 1.0) * (1.35 if tipo == "manten" else 1.0)
	var queda: float = clamp(1.0 - t / limite, 0.0, 1.0)
	match tipo:
		"toca":
			draw_circle(p, 30, Color(color, 0.35))
			draw_arc(p, 30, 0, TAU, 40, color.lightened(0.3), 3)
			draw_arc(p, 30 + 40 * queda, 0, TAU, 40, Color(1, 1, 1, 0.8), 2)
			_texto(Vector2(p.x - 60, p.y + 6), "TOCA", 16, Color.WHITE, 120)
		"desliza":
			var d: Vector2 = actual["dir"]
			var a := p - d * 50
			var b := p + d * 50
			draw_line(a, b, color.lightened(0.3), 8)
			var lado := d.orthogonal() * 18
			draw_colored_polygon(PackedVector2Array([b + d * 22, b + lado, b - lado]), color.lightened(0.3))
			draw_arc(p, 80, -PI / 2, -PI / 2 + TAU * queda, 48, Color(1, 1, 1, 0.7), 3)
			_texto(Vector2(p.x - 80, p.y + 100), "DESLIZA", 16, Color.WHITE, 160)
		"manten":
			var zona: float = actual["zona"]
			draw_circle(p, 34, Color(color, 0.25))
			draw_arc(p, 40, -PI / 2 + TAU * zona, -PI / 2 + TAU * min(zona + 0.22, 1.0), 24, Color("#ffd23a"), 7)
			draw_arc(p, 40, -PI / 2, -PI / 2 + TAU * actual["lleno"], 48, Color.WHITE, 4)
			if not pulsando:
				draw_arc(p, 52 + 30 * queda, 0, TAU, 40, Color(1, 1, 1, 0.5), 2)
			_texto(Vector2(p.x - 150, p.y + 76), "MANTÉN y suelta en el dorado", 13, Color.WHITE, 300)
		"rafaga":
			var r := 34 + 4 * sin(total_t * 30)
			draw_circle(p, r, Color(color, 0.4))
			draw_arc(p, r, 0, TAU, 40, color.lightened(0.3), 3)
			draw_arc(p, 60, -PI / 2, -PI / 2 + TAU * queda, 48, Color(1, 1, 1, 0.7), 3)
			_texto(Vector2(p.x - 80, p.y + 7), "%d / %d" % [actual["cuenta"], veces_rafaga], 20, Color.WHITE, 160)
			_texto(Vector2(p.x - 100, p.y + 82), "¡TOCA RÁPIDO!", 16, Color.WHITE, 200)

func _texto(pos: Vector2, s: String, tam: int, col: Color, ancho: float) -> void:
	draw_string(fuente, pos, s, HORIZONTAL_ALIGNMENT_CENTER, ancho, tam, col)
