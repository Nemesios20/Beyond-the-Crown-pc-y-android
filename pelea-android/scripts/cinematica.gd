extends Control
## Remate cinematográfico: escenas cortas que se ven al usar la Segunda Piel,
## la Coronación, o al derrotar a un jefe o al villano. Cada una es distinta.
## Se dibuja entera con código y se salta tocando la pantalla.

signal termino

## Guion de cada escena: [plano, segundos] (versión corta para probar).
## Para la versión larga, sube LARGO a 1.6.
const GUIONES := {
	# vencer a un jefe: cada tipo de jefe tiene su propio remate
	"jefe": [["cara", 0.55], ["general", 0.45], ["zoom", 0.4], ["choque", 0.55], ["golpe", 0.6]],
	# duelo (rival, prefecto, examinador, campeones): miradas cruzadas y un cruce veloz
	"jefe_duelo": [["general", 0.5], ["miradas", 0.6], ["choque", 0.55], ["cruce", 0.8], ["silueta", 0.7]],
	# coloso (gólem, guardián de tinta): saltas sobre él y lo partes en pedazos
	"jefe_coloso": [["coloso", 0.7], ["salto", 0.6], ["impacto", 0.7], ["polvo", 0.8]],
	# corte (capitán, mercader): un destello y la pantalla se parte en dos
	"jefe_corte": [["zoom", 0.45], ["destello", 0.45], ["corte", 0.9], ["golpe", 0.6]],
	# tormenta (v0.7.7): alzas la varita y una lluvia de rayos de tu color cae sobre el jefe
	"jefe_tormenta": [["alzar", 0.5], ["tormenta", 1.1], ["golpe", 0.55]],
	# combo (v0.7.7): apareces por todos lados a la vez y lo golpeas ocho veces seguidas
	"jefe_combo": [["general", 0.45], ["combo", 1.2], ["silueta", 0.7]],
	# Segunda Piel: las líneas de la piel se encienden, la magia te envuelve y estalla
	"segunda": [["pulso", 0.6], ["torbellino", 0.8], ["aura", 0.6], ["estallido", 0.7], ["golpe", 0.6]],
	# Coronación: se abre un portal, baja la deidad de la Magic Cane y su poder cae
	"coronacion": [["alzar", 0.55], ["portal", 0.7], ["deidad", 0.8], ["mirada", 0.45], ["juicio", 1.0]],
	# v0.7.8 · las dos manos del villano, cada una con su remate propio
	# espejo roto (Garran): el cristal de su brazo se vuelve un espejo gigante que tu golpe hace estallar
	"mano_espejo": [["espejo", 1.0], ["astillas", 1.3], ["golpe", 0.55]],
	# red cortada (Sorel): tu magia corre por sus hilos como una mecha hasta llegar a ella
	"mano_red": [["red", 0.9], ["mecha", 1.3], ["silueta", 0.7]],
	# v0.7.8 · los dos remates del villano final (sus dos combates)
	# eclipse: la luna se apaga, las quince varas giran y tu luz rompe la sombra
	"villano_eclipse": [["eclipse", 1.0], ["quince", 1.3], ["amanecer", 0.8]],
	# el último eco: el mundo se queda quieto y gris, solo tu color se mueve; un golpe, y el color vuelve
	"villano_eco": [["quieto_gris", 0.9], ["eco", 1.3], ["grieta", 0.8]],
	# derrotar al villano: cae de rodillas (sigue vivo: luego cuenta su pasado) y amanece
	"villano": [["choque", 0.55], ["grieta", 0.8], ["rodillas", 0.9], ["amanecer", 0.8]],
}
## Qué remate tiene cada jefe
## (v0.7.7: cada jefe tiene dos o tres remates posibles y sale uno al azar)
const ESTILO_JEFE := {"rival": ["jefe_duelo", "jefe_combo"], "prefecto": ["jefe_duelo", "jefe_tormenta"],
	"examinador": ["jefe_duelo", "jefe_combo"], "campeon": ["jefe_duelo", "jefe_combo", "jefe_tormenta"],
	"golem": ["jefe_coloso", "jefe_tormenta"], "guardian": ["jefe_coloso", "jefe_tormenta"], "capitan": ["jefe_corte", "jefe_combo"],
	"mercader": ["jefe_corte", "jefe_tormenta"], "caudillo": ["jefe_coloso", "jefe_combo"], "mano1": ["jefe_combo"],
	"mano1b": ["mano_espejo"], "mano2": ["jefe_tormenta"], "mano2b": ["mano_red"], "final": ["villano_eclipse"], "final2": ["villano_eco"], "traidor": ["jefe", "jefe_tormenta"]}
const LARGO := 1.4  # cada plano dura un 40 % más (v0.6.0: más despacio)
const Rayo := preload("res://scripts/rayo.gd")
var modo := "jefe"
var PLANOS: Array = []
var plano_actual := -1
var pixeles_rival: Array = []   # para que el villano se deshaga en píxeles
var tex_deidad: Texture2D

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
var efecto_magia := ""          # para que la Segunda Piel cambie según tu magia
var efecto_vara := "dano"       # para que la Coronación cambie según tu Magic Cane

func preparar(h, rival, c: Color, nombre: String, m: String = "jefe") -> void:
	modo = m if GUIONES.has(m) else "jefe"
	if modo == "jefe" and rival != null and is_instance_valid(rival):
		var est = ESTILO_JEFE.get(rival.tipo, "jefe")
		modo = est[randi() % est.size()] if est is Array else est
	if not h.magia_info.is_empty():
		efecto_magia = h.magia_info[4]
	if Juego.heroe.get("vara", -1) >= 0:
		efecto_vara = Mundo.VARAS[Juego.heroe["vara"]][5]
	PLANOS = GUIONES[modo].map(func(x): return x[1])
	tex_deidad = Arte.deidad(c)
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
		# las personas se ven de pie (al morir el dibujo está tumbado)
		if rival.humano():
			tex_rival = Arte.personaje(rival.ap, rival.ropa, rival.adorno, "quieto", 0, rival.extra)
		color_rival = rival.ropa.lightened(0.2)
		var img: Image = tex_rival.get_image()
		if img != null:
			for y in img.get_height():
				for x in img.get_width():
					var px := img.get_pixel(x, y)
					if px.a > 0.5:
						pixeles_rival.append([Vector2(x, y), px, randf()])

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	Sonido.tocar("poder", 1.1)

