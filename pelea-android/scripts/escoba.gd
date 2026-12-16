extends "res://scripts/partida_cine.gd"
## 0.8.0 · El vuelo en escoba que se juega.
## Vuelas de izquierda a derecha hacia el castillo del cielo.
## Toca a la altura a la que quieres ir (o usa las flechas / W y S) para subir y bajar.
## Esquiva pájaros, rocas y los rayos del castillo, y recoge estrellas.
## No se puede perder: si algo te golpea, se te caen estrellas.

const DURA := 45.0            # segundos que dura el vuelo al castillo (los otros viajes duran 30)
const META_ESTRELLAS := 30    # con estas estrellas, el viento te bendice (20 en los viajes cortos)
const VEL_SUBIR := 260.0      # lo rápido que sube y baja tu escoba

var destino := "castillo"     # a dónde vas (para el texto del final)
var y_heroe := 0.0
var y_objetivo := 0.0
var estrellas := 0
var golpes := 0
var invulnerable := 0.0
var objetos: Array = []       # cada uno: {"tipo", "pos", "vel", "t", "vivo"}
var particulas: Array = []    # chispas de estrellas recogidas o perdidas
var t_aparecer := 0.0
var t_estrella := 0.0
var t_rayo := 6.0
var terminado := false
var t_fin := 0.0
var arrastrando := false
var piloto := false        # vuela solo (para las capturas)
var rng := RandomNumberGenerator.new()
var aviso: Label
var contador: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	h = Juego.heroe
	var e: Dictionary = Mundo.ESCUELAS[h["escuela"]]
	ropa = e["color"]
	adorno = e["claro"]
	planos = [["juego", dura(), ""]]
	rng.seed = 7 if Juego.prueba else int(Time.get_ticks_msec())
	y_heroe = size.y * 0.45
	y_objetivo = y_heroe
	# el texto de ayuda del principio
	aviso = Label.new()
	aviso.text = "Toca la pantalla a la altura donde quieres volar.\nEsquiva pájaros y rocas. ¡Recoge estrellas!"
	aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	aviso.offset_left = -260; aviso.offset_right = 260; aviso.offset_top = -86; aviso.offset_bottom = -30
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 15)
	aviso.add_theme_color_override("font_color", Color("#fff6d8"))
	aviso.add_theme_constant_override("outline_size", 6)
	aviso.add_theme_color_override("font_outline_color", Color("#0a0612"))
	aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(aviso)
	# las estrellas que llevas
	contador = Label.new()
	contador.position = Vector2(12, 18)
	contador.add_theme_font_size_override("font_size", 16)
	contador.add_theme_color_override("font_color", ORO_LUZ)
	contador.add_theme_constant_override("outline_size", 5)
	contador.add_theme_color_override("font_outline_color", Color("#0a0612"))
	contador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(contador)
	# el botón de saltar solo en la versión de pruebas
	if Juego.herramientas_prueba():
		var saltar := Button.new()
		saltar.text = "Saltar"
		saltar.anchor_left = 1; saltar.anchor_right = 1
		saltar.offset_left = -96; saltar.offset_right = -10; saltar.offset_top = 8; saltar.offset_bottom = 38
		saltar.add_theme_font_size_override("font_size", 13)
		saltar.pressed.connect(_terminar_vuelo)
		add_child(saltar)
	Sonido.musica("vuelo")
	Sonido.tocar("viento", 1.0)

## Cuánto del viaje llevas, de 0 a 1
func avance() -> float:
	return clamp(t / dura(), 0.0, 1.0)

## 0.8.1 · El viaje al castillo es el más largo; a las ruinas y a la frontera se llega antes
func dura() -> float:
	return DURA if destino == "castillo" else 30.0

func meta() -> int:
	return META_ESTRELLAS if destino == "castillo" else 20

