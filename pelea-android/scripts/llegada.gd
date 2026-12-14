extends Control
## Llegada de un jefe o minijefe (v0.7.7): la pelea se detiene unos segundos,
## el jefe entra en grande con su nombre y un título, y luego empieza el combate.
## Tocar la pantalla la salta.

signal termino

## Un título corto para cada jefe: quién es, en pocas palabras
const TITULOS := {
	"golem": "El corazón de piedra del bosque",
	"capitan": "Señor de los caminos sin ley",
	"prefecto": "El orgullo de último año",
	"rival": "Siempre un paso por delante",
	"mercader": "Todo tiene un precio",
	"guardian": "La tinta que nunca se seca",
	"caudillo": "Rey de la grieta",
	"examinador": "Juez de los que aspiran",
	"campeon": "Lo mejor de su escuela",
	"traidor": "Nadie conoce su cara",
	"villano": "La herida que no se cerró",
	"mano1": "Nadie pasa de aquí",
	"mano1b": "Lo que el cristal despertó",
}
## Color de cada jefe que no es una persona
const COLORES := {"golem": "#6ac060", "guardian": "#4a6ad0", "caudillo": "#ff8a30", "mercader": "#e0b040",
	"mano1": "#b060ff", "mano1b": "#c070ff", "traidor": "#8040c0", "villano": "#ff3058"}

const DURA := 2.8
var tex: Texture2D
var col := Color("#ff6080")
var cartel := "¡JEFE!"
var nombre := ""
var titulo := ""
var t := 0.0
var sacudida := 0.0
var listo := false
var sono := false

func preparar(a, cartel_: String, nombre_: String) -> void:
	cartel = cartel_
	nombre = nombre_
	titulo = TITULOS.get(a.tipo, "")
	if a.tipo == "villano" and Juego.heroe.has("villano"):
		titulo = "Viene de " + str(Juego.heroe["villano"].get("reino", "muy lejos"))
	if a.humano():
		tex = Arte.personaje(a.ap, a.ropa, a.adorno, "quieto", 0, a.extra)
		col = a.ropa.lightened(0.3)
	elif a.sprite != null:
		tex = a.sprite.texture
	if COLORES.has(a.tipo):
		col = Color(COLORES[a.tipo])

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	Sonido.tocar("aire", 0.6)

func _process(delta: float) -> void:
	t += delta / (0.08 if Juego.prueba else 1.0)
	sacudida = max(0.0, sacudida - delta)
	if t >= 0.55 and not sono:
		sono = true
		sacudida = 0.35
		Sonido.tocar("golpe", 0.5)
		Sonido.tocar("poder", 0.8)
	if t >= DURA:
		_terminar()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if t > 0.3 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
		_terminar()

func _terminar() -> void:
	if listo:
		return
	listo = true
	termino.emit()
	queue_free()

