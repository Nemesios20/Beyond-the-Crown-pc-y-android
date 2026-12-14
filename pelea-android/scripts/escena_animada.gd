extends Node2D
## Escena animada entre etapas: los personajes se mueven sobre el escenario
## mientras se lee el diálogo. Cada línea del diálogo puede traer acciones
## ("acc") que esta escena ejecuta: entrar, caminar, acercar la cámara, etc.

const Fondo := preload("res://scripts/fondo.gd")

const SUELO := 214.0     # altura de los pies en pantalla
const SUBIR := -64.0     # el escenario sube un poco para que la caja de texto no tape a nadie

var fondo
var capa: Node2D          # todo lo que se mueve con la cámara
var tinte: ColorRect      # el cielo que se pone rojo
var flash: ColorRect
var actores := {}         # id -> Sprite2D
var datos := {}           # id -> [ap, ropa, adorno, extra]
var temblor := 0.0
var t := 0.0
var cadenas: Array = []   # [desde, hasta, k]
var capa_cadenas: Node2D   # las cadenas y los efectos se dibujan encima de los personajes
var parts: Array = []      # partículas: {p, v, vida, max, col, tam} (en coordenadas del escenario)
var ambiente := "motas"    # motas de luz flotando; "brasas" cuando el cielo está rojo
var quienes := {}          # id -> quién es (heroe, amigo, villano...)
var emotes: Array = []     # globos sobre la cabeza: {id, tipo, vida}
var estelas: Array = []    # personajes que dejan una estela de chispas al irse
var robos: Array = []      # chorros de poder: [desde, hasta, tiempo que queda, color]
var auras := {}            # id -> color del aura que brilla alrededor
var recuerdo: ColorRect    # tono sepia cuando alguien recuerda su pasado

func configurar(etapa_fondo: int) -> void:
	capa = Node2D.new()
	add_child(capa)
	fondo = Fondo.new()
	fondo.etapa = etapa_fondo
	fondo.scale = Vector2(2, 2)
	fondo.position.y = SUBIR
	capa.add_child(fondo)
	tinte = ColorRect.new()
	tinte.color = Color(0.6, 0.05, 0.1, 0.0)
	tinte.size = Vector2(2000, 1000)
	tinte.position = Vector2(-500, -500)
	tinte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tinte.z_index = 0
	capa.add_child(tinte)
	capa_cadenas = Node2D.new()
	capa_cadenas.z_index = 1
	add_child(capa_cadenas)
	capa_cadenas.draw.connect(_dibujar_cadenas)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.size = Vector2(2000, 1000)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 0
	add_child(flash)

func _process(delta: float) -> void:
	t += delta
	temblor = max(0.0, temblor - delta)
	position = Vector2(randf_range(-3, 3), randf_range(-2, 2)) if temblor > 0 else Vector2.ZERO
	# los que caminan mueven las piernas; los quietos respiran
	for id in actores:
		var s: Sprite2D = actores[id]
		if s.has_meta("camina") and s.get_meta("camina"):
			var fase := int(t * 8) % 4
			if fase != s.get_meta("fase", -1):
				s.set_meta("fase", fase)
				s.texture = _textura(id, "camina", fase)
			s.offset.y = -s.texture.get_height() - (1.0 if fase % 2 == 0 else 0.0)
		else:
			var desfase: float = float(hash(id) % 100) / 15.0
			s.offset.y = -s.texture.get_height() - (1.0 if sin(t * 2.6 + desfase) > 0.2 else 0.0)
	for e in emotes:
		e["vida"] -= delta
	emotes = emotes.filter(func(e): return e["vida"] > 0)
	_actualizar_parts(delta)
	if capa_cadenas != null:
		capa_cadenas.queue_redraw()

# ---------------------------------------------------------
# Efectos: partículas, polvo, chispas y viñeta
# ---------------------------------------------------------
func _brotar(pos: Vector2, n: int, col: Color, fuerza: float, tam: float = 3.0, vida: float = 0.8, gravedad: float = 0.0) -> void:
	for k in n:
		var a := randf() * TAU
		parts.append({"p": pos, "v": Vector2.from_angle(a) * fuerza * randf_range(0.4, 1.0), "vida": vida * randf_range(0.6, 1.0),
			"max": vida, "col": col, "tam": tam * randf_range(0.6, 1.2), "g": gravedad})