## Los colores del cielo: [arriba al salir, abajo al salir, arriba al llegar, abajo al llegar]
func cielo_llegada() -> Array:
	match destino:
		"frontera": return [Color("#1a2238"), Color("#7a8aa8")]
		"ruinas":
			# v0.8.2 · en Aurenmark llegas con el cielo dorado de la tarde
			if Juego.heroe.get("villano", {}).get("reino", "") == "Aurenmark":
				return [Color("#2a5ab8"), Color("#f6c27a")]
			# 0.8.3 · en Valderach, el cielo frío y limpio de las montañas
			if Juego.heroe.get("villano", {}).get("reino", "") == "Valderach":
				return [Color("#2a5aa0"), Color("#d8ecff")]
			# 0.8.4 · en Isla Brumosa, el cielo gris de la niebla
			if Juego.heroe.get("villano", {}).get("reino", "") == "Isla Brumosa":
				return [Color("#5a6a78"), Color("#d0dcd8")]
			# 0.8.6 · en Cenizal, el cielo naranja y humeante del volcán
			if Juego.heroe.get("villano", {}).get("reino", "") == "Cenizal":
				return [Color("#3a2030"), Color("#f0905a")]
			# 0.8.7 · en Mareluz, el cielo azul tropical que se vuelve dorado
			if Juego.heroe.get("villano", {}).get("reino", "") == "Mareluz":
				return [Color("#1a6ac0"), Color("#ffd8a0")]
			return [Color("#1a0812"), Color("#8a3a30")]
	return [Color("#0e0824"), Color("#6a3a8a")]

func _process(delta: float) -> void:
	total += delta
	sacudida = max(0.0, sacudida - delta)
	if terminado:
		t_fin += delta
		y_objetivo = size.y * 0.42
		_mover_heroe(delta)
		_mover_cosas(delta * 0.5)
		if t_fin > 2.6:
			_cerrar()
		queue_redraw()
		return
	t += delta
	invulnerable = max(0.0, invulnerable - delta)
	aviso.modulate.a = clamp(5.0 - t, 0.0, 1.0)
	_controles(delta)
	_mover_heroe(delta)
	_aparecer(delta)
	_mover_cosas(delta)
	_choques()
	contador.text = "★ %d" % estrellas
	if t >= dura():
		_terminar_vuelo()
	queue_redraw()

## Teclado, y el piloto automático de la prueba
func _controles(delta: float) -> void:
	if Juego.prueba or piloto:
		_piloto(delta)
		return
	var dir := 0.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		dir -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		dir += 1.0
	if dir != 0.0:
		y_objetivo = clamp(y_heroe + dir * VEL_SUBIR * 0.4, _arriba(), _abajo())

## La prueba automática: va hacia la estrella más cercana y se aparta de lo peligroso
func _piloto(_delta: float) -> void:
	var meta := y_heroe
	var mejor := 99999.0
	for o in objetos:
		if o["tipo"] == "estrella" and o["pos"].x > _x_heroe() and o["pos"].x - _x_heroe() < mejor:
			mejor = o["pos"].x - _x_heroe()
			meta = o["pos"].y
	for o in objetos:
		var peligro: bool = o["tipo"] in ["pajaro", "roca", "rayo"]
		if peligro and o["pos"].x > _x_heroe() - 30 and o["pos"].x - _x_heroe() < 170 and abs(o["pos"].y - meta) < 46:
			meta = o["pos"].y + (60.0 if o["pos"].y < size.y * 0.5 else -60.0)
	y_objetivo = clamp(meta, _arriba(), _abajo())

func _arriba() -> float:
	return 40.0

func _abajo() -> float:
	return size.y - 50.0

func _x_heroe() -> float:
	return size.x * 0.28

func _mover_heroe(delta: float) -> void:
	y_heroe = move_toward(y_heroe, y_objetivo, VEL_SUBIR * delta)

