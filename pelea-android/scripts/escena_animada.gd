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
var capa_cadenas: Node2D   # las cadenas se dibujan encima de los personajes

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
	# los que caminan se balancean
	for id in actores:
		var s: Sprite2D = actores[id]
		if s.has_meta("camina") and s.get_meta("camina"):
			s.offset.y = -s.texture.get_height() - (1.0 if int(t * 8) % 2 == 0 else 0.0)
	if capa_cadenas != null:
		capa_cadenas.queue_redraw()

func _dibujar_cadenas() -> void:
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
			return [h["villano"], Color("#2a2030"), Color("#c02848"), {"capa": Color("#4a1030")}]
		"mentor":
			var m: Dictionary = h["mentor"]
			return [m, Color("#e8e0c8"), Color("#ffd700"), {"capa": Color("#806020")}]
	var p: Dictionary = h[quien]
	var es: Dictionary = Mundo.ESCUELAS[p["escuela"]]
	var ex2 := {"varita": es["claro"]}
	if quien == "rival":
		ex2["enfadado"] = true
	return [p, es["color"], es["claro"], ex2]

func _textura(id: String, pose: String, fase: int = 0) -> Texture2D:
	var d: Array = datos[id]
	return Arte.personaje(d[0], d[1], d[2], pose, fase, d[3])

## Pone un personaje con los pies en (x, SUELO + alto); dir 1 mira a la derecha
func poner(id: String, quien: String, x: float, dir: int = 1, pose: String = "quieto", alto: float = 0.0) -> Sprite2D:
	datos[id] = _datos_de(quien)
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
	var tw := create_tween()
	tw.tween_property(s, "position:x", x, dur)
	tw.tween_callback(func():
		s.set_meta("camina", false)
		s.offset.y = -s.texture.get_height()
		s.texture = _textura(id, "quieto"))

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
			"temblor":
				temblor = a[1]
				Sonido.tocar("golpe", 0.5)
			"destello":
				flash.color = Color(Color(a[1]), 0.9)
				create_tween().tween_property(flash, "color:a", 0.0, 0.6)
			"aparece":
				# aparece flotando con un destello y un sonido
				var s := poner(a[1], a[2], a[3], -1, "quieto", a[4])
				s.modulate.a = 0
				create_tween().tween_property(s, "modulate:a", 1.0, 0.5)
				flash.color = Color(1, 0.3, 0.4, 0.8)
				create_tween().tween_property(flash, "color:a", 0.0, 0.7)
				Sonido.tocar("poder", 0.6)
			"zoom":
				_zoom(a[1], a[2], a[3])
			"zoom_a":
				# acerca la cámara a un personaje
				if actores.has(a[1]):
					var s2: Sprite2D = actores[a[1]]
					_zoom(a[2], s2.position.x, a[3], s2.position.y - 40)
			"cadenas":
				cadenas.append([a[1], a[2]])
				Sonido.tocar("dano", 0.5)
			"llevarse":
				# el villano se lleva a alguien: los dos se desvanecen hacia arriba
				for id in [a[1], a[2]]:
					if actores.has(id):
						var s3: Sprite2D = actores[id]
						var tw := create_tween()
						tw.tween_interval(0.6)
						tw.tween_property(s3, "position:y", s3.position.y - 80, 0.8)
						tw.parallel().tween_property(s3, "modulate:a", 0.0, 0.8)
				var tw2 := create_tween()
				tw2.tween_interval(1.4)
				tw2.tween_callback(func(): cadenas.clear())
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
