extends Control
## La cinemática del final: cómo termina la historia de tu personaje.
## Cada final tiene sus planos, dibujados con código como la introducción.
## Tocar la pantalla pasa al siguiente plano; "Saltar" la termina.

signal termino

const Historia := preload("res://scripts/historia.gd")

const ORO := Color("#ffd65a")
var fin: Array = ["", ""]      # [título del final, texto], lo pone main.gd
var planos: Array = []         # [plano, segundos, texto]
const VEL_TEXTO := 32.0   # letras por segundo
const ESPERA_MAX := 2.0   # segundos que espera tu toque antes de seguir sola
var espera_t := 0.0
var esperando := false     # el plano terminó y espera a que toques
var saliendo := false
var aviso_seguir: Label
var n := 0
var t := 0.0
var total := 0.0
var texto: Label
var sacudida := 0.0
var h: Dictionary
var ropa: Color
var adorno: Color

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	h = Juego.heroe
	var e: Dictionary = Mundo.ESCUELAS[h["escuela"]]
	ropa = e["color"]
	adorno = e["claro"]
	planos = _planos()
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
	Sonido.musica("final")
	_empezar_plano()

## Qué final es, según lo que pasó en la historia
func tipo_final() -> String:
	var p: Dictionary = Juego.partida
	if p.get("derrota_final", false):
		return "hechizo"
	if p.get("derrota", false):
		return "sinbando" if p.get("camino", "") == "sombra" else "derrota"
	match p.get("camino", ""):
		"sombra": return "sombra"
		"tirano": return "tirano"
		"redencion": return "redencion"
	var pruebas := int(p.get("prueba1", false)) + int(p.get("prueba2", false))
	if pruebas == 2:
		return "visionario"
	return "casi" if pruebas == 1 else "reconocido"

