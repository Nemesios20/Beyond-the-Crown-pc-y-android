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
	Sonido.musica("vara")

func _planos() -> Array:
	var historia: String = Mundo.HISTORIAS_VARA[Juego.heroe["vara"]]
	var r := [
		["noche", 6.0, "Tienes 10 años. Una noche sin viento, te despiertas sin saber por qué. Todo el pueblo duerme."],
		["estrella", 6.0, "Una luz baja del cielo, despacio, y se posa en el patio de tu casa."],
		["deidad", 8.0, "\"Me llaman %s.\" %s" % [vara[1], historia]],
		["eleccion", 7.0, "La {VARA} no espera a que la elijas: te elige ella a ti. %s" % vara[2]],
		["manana", 6.0, "Al amanecer, la vara duerme a tu lado. Nadie más puede verla... todavía."],
	]
	for k in r.size():
		r[k][2] = Historia.f(r[k][2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	match planos[n][0]:
		"estrella": Sonido.tocar("magia", 0.6)
		"deidad":
			Sonido.tocar("poder", 0.7)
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
		"deidad": _deidad(w, hh)
		"eleccion": _eleccion(w, hh)
		"manana": _manana(w, hh)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.55))
	var dur: float = planos[n][1]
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
## El pueblo dormido; solo tu ventana tiene luz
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
