extends Control
## Entrenamiento con "quick time events": van saliendo órdenes y hay que
## cumplirlas antes de que se acabe el tiempo. Cada acierto hace que tu
## personaje actúe en la escena (golpea, esquiva, carga su magia...).
##   toca     -> tocar el círculo                     (el héroe golpea)
##   desliza  -> deslizar el dedo según la flecha     (el héroe esquiva hacia ese lado)
##   manten   -> mantener y soltar en la zona dorada  (el héroe carga y lanza su magia)
##   rafaga   -> tocar muchas veces seguidas          (el héroe da una ráfaga de golpes)
## Al terminar emite terminado(true) si lo lograste o terminado(false) si te rendiste.

signal terminado(exito: bool)

const ORDENES_TIPOS := ["toca", "desliza", "manten", "rafaga"]
const ESCALA := 3.0
const ORO := Color("#ffd23a")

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
var avisos := []            # textos que suben: [texto, pos, tiempo, color]
var intentos := 0
var botones: Control = null
var fuente: Font
var demo := false           # solo para capturas: enseña los cuatro tipos de orden seguidos

# --- la escena: el héroe actúa con cada acierto ---
var accion := {"pose": "quieto", "t": 0.0, "dur": 0.0, "dx": 0.0}
var compa := {"pose": "quieto", "t": 0.0, "dur": 0.0}
var particulas := []        # [pos, vel, vida, color, tamaño]
var temblor := 0.0
var destello := 0.0
var carga := 0.0            # brillo de la magia mientras mantienes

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
	carga = 0.0
	_actuar("quieto", 0.0)
	if botones != null:
		botones.queue_free()
		botones = null

func _vista() -> Vector2:
	return get_viewport_rect().size

func _suelo() -> float:
	return _vista().y * 0.9

func _pos_heroe() -> Vector2:
	return Vector2(_vista().x * 0.3 + accion["dx"] * _anim_dx(), _suelo())

func _anim_dx() -> float:
	if accion["dur"] <= 0:
		return 0.0
	var k: float = clamp(accion["t"] / accion["dur"], 0.0, 1.0)
	return sin(k * PI)

## Zona donde salen las órdenes: la parte de arriba a la derecha, sin tapar al héroe
func _zona_ordenes() -> Rect2:
	var v := _vista()
	return Rect2(v.x * 0.3, 158, v.x * 0.4, 22)

func _nueva_orden() -> void:
	var z := _zona_ordenes()
	var tipo: String = ORDENES_TIPOS[randi() % ORDENES_TIPOS.size()]
	# la primera orden siempre es un toque, para empezar con calma
	if n == 0:
		tipo = "toca"
	if demo:
		tipo = ORDENES_TIPOS[(int(total_t / 2.2)) % ORDENES_TIPOS.size()]
	var centro := z.get_center()
	actual = {"tipo": tipo, "pos": Vector2(randf_range(z.position.x, z.end.x), randf_range(z.position.y, z.end.y)), "cuenta": 0, "lleno": 0.0}
	match tipo:
		"desliza":
			actual["dir"] = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN][randi() % 4]
			actual["pos"] = centro
		"manten":
			actual["zona"] = randf_range(0.55, 0.72)
			actual["pos"] = centro + Vector2(-24, 0)
		"rafaga":
			actual["pos"] = centro
	t = 0.0
	estado = "orden"
	# el mentor (o la vara) lanza el reto
	_compa("magia", 0.4)

func _limite() -> float:
	var tipo: String = actual.get("tipo", "toca")
	return t_orden * (1.6 if tipo == "rafaga" else 1.0) * (1.5 if tipo == "manten" else 1.0)