func _planos() -> Array:
	var r: Array
	match tipo_final():
		"visionario":
			r = [["salon", 6.5, "En el Salón del Consejo, los ocho Visionarios Divinos se ponen de pie cuando entras."],
				["emblema", 6.5, "{M} te entrega el emblema dorado. Desde hoy, {H} {AP} es Visionari{O} Divin{O}." if not Juego.partida.has("final_2") else "{M} te entrega el emblema del puesto que quedó vacío: {TPUESTO}. Desde hoy, {H} {AP} es Visionari{O} Divin{O}."],
				["amigos", 6.0, "{F} llora de alegría. Y por una vez, hasta {R} aplaude."],
				["anos", 7.0, "Años después, en el patio de {ESC}, les cuentas tu historia a los nuevos. Ninguno se cree que empezaste como tú empezaste."]]
		"casi":
			r = [["medalla", 6.0, "Los cinco reinos te entregan la Medalla de las Tres Escuelas, porque detuviste a {T} y salvaste las Magic Canes."],
				["amigos", 6.0, "{F} no se separa de tu lado en toda la fiesta. {R} dice que fue suerte... pero se queda hasta el final."],
				["entrenar", 7.0, "Te faltó una prueba. Cada mañana entrenas antes que nadie: el año que viene, la Prueba de Ascenso te estará esperando."]]
		"reconocido":
			# 0.9.4 · "Recordado igual": no pasaste las pruebas, pero detuviste al villano
			r = [["medalla", 6.0, "No llevas el emblema de los Visionarios. Pero los cinco reinos te entregan la Medalla de las Tres Escuelas, porque detuviste a {T}."],
				["amigos", 6.0, "{F} te abraza delante de todos. «Los emblemas se olvidan. Lo que hiciste en el castillo, no.»"],
				["anos", 7.0, "Años después, en el patio de {ESC} hay una placa con tu nombre. Dice: «Aquí estudió quien subió al castillo del cielo.» Te recuerdan igual."]]
		"hechizo":
			# 0.9.4 · el hechizo completo, contado entero: qué pasa con el mundo, con los tuyos y contigo
			r = [["trono", 7.0, "{T} termina la última palabra del hechizo. Las {NV} Magic Canes se tiñen de rojo... y le obedecen solo a él."],
				["estandartes", 7.0, "Una a una, las banderas de las tres academias caen. Los cinco reinos se arrodillan ante un rey que nadie eligió."],
				["celda", 6.5, "{F} y {M} acaban encerrados en las torres del castillo del cielo. Desde la ventana se ve el mundo entero a oscuras."],
				["lluvia", 7.0, "Llueve sobre las academias apagadas. Tú despiertas entre las ruinas, sol{O}, con tu vara rota en la mano."],
				["entrenar", 7.0, "Pero en un patio escondido, alguien vuelve a entrenar antes del amanecer. Mientras quede una persona que no se rinda, el hechizo no ha ganado del todo."]]
		"derrota":
			r = [["lluvia", 7.0, "Llueve sobre las ruinas de {REINO}. {V} se fue, y se llevó a {F}."],
				["entrenar", 7.0, "Pero cada mañana, antes del amanecer, entrenas sol{O} en el patio de {ESC}. Le hiciste una promesa a {F}... o te la hiciste a ti."]]
		"sombra":
			r = [["trono", 7.0, "{T} se sienta en un trono en lo alto del castillo del cielo, con las quince Magic Canes a sus pies. Tú estás a su derecha."],
				["celda", 6.5, "Abajo, en las tres academias, {F} sigue esperando que vuelvas a ser quien eras."]]
		"tirano":
			r = [["trono", 7.0, "El castillo del cielo es tuyo. Las quince Magic Canes brillan rojas a tu alrededor y obedecen a tu voz."],
				["estandartes", 6.5, "En los cinco reinos ya no se habla de {T}. Ahora el nombre que todos temen es el tuyo."]]
		"redencion":
			r = [["entrenar", 7.0, "Las quince Magic Canes vuelven a la cámara. Tú vuelves a la academia sin emblema y sin medalla, con las manos vacías."],
				["amigos", 6.5, "{F} tarda semanas en hablarte otra vez. Pero un día se sienta a tu lado en el comedor, sin decir nada. Es un comienzo."],
				["anos", 7.0, "Años después, cuando un alumno nuevo se equivoca, {M} le cuenta tu historia: la de alguien que pudo tenerlo todo... y eligió devolverlo."]]
		_:
			r = [["camino", 7.5, "Sin academia y sin {V}, caminas sol{O} por los caminos del reino. Nadie sabe dónde terminará tu historia."]]
	r.append(["fin", 6.0, fin[1]])
	for k in r.size():
		r[k][2] = Historia.f(r[k][2])
	return r

func _empezar_plano() -> void:
	Sonido.cortar()
	t = 0.0
	saliendo = false
	texto.text = planos[n][2]
	texto.visible_characters = 0
	# el texto del cartel final es más largo: letra un poco más pequeña
	texto.add_theme_font_size_override("font_size", 13 if planos[n][0] == "fin" else 16)
	texto.offset_top = -82 if planos[n][0] == "fin" else -74
	texto.offset_bottom = -6 if planos[n][0] == "fin" else -12
	match planos[n][0]:
		"emblema", "fin":
			Sonido.tocar("logro", 1.0)
			sacudida = 0.3
		"medalla": Sonido.tocar("logro", 0.9)
		"trono", "lluvia": Sonido.tocar("ko", 0.5)

func _process(delta: float) -> void:
	if n >= planos.size():
		return
	t += delta
	total += delta
	sacudida = max(0.0, sacudida - delta)
	_avanzar_tiempo(delta)
	queue_redraw()

## Duración real del plano: al menos lo que tarda en leerse el texto, con calma
func dur_plano() -> float:
	return max(float(planos[n][1]), texto.text.length() / VEL_TEXTO + 1.5)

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
		# el aviso de seguir sale en cuanto el texto está escrito: no hace falta esperar a que acabe el plano
		aviso_seguir.visible = _texto_completo() and not Juego.prueba and fmod(total, 1.0) < 0.7
	if t >= d:
		_siguiente()

