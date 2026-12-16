extends "res://scripts/epilogo.gd"
## 0.8.2 · La llegada a un reino: una cinemática corta (unos 8 segundos) que enseña
## cómo es el reino del villano cuando llegas a sus ruinas. Cada reino tiene su música.
##   Aurenmark  (inspirado en Madrid y Castilla): campos de trigo, molinos y torres de pizarra
##   Valderach  (inspirado en los Alpes suizos): picos nevados, lagos, chozas de madera y minas
##   Isla Brumosa (inspirado en Irlanda): acantilados, colinas verdes, puertos de colores y niebla
##   Cenizal    (inspirado en Nápoles y el Vesubio): un volcán, una bahía y casas de colores apiñadas
##   Mareluz    (inspirado en la Zona Colonial de Santo Domingo): puerto, calles de piedra y una fortaleza

var reino := "Aurenmark"

## Los reinos que ya tienen su cinemática (los demás llegan en las próximas versiones)
## 0.8.5 · vas de incógnito: capa de viaje marrón y la vara escondida
const VIAJERO := {"viajero": true}
const LISTOS := ["Aurenmark", "Valderach", "Isla Brumosa", "Cenizal", "Mareluz"]
const LEMAS := {
	"Aurenmark": "El reino de los campos dorados",
	"Valderach": "El reino de las cumbres de cristal",
	"Isla Brumosa": "El reino que la niebla esconde",
	"Cenizal": "El reino a los pies del fuego",
	"Mareluz": "El reino del puerto más antiguo",
}

func _ready() -> void:
	super._ready()
	Sonido.musica(reino.to_lower().replace(" ", "_"))   # "Isla Brumosa" -> isla_brumosa.ogg

func _planos() -> Array:
	var r: Array = []
	match reino:
		"Aurenmark":
			r = [["aur_campos", 4.5, "Siguiendo el rastro de {V}, cruzas la frontera de Aurenmark: trigo hasta donde alcanza la vista, y molinos que giran con el viento caliente."],
				["aur_capital", 4.0, "A lo lejos brilla Aurenmora, la capital: plazas con arcos de ladrillo, balcones de hierro y torres de pizarra con punta de oro."],
				["aur_ruinas", 3.5, "Y en una colina, solo, el castillo en ruinas donde {V} tiene a {F}."]]
		"Valderach":
			r = [["val_valle", 4.5, "Siguiendo el rastro de {V}, entras en Valderach: picos blancos que tocan las nubes, y un lago tan quieto que el cielo se ve dos veces."],
				["val_capital", 4.0, "En la ladera duerme Cumbrealta, la capital: casas de madera con flores en los balcones, campanas de vaca y humo de chimeneas."],
				["val_ruinas", 3.5, "Y arriba, en un risco, la fortaleza en ruinas sobre la mina vieja. Allí tiene {V} a {F}."]]
		"Isla Brumosa":
			r = [["isla_costa", 4.5, "Siguiendo el rastro de {V}, cruzas el mar hasta Isla Brumosa: acantilados altísimos, colinas verdes y una niebla que nunca se va del todo."],
				["isla_capital", 4.0, "En la bahía está Brumaverde, la capital: casas de colores junto al puerto, barcas de pesca y gaviotas que no paran de gritar."],
				["isla_ruinas", 3.5, "Y en el cabo, entre la niebla, la torre redonda en ruinas. Allí tiene {V} a {F}."]]
		"Cenizal":
			r = [["cen_bahia", 4.5, "Siguiendo el rastro de {V}, llegas a Cenizal: una bahía azul, y detrás, enorme, el Monte Brasa echando humo."],
				["cen_capital", 4.0, "Ascuaria, la capital, sube por la ladera: callejones estrechos, ropa tendida de balcón a balcón, cúpulas y olor a pan recién hecho."],
				["cen_ruinas", 3.5, "Y bajo el volcán, la ciudad antigua que la ceniza enterró. Allí tiene {V} a {F}."]]
		"Mareluz":
			r = [["mar_puerto", 4.5, "Siguiendo el rastro de {V}, llegas a Mareluz: un mar turquesa, palmeras y barcos de vela de todos los reinos en el puerto."],
				["mar_capital", 4.0, "Puerto Coral, la capital: calles de piedra, casas de colores con balcones de madera, una catedral dorada y música en cada esquina."],
				["mar_ruinas", 3.5, "Y junto a la desembocadura del río, la vieja fortaleza de coral, en ruinas. Allí tiene {V} a {F}."]]
	for k in r.size():
		r[k][2] = Historia.f(r[k][2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	if n == 0:
		Sonido.tocar("viento", 0.8)
	if reino == "Cenizal" and n == 2:
		Sonido.tocar("retumbo", 0.8)
	if reino == "Valderach" and n == 1:
		Sonido.repetir("campana", 2, 1.4)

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
		"val_valle": _val_valle(w, hh)
		"val_capital": _val_capital(w, hh)
		"val_ruinas": _val_ruinas(w, hh)
		"isla_costa": _isla_costa(w, hh)
		"isla_capital": _isla_capital(w, hh)
		"isla_ruinas": _isla_ruinas(w, hh)
		"cen_bahia": _cen_bahia(w, hh)
		"cen_capital": _cen_capital(w, hh)
		"cen_ruinas": _cen_ruinas(w, hh)
		"mar_puerto": _mar_puerto(w, hh)
		"mar_capital": _mar_capital(w, hh)
		"mar_ruinas": _mar_ruinas(w, hh)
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
			var x := fposmod(i * 29.0 + j * 13.0, w + 30) - 15
			var mece := sin(total * 2.0 + i * 0.7 + j) * 2.0
			draw_line(Vector2(x, y + 12), Vector2(x + mece, y - 2 - j * 0.5), Color("#f8e08a"), 1.5)
			draw_circle(Vector2(x + mece, y - 3 - j * 0.5), 1.5 + j * 0.12, Color("#ffe9a0"))
	# el camino de tierra que cruza el campo; 0.9.0 · tú caminas por él, alejándote
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.4, hh * 0.6), Vector2(w * 0.46, hh * 0.6), Vector2(w * 0.62, hh), Vector2(w * 0.3, hh)]), Color("#b89060"))
	var u: float = clamp(t / 4.5, 0.0, 1.0)
	var py: float = lerp(hh * 0.97, hh * 0.7, u)
	var px: float = lerp(w * 0.46, w * 0.435, u)
	_persona("heroe", Vector2(px, py), lerp(2.6, 1.4, u), "camina", 1, VIAJERO)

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
	# el suelo de la plaza y estandartes del reino (azul noche, borde blanco y sol de oro) que se mueven
	draw_rect(Rect2(0, c.y + 20 * zoom, w, hh), Color("#c8b490"))
	for k in 3:
		var sx: float = c.x + (-150 + k * 150) * zoom
		var ola := sin(total * 3.0 + k) * 3.0
		draw_line(Vector2(sx, c.y - 72 * zoom), Vector2(sx, c.y - 110 * zoom), Color("#4a3a2a"), 2)
		var tela := PackedVector2Array([Vector2(sx, c.y - 108 * zoom), Vector2(sx + 30 * zoom, c.y - 104 * zoom + ola), Vector2(sx + 30 * zoom, c.y - 88 * zoom + ola), Vector2(sx, c.y - 92 * zoom)])
		draw_colored_polygon(tela, Color("#1c2a5a"))
		draw_polyline(PackedVector2Array([tela[0], tela[1], tela[2], tela[3], tela[0]]), Color("#f4efe4"), 1.5)
		draw_circle(Vector2(sx + 15 * zoom, c.y - 98 * zoom + ola * 0.5), 4 * zoom, Color("#e0b030"))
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
	_persona("heroe", Vector2(w * 0.2, hh * 0.98), 3.2, "quieto", 1, VIAJERO)