func _process(delta: float) -> void:
	total_t += delta
	t += delta
	accion["t"] += delta
	compa["t"] += delta
	temblor = max(0.0, temblor - delta)
	destello = max(0.0, destello - delta * 2.5)
	for a in avisos:
		a[2] += delta
	avisos = avisos.filter(func(a): return a[2] < 0.9)
	for p in particulas:
		p[0] += p[1] * delta
		p[1].y += 120 * delta
		p[2] -= delta
	particulas = particulas.filter(func(p): return p[2] > 0)
	if accion["dur"] > 0 and accion["t"] >= accion["dur"]:
		_actuar("quieto", 0.0)
	if compa["dur"] > 0 and compa["t"] >= compa["dur"]:
		compa = {"pose": "quieto", "t": 0.0, "dur": 0.0}
	match estado:
		"cuenta":
			if t >= (1.8 if not Juego.prueba else 0.1):
				_nueva_orden()
		"orden":
			if actual["tipo"] == "manten" and pulsando:
				# mientras mantienes no corre el tiempo: solo se llena la barra
				actual["lleno"] += delta / 1.3
				carga = actual["lleno"]
				if randf() < 0.5:
					_particula(_pos_heroe() + Vector2(randf_range(-30, 30), -randf_range(10, 80)), Vector2(0, -60), color, 0.5)
				if actual["lleno"] > 1.0:
					_fallo("¡Muy tarde!")
			elif t >= _limite():
				if demo:
					_nueva_orden()
				else:
					_fallo("¡Tiempo!")
			elif Juego.prueba and t >= 0.25:
				_jugar_solo()
		"pausa":
			if t >= (0.45 if not Juego.prueba else 0.02):
				if n >= total:
					_ganar()
				else:
					_nueva_orden()
		"ganado":
			if randf() < 0.6:
				_particula(_pos_heroe() + Vector2(randf_range(-40, 40), -randf_range(0, 100)), Vector2(randf_range(-30, 30), -90), color.lightened(0.3), 0.8)
			if t >= (2.2 if not Juego.prueba else 0.05):
				set_process(false)
				terminado.emit(true)
				queue_free()
		"perdido":
			if Juego.prueba and t >= 0.05:
				_decidir_solo()
	queue_redraw()

# ---------------------------------------------------------
# Lo que hace el héroe en la escena
# ---------------------------------------------------------
func _actuar(pose: String, dur: float, dx: float = 0.0) -> void:
	accion = {"pose": pose, "t": 0.0, "dur": dur, "dx": dx}

func _compa(pose: String, dur: float) -> void:
	compa = {"pose": pose, "t": 0.0, "dur": dur}

func _particula(pos: Vector2, vel: Vector2, col: Color, vida: float, tam: float = 3.0) -> void:
	if particulas.size() < 160:
		particulas.append([pos, vel, vida, col, tam])

func _estallido(pos: Vector2, col: Color, cant: int = 14, fuerza: float = 160.0) -> void:
	for k in cant:
		var a := randf() * TAU
		_particula(pos, Vector2.from_angle(a) * randf_range(fuerza * 0.4, fuerza), col.lightened(randf() * 0.4), randf_range(0.3, 0.6), randf_range(2, 4))

## Con cada acierto el héroe hace algo distinto según la orden
func _animar_acierto(tipo: String) -> void:
	var mano := _pos_heroe() + Vector2(40, -55)
	match tipo:
		"toca":
			_actuar(["golpe1", "golpe2", "golpe3"][n % 3], 0.35, 24.0)
			_estallido(mano + Vector2(20, 0), color, 12)
			temblor = 0.12
		"desliza":
			var d: Vector2 = actual["dir"]
			_actuar("rueda" if d.y == 0 else "salto", 0.45, d.x * 60.0 if d.x != 0 else 0.0)
			for k in 8:
				_particula(_pos_heroe() + Vector2(-d.x * k * 8, -40 + randf_range(-20, 20)), Vector2(-d.x * 120, 0), Color(1, 1, 1, 0.7), 0.3, 2)
		"manten":
			_actuar("magia", 0.6, 10.0)
			_estallido(mano + Vector2(30, 0), color, 26, 240.0)
			destello = 0.6
			temblor = 0.25
			carga = 0.0
		"rafaga":
			_actuar("patada", 0.4, 30.0)
			_estallido(mano + Vector2(24, 10), color, 20, 200.0)
			temblor = 0.2
	# el mentor asiente (o la deidad brilla)
	_compa("victoria", 0.5)

func _animar_fallo() -> void:
	_actuar("dolor", 0.5, -26.0)
	temblor = 0.3
	_estallido(_pos_heroe() + Vector2(0, -50), Color("#ff6060"), 10, 120.0)
	carga = 0.0

# ---------------------------------------------------------
# Aciertos, fallos y el jugador automático
# ---------------------------------------------------------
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
	_animar_acierto(actual.get("tipo", "toca"))
	_aviso("¡Bien!", _pos_heroe() + Vector2(0, -60), Color("#9cff9c"))
	Sonido.tocar("golpe" if actual.get("tipo", "") != "manten" else "magia", 1.0 + n * 0.03)
	estado = "pausa"
	t = 0.0