## Hace salir pájaros, rocas, estrellas y (al final) los rayos del castillo
func _aparecer(delta: float) -> void:
	var u := avance()
	t_aparecer -= delta
	t_estrella -= delta
	t_rayo -= delta
	if t < 2.5:
		return
	if t_aparecer <= 0.0 and u < 0.95:
		# cada vez salen más seguido
		t_aparecer = lerp(1.5, 0.75, u) * rng.randf_range(0.8, 1.2)
		var tipo := "pajaro" if u < 0.55 or rng.randf() < 0.4 or destino != "castillo" else "roca"
		var y := rng.randf_range(_arriba(), _abajo())
		var vel := Vector2(-rng.randf_range(190, 260) - u * 80.0, 0)
		objetos.append({"tipo": tipo, "pos": Vector2(size.x + 30, y), "vel": vel, "t": 0.0, "vivo": true, "base": y, "fase": rng.randf() * TAU})
	if t_estrella <= 0.0 and u < 0.97:
		t_estrella = rng.randf_range(0.55, 0.9)
		var y2 := rng.randf_range(_arriba() + 10, _abajo() - 10)
		# a veces salen en fila, como un caminito de luz
		var fila := 3 if rng.randf() < 0.3 else 1
		for k in fila:
			objetos.append({"tipo": "estrella", "pos": Vector2(size.x + 30 + k * 34, y2), "vel": Vector2(-200, 0), "t": 0.0, "vivo": true, "base": y2, "fase": k * 0.6})
	# en la última parte, el castillo se defiende con rayos morados
	if destino == "castillo" and u > 0.62 and u < 0.95 and t_rayo <= 0.0:
		t_rayo = rng.randf_range(2.6, 3.8)
		var yr := rng.randf_range(_arriba() + 20, _abajo() - 20)
		objetos.append({"tipo": "rayo", "pos": Vector2(size.x * 0.5, yr), "vel": Vector2.ZERO, "t": -1.0, "vivo": true, "base": yr, "fase": 0.0})
		Sonido.tocar("alarma", 1.6)

func _mover_cosas(delta: float) -> void:
	for o in objetos:
		o["t"] += delta
		o["pos"] += o["vel"] * delta
		match o["tipo"]:
			"pajaro":
				o["pos"].y = o["base"] + sin(o["t"] * 3.0 + o["fase"]) * 22.0
			"estrella":
				o["pos"].y = o["base"] + sin(o["t"] * 4.0 + o["fase"]) * 5.0
			"rayo":
				if o["t"] > 0.6:
					o["vivo"] = false
		if o["pos"].x < -60:
			o["vivo"] = false
	objetos = objetos.filter(func(o): return o["vivo"])
	for p in particulas:
		p["t"] += delta
		p["pos"] += p["vel"] * delta
		p["vel"].y += 260.0 * delta
	particulas = particulas.filter(func(p): return p["t"] < 0.9)

func _choques() -> void:
	var yo := Vector2(_x_heroe(), y_heroe)
	for o in objetos:
		match o["tipo"]:
			"estrella":
				if o["pos"].distance_to(yo) < 26:
					o["vivo"] = false
					estrellas += 1
					Sonido.tocar("moneda", 1.0 + min(estrellas, 30) * 0.01)
					_chispas(o["pos"], ORO_LUZ, 6)
			"pajaro", "roca":
				if invulnerable <= 0.0 and o["pos"].distance_to(yo) < (26 if o["tipo"] == "pajaro" else 28):
					_golpe(o)
			"rayo":
				# el rayo solo hace daño cuando ya disparó (sus primeros 0.8 s son el aviso)
				if o["t"] >= 0.0 and invulnerable <= 0.0 and abs(o["pos"].y - yo.y) < 16:
					_golpe(o)

