extends "res://scripts/epilogo.gd"
## Cinemática de la Magic Cane: a los 10 años, una vara baja del cielo,
## te cuenta su historia y te elige. Solo sale si naciste con 3 líneas.
## Usa las mismas ayudas que la cinemática del final (epilogo.gd).

var vara: Array = []
var col_vara := Color.WHITE
var tex_deidad: Texture2D

func _ready() -> void:
	vara = Mundo.VARAS[Juego.heroe["vara"]]
	col_vara = Color(vara[6])
	tex_deidad = Arte.deidad(col_vara)
	super._ready()
	Sonido.musica("vara%d" % Juego.heroe["vara"])

func _planos() -> Array:
	var historia: String = Mundo.HISTORIAS_VARA[Juego.heroe["vara"]]
	var r := [
		["noche", 6.0, "Tienes 10 años. Una noche sin viento, te despiertas sin saber por qué. " + {"Noble": "Toda la mansión duerme.", "Clase normal": "Toda la ciudad duerme."}.get(Juego.heroe.get("clase", ""), "Todo el pueblo duerme.")],
		# la vara estaba guardada en la cámara de las quince: rompe su sello y sale a buscarte
		["sello", 7.0, "Esa misma noche, lejos de allí, en la cámara sellada bajo la torre más alta, una de las quince Magic Canes empieza a temblar. Su sello se rompe."],
		["vuela", 7.0, "La vara atraviesa el techo y cruza el cielo. Detrás de ella, una pequeña luz la sigue: el Gran Custodio, el guardián de las quince."],
		["estrella", 6.0, "La luz baja del cielo, despacio, y se posa en " + {"Noble": "el jardín de tu mansión.", "Clase normal": "el patio de tu edificio."}.get(Juego.heroe.get("clase", ""), "el patio de tu casa.")],
		# a ti no se presenta del todo: solo una sombra, unos ojos y una voz
		["susurro", 7.0, "Algo enorme te mira desde dentro de la luz. Una voz tranquila llena la noche: \"Todavía no necesitas saber mi nombre. Solo que llevo mucho tiempo esperándote.\""],
		# al jugador sí: su pasado, como un recuerdo antiguo
		["leyenda", 5.0, "Lo que la voz no te contó es su leyenda."],
		["pasado", 10.0, historia],
		["nacimiento", 6.5, "Así nació la %s. Y dentro de ella despertó %s, que desde entonces busca a quien la merezca." % [vara[0], vara[1]]],
		["eleccion", 7.0, "La vara no espera a que la elijas: te elige ella a ti. Por ahora, solo sientes su calor."],
		["manana", 7.0, "Al amanecer, la vara duerme a tu lado. En el camino, una figura con el manto de los Visionarios mira tu casa en silencio... y se marcha."],
	]
	for k in r.size():
		r[k][2] = Historia.f(r[k][2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	match planos[n][0]:
		"estrella": Sonido.tocar("magia", 0.6)
		"sello":
			Sonido.tocar("cristal", 0.7)
		"vuela": Sonido.tocar("aire", 0.7)
		"susurro":
			Sonido.tocar("poder", 0.6)
			sacudida = 0.25
		"leyenda":
			Sonido.tocar("poder", 0.5)
			Sonido.repetir("campana", 1, 0.1, 0.6)
		"pasado": Sonido.tocar("aire", 0.5)
		"nacimiento":
			Sonido.tocar("poder", 0.8)
			sacudida = 0.3
		"eleccion": Sonido.tocar("logro", 1.1)

func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color("#07040e"))
	match planos[n][0]:
		"noche": _noche(w, hh)
		"estrella": _estrella_cae(w, hh)
		"sello": _sello(w, hh)
		"vuela": _vuela(w, hh)
		"deidad": _deidad(w, hh)
		"susurro": _susurro(w, hh)
		"pasado":
			# la cámara se acerca despacio al recuerdo
			var z: float = 1.0 + 0.12 * clamp(t / 9.0, 0.0, 1.0)
			draw_set_transform(off + Vector2(w, hh) * 0.5 * (1.0 - z), 0, Vector2(z, z))
			_pasado(w, hh)
			draw_set_transform(off)
		"leyenda": _leyenda(w, hh)
		"nacimiento": _nacimiento(w, hh)
		"eleccion": _eleccion(w, hh)
		"manana": _manana(w, hh)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.55))
	var dur: float = dur_plano()
	var a: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(a, 0.0, 1.0)))

# ---------------------------------------------------------
# Ayudas
# ---------------------------------------------------------
func _estrellas(w: float, hh: float) -> void:
	for k in 50:
		var r := RandomNumberGenerator.new()
		r.seed = k * 13
		var brillo: float = 0.4 + 0.6 * abs(sin(total * (1.0 + r.randf() * 2.0) + k))
		draw_rect(Rect2(r.randf() * w, r.randf() * hh * 0.6, 2, 2), Color(1, 1, 1, brillo))

