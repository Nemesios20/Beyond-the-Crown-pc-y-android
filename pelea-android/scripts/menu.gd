extends Control
## Fondo animado del menú principal: cielo de noche, el castillo de las academias,
## los estandartes de las tres escuelas con su animal y un alumno de cada una.
## Los botones y el título los pone main.gd encima.

const ESC := ["E", "W", "S"]
## Un alumno de ejemplo por escuela
const ALUMNOS := [
	{"genero": "F", "pelo": 4, "peinado": 2, "ojos": 2, "piel": 1},
	{"genero": "M", "pelo": 1, "peinado": 3, "ojos": 0, "piel": 2},
	{"genero": "M", "pelo": 2, "peinado": 1, "ojos": 1, "piel": 0},
]
var t := 0.0
var estrellas: Array = []
var chispas: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in 70:
		estrellas.append([Vector2(rng.randf(), rng.randf() * 0.55), rng.randf() * TAU, rng.randi_range(1, 2)])
	for k in 36:
		chispas.append(_chispa_nueva(rng, true))

func _chispa_nueva(rng: RandomNumberGenerator, al_azar: bool) -> Array:
	var e: String = ESC[rng.randi() % 3]
	return [Vector2(rng.randf(), rng.randf() if al_azar else 1.05), rng.randf_range(0.02, 0.06), Mundo.ESCUELAS[e]["claro"], rng.randf() * TAU]

func _process(delta: float) -> void:
	t += delta
	var rng := RandomNumberGenerator.new()
	rng.seed = int(t * 1000)
	for k in chispas.size():
		chispas[k][0].y -= chispas[k][1] * delta
		if chispas[k][0].y < -0.05:
			chispas[k] = _chispa_nueva(rng, false)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	# cielo: franjas de color, de morado oscuro a azul, al estilo pixel
	var franjas := [Color("#0c0818"), Color("#120c26"), Color("#1a1234"), Color("#221842"), Color("#2c1f50"), Color("#3a2858"), Color("#4a3060")]
	var alto_f := h * 0.62 / franjas.size()
	for k in franjas.size():
		draw_rect(Rect2(0, k * alto_f, w, alto_f + 1), franjas[k])
	# estrellas que parpadean
	for s in estrellas:
		var a := 0.45 + 0.55 * sin(t * 2.0 + s[1])
		draw_rect(Rect2(round(s[0].x * w), round(s[0].y * h), s[2], s[2]), Color(1, 1, 0.9, a))
	# luna
	draw_circle(Vector2(w * 0.93, h * 0.12), 20, Color("#fff4d0"))
	draw_circle(Vector2(w * 0.93 + 7, h * 0.12 - 5), 17, franjas[1])
	# montañas lejanas
	var pts := PackedVector2Array()
	pts.append(Vector2(0, h))
	for k in 17:
		var x := w * k / 16.0
		pts.append(Vector2(x, h * 0.52 + (18 if k % 2 == 0 else -6) + 10 * sin(k * 1.7)))
	pts.append(Vector2(w, h))
	draw_colored_polygon(pts, Color("#1c1430"))
	# el castillo de las academias, en el centro
	_castillo(w * 0.5, h * 0.62)
	# suelo
	draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("#18122a"))
	draw_rect(Rect2(0, h * 0.62, w, 3), Color("#2e2448"))
	# los tres estandartes y un alumno de cada escuela
	var sep: float = min(190.0, w * 0.28)
	for k in 3:
		var e: String = ESC[k]
		var cx := w * 0.5 + (k - 1) * sep
		var vaiven := sin(t * 1.4 + k) * 1.5
		# brillo detrás, del color de la escuela
		var col: Color = Mundo.ESCUELAS[e]["color"]
		for r in [46, 34, 22]:
			draw_circle(Vector2(cx, 142), r, Color(col, 0.07 + 0.03 * sin(t * 2 + k)))
		var ban := Arte.estandarte(e)
		var bw: float = ban.get_width() * 2
		var bh: float = ban.get_height() * 2
		draw_texture_rect(ban, Rect2(round(cx - bw / 2 + vaiven), 96, bw, bh), false)
		var em := Arte.emblema(e, 1)
		var ew: float = em.get_width() * 2
		var eh: float = em.get_height() * 2
		draw_texture_rect(em, Rect2(round(cx - ew / 2 + vaiven), round(140 - eh / 2), ew, eh), false)
		# el alumno, de pie delante del estandarte, respirando
		var pose := "victoria" if k == 1 and fmod(t, 6.0) > 4.0 else "quieto"
		var pj := Arte.personaje(ALUMNOS[k], col, Mundo.ESCUELAS[e]["claro"], pose)
		var pw: float = pj.get_width() * 2.2
		var ph: float = pj.get_height() * 2.2
		var bote: float = round(sin(t * 3.0 + k * 2.0) * 1.2)
		draw_set_transform(Vector2(cx + (14 if k != 2 else -14), 0), 0, Vector2(-1 if k == 2 else 1, 1))
		draw_texture_rect(pj, Rect2(-pw / 2, 238 - ph + bote, pw, ph), false)
		draw_set_transform(Vector2.ZERO)
		# sombra
		draw_rect(Rect2(cx + (14 if k != 2 else -14) - 16, 237, 32, 3), Color(0, 0, 0, 0.35))
	# chispas de luz que suben, de los tres colores
	for c in chispas:
		var a := 0.5 + 0.5 * sin(t * 4 + c[3])
		draw_rect(Rect2(round(c[0].x * w), round(c[0].y * h), 2, 2), Color(c[2], a))
	# corona sobre el título
	var cor := Arte.corona(1)
	var cw: float = cor.get_width() * 3
	var ch: float = cor.get_height() * 3
	var brillo := 0.5 + 0.5 * sin(t * 2.0)
	draw_circle(Vector2(w * 0.5, 14 + ch / 2), 26, Color(1, 0.85, 0.4, 0.10 + 0.08 * brillo))
	draw_texture_rect(cor, Rect2(round(w * 0.5 - cw / 2), 6 + round(sin(t * 1.5) * 1.5), cw, ch), false)

func _castillo(cx: float, suelo: float) -> void:
	var c := Color("#120c20")
	draw_rect(Rect2(cx - 70, suelo - 54, 140, 54), c)
	for k in 3:
		var x := cx - 80 + k * 65
		var alto := 86 if k == 1 else 70
		draw_rect(Rect2(x, suelo - alto, 30, alto), c)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, suelo - alto), Vector2(x + 15, suelo - alto - 22), Vector2(x + 34, suelo - alto)]), c)
		# ventana encendida del color de cada escuela
		var col: Color = Mundo.ESCUELAS[ESC[k]]["claro"]
		var luz := 0.6 + 0.4 * sin(t * 1.3 + k * 2)
		draw_rect(Rect2(x + 12, suelo - alto + 14, 6, 9), Color(col, luz))
	for k in 6:
		draw_rect(Rect2(cx - 60 + k * 22, suelo - 34, 5, 7), Color("#ffd27a", 0.35 + 0.3 * sin(t + k)))
