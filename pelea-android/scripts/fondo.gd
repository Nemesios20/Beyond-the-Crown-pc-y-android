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
	if etapa == 1:
		_publico(w)
	var suelo: Texture2D = f["suelo"]
	_repetir(suelo, cam, horizonte, w)
	draw_rect(Rect2(0, horizonte + suelo.get_height(), w, h), Color("#140f18"))

func _repetir(tex: Texture2D, off: float, y: float, w: float) -> void:
	var tw := tex.get_width()
	var x := -fposmod(off, tw)
	while x < w:
		draw_texture(tex, Vector2(round(x), y))
		x += tw

## 0.8.8 · El público del torneo: cabezas que asoman por encima de la muralla y saltan,
## con pañuelos de los colores de las tres escuelas
func _publico(w: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var y0 := horizonte - 130 + 8 + 66
	var off := -fposmod(cam * 0.45, 320.0)
	var colores := [Color("#2f6fdf"), Color("#d33a3a"), Color("#e8b000")]
	var pieles := [Color("#f0c8a0"), Color("#c89070"), Color("#8a5a3a"), Color("#f4d8c0")]
	var x0 := off
	while x0 < w:
		for k in 80:
			var lx := k * 4 + 2
			var en_torre := false
			for tw in 3:
				var tx := 30 + tw * 105
				if lx > tx - 3 and lx < tx + 37:
					en_torre = true
			if en_torre:
				continue
			var salto: float = max(0.0, sin(t * (3.0 + (k % 5) * 0.4) + k * 1.7)) * 2.0
			var hx := x0 + lx
			var hy := y0 - salto - (k % 2)
			draw_rect(Rect2(hx - 1, hy + 2, 3, 3), colores[k % 3])
			draw_rect(Rect2(hx - 1, hy, 3, 2), pieles[(k * 7) % 4])
			if k % 6 == 0 and salto > 1.2:
				draw_rect(Rect2(hx + 2, hy - 3, 1, 3), pieles[(k * 7) % 4])
				draw_rect(Rect2(hx + 2, hy - 5, 2, 2), colores[(k / 6) % 3])
		x0 += 320.0