func _casa(x: float, suelo: float, luz: bool) -> void:
	var clase: String = Juego.heroe.get("clase", "")
	if clase == "Noble":
		# una mansión: dos pisos, columnas y tejado de pizarra
		draw_rect(Rect2(x - 20, suelo - 100, 160, 100), Color("#4a3a4a"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 30, suelo - 100), Vector2(x + 60, suelo - 140), Vector2(x + 150, suelo - 100)]), Color("#2a2a40"))
		for k in 4:
			draw_rect(Rect2(x - 12 + k * 46, suelo - 96, 6, 96), Color("#6a5a6a"))
		for k in 3:
			draw_rect(Rect2(x + 2 + k * 46, suelo - 84, 22, 18), Color("#ffd27a") if luz and k == 0 else Color("#141024"))
			draw_rect(Rect2(x + 2 + k * 46, suelo - 48, 22, 18), Color("#141024"))
		draw_rect(Rect2(x + 48, suelo - 30, 26, 30), Color("#1a1018"))
		return
	if clase == "Clase normal":
		# una casa de ciudad: estrecha y alta, de tres pisos
		draw_rect(Rect2(x + 10, suelo - 120, 100, 120), Color("#3a3040"))
		draw_rect(Rect2(x + 4, suelo - 126, 112, 8), Color("#5a2a2a"))
		for f in 3:
			for k in 2:
				var on: bool = luz and f == 1 and k == 0
				draw_rect(Rect2(x + 24 + k * 50, suelo - 110 + f * 36, 20, 18), Color("#ffd27a") if on else Color("#141024"))
		draw_rect(Rect2(x + 50, suelo - 30, 20, 30), Color("#1a1018"))
		return
	draw_rect(Rect2(x, suelo - 70, 120, 70), Color("#3a2a3a"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 12, suelo - 70), Vector2(x + 60, suelo - 118), Vector2(x + 132, suelo - 70)]), Color("#5a2a2a"))
	draw_rect(Rect2(x + 50, suelo - 34, 22, 34), Color("#1a1018"))
	draw_rect(Rect2(x + 14, suelo - 54, 22, 18), Color("#ffd27a") if luz else Color("#141024"))
	draw_rect(Rect2(x + 84, suelo - 54, 22, 18), Color("#141024"))

func _vara_dibujo(c: Vector2, largo: float, ang: float, brillo: float) -> void:
	var d := Vector2.from_angle(ang)
	draw_line(c - d * largo / 2, c + d * largo / 2, Color("#5a3a20"), 6)
	draw_line(c - d * largo / 2, c + d * largo / 2, col_vara.darkened(0.2), 2)
	var punta := c + d * largo / 2
	draw_circle(punta, 9 + brillo * 6, Color(col_vara, 0.35))
	draw_circle(punta, 6, col_vara.lightened(0.4))
	draw_circle(punta, 3, Color.WHITE)