func _process(delta: float) -> void:
	t += delta / (LARGO * (0.08 if Juego.prueba else 1.0))
	sacudida = max(0.0, sacudida - delta)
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
	var nombre: String = GUIONES[modo][plano][0]
	if plano != plano_actual:
		plano_actual = plano
		_al_entrar(nombre)
	if nombre == "choque" and k > 0.45 and not ya_sono.has("choque%d" % plano):
		ya_sono["choque%d" % plano] = true
		Sonido.tocar("golpe", 0.6)
		sacudida = 0.35
	match nombre:
		"cara": _plano_cara(W, H, k, false)
		"general": _plano_general(W, H, k)
		"zoom": _plano_zoom(W, H, k)
		"choque": _plano_choque(W, H, k)
		"ojos": _plano_cara(W, H, k, true)
		"golpe": _plano_golpe(W, H, k)
		"aura": _plano_aura(W, H, k)
		"alzar": _plano_alzar(W, H, k)
		"deidad": _plano_deidad(W, H, k)
		"mirada": _plano_mirada(W, H, k)
		"juicio": _plano_juicio(W, H, k)
		"grieta": _plano_grieta(W, H, k)
		"desvanece": _plano_desvanece(W, H, k)
		"rodillas": _plano_rodillas(W, H, k)
		"amanecer": _plano_amanecer(W, H, k)
		"miradas": _plano_miradas(W, H, k)
		"cruce": _plano_cruce(W, H, k)
		"coloso": _plano_coloso(W, H, k)
		"salto": _plano_salto(W, H, k)
		"impacto": _plano_impacto(W, H, k)
		"polvo": _plano_polvo(W, H, k)
		"destello": _plano_destello(W, H, k)
		"corte": _plano_corte(W, H, k)
		"pulso": _plano_pulso(W, H, k)
		"torbellino": _plano_torbellino(W, H, k)
		"estallido": _plano_estallido(W, H, k)
		"portal": _plano_portal(W, H, k)
		"silueta": _plano_silueta(W, H, k)
		"tormenta": _plano_tormenta(W, H, k)
		"combo": _plano_combo(W, H, k)
		"espejo": _plano_espejo(W, H, k)
		"astillas": _plano_astillas(W, H, k)
		"red": _plano_red(W, H, k)
		"mecha": _plano_mecha(W, H, k)
		"eclipse": _plano_eclipse(W, H, k)
		"quince": _plano_quince(W, H, k)
		"quieto_gris": _plano_quieto_gris(W, H, k)
		"eco": _plano_eco(W, H, k)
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
	# 0.9.3 · los dos, a cada lado, lanzan su magia desde la mano: se ve que es un choque entre ellos
	var suelo := H / 2 + 66
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#1a1430"))
	_figura(tex_golpe if tex_golpe else tex_heroe, Vector2(W * 0.09, suelo), 3.4, false, Color.WHITE)
	_figura(tex_rival if tex_rival else tex_heroe, Vector2(W * 0.91, suelo), 3.4, true, Color.WHITE)
	var mano_i := Vector2(W * 0.09 + 34, H / 2)
	var mano_d := Vector2(W * 0.91 - 34, H / 2)
	izq = mano_i.lerp(c, avance)
	der = mano_d.lerp(c, avance)
	# estelas
	if avance > 0.05:
		Rayo.dibujar(self, mano_i, izq, 18.0, color, t, 1.0)
		Rayo.dibujar(self, mano_d, der, 18.0, color_rival, t + 0.5, 1.0)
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
	Rayo.dibujar(self, Vector2(x0, H / 2), Vector2(W + 30, H / 2 - 6), 40.0, color, t, min(1.0, k * 2.5))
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
	# 0.9.3 · una silueta ya no es una mancha negra: lleva un borde de luz de tu magia
	# y por dentro se adivinan la ropa y la cara, en sombra
	if mod.get_luminance() < 0.15:
		var borde := Color(color.lightened(0.45), 0.95)
		var d: float = max(2.0, esc * 0.6)
		for o in [Vector2(-d, 0), Vector2(d, 0), Vector2(0, -d), Vector2(0, d)]:
			draw_texture_rect(tex, Rect2(pos + o, s), false, borde)
		mod = Color(0.32, 0.26, 0.42)
	draw_texture_rect(tex, Rect2(pos, s), false, mod)
	if voltear:
		draw_set_transform(_off())

func _off() -> Vector2:
	return off_actual

## Sonidos y sacudidas al empezar cada plano
func _al_entrar(nombre: String) -> void:
	match nombre:
		"zoom": Sonido.tocar("aire", 0.7)
		"espejo": Sonido.tocar("sello", 1.2)
		"astillas":
			Sonido.tocar("golpe_fuerte", 0.7)
			sacudida = 0.5
		"red": Sonido.tocar("cadenas", 1.4)
		"mecha": Sonido.repetir("chispa" if Sonido.sonidos.has("chispa") else "magia", 3, 0.35, 1.4)
		"eclipse": Sonido.tocar("retumbo", 0.6)
		"quince": Sonido.repetir("campana", 2, 0.6, 1.2)
		"quieto_gris": Sonido.tocar("latido", 0.7)
		"eco":
			Sonido.tocar("poder", 0.6)
			sacudida = 0.3
		"golpe": Sonido.tocar("magia", 0.6)
		"aura": Sonido.tocar("poder", 1.3)
		"deidad": Sonido.tocar("poder", 0.7)
		"juicio":
			Sonido.tocar("golpe", 0.5)
			sacudida = 0.5
		"grieta":
			Sonido.tocar("dano", 0.6)
			sacudida = 0.4
		"desvanece", "rodillas": Sonido.tocar("ko", 0.5)
		"amanecer": Sonido.tocar("logro", 0.9)
		"cruce", "corte":
			Sonido.tocar("aire", 1.2)
			sacudida = 0.3
		"impacto":
			Sonido.tocar("golpe", 0.45)
			sacudida = 0.6
		"salto", "destello": Sonido.tocar("aire", 0.9)
		"pulso": Sonido.tocar("poder", 1.6)
		"estallido":
			Sonido.tocar("golpe", 0.7)
			sacudida = 0.45
		"portal": Sonido.tocar("magia", 0.5)
		"tormenta": Sonido.repetir("retumbo", 2, 0.7)
		"combo": Sonido.tocar("aire", 1.4)

# ---------------- Segunda Piel ----------------
## El cuerpo se llena de luz desde los pies, con anillos y chispas que suben
func _plano_aura(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.85))
	var suelo := H * 0.78
	var esc := 6.0
	# anillos que salen de los pies
	for i in 3:
		var q := fmod(k * 1.5 + i / 3.0, 1.0)
		draw_arc(Vector2(W / 2, suelo), 20 + q * W * 0.45, PI, TAU, 40, Color(color, 1.0 - q), 3)
	# el héroe se va llenando de color de abajo hacia arriba
	_figura(tex_heroe, Vector2(W / 2, suelo), esc, false, Color.WHITE)
	# el cuerpo se va tiñendo del color de la magia
	_figura(tex_heroe, Vector2(W / 2, suelo), esc, false, Color(color.lightened(0.4), k * 0.85))
	# chispas que suben
	for i in 26:
		var x := W / 2 + sin(i * 12.9) * 120
		var y := suelo - fmod(k * 300 + i * 37.0, 260.0)
		draw_rect(Rect2(x, y, 4, 4), color.lightened(0.5))

# ---------------- Coronación ----------------
## El héroe alza la varita y el cielo se oscurece
func _plano_alzar(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#283050").lerp(Color("#08060f"), k))
	draw_rect(Rect2(0, H * 0.75, W, H), Color("#1a1626"))
	_figura(tex_golpe, Vector2(W * 0.4, H * 0.75), 5.0, false, Color.WHITE)
	# una estrella crece en la punta de la varita
	_estrella(Vector2(W * 0.4 + 40, H * 0.75 - 120), 6 + k * 30, color.lightened(0.5))
	draw_line(Vector2(W * 0.4 + 40, H * 0.75 - 120), Vector2(W * 0.4 + 40, 0), Color(color, k), 4)

## La deidad baja del cielo, enorme, detrás del héroe
func _plano_deidad(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#08060f"))
	_rayos(Vector2(W / 2, H * 0.3), t * 0.8, Color(color, 0.35), Color(color, 0.12), W)
	var esc := 4.2
	var s := tex_deidad.get_size() * esc
	var y := lerpf(-s.y, H * 0.86 - s.y, ease(k, 0.3))
	draw_texture_rect(tex_deidad, Rect2(W / 2 - s.x / 2, y, s.x, s.y), false)
	# el héroe pequeño, de espaldas a la luz
	_figura(tex_heroe, Vector2(W / 2, H * 0.92), 3.0, false, Color(0.05, 0.03, 0.1))

## Primer plano de la cara de la deidad: se le encienden los ojos
func _plano_mirada(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.8))
	var esc := 14.0
	# la cabeza está en (32, 20) dentro del dibujo de la deidad
	var pos := Vector2(W / 2 - 32 * esc, H / 2 - 20 * esc)
	draw_texture_rect(tex_deidad, Rect2(pos, tex_deidad.get_size() * esc), false)
	for ox in [29, 35]:
		_estrella(pos + Vector2(ox, 20) * esc, 8 + k * 50, Color(1, 1, 1, 0.9))

## El poder de la Magic Cane cae sobre los enemigos: cambia según la vara
func _plano_juicio(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0c0818"))
	var suelo := H * 0.8
	draw_rect(Rect2(0, suelo, W, H), Color("#1a1626"))
	for i in 5:
		var tiembla := Vector2(randf_range(-2, 2), 0) if k > 0.3 else Vector2.ZERO
		_figura(tex_rival if tex_rival else tex_heroe, Vector2(W * (0.2 + i * 0.15), suelo) + tiembla, 2.5, true, Color(0.08, 0.04, 0.12))
	match efecto_vara:
		"congela": _juicio_tiempo(W, H, k, suelo)
		"empuja": _juicio_viento(W, H, k, suelo)
		"escudo": _juicio_muro(W, H, k, suelo)
		"cura": _juicio_sol(W, H, k, suelo)
		"remata": _juicio_hilo(W, H, k, suelo)
		_: _juicio_lanzas(W, H, k, suelo)
	if k > 0.72:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (k - 0.72) / 0.28))

