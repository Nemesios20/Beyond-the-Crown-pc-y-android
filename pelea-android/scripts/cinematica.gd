extends Control
## Remate cinematográfico: una escena corta de 5 planos que se ve al usar
## la Segunda Piel, la Coronación o al derrotar a un jefe.
## Se dibuja entera con código y se salta tocando la pantalla.

signal termino

## Cuánto dura cada plano, en segundos (versión corta para probar).
## Para la versión larga, sube LARGO a 1.6 (unos 5 segundos en total).
const PLANOS := [0.55, 0.45, 0.4, 0.55, 0.45, 0.6]
const LARGO := 1.0

var color := Color.WHITE        # color de la magia del héroe
var color_rival := Color("#ff4060")
var titulo := ""                # nombre del ataque
var retrato: Texture2D           # cara del héroe
var tex_heroe: Texture2D         # héroe de cuerpo entero
var tex_golpe: Texture2D         # héroe dando el golpe final
var tex_rival: Texture2D         # el rival (puede ser null)
var t := 0.0
var sacudida := 0.0
var listo := false
var ya_sono := {}
var off_actual := Vector2.ZERO

func preparar(h, rival, c: Color, nombre: String) -> void:
	color = c
	titulo = nombre
	var ex := {}
	if h.extra.has("vara"):
		ex["insignia"] = h.extra["vara"]
	retrato = Arte.retrato(h.ap, h.ropa, h.adorno, ex)
	tex_heroe = Arte.personaje(h.ap, h.ropa, h.adorno, "quieto", 0, h.extra)
	tex_golpe = Arte.personaje(h.ap, h.ropa, h.adorno, "magia", 0, h.extra)
	if rival != null and is_instance_valid(rival) and rival.sprite != null:
		tex_rival = rival.sprite.texture
		color_rival = rival.ropa.lightened(0.2)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	Sonido.tocar("poder", 1.1)

func _process(delta: float) -> void:
	t += delta / (LARGO * (0.08 if Juego.prueba else 1.0))
	sacudida = max(0.0, sacudida - delta)
	# sonidos en momentos clave
	var inicio_choque: float = PLANOS[0] + PLANOS[1] + PLANOS[2]
	_sonar_en("zoom", PLANOS[0] + PLANOS[1], "aire", 0.7)
	_sonar_en("choque", inicio_choque + 0.25, "golpe", 0.6)
	_sonar_en("final", _total() - PLANOS[5] + 0.1, "ko", 0.7)
	if t >= inicio_choque + 0.25 and not ya_sono.has("sacude"):
		ya_sono["sacude"] = true
		sacudida = 0.35
	if t >= _total():
		_terminar()
	queue_redraw()

func _sonar_en(clave: String, momento: float, sonido: String, tono: float) -> void:
	if t >= momento and not ya_sono.has(clave):
		ya_sono[clave] = true
		Sonido.tocar(sonido, tono)

func _total() -> float:
	var s := 0.0
	for d in PLANOS:
		s += d
	return s

## Tocar la pantalla (o una tecla) salta la escena
func _gui_input(e: InputEvent) -> void:
	if t > 0.25 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
		_terminar()

func _unhandled_input(e: InputEvent) -> void:
	if t > 0.25 and e is InputEventKey and e.pressed:
		_terminar()

func _terminar() -> void:
	if listo:
		return
	listo = true
	termino.emit()
	queue_free()

