extends "res://scripts/epilogo.gd"
## 0.8.2 · La llegada a un reino: una cinemática corta (unos 8 segundos) que enseña
## cómo es el reino del villano cuando llegas a sus ruinas. Cada reino tiene su música.
##   Aurenmark  (inspirado en Madrid y Castilla): campos de trigo, molinos y torres de pizarra

var reino := "Aurenmark"

## Los reinos que ya tienen su cinemática (los demás llegan en las próximas versiones)
const LISTOS := ["Aurenmark"]
const LEMAS := {
	"Aurenmark": "El reino de los campos dorados",
}

func _ready() -> void:
	super._ready()
	Sonido.musica(reino.to_lower())

func _planos() -> Array:
	var r: Array = []
	match reino:
		"Aurenmark":
			r = [["aur_campos", 4.5, "Siguiendo el rastro de {V}, cruzas la frontera de Aurenmark: trigo hasta donde alcanza la vista, y molinos que giran con el viento caliente."],
				["aur_capital", 4.0, "A lo lejos brilla Aurenmora, la capital: plazas con arcos de ladrillo, balcones de hierro y torres de pizarra con punta de oro."],
				["aur_ruinas", 3.5, "Y en una colina, solo, el castillo en ruinas donde {V} tiene a {F}."]]
	for k in r.size():
		r[k][2] = Historia.f(r[k][2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	if n == 0:
		Sonido.tocar("viento", 0.8)

func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color("#07040e"))
	match planos[n][0]:
		"aur_campos": _aur_campos(w, hh)
		"aur_capital": _aur_capital(w, hh)
		"aur_ruinas": _aur_ruinas(w, hh)
	# el nombre del reino, grande, en el primer plano
	if n == 0:
		var a: float = clamp((t - 0.4) / 0.6, 0.0, 1.0)
		var f := ThemeDB.fallback_font
		var titulo := reino.to_upper()
		var tw := f.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
		draw_string_outline(f, Vector2((w - tw) / 2, 64), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 8, Color(0.1, 0.05, 0.02, a))
		draw_string(f, Vector2((w - tw) / 2, 64), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(1.0, 0.86, 0.4, a))
		var lema: String = LEMAS.get(reino, "")
		var lw := f.get_string_size(lema, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string_outline(f, Vector2((w - lw) / 2, 88), lema, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, a))
		draw_string(f, Vector2((w - lw) / 2, 88), lema, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.97, 0.9, a))
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.55))
	var dur: float = dur_plano()
	var fade: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if fade > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(fade, 0.0, 1.0)))

# ---------------------------------------------------------
# Aurenmark
# ---------------------------------------------------------
func _molino(base: Vector2, e: float, giro: float) -> void:
	draw_colored_polygon(PackedVector2Array([base + Vector2(-7, 0) * e, base + Vector2(-5, -26) * e, base + Vector2(5, -26) * e, base + Vector2(7, 0) * e]), Color("#f4efe4"))
	draw_colored_polygon(PackedVector2Array([base + Vector2(-7, -26) * e, base + Vector2(0, -33) * e, base + Vector2(7, -26) * e]), Color("#5a4038"))
	draw_rect(Rect2(base + Vector2(-2, -8) * e, Vector2(4, 8) * e), Color("#5a4038"))
	var eje := base + Vector2(0, -24) * e
	for k in 4:
		var ang := giro + k * PI / 2
		var d := Vector2(cos(ang), sin(ang))
		var lado := Vector2(-d.y, d.x)
		draw_line(eje, eje + d * 20 * e, Color("#4a3a2a"), 1.5 * e)
		draw_colored_polygon(PackedVector2Array([eje + d * 5 * e, eje + d * 20 * e, eje + d * 20 * e + lado * 4 * e, eje + d * 5 * e + lado * 4 * e]), Color("#e8dcc0", 0.9))
	draw_circle(eje, 1.5 * e, Color("#2a2020"))