# ---------------------------------------------------------
# Valderach
# ---------------------------------------------------------
func _cielo_val(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#2a5aa0"), Color("#d8ecff"))

## Una cordillera de picos con nieve arriba
func _picos(w: float, base: float, alto: float, desliza: float, roca: Color, semilla: float) -> void:
	var pts := PackedVector2Array([Vector2(0, base + 200)])
	var nieve := PackedVector2Array()
	for i in 41:
		var x := i * w / 40.0
		var u := (x + desliza) * 0.012 + semilla
		var y: float = base - abs(sin(u)) * alto - abs(sin(u * 2.3)) * alto * 0.35
		pts.append(Vector2(x, y))
	pts.append(Vector2(w, base + 200))
	draw_colored_polygon(pts, roca)
	# la nieve: la mitad de arriba de cada pico
	for i in range(1, pts.size() - 2):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		if a.y < base - alto * 0.55 or b.y < base - alto * 0.55:
			draw_colored_polygon(PackedVector2Array([a, b, Vector2(b.x, min(b.y + alto * 0.25, base)), Vector2(a.x, min(a.y + alto * 0.25, base))]), Color("#f2f6fc"))

func _pino(base: Vector2, e: float, con_nieve: bool) -> void:
	draw_rect(Rect2(base + Vector2(-1.5, -6) * e, Vector2(3, 6) * e), Color("#4a2e1e"))
	for k in 3:
		var y := -6 - k * 9
		draw_colored_polygon(PackedVector2Array([base + Vector2(-10 + k * 2, y) * e, base + Vector2(0, y - 14) * e, base + Vector2(10 - k * 2, y) * e]), Color("#1c4a34"))
		if con_nieve:
			draw_line(base + Vector2(-6 + k * 2, y - 5) * e, base + Vector2(0, y - 13) * e, Color("#f2f6fc"), 1.5 * e)

func _choza(base: Vector2, e: float, flores: bool) -> void:
	draw_rect(Rect2(base + Vector2(-20, -24) * e, Vector2(40, 24) * e), Color("#7a4a26"))
	for j in 4:
		draw_line(base + Vector2(-20, -20 + j * 6) * e, base + Vector2(20, -20 + j * 6) * e, Color("#5a3418"), 1)
	draw_colored_polygon(PackedVector2Array([base + Vector2(-26, -22) * e, base + Vector2(0, -44) * e, base + Vector2(26, -22) * e]), Color("#3a2418"))
	draw_colored_polygon(PackedVector2Array([base + Vector2(-22, -26) * e, base + Vector2(0, -44) * e, base + Vector2(22, -26) * e, base + Vector2(0, -38) * e]), Color("#f2f6fc"))
	draw_rect(Rect2(base + Vector2(-12, -18) * e, Vector2(8, 8) * e), Color("#ffcf60"))
	draw_rect(Rect2(base + Vector2(5, -18) * e, Vector2(8, 8) * e), Color("#ffcf60"))
	if flores:
		for k in 5:
			draw_circle(base + Vector2(-12 + k * 2, -9) * e, 1.4 * e, [Color("#e04060"), Color("#f0e040"), Color("#e04060")][k % 3])
			draw_circle(base + Vector2(5 + k * 2, -9) * e, 1.4 * e, [Color("#f0e040"), Color("#e04060"), Color("#ffffff")][k % 3])
		draw_rect(Rect2(base + Vector2(-14, -10) * e, Vector2(30, 2) * e), Color("#5a3418"))

func _val_valle(w: float, hh: float) -> void:
	_cielo_val(w, hh)
	var pan := t * 18.0
	_picos(w, hh * 0.5, hh * 0.32, pan * 0.2, Color("#7a8aa8"), 0.0)
	_picos(w, hh * 0.58, hh * 0.22, pan * 0.4, Color("#5a6a88"), 1.7)
	# el lago que refleja el cielo y los picos
	draw_rect(Rect2(0, hh * 0.6, w, hh * 0.14), Color("#5a9ad0"))
	for k in 7:
		var y := hh * 0.62 + k * 5.0
		var x := fposmod(k * 83.0 + total * 14.0, w)
		draw_line(Vector2(x, y), Vector2(x + 40, y), Color("#c8e6ff", 0.7), 1.5)
	# prado verde con flores y pinos
	draw_rect(Rect2(0, hh * 0.72, w, hh * 0.3), Color("#4a8a4a"))
	for i in 40:
		var x := fposmod(i * 47.0 - pan * 1.2, w + 20) - 10
		draw_circle(Vector2(x, hh * 0.76 + (i % 5) * 9.0), 1.6, [Color("#f0e040"), Color("#ffffff"), Color("#c060e0")][i % 3])
	for k in 6:
		var px := fposmod(k * 150.0 + 40 - pan * 1.5, w + 120) - 60
		_pino(Vector2(px, hh * 0.78 + (k % 2) * 10), 1.6 + (k % 3) * 0.3, false)
	# tú en el camino, mirando el valle
	_persona("heroe", Vector2(w * 0.5, hh * 0.92), 2.6, "quieto", 1, VIAJERO)

func _val_capital(w: float, hh: float) -> void:
	_cielo_val(w, hh)
	var zoom: float = 1.0 + t * 0.03
	_picos(w, hh * 0.45, hh * 0.3, 0.0, Color("#7a8aa8"), 0.6)
	var c := Vector2(w / 2, hh * 0.78)
	# 0.9.0 · la ladera entera, desde detrás de la fila más alta hasta abajo: ninguna casa flota
	var cima: float = c.y - 124 * zoom
	var ladera := PackedVector2Array([Vector2(-10, hh + 10)])
	for i in 21:
		var x := -10 + i * (w + 20) / 20.0
		ladera.append(Vector2(x, cima - sin(i * 0.45) * 6 + abs(x - w * 0.55) * 0.06))
	ladera.append(Vector2(w + 10, hh + 10))
	draw_colored_polygon(ladera, Color("#3f7a42"))
	# terrazas: una franja de tierra y hierba bajo cada fila de casas
	for fila in 3:
		var fy: float = c.y - (110 - fila * 50) * zoom
		draw_rect(Rect2(-10, fy - 2 * zoom, w + 20, (50 + 4) * zoom), Color("#4a8a4a").lerp(Color("#5a9a50"), fila / 2.0))
		draw_rect(Rect2(-10, fy - 2 * zoom, w + 20, 3 * zoom), Color("#2f5a32"))
	# 0.9.5 · cada fila con sus propias casas, separadas, para que no se monten unas sobre otras
	var filas := [[-270, -170, -70, 30, 130], [-290, -105, 105, 290], [-200, 0, 200]]
	for fila in 3:
		for k in filas[fila].size():
			var bx: float = c.x + float(filas[fila][k]) * zoom
			var by: float = c.y - (110 - fila * 50) * zoom
			_choza(Vector2(bx, by), (0.9 + fila * 0.35) * zoom, fila == 2)
			# humo de la chimenea
			var y := fposmod(total * 16.0 + k * 9.0, 40.0)
			draw_circle(Vector2(bx + 12 * zoom, by - 46 * zoom - y), 3 + y * 0.12, Color(0.85, 0.88, 0.95, 0.5 * (1.0 - y / 40.0)))
		if fila == 0:
			# la torre del reloj, en la terraza de atrás, con la bandera inventada del reino
			var tx := c.x + 225 * zoom
			var base: float = c.y - 110 * zoom
			draw_rect(Rect2(tx - 12 * zoom, base - 80 * zoom, 24 * zoom, 80 * zoom), Color("#e8e0d0"))
			draw_colored_polygon(PackedVector2Array([Vector2(tx - 16 * zoom, base - 80 * zoom), Vector2(tx, base - 106 * zoom), Vector2(tx + 16 * zoom, base - 80 * zoom)]), Color("#3a2418"))
			var reloj := Vector2(tx, base - 64 * zoom)
			draw_circle(reloj, 7 * zoom, Color("#f4efe4"))
			draw_line(reloj, reloj + Vector2(0, -5 * zoom), Color("#1a1a20"), 1.5)
			draw_line(reloj, reloj + Vector2(4 * zoom, 0), Color("#1a1a20"), 1.5)
			var ola := sin(total * 3.0) * 3.0
			var mastil := Vector2(tx, base - 106 * zoom)
			draw_line(mastil, mastil + Vector2(0, -26 * zoom), Color("#4a3a2a"), 2)
			var tp := mastil + Vector2(0, -26 * zoom)
			var tela := PackedVector2Array([tp, tp + Vector2(28 * zoom, 4 * zoom + ola), tp + Vector2(28 * zoom, 20 * zoom + ola), tp + Vector2(0, 16 * zoom)])
			draw_colored_polygon(tela, Color("#1e5a3a"))
			draw_polyline(PackedVector2Array([tela[0], tela[1], tela[2], tela[3], tela[0]]), Color("#b8c4d0"), 1.5)
			var mc := tp + Vector2(14 * zoom, 12 * zoom + ola * 0.5)
			draw_colored_polygon(PackedVector2Array([mc + Vector2(-8, 4) * zoom, mc + Vector2(0, -5) * zoom, mc + Vector2(8, 4) * zoom]), Color("#eef2f6"))
	# vacas con campana pastando delante
	for k in 3:
		var vx := fposmod(k * 210.0 + 80 + total * 6.0, w + 80) - 40
		var vy := hh * 0.92 + (k % 2) * 8
		draw_rect(Rect2(vx - 12, vy - 10, 24, 10), Color("#f4efe4"))
		draw_rect(Rect2(vx - 6, vy - 10, 8, 6), Color("#5a3a22"))
		draw_rect(Rect2(vx + 10, vy - 13, 7, 7), Color("#f4efe4"))
		for p in 4:
			draw_rect(Rect2(vx - 11 + p * 7, vy, 2, 5), Color("#3a2a20"))
		draw_circle(Vector2(vx + 12, vy - 4 + sin(total * 6 + k) * 0.8), 2.2, Color("#e0b030"))

func _val_ruinas(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#1a2238"), Color("#7a8aa8"))
	var acerca: float = 1.0 + t * 0.06
	var c := Vector2(w * 0.55, hh * 0.6)
	_picos(w, hh * 0.55, hh * 0.3, 0.0, Color("#3a4560"), 2.4)
	# el risco
	draw_colored_polygon(PackedVector2Array([Vector2(0, hh), Vector2(0, hh * 0.7), c + Vector2(-110, 6) * acerca, c + Vector2(90, 0) * acerca, Vector2(w, hh * 0.85), Vector2(w, hh)]), Color("#4a505e"))
	# la fortaleza rota y la boca de la mina debajo
	var piedra := Color("#6a6e78")
	draw_rect(Rect2(c + Vector2(-80, -50) * acerca, Vector2(60, 56) * acerca), piedra)
	draw_rect(Rect2(c + Vector2(10, -84) * acerca, Vector2(40, 90) * acerca), piedra.darkened(0.12))
	draw_colored_polygon(PackedVector2Array([c + Vector2(10, -84) * acerca, c + Vector2(28, -100) * acerca, c + Vector2(50, -84) * acerca]), piedra.darkened(0.12))
	draw_rect(Rect2(c + Vector2(22, -64) * acerca, Vector2(10, 14) * acerca), Color(1.0, 0.4, 0.3, 0.6 + 0.4 * sin(total * 3)))
	draw_rect(Rect2(c + Vector2(-30, 10) * acerca, Vector2(30, 30) * acerca), Color("#14101a"))
	draw_rect(Rect2(c + Vector2(-34, 6) * acerca, Vector2(38, 5) * acerca), Color("#7a5232"))
	# la tormenta de nieve: copos que cruzan de lado
	for k in 90:
		var x := fposmod(k * 37.0 + total * (140.0 + (k % 5) * 30.0), w + 40) - 20
		var y := fposmod(k * 53.0 + total * (40.0 + (k % 3) * 20.0), hh)
		draw_circle(Vector2(x, y), 1.0 + (k % 3) * 0.7, Color(1, 1, 1, 0.75))
	_persona("heroe", Vector2(w * 0.2, hh * 0.98), 3.2, "quieto", 1, VIAJERO)

# ---------------------------------------------------------
# Isla Brumosa
# ---------------------------------------------------------
func _cielo_isla(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#5a6a78"), Color("#d0dcd8"))

## Bancos de niebla que se deslizan despacio: franjas suaves, más espesas en el centro
func _niebla(w: float, y0: float, alto: float, fuerza: float) -> void:
	var paso := 4.0
	var y := y0 - alto
	while y < y0 + alto:
		var d := (y - y0) / alto
		var base := fuerza * exp(-d * d * 2.5)
		var x := 0.0
		while x < w:
			var ola := 0.55 + 0.45 * sin((x + total * 14.0) * 0.013 + y * 0.05)
			draw_rect(Rect2(x, y, 24, paso), Color(0.9, 0.93, 0.94, base * ola))
			x += 24.0
		y += paso

## Una gaviota que vuela
func _gaviota(p: Vector2, ala: float) -> void:
	draw_line(p, p + Vector2(-6, -ala), Color("#f4f4f4"), 1.5)
	draw_line(p, p + Vector2(6, -ala), Color("#f4f4f4"), 1.5)
	draw_line(p + Vector2(-6, -ala), p + Vector2(-9, -ala + 2), Color("#3a3a40"), 1)
	draw_line(p + Vector2(6, -ala), p + Vector2(9, -ala + 2), Color("#3a3a40"), 1)

func _isla_costa(w: float, hh: float) -> void:
	_cielo_isla(w, hh)
	var pan := t * 16.0
	# el mar con olas que llegan
	draw_rect(Rect2(0, hh * 0.5, w, hh * 0.5), Color("#3e6a74"))
	for k in 14:
		var y := hh * 0.52 + k * 12.0
		var x := fposmod(k * 71.0 - total * 20.0, w + 60) - 30
		draw_line(Vector2(x, y), Vector2(x + 50, y), Color("#a8c8c8", 0.7), 1.5)
	# el acantilado verde a la derecha: arriba hierba, abajo roca, y espuma al pie
	var cx := w * 0.55 - pan
	var roca := PackedVector2Array([Vector2(cx, hh), Vector2(cx + 20, hh * 0.52), Vector2(cx + 120, hh * 0.46), Vector2(w + 40, hh * 0.44), Vector2(w + 40, hh)])
	draw_colored_polygon(roca, Color("#5a5e58"))
	for k in 10:
		var x := cx + 30 + k * 30.0
		draw_line(Vector2(x, hh * 0.5), Vector2(x - 6, hh), Color("#4a4e48"), 2)
	draw_colored_polygon(PackedVector2Array([Vector2(cx + 14, hh * 0.54), Vector2(cx + 20, hh * 0.49), Vector2(cx + 120, hh * 0.43), Vector2(w + 40, hh * 0.41), Vector2(w + 40, hh * 0.48), Vector2(cx + 120, hh * 0.5)]), Color("#4a9a4a"))
	for k in 6:
		var y := hh * 0.9 + sin(total * 2.0 + k) * 4.0
		draw_circle(Vector2(cx + k * 8.0, y), 6, Color(1, 1, 1, 0.6))
	# gaviotas
	for k in 5:
		var px := fposmod(k * 110.0 + total * 40.0, w + 40) - 20
		_gaviota(Vector2(px, hh * 0.18 + k * 10.0 + sin(total * 2 + k) * 4), sin(total * 9 + k) * 4)
	_niebla(w, hh * 0.55, 40, 0.3)
	# tú en lo alto del acantilado, mirando el mar
	_persona("heroe", Vector2(cx + 115, hh * 0.452), 2.4, "quieto", -1, VIAJERO)

func _isla_capital(w: float, hh: float) -> void:
	_cielo_isla(w, hh)
	var zoom: float = 1.0 + t * 0.03
	var c := Vector2(w / 2, hh * 0.7)
	# colinas verdes detrás del pueblo
	draw_colored_polygon(PackedVector2Array([Vector2(0, hh * 0.6), Vector2(w * 0.3, hh * 0.38), Vector2(w * 0.7, hh * 0.44), Vector2(w, hh * 0.36), Vector2(w, hh * 0.7), Vector2(0, hh * 0.7)]), Color("#3e8a4a"))
	# la fila de casas de colores junto al puerto, cada una con su puerta
	var colores := [Color("#d84a3a"), Color("#f0c040"), Color("#3a7ac0"), Color("#5ab070"), Color("#e8e0d0"), Color("#c060a0"), Color("#f08a3a")]
	for k in 11:
		var bx: float = c.x + (-280 + k * 52) * zoom
		var alto: float = (60 + (k * 13) % 20) * zoom
		var col: Color = colores[k % colores.size()]
		draw_rect(Rect2(bx, c.y - alto, 50 * zoom, alto), col)
		draw_rect(Rect2(bx - 2 * zoom, c.y - alto - 8 * zoom, 54 * zoom, 8 * zoom), Color("#3a3a44"))
		draw_rect(Rect2(bx + 8 * zoom, c.y - alto + 12 * zoom, 10 * zoom, 12 * zoom), Color("#2a3a4a"))
		draw_rect(Rect2(bx + 30 * zoom, c.y - alto + 12 * zoom, 10 * zoom, 12 * zoom), Color("#2a3a4a"))
		draw_rect(Rect2(bx + 19 * zoom, c.y - 22 * zoom, 12 * zoom, 22 * zoom), col.darkened(0.45))
		draw_rect(Rect2(bx + 31 * zoom - 4, c.y - 11 * zoom, 2, 2), Color("#e0b030"))
		# chimenea con humo
		draw_rect(Rect2(bx + 36 * zoom, c.y - alto - 16 * zoom, 6 * zoom, 8 * zoom), Color("#6a5a50"))
		var y := fposmod(total * 14.0 + k * 7.0, 36.0)
		draw_circle(Vector2(bx + 39 * zoom, c.y - alto - 18 * zoom - y), 2 + y * 0.12, Color(0.85, 0.87, 0.9, 0.5 * (1.0 - y / 36.0)))
	# el muelle y el agua del puerto con barcas que se mecen
	draw_rect(Rect2(0, c.y, w, 8 * zoom), Color("#8a7a62"))
	draw_rect(Rect2(0, c.y + 8 * zoom, w, hh), Color("#3e6a74"))
	for k in 4:
		var bx := w * (0.12 + k * 0.25)
		var by := c.y + 30 * zoom + sin(total * 1.6 + k) * 3
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 22, by - 6), Vector2(bx + 22, by - 6), Vector2(bx + 16, by + 4), Vector2(bx - 16, by + 4)]), [Color("#c03a2a"), Color("#2a5a9a"), Color("#e8e0d0"), Color("#3a8a5a")][k])
		draw_line(Vector2(bx, by - 6), Vector2(bx, by - 34), Color("#5a4030"), 2)
		draw_colored_polygon(PackedVector2Array([Vector2(bx + 1, by - 32), Vector2(bx + 16, by - 10), Vector2(bx + 1, by - 10)]), Color("#f0ead8"))
	# la bandera del reino en el muelle
	var fx := w * 0.92
	var ola := sin(total * 3.0) * 3.0
	draw_line(Vector2(fx, c.y), Vector2(fx, c.y - 70), Color("#4a3a2a"), 2)
	var tela := PackedVector2Array([Vector2(fx, c.y - 70), Vector2(fx + 28, c.y - 66 + ola), Vector2(fx + 28, c.y - 50 + ola), Vector2(fx, c.y - 54)])
	draw_colored_polygon(tela, Color("#1f4a4a"))
	draw_polyline(PackedVector2Array([tela[0], tela[1], tela[2], tela[3], tela[0]]), Color("#8aa8a0"), 1.5)
	draw_rect(Rect2(fx + 12, c.y - 66 + ola * 0.5, 4, 9), Color("#e8eef0"))
	for k in 4:
		var px := fposmod(k * 150.0 - total * 34.0, w + 40) - 20
		_gaviota(Vector2(px, hh * 0.16 + k * 8.0), sin(total * 9 + k) * 4)