func _polvo(x: float, n: int = 6) -> void:
	for k in n:
		parts.append({"p": Vector2(x + randf_range(-10, 10), SUELO + 2), "v": Vector2(randf_range(-30, 30), randf_range(-26, -8)),
			"vida": 0.7, "max": 0.7, "col": Color(0.85, 0.8, 0.7, 0.7), "tam": randf_range(3, 6), "g": 20.0})

func _actualizar_parts(delta: float) -> void:
	# ambiente: motas de luz o brasas que caen
	if randf() < 0.35:
		var cam_x: float = -capa.position.x / max(0.01, capa.scale.x)
		var x: float = cam_x + randf() * 700
		if ambiente == "brasas":
			parts.append({"p": Vector2(x, -10), "v": Vector2(randf_range(-10, 10), randf_range(20, 45)), "vida": 4.0, "max": 4.0,
				"col": Color("#ff6a3a"), "tam": 2.5, "g": 0.0})
		else:
			parts.append({"p": Vector2(x, randf_range(40, 260)), "v": Vector2(randf_range(-6, 6), randf_range(-10, -3)), "vida": 3.0, "max": 3.0,
				"col": Color(1, 0.95, 0.75, 0.5), "tam": 2.0, "g": 0.0})
	for e in estelas:
		if actores.has(e) and actores[e].modulate.a > 0.05:
			var sp: Sprite2D = actores[e]
			_brotar(sp.position + Vector2(randf_range(-10, 10), -40), 2, Color("#c02848"), 20, 3, 0.6)
	# el poder que pasa de un personaje a otro, como un río de chispas
	for rb in robos:
		rb[2] -= delta
		if actores.has(rb[0]) and actores.has(rb[1]):
			var desde: Vector2 = actores[rb[0]].position + Vector2(0, -44)
			var hasta: Vector2 = actores[rb[1]].position + Vector2(0, -44)
			for k in 4:
				var p0 := desde + Vector2(randf_range(-12, 12), randf_range(-20, 20))
				var vida := 0.55
				parts.append({"p": p0, "v": (hasta - p0) / vida + Vector2(0, randf_range(-40, 40)), "vida": vida, "max": vida,
					"col": rb[3] if randf() < 0.7 else Color.WHITE, "tam": randf_range(3, 6), "g": 0.0})
	robos = robos.filter(func(rb): return rb[2] > 0)
	for id in auras:
		if actores.has(id) and randf() < 0.6:
			var sa: Sprite2D = actores[id]
			parts.append({"p": sa.position + Vector2(randf_range(-18, 18), randf_range(-70, 0)), "v": Vector2(0, randf_range(-50, -20)),
				"vida": 0.7, "max": 0.7, "col": auras[id], "tam": 3.0, "g": 0.0})
	for q in parts:
		q["vida"] -= delta
		q["v"].y += q["g"] * delta
		q["p"] += q["v"] * delta
	parts = parts.filter(func(q): return q["vida"] > 0)
	if parts.size() > 400:
		parts = parts.slice(parts.size() - 400)

func _dibujar_efectos() -> void:
	for q in parts:
		var c: Color = q["col"]
		c.a *= clamp(q["vida"] / (q["max"] * 0.5), 0.0, 1.0)
		var pp: Vector2 = capa.transform * q["p"]
		var tt: float = q["tam"] * capa.scale.x * 0.5
		capa_cadenas.draw_rect(Rect2(pp - Vector2(tt, tt) * 0.5, Vector2(tt, tt)), c)
	# viñeta: los bordes un poco más oscuros, como en el cine
	var tam := get_viewport_rect().size
	for k in 6:
		var a := 0.07 * (6 - k) / 6.0
		capa_cadenas.draw_rect(Rect2(0, 0, 18 + k * 10, tam.y), Color(0, 0, 0, a))
		capa_cadenas.draw_rect(Rect2(tam.x - 18 - k * 10, 0, 18 + k * 10, tam.y), Color(0, 0, 0, a))

