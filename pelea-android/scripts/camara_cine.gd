extends "res://scripts/epilogo.gd"
## Cinemática de la cámara de las 15 Magic Canes.
## Mientras el Consejo te recibe tras la primera prueba, el villano verdadero (encapuchado)
## abre el último sello con la sangre de tu amigo, pelea con el Visionario que defiende
## la cámara y huye con las varas.
## Usa las mismas ayudas que la cinemática del final (epilogo.gd).

const MORADO := Color("#a040ff")
const MORADO_OSCURO := Color("#3a1060")
const ORO_LUZ := Color("#ffd65a")
const PIEDRA := Color("#2a2438")
const PIEDRA_CLARA := Color("#463c5a")

var es_custodio := false   # ¿el traidor es el propio Gran Custodio?

func _ready() -> void:
	Juego.asegurar_traidor()
	es_custodio = Juego.traidor_es_custodio()
	super._ready()
	Sonido.musica("camara")

func _planos() -> Array:
	var confio: String
	if es_custodio:
		confio = "{DEF}: «¿Tú? ¡Eres el Gran Custodio! Juraste protegerlas con tu vida. Juraste respetar el tratado... y yo confiaba en ti.»"
	else:
		confio = "{DEF}: «¿Tú? Te dejé estudiarlas durante años porque eras mi compañer{OT} del Consejo. Juraste respetar el tratado... y yo confiaba en ti.»"
	var r := [
		["ceremonia", 6.5, "Esa noche, el Consejo te recibe en su Salón. Ocho asientos de piedra rodean el círculo del tratado... y uno de ellos está vacío."],
		["alarma", 6.0, "De pronto, la campana de la torre suena sola. Todos los Visionarios se ponen de pie." + (" Tu Magic Cane tiembla en tu mano." if h.get("vara", -1) >= 0 else "")],
		["noche", 5.5, "Bajo la torre más alta está la cámara de las quince Magic Canes. Alguien ya ha entrado."],
		["sellos", 6.5, "Una figura encapuchada cruza los sellos uno a uno. Los conoce todos... como si los hubiera estudiado durante años."],
		["sangre", 7.0, "El último sello no se abre con magia. El encapuchado saca un frasco pequeño... y deja caer una sola gota de sangre."],
		["descubre", 6.0, "{DEF}, " + ("Visionari{ODEF} Divin{ODEF}" if es_custodio else "{DPUESTO}") + ", sale corriendo del Salón y baja con una lámpara."],
		["confiaba", 7.0, confio],
		["motivos", 5.0, "El encapuchado no se quita la capucha. Solo dice: «Tengo mis motivos.»"],
		["duelo", 6.5, "Las dos magias chocan en el centro de la cámara. La torre entera tiembla."],
		["cae", 6.0, "La magia del encapuchado es distinta: oscura, retorcida... prohibida. {DEF} cae."],
		["huye", 7.0, "Las quince Magic Canes se apagan, envueltas en cadenas moradas. El encapuchado desaparece con ellas."],
		["tarde", 7.0, "Cuando llegan los demás Visionarios, solo encuentran a {DEF} herid{ODEF} y los pedestales vacíos."],
	]
	for p in r:
		p[2] = Historia.f(p[2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	match planos[n][0]:
		"alarma":
			sacudida = 0.2
			Sonido.repetir("campana", 3, 2.6)
			Sonido.repetir("alarma", 4, 1.2)
		"sangre":
			Sonido.tocar("gota", 1.0)
			get_tree().create_timer(3.5).timeout.connect(func(): if is_instance_valid(self) and n < planos.size() and planos[n][0] == "sangre": Sonido.tocar("sello", 1.0))
		"sellos": Sonido.tocar("magia", 0.5)
		"descubre": Sonido.tocar("aire", 0.6)
		"motivos": Sonido.tocar("poder", 0.6)
		"duelo":
			sacudida = 0.5
			Sonido.tocar("ko", 0.6)
		"cae":
			sacudida = 0.4
			Sonido.tocar("golpe", 0.8)
		"huye":
			Sonido.tocar("cadenas", 1.0)
			Sonido.tocar("poder", 0.8)
		"tarde": Sonido.tocar("alarma", 0.4)

func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color("#07040e"))
	match planos[n][0]:
		"ceremonia": _ceremonia(w, hh, false)
		"alarma": _ceremonia(w, hh, true)
		"sangre": _sangre(w, hh)
		"noche": _noche(w, hh)
		"sellos": _sellos(w, hh)
		"descubre": _descubre(w, hh)
		"confiaba": _confiaba(w, hh)
		"motivos": _motivos(w, hh)
		"duelo": _duelo(w, hh)
		"cae": _cae(w, hh)
		"huye": _huye(w, hh)
		"tarde": _tarde(w, hh)
	draw_set_transform(Vector2.ZERO)
	# bandas de cine
	draw_rect(Rect2(0, 0, w, 14), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.6))
	var dur: float = dur_plano()
	var a: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(a, 0.0, 1.0)))