func _fallo(texto: String) -> void:
	fallos += 1
	pulsando = false
	_animar_fallo()
	_aviso(texto, _pos_heroe() + Vector2(0, -60), Color("#ff7a7a"))
	Sonido.tocar("dano", 0.7)
	if fallos > fallos_max:
		_perder()
		return
	estado = "pausa"
	t = 0.0

func _ganar() -> void:
	estado = "ganado"
	t = 0.0
	destello = 1.0
	temblor = 0.4
	_actuar("victoria", 2.2)
	_estallido(_pos_heroe() + Vector2(0, -50), color, 40, 280.0)
	Sonido.tocar("poder")
	Sonido.tocar("logro")

func _perder() -> void:
	estado = "perdido"
	t = 0.0
	_actuar("suelo", 99.0)
	Sonido.tocar("ko", 0.6)
	if Juego.prueba:
		return
	botones = VBoxContainer.new()
	botones.add_theme_constant_override("separation", 8)
	add_child(botones)
	var v := _vista()
	botones.position = Vector2(v.x * 0.5 - 110, v.y * 0.5 - 10)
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
		match tipo:
			"toca":
				if ev.position.distance_to(actual["pos"]) < 44:
					_acierto()
				else:
					_fallo("¡Ahí no!")
			"rafaga":
				actual["cuenta"] += 1
				# cada toque, un golpe rápido
				_actuar("golpe1" if actual["cuenta"] % 2 == 0 else "golpe2", 0.15, 12.0)
				_estallido(_pos_heroe() + Vector2(50, -55), color, 4, 90.0)
				Sonido.tocar("golpe", 0.8 + actual["cuenta"] * 0.06)
				if actual["cuenta"] >= veces_rafaga:
					_acierto()
			"manten":
				if ev.position.distance_to(actual["pos"]) > 56:
					pulsando = false
					_fallo("¡Ahí no!")
				else:
					_actuar("magia", 99.0)
	else:
		var estaba := pulsando
		pulsando = false
		if tipo == "manten" and estaba:
			var ll: float = actual["lleno"]
			if ll >= actual["zona"] and ll <= actual["zona"] + 0.25:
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
	var sacudida := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * temblor * 14.0
	draw_set_transform(sacudida)
	_dibujar_fondo(v)
	_dibujar_escena(v)
	draw_set_transform(Vector2.ZERO)
	if destello > 0:
		draw_rect(Rect2(Vector2.ZERO, v), Color(color.lightened(0.6), destello * 0.5))
	_dibujar_interfaz(v)

func _dibujar_fondo(v: Vector2) -> void:
	var suelo := _suelo()
	var cielo_arriba: Color
	var cielo_abajo: Color
	var piso: Color
	if modo == "piel":
		# el patio de la academia al amanecer
		cielo_arriba = Color("#2a2850")
		cielo_abajo = Color("#e89a6a")
		piso = Color("#6a6070")
	else:
		# tu cuarto de noche, iluminado por la vara (o las ruinas en la segunda oportunidad)
		cielo_arriba = Color("#0a0818")
		cielo_abajo = Color(color.darkened(0.7))
		piso = Color("#2a2234") if modo == "invocar" else Color("#3a3040")
	var bandas := 12
	for k in bandas:
		var y0 := (suelo - 60) * k / bandas
		draw_rect(Rect2(-20, y0 - 20, v.x + 40, (suelo - 60) / bandas + 21), cielo_arriba.lerp(cielo_abajo, float(k) / bandas))
	if modo == "piel":
		# muros y torres del patio
		draw_rect(Rect2(-20, suelo - 110, v.x + 40, 50), Color("#4a4258"))
		for k in 12:
			draw_rect(Rect2(k * 60 - 10, suelo - 124, 30, 14), Color("#4a4258"))
		draw_rect(Rect2(v.x * 0.8, suelo - 220, 46, 160), Color("#3c3550"))
		draw_rect(Rect2(v.x * 0.8 + 16, suelo - 190, 12, 18), Color("#ffd27a"))
	else:
		for k in 30:
			var px := fmod(k * 97.0, v.x)
			var py := fmod(k * 53.0, suelo - 80)
			draw_circle(Vector2(px, py), 1.0 + (k % 3) * 0.5, Color(1, 1, 1, 0.3 + 0.3 * sin(total_t * 2 + k)))
	draw_rect(Rect2(-20, suelo - 60, v.x + 40, v.y - suelo + 80), piso)
	for k in 10:
		draw_line(Vector2(-20, suelo - 60 + k * 9), Vector2(v.x + 20, suelo - 60 + k * 9), piso.darkened(0.15), 1)

