extends Node2D
## Dibuja el escenario (cielo, montañas, capa media y suelo) con efecto de profundidad.

var etapa := 0
var cam := 0.0       # posición de la cámara en unidades del mundo
var horizonte := 104.0

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	var f: Dictionary = Arte.fondo(etapa)
	var w := get_viewport_rect().size.x / scale.x + 2.0
	var h := get_viewport_rect().size.y / scale.y + 2.0
	draw_texture_rect(f["cielo"], Rect2(0, 0, w, horizonte), false)
	_repetir(f["lejos"], cam * 0.15, horizonte - 110 + 4, w)
	_repetir(f["medio"], cam * 0.45, horizonte - 130 + 8, w)
	var suelo: Texture2D = f["suelo"]
	_repetir(suelo, cam, horizonte, w)
	draw_rect(Rect2(0, horizonte + suelo.get_height(), w, h), Color("#140f18"))

func _repetir(tex: Texture2D, off: float, y: float, w: float) -> void:
	var tw := tex.get_width()
	var x := -fposmod(off, tw)
	while x < w:
		draw_texture(tex, Vector2(round(x), y))
		x += tw