## Te golpean: se te caen estrellas, la escoba se sacude y un momento no te pasa nada
func _golpe(o: Dictionary) -> void:
	if o["tipo"] != "rayo":
		o["vivo"] = false
	golpes += 1
	invulnerable = 1.4
	sacudida = 0.35
	Sonido.tocar("golpe_fuerte" if o["tipo"] != "pajaro" else "golpe", 1.0)
	var caen: int = min(estrellas, 3)
	estrellas -= caen
	for k in caen:
		particulas.append({"pos": Vector2(_x_heroe(), y_heroe), "vel": Vector2(rng.randf_range(-120, 40), rng.randf_range(-160, -60)), "t": 0.0, "col": ORO_LUZ, "estrella": true})
	_chispas(Vector2(_x_heroe(), y_heroe), Color.WHITE, 5)

func _chispas(c: Vector2, col: Color, cant: int) -> void:
	for k in cant:
		particulas.append({"pos": c, "vel": Vector2(rng.randf_range(-90, 90), rng.randf_range(-120, 20)), "t": 0.0, "col": col, "estrella": false})

func _terminar_vuelo() -> void:
	if terminado:
		return
	terminado = true
	t_fin = 0.0
	aviso.text = {"castillo": "¡Llegaste al castillo del cielo!", "frontera": "¡Llegaste al Gran Muro!", "ruinas": Historia.f("¡Llegaste al muro de {REINO}! Ahora, a pie y de incógnito.")}.get(destino, "¡Llegaste!")
	aviso.modulate.a = 1.0
	if estrellas >= meta():
		aviso.text += "\n%d estrellas: el viento te llena de fuerza." % estrellas
		Juego.partida["viento"] = true
		Juego.logro("viento")
	else:
		aviso.text += "\n%d estrellas." % estrellas
	if golpes == 0:
		Juego.logro("intacto")
	Juego.partida["vuelo_estrellas"] = estrellas
	Juego.partida["vuelos"] = int(Juego.partida.get("vuelos", 0)) + 1
	var dests: Array = Juego.partida.get("vuelos_dest", [])
	dests.append(destino)
	Juego.partida["vuelos_dest"] = dests
	# 0.8.1 · sin cortes: en la pelea que viene llegas volando y te bajas de la escoba
	# (en el castillo ya aterrizaste en la cinemática, y Garran te espera en la terraza)
	# 0.8.5 · a las ruinas no: aterrizáis antes del muro y entráis caminando, de incógnito
	if destino == "frontera":
		Juego.partida["entrada"] = "escoba"
	Sonido.tocar("logro", 1.0)

func _cerrar() -> void:
	if is_queued_for_deletion():
		return
	set_process(false)
	termino.emit()
	queue_free()

func _gui_input(ev: InputEvent) -> void:
	# tocar o arrastrar: la escoba va a la altura de tu dedo
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		arrastrando = ev.pressed
		if ev.pressed:
			y_objetivo = clamp(ev.position.y, _arriba(), _abajo())
		accept_event()
	elif ev is InputEventMouseMotion and arrastrando:
		y_objetivo = clamp(ev.position.y, _arriba(), _abajo())
		accept_event()
	elif ev is InputEventScreenDrag or ev is InputEventScreenTouch:
		y_objetivo = clamp(ev.position.y, _arriba(), _abajo())
		accept_event()