## Lanzas de luz que caen del cielo
func _juicio_lanzas(W: float, H: float, k: float, suelo: float) -> void:
	for i in 14:
		var x := fmod(i * 97.0, W)
		var largo: float = clamp(k * 3.0 - i * 0.12, 0.0, 1.0) * suelo
		if largo > 2:
			Rayo.dibujar(self, Vector2(x, -10), Vector2(x, largo), 9.0, color, t + i, 1.0)
		if largo >= suelo - 1:
			_chispas_suelo(Vector2(x, suelo), color, i)

# ---------------- Villano ----------------
## El villano, enorme, se agrieta con luz
func _plano_grieta(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#2a0610"))
	var esc := 7.0
	_figura(tex_rival, Vector2(W / 2, H * 0.5 + 20.0 * esc), esc, true, Color.WHITE)
	# grietas de luz que crecen desde el centro del pecho
	var c := Vector2(W / 2, H * 0.45)
	for i in 7:
		var a := i * TAU / 7 + 0.4
		var p := c
		var pasos := int(k * 7)
		for j in pasos:
			var q := p + Vector2.from_angle(a + sin(i * 3.1 + j) * 0.6) * 18
			draw_line(p, q, color.lightened(0.6), 4)
			draw_line(p, q, Color.WHITE, 2)
			p = q

## Se deshace en píxeles que salen volando hacia arriba
func _plano_desvanece(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#2a0610").lerp(Color("#140c24"), k))
	var esc := 7.0
	if tex_rival == null:
		return
	var s := tex_rival.get_size() * esc
	var base := Vector2(W / 2 - s.x / 2, H * 0.5 + 20.0 * esc - s.y)
	for px in pixeles_rival:
		var arranque: float = px[2] * 0.5
		var q: float = clamp((k - arranque) / 0.5, 0.0, 1.0)
		# volteado (mira a la izquierda)
		var x0: float = base.x + (tex_rival.get_size().x - 1 - px[0].x) * esc
		var p := Vector2(x0, base.y + px[0].y * esc) + Vector2(sin(px[2] * 40) * 80, -260) * q * q
		var col: Color = px[1].lerp(color.lightened(0.5), q)
		col.a = 1.0 - q
		draw_rect(Rect2(p, Vector2(esc, esc) * (1.0 - q * 0.5)), col)

## El villano cae de rodillas: su aura se rompe en chispas, pero él sigue ahí
func _plano_rodillas(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#2a0610").lerp(Color("#140c24"), k))
	if tex_rival == null:
		return
	var esc := 7.0
	var baja: float = ease(clamp(k / 0.45, 0.0, 1.0), 0.4) * 34.0
	var pie := Vector2(W / 2, H * 0.5 + 20.0 * esc + baja)
	var s := tex_rival.get_size() * esc
	# el aura roja que lo rodeaba se desprende y sube
	for px in pixeles_rival:
		if int(px[2] * 1000) % 6 != 0:
			continue
		var q: float = clamp((k - px[2] * 0.4) / 0.6, 0.0, 1.0)
		var x0: float = pie.x - s.x / 2 + (tex_rival.get_size().x - 1 - px[0].x) * esc
		var p := Vector2(x0, pie.y - s.y + px[0].y * esc) + Vector2(sin(px[2] * 40) * 70, -240) * q * q
		var col := Color("#ff3050").lerp(Color("#ffd0d8"), q)
		col.a = (1.0 - q) * 0.9
		draw_rect(Rect2(p, Vector2(4, 4)), col)
	# el cuerpo se queda: más oscuro, hundido, con la cabeza gacha
	_figura(tex_rival, pie, esc, true, Color(1, 1, 1).lerp(Color(0.45, 0.3, 0.38), k))
	# polvo al caer
	if k > 0.4:
		for j in 8:
			var a := PI + j * PI / 7.0
			var r := (k - 0.4) * 160.0
			draw_rect(Rect2(Vector2(pie.x, pie.y) + Vector2(cos(a) * r, -abs(sin(a)) * r * 0.25), Vector2(6, 6)), Color(0.6, 0.5, 0.55, 1.0 - k))

## Amanece: el héroe queda de pie y la luz vuelve
func _plano_amanecer(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#140c24").lerp(Color("#f0a860"), k * 0.8))
	draw_circle(Vector2(W * 0.7, H * 0.78), 40 + k * 40, Color("#fff0b0"))
	_rayos(Vector2(W * 0.7, H * 0.78), t * 0.3, Color(1, 0.95, 0.7, 0.25 * k), Color(1, 1, 1, 0), W)
	draw_rect(Rect2(0, H * 0.78, W, H), Color("#3a2a3a"))
	_figura(tex_heroe, Vector2(W * 0.4, H * 0.78), 5.0, false, Color(1, 1, 1).lerp(Color(0.15, 0.1, 0.2), 0.6 - k * 0.6))

# =========================================================
# Ayudas de efectos
# =========================================================
## Chispas que saltan del suelo en un punto
func _chispas_suelo(p: Vector2, col: Color, semilla: int) -> void:
	for j in 5:
		var a := -PI * (0.15 + 0.7 * fmod(j * 0.37 + semilla * 0.11, 1.0))
		var r := 8.0 + fmod(t * 90.0 + j * 13.0 + semilla * 7.0, 26.0)
		draw_rect(Rect2(p + Vector2.from_angle(a) * r, Vector2(3, 3)), col.lightened(0.5))

## Una partícula con la forma de tu magia (cristal, llama, rayo, hoja...)
func _particula(p: Vector2, tam: float, col: Color, giro: float) -> void:
	match efecto_magia:
		"congela":
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -tam), p + Vector2(tam * 0.5, 0), p + Vector2(0, tam), p + Vector2(-tam * 0.5, 0)]), col)
		"quema":
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -tam * 1.4), p + Vector2(tam * 0.6, tam * 0.4), p + Vector2(-tam * 0.6, tam * 0.4)]), col)
			draw_circle(p + Vector2(0, tam * 0.3), tam * 0.35, col.lightened(0.5))
		"aturde":
			var q := p
			for j in 3:
				var nq := q + Vector2(tam * (0.6 if j % 2 == 0 else -0.6), tam * 0.6)
				draw_line(q, nq, col, 2)
				q = nq
		"atrapa":
			draw_arc(p, tam, giro, giro + PI, 8, col, 2)
			draw_circle(p + Vector2.from_angle(giro) * tam, 2, col.lightened(0.4))
		"empuja":
			draw_arc(p, tam, giro, giro + PI * 0.6, 8, col, 2)
		"rebota":
			draw_rect(Rect2(p - Vector2(tam, tam) * 0.5, Vector2(tam, tam)), col)
			draw_rect(Rect2(p - Vector2(tam, tam) * 0.5, Vector2(tam * 0.4, tam * 0.4)), Color.WHITE)
		_:
			_estrella(p, tam, col)