func _dibujar_cadenas() -> void:
	_dibujar_efectos()
	_dibujar_emotes()
	# cadenas de sombra entre dos personajes
	for c in cadenas:
		if not actores.has(c[0]) or not actores.has(c[1]):
			continue
		var a: Vector2 = capa.transform * (actores[c[0]].position + Vector2(0, -50))
		var b: Vector2 = capa.transform * (actores[c[1]].position + Vector2(0, -40))
		var n := 14
		for k in n:
			var p := a.lerp(b, float(k) / n) + Vector2(0, sin(t * 10 + k) * 3)
			capa_cadenas.draw_rect(Rect2(p - Vector2(7, 5), Vector2(14, 10)), Color("#3a1050"))
			capa_cadenas.draw_rect(Rect2(p - Vector2(4, 2), Vector2(8, 4)), Color("#ff4060"))

# ---------------------------------------------------------
# Personajes
# ---------------------------------------------------------
func _datos_de(quien: String) -> Array:
	var h: Dictionary = Juego.heroe
	match quien:
		"heroe":
			var e: Dictionary = Mundo.ESCUELAS[h["escuela"]]
			var ex := {"varita": Color(Mundo.magia(h["magia"])[3])}
			if h.get("vara", -1) >= 0:
				ex = {"vara": Color(Mundo.VARAS[h["vara"]][6])}
			return [h, e["color"], e["claro"], ex]
		"villano":
			return [h["villano"], Color("#2a2030"), Color("#c02848"), {"capa": Color("#4a1030"), "varita": Color("#ff3058"), "estilo_vara": "maldita1"}]
		"mentor":
			var m: Dictionary = h["mentor"]
			return [m, Color("#e8e0c8"), Color("#ffd700"), {"capa": Color("#806020"), "varita": Color("#ffe890"), "estilo_vara": "visionario"}]
	var p: Dictionary = h[quien]
	var es: Dictionary = Mundo.ESCUELAS[p["escuela"]]
	var ex2 := {"varita": Color(Mundo.magia(p["magia"])[3]) if p.has("magia") else es["claro"]}
	if quien == "rival":
		ex2["enfadado"] = true
	return [p, es["color"], es["claro"], ex2]

func _textura(id: String, pose: String, fase: int = 0) -> Texture2D:
	var d: Array = datos[id]
	return Arte.personaje(d[0], d[1], d[2], pose, fase, d[3])

## Pone un personaje con los pies en (x, SUELO + alto); dir 1 mira a la derecha
func poner(id: String, quien: String, x: float, dir: int = 1, pose: String = "quieto", alto: float = 0.0) -> Sprite2D:
	datos[id] = _datos_de(quien)
	quienes[id] = quien
	var s := Sprite2D.new()
	s.texture = _textura(id, pose)
	s.centered = false
	s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	s.scale = Vector2(2 * dir, 2)
	s.position = Vector2(x, SUELO + alto)
	s.z_index = 0
	capa.add_child(s)
	actores[id] = s
	return s

func mover(id: String, x: float, dur: float) -> void:
	var s: Sprite2D = actores.get(id)
	if s == null:
		return
	s.scale.x = 2 * (1 if x > s.position.x else -1)
	s.set_meta("camina", true)
	s.texture = _textura(id, "camina", 0)
	_polvo(s.position.x)
	var tw := create_tween()
	tw.tween_property(s, "position:x", x, dur)
	tw.tween_callback(func():
		s.set_meta("camina", false)
		s.offset.y = -s.texture.get_height()
		s.texture = _textura(id, "quieto"))

## Quien habla da un saltito y, según cómo se siente, sale un globo sobre su cabeza
func hablar(q: String, expr: String) -> void:
	for id in actores:
		var s: Sprite2D = actores[id]
		if quienes.get(id, "") != q or s.modulate.a < 0.5 or s.get_meta("camina", false):
			continue
		var y0: float = s.position.y
		var tw := create_tween()
		tw.tween_property(s, "position:y", y0 - 6, 0.08)
		tw.tween_property(s, "position:y", y0, 0.12)
		if expr != "":
			emotes = emotes.filter(func(e): return e["id"] != id)
			emotes.append({"id": id, "tipo": expr, "vida": 1.6})