# ---------------------------------------------------------
# Dibujo
# ---------------------------------------------------------
func _draw() -> void:
	var w := size.x
	var hh := size.y
	var u := avance()
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.35) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	# el cielo cambia: atardecer, cielo alto y la noche morada del castillo
	var fin_c: Array = cielo_llegada()
	var arriba: Color = Color("#f08060").lerp(Color("#2a4a9a"), clamp(u * 2.2, 0.0, 1.0)).lerp(fin_c[0], clamp((u - 0.55) * 2.4, 0.0, 1.0))
	var abajo: Color = Color("#ffe0a0").lerp(Color("#c0d8ff"), clamp(u * 2.2, 0.0, 1.0)).lerp(fin_c[1], clamp((u - 0.55) * 2.4, 0.0, 1.0))
	for k in 24:
		draw_rect(Rect2(-10, hh * k / 24.0 - 1, w + 20, hh / 24.0 + 2), arriba.lerp(abajo, k / 23.0))
	if u > 0.5:
		_estrellas(w, hh * 0.5, 30, 3)
	# el suelo se ve al principio y luego se pierde bajo las nubes
	if u < 0.35:
		var bajo: float = hh * 0.86 + u * 260.0
		for k in 8:
			var x := fposmod(k * 130 - total * 60.0, w + 160) - 80
			draw_colored_polygon(PackedVector2Array([Vector2(x - 90, bajo + 40), Vector2(x, bajo - 30 - (k % 3) * 14), Vector2(x + 90, bajo + 40)]), Color("#4a5a3a").darkened(0.2 * (k % 2)))
		draw_rect(Rect2(-10, bajo + 20, w + 20, hh), Color("#3a4a2a"))
	# el castillo aparece al fondo y se acerca
	if u > 0.55:
		var cerca: float = clamp((u - 0.55) / 0.45, 0.0, 1.0)
		match destino:
			"frontera": _muro_lejos(w, hh, cerca)
			# 0.8.5 · a las ruinas también se llega antes del muro: luego se cruza a pie, de incógnito
			"ruinas": _muro_lejos(w, hh, cerca)
			_: _castillo_lejos(w, hh, cerca)
	# nubes de fondo (lentas) y de abajo (rápidas)
	for k in 6:
		var x := fposmod(k * 150 - total * 40.0, w + 200) - 100
		_nube(Vector2(x, 60 + (k % 3) * 40), 70 + (k % 2) * 30, Color(1, 1, 1, 0.25 if u < 0.6 else 0.12))
	if u > 0.2:
		for k in 9:
			var x2 := fposmod(k * 110 - total * 220.0, w + 200) - 100
			_nube(Vector2(x2, hh - 10 + (k % 3) * 10), 100 + (k % 4) * 20, Color(1, 1, 1, 0.85).lerp(Color(fin_c[1], 0.95).lightened(0.15), clamp((u - 0.55) * 2.0, 0.0, 1.0)))
	# líneas de velocidad
	for k in 10:
		var y := 30.0 + k * 31
		var x3 := fposmod(k * 83 - total * 520.0, w + 100) - 50
		draw_line(Vector2(x3, y), Vector2(x3 + 36, y), Color(1, 1, 1, 0.35), 2)
	# los compañeros vuelan detrás de ti
	var comp := [["mentor", Vector2(w * 0.1, hh * 0.22), MORADO], ["rival", Vector2(w * 0.08, hh * 0.66), Color("#c03040")], ["defensor", Vector2(w * 0.16, hh * 0.84), ORO_LUZ]]
	if destino == "frontera":
		comp[2] = ["amigo", Vector2(w * 0.16, hh * 0.84), Color("#60c080")]
	elif destino == "ruinas":
		comp.resize(2)   # tu amigo es a quien vas a rescatar
	for c in comp:
		if not Juego.heroe.get(c[0], {}).is_empty() or c[0] == "mentor":
			_escoba(c[1] + Vector2(0, sin(total * 1.3 + c[1].y) * 8), 1.2, c[0] if not Juego.heroe.get(c[0], {}).is_empty() else "", c[2])
	# las cosas del cielo
	for o in objetos:
		match o["tipo"]:
			"estrella": _estrella(o["pos"], 9.0, o["t"] * 3.0)
			"pajaro": _pajaro(o["pos"], o["t"])
			"roca": _roca(o["pos"], o["t"])
			"rayo": _rayo(o, w)
	# tú, que parpadeas si acabas de recibir un golpe
	if invulnerable <= 0.0 or fmod(total, 0.16) < 0.09:
		_escoba(Vector2(_x_heroe() + (t_fin * t_fin * 60.0 if terminado else 0.0), y_heroe), 1.8, "heroe", ropa)
	for p in particulas:
		var a: float = 1.0 - p["t"] / 0.9
		if p["estrella"]:
			_estrella(p["pos"], 6.0, p["t"] * 8.0, a)
		else:
			draw_rect(Rect2(p["pos"] - Vector2(2, 2), Vector2(4, 4)), Color(p["col"], a))
	draw_set_transform(Vector2.ZERO)
	# la barra del viaje, arriba: una escobita que avanza hacia el castillo
	var bx := 110.0
	var bw := w - 230.0
	draw_rect(Rect2(bx, 14, bw, 8), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(bx, 14, bw * u, 8), Color(ropa, 0.9))
	draw_rect(Rect2(bx + bw - 6, 8, 12, 20), Color("#1a1224"))
	draw_circle(Vector2(bx + bw, 8), 4, MORADO)
	draw_circle(Vector2(bx + bw * u, 18), 5, Color.WHITE)
	# la meta de estrellas
	var lleno: float = clamp(float(estrellas) / meta(), 0.0, 1.0)
	draw_rect(Rect2(12, 42, 80, 5), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(12, 42, 80 * lleno, 5), ORO_LUZ if lleno < 1.0 else Color("#ffffff"))
	if terminado:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp((t_fin - 1.8) / 0.8, 0.0, 1.0)))
	else:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(1.0 - t / 0.6, 0.0, 1.0)))