# =========================================================
# Remate de duelo
# =========================================================
## Pantalla partida: los ojos del héroe arriba y los del rival abajo
func _plano_miradas(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color.BLACK)
	var mitad := H / 2
	var entra: float = ease(clamp(k * 2.5, 0.0, 1.0), 0.3)
	# franja de arriba: tu cara muy cerca, a la altura de los ojos
	var esc := 11.0
	var px: float = lerpf(-W, 0, entra)
	draw_rect(Rect2(px, 34, W, mitad - 36), color.darkened(0.6))
	draw_set_transform(off_actual + Vector2(px, 0))
	draw_texture_rect_region(retrato, Rect2(W * 0.5 - 24 * esc, 34, 48 * esc, mitad - 36), Rect2(0, 16, 48, (mitad - 36) / esc))
	draw_set_transform(off_actual)
	# franja de abajo: el rival, desde el otro lado
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var px2: float = lerpf(W, 0, entra)
	draw_rect(Rect2(px2, mitad + 2, W, mitad - 36), color_rival.darkened(0.6))
	var esc2 := 9.0
	var ts := tex.get_size()
	draw_set_transform(off_actual + Vector2(px2 + W, 0), 0, Vector2(-1, 1))
	draw_texture_rect_region(tex, Rect2(W * 0.5 - ts.x * esc2 / 2, mitad + 2, ts.x * esc2, mitad - 36), Rect2(0, 2, ts.x, (mitad - 36) / esc2))
	draw_set_transform(off_actual)
	# la línea que separa las dos miradas, eléctrica
	draw_rect(Rect2(0, mitad - 2, W, 4), Color.WHITE)
	for i in 12:
		var x := fmod(i * 61.0 + t * 400.0, W)
		draw_line(Vector2(x, mitad), Vector2(x + 14, mitad + (8 if i % 2 == 0 else -8)), color.lightened(0.4), 2)

## Los dos se lanzan, se cruzan en un destello, y el rival cae
func _plano_cruce(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#120c22"))
	var suelo := H * 0.7
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#241c38"))
	var q: float = clamp(k / 0.35, 0.0, 1.0)
	var hx: float = lerpf(W * 0.15, W * 0.8, ease(q, 0.25))
	var rx: float = lerpf(W * 0.85, W * 0.2, ease(q, 0.25))
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	if q < 1.0:
		# estelas de la carrera
		draw_rect(Rect2(W * 0.15, suelo - 40, hx - W * 0.15, 6), Color(color, 0.6))
		draw_rect(Rect2(rx, suelo - 50, W * 0.85 - rx, 6), Color(color_rival, 0.6))
	_figura(tex_golpe if q >= 1.0 else tex_heroe, Vector2(hx, suelo), 4.0, true, Color.WHITE)
	var caida: float = clamp((k - 0.55) / 0.3, 0.0, 1.0)
	if caida <= 0:
		_figura(tex, Vector2(rx, suelo), 4.0, false, Color.WHITE)
	else:
		# el rival se tambalea y cae de lado
		var s := tex.get_size() * 4.0
		draw_set_transform(off_actual + Vector2(rx, suelo), caida * PI * 0.5, Vector2.ONE)
		draw_texture_rect(tex, Rect2(-s.x / 2, -s.y, s.x, s.y), false, Color(1, 1, 1).lerp(color_rival.darkened(0.4), caida * 0.5))
		draw_set_transform(off_actual)
	if q >= 1.0 and k < 0.6:
		# el tajo de luz que queda en el aire
		var a: float = (k - 0.35) / 0.25
		draw_line(Vector2(W * 0.1, suelo - 100), Vector2(W * 0.9, suelo - 20), Color(1, 1, 1, 1.0 - a), 8.0 * (1.0 - a) + 2)
		draw_line(Vector2(W * 0.1, suelo - 100), Vector2(W * 0.9, suelo - 20), Color(color, 1.0 - a), 3)

# =========================================================
# Remate de coloso
# =========================================================
## El jefe gigante te mira desde arriba; el suelo se agrieta
func _plano_coloso(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color_rival.darkened(0.8))
	var suelo := H * 0.86
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var esc := lerpf(5.6, 6.2, k)
	_figura(tex, Vector2(W * 0.62, suelo + 4), esc, true, Color.WHITE)
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#1a1420"))
	for i in 5:
		var x0 := W * (0.1 + i * 0.2)
		var p := Vector2(x0, suelo)
		for j in int(k * 6):
			var nq := p + Vector2(sin(i * 4.1 + j * 2.3) * 14, 6)
			draw_line(p, nq, color_rival.lightened(0.3), 2)
			p = nq
	_figura(tex_heroe, Vector2(W * 0.2, suelo), 3.0, false, Color.WHITE)

## Saltas muy alto, recortado contra la luna
func _plano_salto(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0c1030"))
	var luna := Vector2(W * 0.5, H * 0.42)
	draw_circle(luna, 92, Color(color.lightened(0.6), 0.25))
	draw_circle(luna, 74, color.lightened(0.7))
	var y: float = lerpf(H + 60, luna.y + 70, ease(k, 0.3))
	_figura(tex_golpe, Vector2(W * 0.5, y), 5.0, false, Color(0.04, 0.02, 0.08))
	for i in 10:
		var x := W * 0.5 + (i - 4.5) * 14
		draw_line(Vector2(x, y + 10), Vector2(x, y + 60 + (i % 3) * 20), Color(1, 1, 1, 0.35), 2)

## Bajas con todo: el coloso se rompe en pedazos que salen volando
func _plano_impacto(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color.WHITE.lerp(color_rival.darkened(0.7), clamp(k * 3.0, 0.0, 1.0)))
	var c := Vector2(W / 2, H * 0.55)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var esc := 7.0
	var s := tex.get_size()
	# el dibujo del jefe se parte en trozos de 8x8 que salen disparados
	var trozo := 8
	for gy in range(0, int(s.y), trozo):
		for gx in range(0, int(s.x), trozo):
			var dir := (Vector2(gx, gy) - s / 2).normalized()
			var vuela := dir * k * k * 420 + Vector2(0, k * k * 160)
			var dst := Rect2(c + (Vector2(gx, gy) - s / 2) * esc + vuela, Vector2(trozo, trozo) * esc)
			draw_texture_rect_region(tex, dst, Rect2(gx, gy, trozo, trozo), Color(1, 1, 1, 1.0 - k * 0.6))
	_rayos(c, t * 4.0, Color(color, 0.5 * (1.0 - k)), Color(1, 1, 1, 0.3 * (1.0 - k)), W)
	draw_circle(c, 20 + k * W * 0.7, Color(color.lightened(0.5), 0.6 * (1.0 - k)))

## El polvo se asienta y tú quedas de pie
func _plano_polvo(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color_rival.darkened(0.82))
	var suelo := H * 0.8
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#1e1828"))
	for i in 7:
		draw_rect(Rect2(W * 0.3 + i * 34 + sin(i) * 10, suelo - 8 - (i % 3) * 5, 18, 10), color_rival.darkened(0.3))
	_figura(tex_heroe, Vector2(W * 0.5, suelo - 14), 5.0, false, Color.WHITE)
	for i in 30:
		var x := fmod(i * 47.0 + k * 40.0, W)
		var y := suelo - 10 - fmod(i * 23.0, 120.0) * (1.0 - k * 0.5)
		draw_circle(Vector2(x, y), 6 + (i % 4) * 3, Color(0.7, 0.65, 0.6, 0.35 * (1.0 - k)))

# =========================================================
# Remate de corte
# =========================================================
## Un destello recorre la varita
func _plano_destello(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#08060e"))
	var esc := 7.0
	_figura(tex_golpe, Vector2(W * 0.4, H * 0.5 + 12.0 * esc), esc, false, Color(0.15, 0.1, 0.2))
	var p := Vector2(W * 0.4 + 9 * esc, H * 0.5 - 4 * esc)
	_estrella(p + Vector2(0, -60 * k), 10 + 40 * sin(k * PI), Color.WHITE)
	draw_line(p, p + Vector2(0, -60 * k), color.lightened(0.5), 4)

## La pantalla se parte en diagonal: la mitad de arriba se desliza y cae
func _plano_corte(W: float, H: float, k: float) -> void:
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var fondo := color_rival.darkened(0.6)
	var esc := 7.0
	var s := tex.get_size() * esc
	var pie := Vector2(W / 2, H * 0.5 + s.y / 2)
	var linea_a := Vector2(-20, H * 0.75)
	var linea_b := Vector2(W + 20, H * 0.25)
	var corte: float = clamp(k / 0.25, 0.0, 1.0)
	var desliza: float = clamp((k - 0.3) / 0.7, 0.0, 1.0)
	# mitad de abajo (quieta)
	draw_rect(Rect2(0, 0, W, H), fondo)
	_figura(tex, pie, esc, true, Color.WHITE)
	# mitad de arriba: se tapa lo de abajo con un polígono y se dibuja de nuevo desplazada
	var mov := Vector2(-60, -40) * desliza * desliza
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -20), Vector2(W + 20, -20), linea_b, linea_a]), Color.BLACK)
	draw_set_transform(off_actual + mov)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -20), Vector2(W + 20, -20), linea_b, linea_a]), fondo.lightened(0.1))
	draw_set_transform(off_actual)
	# el tajo de luz
	draw_line(linea_a, linea_a.lerp(linea_b, corte), Color.WHITE, 6)
	draw_line(linea_a, linea_a.lerp(linea_b, corte), color, 2)
	if corte >= 1.0 and k < 0.45:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 0.8 * (1.0 - (k - 0.25) / 0.2)))