# ---------------------------------------------------------
# Dibujo de los planos
# ---------------------------------------------------------
func _draw() -> void:
	var W := size.x
	var H := size.y
	var off := Vector2.ZERO
	if sacudida > 0:
		off = Vector2(randf_range(-6, 6), randf_range(-4, 4))
	off_actual = off
	draw_set_transform(off)
	# qué plano toca y cuánto lleva (k va de 0 a 1)
	var plano := 0
	var inicio := 0.0
	while plano < PLANOS.size() - 1 and t > inicio + PLANOS[plano]:
		inicio += PLANOS[plano]
		plano += 1
	var k: float = clamp((t - inicio) / PLANOS[plano], 0.0, 1.0)
	match plano:
		0: _plano_cara(W, H, k, false)
		1: _plano_general(W, H, k)
		2: _plano_zoom(W, H, k)
		3: _plano_choque(W, H, k)
		4: _plano_cara(W, H, k, true)
		5: _plano_golpe(W, H, k)
	draw_set_transform(Vector2.ZERO)
	# franjas negras de cine
	draw_rect(Rect2(0, 0, W, 34), Color.BLACK)
	draw_rect(Rect2(0, H - 34, W, 34), Color.BLACK)
	var f := get_theme_default_font()
	if titulo != "":
		draw_string(f, Vector2(0, H - 12), titulo, HORIZONTAL_ALIGNMENT_CENTER, W, 15, color.lightened(0.4))
	draw_string(f, Vector2(12, 22), "Toca para saltar", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.55))

## Rayos de colores que giran detrás
func _rayos(centro: Vector2, giro: float, c1: Color, c2: Color, radio: float) -> void:
	var n := 18
	for i in n:
		var a1 := giro + TAU * i / n
		var a2 := giro + TAU * (i + 0.5) / n
		var pts := PackedVector2Array([centro, centro + Vector2.from_angle(a1) * radio, centro + Vector2.from_angle(a2) * radio])
		draw_colored_polygon(pts, c1 if i % 2 == 0 else c2)

## Planos 1 y 5: la cara del héroe, con brillo en el pelo y los ojos.
## En el plano 5 los ojos se abren.
func _plano_cara(W: float, H: float, k: float, abre_ojos: bool) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.75))
	_rayos(Vector2(W / 2, H / 2), t * 1.5, color.darkened(0.35), color.darkened(0.6), W)
	var esc := 6.0 + k * 0.8  # se acerca un poco
	var tam := 48.0 * esc
	var pos := Vector2(W / 2 - tam / 2, H / 2 - tam / 2 + 20)
	draw_texture_rect(retrato, Rect2(pos, Vector2(tam, tam)), false)
	if abre_ojos:
		# párpados del color de la piel que se van abriendo
		var piel := Color(Mundo.PIELES[_piel()][1])
		var alto: float = 4.0 * (1.0 - clamp(k * 2.0, 0.0, 1.0))
		for ox in [17, 27]:
			draw_rect(Rect2(pos + Vector2(ox, 20.5) * esc, Vector2(4, alto) * esc), piel)
		if k > 0.5:
			# destello en los ojos al abrirse
			for ox in [19, 29]:
				_estrella(pos + Vector2(ox, 22) * esc, 10 + 30 * (k - 0.5), Color.WHITE)
	# brillos que parpadean en el pelo y en los ojos
	var puntos := [Vector2(18, 9), Vector2(30, 11), Vector2(14, 15), Vector2(19, 22), Vector2(29, 22)]
	for i in puntos.size():
		var b := sin(t * 14.0 + i * 1.7)
		if b > 0.2:
			_estrella(pos + puntos[i] * esc, 6 + b * 9, Color(1, 1, 1, b) if i >= 3 else color.lightened(0.6))

func _piel() -> int:
	return Juego.heroe.get("piel", 0)

func _estrella(c: Vector2, r: float, col: Color) -> void:
	draw_rect(Rect2(c.x - r, c.y - 1.5, r * 2, 3), col)
	draw_rect(Rect2(c.x - 1.5, c.y - r, 3, r * 2), col)
	draw_rect(Rect2(c.x - 3, c.y - 3, 6, 6), col)