func _estrella(c: Vector2, r: float, giro: float, a: float = 1.0) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var ang := giro + TAU * k / 10.0 - PI / 2
		var rr := r if k % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	draw_circle(c, r * 1.4, Color(ORO_LUZ, 0.18 * a))
	draw_colored_polygon(pts, Color(ORO_LUZ, a))
	draw_circle(c, r * 0.25, Color(1, 1, 1, a))

## Un pájaro del villano: cuerpo redondo, cabeza con pico, cola en abanico y alas grandes que baten
func _pajaro(c: Vector2, tt: float) -> void:
	var e := 1.6
	var f := sin(tt * 11.0)            # 1 = alas arriba, -1 = alas abajo
	var plumas := Color("#3a2c44")
	var oscuro := Color("#221a2c")
	var panza := Color("#6a5a74")
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * e
	# ala de atrás (más oscura)
	_ala(PackedVector2Array([P.call(-3, -2), P.call(4, -2), P.call(8, -3 - 11 * f), P.call(1, -4 - 13 * f), P.call(-4, -3 - 8 * f)]), oscuro)
	# cola en abanico
	draw_colored_polygon(PackedVector2Array([P.call(6, -1), P.call(14, -5), P.call(15, 0), P.call(14, 5), P.call(6, 2)]), oscuro)
	draw_line(P.call(7, 0), P.call(14, -3), plumas, 1.0)
	draw_line(P.call(7, 1), P.call(14, 3), plumas, 1.0)
	# cuerpo redondo con la panza más clara
	var cuerpo := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		cuerpo.append(P.call(cos(a) * 8.0, sin(a) * 4.5))
	draw_colored_polygon(cuerpo, plumas)
	draw_colored_polygon(PackedVector2Array([P.call(-6, 1), P.call(5, 1), P.call(3, 4), P.call(-4, 4)]), panza)
	# cabeza, pico y ojo rojo (son los pájaros del villano)
	draw_circle(P.call(-9, -2), 4.2 * e, plumas)
	draw_colored_polygon(PackedVector2Array([P.call(-12, -3), P.call(-17, -1.5), P.call(-12, 0)]), Color("#e0a020"))
	draw_circle(P.call(-10, -3), 1.2 * e, Color("#ff5040"))
	# ala de delante, con las puntas de las plumas
	var punta: Vector2 = P.call(6, -4 - 14 * f)
	_ala(PackedVector2Array([P.call(-4, -1), P.call(3, -1), punta, P.call(-1, -4 - 11 * f), P.call(-6, -3 - 7 * f)]), plumas.lightened(0.12))
	for k in 3:
		draw_line(punta, punta + Vector2(-3 - k * 2, (2 + k) * (1.0 if f > 0 else -1.0)) * e, oscuro, 1.5)