# ---------------------------------------------------------
# Ayudas
# ---------------------------------------------------------
func _traidor(pie: Vector2, esc: float, pose := "quieto", mira := 1, a := 1.0) -> void:
	_persona("traidor", pie, esc, pose, mira, {"capucha": Color("#241430"), "mascara": Color("#140c18"), "capa": Color("#1a0c24"), "varita": EX_TRAIDOR["varita"], "estilo_vara": "prohibida"}, a)

func _defensor(pie: Vector2, esc: float, pose := "quieto", mira := -1, a := 1.0) -> void:
	_persona("defensor", pie, esc, pose, mira, {"varita": EX_DEFENSOR["varita"], "estilo_vara": "visionario", "insignia": Color("#ffd700")}, a)

## La cámara: piedra, arcos y el suelo con el círculo del tratado
func _sala(w: float, hh: float, luz: float) -> float:
	var suelo := hh * 0.7
	_cielo(w, suelo, Color("#0c0816"), PIEDRA.darkened(0.3))
	for k in 5:
		var x := w * (0.1 + k * 0.2)
		draw_rect(Rect2(x - 14, 20, 28, suelo - 20), PIEDRA_CLARA.darkened(0.2))
		draw_rect(Rect2(x - 18, 20, 36, 10), PIEDRA_CLARA)
		draw_arc(Vector2(x + w * 0.1, suelo - 120), w * 0.1 - 14, PI, TAU, 16, PIEDRA_CLARA.darkened(0.35), 6)
	draw_rect(Rect2(0, suelo, w, hh - suelo), PIEDRA.darkened(0.15))
	draw_line(Vector2(0, suelo), Vector2(w, suelo), PIEDRA_CLARA, 2)
	draw_arc(Vector2(w / 2, suelo + 26), 150, 0, TAU, 48, Color(ORO_LUZ, 0.12 + 0.1 * luz), 2)
	return suelo

## Los quince pedestales con sus varas. "apagadas" va de 0 (brillan) a 1 (apagadas)
func _pedestales(w: float, suelo: float, apagadas: float, levantan: float = 0.0, hacia := Vector2.ZERO) -> void:
	for k in 15:
		var x := w * 0.12 + k * (w * 0.76 / 14.0)
		var y: float = suelo - 6 - abs(k - 7) * 2.0
		draw_rect(Rect2(x - 7, y - 18, 14, 18), PIEDRA_CLARA)
		draw_rect(Rect2(x - 9, y - 21, 18, 4), PIEDRA_CLARA.lightened(0.15))
		var col := Color(Mundo.VARAS[k][6])
		var base := Vector2(x, y - 24)
		var p := base.lerp(hacia, clamp(levantan * 1.2 - k * 0.012, 0.0, 1.0)) if levantan > 0 else base
		var brillo: float = 1.0 - apagadas
		draw_circle(p + Vector2(0, -12), 10, Color(col, 0.18 * brillo))
		draw_line(p, p + Vector2(0, -22), col.darkened(0.4 + 0.4 * apagadas), 3)
		draw_circle(p + Vector2(0, -23), 3, col.lerp(Color("#302838"), apagadas))
		if apagadas > 0.3:
			# cadenas moradas alrededor de la vara
			for c in 3:
				var yy := p.y - 6 - c * 6
				draw_line(Vector2(p.x - 5, yy), Vector2(p.x + 5, yy - 3), Color(MORADO, apagadas), 2)