func _isla_ruinas(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#2a3440"), Color("#8a9a9a"))
	var acerca: float = 1.0 + t * 0.06
	var c := Vector2(w * 0.58, hh * 0.64)
	# el mar oscuro y el cabo
	draw_rect(Rect2(0, hh * 0.6, w, hh), Color("#2a4248"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, hh), Vector2(0, hh * 0.72), c + Vector2(-120, 4) * acerca, c + Vector2(110, 0) * acerca, Vector2(w * 0.95, hh), Vector2(0, hh)]), Color("#3a6a3e"))
	# la torre redonda, alta y rota, con una luz roja arriba
	var piedra := Color("#7a7e78")
	draw_rect(Rect2(c + Vector2(-14, -150) * acerca, Vector2(28, 152) * acerca), piedra)
	draw_rect(Rect2(c + Vector2(-14, -150) * acerca, Vector2(7, 152) * acerca), piedra.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -150) * acerca, c + Vector2(4, -166) * acerca, c + Vector2(14, -150) * acerca]), piedra.darkened(0.1))
	draw_rect(Rect2(c + Vector2(-4, -120) * acerca, Vector2(8, 12) * acerca), Color(1.0, 0.4, 0.3, 0.6 + 0.4 * sin(total * 3)))
	# la iglesia sin tejado a un lado
	draw_rect(Rect2(c + Vector2(30, -40) * acerca, Vector2(70, 42) * acerca), piedra.darkened(0.1))
	for k in 3:
		draw_rect(Rect2(c + Vector2(38 + k * 20, -30) * acerca, Vector2(8, 16) * acerca), Color("#2a3440"))
	_niebla(w, hh * 0.62, 50, 0.45)
	_niebla(w, hh * 0.86, 36, 0.35)
	_persona("heroe", Vector2(w * 0.2, hh * 0.98), 3.2, "quieto", 1, VIAJERO)