func _dibujar_escena(v: Vector2) -> void:
	var h: Dictionary = Juego.heroe
	var esc: Dictionary = Mundo.ESCUELAS.get(h.get("escuela", "E"), Mundo.ESCUELAS["E"])
	var ph := _pos_heroe()
	var progreso := float(n) / total
	# lo de la derecha: el mentor en la Segunda Piel; la deidad de la vara en el INVOCAR
	if modo == "piel" and h.has("mentor"):
		var m: Dictionary = h["mentor"]
		var em: Dictionary = Mundo.ESCUELAS.get(m.get("escuela", "E"), Mundo.ESCUELAS["E"])
		var tm := Arte.personaje(m, em["color"], em["claro"], compa["pose"], int(total_t * 3), {"varita": em["claro"]})
		_sprite(tm, Vector2(v.x * 0.72, _suelo()), -1)
	elif modo != "piel":
		var td := Arte.deidad(color)
		var alfa := 0.15 + 0.55 * progreso + (0.3 if estado == "ganado" else 0.0)
		var tam := td.get_size() * (2.0 + progreso)
		draw_texture_rect(td, Rect2(Vector2(v.x * 0.72 - tam.x * 0.5, _suelo() - tam.y - 10 + sin(total_t * 1.5) * 6), tam), false, Color(1, 1, 1, alfa))
	# el aura del héroe crece con cada acierto
	var aura := 20.0 + 50.0 * progreso + 40.0 * carga
	for k in 4:
		draw_circle(ph + Vector2(0, -45), aura * (1.0 - k * 0.2), Color(color, 0.06 + 0.04 * progreso))
	var ex := {"varita": Color(Mundo.magia(h["magia"])[3])}
	if int(h.get("vara", -1)) >= 0 and int(h.get("lineas", 1)) == 3:
		ex = {"vara": Color(Mundo.VARAS[h["vara"]][6])}
	var th := Arte.personaje(h, esc["color"], esc["claro"], accion["pose"], int(total_t * (8 if accion["pose"] == "rueda" else 3)), ex)
	if estado == "ganado":
		# la Segunda Piel o el poder de la vara cubre al héroe
		_sprite(th, ph, 1, Color(color.lightened(0.5), 1.0))
	else:
		_sprite(th, ph, 1)
	for p in particulas:
		draw_rect(Rect2(p[0] - Vector2.ONE * p[4] * 0.5, Vector2.ONE * p[4]), Color(p[3], clamp(p[2] * 2.0, 0.0, 1.0)))

func _sprite(tex: Texture2D, pies: Vector2, dir: int, mod := Color.WHITE) -> void:
	var tam := tex.get_size() * ESCALA
	var r := Rect2(pies.x - tam.x * 0.5, pies.y - tam.y, tam.x, tam.y)
	_sombra(pies, tam.x * 0.35)
	if dir < 0:
		draw_set_transform(Vector2(pies.x * 2.0, 0), 0, Vector2(-1, 1))
		draw_texture_rect(tex, r, false, mod)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(tex, r, false, mod)

func _sombra(pies: Vector2, ancho: float) -> void:
	var pts := PackedVector2Array()
	for k in 16:
		var a := k * TAU / 16
		pts.append(pies + Vector2(cos(a) * ancho, sin(a) * ancho * 0.25))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.35))

func _dibujar_interfaz(v: Vector2) -> void:
	draw_rect(Rect2(0, 0, v.x, 96), Color(0, 0, 0, 0.45))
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
			_texto(Vector2(0, v.y * 0.45), str(max(num, 1)) if t < 1.8 else "¡YA!", 46, Color.WHITE, v.x, true)
			_texto(Vector2(0, v.y * 0.45 + 36), "Cumple cada orden antes de que se acabe su tiempo", 14, Color("#f4eedd"), v.x, true)
		"orden":
			if not actual.is_empty():
				_texto(Vector2(0, 112), AYUDA[actual["tipo"]], 14, Color("#f4eedd"), v.x, true)
				_dibujar_orden()
		"ganado":
			_texto(Vector2(0, v.y * 0.42), "¡LO LOGRASTE!", 40, color.lightened(0.4), v.x, true)
		"perdido":
			draw_rect(Rect2(Vector2.ZERO, v), Color(0, 0, 0, 0.45))
			_texto(Vector2(0, v.y * 0.5 - 58), "Esta vez no…", 30, Color("#ff9a9a"), v.x, true)
			_texto(Vector2(0, v.y * 0.5 - 32), "Respira y vuelve a intentarlo." if not puede_rendirse else "Puedes intentarlo otra vez o rendirte.", 14, Color("#f4eedd"), v.x, true)
	for a in avisos:
		_texto(Vector2(a[1].x - 100, a[1].y - 50 - a[2] * 30), a[0], 18, Color(a[3], 1.0 - a[2]), 200, true)