func _chispas(c: Vector2, col: Color, cant: int, radio: float, semilla: int) -> void:
	for k in cant:
		var rr := RandomNumberGenerator.new()
		rr.seed = semilla * 31 + k
		var ang := rr.randf() * TAU + total * (1.5 + rr.randf())
		var u := fmod(total * (0.8 + rr.randf()) + rr.randf(), 1.0)
		var p := c + Vector2(cos(ang), sin(ang)) * radio * u
		draw_rect(Rect2(p.x - 1.5, p.y - 1.5, 3, 3), Color(col, 1.0 - u))

# ---------------------------------------------------------
# Planos
# ---------------------------------------------------------
func _noche(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#05030c"), Color("#1a1430"))
	for k in 50:
		var rr := RandomNumberGenerator.new()
		rr.seed = k * 13
		var bri := 0.5 + 0.5 * sin(total * 2 + k)
		draw_rect(Rect2(rr.randf() * w, rr.randf() * hh * 0.6, 2, 2), Color(1, 1, 1, 0.3 + 0.5 * bri))
	draw_circle(Vector2(w * 0.82, 60), 22, Color("#f0ecd8"))
	draw_circle(Vector2(w * 0.82 + 8, 55), 20, Color("#05030c"))
	var suelo := hh * 0.74
	# la academia: tres torres y la más alta en el centro
	var cam: float = 1.0 + clamp(t / 6.0, 0.0, 1.0) * 0.12
	var cx := w / 2
	for tw in [[-150, 120, 40], [150, 110, 40], [0, 220, 56]]:
		var x: float = cx + tw[0] * cam
		var alto: float = tw[1] * cam
		var ancho: float = tw[2] * cam
		draw_rect(Rect2(x - ancho / 2, suelo - alto, ancho, alto), Color("#151024"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho / 2 - 6, suelo - alto), Vector2(x, suelo - alto - 40 * cam), Vector2(x + ancho / 2 + 6, suelo - alto)]), Color("#100c1c"))
		draw_rect(Rect2(x - 4, suelo - alto + 30, 8, 12), Color("#ffd65a", 0.5))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#0c0818"))
	# bajo la torre: la cámara brilla
	var pulso := 0.5 + 0.5 * sin(total * 2.5)
	draw_circle(Vector2(cx, suelo + 18), 46, Color(ORO_LUZ, 0.12 + 0.08 * pulso))
	draw_rect(Rect2(cx - 20, suelo + 6, 40, 18), Color(ORO_LUZ, 0.35 + 0.2 * pulso))
	# una sombra se desliza hacia la puerta
	var u: float = clamp((t - 2.0) / 3.0, 0.0, 1.0)
	_traidor(Vector2(lerp(cx - 230, cx - 40, u), suelo + 4), 1.6, "camina" if u < 1 else "quieto", 1)

func _sellos(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 1.0)
	_pedestales(w, suelo, 0.0)
	# los sellos: círculos de luz que se rompen a su paso
	var u: float = clamp(t / 5.5, 0.0, 1.0)
	for k in 5:
		var x := w * (0.12 + k * 0.17)
		var roto: bool = u > (k + 0.5) / 5.5
		if roto:
			var v: float = clamp((u - (k + 0.5) / 5.5) * 6.0, 0.0, 1.0)
			for s in 8:
				var ang := TAU * s / 8.0
				draw_rect(Rect2(x + cos(ang) * 30 * v - 2, suelo - 60 + sin(ang) * 30 * v - 2, 4, 4), Color(ORO_LUZ, 1.0 - v))
		else:
			draw_arc(Vector2(x, suelo - 60), 26, 0, TAU, 24, Color(ORO_LUZ, 0.7), 3)
			draw_arc(Vector2(x, suelo - 60), 18, total, total + PI * 1.4, 12, Color(ORO_LUZ, 0.5), 2)
	_traidor(Vector2(lerp(-20.0, w * 0.82, u), suelo + 6), 2.8, "camina", 1)
	draw_circle(Vector2(lerp(-20.0, w * 0.82, u) + 30, suelo - 50), 6, Color(MORADO, 0.6))