# ---------------------------------------------------------
# Cenizal
# ---------------------------------------------------------
## El Monte Brasa: un cono ancho con humo que sube y lava en las grietas
func _volcan(base: Vector2, ancho: float, alto: float, col: Color, humo: bool) -> void:
	draw_colored_polygon(PackedVector2Array([base + Vector2(-ancho, 0), base + Vector2(-ancho * 0.16, -alto), base + Vector2(-ancho * 0.05, -alto * 0.93), base + Vector2(ancho * 0.06, -alto * 0.96), base + Vector2(ancho * 0.18, -alto), base + Vector2(ancho, 0)]), col)
	for k in 3:
		var x0 := base.x - ancho * 0.08 + k * ancho * 0.08
		var pts := PackedVector2Array()
		for j in 8:
			pts.append(Vector2(x0 + sin(j * 0.9 + k) * 4.0 + j * (k - 1) * 2.0, base.y - alto * 0.95 + j * alto * 0.08))
		draw_polyline(pts, Color(1.0, 0.45, 0.15, 0.6 + 0.3 * sin(total * 2 + k)), 2.0)
	if humo:
		for k in 8:
			var y := fposmod(total * 12.0 + k * 14.0, 110.0)
			draw_circle(Vector2(base.x + sin(total * 0.5 + k) * 10 + y * 0.4, base.y - alto - y), 10 + y * 0.28, Color(0.32, 0.28, 0.3, 0.6 * (1.0 - y / 110.0)))