const AYUDA := {"toca": "Toca el círculo", "desliza": "Desliza el dedo hacia la flecha", "manten": "Mantén el dedo y suelta cuando la barra llegue al dorado", "rafaga": "¡Toca muchas veces seguidas!"}

## Una barrita de tiempo debajo de cada orden (se vacía de derecha a izquierda)
func _barra_tiempo(centro: Vector2, ancho: float) -> void:
	var queda: float = clamp(1.0 - t / _limite(), 0.0, 1.0)
	draw_rect(Rect2(centro.x - ancho * 0.5, centro.y, ancho, 5), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(centro.x - ancho * 0.5, centro.y, ancho * queda, 5), Color.WHITE.lerp(Color("#ff6060"), 1.0 - queda))

func _dibujar_orden() -> void:
	var tipo: String = actual["tipo"]
	var p: Vector2 = actual["pos"]
	match tipo:
		"toca":
			var pulso := 1.0 + 0.08 * sin(total_t * 14)
			draw_circle(p, 28 * pulso, Color(color, 0.6))
			draw_arc(p, 28 * pulso, 0, TAU, 40, Color.WHITE, 3)
			_texto(Vector2(p.x - 60, p.y + 6), "TOCA", 16, Color.WHITE, 120, true)
			_barra_tiempo(p + Vector2(0, 38), 70)
		"desliza":
			var d: Vector2 = actual["dir"]
			var a := p - d * 26
			var b := p + d * 26
			draw_line(a, b, Color.BLACK, 12)
			draw_line(a, b, color.lightened(0.3), 8)
			var lado := d.orthogonal() * 18
			draw_colored_polygon(PackedVector2Array([b + d * 22, b + lado, b - lado]), color.lightened(0.3))
			_barra_tiempo(p + Vector2(0, 46), 90)
		"manten":
			# un botón y, al lado, una barra que se llena hacia arriba con la zona dorada marcada
			var zona: float = actual["zona"]
			var ll: float = actual["lleno"]
			var en_zona: bool = pulsando and ll >= zona and ll <= zona + 0.25
			draw_circle(p, 30, Color(color, 0.75 if pulsando else 0.5))
			draw_arc(p, 30, 0, TAU, 40, Color.WHITE, 3)
			var bx := p.x + 56
			var alto := 80.0
			var by := p.y + alto * 0.5
			draw_rect(Rect2(bx, by - alto, 22, alto), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(bx, by - alto * min(zona + 0.25, 1.0), 22, alto * 0.25), ORO)
			draw_rect(Rect2(bx + 3, by - alto * min(ll, 1.0), 16, alto * min(ll, 1.0)), Color.WHITE)
			draw_rect(Rect2(bx, by - alto, 22, alto), Color.WHITE, false, 2)
			if not pulsando:
				_texto(Vector2(p.x - 60, p.y + 6), "MANTÉN", 15, Color.WHITE, 120, true)
				_barra_tiempo(p + Vector2(0, 42), 70)
			elif en_zona:
				_texto(Vector2(p.x - 60, p.y + 6), "¡SUELTA!", 16, ORO if int(total_t * 10) % 2 == 0 else Color.WHITE, 120, true)
			else:
				_texto(Vector2(p.x - 60, p.y + 6), "…", 18, Color.WHITE, 120, true)
		"rafaga":
			var r := 30 + 4 * sin(total_t * 30)
			draw_circle(p, r, Color(color, 0.55))
			draw_arc(p, r, 0, TAU, 40, Color.WHITE, 3)
			_texto(Vector2(p.x - 80, p.y + 7), "%d / %d" % [actual["cuenta"], veces_rafaga], 20, Color.WHITE, 160, true)
			_barra_tiempo(p + Vector2(0, 42), 70)

func _texto(pos: Vector2, s: String, tam: int, col: Color, ancho: float, borde := false) -> void:
	if borde:
		draw_string_outline(fuente, pos, s, HORIZONTAL_ALIGNMENT_CENTER, ancho, tam, 5, Color(0, 0, 0, col.a * 0.85))
	draw_string(fuente, pos, s, HORIZONTAL_ALIGNMENT_CENTER, ancho, tam, col)