# =========================================================
# Segunda Piel
# =========================================================
## Las líneas de tu piel se encienden con cada latido
func _plano_pulso(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#05030a"))
	var c := Vector2(W / 2, H * 0.52)
	var latido := pow(abs(sin(k * PI * 3.0)), 6.0)
	for i in 3:
		draw_arc(c, 40 + i * 40 + latido * 20, 0, TAU, 48, Color(color, (0.5 - i * 0.12) * (0.4 + latido)), 3)
	_figura(tex_heroe, Vector2(c.x, H * 0.84), 5.0, false, color.darkened(0.55))
	# las líneas de la piel: trazos de luz que crecen por el cuerpo
	var lineas: int = int(Juego.heroe.get("lineas", 2))
	for i in lineas:
		var x0 := c.x - 20 + i * 20
		var largo: float = 150.0 * clamp(k * 1.6 - i * 0.2, 0.0, 1.0)
		var p := Vector2(x0, H * 0.82)
		var paso := 10.0
		var hecho := 0.0
		while hecho < largo:
			var nq := p + Vector2(sin(hecho * 0.08 + i) * 6, -paso)
			draw_line(p, nq, color.lightened(0.3 + latido * 0.5), 3)
			p = nq
			hecho += paso

## Un torbellino de partículas con la forma de tu magia te rodea
func _plano_torbellino(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.88))
	var c := Vector2(W / 2, H * 0.55)
	for i in 60:
		var a: float = i * 0.7 + t * (4.0 + (i % 5))
		var r: float = lerpf(W * 0.55, 30.0, ease(k, 0.6)) * (0.6 + 0.4 * fmod(i * 0.13, 1.0))
		var p := c + Vector2(cos(a) * r, sin(a) * r * 0.45 - (i % 7) * 8)
		_particula(p, 5 + (i % 3) * 2, color.lightened(0.2 + (i % 4) * 0.15), a)
	_figura(tex_heroe, Vector2(c.x, H * 0.82), 5.0, false, Color.WHITE.lerp(color.lightened(0.5), k * 0.6))

## La magia estalla hacia afuera y aparece el nombre de tu Segunda Piel
func _plano_estallido(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.7))
	var c := Vector2(W / 2, H * 0.55)
	_rayos(c, t * 2.0, color.darkened(0.2), color.darkened(0.5), W)
	for i in 40:
		var a := TAU * i / 40.0
		var r := 20 + ease(k, 0.3) * W * 0.6 * (0.5 + 0.5 * fmod(i * 0.29, 1.0))
		_particula(c + Vector2.from_angle(a) * r, 6 + (i % 3) * 3, color.lightened(0.4), a)
	_figura(tex_heroe, Vector2(c.x, H * 0.84), 5.5, false, Color.WHITE)
	_figura(tex_heroe, Vector2(c.x, H * 0.84), 5.5, false, Color(color.lightened(0.6), 0.5 + 0.3 * sin(t * 20)))
	if k < 0.25:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 1.0 - k / 0.25))
	# nombre grande de la transformación
	var f := get_theme_default_font()
	var nombre := titulo.replace("SEGUNDA PIEL · ", "")
	var a2: float = clamp((k - 0.2) / 0.2, 0.0, 1.0)
	draw_string_outline(f, Vector2(0, H * 0.24), nombre.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, W, 24, 8, Color(0, 0, 0, a2))
	draw_string(f, Vector2(0, H * 0.24), nombre.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, W, 24, Color(color.lightened(0.6), a2))

# =========================================================
# Coronación
# =========================================================
## Un círculo de runas se abre en el cielo
func _plano_portal(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#08060f"))
	var c := Vector2(W / 2, H * 0.4)
	var r: float = ease(k, 0.4) * 130
	draw_circle(c, r, Color(color, 0.18))
	draw_arc(c, r, 0, TAU, 64, color.lightened(0.3), 3)
	draw_arc(c, r * 0.75, 0, TAU, 64, Color(color, 0.8), 2)
	for i in 12:
		var a := TAU * i / 12.0 + t * 0.8
		var p := c + Vector2.from_angle(a) * r * 0.87
		draw_rect(Rect2(p - Vector2(4, 6), Vector2(8, 12)), color.lightened(0.5))
		draw_rect(Rect2(p - Vector2(1, 3), Vector2(2, 6)), Color.WHITE)
	for i in 6:
		var a := TAU * i / 6.0 - t * 1.2
		draw_line(c + Vector2.from_angle(a) * r * 0.2, c + Vector2.from_angle(a) * r * 0.75, Color(1, 1, 1, 0.6), 2)
	draw_rect(Rect2(0, H * 0.82, W, H), Color("#1a1626"))
	_figura(tex_golpe, Vector2(W / 2, H * 0.82), 3.0, false, Color(0.05, 0.03, 0.1))
	draw_line(Vector2(W / 2 + 12, H * 0.82 - 60), c, Color(color, 0.5 + 0.5 * k), 3)

## El tiempo se detiene: todo se vuelve gris y un reloj enorme gira
func _juicio_tiempo(W: float, H: float, k: float, suelo: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.5, 0.55, 0.6, 0.45 * clamp(k * 2.0, 0.0, 1.0)))
	var c := Vector2(W / 2, H * 0.4)
	draw_arc(c, 110, 0, TAU, 64, color, 4)
	for i in 12:
		var a := TAU * i / 12.0
		draw_line(c + Vector2.from_angle(a) * 96, c + Vector2.from_angle(a) * 108, color.lightened(0.4), 3)
	var giro: float = (1.0 - ease(k, 0.2)) * TAU * 3.0
	draw_line(c, c + Vector2.from_angle(giro - PI / 2) * 90, Color.WHITE, 4)
	draw_line(c, c + Vector2.from_angle(giro * 0.2 - PI / 2) * 60, color.lightened(0.5), 6)
	for i in 20:
		draw_rect(Rect2(fmod(i * 71.0, W), fmod(i * 37.0, suelo), 3, 3), Color(1, 1, 1, 0.7))