func _cen_bahia(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#3a2a50"), Color("#f0a070"))
	var pan := t * 14.0
	_volcan(Vector2(w * 0.62 - pan * 0.2, hh * 0.6), w * 0.42, hh * 0.42, Color("#4a3438"), true)
	# la bahía con barcas y reflejos del atardecer
	draw_rect(Rect2(0, hh * 0.6, w, hh * 0.4), Color("#2a4a6a"))
	for k in 16:
		var y := hh * 0.62 + k * 7.0
		var x := fposmod(k * 61.0 + total * 10.0, w + 60) - 30
		draw_line(Vector2(x, y), Vector2(x + 34, y), Color("#f0b080", 0.55), 1.5)
	for k in 3:
		var bx := fposmod(k * 260.0 + 60 - pan, w + 80) - 40
		var by := hh * 0.74 + k * 18 + sin(total * 1.5 + k) * 2
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 16, by - 4), Vector2(bx + 16, by - 4), Vector2(bx + 11, by + 4), Vector2(bx - 11, by + 4)]), [Color("#e8e0d0"), Color("#3a7ac0"), Color("#d84a3a")][k])
	# la orilla de piedra con tú mirando el volcán
	draw_rect(Rect2(0, hh * 0.9, w, hh * 0.1), Color("#8a7a6a"))
	_persona("heroe", Vector2(w * 0.3, hh * 0.98), 2.6, "quieto", 1)