# ---------------------------------------------------------
# Planos
# ---------------------------------------------------------
## Tu casa dormida (aldea, ciudad o mansión); solo tu ventana tiene luz
func _noche(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	_cielo(w, suelo, Color("#06081a"), Color("#1c1838"))
	_estrellas(w, hh)
	draw_circle(Vector2(w * 0.8, hh * 0.18), 22, Color("#e8e4d0"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#141a1a"))
	_casa(w * 0.08, suelo, false)
	_casa(w * 0.38, suelo, true)
	_casa(w * 0.68, suelo, false)
	# tu silueta en la ventana
	draw_rect(Rect2(w * 0.38 + 20, suelo - 50, 10, 14), Color("#2a1a20"))

## Una luz baja del cielo hasta el patio
func _estrella_cae(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	_cielo(w, suelo, Color("#06081a"), Color("#1c1838").lerp(col_vara.darkened(0.6), 0.4))
	_estrellas(w, hh)
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#141a1a"))
	_casa(w * 0.62, suelo, true)
	var q: float = clamp(t / 4.0, 0.0, 1.0)
	var p := Vector2(lerpf(w * 0.2, w * 0.4, q), lerpf(-20, suelo - 30, ease(q, 0.6)))
	for k in 12:
		var cola := p - Vector2(10, -30) * (k / 12.0) * -1.0 - Vector2(k * 3, k * 9)
		draw_circle(cola, 6 - k * 0.4, Color(col_vara, 0.5 - k * 0.04))
	draw_circle(p, 14, Color(col_vara, 0.4))
	draw_circle(p, 7, Color.WHITE)
	if q >= 1.0:
		var r := (t - 4.0) * 60
		draw_arc(Vector2(p.x, suelo), r, PI, TAU, 32, Color(col_vara, max(0.0, 1.0 - r / 200.0)), 3)
	# tú en la puerta, mirando
	_persona("heroe", Vector2(w * 0.62 + 61, suelo), 2.5, "quieto", -1, {"sin": true})

## La deidad de la vara aparece enorme detrás de la luz y cuenta su historia
func _deidad(w: float, hh: float) -> void:
	draw_rect(Rect2(0, 0, w, hh), col_vara.darkened(0.85))
	_rayos(Vector2(w / 2, hh * 0.35), 4 + min(1.0, t / 2.0) * w, 24, Color(col_vara, 0.25), total * 0.3)
	var esc := 4.0
	var s := tex_deidad.get_size() * esc
	var a: float = clamp(t / 1.5, 0.0, 1.0)
	var y := hh * 0.78 - s.y + sin(total * 1.5) * 4
	draw_texture_rect(tex_deidad, Rect2(w / 2 - s.x / 2, y, s.x, s.y), false, Color(1, 1, 1, a))
	_vara_dibujo(Vector2(w / 2, hh * 0.5 + sin(total * 2) * 6), 70, -PI / 2 + 0.2, abs(sin(total * 3)))
	for k in 20:
		var ang := k * 0.9 + total * 0.6
		var r := 80 + fmod(k * 17.0, 70.0)
		draw_rect(Rect2(Vector2(w / 2, hh * 0.45) + Vector2(cos(ang), sin(ang) * 0.5) * r, Vector2(3, 3)), col_vara.lightened(0.5))
	_persona("heroe", Vector2(w * 0.5, hh - 88), 2.4, "quieto", 1, {"sin": true}, 1.0)

## La vara baja hasta tus manos; rayos de su color
func _eleccion(w: float, hh: float) -> void:
	var suelo := hh * 0.8
	draw_rect(Rect2(0, 0, w, hh), Color("#0a0818"))
	var c := Vector2(w / 2, suelo - 60)
	_rayos(c, w, 18, Color(col_vara, 0.3), total * 0.8)
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#141a1a"))
	var q: float = clamp(t / 3.0, 0.0, 1.0)
	if q < 1.0:
		_persona("heroe", Vector2(w / 2, suelo), 4.0, "quieto", 1, {"sin": true})
		_vara_dibujo(Vector2(w / 2 + 26, lerpf(20, suelo - 70, ease(q, 0.5))), 60, -PI / 2, q)
	else:
		_persona("heroe", Vector2(w / 2, suelo), 4.0, "magia", 1, {"vara": col_vara})
		var b: float = clamp((t - 3.0) / 0.4, 0.0, 1.0)
		if b < 1.0:
			draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 1.0 - b))
		for k in 16:
			var ang := TAU * k / 16.0 + total
			draw_rect(Rect2(c + Vector2.from_angle(ang) * (40 + (t - 3.0) * 30), Vector2(4, 4)), col_vara.lightened(0.5))
	# el nombre de la vara
	var f := get_theme_default_font()
	draw_string_outline(f, Vector2(0, 48), vara[0].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, w, 22, 8, Color.BLACK)
	draw_string(f, Vector2(0, 48), vara[0].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, w, 22, col_vara.lightened(0.5))

## Amanece; la vara brilla suave junto a ti
func _manana(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	_cielo(w, suelo, Color("#f0a860").darkened(0.2), Color("#ffe0a0"))
	draw_circle(Vector2(w * 0.75, suelo), 50, Color("#fff0b0"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a4a30"))
	_casa(w * 0.1, suelo, false)
	_persona("heroe", Vector2(w * 0.5, suelo + 10), 3.5, "quieto", 1, {"vara": col_vara})
	draw_circle(Vector2(w * 0.5 + 30, suelo - 110), 10 + abs(sin(total * 2)) * 4, Color(col_vara, 0.35))
	# a lo lejos, en el camino, el Custodio mira y después se va
	var se_va: float = clamp((t - 3.5) / 3.0, 0.0, 1.0)
	_custodio(Vector2(w * 0.86 + se_va * 80, suelo + 2), 1.0, 1.0 - se_va * 0.6, t > 3.5)

## El Gran Custodio de lejos: una silueta con manto dorado y una lámpara (no se le ve la cara)
func _custodio(pie: Vector2, esc: float, a: float, camina: bool) -> void:
	var paso: float = sin(total * 8.0) * 3.0 * esc if camina else 0.0
	draw_rect(Rect2(pie.x - 5 * esc + paso * 0.3, pie.y - 10 * esc, 4 * esc, 10 * esc), Color(0.06, 0.05, 0.1, a))
	draw_rect(Rect2(pie.x + 1 * esc - paso * 0.3, pie.y - 10 * esc, 4 * esc, 10 * esc), Color(0.06, 0.05, 0.1, a))
	draw_colored_polygon(PackedVector2Array([Vector2(pie.x - 11 * esc, pie.y - 8 * esc), Vector2(pie.x + 11 * esc, pie.y - 8 * esc), Vector2(pie.x + 6 * esc, pie.y - 40 * esc), Vector2(pie.x - 6 * esc, pie.y - 40 * esc)]), Color(0.1, 0.08, 0.16, a))
	draw_rect(Rect2(pie.x - 11 * esc, pie.y - 10 * esc, 22 * esc, 2 * esc), Color(1, 0.84, 0.35, a))
	draw_circle(Vector2(pie.x, pie.y - 46 * esc), 7 * esc, Color(0.1, 0.08, 0.16, a))
	# la lámpara
	var lx := pie.x + 12 * esc
	var ly := pie.y - 28 * esc
	draw_circle(Vector2(lx, ly), 10 * esc, Color(1, 0.85, 0.4, 0.2 * a))
	draw_rect(Rect2(lx - 2 * esc, ly - 3 * esc, 4 * esc, 6 * esc), Color(1, 0.85, 0.4, a))

## En la cámara bajo la torre: las quince en sus pedestales; la tuya tiembla, rompe el sello y sale disparada
func _sello(w: float, hh: float) -> void:
	var suelo := hh * 0.72
	draw_rect(Rect2(0, 0, w, hh), Color("#0e0a1c"))
	# arcos de piedra
	for k in 5:
		var x := w * (0.1 + k * 0.2)
		draw_rect(Rect2(x - 8, 0, 16, suelo), Color("#2a2440"))
		draw_arc(Vector2(x + w * 0.1, suelo * 0.35), w * 0.09, PI, TAU, 16, Color("#2a2440"), 10.0)
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#1e1a30"))
	var colores := ["#ff6a2a", "#8fe3ff", "#5fbf4a", "#ffe14a", "#c070e0", "#ff9dc0", "#70a0ff", "#ffffff"]
	var mia := 7   # la del centro es la tuya
	var sale: float = clamp((t - 3.0) / 0.9, 0.0, 1.0)
	for k in 15:
		var x := w * (0.06 + 0.88 * k / 14.0)
		draw_rect(Rect2(x - 7, suelo - 18, 14, 18), Color("#3a3458"))
		var col: Color = col_vara if k == mia else Color(colores[k % colores.size()]).darkened(0.35)
		if k == mia:
			# tiembla cada vez más y después se va hacia arriba
			var temb: float = clamp(t / 3.0, 0.0, 1.0)
			var dx := sin(total * 40.0) * 3.0 * temb
			var y := lerpf(suelo - 20, -80.0, ease(sale, 2.2))
			draw_circle(Vector2(x + dx, y - 22), 14 + temb * 10, Color(col, 0.2 + temb * 0.2))
			draw_line(Vector2(x + dx, y), Vector2(x + dx, y - 24), Color("#e8d8b0"), 3)
			draw_circle(Vector2(x + dx, y - 24), 5, col.lightened(0.4))
			# el sello: un círculo de runas que se agrieta y estalla
			if sale <= 0.0:
				draw_arc(Vector2(x, suelo - 30), 20, 0, TAU, 24, Color("#ffd65a", 0.8), 2.0)
				var grietas := int(temb * 6)
				for g in grietas:
					var ang := g * 1.1 + 0.4
					draw_line(Vector2(x, suelo - 30) + Vector2.from_angle(ang) * 8, Vector2(x, suelo - 30) + Vector2.from_angle(ang) * 22, Color.WHITE, 1.5)
			elif sale < 0.6:
				for g in 10:
					var ang2 := g * TAU / 10.0
					var r := 20 + sale * 90
					draw_rect(Rect2(Vector2(x, suelo - 30) + Vector2.from_angle(ang2) * r, Vector2(4, 4)), Color("#ffd65a", 1.0 - sale))
				draw_rect(Rect2(0, 0, w, hh), Color(col, 0.35 * (1.0 - sale / 0.6)))
				sacudida = max(sacudida, 0.2)
			# estela hacia arriba
			if sale > 0.0:
				draw_line(Vector2(x, suelo - 30), Vector2(x + dx, y - 24), Color(col, 0.5), 6)
		else:
			draw_line(Vector2(x, suelo - 20), Vector2(x, suelo - 40), Color("#a89878"), 2)
			draw_circle(Vector2(x, suelo - 42), 3, col)
	# el Custodio entra corriendo con su lámpara, tarde
	var entra: float = clamp((t - 4.2) / 2.0, 0.0, 1.0)
	if entra > 0:
		_custodio(Vector2(lerpf(-30, w * 0.3, entra), suelo + 4), 1.4, 1.0, entra < 1.0)

## La vara cruza el cielo de noche; muy atrás la sigue la lamparita del Custodio
func _vuela(w: float, hh: float) -> void:
	var suelo := hh * 0.78
	_cielo(w, suelo, Color("#06081a"), Color("#1c1838"))
	_estrellas(w, hh)
	# montañas y bosques que pasan por debajo
	for capa in 2:
		var vel := 30.0 + capa * 50.0
		var col := Color("#141228") if capa == 0 else Color("#0c1414")
		var pts := PackedVector2Array([Vector2(0, hh)])
		for i in 17:
			var x := i * w / 16.0
			var base := x + total * vel
			pts.append(Vector2(x, suelo - (30 + capa * -12) - abs(sin(base * 0.013 + capa)) * (50 - capa * 25)))
		pts.append(Vector2(w, hh))
		draw_colored_polygon(pts, col)
	var q: float = clamp(t / 5.5, 0.0, 1.0)
	var p := Vector2(lerpf(-40, w + 40, q), hh * 0.32 + sin(q * PI * 2.0) * 18)
	for k in 14:
		draw_circle(p - Vector2(k * 9, sin(q * PI * 2.0 - k * 0.1) * 2), 7 - k * 0.45, Color(col_vara, 0.55 - k * 0.035))
	draw_circle(p, 16, Color(col_vara, 0.35))
	_vara_dibujo(p, 40, 0.0, 0.5 + 0.5 * sin(total * 6))
	# la lamparita del Custodio, muy lejos detrás
	var lp := Vector2(lerpf(-160, w * 0.55, clamp((t - 1.0) / 6.0, 0.0, 1.0)), hh * 0.42)
	draw_circle(lp, 6, Color(1, 0.85, 0.4, 0.25))
	draw_circle(lp, 2.5, Color(1, 0.9, 0.5))

# ---------------------------------------------------------
# La presentación a medias y el recuerdo de cómo nació
# ---------------------------------------------------------
## Solo una silueta gigante con ojos de luz, cortada por los bordes: no la ves entera
func _susurro(w: float, hh: float) -> void:
	var suelo := hh * 0.8
	draw_rect(Rect2(0, 0, w, hh), Color("#04030a"))
	var c := Vector2(w / 2, hh * 0.42)
	_rayos(c, w, 30, Color(col_vara, 0.12), total * 0.15)
	draw_circle(c, 120 + sin(total * 2) * 6, Color(col_vara, 0.12))
	# la deidad, enorme y oscura: solo se ve del pecho hacia arriba
	var esc := 9.0
	var s := tex_deidad.get_size() * esc
	var a: float = clamp(t / 2.0, 0.0, 1.0)
	var y := hh * 0.05 + sin(total * 1.2) * 5 - (1.0 - a) * 30
	draw_texture_rect(tex_deidad, Rect2(w / 2 - s.x / 2, y, s.x, s.y), false, Color(0.06, 0.05, 0.1, a))
	# borde de luz alrededor de la sombra
	draw_texture_rect(tex_deidad, Rect2(w / 2 - s.x / 2 - 3, y - 3, s.x + 6, s.y + 6), false, Color(col_vara, 0.18 * a))
	draw_texture_rect(tex_deidad, Rect2(w / 2 - s.x / 2, y, s.x, s.y), false, Color(0.04, 0.03, 0.08, a))
	# los ojos: se abren despacio y parpadean una vez
	var abre: float = clamp((t - 1.5) / 0.8, 0.0, 1.0)
	if fmod(t, 4.0) > 3.85:
		abre = 0.1
	if abre > 0:
		var ojo_y := y + 20.0 * esc
		for lado in [-1, 1]:
			var ox: float = w / 2 + lado * 3.2 * esc
			draw_rect(Rect2(ox - 9, ojo_y - 4 * abre, 18, 8 * abre), col_vara.lightened(0.6))
			draw_rect(Rect2(ox - 3, ojo_y - 2 * abre, 6, 4 * abre), Color.WHITE)
			draw_circle(Vector2(ox, ojo_y), 16, Color(col_vara, 0.15 * abre))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#0a0a12"))
	# tú, pequeño, mirando hacia arriba
	_persona("heroe", Vector2(w * 0.5, suelo + 6), 2.2, "quieto", 1, {"sin": true})
	for k in 24:
		var x: float = fmod(k * 53.0 + total * 12.0, w)
		var yy: float = suelo - fmod(k * 29.0 + total * 25.0, suelo)
		draw_rect(Rect2(x, yy, 2, 2), Color(col_vara.lightened(0.5), 0.6))

# Colores de recuerdo antiguo (sepia): solo la magia conserva su color
const S0 := Color("#1e140c")
const S1 := Color("#3e2c1c")
const S2 := Color("#6e5236")
const S3 := Color("#a8875c")
const S4 := Color("#e0c898")

## Persona sencilla, en sombra, para los recuerdos
func _gente(x: float, suelo: float, alto: float, c: Color, corona := false) -> void:
	var cab := alto * 0.22
	draw_rect(Rect2(x - alto * 0.16, suelo - alto * 0.78, alto * 0.32, alto * 0.5), c)
	draw_rect(Rect2(x - alto * 0.12, suelo - alto * 0.3, alto * 0.09, alto * 0.3), c)
	draw_rect(Rect2(x + alto * 0.03, suelo - alto * 0.3, alto * 0.09, alto * 0.3), c)
	draw_circle(Vector2(x, suelo - alto * 0.78 - cab * 0.5), cab * 0.5, c)
	if corona:
		var cy := suelo - alto * 0.78 - cab
		draw_colored_polygon(PackedVector2Array([Vector2(x - cab * 0.5, cy + 3), Vector2(x - cab * 0.5, cy - 6), Vector2(x - cab * 0.2, cy - 1),
			Vector2(x, cy - 8), Vector2(x + cab * 0.2, cy - 1), Vector2(x + cab * 0.5, cy - 6), Vector2(x + cab * 0.5, cy + 3)]), Color("#ffd65a"))

## Brillo de la magia de la vara (lo único con color en el recuerdo)
func _brillo(p: Vector2, r: float) -> void:
	draw_circle(p, r * 1.8, Color(col_vara, 0.18))
	draw_circle(p, r, Color(col_vara, 0.55))
	draw_circle(p, r * 0.45, col_vara.lightened(0.6))

## El recuerdo de cómo nació la vara: una escena distinta para cada una de las 15
func _pasado(w: float, hh: float) -> void:
	var suelo := hh * 0.7
	var q: float = clamp(t / 8.5, 0.0, 1.0)
	_cielo(w, suelo, S1, S2)
	draw_rect(Rect2(0, suelo, w, hh - suelo), S0)
	var foco := Vector2(w / 2, suelo - 60)   # dónde se enciende la magia
	match int(Juego.heroe["vara"]):
		0:  # la guerrera con su escudo protege a todos de una lluvia de flechas
			for k in 5:
				_gente(w * 0.3 + k * 26, suelo, 34, S1)
			_gente(w * 0.55, suelo, 64, S0)
			foco = Vector2(w * 0.55 + 22, suelo - 50)
			draw_rect(Rect2(foco.x - 6, foco.y - 26, 12, 52), S3)
			for k in 26:
				var x: float = fmod(k * 41.0, w)
				var y: float = fmod(k * 67.0 + t * 260.0, suelo)
				# la cúpula de luz de su escudo para las flechas
				var cx: float = w * 0.43
				var dx: float = abs(x - cx)
				if dx < 120:
					y = min(y, suelo - sqrt(120.0 * 120.0 - dx * dx))
				draw_line(Vector2(x, y), Vector2(x - 6, y - 14), S4, 2)
			draw_arc(Vector2(w * 0.43, suelo), 120, PI, TAU, 40, Color(col_vara, 0.25 + q * 0.4), 3 + q * 3)
			_brillo(foco, 10 + q * 14)
		1:  # el reloj gigante: las agujas giran... y se detienen un segundo tarde
			foco = Vector2(w / 2, suelo - 90)
			draw_circle(foco, 80, S3)
			draw_circle(foco, 72, S4)
			for k in 12:
				draw_rect(Rect2(foco + Vector2.from_angle(TAU * k / 12.0) * 62 - Vector2(3, 3), Vector2(6, 6)), S1)
			var giro: float = t * 6.0 if t < 6.0 else 36.0
			draw_line(foco, foco + Vector2.from_angle(giro - PI / 2) * 60, S0, 3)
			draw_line(foco, foco + Vector2.from_angle(giro / 12.0 - PI / 2) * 38, S0, 5)
			_gente(w * 0.2, suelo + 30, 60, S0)
			if t >= 6.0:
				_brillo(foco + Vector2.from_angle(giro - PI / 2) * 60, 8 + q * 10)
		2:  # la reina sin luna y su sombra enorme que la persigue
			foco = Vector2(w * 0.4, suelo - 40)
			_cielo(w, suelo, S0, S1)
			var largo: float = 60 + q * 260
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.4 - 8, suelo), Vector2(w * 0.4 + 8, suelo),
				Vector2(w * 0.4 + largo, suelo + 40), Vector2(w * 0.4 + largo - 40, suelo + 40)]), Color(0, 0, 0, 0.7))
			_gente(w * 0.4, suelo, 62, S2, true)
			_brillo(foco + Vector2(0, -50), 6 + q * 16)
		3:  # el herrero gigante funde las armaduras de un ejército
			foco = Vector2(w * 0.55, suelo - 30)
			_gente(w * 0.3, suelo, 150, S1)
			var golpe: float = abs(sin(t * 3.0))
			draw_rect(Rect2(w * 0.38, suelo - 140 + golpe * 90, 50, 20), S3)
			draw_rect(Rect2(w * 0.5, suelo - 30, 60, 30), S2)
			for k in 7:
				var cx: float = w * 0.66 + k * 26
				var der: float = q * 14
				draw_rect(Rect2(cx, suelo - 26 + der, 18, 26 - der), S3)
			for k in 10:
				var ang: float = -PI / 2 + sin(k * 3.1) * 1.2
				draw_rect(Rect2(foco + Vector2.from_angle(ang) * fmod(t * 120 + k * 17, 70), Vector2(3, 3)), col_vara)
			_brillo(foco, 8 + q * 12)
		4:  # el viento que tumba la corona de un rey
			foco = Vector2(w * 0.62, suelo - 90)
			_gente(w * 0.4, suelo, 70, S1, t < 4.0)
			if t >= 4.0:
				var vuela: float = (t - 4.0) * 80
				draw_rect(Rect2(w * 0.4 + vuela, suelo - 90 - vuela * 0.3, 14, 8), Color("#ffd65a"))
			for k in 8:
				var y: float = suelo - 30 - k * 18
				var x: float = fmod(t * 300 + k * 90, w + 200) - 100
				draw_line(Vector2(x, y), Vector2(x + 80, y + sin(t * 4 + k) * 8), Color(col_vara, 0.7), 3)
			_brillo(foco, 6 + q * 14)
		5:  # una aldea se esconde tras un muro de piedra
			for k in 4:
				draw_rect(Rect2(w * 0.08 + k * 50, suelo - 40, 40, 40), S2)
				draw_colored_polygon(PackedVector2Array([Vector2(w * 0.08 + k * 50 - 4, suelo - 40), Vector2(w * 0.08 + k * 50 + 20, suelo - 60), Vector2(w * 0.08 + k * 50 + 44, suelo - 40)]), S1)
			var alto: float = q * 110
			foco = Vector2(w * 0.62, suelo - alto)
			for f in int(alto / 14):
				for c in 4:
					draw_rect(Rect2(w * 0.56 + c * 22 + (f % 2) * 11, suelo - (f + 1) * 14, 20, 12), S3)
			for k in 8:
				var x: float = w - fmod(t * 180 + k * 70, w * 0.4)
				draw_line(Vector2(x, suelo - 30 - k * 9), Vector2(x + 16, suelo - 34 - k * 9), S4, 2)
			_brillo(foco, 8 + q * 10)
		6:  # el primer hechizo sin elemento: un anillo de luz pura que nadie sabe nombrar
			foco = Vector2(w / 2, suelo - 70)
			_gente(w / 2, suelo, 66, S0)
			for k in 4:
				_gente(w * 0.15 + k * 30 + (w * 0.55 if k > 1 else 0), suelo, 40, S1)
			for r in 3:
				var rad: float = fmod(t * 60 + r * 50, 150)
				draw_arc(foco, rad, 0, TAU, 40, Color(col_vara, 1.0 - rad / 150), 3)
			_brillo(foco, 10 + q * 10)
		7:  # el monje enciende el mediodía sobre el pueblo
			foco = Vector2(w / 2, 70)
			for k in 6:
				draw_rect(Rect2(w * 0.05 + k * 100, suelo - 34, 50, 34), S2)
			_gente(w / 2, suelo, 60, S0)
			draw_line(Vector2(w / 2 + 14, suelo - 70), Vector2(w / 2 + 14, suelo - 20), S1, 4)
			for k in 16:
				var ang: float = PI * k / 15.0
				draw_line(foco, foco + Vector2(cos(ang), sin(ang)) * (q * 400), Color(col_vara, 0.35), 4)
			_brillo(foco, 16 + q * 14)
		8:  # el segador corta conjuros que flotan en el aire
			foco = Vector2(w * 0.55, suelo - 80)
			_gente(w * 0.4, suelo, 72, S0)
			var ang: float = -1.2 + fmod(t * 2.0, 2.4)
			draw_line(Vector2(w * 0.4, suelo - 50), Vector2(w * 0.4, suelo - 50) + Vector2.from_angle(ang) * 70, S3, 4)
			for k in 4:
				var c := Vector2(w * 0.55 + k * 50, suelo - 90 + sin(t + k) * 10)
				var roto: bool = fmod(t * 2.0, 2.4) > 1.2 + k * 0.25 or t > 7.0
				draw_arc(c, 16, 0, PI if roto else TAU, 16, S4, 2)
			_brillo(foco, 6 + q * 12)
		9:  # una ciudad se hunde en el fondo del mar
			foco = Vector2(w / 2, suelo + 10)
			_cielo(w, hh, S1, S0)
			draw_rect(Rect2(0, 40, w, 4), S3)
			var hunde: float = q * 60
			for k in 6:
				var alto: float = 60 + (k % 3) * 30
				draw_rect(Rect2(w * 0.2 + k * 50, suelo - alto + hunde, 30, alto), S2)
				draw_colored_polygon(PackedVector2Array([Vector2(w * 0.2 + k * 50, suelo - alto + hunde), Vector2(w * 0.2 + k * 50 + 15, suelo - alto - 16 + hunde), Vector2(w * 0.2 + k * 50 + 30, suelo - alto + hunde)]), S3)
			for k in 14:
				draw_circle(Vector2(fmod(k * 47.0, w), suelo - fmod(t * 50 + k * 31, suelo - 50)), 3, Color(S4, 0.6))
			_brillo(foco, 10 + q * 14)
		10:  # un árbol sobrevive al incendio y brota de nuevo
			foco = Vector2(w / 2, suelo - 100)
			draw_rect(Rect2(w / 2 - 10, suelo - 110, 20, 110), S1)
			draw_line(Vector2(w / 2, suelo - 80), Vector2(w / 2 - 40, suelo - 120), S1, 6)
			draw_line(Vector2(w / 2, suelo - 90), Vector2(w / 2 + 44, suelo - 130), S1, 6)
			var fuego: float = 1.0 - q
			for k in 18:
				var x: float = fmod(k * 37.0, w)
				var alto: float = (20 + abs(sin(t * 6 + k)) * 30) * fuego
				draw_colored_polygon(PackedVector2Array([Vector2(x - 8, suelo), Vector2(x, suelo - alto), Vector2(x + 8, suelo)]), S4)
			if q > 0.5:
				_brillo(foco, (q - 0.5) * 40)
		11:  # un rayo cae en la cumbre más alta
			foco = Vector2(w / 2, suelo - 160)
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.1, suelo), Vector2(w / 2, suelo - 160), Vector2(w * 0.9, suelo)]), S1)
			if fmod(t, 2.5) < 0.25 or (t > 6.0 and t < 6.4):
				draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 0.3))
				var p := Vector2(w / 2 + 30, 0)
				for k in 6:
					var sig := Vector2(w / 2 + (15 if k % 2 else -15), (foco.y / 6.0) * (k + 1))
					draw_line(p, sig, col_vara, 4)
					p = sig
			_brillo(foco, 6 + q * 12)
		12:  # el astrónomo ve su propio reflejo en las estrellas
			foco = Vector2(w * 0.7, 80)
			_cielo(w, suelo, S0, S1)
			draw_rect(Rect2(w * 0.15, suelo - 100, 50, 100), S2)
			_gente(w * 0.15 + 25, suelo - 100, 40, S0)
			draw_line(Vector2(w * 0.15 + 35, suelo - 125), Vector2(w * 0.15 + 70, suelo - 145), S3, 4)
			for k in 30:
				var ang: float = TAU * k / 30.0
				var r: float = 40 + (k % 3) * 12
				var p: Vector2 = foco + Vector2(cos(ang) * r * 1.4, sin(ang) * r * 0.7) * q
				draw_rect(Rect2(p, Vector2(2, 2)), S4)
			_brillo(foco, 6 + q * 14)
		13:  # el mariscal junta las espadas rotas de sus soldados
			foco = Vector2(w / 2, suelo - 80)
			for k in 9:
				var x: float = w * 0.1 + k * (w * 0.8 / 8.0)
				var p := Vector2(x, suelo).lerp(foco, ease(q, 2.0))
				draw_line(p, p + Vector2(4, -26 * (1.0 - q * 0.5)), S4, 3)
			_gente(w / 2, suelo + 12, 50, S0)
			_brillo(foco, 6 + q * 16)
		_:  # la corona de un linaje que cayó unido
			foco = Vector2(w / 2, suelo - 110)
			for k in 5:
				var a: float = clamp(1.0 - q * 1.4 + k * 0.05, 0.0, 1.0)
				_gente(w * 0.25 + k * (w * 0.5 / 4.0), suelo, 56, Color(S1, a), true)
			var c := foco + Vector2(0, sin(t * 2) * 4)
			draw_rect(Rect2(c.x - 18, c.y, 36, 10), Color("#ffd65a"))
			for k in 3:
				draw_colored_polygon(PackedVector2Array([Vector2(c.x - 18 + k * 13, c.y), Vector2(c.x - 12 + k * 13, c.y - 14), Vector2(c.x - 6 + k * 13, c.y)]), Color("#ffd65a"))
			_brillo(c, 8 + q * 14)
	# brasas del color de la vara que suben por el recuerdo
	for k in 30:
		var bx: float = fmod(k * 53.0 + sin(total + k) * 12.0, w)
		var by: float = hh - fmod(k * 41.0 + total * (30.0 + k % 5 * 8.0), hh)
		draw_rect(Rect2(bx, by, 2, 2), Color(col_vara.lightened(0.4), 0.6))
	# el momento clave: la magia estalla desde el foco, con onda y temblor
	if q > 0.78:
		var e: float = (q - 0.78) / 0.22
		draw_arc(foco, 20 + e * w * 0.6, 0, TAU, 48, Color(col_vara.lightened(0.5), 1.0 - e), 6 * (1.0 - e) + 1)
		draw_arc(foco, 10 + e * w * 0.35, 0, TAU, 48, Color(1, 1, 1, (1.0 - e) * 0.8), 3)
		draw_rect(Rect2(0, 0, w, hh), Color(col_vara.lightened(0.6), (1.0 - e) * 0.35))
		if not get_meta("estallo", false):
			set_meta("estallo", true)
			sacudida = 0.4
			Sonido.tocar("golpe", 0.6)
	# marco de recuerdo: viñeta, rayas de película y grano
	draw_rect(Rect2(0, 0, w, hh), Color(0.45, 0.3, 0.12, 0.12))
	for k in 6:
		draw_rect(Rect2(k * 6, 0, 6, hh), Color(0, 0, 0, 0.35 - k * 0.05))
		draw_rect(Rect2(w - (k + 1) * 6, 0, 6, hh), Color(0, 0, 0, 0.35 - k * 0.05))
	var r := RandomNumberGenerator.new()
	r.seed = int(total * 12)
	for k in 40:
		draw_rect(Rect2(r.randf() * w, r.randf() * hh, 1, 1), Color(S4, 0.35))
	if r.randf() < 0.5:
		draw_rect(Rect2(r.randf() * w, 0, 1, hh), Color(S4, 0.15))
	# título para el jugador: el nombre completo de la vara y de quien vive dentro
	var f := get_theme_default_font()
	var nom: String = vara[0] + "  ·  " + vara[1]
	draw_string_outline(f, Vector2(0, 30), nom, HORIZONTAL_ALIGNMENT_CENTER, w, 14, 6, Color.BLACK)
	draw_string(f, Vector2(0, 30), nom, HORIZONTAL_ALIGNMENT_CENTER, w, 14, S4)