## Plano 2: los dos frente a frente en el escenario
func _plano_general(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#1a1430"))
	draw_rect(Rect2(0, H * 0.62, W, H), Color("#2c2440"))
	draw_rect(Rect2(0, H * 0.62, W, 3), color.darkened(0.3))
	var esc := 4.0
	_figura(tex_heroe, Vector2(W * 0.28 - k * 6, H * 0.62), esc, false, Color.WHITE)
	_figura(tex_rival if tex_rival else tex_heroe, Vector2(W * 0.72 + k * 6, H * 0.62), esc, true,
		Color.WHITE if tex_rival else Color(0.1, 0.05, 0.15))
	# viento que cruza entre los dos
	for i in 6:
		var y := H * 0.3 + i * 22
		var x := fmod(t * 600 + i * 137, W + 80) - 40
		draw_rect(Rect2(x, y, 30, 2), Color(1, 1, 1, 0.25))

## Plano 3: zoom rápido al rival, píxeles gigantes y líneas de velocidad
func _plano_zoom(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color_rival.darkened(0.7))
	var esc := lerpf(4.0, 13.0, ease(k, 0.4))
	_figura(tex_rival if tex_rival else tex_heroe, Vector2(W / 2, H * 0.5 + 12.0 * esc), esc, true,
		Color.WHITE if tex_rival else Color(0.1, 0.05, 0.15))
	_lineas_velocidad(W, H, Color(1, 1, 1, 0.7))

func _lineas_velocidad(W: float, H: float, col: Color) -> void:
	var c := Vector2(W / 2, H / 2)
	for i in 28:
		var a: float = TAU * i / 28 + floor(t * 20) * 0.37
		var r1 := W * 0.32 + fmod(i * 53.0, 60.0)
		draw_line(c + Vector2.from_angle(a) * r1, c + Vector2.from_angle(a) * W, col, 3)

## Plano 4: los dos ataques chocan en el centro
func _plano_choque(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0e0a1c"))
	var c := Vector2(W / 2, H / 2)
	var avance: float = clamp(k / 0.45, 0.0, 1.0)
	var izq: Vector2 = Vector2(-40, H / 2).lerp(c, avance)
	var der: Vector2 = Vector2(W + 40, H / 2).lerp(c, avance)
	# estelas
	draw_rect(Rect2(0, izq.y - 10, izq.x, 20), Color(color, 0.5))
	draw_rect(Rect2(der.x, der.y - 10, W - der.x, 20), Color(color_rival, 0.5))
	_bola(izq, 26, color)
	_bola(der, 26, color_rival)
	if k > 0.45:
		# destello blanco y onda que crece
		var q := (k - 0.45) / 0.55
		_rayos(c, t * 3.0, Color(color.lightened(0.5), 0.8), Color(color_rival.lightened(0.5), 0.8), W * q * 1.2)
		draw_circle(c, 30 + q * W, Color(1, 1, 1, 1.0 - q))
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, max(0.0, 0.9 - q * 2.0)))

func _bola(p: Vector2, r: float, col: Color) -> void:
	draw_circle(p, r * 1.5, Color(col, 0.35))
	draw_circle(p, r, col)
	draw_circle(p, r * 0.5, col.lightened(0.7))

## Plano 6: el golpe final en cámara lenta, con zoom
func _plano_golpe(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.55))
	_rayos(Vector2(W * 0.62, H / 2), t * 0.4, color.darkened(0.2), color.darkened(0.45), W)
	var esc := lerpf(6.0, 8.0, k)  # zoom lento
	_figura(tex_golpe, Vector2(W * 0.42, H / 2 + 12.0 * esc), esc, false, Color.WHITE)
	# el rayo de magia que sale de la varita
	var x0 := W * 0.42 + 8.0 * esc
	draw_rect(Rect2(x0, H / 2 - 14, (W - x0) * min(1.0, k * 2.0), 28), Color(color, 0.85))
	draw_rect(Rect2(x0, H / 2 - 5, (W - x0) * min(1.0, k * 2.0), 10), Color.WHITE)
	if k > 0.7:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (k - 0.7) / 0.3))

## Dibuja un sprite agrandado con los pies en "pie" (y volteado si hace falta)
func _figura(tex: Texture2D, pie: Vector2, esc: float, voltear: bool, mod: Color) -> void:
	if tex == null:
		return
	var s := tex.get_size() * esc
	var pos := Vector2(pie.x - s.x / 2, pie.y - s.y)
	if voltear:
		draw_set_transform(Vector2(pie.x * 2, 0) + _off(), 0, Vector2(-1, 1))
		draw_texture_rect(tex, Rect2(pos, s), false, mod)
		draw_set_transform(_off())
	else:
		draw_texture_rect(tex, Rect2(pos, s), false, mod)

func _off() -> Vector2:
	return off_actual