func _siguiente() -> void:
	n += 1
	if n >= planos.size():
		_terminar()
		return
	_empezar_plano()

func _terminar() -> void:
	if is_queued_for_deletion():
		return
	n = planos.size()
	set_process(false)
	termino.emit()
	queue_free()

## ¿Ya se escribió todo el texto del plano?
func _texto_completo() -> bool:
	return texto.visible_characters < 0 or texto.visible_characters >= texto.text.length()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		# primer toque: termina de escribir el texto; segundo: pasa al siguiente plano al momento
		if not _texto_completo():
			t = max(t, texto.text.length() / VEL_TEXTO + 0.05)
			texto.visible_characters = texto.text.length()
		else:
			_siguiente()

# ---------------------------------------------------------
# Ayudas de dibujo
# ---------------------------------------------------------
## Dibuja a una persona de la historia, con los pies en "pie" y "esc" veces más grande
func _persona(quien: String, pie: Vector2, esc: float, pose: String = "quieto", mira: int = 1, extra: Dictionary = {}, a: float = 1.0) -> void:
	var ap: Dictionary
	var ro: Color
	var ad: Color
	if quien == "heroe":
		ap = h; ro = ropa; ad = adorno
		if extra.is_empty():
			extra = {"vara": Color(Mundo.VARAS[h["vara"]][6])} if h.get("vara", -1) >= 0 else {"varita": Color(Mundo.magia(h["magia"])[3])}
	elif quien == "traidor":
		ap = h.get("traidor", {}); ro = Color("#2a1838"); ad = Color("#8040c0")
	elif quien == "villano":
		ap = h["villano"]; ro = Color("#2a2030"); ad = Color("#c02848")
		if extra.is_empty():
			extra = {"capa": Color("#4a1030"), "varita": Color("#ff3058"), "estilo_vara": "maldita1"}
	else:
		ap = h.get(quien, {})
		if ap.is_empty():
			return
		var e: Dictionary = Mundo.ESCUELAS.get(ap.get("escuela", "E"), Mundo.ESCUELAS["E"])
		ro = e["color"]; ad = e["claro"]
	# 0.8.6 · de incógnito, en todas las cinemáticas los tuyos llevan la capa de viaje y la vara escondida
	if Juego.partida.get("incognito", false) and quien in ["heroe", "mentor", "amigo", "amigo2", "rival"]:
		extra = {"viajero": true}
	var tex: Texture2D
	if quien == "traidor" and extra.has("forma_final"):
		# v0.7.10 · el villano sin capucha tiene su propio dibujo
		tex = Arte.villano_final("magia" if pose in ["magia", "carga"] else "quieto", int(total * 3), int(extra["forma_final"]) == 2)
	else:
		tex = Arte.personaje(ap, ro, ad, pose, int(total * 3), extra)
	var w: float = tex.get_width() * esc
	var hh: float = tex.get_height() * esc
	var rect := Rect2(pie.x - w / 2, pie.y - hh, w, hh)
	if mira < 0:
		rect.size.x = -w
	draw_texture_rect(tex, rect, false, Color(1, 1, 1, a))

func _rayos(c: Vector2, largo: float, cant: int, col: Color, giro: float) -> void:
	for k in cant:
		var ang := TAU * k / cant + giro
		draw_line(c + Vector2(cos(ang), sin(ang)) * 10, c + Vector2(cos(ang), sin(ang)) * largo, col, 3.0 if k % 2 == 0 else 1.0)

func _cielo(w: float, hh: float, arriba: Color, abajo: Color) -> void:
	for k in 24:
		draw_rect(Rect2(0, hh * k / 24.0, w, hh / 24.0 + 1), arriba.lerp(abajo, k / 23.0))

