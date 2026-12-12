extends Node2D
## Rayo de magia: sale fino de la varita, se ensancha, ondula como fuego
## y brilla por capas (halo, color, luz y un núcleo blanco), con chispas
## que corren por él y una bola de impacto en la punta.
## Se usa en la pelea (como nodo) y en las cinemáticas (con dibujar()).

var desde := Vector2.ZERO
var hasta := Vector2(100, 0)
var ancho := 14.0
var col := Color.WHITE
var dur := 0.6
var vida := 0.0

func _process(d: float) -> void:
	vida += d
	queue_redraw()
	if vida >= dur:
		queue_free()

func _draw() -> void:
	var prog: float = clamp(vida / 0.12, 0.0, 1.0)          # sale disparado
	var fuerza: float = 1.0 - clamp((vida - dur * 0.45) / (dur * 0.55), 0.0, 1.0)  # se apaga
	dibujar(self, desde, hasta, ancho * fuerza, col, vida, prog)

## Dibuja el rayo en cualquier lienzo (ci). prog va de 0 a 1: cuánto ha avanzado.
static func dibujar(ci: CanvasItem, a: Vector2, b: Vector2, ancho: float, c: Color, t: float, prog: float) -> void:
	if ancho < 1.0 or prog <= 0.0:
		return
	var fin: Vector2 = a.lerp(b, prog)
	var largo: float = (fin - a).length()
	if largo < 2.0:
		return
	var dir: Vector2 = (fin - a) / largo
	var nor := Vector2(-dir.y, dir.x)
	var pasos: int = int(clamp(largo / 8.0, 6.0, 90.0))
	# [grosor relativo, color]: de fuera hacia dentro
	var capas := [[2.4, Color(c, 0.14)], [1.6, Color(c, 0.32)], [1.0, Color(c.lightened(0.1), 0.95)],
		[0.6, c.lightened(0.55)], [0.28, Color.WHITE]]
	for capa in capas:
		var arriba := PackedVector2Array()
		var abajo := PackedVector2Array()
		for i in pasos + 1:
			var u: float = float(i) / pasos
			var p: Vector2 = a + dir * largo * u
			var forma: float = min(1.0, 0.3 + u * 4.0)  # fino en la varita
			var onda: float = 1.0 + 0.2 * sin(u * 22.0 - t * 38.0) + 0.1 * sin(u * 51.0 + t * 21.0)
			var w: float = max(0.5, ancho * float(capa[0]) * 0.5 * forma * onda)
			arriba.append(p + nor * w)
			abajo.append(p - nor * w)
		abajo.reverse()
		ci.draw_colored_polygon(arriba + abajo, capa[1])
	# destello en la boca de la varita
	ci.draw_circle(a, ancho * 0.8 + sin(t * 47.0) * 1.5, Color(c, 0.4))
	ci.draw_circle(a, ancho * 0.45, Color.WHITE)
	# chispas que corren por el rayo
	for k in 16:
		var u: float = fmod(k * 0.137 + t * 2.4, 1.0)
		var p: Vector2 = a + (fin - a) * u + nor * sin(k * 7.3 + t * 19.0) * ancho * 0.9
		var s: float = 2.0 + float(k % 3)
		ci.draw_rect(Rect2(p.round() - Vector2(s, s) / 2, Vector2(s, s)), c.lightened(0.7) if k % 2 else Color.WHITE)
	# bola de impacto en la punta, con picos de luz
	var r: float = ancho * 1.1 + sin(t * 31.0) * 2.0
	ci.draw_circle(fin, r * 1.4, Color(c, 0.25))
	ci.draw_circle(fin, r, c.lightened(0.45))
	ci.draw_circle(fin, r * 0.5, Color.WHITE)
	for k in 6:
		var ang: float = TAU * k / 6.0 + t * 6.0
		ci.draw_line(fin, fin + Vector2.from_angle(ang) * r * 2.0, Color(c.lightened(0.6), 0.7), 2.0)