## Título de la leyenda: el nombre de quien vive en la vara, en grande
func _leyenda(w: float, hh: float) -> void:
	var c := Vector2(w / 2, hh * 0.4)
	draw_rect(Rect2(0, 0, w, hh), S0.lerp(col_vara.darkened(0.85), 0.5))
	_rayos(c, w, 24, Color(col_vara, 0.16), total * 0.25)
	for k in 40:
		var bx: float = fmod(k * 47.0, w)
		var by: float = hh - fmod(k * 29.0 + total * (24.0 + k % 4 * 10.0), hh)
		draw_rect(Rect2(bx, by, 2, 2), Color(col_vara.lightened(0.5), 0.5))
	var f := get_theme_default_font()
	var a: float = clamp(t / 0.8, 0.0, 1.0)
	var linea: float = ease(clamp(t / 1.2, 0.0, 1.0), 0.4) * w * 0.32
	draw_line(Vector2(w / 2 - linea, hh * 0.47), Vector2(w / 2 + linea, hh * 0.47), Color(S4, a), 2)
	draw_circle(Vector2(w / 2, hh * 0.47), 4, Color(col_vara.lightened(0.4), a))
	draw_string(f, Vector2(0, hh * 0.22), "LA LEYENDA DE", HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(S4, a))
	var esc: float = lerp(1.3, 1.0, ease(a, 0.4))
	draw_set_transform(Vector2(w / 2, hh * 0.38) * (1.0 - esc), 0, Vector2(esc, esc))
	draw_string_outline(f, Vector2(0, hh * 0.38), vara[1].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, w, 30, 8, Color(0, 0, 0, a))
	draw_string(f, Vector2(0, hh * 0.38), vara[1].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(col_vara.lightened(0.45), a))
	draw_set_transform(Vector2.ZERO)
	var b: float = clamp((t - 1.0) / 0.8, 0.0, 1.0)
	draw_string(f, Vector2(0, hh * 0.57), vara[0], HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(S4, b))
	if t < 0.25:
		draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 1.0 - t / 0.25))