## Un pedazo de roca negra que se desprendió del castillo
func _roca(c: Vector2, tt: float) -> void:
	var pts := PackedVector2Array()
	for k in 7:
		var ang := tt * 2.0 + TAU * k / 7.0
		pts.append(c + Vector2(cos(ang), sin(ang)) * (14.0 + (k % 3) * 4.0))
	draw_colored_polygon(pts, Color("#2a1e34"))
	draw_polyline(pts, Color("#4a3a5a"), 2.0)
	draw_circle(c + Vector2(3, -2), 3, Color(MORADO, 0.6 + 0.4 * sin(tt * 6)))

## Un rayo morado del castillo: primero una línea que avisa y luego dispara
func _rayo(o: Dictionary, w: float) -> void:
	var y: float = o["pos"].y
	if o["t"] < 0.0:
		# el aviso: una línea fina que parpadea
		var a: float = 0.35 + 0.35 * sin(o["t"] * 30.0)
		for x in range(0, int(w), 24):
			draw_line(Vector2(x, y), Vector2(x + 12, y), Color(MORADO, a), 2)
		draw_string(ThemeDB.fallback_font, Vector2(w - 30, y - 6), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.4, 0.6, a + 0.3))
	else:
		var grosor: float = 14.0 * (1.0 - o["t"] / 0.6)
		draw_rect(Rect2(0, y - grosor, w, grosor * 2), Color(MORADO, 0.55))
		draw_rect(Rect2(0, y - grosor * 0.35, w, grosor * 0.7), Color(1, 0.9, 1, 0.9))
		for k in 6:
			var x := fposmod(k * 120 + o["t"] * 900.0, w)
			draw_line(Vector2(x, y), Vector2(x + 20, y + (k % 2 * 2 - 1) * grosor), Color.WHITE, 2)

## El castillo flotante al fondo, que crece mientras te acercas
func _castillo_lejos(w: float, hh: float, cerca: float) -> void:
	var esc: float = 0.35 + cerca * 0.65
	var c := Vector2(w * (0.95 - cerca * 0.2), hh * 0.38 + sin(total * 0.8) * 3)
	var a: float = clamp(cerca * 3.0, 0.0, 1.0)
	var roca := PackedVector2Array([c + Vector2(-130, 18) * esc, c + Vector2(130, 18) * esc, c + Vector2(50, 80) * esc, c + Vector2(8, 130) * esc, c + Vector2(-34, 88) * esc])
	draw_colored_polygon(roca, Color("#2a1e34", a))
	for tw in [[-95, 60, 26], [-42, 104, 30], [8, 150, 38], [60, 96, 30], [104, 70, 22]]:
		var x: float = c.x + tw[0] * esc
		var alto: float = tw[1] * esc
		var ancho: float = tw[2] * esc
		draw_rect(Rect2(x - ancho / 2, c.y + 18 * esc - alto, ancho, alto), Color("#1a1224", a))
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho / 2 - 3, c.y + 18 * esc - alto), Vector2(x, c.y + 18 * esc - alto - 26 * esc), Vector2(x + ancho / 2 + 3, c.y + 18 * esc - alto)]), Color("#120a1a", a))
		draw_rect(Rect2(x - 2, c.y + 18 * esc - alto + 12 * esc, 4, 7 * esc), Color(MORADO, a * (0.6 + 0.4 * sin(total * 3 + x))))
	draw_circle(Vector2(c.x + 8 * esc, c.y + 18 * esc - 176 * esc), (10 + 3 * sin(total * 4)) * esc, Color(MORADO, 0.5 * a))

## 0.8.5 · Un ala del pájaro: cuando se cruza consigo misma a mitad del aleteo,
## se dibuja como una línea en vez de fallar
func _ala(pts: PackedVector2Array, col: Color) -> void:
	if Geometry2D.triangulate_polygon(pts).is_empty():
		draw_polyline(pts, col, 1.5)
	else:
		draw_colored_polygon(pts, col)