## Una ráfaga gigante arrastra a todos
func _juicio_viento(W: float, H: float, k: float, suelo: float) -> void:
	for i in 26:
		var y := fmod(i * 29.0, suelo)
		var x := fmod(t * 900.0 + i * 151.0, W + 200) - 100
		draw_line(Vector2(x, y), Vector2(x + 90, y - 6), Color(color.lightened(0.4), 0.8), 3)
		draw_arc(Vector2(x + 90, y - 20), 14, PI * 0.5, PI * 1.5, 8, Color(1, 1, 1, 0.5), 2)

## Muros de roca o espejos suben del suelo
func _juicio_muro(W: float, H: float, k: float, suelo: float) -> void:
	for i in 8:
		var alto: float = clamp(k * 3.0 - i * 0.15, 0.0, 1.0) * (100 + (i % 3) * 30)
		var x := W * (0.06 + i * 0.12)
		draw_rect(Rect2(x, suelo - alto, 50, alto), color.darkened(0.2))
		draw_rect(Rect2(x + 6, suelo - alto + 6, 10, max(0.0, alto - 12)), color.lightened(0.4))

## Un segundo sol se enciende y todo se llena de luz que cura
func _juicio_sol(W: float, H: float, k: float, suelo: float) -> void:
	var c := Vector2(W / 2, H * 0.3)
	_rayos(c, t * 0.6, Color(color, 0.4), Color(1, 1, 1, 0.1), W)
	draw_circle(c, 30 + k * 60, color.lightened(0.5))
	for i in 24:
		var p := Vector2(fmod(i * 53.0, W), suelo - fmod(t * 60.0 + i * 31.0, suelo))
		draw_circle(p, 3, Color(0.6, 1.0, 0.6, 0.8))

## Una guadaña de luz corta el hilo de los más débiles
func _juicio_hilo(W: float, H: float, k: float, suelo: float) -> void:
	for i in 5:
		var x := W * (0.2 + i * 0.15)
		draw_line(Vector2(x, 0), Vector2(x, suelo - 70), Color(1, 1, 1, 0.6 if k < 0.5 else 0.0), 1)
	var a: float = lerpf(-PI * 0.9, -PI * 0.1, ease(clamp(k * 1.5, 0.0, 1.0), 0.3))
	var c := Vector2(W / 2, suelo + 40)
	draw_arc(c, W * 0.42, -PI, a, 40, color.lightened(0.4), 10)
	draw_arc(c, W * 0.42, -PI, a, 40, Color.WHITE, 3)

## Final del duelo: tu silueta de espaldas al sol de tu magia, el rival cae detrás
func _plano_silueta(W: float, H: float, k: float) -> void:
	var suelo := H * 0.72
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.7))
	# cielo en franjas, como un atardecer de tu color
	for i in 6:
		draw_rect(Rect2(0, 34 + i * 26, W, 26), color.darkened(0.6 - i * 0.08))
	var sol := Vector2(W * 0.5, suelo - 10)
	draw_circle(sol, 90 + k * 10, Color(color.lightened(0.3), 0.5))
	draw_circle(sol, 66 + k * 8, color.lightened(0.55))
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#0a0812"))
	# el rival cae de rodillas al fondo, pequeño
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var caida: float = clamp(k / 0.5, 0.0, 1.0)
	var s := tex.get_size() * 2.5
	draw_set_transform(off_actual + Vector2(W * 0.74, suelo), caida * PI * 0.45, Vector2.ONE)
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2)]:
		draw_texture_rect(tex, Rect2(Vector2(-s.x / 2, -s.y) + o, s), false, Color(color_rival.lightened(0.3), 0.8))
	draw_texture_rect(tex, Rect2(-s.x / 2, -s.y, s.x, s.y), false, Color(0.3, 0.24, 0.38))
	draw_set_transform(off_actual)
	# tú, de espaldas y en sombra, con la capa al viento
	_figura(tex_golpe if tex_golpe else tex_heroe, Vector2(W * 0.36, suelo + 4), 5.0, true, Color(0.04, 0.02, 0.06))
	for i in 18:
		var x: float = fmod(i * 61.0 + t * 40.0 * (1 + i % 3), W)
		var y: float = suelo - fmod(i * 37.0 + t * 30.0, suelo - 40)
		draw_rect(Rect2(x, y, 2, 2), Color(color.lightened(0.6), 0.8))

# ---------------- Remates nuevos (v0.7.7) ----------------
## Tormenta: el cielo se cierra y caen rayos de tu color sobre el jefe, cada vez más seguidos
func _plano_tormenta(W: float, H: float, k: float) -> void:
	var suelo := H * 0.74
	draw_rect(Rect2(0, 0, W, H), Color("#0c0a18").lerp(color.darkened(0.8), 0.4))
	# nubes que se arremolinan
	for i in 9:
		var cx: float = fmod(i * 97.0 + t * 30.0 * (1 + i % 2), W + 160) - 80
		draw_circle(Vector2(cx, 44 + (i % 3) * 14), 48 + (i % 4) * 8, Color("#1e1830").lerp(color.darkened(0.6), 0.25))
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#08060e"))
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var centro := Vector2(W * 0.62, suelo)
	# cuántos rayos van cayendo: cada vez más seguidos
	var golpes: int = int(pow(k, 0.7) * 9.0)
	var tiembla := Vector2(sin(t * 90.0) * 3.0, 0) if golpes > 0 else Vector2.ZERO
	_figura(tex, centro + tiembla, _esc_alto(tex, 190.0), true, Color.WHITE.lerp(color.lightened(0.5), 0.35 if golpes % 2 == 1 else 0.0))
	for g in golpes:
		var x: float = centro.x + sin(g * 2.3) * 60.0
		var vida: float = k * 9.0 - g
		if vida < 0 or vida > 1.4:
			continue
		var a: float = 1.0 - vida / 1.4
		var p := Vector2(x, 34)
		var pts := PackedVector2Array([p])
		for j in 7:
			p += Vector2(sin(g * 7.1 + j * 3.3) * 22.0, (suelo - 70.0) / 7.0)
			pts.append(p)
		draw_polyline(pts, Color(color.lightened(0.3), a * 0.5), 10)
		draw_polyline(pts, Color(1, 1, 1, a), 3)
		draw_circle(Vector2(p.x, suelo - 30), 26 * a, Color(color.lightened(0.5), a * 0.6))
	# destello de cada rayo
	if golpes > 0 and fmod(k * 9.0, 1.0) < 0.15:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 0.25))
		sacudida = max(sacudida, 0.1)
	if k > 0.86:
		# el último, enorme
		draw_rect(Rect2(centro.x - 40, 34, 80, suelo - 34), Color(1, 1, 1, (k - 0.86) / 0.14))
		draw_rect(Rect2(0, 0, W, H), Color(color.lightened(0.7), (k - 0.86) / 0.14 * 0.8))