func _dibujar_emotes() -> void:
	var c := capa_cadenas
	for e in emotes:
		if not actores.has(e["id"]):
			continue
		var s: Sprite2D = actores[e["id"]]
		var sube: float = min(1.0, (1.6 - e["vida"]) / 0.15)
		var p: Vector2 = capa.transform * (s.position + Vector2(10, -s.texture.get_height() * 2 - 6 - sube * 6))
		p = p.round()
		var a: float = clamp(e["vida"] / 0.3, 0.0, 1.0)
		c.draw_rect(Rect2(p + Vector2(-11, -11), Vector2(22, 18)), Color(0, 0, 0, a))
		c.draw_rect(Rect2(p + Vector2(-10, -10), Vector2(20, 16)), Color(1, 1, 1, a))
		c.draw_rect(Rect2(p + Vector2(-4, 6), Vector2(4, 4)), Color(1, 1, 1, a))
		match e["tipo"]:
			"feliz":  # un corazón
				var r := Color(0.95, 0.25, 0.4, a)
				c.draw_rect(Rect2(p + Vector2(-6, -7), Vector2(5, 4)), r)
				c.draw_rect(Rect2(p + Vector2(1, -7), Vector2(5, 4)), r)
				c.draw_rect(Rect2(p + Vector2(-6, -4), Vector2(12, 3)), r)
				c.draw_rect(Rect2(p + Vector2(-4, -1), Vector2(8, 2)), r)
				c.draw_rect(Rect2(p + Vector2(-2, 1), Vector2(4, 2)), r)
			"enfado":  # la marca de enfado
				var r := Color(0.9, 0.1, 0.15, a)
				for d in [Vector2(-5, -6), Vector2(2, -6), Vector2(-5, 0), Vector2(2, 0)]:
					c.draw_rect(Rect2(p + d, Vector2(3, 2)), r)
					c.draw_rect(Rect2(p + d + Vector2(1, -1), Vector2(1, 4)), r)
			"triste":  # una gota
				var r := Color(0.3, 0.6, 1.0, a)
				c.draw_rect(Rect2(p + Vector2(-1, -8), Vector2(2, 3)), r)
				c.draw_rect(Rect2(p + Vector2(-3, -5), Vector2(6, 5)), r)
				c.draw_rect(Rect2(p + Vector2(-2, 0), Vector2(4, 2)), r)
			"sorpresa":  # ¡!
				var r := Color(0.95, 0.6, 0.0, a)
				c.draw_rect(Rect2(p + Vector2(-1, -8), Vector2(3, 8)), r)
				c.draw_rect(Rect2(p + Vector2(-1, 2), Vector2(3, 2)), r)