func _draw() -> void:
	var W := size.x
	var H := size.y
	var off := Vector2(randf_range(-5, 5), randf_range(-3, 3)) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	var entra: float = ease(clamp(t / 0.55, 0.0, 1.0), 0.35)
	var sale: float = clamp((t - (DURA - 0.35)) / 0.35, 0.0, 1.0)
	# fondo oscuro con una banda diagonal del color del jefe
	draw_rect(Rect2(-10, -10, W + 20, H + 20), Color(0.03, 0.02, 0.06, 0.82 * (1.0 - sale)))
	var b := PackedVector2Array([Vector2(W * (1.2 - entra * 0.75), 0), Vector2(W + 20, 0), Vector2(W + 20, H), Vector2(W * (0.95 - entra * 0.75), H)])
	draw_colored_polygon(b, Color(col.darkened(0.55), 0.9 * (1.0 - sale)))
	# rayos que giran detrás del jefe
	var c := Vector2(W * 0.68, H * 0.52)
	for k in 18:
		var ang := TAU * k / 18.0 + t * 0.6
		var p1 := c + Vector2.from_angle(ang) * 30
		var p2 := c + Vector2.from_angle(ang - 0.08) * W
		var p3 := c + Vector2.from_angle(ang + 0.08) * W
		draw_colored_polygon(PackedVector2Array([p1, p2, p3]), Color(col, 0.10 * entra * (1.0 - sale)))
	# líneas de velocidad horizontales
	for k in 22:
		var y: float = fmod(k * 37.0, H)
		var x: float = fmod(k * 113.0 - t * 1400.0, W + 200) - 100
		draw_line(Vector2(x, y), Vector2(x + 90, y), Color(1, 1, 1, 0.18 * (1.0 - sale)), 2)
	# el jefe, grande, entra desde la derecha
	if tex != null:
		var esc: float = min(190.0 / max(tex.get_height(), 1), 200.0 / max(tex.get_width(), 1))
		var s := tex.get_size() * esc
		var pie := Vector2(lerp(W + s.x, W - s.x / 2 - 30, entra), H * 0.86)
		var rect := Rect2(pie.x - s.x / 2, pie.y - s.y, -s.x, s.y)
		# brillo del color del jefe alrededor (silueta desplazada)
		for d in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]:
			draw_texture_rect(tex, Rect2(rect.position + d, rect.size), false, Color(col.lightened(0.3), 0.55 * (1.0 - sale)))
		draw_texture_rect(tex, rect, false, Color(1, 1, 1, 1.0 - sale))
	# el nombre, en una placa que entra desde la izquierda
	var f := get_theme_default_font()
	var px: float = lerp(-W * 0.6, W * 0.05, ease(clamp((t - 0.35) / 0.4, 0.0, 1.0), 0.4))
	var a: float = 1.0 - sale
	draw_colored_polygon(PackedVector2Array([Vector2(px - 20, H * 0.34), Vector2(px + W * 0.56, H * 0.34), Vector2(px + W * 0.52, H * 0.62), Vector2(px - 20, H * 0.62)]), Color(0, 0, 0, 0.75 * a))
	draw_rect(Rect2(px - 20, H * 0.34, W * 0.56 + 20, 3), Color(col, a))
	draw_rect(Rect2(px - 20, H * 0.62 - 3, W * 0.52 + 20, 3), Color(col, a))
	draw_string(f, Vector2(px + 8, H * 0.34 + 26), cartel, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(col.lightened(0.35), a))
	var tam: int = 24 if nombre.length() <= 20 else (20 if nombre.length() <= 26 else 16)
	draw_string_outline(f, Vector2(px + 8, H * 0.34 + 58), nombre, HORIZONTAL_ALIGNMENT_LEFT, W * 0.54, tam, 5, Color(0, 0, 0, a))
	draw_string(f, Vector2(px + 8, H * 0.34 + 58), nombre, HORIZONTAL_ALIGNMENT_LEFT, W * 0.54, tam, Color(1, 0.96, 0.88, a))
	if titulo != "":
		var letras: int = int(clamp((t - 0.7) * 40.0, 0.0, titulo.length()))
		draw_string(f, Vector2(px + 8, H * 0.34 + 82), titulo.substr(0, letras), HORIZONTAL_ALIGNMENT_LEFT, W * 0.5, 14, Color(0.85, 0.82, 0.95, a))
	# destello al chocar
	if t > 0.5 and t < 0.75:
		draw_rect(Rect2(-10, -10, W + 20, H + 20), Color(1, 1, 1, (0.75 - t) * 3.0))
	draw_set_transform(Vector2.ZERO)
	# franjas de cine
	var franja: float = 34.0 * min(entra * 2.0, 1.0) * (1.0 - sale)
	draw_rect(Rect2(0, 0, W, franja), Color.BLACK)
	draw_rect(Rect2(0, H - franja, W, franja), Color.BLACK)
	draw_string(f, Vector2(12, 22), "Toca para saltar", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.5 * a))