func _descubre(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.6)
	_pedestales(w, suelo, 0.1)
	_traidor(Vector2(w * 0.32, suelo + 6), 3.0, "quieto", -1 if t < 2.5 else 1)
	var u: float = clamp(t / 2.5, 0.0, 1.0)
	var x: float = lerp(w + 40, w * 0.72, u)
	# la luz de la lámpara
	draw_circle(Vector2(x - 20, suelo - 30), 70, Color(ORO_LUZ, 0.10))
	draw_circle(Vector2(x - 20, suelo - 30), 36, Color(ORO_LUZ, 0.12))
	_defensor(Vector2(x, suelo + 6), 3.0, "camina" if u < 1 else "quieto", -1)
	if t > 2.6:
		# ¡!
		draw_string(ThemeDB.fallback_font, Vector2(x - 10, suelo - 130), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("#ffe38a"))

func _confiaba(w: float, hh: float) -> void:
	# primer plano: el rostro del Visionario, dolido
	_cielo(w, hh, Color("#100c1a"), Color("#2a2034"))
	draw_circle(Vector2(w * 0.35, hh * 0.45), 160, Color(ORO_LUZ, 0.06))
	var ap: Dictionary = h.get("defensor", {})
	var e: Dictionary = Mundo.ESCUELAS.get(ap.get("escuela", "E"), Mundo.ESCUELAS["E"])
	var ret: Texture2D = Arte.retrato(ap, e["color"], e["claro"], {"insignia": Color("#ffd700"), "expr": "triste" if t > 3.0 else "sorpresa"})
	var lado := hh * 0.62
	draw_texture_rect(ret, Rect2(w * 0.35 - lado / 2, hh * 0.08 + sin(total * 1.5) * 2, lado, lado), false)
	# al otro lado, la silueta encapuchada
	_traidor(Vector2(w * 0.78, hh * 0.78), 3.0, "quieto", -1, 0.9)