func _cen_capital(w: float, hh: float) -> void:
	# 0.9.0 · rehecha: un callejón de escalones que sube por la ladera, con todo apoyado en el suelo
	_cielo(w, hh, Color("#4a6ab0"), Color("#f0d0a0"))
	var zoom: float = 1.0 + t * 0.03
	var cx := w / 2
	_volcan(Vector2(w * 0.8, hh * 0.45), w * 0.35, hh * 0.3, Color("#6a5458"), true)
	var colores := [Color("#e0a050"), Color("#d86a4a"), Color("#f0d080"), Color("#e8c8a0"), Color("#e88a70"), Color("#c8a0b0")]
	# la ladera de la ciudad
	var ladera_y := hh * 0.5
	draw_colored_polygon(PackedVector2Array([Vector2(-10, hh + 10), Vector2(-10, ladera_y + 30), Vector2(cx, ladera_y), Vector2(w + 10, ladera_y + 30), Vector2(w + 10, hh + 10)]), Color("#b89a78"))
	# casitas lejanas apoyadas en la ladera, en dos filas
	for fila in 2:
		for k in 9:
			var bx: float = cx + (k - 4) * 64.0 * zoom + fila * 30
			var base_y: float = ladera_y + 30 - abs(bx - cx) * 30.0 / (w / 2) + fila * 22 + 8
			var alto := 26.0 + (k % 3) * 8
			var col: Color = colores[(k + fila) % colores.size()].darkened(0.15)
			draw_rect(Rect2(bx - 14, base_y - alto, 28, alto), col)
			draw_rect(Rect2(bx - 16, base_y - alto - 3, 32, 4), Color("#a8503a"))
			draw_rect(Rect2(bx - 6, base_y - alto + 8, 5, 7), Color("#3a2a2a"))
			draw_rect(Rect2(bx + 3, base_y - alto + 8, 5, 7), Color("#3a2a2a"))
	# la iglesia de la cúpula, arriba del callejón, sobre su propio edificio
	var ig := Vector2(cx, ladera_y + 6)
	draw_rect(Rect2(ig.x - 30 * zoom, ig.y - 40 * zoom, 60 * zoom, 40 * zoom), Color("#e8e0c8"))
	draw_rect(Rect2(ig.x - 34 * zoom, ig.y - 44 * zoom, 68 * zoom, 5 * zoom), Color("#c8b898"))
	draw_circle(Vector2(ig.x, ig.y - 44 * zoom), 24 * zoom, Color("#e8e0c8"))
	draw_rect(Rect2(ig.x - 24 * zoom, ig.y - 44 * zoom, 48 * zoom, 2 * zoom), Color("#c8b898"))
	draw_line(Vector2(ig.x, ig.y - 68 * zoom), Vector2(ig.x, ig.y - 80 * zoom), Color("#e0b030"), 2)
	draw_rect(Rect2(ig.x - 6 * zoom, ig.y - 18 * zoom, 12 * zoom, 18 * zoom), Color("#5a4030"))
	# el callejón de escalones, que se estrecha al subir
	var abajo := hh + 4
	var arriba := ig.y
	var ancho_abajo := 150.0 * zoom
	var ancho_arriba := 34.0 * zoom
	draw_colored_polygon(PackedVector2Array([Vector2(cx - ancho_abajo, abajo), Vector2(cx - ancho_arriba, arriba), Vector2(cx + ancho_arriba, arriba), Vector2(cx + ancho_abajo, abajo)]), Color("#a89880"))
	for e in 14:
		var u := pow(e / 14.0, 1.6)
		var y: float = lerp(arriba, abajo, u)
		var an: float = lerp(ancho_arriba, ancho_abajo, u)
		draw_line(Vector2(cx - an, y), Vector2(cx + an, y), Color("#7a6a58"), 1.0 + u * 1.5)
	# las casas altas de delante, a los dos lados del callejón, apoyadas en el suelo
	# 0.9.5 · primero las de atrás y luego las de delante, para que la de delante tape a la de atrás y no al revés
	for lado in [-1, 1]:
		for k in [1, 0]:
			var ancho: float = (120 - k * 30) * zoom
			var borde: float = cx + lado * (ancho_abajo * (0.95 - k * 0.42) + 4)
			var x0: float = borde if lado > 0 else borde - ancho
			var pie: float = hh + 4 - k * 70 * zoom
			var alto: float = (300 - k * 90) * zoom
			var col: Color = colores[(k * 2 + (1 if lado > 0 else 0)) % colores.size()]
			draw_rect(Rect2(x0, pie - alto, ancho, alto), col)
			draw_rect(Rect2(x0 - 3, pie - alto - 6 * zoom, ancho + 6, 7 * zoom), Color("#a8503a"))
			# sombra del lado que da al callejón
			var sx: float = x0 if lado > 0 else x0 + ancho - 6 * zoom
			draw_rect(Rect2(sx, pie - alto, 6 * zoom, alto), Color(0, 0, 0, 0.18))
			for f in 4:
				for v in 2:
					var wy: float = pie - alto + (22 + f * 52) * zoom
					if wy > pie - 30 * zoom:
						continue
					var wx: float = x0 + (14 + v * (ancho / zoom - 44)) * zoom
					draw_rect(Rect2(wx, wy, 16 * zoom, 24 * zoom), Color("#3a2a2a"))
					draw_rect(Rect2(wx - 3 * zoom, wy + 24 * zoom, 22 * zoom, 3 * zoom), Color("#5a4a40"))
					draw_rect(Rect2(wx - 3 * zoom, wy + 16 * zoom, 22 * zoom, 2), Color("#3a3030"))
			draw_rect(Rect2(x0 + ancho / 2 - 9 * zoom, pie - 30 * zoom, 18 * zoom, 30 * zoom), Color("#4a3426"))
	# ropa tendida entre las dos casas de delante: cada cuerda sale de una pared y llega a la otra
	for k in 3:
		# las cuerdas van de una casa de atrás a la de enfrente, a la altura de sus balcones
		var y: float = hh * 0.32 + k * 50 * zoom
		var x0 := cx - ancho_abajo * 0.53 - 4
		var x1 := cx + ancho_abajo * 0.53 + 4
		var cuelga := 10.0
		var pts := PackedVector2Array()
		for i in 11:
			var u := i / 10.0
			pts.append(Vector2(lerp(x0, x1, u), y + sin(u * PI) * cuelga))
		draw_polyline(pts, Color("#3a3030"), 1)
		for p in 6:
			var u := (p + 0.7) / 7.0
			var px: float = lerp(x0, x1, u)
			var py: float = y + sin(u * PI) * cuelga
			var mece := sin(total * 2.0 + p + k) * 2.0
			draw_rect(Rect2(px - 6 + mece, py, 12, 14), [Color("#f4f0e8"), Color("#e04a3a"), Color("#3a8ad0"), Color("#f0d040"), Color("#f4f0e8"), Color("#7ac060")][(p + k) % 6])