func _confeti(w: float, hh: float) -> void:
	for k in 40:
		var r := RandomNumberGenerator.new()
		r.seed = k * 7
		var x := fmod(r.randf() * w + sin(total * 2 + k) * 10, w)
		var y := fmod(r.randf() * hh + total * (30 + r.randf() * 40), hh)
		var c: Color = [Color("#2f6fdf"), Color("#d33a3a"), Color("#e8b000"), Color.WHITE][k % 4]
		draw_rect(Rect2(x, y, 3, 4), c)

# ---------------------------------------------------------
# Dibujo de cada plano
# ---------------------------------------------------------
func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color("#07040e"))
	match planos[n][0]:
		"salon": _salon(w, hh)
		"emblema": _emblema(w, hh)
		"amigos": _amigos(w, hh)
		"anos": _anos(w, hh)
		"medalla": _medalla(w, hh)
		"entrenar": _entrenar(w, hh)
		"lluvia": _lluvia(w, hh)
		"trono": _trono(w, hh)
		"celda": _celda(w, hh)
		"estandartes": _estandartes(w, hh)
		"camino": _camino(w, hh)
		"fin": _fin(w, hh)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.55))
	var dur: float = dur_plano()
	var a: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(a, 0.0, 1.0)))

## El Salón del Consejo: ocho tronos; tú caminas al centro y uno se enciende
func _salon(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	_cielo(w, suelo, Color("#120c24"), Color("#2a2048"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a3050"))
	draw_rect(Rect2(w / 2 - 40, suelo, 80, hh - suelo), Color("#7a1e2a"))
	for k in 8:
		var x := w * (0.08 + 0.84 * k / 7.0)
		var alto := 70.0 if k in [3, 4] else 58.0
		var col := Color("#4a3a6a")
		var vacio := k == 6
		if vacio and t > 3.5:
			col = col.lerp(ORO, clamp((t - 3.5) / 1.0, 0.0, 1.0))
		draw_rect(Rect2(x - 14, suelo - alto, 28, alto), col)
		draw_rect(Rect2(x - 18, suelo - 26, 36, 6), col.darkened(0.3))
		if not vacio:
			# un Visionario encapuchado, de pie
			draw_colored_polygon(PackedVector2Array([Vector2(x - 10, suelo - 20), Vector2(x, suelo - 52), Vector2(x + 10, suelo - 20)]), Color("#1e1630"))
			draw_circle(Vector2(x, suelo - 50), 6, Color("#1e1630"))
			draw_rect(Rect2(x - 4, suelo - 51, 2, 2), Color("#bfe0ff"))
			draw_rect(Rect2(x + 2, suelo - 51, 2, 2), Color("#bfe0ff"))
		elif t > 3.5:
			_rayos(Vector2(x, suelo - alto / 2), 50, 10, Color(ORO, 0.3), total)
	var paso: float = clamp(t / 3.0, 0.0, 1.0)
	_persona("heroe", Vector2(w * 0.5, suelo + 40 - 30 * paso), 3.0, "camina" if paso < 1.0 else "quieto")

## Primer plano: el emblema dorado y tu cara iluminada
func _emblema(w: float, hh: float) -> void:
	var c := Vector2(w / 2, hh * 0.38)
	_rayos(c, 300, 22, Color(ORO, 0.2), total * 0.3)
	var ret := Arte.retrato(h, ropa, adorno, {"insignia": ORO})
	var rs := 4.0
	draw_texture_rect(ret, Rect2(c.x - 24 * rs - 70, c.y - 24 * rs + 20, 48 * rs, 48 * rs), false)
	var cor := Arte.corona(1)
	var crece: float = clamp((t - 0.8) / 1.0, 0.0, 1.0)
	var ce := 3.0 + 2.0 * (1.0 - crece)
	draw_circle(Vector2(c.x + 110, c.y), 46 * crece, Color(ORO, 0.25))
	draw_texture_rect(cor, Rect2(c.x + 110 - cor.get_width() * ce / 2, c.y - cor.get_height() * ce / 2 + sin(total * 2) * 3, cor.get_width() * ce, cor.get_height() * ce), false, Color(1, 1, 1, crece))
	if t < 0.5:
		draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 0.7 * (1.0 - t / 0.5)))

## Tus amigos y tu mentor, al atardecer
func _amigos(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#3a2a6a"), Color("#ff9a5a"))
	draw_circle(Vector2(w * 0.8, suelo - 10), 40, Color("#ffd27a", 0.8))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a3a2a"))
	var gente := ["mentor", "amigo", "heroe", "amigo2", "rival"]
	if Juego.partida.get("aliado", "amigo2") == "rival":
		gente = ["mentor", "amigo2", "amigo", "heroe", "rival"]
	for k in gente.size():
		var x := w * (0.16 + 0.17 * k)
		var salta := 0.0
		if gente[k] != "mentor":
			salta = abs(sin(total * 4 + k)) * 8
		var pose := "victoria" if gente[k] in ["heroe", "amigo"] else "quieto"
		_persona(gente[k], Vector2(x, suelo + 4 - salta), 2.6, pose, -1 if k > gente.find("heroe") else 1)
	_confeti(w, suelo)

## Años después: enseñas a los nuevos en el patio
func _anos(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#58a8f0"), Color("#e8f6ff"))
	draw_rect(Rect2(0, suelo - 70, w, 70), Color("#d8d0c0"))
	for k in 6:
		draw_rect(Rect2(k * w / 6 + 20, suelo - 50, 24, 50), Color("#5a6a5a"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#4a8a3a"))
	_persona("heroe", Vector2(w * 0.3, suelo + 6), 3.0, "magia" if int(total) % 3 == 0 else "quieto")
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for k in 4:
		var ap := {"genero": ["M", "F"][k % 2], "pelo": r.randi() % Mundo.PELOS.size(), "peinado": r.randi() % 4, "ojos": r.randi() % 3, "piel": r.randi() % Mundo.PIELES.size()}
		var tex := Arte.personaje(ap, ropa, adorno, "quieto", int(total * 3) + k)
		var x := w * (0.55 + 0.1 * k)
		var e := 1.8
		draw_texture_rect(tex, Rect2(x + tex.get_width() * e / 2, suelo + 6 - tex.get_height() * e, -tex.get_width() * e, tex.get_height() * e), false)
	draw_string(get_theme_default_font(), Vector2(0, 40), "Años después...", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color("#3a2a50", clamp(t / 1.0, 0.0, 1.0)))

## La medalla: un escenario con estandartes de las tres escuelas
func _medalla(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	_cielo(w, suelo, Color("#3a7ae0"), Color("#bfe6ff"))
	for k in 3:
		var ban := Arte.estandarte(["E", "W", "S"][k])
		draw_texture_rect(ban, Rect2(w * (0.25 + 0.25 * k) - 30, 20, 60, 84), false)
	draw_rect(Rect2(w * 0.25, suelo - 14, w * 0.5, 14), Color("#8a6a48"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#9a96a0"))
	_persona("mentor", Vector2(w * 0.4, suelo - 12), 2.6, "quieto", 1)
	_persona("heroe", Vector2(w * 0.58, suelo - 12), 2.6, "victoria" if t > 2.5 else "quieto", -1)
	if t > 2.0:
		var m := Vector2(w * 0.58, suelo - 62)
		draw_circle(m, 7, ORO)
		draw_circle(m, 4, ORO.lightened(0.4))
		_rayos(m, 30, 8, Color(ORO, 0.4), total)
	_confeti(w, suelo)

## Entrenando sol@ al amanecer
func _entrenar(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#1a1a4a"), Color("#ffb070"))
	draw_circle(Vector2(w * 0.5, suelo), 60, Color("#ffd27a", 0.7))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a3a2a"))
	# muñeco de práctica
	var mun := Arte.muneco(int(total * 4), int(total * 2) % 2 == 0)
	draw_texture_rect(mun, Rect2(w * 0.62, suelo - mun.get_height() * 2.6, mun.get_width() * 2.6, mun.get_height() * 2.6), false)
	var poses := ["golpe1", "golpe2", "quieto", "patada"]
	_persona("heroe", Vector2(w * 0.5, suelo + 4), 2.8, poses[int(total * 2.5) % poses.size()])

## Lluvia sobre las ruinas: el villano se va con tu amigo
func _lluvia(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#0a0a14"), Color("#2a2030"))
	for k in 6:
		var x := k * w / 6 + 20
		draw_rect(Rect2(x, suelo - 40 - (k % 3) * 20, 20, 40 + (k % 3) * 20), Color("#3a2a2a"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a1e20"))
	if tipo_final() == "hechizo":
		# 0.9.4 · las quince Magic Canes, rojas, giran en el cielo sobre las academias apagadas
		var c := Vector2(w * 0.5, hh * 0.22)
		for i in 15:
			var ang: float = TAU * i / 15.0 + total * 0.3
			var p := c + Vector2(cos(ang) * 150, sin(ang) * 26)
			draw_line(p + Vector2(0, 10), p + Vector2(0, -8), Color("#3a1a1a"), 2)
			draw_circle(p + Vector2(0, -9), 4, Color("#ff3058"))
			draw_circle(p + Vector2(0, -9), 9, Color("#ff3058", 0.25))
		draw_circle(c, 40 + 6 * sin(total * 3.0), Color("#ff3058", 0.15))
		_persona("heroe", Vector2(w * 0.3, suelo + 6), 3.0, "dolor")
	else:
		var lejos: float = clamp(t / 6.0, 0.0, 1.0)
		_persona("villano", Vector2(w * (0.7 + 0.25 * lejos), suelo - 4), 2.0, "quieto", 1, {}, 1.0 - lejos * 0.7)
		_persona("amigo", Vector2(w * (0.62 + 0.25 * lejos), suelo - 4), 2.0, "dolor", -1, {}, 1.0 - lejos * 0.7)
		_persona("heroe", Vector2(w * 0.28, suelo + 6), 3.0, "dolor")
	for k in 90:
		var r := RandomNumberGenerator.new()
		r.seed = k
		var x := fmod(r.randf() * w + total * 60, w)
		var y := fmod(r.randf() * hh + total * 420, hh)
		draw_line(Vector2(x, y), Vector2(x - 3, y + 12), Color(0.7, 0.75, 0.9, 0.4), 1.0)

## Un trono de sombra
func _trono(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#1a0008"), Color("#a01028"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#1a0e14"))
	var c := Vector2(w * 0.5, suelo)
	draw_rect(Rect2(c.x - 40, c.y - 130, 80, 130), Color("#2a1020"))
	draw_rect(Rect2(c.x - 50, c.y - 60, 100, 12), Color("#3a1428"))
	for k in 5:
		draw_rect(Rect2(c.x - 40 + k * 18, c.y - 142 + (k % 2) * 6, 8, 14), Color("#2a1020"))
	_rayos(Vector2(c.x, c.y - 100), 200, 14, Color("#ff3058", 0.15), -total * 0.3)
	if tipo_final() == "tirano":
		_persona("heroe", Vector2(c.x, c.y - 40), 3.0, "quieto", 1, {"capa": Color("#4a1030"), "corona": Color("#ff3058")})
		for k in 6:
			var ang := total * 0.8 + k * TAU / 6
			draw_line(Vector2(c.x, c.y - 70), Vector2(c.x, c.y - 70) + Vector2(cos(ang), sin(ang)) * 90, Color("#5a2a80", 0.6), 3.0)
	else:
		# 0.9.4 · en el trono está el villano verdadero (antes salía por error el de las ruinas)
		var tex := Arte.villano_final("quieto", int(total * 2), true)
		var s2 := tex.get_size() * 3.0
		draw_texture_rect(tex, Rect2(c.x - s2.x / 2, c.y - 40 - s2.y, s2.x, s2.y), false)
		for k in 15:
			var ang := total * 0.5 + k * TAU / 15
			var p := Vector2(c.x, c.y - 100) + Vector2(cos(ang) * 120, sin(ang) * 30)
			draw_circle(p, 4, Color("#ff3058"))
		if tipo_final() == "sombra":
			_persona("heroe", Vector2(c.x + 90, c.y + 4), 2.8, "quieto", -1, {"capa": Color("#4a1030")})

## Tu amigo, en una celda
func _celda(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	draw_rect(Rect2(0, 0, w, suelo), Color("#1a1420"))
	for k in 12:
		draw_rect(Rect2(k * w / 12, 0, 2, suelo), Color("#2a2230"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#14101a"))
	draw_rect(Rect2(w * 0.7, 30, 30, 20), Color("#3a3a6a"))
	_persona("amigo", Vector2(w * 0.5, suelo + 4), 3.0, "quieto", -1)
	if tipo_final() == "hechizo":
		_persona("mentor", Vector2(w * 0.42, suelo + 4), 3.0, "quieto", 1)
	for k in 7:
		draw_rect(Rect2(w * 0.32 + k * 22, 20, 5, suelo - 20), Color("#5a5060"))
	draw_rect(Rect2(w * 0.3, 20, 160, 6), Color("#5a5060"))

## Los estandartes de las academias, oscurecidos
func _estandartes(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#1a0008"), Color("#3a1020"))
	for k in 3:
		var ban := Arte.estandarte(["E", "W", "S"][k])
		var osc: float = clamp((t - 0.5 - k * 0.8) / 1.0, 0.0, 1.0)
		var x := w * (0.25 + 0.25 * k)
		draw_texture_rect(ban, Rect2(x - 46, 40 + osc * 20, 92, 128), false, Color(1, 1, 1, 1).lerp(Color(0.3, 0.1, 0.15), osc))
	_rayos(Vector2(w / 2, hh * 0.4), 300, 12, Color("#ff3058", 0.1), total * 0.2)

## Caminando sol@ por un camino al atardecer
func _camino(w: float, hh: float) -> void:
	var suelo := hh * 0.74
	_cielo(w, suelo, Color("#2a1a4a"), Color("#e06a40"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a2a20"))
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.45, suelo), Vector2(w * 0.55, suelo), Vector2(w, hh), Vector2(0, hh)]), Color("#6a5038"))
	_persona("heroe", Vector2(w * (0.3 + 0.03 * t), suelo + 20), 2.6, "camina")

## Cartel final con el nombre del final
func _fin(w: float, hh: float) -> void:
	var c := Vector2(w / 2, hh * 0.3)
	var oscuro := tipo_final() in ["sombra", "tirano", "sinbando"]  # la redención no es oscura
	var col := Color("#ff4060") if oscuro else ORO
	_rayos(c, 300, 20, Color(col, 0.15), total * 0.2)
	var f := get_theme_default_font()
	var a: float = clamp(t / 0.8, 0.0, 1.0)
	draw_string_outline(f, Vector2(0, c.y), Historia.f(fin[0]), HORIZONTAL_ALIGNMENT_CENTER, w, 34, 10, Color("#140f24", a))
	draw_string(f, Vector2(0, c.y), Historia.f(fin[0]), HORIZONTAL_ALIGNMENT_CENTER, w, 34, Color(col.lightened(0.2), a))
	var cierre := "CONTINUARÁ..." if tipo_final() in ["derrota", "hechizo"] else "FIN"
	draw_string(f, Vector2(0, c.y + 40), cierre, HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, a * 0.8))
	_persona("heroe", Vector2(w / 2, hh * 0.7), 2.2, "victoria" if not oscuro else "quieto")