## La vara nace de la luz: el recuerdo se llena de color y aparece la deidad entera
func _nacimiento(w: float, hh: float) -> void:
	var c := Vector2(w / 2, hh * 0.42)
	var q: float = clamp(t / 3.0, 0.0, 1.0)
	draw_rect(Rect2(0, 0, w, hh), S1.lerp(col_vara.darkened(0.8), q))
	_rayos(c, 30 + q * w, 26, Color(col_vara, 0.3), total * 0.4)
	# la deidad aparece completa detrás, para el jugador
	var esc := 4.0
	var s := tex_deidad.get_size() * esc
	draw_texture_rect(tex_deidad, Rect2(w / 2 - s.x / 2, hh * 0.78 - s.y + sin(total * 1.5) * 4, s.x, s.y), false, Color(1, 1, 1, q * 0.9))
	# la luz se condensa en espiral hasta formar la vara
	for k in 28:
		var ang: float = TAU * k / 28.0 + total * 2.0
		var rad: float = (1.0 - q) * 160 + 14
		draw_rect(Rect2(c + Vector2.from_angle(ang) * rad, Vector2(3, 3)), col_vara.lightened(0.5))
	_vara_dibujo(c + Vector2(0, 30), 30 + q * 50, -PI / 2 + 0.15, q)
	# al formarse la vara, ondas de luz salen hacia fuera
	if q >= 1.0:
		for k in 3:
			var r: float = fmod((t - 3.0) * 120.0 + k * 90.0, 300.0)
			draw_arc(c, r, 0, TAU, 48, Color(col_vara.lightened(0.4), 1.0 - r / 300.0), 3)
	if t < 0.3:
		draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 1.0 - t / 0.3))