func _cielo_aur(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#2a5ab8"), Color("#f6c27a"))
	draw_circle(Vector2(w * 0.78, hh * 0.3), 26, Color("#fff2c0"))
	draw_circle(Vector2(w * 0.78, hh * 0.3), 40, Color(1, 0.95, 0.75, 0.2))

func _aur_campos(w: float, hh: float) -> void:
	_cielo_aur(w, hh)
	var pan := t * 22.0   # la cámara se desliza despacio hacia la derecha
	# colinas lejanas
	var col := PackedVector2Array([Vector2(0, hh)])
	for i in 33:
		var x := i * w / 32.0
		col.append(Vector2(x, hh * 0.52 - sin((x + pan * 0.3) * 0.012) * 18 - sin((x + pan * 0.3) * 0.031) * 8))
	col.append(Vector2(w, hh))
	draw_colored_polygon(col, Color("#c09a58"))
	# molinos sobre las colinas
	for k in 4:
		var mx := fposmod(k * 190.0 + 60 - pan * 0.5, w + 200) - 60
		var my := hh * 0.52 - sin((mx + pan * 0.3) * 0.012) * 18 - sin((mx + pan * 0.3) * 0.031) * 8 + 4
		_molino(Vector2(mx, my), 1.3 + (k % 2) * 0.3, total * 1.2 + k)
	# el campo de trigo, en franjas que se mecen
	for j in 9:
		var y := hh * 0.6 + j * 16.0
		var c := Color("#e0b850").lerp(Color("#b08030"), j / 9.0)
		draw_rect(Rect2(0, y, w, 17), c)
		for i in 26:
			var x := fposmod(i * 29.0 + j * 13.0 - pan * (0.8 + j * 0.15), w + 30) - 15
			var mece := sin(total * 2.0 + i * 0.7 + j) * 2.0
			draw_line(Vector2(x, y + 12), Vector2(x + mece, y - 2 - j * 0.5), Color("#f8e08a"), 1.5)
			draw_circle(Vector2(x + mece, y - 3 - j * 0.5), 1.5 + j * 0.12, Color("#ffe9a0"))
	# el camino de tierra que cruza el campo, y tú en él
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.4, hh * 0.6), Vector2(w * 0.46, hh * 0.6), Vector2(w * 0.62, hh), Vector2(w * 0.3, hh)]), Color("#b89060"))
	_persona("heroe", Vector2(w * 0.47, hh * 0.86), 2.6, "quieto", 1)

func _aur_capital(w: float, hh: float) -> void:
	_cielo_aur(w, hh)
	var zoom: float = 1.0 + t * 0.03
	var c := Vector2(w / 2, hh * 0.72)
	# palacio blanco al fondo, con muchas ventanas
	var pal := Rect2(c.x - 220 * zoom, c.y - 120 * zoom, 440 * zoom, 70 * zoom)
	draw_rect(pal, Color("#efe6d4"))
	for i in 18:
		for j in 2:
			draw_rect(Rect2(pal.position.x + 10 * zoom + i * 24 * zoom, pal.position.y + 14 * zoom + j * 28 * zoom, 8 * zoom, 14 * zoom), Color("#4a5a7a"))
	# torres de pizarra con chapitel y bola de oro
	for k in 4:
		var tx: float = c.x + (-190 + k * 126) * zoom
		draw_rect(Rect2(tx - 14 * zoom, c.y - 150 * zoom, 28 * zoom, 100 * zoom), Color("#c8a080"))
		draw_colored_polygon(PackedVector2Array([Vector2(tx - 18 * zoom, c.y - 150 * zoom), Vector2(tx, c.y - 200 * zoom), Vector2(tx + 18 * zoom, c.y - 150 * zoom)]), Color("#3a4250"))
		draw_line(Vector2(tx, c.y - 200 * zoom), Vector2(tx, c.y - 214 * zoom), Color("#3a4250"), 2)
		draw_circle(Vector2(tx, c.y - 216 * zoom), 3 * zoom, Color("#e0c050"))
	# la plaza: fachada de ladrillo rojo con arcos abajo y balcones de hierro arriba
	var fx := c.x - 260 * zoom
	draw_rect(Rect2(fx, c.y - 70 * zoom, 520 * zoom, 90 * zoom), Color("#a85a3a"))
	for i in 13:
		var ax := fx + 8 * zoom + i * 40 * zoom
		draw_rect(Rect2(ax, c.y - 8 * zoom, 26 * zoom, 28 * zoom), Color("#3a2018"))
		draw_circle(Vector2(ax + 13 * zoom, c.y - 8 * zoom), 13 * zoom, Color("#3a2018"))
		draw_rect(Rect2(ax + 4 * zoom, c.y - 60 * zoom, 18 * zoom, 22 * zoom), Color("#2a3048"))
		draw_line(Vector2(ax, c.y - 38 * zoom), Vector2(ax + 26 * zoom, c.y - 38 * zoom), Color("#1a1a20"), 2)
		for b in 4:
			draw_line(Vector2(ax + 3 * zoom + b * 7 * zoom, c.y - 38 * zoom), Vector2(ax + 3 * zoom + b * 7 * zoom, c.y - 30 * zoom), Color("#1a1a20"), 1)
	draw_rect(Rect2(fx, c.y - 72 * zoom, 520 * zoom, 4 * zoom), Color("#c8b490"))
	# el suelo de la plaza y estandartes rojo y oro que se mueven
	draw_rect(Rect2(0, c.y + 20 * zoom, w, hh), Color("#c8b490"))
	for k in 3:
		var sx: float = c.x + (-150 + k * 150) * zoom
		var ola := sin(total * 3.0 + k) * 3.0
		draw_line(Vector2(sx, c.y - 72 * zoom), Vector2(sx, c.y - 110 * zoom), Color("#4a3a2a"), 2)
		draw_colored_polygon(PackedVector2Array([Vector2(sx, c.y - 108 * zoom), Vector2(sx + 30 * zoom, c.y - 104 * zoom + ola), Vector2(sx + 30 * zoom, c.y - 88 * zoom + ola), Vector2(sx, c.y - 92 * zoom)]), Color("#b02a2a"))
		draw_line(Vector2(sx, c.y - 100 * zoom), Vector2(sx + 30 * zoom, c.y - 96 * zoom + ola), Color("#e0b030"), 3)
	# palomas que cruzan el cielo
	for k in 5:
		var px := fposmod(k * 90.0 + total * 60.0, w + 40) - 20
		var py := hh * 0.15 + k * 9.0 + sin(total * 4 + k) * 3
		var ala := sin(total * 12 + k) * 3
		draw_line(Vector2(px - 4, py - ala), Vector2(px, py), Color("#3a3a48"), 1.5)
		draw_line(Vector2(px + 4, py - ala), Vector2(px, py), Color("#3a3a48"), 1.5)