## Combo: apareces a los lados del jefe, una y otra vez, con estelas, y lo golpeas ocho veces
func _plano_combo(W: float, H: float, k: float) -> void:
	var suelo := H * 0.74
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.75))
	_rayos(Vector2(W / 2, suelo - 90), t * 0.8, color.darkened(0.45), color.darkened(0.65), W)
	_lineas_velocidad(W, H, color.lightened(0.4))
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#0a0812"))
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var centro := Vector2(W / 2, suelo)
	var golpe: int = min(int(k * 8.0), 7)
	var fase: float = fmod(k * 8.0, 1.0)
	# el jefe, que retrocede un poco con cada golpe
	var empuje: float = (1.0 - fase) * 10.0 * (1 if golpe % 2 == 0 else -1)
	_figura(tex, centro + Vector2(empuje, 0), _esc_alto(tex, 170.0), true, Color.WHITE.lerp(Color(1, 0.6, 0.6), (1.0 - fase) * 0.6))
	# estelas de tus apariciones anteriores
	for g in golpe:
		var lado: int = 1 if g % 2 == 0 else -1
		var alto: float = [0.0, -40.0, 10.0, -70.0][g % 4]
		_figura(tex_golpe, centro + Vector2(-lado * 110, alto), 3.6, lado < 0, Color(color.lightened(0.4), 0.18))
	# tú, en la posición del golpe actual
	var lado_a: int = 1 if golpe % 2 == 0 else -1
	var alto_a: float = [0.0, -40.0, 10.0, -70.0][golpe % 4]
	_figura(tex_golpe, centro + Vector2(-lado_a * lerpf(140.0, 70.0, min(fase * 3.0, 1.0)), alto_a), 4.0, lado_a < 0, Color.WHITE)
	# chispa del impacto y número del combo
	if fase > 0.3 and fase < 0.7:
		var imp := centro + Vector2(-lado_a * 30, alto_a - 90)
		_estrella(imp, 30 * (1.0 - abs(fase - 0.5) * 4.0), color.lightened(0.6))
		if not ya_sono.has("combo%d" % golpe):
			ya_sono["combo%d" % golpe] = true
			Sonido.tocar("golpe", 1.0 + golpe * 0.08)
			sacudida = 0.12
	var f := get_theme_default_font()
	var txt := "x%d" % (golpe + 1)
	draw_string_outline(f, Vector2(W * 0.08, H * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 8, Color.BLACK)
	draw_string(f, Vector2(W * 0.08, H * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, color.lightened(0.5))
	if golpe == 7 and fase > 0.6:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (fase - 0.6) / 0.4))

## Escala para que un dibujo mida como mucho "alto" píxeles (los monstruos son más grandes que las personas)
func _esc_alto(tex: Texture2D, alto: float) -> float:
	if tex == null:
		return 4.0
	return min(5.0, alto / max(tex.get_height(), 1), alto * 1.1 / max(tex.get_width(), 1))


# ---------------------------------------------------------
# v0.7.8 · Remates de las dos manos
# ---------------------------------------------------------
## Espejo roto, 1: el jefe dentro de un cristal gigante; tu reflejo se acerca y aparece la primera grieta
func _plano_espejo(W: float, H: float, k: float) -> void:
	var suelo := H * 0.74
	draw_rect(Rect2(0, 0, W, H), Color("#120a22"))
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	# el marco del cristal: un rombo enorme que late
	var c := Vector2(W / 2, H * 0.46)
	var r := H * 0.42
	var rombo := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 1.3, 0), c + Vector2(0, r), c + Vector2(-r * 1.3, 0)])
	draw_colored_polygon(rombo, Color(color_rival.lightened(0.3), 0.18))
	draw_polyline(rombo + PackedVector2Array([rombo[0]]), Color(color_rival.lightened(0.5), 0.8), 3)
	# el jefe dentro, quieto; tu reflejo superpuesto, cada vez más cerca
	_figura(tex, Vector2(c.x + 40, suelo), _esc_alto(tex, 170.0), true, Color(1, 1, 1, 0.9))
	_figura(tex_golpe, Vector2(lerpf(-40.0, c.x - 60, ease(k, 0.5)), suelo), 4.0, false, Color(color.lightened(0.5), 0.55))
	# brillo que barre el cristal
	var bx: float = lerpf(c.x - r * 1.3, c.x + r * 1.3, fmod(t * 0.9, 1.0))
	draw_line(Vector2(bx - 20, c.y - r), Vector2(bx + 20, c.y + r), Color(1, 1, 1, 0.25), 8)
	# la primera grieta, al final
	if k > 0.7:
		var q := (k - 0.7) / 0.3
		var p := c + Vector2(-20, -10)
		var pts := PackedVector2Array([p])
		for j in 6:
			p += Vector2(sin(j * 2.1) * 26, -r / 6.0 * q)
			pts.append(p)
		draw_polyline(pts, Color(1, 1, 1, 0.9), 2)

## Espejo roto, 2: el cristal estalla en astillas que vuelan despacio; en cada una se ve tu reflejo
func _plano_astillas(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), color.darkened(0.8))
	_rayos(Vector2(W / 2, H / 2), t * 0.5, color.darkened(0.55), color.darkened(0.7), W)
	var c := Vector2(W / 2, H * 0.48)
	var q: float = ease(k, 0.6)
	for i in 22:
		var ang: float = i * 2.399 + 0.3
		var dist: float = 20.0 + q * (140.0 + fmod(i * 37.0, 160.0))
		var p := c + Vector2.from_angle(ang) * dist
		var tam: float = 10.0 + fmod(i * 13.0, 18.0)
		var giro: float = ang + q * (2.0 + i % 3)
		var pts := PackedVector2Array([p + Vector2.from_angle(giro) * tam, p + Vector2.from_angle(giro + 2.2) * tam * 0.7, p + Vector2.from_angle(giro + 4.0) * tam * 0.9])
		draw_colored_polygon(pts, Color(color_rival.lightened(0.4), 0.55))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1, 1, 1, 0.8), 1.5)
		# tu reflejo diminuto en las astillas grandes
		if tam > 20 and tex_heroe:
			_figura(tex_heroe, p + Vector2(0, tam * 0.5), 0.9, false, Color(color.lightened(0.6), 0.7))
	# tú en el centro, con el puño hacia delante
	_figura(tex_golpe, Vector2(c.x - 30, H * 0.78), lerpf(4.5, 6.0, k), false, Color.WHITE)
	_estrella(c + Vector2(30, -10), 40 * (1.0 - q) + 10, Color(1, 1, 1, 0.9))
	if k < 0.12:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 1.0 - k / 0.12))