func _motivos(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#08040c"), Color("#1a0a24"))
	var u: float = clamp(t / 3.0, 0.0, 1.0)
	var lado: float = hh * (0.62 + 0.12 * u)
	var ap: Dictionary = h.get("traidor", {})
	var ret: Texture2D = Arte.retrato(ap, Color("#2a1838"), Color("#8040c0"), {"capucha": Color("#241430"), "mascara": Color("#140c18")})
	# una luz morada detrás: se ve la silueta de la capucha
	for k in 4:
		draw_circle(Vector2(w / 2, hh * 0.42), lado * (0.75 - k * 0.12), Color(MORADO, 0.07 + 0.03 * k + 0.03 * sin(total * 3)))
	draw_texture_rect(ret, Rect2(w / 2 - lado / 2, hh * 0.42 - lado / 2, lado, lado), false, Color(1.35, 1.25, 1.45))
	# los ojos rojos brillan
	var brillo := 0.5 + 0.5 * sin(total * 4)
	for ox in [-0.094, 0.094]:
		var ojo := Vector2(w / 2 + lado * ox, hh * 0.42 - lado * 0.06)
		draw_circle(ojo, lado * 0.07, Color("#ff3050", 0.25 * brillo))
		draw_circle(ojo, lado * 0.035, Color("#ff6070", 0.5 * brillo))

const EX_TRAIDOR := {"varita": Color("#a040ff"), "estilo_vara": "prohibida"}
const EX_DEFENSOR := {"varita": Color("#ffe890"), "estilo_vara": "visionario"}

## La punta de la varita de quien está en "pie", con escala "esc", mirando a "mira"
func _punta(pie: Vector2, esc: float, mira: int, ex: Dictionary) -> Vector2:
	var o := Arte.punta_varita(ex, "magia")
	return pie + Vector2(o.x * mira, o.y) * esc

## Un haz de magia que nace en la varita: brillo en la punta, cuerpo ondulado y un núcleo blanco
func _haz(desde: Vector2, hasta: Vector2, col: Color, grueso: float) -> void:
	var dir := (hasta - desde)
	var largo := dir.length()
	if largo < 2.0:
		return
	var n := dir / largo
	var lado := Vector2(-n.y, n.x)
	var tramos := int(largo / 10.0) + 2
	var capas := [[grueso * 2.2, Color(col, 0.18)], [grueso * 1.4, Color(col, 0.45)], [grueso * 0.8, col.lightened(0.3)], [grueso * 0.3, Color.WHITE]]
	for c in capas:
		var pts := PackedVector2Array()
		for i in tramos + 1:
			var u := float(i) / tramos
			# la onda es pequeña junto a la varita y crece hacia el choque
			var onda := sin(u * 14.0 - total * 18.0) * grueso * 0.25 * u
			pts.append(desde + dir * u + lado * onda)
		draw_polyline(pts, c[1], c[0], true)
	# destello en la punta de la varita
	var pulso := 1.0 + sin(total * 22.0) * 0.2
	draw_circle(desde, grueso * 1.3 * pulso, Color(col, 0.35))
	draw_circle(desde, grueso * 0.7 * pulso, col.lightened(0.5))
	draw_circle(desde, grueso * 0.35, Color.WHITE)

func _duelo(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.3)
	_pedestales(w, suelo, 0.3)
	var xa := w * 0.24
	var xb := w * 0.76
	_traidor(Vector2(xa, suelo + 6), 3.0, "magia", 1)
	_defensor(Vector2(xb, suelo + 6), 3.0, "magia", -1)
	# los dos rayos se encuentran en un punto que se mueve
	var choque := Vector2(w / 2 + sin(total * 3.0) * 40, suelo - 40)
	var ya := _punta(Vector2(xa, suelo + 6), 3.0, 1, EX_TRAIDOR)
	var yb := _punta(Vector2(xb, suelo + 6), 3.0, -1, EX_DEFENSOR)
	choque.y = lerp(ya.y, yb.y, 0.5) + sin(total * 5.0) * 4.0
	_haz(ya, choque, MORADO, 9.0)
	_haz(yb, choque, ORO_LUZ, 9.0)
	# el choque: anillos que se abren y un centro que tiembla
	for r in 3:
		var fase := fmod(total * 1.6 + r / 3.0, 1.0)
		draw_arc(choque, 10 + fase * 50, 0, TAU, 40, Color(1, 1, 1, 0.5 * (1.0 - fase)), 2.0)
	draw_circle(choque, 18 + sin(total * 20) * 4, Color(1, 1, 1, 0.8))
	draw_circle(choque, 30, Color(MORADO.lerp(ORO_LUZ, 0.5 + 0.5 * sin(total * 3)), 0.25))
	_chispas(choque, Color.WHITE, 30, 90, 3)
	_chispas(choque, MORADO, 16, 70, 5)
	if fmod(total, 0.9) < 0.08:
		draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 0.35))
		sacudida = max(sacudida, 0.25)