func _cen_ruinas(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#1a0c14"), Color("#a03a2a"))
	var acerca: float = 1.0 + t * 0.06
	var temblor := Vector2(sin(total * 40.0), cos(total * 33.0)) * (1.5 if fposmod(total, 2.0) < 0.4 else 0.0)
	_volcan(Vector2(w * 0.5, hh * 0.55) + temblor, w * 0.5, hh * 0.4, Color("#2a1a1e"), true)
	# la ciudad enterrada: columnas que asoman de la ceniza
	draw_rect(Rect2(0, hh * 0.72, w, hh), Color("#4a4240"))
	var c := Vector2(w * 0.55, hh * 0.74) + temblor
	var altos := [70, 44, 86, 30, 60]
	for k in 5:
		var x: float = c.x + (-120 + k * 50) * acerca
		var a: float = altos[k] * acerca
		draw_rect(Rect2(x, c.y - a, 14 * acerca, a), Color("#c8bca8"))
		draw_rect(Rect2(x - 3, c.y - a, 20 * acerca, 4 * acerca), Color("#d8ccb8"))
	draw_rect(Rect2(c + Vector2(-30, -110) * acerca, Vector2(10, 14) * acerca), Color(1.0, 0.4, 0.3, 0.6 + 0.4 * sin(total * 3)))
	# ríos de lava finos y brasas que suben
	for k in 4:
		var y := hh * 0.8 + k * 12.0
		draw_line(Vector2(0, y + sin(total + k) * 2), Vector2(w, y + 8 + cos(total + k) * 2), Color(1.0, 0.4, 0.1, 0.35), 2)
	for k in 30:
		var x := fposmod(k * 47.0 + sin(total + k) * 20.0, w)
		var y := hh - fposmod(total * (30.0 + (k % 4) * 10.0) + k * 23.0, hh)
		draw_circle(Vector2(x, y), 1.5, Color(1.0, 0.6 + (k % 3) * 0.1, 0.2, 0.8))
	_persona("heroe", Vector2(w * 0.2, hh * 0.98), 3.2, "quieto", 1, VIAJERO)

# ---------------------------------------------------------
# Mareluz
# ---------------------------------------------------------
func _palmera(base: Vector2, e: float, mece: float) -> void:
	var top := base + Vector2(10 * e + mece, -60 * e)
	draw_line(base, top, Color("#8a6a42"), 4 * e)
	for k in 7:
		var ang := -PI + k * PI / 6 + mece * 0.02
		var punta := top + Vector2(cos(ang) * 30 * e, sin(ang) * 10 * e + 14 * e)
		draw_line(top, top + (punta - top) * 0.5 + Vector2(0, -6 * e), Color("#2a8a3a"), 3 * e)
		draw_line(top + (punta - top) * 0.5 + Vector2(0, -6 * e), punta, Color("#2a8a3a"), 3 * e)
	draw_circle(top + Vector2(2, 4) * e, 3 * e, Color("#6a4a2a"))

func _velero(c: Vector2, e: float, vela: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-30, 0) * e, c + Vector2(30, 0) * e, c + Vector2(22, 10) * e, c + Vector2(-22, 10) * e]), Color("#6a4226"))
	draw_line(c + Vector2(0, 0) * e, c + Vector2(0, -50) * e, Color("#4a2e1a"), 2 * e)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -46) * e, c + Vector2(-22, -8) * e, c + Vector2(-2, -8) * e]), vela)
	draw_colored_polygon(PackedVector2Array([c + Vector2(2, -46) * e, c + Vector2(20, -12) * e, c + Vector2(2, -12) * e]), vela.darkened(0.08))
	draw_rect(Rect2(c + Vector2(0, -52) * e, Vector2(8, 4) * e), Color("#1a5a7a"))