## Red cortada, 1: la sala llena de hilos; ella en el centro, sostenida por ellos
func _plano_red(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0c0616"))
	var c := Vector2(W * 0.6, H * 0.46)
	_hilos_red(W, H, c, -1.0)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	_figura(tex, Vector2(c.x, c.y + 70 + sin(t * 2.0) * 4), _esc_alto(tex, 150.0), true, Color.WHITE)
	# tú tocas un hilo con la punta de la varita: se enciende un punto
	_figura(tex_golpe, Vector2(W * 0.12, H * 0.8), 4.0, false, Color.WHITE)
	if k > 0.6:
		var p := Vector2(W * 0.12 + 32, H * 0.8 - 74)
		draw_circle(p, 6 + 6 * sin(t * 20.0), color.lightened(0.5))

## Los hilos de la red: radios desde "c" hasta los bordes, y anillos; "luz" (0..1) los enciende desde fuera
func _hilos_red(W: float, H: float, c: Vector2, luz: float) -> void:
	var gris := Color("#b070ff", 0.35)
	for i in 14:
		var ang: float = TAU * i / 14.0 + 0.2
		var fin := c + Vector2.from_angle(ang) * W
		draw_line(c, fin, gris, 1.5)
		if luz >= 0.0:
			# la parte encendida va desde fuera hacia el centro
			var desde: Vector2 = fin
			var hasta: Vector2 = fin.lerp(c, clamp(luz * 1.15 - (i % 4) * 0.05, 0.0, 1.0))
			draw_line(desde, hasta, Color(color.lightened(0.3), 0.9), 3)
			draw_circle(hasta, 4, Color(1, 1, 1, 0.9))
	for anillo in 5:
		var rr: float = 40.0 + anillo * 55.0
		var col := gris
		if luz >= 0.0 and luz > 1.0 - anillo * 0.18:
			col = Color(color.lightened(0.3), 0.8)
		var pts := PackedVector2Array()
		for i in 15:
			pts.append(c + Vector2.from_angle(TAU * i / 14.0 + 0.2) * rr)
		draw_polyline(pts, col, 1.5)

## Red cortada, 2: tu magia corre por todos los hilos como una mecha y estalla en el centro
func _plano_mecha(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#0c0616").lerp(color.darkened(0.8), k * 0.6))
	var c := Vector2(W * 0.6, H * 0.46)
	_hilos_red(W, H, c, k / 0.8)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var sacude := Vector2(sin(t * 80.0) * 3.0, 0) if k > 0.5 else Vector2.ZERO
	_figura(tex, Vector2(c.x, c.y + 70) + sacude, _esc_alto(tex, 150.0), true, Color.WHITE.lerp(color.lightened(0.5), clamp((k - 0.5) * 2.0, 0.0, 0.7)))
	if k > 0.8:
		var q := (k - 0.8) / 0.2
		draw_circle(c, 20 + q * W, Color(color.lightened(0.6), 1.0 - q))
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, q * 0.9))

# ---------------------------------------------------------
# v0.7.8 · Remates del villano final (para su batalla, en la 0.7.9)
# ---------------------------------------------------------
## Eclipse, 1: una sombra tapa la luna; el villano, gigante, a contraluz
func _plano_eclipse(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#05030a"))
	var luna := Vector2(W / 2, H * 0.4)
	draw_circle(luna, 70, Color("#f0e8d0"))
	# la sombra avanza sobre la luna
	draw_circle(luna + Vector2(lerpf(-150.0, 0.0, ease(k, 0.5)), 0), 72, Color("#05030a"))
	# corona roja alrededor cuando ya está tapada
	if k > 0.7:
		var q := (k - 0.7) / 0.3
		for i in 24:
			var ang: float = TAU * i / 24.0 + t * 0.3
			draw_line(luna + Vector2.from_angle(ang) * 72, luna + Vector2.from_angle(ang) * (80 + 30 * q * (0.5 + 0.5 * sin(i * 3.1))), Color(color_rival, 0.8), 2)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	_figura(tex, Vector2(W / 2, H * 0.95), _esc_alto(tex, 220.0), true, Color(0.05, 0.02, 0.08))
	draw_rect(Rect2(0, H * 0.9, W, H * 0.1), Color("#05030a"))

## Eclipse, 2: las quince varas giran en un anillo; una a una se encienden con tu color y caen sobre él
func _plano_quince(W: float, H: float, k: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#07040e").lerp(color.darkened(0.75), k))
	var c := Vector2(W / 2, H * 0.48)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	_figura(tex, Vector2(c.x, H * 0.82), _esc_alto(tex, 160.0), true, Color.WHITE.lerp(color.lightened(0.5), clamp((k - 0.6) * 2.5, 0.0, 0.8)))
	var encendidas: int = int(k * 15.0 / 0.85)
	for i in 15:
		var ang: float = TAU * i / 15.0 + t * (1.0 + k * 2.0)
		var radio: float = 150.0
		if i < encendidas:
			radio = lerpf(150.0, 10.0, clamp(k * 1.3 - i * 0.04, 0.0, 1.0))
		var p := c + Vector2(cos(ang) * radio * 1.3, sin(ang) * radio * 0.55)
		var col_v: Color = Color(Mundo.VARAS[i][6]) if i < Mundo.VARAS.size() else color
		var on: bool = i < encendidas
		var d := Vector2.from_angle(ang + PI / 2) * 18
		draw_line(p - d, p + d, (color.lightened(0.4) if on else col_v.darkened(0.5)), 4)
		draw_circle(p - d, 5, (Color.WHITE if on else col_v))
		if on:
			draw_circle(p - d, 12, Color(color.lightened(0.4), 0.3))
	if k > 0.85:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (k - 0.85) / 0.15))

## El último eco, 1: todo se queda quieto y gris; solo tu silueta conserva el color
func _plano_quieto_gris(W: float, H: float, k: float) -> void:
	var suelo := H * 0.74
	draw_rect(Rect2(0, 0, W, H), Color("#3a3a3e"))
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#2a2a2c"))
	# gotas de lluvia congeladas en el aire
	for i in 60:
		var x: float = fmod(i * 61.0, W)
		var y: float = fmod(i * 37.0, suelo)
		draw_rect(Rect2(x, y, 1, 6), Color(0.8, 0.8, 0.8, 0.4))
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	_figura(tex, Vector2(W * 0.68, suelo), _esc_alto(tex, 180.0), true, Color(0.55, 0.55, 0.58))
	_figura(tex_heroe, Vector2(W * 0.24, suelo), 4.2, false, Color.WHITE)
	# un latido de tu color que sale de ti
	var q := fmod(t * 1.2, 1.0)
	draw_arc(Vector2(W * 0.24, suelo - 60), 20 + q * 80, 0, TAU, 40, Color(color, 0.6 * (1.0 - q)), 2)

## El último eco, 2: cruzas la pantalla en un instante; detrás de ti el color vuelve en una onda
func _plano_eco(W: float, H: float, k: float) -> void:
	var suelo := H * 0.74
	var x_onda: float = lerpf(-40.0, W + 200.0, ease(k, 0.7))
	draw_rect(Rect2(0, 0, W, H), Color("#3a3a3e"))
	# lo que ya cruzó la onda recupera el color
	draw_rect(Rect2(0, 0, x_onda, H), color.darkened(0.7))
	draw_rect(Rect2(0, suelo, W, H - suelo), Color("#2a2a2c"))
	draw_rect(Rect2(0, suelo, x_onda, H - suelo), color.darkened(0.85))
	for i in 4:
		draw_line(Vector2(x_onda - i * 14, 0), Vector2(x_onda - i * 14 - 30, H), Color(color.lightened(0.5), 0.8 - i * 0.2), 4 - i)
	var tex: Texture2D = tex_rival if tex_rival else tex_heroe
	var pasado: bool = x_onda > W * 0.68
	_figura(tex, Vector2(W * 0.68, suelo), _esc_alto(tex, 180.0), true, Color.WHITE if pasado else Color(0.55, 0.55, 0.58))
	# tú, en la punta de la onda, con estela
	for e in 5:
		_figura(tex_golpe, Vector2(x_onda - 40 - e * 30, suelo), 4.2, false, Color(color.lightened(0.4), 0.5 - e * 0.1))
	_figura(tex_golpe, Vector2(x_onda - 20, suelo), 4.4, false, Color.WHITE)
	if pasado and not ya_sono.has("eco_golpe"):
		ya_sono["eco_golpe"] = true
		Sonido.tocar("golpe_fuerte", 0.8)
		sacudida = 0.4
	if pasado:
		_estrella(Vector2(W * 0.68, suelo - 90), 50, Color(1, 1, 1, 0.9))