func _cae(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.1)
	_pedestales(w, suelo, 0.5)
	var xa := w * 0.24
	# 0.9.0 · el rayo llega hasta el defensor, le da, y luego se apaga
	var u: float = clamp(t / 1.9, 0.0, 1.0)
	var apaga: float = clamp((t - 2.1) / 0.4, 0.0, 1.0)
	_traidor(Vector2(xa, suelo + 6), 3.0, "magia" if apaga < 1.0 else "quieto", 1)
	var desde := _punta(Vector2(xa, suelo + 6), 3.0, 1, EX_TRAIDOR)
	var blanco := Vector2(w * 0.76 - 6, desde.y)
	var punta := desde.lerp(blanco, u)
	if apaga < 1.0:
		_haz(desde, punta, Color(MORADO, 1.0 - apaga), 11.0 * (1.0 - apaga * 0.7))
		_chispas(punta, MORADO, 24, 60, 7)
	# el impacto: un estallido sobre el defensor
	if t > 1.9 and t < 2.6:
		var e: float = (t - 1.9) / 0.7
		draw_circle(blanco, 10 + e * 50, Color(MORADO, 0.6 * (1.0 - e)))
		draw_arc(blanco, 14 + e * 70, 0, TAU, 32, Color(1, 1, 1, 0.8 * (1.0 - e)), 3)
	var dx: float = 30.0 * clamp((t - 1.9) / 0.4, 0.0, 1.0)
	_defensor(Vector2(w * 0.76 + dx, suelo + 6), 3.0, "dolor" if t < 2.3 else "suelo", -1)
	if t > 1.9 and t < 2.1:
		draw_rect(Rect2(0, 0, w, hh), Color(MORADO, 0.4))
		sacudida = max(sacudida, 0.3)

func _huye(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.0)
	var centro := Vector2(w * 0.42, suelo - 70)
	var u: float = clamp((t - 0.6) / 3.2, 0.0, 1.0)
	_pedestales(w, suelo, min(1.0, t / 1.2), u, centro)
	var fuera: float = clamp((t - 4.4) / 0.8, 0.0, 1.0)
	_traidor(Vector2(w * 0.42, suelo + 6), 3.0, "magia", 1, 1.0 - fuera)
	# remolino de cadenas moradas
	for k in 10:
		var ang := TAU * k / 10.0 + total * 2.4
		var r := 40.0 + 30.0 * u
		draw_line(centro + Vector2(cos(ang), sin(ang)) * r, centro + Vector2(cos(ang + 0.5), sin(ang + 0.5)) * (r + 12), Color(MORADO, 0.8 * (1.0 - fuera)), 3)
	if fuera > 0:
		draw_circle(centro, 80 * fuera + 10, Color(MORADO, 0.5 * (1.0 - fuera)))
		draw_rect(Rect2(0, 0, w, hh), Color(MORADO, 0.35 * (1.0 - fuera)))
	_defensor(Vector2(w * 0.8, suelo + 6), 3.0, "suelo", -1)

func _tarde(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.0)
	# los pedestales vacíos
	for k in 15:
		var x := w * 0.12 + k * (w * 0.76 / 14.0)
		var y: float = suelo - 6 - abs(k - 7) * 2.0
		draw_rect(Rect2(x - 7, y - 18, 14, 18), PIEDRA_CLARA)
		draw_rect(Rect2(x - 9, y - 21, 18, 4), PIEDRA_CLARA.lightened(0.15))
	_defensor(Vector2(w * 0.5, suelo + 6), 3.0, "suelo", -1)
	# llegan los demás Visionarios con lámparas, en silueta
	var u: float = clamp(t / 3.0, 0.0, 1.0)
	for k in 4:
		var lado := -1 if k < 2 else 1
		var x: float = lerp(w * 0.5 + lado * (w * 0.6), w * 0.5 + lado * (70 + (k % 2) * 60), u)
		var y := suelo + 6
		draw_circle(Vector2(x, y - 50), 30, Color(ORO_LUZ, 0.10))
		draw_rect(Rect2(x - 9, y - 54, 18, 54), Color("#1a1428"))
		draw_circle(Vector2(x, y - 62), 9, Color("#1a1428"))
		draw_rect(Rect2(x - 12, y - 24, 24, 24), Color("#1a1428"))
		draw_circle(Vector2(x + 12 * -lado, y - 40), 4, ORO_LUZ)