## 0.8.1 · El Gran Muro de la frontera al fondo, que crece mientras te acercas
func _muro_lejos(w: float, hh: float, cerca: float) -> void:
	var a: float = clamp(cerca * 3.0, 0.0, 1.0)
	var base: float = hh * (0.9 - cerca * 0.12)
	var alto: float = 26.0 + cerca * 44.0
	var piedra := Color("#4a4a58", a)
	draw_rect(Rect2(-10, base - alto, w + 20, alto + hh), piedra)
	# almenas y torres
	for k in 20:
		draw_rect(Rect2(k * 34.0 - fposmod(total * 8.0, 34.0), base - alto - 8, 18, 8), piedra)
	# 0.9.0 · las torres y las grietas se desplazan igual que las almenas
	var desliza: float = total * 8.0
	for k in 4:
		var x: float = fposmod(w * (0.2 + k * 0.25) - desliza, w + 60) - 30
		draw_rect(Rect2(x - 14, base - alto - 40, 28, 40), Color("#3a3a48", a))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 18, base - alto - 40), Vector2(x, base - alto - 62), Vector2(x + 18, base - alto - 40)]), Color("#2a2a38", a))
		draw_rect(Rect2(x - 3, base - alto - 30, 6, 8), Color(ORO_LUZ, a * (0.6 + 0.4 * sin(total * 2 + k))))
	# las grietas del otro lado, con luz verde
	for k in 3:
		var x2: float = fposmod(w * (0.3 + k * 0.22) - desliza, w + 60) - 30
		draw_line(Vector2(x2, base - alto), Vector2(x2 + 8, base - alto + 20), Color(0.4, 1.0, 0.6, a * 0.7), 2)
		draw_line(Vector2(x2 + 8, base - alto + 20), Vector2(x2 + 2, base - alto + 38), Color(0.4, 1.0, 0.6, a * 0.7), 2)

## 0.8.1 · Las ruinas del reino del villano: torres rotas sobre una colina, bajo un cielo rojo
func _ruinas_lejos(w: float, hh: float, cerca: float) -> void:
	var a: float = clamp(cerca * 3.0, 0.0, 1.0)
	var esc: float = 0.5 + cerca * 0.6
	var c := Vector2(w * (0.92 - cerca * 0.22), hh * 0.82)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-220, 60) * esc, c + Vector2(-90, -20) * esc, c + Vector2(90, -24) * esc, c + Vector2(220, 60) * esc]), Color("#2a1418", a))
	for tw in [[-70, 90, 26, 0.0], [-20, 140, 32, 0.4], [40, 70, 24, -0.3], [85, 110, 22, 0.2]]:
		var x: float = c.x + tw[0] * esc
		var top: float = c.y - 20 * esc - tw[1] * esc
		var ancho: float = tw[2] * esc
		# la parte de arriba está rota, en diagonal
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho / 2, c.y - 20 * esc), Vector2(x - ancho / 2, top + tw[3] * 20 * esc), Vector2(x, top - 8 * esc), Vector2(x + ancho / 2, top - tw[3] * 20 * esc), Vector2(x + ancho / 2, c.y - 20 * esc)]), Color("#1a0c10", a))
		draw_rect(Rect2(x - 2, top + 14 * esc, 4, 6 * esc), Color("#ff6040", a * (0.5 + 0.5 * sin(total * 3 + x))))
	# humo que sube
	for k in 5:
		var y := fposmod(-total * 20.0 + k * 30.0, 150.0)
		draw_circle(Vector2(c.x - 20 * esc + sin(total + k) * 10, c.y - 160 * esc - y), 10 + y * 0.12, Color(0.2, 0.1, 0.12, a * 0.35 * (1.0 - y / 150.0)))
