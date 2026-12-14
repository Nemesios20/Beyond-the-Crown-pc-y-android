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
	"mano2": "La que teje en la oscuridad",
	"mano2b": "Sin velo, sin piedad",
	"final": "Uno de los ocho",
	"final2": "La línea que nadie le dio",
}
## Color de cada jefe que no es una persona
const COLORES := {"golem": "#6ac060", "guardian": "#4a6ad0", "caudillo": "#ff8a30", "mercader": "#e0b040",
	"mano1": "#b060ff", "mano1b": "#c070ff", "mano2": "#b070ff", "mano2b": "#ff60c0", "final": "#a050ff", "final2": "#ff3080", "traidor": "#8040c0", "villano": "#ff3058"}

const DURA := 2.4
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

## v0.7.8 · Ya no tapa el escenario: solo bajan las franjas de cine, y el nombre
## aparece en la franja de abajo mientras el jefe cae del cielo dentro de la pelea.
func _draw() -> void:
	var W := size.x
	var H := size.y
	var entra: float = ease(clamp(t / 0.35, 0.0, 1.0), 0.4)
	var sale: float = clamp((t - (DURA - 0.35)) / 0.35, 0.0, 1.0)
	var a: float = 1.0 - sale
	var franja: float = 46.0 * entra * a
	# un velo muy suave del color del jefe en los bordes
	for k in 6:
		var g: float = 0.05 * (6 - k) / 6.0 * a
		draw_rect(Rect2(0, franja + k * 6, W, 6), Color(col, g))
		draw_rect(Rect2(0, H - franja - (k + 1) * 6, W, 6), Color(col, g))
	# destello corto al aterrizar
	if t > 0.55 and t < 0.75:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (0.75 - t) * 2.5))
	draw_rect(Rect2(0, 0, W, franja), Color.BLACK)
	draw_rect(Rect2(0, H - franja, W, franja), Color.BLACK)
	draw_rect(Rect2(0, franja - 2, W, 2), Color(col, 0.8 * a))
	draw_rect(Rect2(0, H - franja, W, 2), Color(col, 0.8 * a))
	var f := get_theme_default_font()
	draw_string(f, Vector2(12, min(franja, 30.0) - 10), "Toca para saltar", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.45 * a))
	# cartel arriba, a la derecha
	var ca: float = clamp((t - 0.55) / 0.25, 0.0, 1.0) * a
	draw_string(f, Vector2(0, min(franja, 30.0) - 9), cartel, HORIZONTAL_ALIGNMENT_RIGHT, W - 14, 16, Color(col.lightened(0.35), ca))
	# el nombre entra desde la izquierda en la franja de abajo, y el título se escribe al lado
	var px: float = lerp(-W * 0.5, 16.0, ease(clamp((t - 0.6) / 0.35, 0.0, 1.0), 0.4))
	var tam: int = 22 if nombre.length() <= 22 else (18 if nombre.length() <= 28 else 15)
	var base_y: float = H - franja + 30
	draw_string_outline(f, Vector2(px, base_y), nombre, HORIZONTAL_ALIGNMENT_LEFT, W * 0.6, tam, 5, Color(0, 0, 0, a))
	draw_string(f, Vector2(px, base_y), nombre, HORIZONTAL_ALIGNMENT_LEFT, W * 0.6, tam, Color(1, 0.96, 0.88, a))
	if titulo != "":
		var letras: int = int(clamp((t - 0.9) * 40.0, 0.0, titulo.length()))
		draw_string(f, Vector2(W * 0.62, base_y - 2), titulo.substr(0, letras), HORIZONTAL_ALIGNMENT_LEFT, W * 0.36, 13, Color(col.lightened(0.5), a))