# ---------------------------------------------------------
# 0.7.4 · La ceremonia, la alarma y la sangre del último sello
# ---------------------------------------------------------
## Un Visionario en silueta: túnica larga, capucha y un borde dorado
func _silueta(pie: Vector2, esc: float, col: Color, borde: Color) -> void:
	var w := 11.0 * esc
	var alto := 30.0 * esc
	draw_colored_polygon(PackedVector2Array([Vector2(pie.x - w, pie.y), Vector2(pie.x - w * 0.55, pie.y - alto), Vector2(pie.x + w * 0.55, pie.y - alto), Vector2(pie.x + w, pie.y)]), col)
	# capucha y la cara en sombra
	draw_circle(Vector2(pie.x, pie.y - alto - 4 * esc), 7.0 * esc, col)
	draw_circle(Vector2(pie.x, pie.y - alto - 3 * esc), 4.0 * esc, Color("#f0d8b8", 0.55))
	draw_circle(Vector2(pie.x, pie.y - alto - 3 * esc), 4.0 * esc, Color(col, 0.45))
	draw_line(Vector2(pie.x, pie.y - alto + 2), Vector2(pie.x, pie.y - 2), borde, max(1.0, esc * 0.8))
	draw_line(Vector2(pie.x - w, pie.y - 1), Vector2(pie.x + w, pie.y - 1), borde, max(1.0, esc * 0.8))
	# la insignia de Visionario
	draw_circle(Vector2(pie.x, pie.y - alto * 0.7), 2.0 * esc, borde)

## El Salón del Consejo: ocho asientos en arco, uno vacío; tú en el centro. Con "alarma", luz roja.
func _ceremonia(w: float, hh: float, alarma: bool) -> void:
	_cielo(w, hh, Color("#0e0a1a"), Color("#2a2240"))
	var suelo := hh * 0.6
	# ventanales altos con la luz de la luna
	for k in 3:
		var x := w * (0.25 + k * 0.25)
		draw_rect(Rect2(x - 20, 40, 40, 70), Color("#243060"))
		draw_circle(Vector2(x, 40), 20, Color("#243060"))
		draw_rect(Rect2(x - 1, 22, 2, 88), Color("#0e0a1a"))
		draw_rect(Rect2(x - 20, 70, 40, 2), Color("#0e0a1a"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#1a1428"))
	draw_line(Vector2(0, suelo), Vector2(w, suelo), Color("#463c5a"), 2)
	# el círculo del tratado en el suelo
	var cx := w / 2
	draw_arc(Vector2(cx, suelo + 24), 110, 0, TAU, 48, Color(ORO_LUZ, 0.35), 2)
	draw_arc(Vector2(cx, suelo + 24), 92, 0, TAU, 48, Color(ORO_LUZ, 0.18), 1)
	# los ocho asientos: el vacío es el quinto
	var vacio := 5
	var levanta: float = clamp(t / 0.8, 0.0, 1.0) if alarma else 0.0
	for k in 8:
		var ang: float = PI * (0.08 + 0.84 * k / 7.0)
		var x: float = cx - cos(ang) * w * 0.42
		var y: float = suelo - sin(ang) * 26
		var esc: float = 1.3 + 0.25 * sin(ang)
		# respaldo de piedra
		draw_rect(Rect2(x - 12 * esc, y - 46 * esc, 24 * esc, 46 * esc), Color("#3a3050"))
		draw_rect(Rect2(x - 14 * esc, y - 50 * esc, 28 * esc, 6 * esc), Color("#544870"))
		if k == vacio:
			# el asiento vacío: un haz de luz fría cae sobre la piedra
			var lz: float = 0.10 + 0.05 * sin(total * 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 0), Vector2(x + 6, 0), Vector2(x + 18 * esc, y), Vector2(x - 18 * esc, y)]), Color("#8fb0ff", lz))
			draw_rect(Rect2(x - 10 * esc, y - 42 * esc, 20 * esc, 40 * esc), Color("#8fb0ff", lz))
			continue
		var col := Color("#6a5890")
		_silueta(Vector2(x, y + 2 - levanta * 10 * esc), esc, col, Color("#ffd65a", 0.9))
	# tú, en el centro del círculo
	var pie := Vector2(cx, suelo + 46)
	_persona("heroe", pie, 2.4, "quieto", 1)
	if alarma:
		# la luz roja de la alarma late sobre todo el salón
		var pulso: float = 0.5 + 0.5 * sin(total * 9.0)
		draw_rect(Rect2(0, 0, w, hh), Color("#ff2030", 0.10 + 0.14 * pulso))
		# la campana que se mueve, arriba
		var bc := Vector2(cx, 24)
		var giro := sin(total * 10.0) * 0.5
		var bp := bc + Vector2(sin(giro), cos(giro)) * 22
		draw_line(bc, bp, Color("#c8b070"), 2)
		draw_circle(bp, 10, Color("#c8b070"))
		for r in 3:
			var fase := fmod(total * 1.8 + r / 3.0, 1.0)
			draw_arc(bp, 14 + fase * 40, 0, TAU, 24, Color("#ffe38a", 0.5 * (1.0 - fase)), 2)
		# tu Magic Cane tiembla y brilla
		if h.get("vara", -1) >= 0:
			var vc := Color(Mundo.VARAS[h["vara"]][6])
			var c := pie + Vector2(16 + randf_range(-2, 2), -60 + randf_range(-2, 2))
			draw_circle(c, 18 + 4 * pulso, Color(vc, 0.25))
			_chispas(c, vc, 12, 30, 11)