func _mar_puerto(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#1a6ac0"), Color("#ffd8a0"))
	var pan := t * 16.0
	draw_circle(Vector2(w * 0.8, hh * 0.25), 22, Color("#fff4c0"))
	# el mar turquesa con olas brillantes
	draw_rect(Rect2(0, hh * 0.52, w, hh * 0.48), Color("#2aa8b8"))
	for k in 16:
		var y := hh * 0.54 + k * 9.0
		var x := fposmod(k * 77.0 - total * 18.0, w + 60) - 30
		draw_line(Vector2(x, y), Vector2(x + 36, y), Color("#c8f8f8", 0.7), 1.5)
	for k in 3:
		var bx := fposmod(k * 230.0 + 80 - pan, w + 120) - 60
		_velero(Vector2(bx, hh * 0.62 + k * 10 + sin(total * 1.4 + k) * 2), 1.0 + k * 0.25, [Color("#f4efe4"), Color("#f0e0c0"), Color("#ffffff")][k])
	# la playa y las palmeras
	draw_colored_polygon(PackedVector2Array([Vector2(0, hh), Vector2(0, hh * 0.84), Vector2(w * 0.45, hh * 0.9), Vector2(w, hh * 0.86), Vector2(w, hh)]), Color("#f0dca8"))
	for k in 3:
		_palmera(Vector2(w * (0.08 + k * 0.4), hh * 0.92), 1.3, sin(total * 1.2 + k) * 3.0)
	_persona("heroe", Vector2(w * 0.32, hh * 0.98), 2.6, "quieto", 1)

func _mar_capital(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#3a8ad8"), Color("#fff0c8"))
	var zoom: float = 1.0 + t * 0.03
	var c := Vector2(w / 2, hh * 0.86)
	# la catedral de piedra dorada al fondo
	var cat := Rect2(c.x - 70 * zoom, c.y - 190 * zoom, 140 * zoom, 190 * zoom)
	draw_rect(cat, Color("#e0c088"))
	draw_rect(Rect2(c.x - 26 * zoom, c.y - 230 * zoom, 52 * zoom, 44 * zoom), Color("#e0c088"))
	draw_circle(Vector2(c.x, c.y - 120 * zoom), 18 * zoom, Color("#b89058"))
	draw_circle(Vector2(c.x, c.y - 120 * zoom), 12 * zoom, Color("#4a3a2a"))
	draw_rect(Rect2(c.x - 18 * zoom, c.y - 70 * zoom, 36 * zoom, 70 * zoom), Color("#4a3a2a"))
	draw_circle(Vector2(c.x, c.y - 70 * zoom), 18 * zoom, Color("#4a3a2a"))
	# casas coloniales de colores a los lados, con balcones de madera y portones grandes
	var colores := [Color("#f0d0a0"), Color("#e8a8a0"), Color("#a8d0c0"), Color("#f0e0b8"), Color("#d8b8e0"), Color("#f4c080")]
	for lado in [-1, 1]:
		for k in 3:
			var bx: float = c.x + lado * (100 + k * 110) * zoom - (110 * zoom if lado < 0 else 0)
			var col: Color = colores[(k * 2 + (1 if lado > 0 else 0)) % colores.size()]
			draw_rect(Rect2(bx, c.y - 150 * zoom, 110 * zoom, 150 * zoom), col)
			draw_rect(Rect2(bx, c.y - 150 * zoom, 110 * zoom, 8 * zoom), col.darkened(0.25))
			# balcón de madera con ventanas altas
			draw_rect(Rect2(bx + 10 * zoom, c.y - 112 * zoom, 90 * zoom, 6 * zoom), Color("#6a4226"))
			for v in 3:
				draw_rect(Rect2(bx + (16 + v * 30) * zoom, c.y - 138 * zoom, 18 * zoom, 26 * zoom), Color("#3a6a5a"))
				draw_line(Vector2(bx + (16 + v * 30) * zoom, c.y - 106 * zoom), Vector2(bx + (16 + v * 30) * zoom, c.y - 112 * zoom), Color("#6a4226"), 2)
			# el portón grande
			draw_rect(Rect2(bx + 38 * zoom, c.y - 70 * zoom, 34 * zoom, 70 * zoom), Color("#5a3418"))
			draw_circle(Vector2(bx + 55 * zoom, c.y - 70 * zoom), 17 * zoom, Color("#5a3418"))
			# buganvillas
			for f in 8:
				draw_circle(Vector2(bx + (6 + f * 13) * zoom, c.y - (100 - (f % 3) * 4) * zoom), 3 * zoom, Color("#e040a0"))
	# la calle de adoquines
	draw_rect(Rect2(0, c.y, w, hh - c.y), Color("#b8a888"))
	for k in 30:
		draw_rect(Rect2(fposmod(k * 47.0, w), c.y + 4 + (k % 4) * 8, 14, 5), Color("#a89878"))
	# notas de música que flotan desde una ventana
	for k in 5:
		var y := fposmod(total * 30.0 + k * 22.0, 110.0)
		var x := c.x + 150 * zoom + sin(total * 2 + k) * 12
		draw_circle(Vector2(x, c.y - 140 * zoom - y), 3, Color(0.2, 0.15, 0.1, 1.0 - y / 110.0))
		draw_line(Vector2(x + 3, c.y - 140 * zoom - y), Vector2(x + 3, c.y - 152 * zoom - y), Color(0.2, 0.15, 0.1, 1.0 - y / 110.0), 1.5)

func _mar_ruinas(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#0e1a3a"), Color("#a04a5a"))
	var acerca: float = 1.0 + t * 0.06
	var c := Vector2(w * 0.55, hh * 0.68)
	draw_circle(Vector2(w * 0.85, hh * 0.2), 16, Color("#f4ecc8"))
	# el río y el mar de noche
	draw_rect(Rect2(0, hh * 0.68, w, hh), Color("#1a3a4a"))
	for k in 10:
		draw_line(Vector2(fposmod(k * 90.0 + total * 8.0, w), hh * 0.72 + k * 8.0), Vector2(fposmod(k * 90.0 + total * 8.0, w) + 30, hh * 0.72 + k * 8.0), Color("#6a9ab8", 0.5), 1.5)
	# la fortaleza de coral: muralla y torre cuadrada
	var coral := Color("#8a7a5a")
	draw_rect(Rect2(c + Vector2(-130, -40) * acerca, Vector2(240, 44) * acerca), coral)
	for k in 12:
		if k != 4 and k != 9:
			draw_rect(Rect2(c + Vector2(-130 + k * 20, -48) * acerca, Vector2(12, 8) * acerca), coral)
	draw_rect(Rect2(c + Vector2(-40, -120) * acerca, Vector2(56, 84) * acerca), coral.darkened(0.1))
	for k in 4:
		draw_rect(Rect2(c + Vector2(-40 + k * 15, -128) * acerca, Vector2(9, 8) * acerca), coral.darkened(0.1))
	draw_rect(Rect2(c + Vector2(-18, -96) * acerca, Vector2(12, 16) * acerca), Color(1.0, 0.4, 0.3, 0.6 + 0.4 * sin(total * 3)))
	# antorchas en la muralla
	for k in 3:
		var p := c + Vector2(-100 + k * 90, -34) * acerca
		draw_circle(p, 3 + sin(total * 9 + k), Color(1.0, 0.7, 0.3, 0.9))
	# 0.9.0 · las rocas donde se apoya la fortaleza
	draw_colored_polygon(PackedVector2Array([c + Vector2(-150, 4) * acerca, c + Vector2(-136, -2) * acerca, c + Vector2(122, -2) * acerca, c + Vector2(136, 6) * acerca, c + Vector2(110, 14) * acerca, c + Vector2(-128, 14) * acerca]), Color("#4a4038"))
	# la playa de arena oscura donde estás tú, con las palmeras
	var playa := PackedVector2Array([Vector2(-10, hh + 10), Vector2(-10, hh * 0.86)])
	for i in 13:
		var x := i * w / 12.0
		playa.append(Vector2(x, hh * 0.87 + sin(i * 0.9) * 3 + (x / w) * 6))
	playa.append(Vector2(w + 10, hh + 10))
	draw_colored_polygon(playa, Color("#3a3428"))
	for k in 6:
		var ex := fposmod(k * 113.0 + total * 14.0, w + 40) - 20
		draw_line(Vector2(ex, hh * 0.86 + 2), Vector2(ex + 22, hh * 0.86 + 1), Color("#c8d8e0", 0.45), 1.5)
	# palmeras negras delante
	_palmera(Vector2(w * 0.08, hh * 0.98), 1.6, sin(total) * 3.0)
	_palmera(Vector2(w * 0.9, hh * 0.98), 1.4, sin(total + 1) * 3.0)
	_persona("heroe", Vector2(w * 0.22, hh * 0.98), 3.2, "quieto", 1, VIAJERO)