func _aur_ruinas(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#3a2a6a"), Color("#e8905a"))
	var acerca: float = 1.0 + t * 0.06
	var c := Vector2(w * 0.55, hh * 0.62)
	# la colina
	draw_colored_polygon(PackedVector2Array([Vector2(0, hh), Vector2(0, hh * 0.78), c + Vector2(-140, 10) * acerca, c + Vector2(120, 6) * acerca, Vector2(w, hh * 0.8), Vector2(w, hh)]), Color("#7a5a32"))
	# el castillo roto
	var piedra := Color("#6a5a48")
	draw_rect(Rect2(c + Vector2(-90, -40) * acerca, Vector2(180, 46) * acerca), piedra)
	for k in 9:
		if k != 3 and k != 6:
			draw_rect(Rect2(c + Vector2(-90 + k * 20, -48) * acerca, Vector2(10, 8) * acerca), piedra)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-50, -40) * acerca, c + Vector2(-50, -120) * acerca, c + Vector2(-20, -132) * acerca, c + Vector2(-8, -110) * acerca, c + Vector2(4, -118) * acerca, c + Vector2(4, -40) * acerca]), piedra.darkened(0.15))
	draw_rect(Rect2(c + Vector2(-30, -96) * acerca, Vector2(10, 14) * acerca), Color(1.0, 0.4, 0.3, 0.6 + 0.4 * sin(total * 3)))
	draw_rect(Rect2(c + Vector2(50, -80) * acerca, Vector2(22, 40) * acerca), piedra.darkened(0.1))
	# humo oscuro de la magia del villano
	for k in 6:
		var y := fposmod(-total * 18.0 + k * 26.0, 150.0)
		draw_circle(c + Vector2(-25 + sin(total + k) * 8, -130 - y) * acerca, (8 + y * 0.12) * acerca, Color(0.2, 0.1, 0.15, 0.4 * (1.0 - y / 150.0)))
	# trigo delante, y tú mirando las ruinas de espaldas
	for i in 60:
		var x := i * w / 59.0
		var mece := sin(total * 2.0 + i) * 2.0
		draw_line(Vector2(x, hh), Vector2(x + mece, hh - 22 - (i % 3) * 5), Color("#d8b050"), 2)
	_persona("heroe", Vector2(w * 0.2, hh * 0.98), 3.2, "quieto", 1)