## El último sello: una puerta redonda roja; el encapuchado deja caer una gota del frasco y se abre
func _sangre(w: float, hh: float) -> void:
	var suelo := _sala(w, hh, 0.4)
	var sc := Vector2(w * 0.62, suelo - 80)
	var abre: float = clamp((t - 3.6) / 1.6, 0.0, 1.0)
	# la puerta del sello
	draw_circle(sc, 74, Color("#1a0c14"))
	draw_arc(sc, 70, 0, TAU, 48, Color("#c02848", 0.9 - 0.6 * abre), 5)
	draw_arc(sc, 54, total * 0.6, total * 0.6 + TAU * 0.8, 32, Color("#ff6070", 0.6 - 0.4 * abre), 3)
	for k in 6:
		var ang := TAU * k / 6.0 + total * 0.3
		draw_line(sc + Vector2(cos(ang), sin(ang)) * 30, sc + Vector2(cos(ang), sin(ang)) * 52, Color("#ff6070", 0.6 - 0.4 * abre), 2)
	if abre > 0:
		# grietas de luz y la puerta que se abre
		for k in 8:
			var ang := TAU * k / 8.0 + 0.3
			draw_line(sc, sc + Vector2(cos(ang), sin(ang)) * 74 * abre, Color("#ffd0d8", 0.9), 2)
		draw_circle(sc, 60 * abre, Color(ORO_LUZ, 0.4 * abre))
		draw_circle(sc, 30 * abre, Color(1, 1, 1, 0.6 * abre))
	# el encapuchado, delante, con el brazo alzado
	var pie := Vector2(w * 0.34, suelo + 6)
	_traidor(pie, 3.0, "magia", 1)
	# el frasco y la gota
	var frasco := pie + Vector2(30, -64)
	draw_rect(Rect2(frasco.x - 5, frasco.y - 10, 10, 14), Color("#c8e0f0", 0.6))
	draw_rect(Rect2(frasco.x - 3, frasco.y - 13, 6, 3), Color("#806040"))
	draw_rect(Rect2(frasco.x - 4, frasco.y - 2, 8, 6), Color("#c02848"))
	var cae: float = clamp((t - 1.4) / 1.8, 0.0, 1.0)
	if cae > 0 and cae < 1:
		var g := frasco.lerp(sc + Vector2(-60, 40), cae)
		g.y -= sin(cae * PI) * 30
		draw_circle(g, 4, Color("#ff2040"))
		draw_circle(g, 2, Color("#ff90a0"))
	if cae >= 1 and abre < 0.2:
		draw_circle(sc + Vector2(-60, 40), 10 + 30 * (t - 3.2), Color("#ff2040", 0.5))
		sacudida = max(sacudida, 0.15)
	if t > 3.5 and t < 3.7:
		draw_rect(Rect2(0, 0, w, hh), Color("#ff2040", 0.35))