## Ejecuta las acciones de una línea del diálogo
func ejecutar(acciones: Array) -> void:
	for a in acciones:
		match a[0]:
			"poner":
				poner(a[1], a[2], a[3], a[4] if a.size() > 4 else 1, a[5] if a.size() > 5 else "quieto")
			"mover":
				mover(a[1], a[2], a[3])
			"mirar":
				if actores.has(a[1]):
					actores[a[1]].scale.x = 2 * a[2]
			"pose":
				if actores.has(a[1]):
					actores[a[1]].texture = _textura(a[1], a[2])
			"cielo":
				create_tween().tween_property(tinte, "color", Color(a[1]), a[2])
				ambiente = "brasas" if Color(a[1]).a > 0.2 else "motas"
			"temblor":
				temblor = a[1]
				Sonido.tocar("golpe", 0.5)
				for x in range(0, 700, 60):
					_polvo(x - capa.position.x / max(0.01, capa.scale.x), 3)
			"destello":
				flash.color = Color(Color(a[1]), 0.9)
				create_tween().tween_property(flash, "color:a", 0.0, 0.6)
				_brotar(Vector2(320, 120), 30, Color(a[1]).lightened(0.4), 160, 4, 0.9)
			"aparece":
				# aparece flotando con un destello y un sonido
				var s := poner(a[1], a[2], a[3], -1, "quieto", a[4])
				s.modulate.a = 0
				create_tween().tween_property(s, "modulate:a", 1.0, 0.5)
				flash.color = Color(1, 0.3, 0.4, 0.8)
				create_tween().tween_property(flash, "color:a", 0.0, 0.7)
				Sonido.tocar("poder", 0.6)
				# anillo de chispas y columna de luz donde aparece
				var centro := s.position + Vector2(0, -40)
				_brotar(centro, 40, Color("#ff4060"), 140, 4, 0.9)
				_brotar(centro, 20, Color("#ffffff"), 80, 3, 0.6)
			"zoom":
				_zoom(a[1], a[2], a[3])
			"zoom_a":
				# acerca la cámara a un personaje
				if actores.has(a[1]):
					var s2: Sprite2D = actores[a[1]]
					_zoom(a[2], s2.position.x, a[3], s2.position.y - 40)
			"cadenas":
				cadenas.append([a[1], a[2]])
				if actores.has(a[2]):
					_brotar(actores[a[2]].position + Vector2(0, -40), 24, Color("#8040c0"), 90, 4, 0.8)
				Sonido.tocar("cadenas", 1.0)
			"soltar":
				# las cadenas que atrapaban a alguien se rompen
				cadenas = cadenas.filter(func(c): return c[1] != a[1])
				if actores.has(a[1]):
					_brotar(actores[a[1]].position + Vector2(0, -40), 30, Color("#b070ff"), 140, 4, 0.7)
				Sonido.tocar("romper", 0.6)
			"robar":
				# el poder de a[1] pasa a a[2] durante unos segundos
				var col_r := Color(a[3]) if a.size() > 3 else Color("#a040ff")
				robos.append([a[1], a[2], 2.4, col_r])
				if actores.has(a[1]):
					actores[a[1]].texture = _textura(a[1], "dolor")
				if actores.has(a[2]):
					actores[a[2]].texture = _textura(a[2], "magia")
				temblor = 2.4
				Sonido.tocar("poder", 0.7)
				var tw4 := create_tween()
				for k in 3:
					tw4.tween_interval(0.7)
					tw4.tween_callback(func(): Sonido.tocar("magia", 0.5))
			"desvanecer":
				# alguien se deshace en chispas y desaparece
				if actores.has(a[1]):
					var s5: Sprite2D = actores[a[1]]
					cadenas = cadenas.filter(func(c): return c[0] != a[1])
					var col_d := Color("#c02848") if quienes.get(a[1], "") == "villano" else Color.WHITE
					for k in 5:
						_brotar(s5.position + Vector2(randf_range(-14, 14), -10 - k * 16), 8, col_d, 50, 4, 1.4, -30)
					var tw5 := create_tween()
					tw5.tween_property(s5, "modulate", Color(col_d, 0.0), 1.2)
					Sonido.tocar("ko", 0.5)
			"aura":
				auras[a[1]] = Color(a[2])
			"recuerdo":
				# la imagen se vuelve de otro tono mientras alguien cuenta su pasado
				if recuerdo == null:
					recuerdo = ColorRect.new()
					recuerdo.size = Vector2(2000, 1000)
					recuerdo.position = Vector2(-500, -500)
					recuerdo.mouse_filter = Control.MOUSE_FILTER_IGNORE
					recuerdo.color = Color(Color(a[1]), 0.0)
					add_child(recuerdo)
				create_tween().tween_property(recuerdo, "color:a", 0.28, 0.8)
				ambiente = "brasas"
			"fin_recuerdo":
				if recuerdo != null:
					create_tween().tween_property(recuerdo, "color:a", 0.0, 0.8)
				ambiente = "motas"
			"llevarse":
				# el villano se lleva a alguien: los dos se desvanecen hacia arriba
				for id in [a[1], a[2]]:
					if actores.has(id):
						var s3: Sprite2D = actores[id]
						var tw := create_tween()
						tw.tween_interval(0.6)
						tw.tween_property(s3, "position:y", s3.position.y - 80, 0.8)
						tw.parallel().tween_property(s3, "modulate:a", 0.0, 0.8)
				estelas = [a[1], a[2]]
				var tw2 := create_tween()
				tw2.tween_interval(1.4)
				tw2.tween_callback(func():
					cadenas.clear()
					estelas.clear())
				Sonido.tocar("ko", 0.5)

## Acerca o aleja la cámara: escala y punto (en pantalla) que queda en el centro
func _zoom(escala: float, cx: float, dur: float, cy: float = SUELO - 40) -> void:
	var vista := get_viewport_rect().size
	var centro := Vector2(vista.x / 2, (vista.y - 110) / 2)  # centro de la parte que no tapa la caja
	var destino := centro - Vector2(cx, cy) * escala
	if escala <= 1.0:
		destino = Vector2.ZERO
	# que nunca se vea fuera del escenario
	destino.x = clamp(destino.x, vista.x - vista.x * escala, 0.0)
	destino.y = clamp(destino.y, (vista.y - 112) - 300 * escala, -SUBIR * escala + SUBIR)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(capa, "scale", Vector2(escala, escala), dur)
	tw.parallel().tween_property(capa, "position", destino, dur)
