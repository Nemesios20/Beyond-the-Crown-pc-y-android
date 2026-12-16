extends "res://scripts/epilogo.gd"
## 0.7.5 · Antes de partir y la llegada al castillo del cielo.
## Cinemáticas con su propia música en cada momento:
##   "voz"        la voz del villano en la noche          (música "voz")
##   "despedida"  despedirte de tu familia                 (música "despedida")
##   "juramento"  el juramento de los ocho al amanecer     (música "juramento")
##   "vuelo"      las escobas, el castillo y la llegada    (música "vuelo")
##   "transforma" la primera mano cambia de forma          (música "mano")
## Usa las mismas ayudas que la cinemática del final (epilogo.gd).

const MORADO := Color("#a040ff")
const ORO_LUZ := Color("#ffd65a")

var modo := "voz"

const MUSICA := {"voz": "voz", "despedida": "despedida", "juramento": "juramento", "vuelo": "vuelo", "despegue": "vuelo", "llegada": "vuelo", "transforma": "mano", "transforma2": "mano2", "revive": "cima", "libera": "cima", "malditas": "voz"}

func _ready() -> void:
	Juego.asegurar_traidor()
	super._ready()
	Sonido.musica(MUSICA.get(modo, "historia"))

func _planos() -> Array:
	var r: Array = []
	match modo:
		"voz":
			var tiene_vara: bool = Juego.heroe.get("vara", -1) >= 0
			r = [
				["voz_noche", 6.0, "La última noche, una luz morada cruza el cielo del norte... y entra por tu ventana."],
				["voz_ojos", 6.0, "La luz se vuelve humo. Dentro del humo se abren dos ojos rojos."],
				["voz_habla", 8.0, "«Así que tú eres {H}, el de las ruinas. Te he oído entrenar toda la semana. No vengas. Allí arriba nadie va a tener piedad de ti.»"],
				["voz_fin", 6.0, "El humo se apaga de golpe." + (" Tu Magic Cane sigue brillando un buen rato, como si estuviera enfadada." if tiene_vara else " Esa noche no vuelves a dormir.")],
			]
		"despedida":
			var fam: int = Historia.confianza("familia")
			var t2: String
			if fam >= 2:
				t2 = "Tu madre te abraza sin decir nada. Tu padre te pone en la mano un pan envuelto en tela: «Vuelve a comértelo aquí.»"
			elif fam <= -2:
				t2 = "Tu padre no sale de su cuarto. Tu madre te mira desde la puerta: «Siempre eliges lo difícil.» Pero antes de que te vayas, te arregla el cuello de la túnica."
			else:
				t2 = "Tus padres no saben qué decir. Al final tu madre solo dice: «Ten cuidado.» Y tu padre: «Y vuelve.»"
			r = [
				["casa", 6.0, "Al amanecer vuelas a casa. Solo tienes una hora."],
				["familia", 8.0, t2],
				["adios", 6.0, "Al irte, miras atrás una sola vez."],
			]
		"juramento":
			r = [
				["circulo", 6.0, "En el Salón del Consejo se reúnen los ocho: cuatro Visionarios Divinos y los cuatro alumnos más fuertes de las academias."],
				["juran", 8.0, "Repiten el juramento de los cinco primeros reyes: «Respeto entre los reinos. Nunca más una guerra entre nosotros.»"],
				["luz", 6.5, "El círculo del tratado se enciende bajo sus pies. Por un momento, parece que los cinco reyes están ahí con ellos."],
			]
		"vuelo", "despegue", "llegada":
			r = [
				["despegan", 6.0, "Ocho escobas despegan desde la torre más alta."],
				["nubes", 6.0, "Suben por encima de las nubes, siguiendo el rastro de luz de las varas."],
				["castillo", 8.0, "Y entonces lo ven: un castillo de piedra negra flotando en el cielo, atado a nada."],
				["aterrizan", 6.0, "Aterrizan en la gran terraza. El aire huele a tormenta."],
				["separan", 8.0, "Hay tres puertas. {DEF}: «Nos dividimos. Nosotros nos encargamos de los de abajo. {H}, tú sigue de frente.»"],
			]
			# 0.8.0 · el vuelo se juega: la cinemática se parte en el despegue y la llegada
			if modo == "despegue":
				r = [r[0]]
			elif modo == "llegada":
				r = r.slice(2)
		"transforma":
			r = [
				["rodilla", 6.0, "Garran cae de rodillas. El guantelete de cristal empieza a latir."],
				["devora", 8.0, "«No... todavía no. Padre dijo que solo en caso de...» El cristal le trepa por el brazo y le cubre los hombros."],
				["abismo", 7.0, "Garran se levanta, más grande que antes. Ya no es la Mano Derecha: es el Brazo del Abismo."],
			]
		"revive":
			r = [
				["cae", 6.0, "{T} cae de rodillas en el centro del círculo... y empieza a reírse."],
				["linea", 8.0, "«¿Creíste que era todo?» Una línea nueva se le abre en la cara: morada, torcida, hecha a la fuerza. Una que nadie le dio."],
				["cane", 8.0, "De la manga saca una Magic Cane negra, llena de espinas. No la hizo ningún dios: la hizo él. «Hasta aquí llegaste.»"],
			]
		"libera":
			r = [
				["tiron", 6.0, "Entre las quince varas encadenadas, una tira de sus cadenas: {VARA}."],
				["rompe", 7.0, "Las cadenas rojas estallan. {VARA} cruza el cielo como una estrella y vuelve a tu mano."],
				["grito", 6.0, "{T} mira el anillo de varas. Le falta una."],
			]
		"malditas":
			r = [
				["campo", 7.0, "Cuando terminó la guerra de los cinco reinos, el campo de batalla quedó lleno de rabia: la de los que cayeron, la de los que perdieron y la de los que nunca perdonaron."],
				["nacen", 8.0, "Pero aquel campo guardaba algo más. Una noche, donde más se había sufrido, ocho varas subieron de la tierra. Nadie las hizo: nacieron del dolor y del odio de la guerra."],
				["precio", 8.0, "Un soldado tomó la primera. Se volvió más fuerte que nadie... pero cada día la vara se llevaba algo suyo. Y nunca devolvía lo que se llevaba."],
				["sellan", 8.0, "Los primeros Visionarios no pudieron destruirlas. Así que las encadenaron en un santuario al pie del muro, lejos de las quince."],
				["esperan", 7.0, "Desde entonces esperan, dormidas bajo las cadenas. Y a veces... llaman a alguien por su nombre."],
			]
		"transforma2":
			r = [
				["grieta", 6.0, "La máscara de Sorel se raja. Por la grieta asoma un hilo de luz violeta."],
				["hilos", 8.0, "«Padre... dame más.» Los velos de la sala se deshacen en mil hilos que vuelan hacia ella y la envuelven."],
				["tejedora", 7.0, "Sorel flota sobre el suelo, con un manto de hilos que se mueve solo. Es la Tejedora del Velo."],
			]
	for p in r:
		p[2] = Historia.f(p[2])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	match planos[n][0]:
		"voz_ojos":
			Sonido.repetir("latido", 4, 1.1)
		"voz_habla":
			sacudida = 0.2
			Sonido.tocar("poder", 0.5)
		"voz_fin": Sonido.tocar("viento", 1.2)
		"juran": Sonido.repetir("coro", 2, 3.2)
		"luz":
			sacudida = 0.2
			Sonido.tocar("logro", 0.8)
		"despegan", "nubes": Sonido.repetir("viento", 3, 2.6)
		"castillo":
			sacudida = 0.3
			Sonido.tocar("retumbo", 1.0)
		"aterrizan": Sonido.tocar("aterriza", 0.8)
		"rodilla": Sonido.tocar("golpe_fuerte", 0.8)
		"devora":
			Sonido.tocar("sello", 0.9)
		"abismo", "tejedora":
			sacudida = 1.0
			Sonido.tocar("golpe_fuerte", 0.6)
			Sonido.repetir("retumbo", 2, 0.9, 0.8)
			Sonido.tocar("poder", 0.7)
		"grieta": Sonido.tocar("golpe_fuerte", 1.1)
		"cae": Sonido.tocar("golpe_fuerte", 0.7)
		"linea":
			sacudida = 0.4
			Sonido.tocar("sello", 0.6)
		"cane":
			sacudida = 1.0
			Sonido.tocar("golpe_fuerte", 0.5)
			Sonido.tocar("poder", 0.5)
			Sonido.repetir("retumbo", 2, 1.2, 0.8)
		"tiron": Sonido.repetir("cadenas", 3, 0.8, 1.0)
		"rompe":
			sacudida = 0.5
			Sonido.tocar("logro", 1.0)
			Sonido.tocar("poder", 1.2)
		"grito": Sonido.tocar("retumbo", 0.7)
		"hilos": Sonido.repetir("cadenas", 3, 1.6, 1.2)
		"campo": Sonido.tocar("viento", 0.7)
		"nacen":
			sacudida = 0.4
			Sonido.repetir("retumbo", 2, 1.4, 0.7)
		"precio": Sonido.repetir("latido", 3, 1.0)
		"sellan": Sonido.repetir("cadenas", 4, 0.9, 0.9)
		"esperan": Sonido.tocar("sello", 0.5)

func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color("#07040e"))
	match planos[n][0]:
		"voz_noche": _voz(w, hh, 0)
		"voz_ojos": _voz(w, hh, 1)
		"voz_habla": _voz(w, hh, 2)
		"voz_fin": _voz(w, hh, 3)
		"casa": _casa(w, hh, 0)
		"familia": _casa(w, hh, 1)
		"adios": _casa(w, hh, 2)
		"circulo": _juramento(w, hh, 0)
		"juran": _juramento(w, hh, 1)
		"luz": _juramento(w, hh, 2)
		"despegan": _vuelo(w, hh, 0)
		"nubes": _vuelo(w, hh, 1)
		"castillo": _castillo(w, hh)
		"aterrizan": _terraza(w, hh, false)
		"separan": _terraza(w, hh, true)
		"rodilla": _garran(w, hh, 0)
		"devora": _garran(w, hh, 1)
		"abismo": _garran(w, hh, 2)
		"grieta": _sorel(w, hh, 0)
		"cae": _cima(w, hh, 0)
		"linea": _cara_linea(w, hh)
		"cane": _cima(w, hh, 1)
		"tiron": _anillo_varas(w, hh, 0)
		"rompe": _anillo_varas(w, hh, 1)
		"grito": _cima(w, hh, 2)
		"hilos": _sorel(w, hh, 1)
		"tejedora": _sorel(w, hh, 2)
		"campo": _malditas(w, hh, 0)
		"nacen": _malditas(w, hh, 1)
		"precio": _malditas(w, hh, 2)
		"sellan": _malditas(w, hh, 3)
		"esperan": _malditas(w, hh, 4)
	# 0.9.3 · el momento de la transformación: destello, líneas de velocidad y su nombre nuevo en grande
	match planos[n][0]:
		"abismo": _estallido(w, hh, MORADO, "EL BRAZO DEL ABISMO")
		"tejedora": _estallido(w, hh, ROSA, "LA TEJEDORA DEL VELO")
		"cane": _estallido(w, hh, ROJO_H, "LA FORMA PROHIBIDA")
		"devora", "hilos", "linea":
			# la carga: el aire tiembla cada vez más y los bordes se oscurecen
			sacudida = max(sacudida, 0.06 + 0.2 * clamp(t / dur_plano(), 0.0, 1.0))
			for k in 6:
				draw_rect(Rect2(-10, -10 + k * 6, w + 20, 6), Color(0, 0, 0, 0.12 * (6 - k) * clamp(t / 3.0, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, w, 14), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.6))
	var dur: float = dur_plano()
	var a: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(a, 0.0, 1.0)))

# ---------------------------------------------------------
# Ayudas
# ---------------------------------------------------------
func _estrellas(w: float, alto: float, cant: int, semilla: int) -> void:
	for k in cant:
		var rr := RandomNumberGenerator.new()
		rr.seed = semilla * 97 + k
		var bri := 0.5 + 0.5 * sin(total * 2.0 + k)
		draw_rect(Rect2(rr.randf() * w, rr.randf() * alto, 2, 2), Color(1, 1, 1, 0.25 + 0.5 * bri))

func _nube(c: Vector2, ancho: float, col: Color) -> void:
	for k in 5:
		var dx := (k - 2) * ancho * 0.22
		draw_circle(c + Vector2(dx, -abs(k - 2) * -3.0 - (8 if k == 2 else 0)), ancho * (0.22 if k != 2 else 0.3), col)

## Una silueta sencilla (para gente sin aspecto guardado: padres, campeones)
var _figuras := {}

## Alguien sin nombre (otro Visionario, tus padres, los reyes de luz): usa el mismo
## muñeco que todos los personajes del juego, con su ropa de un color.
func _figura(pie: Vector2, esc: float, ropa_c: Color, pelo: Color, mira: int = 1, alto: float = 1.0) -> void:
	var clave := ropa_c.to_html(false) + pelo.to_html(false)
	if not _figuras.has(clave):
		var ap: Dictionary = Juego.apariencia_al_azar()
		ap["adulto"] = true
		_figuras[clave] = ap
	var c := Color(ropa_c, 1.0)
	var tex := Arte.personaje(_figuras[clave], c, c.lightened(0.45), "quieto", int(total * 3), {})
	var w: float = tex.get_width() * esc * 0.92
	var hh: float = tex.get_height() * esc * 0.92 * (1.0 + (alto - 1.0) * 0.3)
	var rect := Rect2(pie.x - w / 2, pie.y - hh, w, hh)
	if mira < 0:
		rect.size.x = -w
	draw_texture_rect(tex, rect, false, Color(1, 1, 1, ropa_c.a))

## Una escoba con alguien encima, volando hacia la derecha
func _escoba(c: Vector2, esc: float, quien: String, col: Color) -> void:
	var balanceo := sin(total * 3.0 + c.x * 0.05) * 3.0
	c.y += balanceo
	# estela
	for k in 6:
		draw_circle(c + Vector2(-26 * esc - k * 8 * esc, 2 * esc + sin(total * 6 + k) * 2), (3.0 - k * 0.4) * esc, Color(col, 0.5 - k * 0.07))
	# palo y paja
	draw_line(c + Vector2(-22 * esc, 2 * esc), c + Vector2(18 * esc, -1 * esc), Color("#8a5a30"), 2.5 * esc)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-22 * esc, -2 * esc), c + Vector2(-34 * esc, -5 * esc), c + Vector2(-34 * esc, 9 * esc), c + Vector2(-22 * esc, 6 * esc)]), Color("#d8b060"))
	draw_line(c + Vector2(-22 * esc, -1 * esc), c + Vector2(-22 * esc, 5 * esc), Color("#6a3a20"), 1.5 * esc)
	if quien != "":
		_persona(quien, c + Vector2(-2 * esc, 2 * esc), esc * 0.9, "quieto", 1)
	else:
		_figura(c + Vector2(-2 * esc, 2 * esc), esc * 0.8, col, Color("#3a2a20"))

# ---------------------------------------------------------
# La voz del villano
# ---------------------------------------------------------
func _voz(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#05030c"), Color("#160c26"))
	var suelo := hh * 0.7
	# el cuarto: pared, ventana con la noche y una cama
	draw_rect(Rect2(0, 0, w, suelo), Color("#1a1428"))
	var vx := w * 0.62
	draw_rect(Rect2(vx, 40, 110, 90), Color("#0a0818"))
	_estrellas_en(Rect2(vx, 40, 110, 90))
	draw_rect(Rect2(vx - 4, 36, 118, 4), Color("#3a3050"))
	draw_rect(Rect2(vx + 53, 40, 4, 90), Color("#3a3050"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a2030"))
	draw_rect(Rect2(w * 0.08, suelo - 22, 120, 22), Color("#4a3a5a"))
	draw_rect(Rect2(w * 0.08, suelo - 28, 30, 8), Color("#e8e0d0"))
	# la luz morada que entra
	var u: float = clamp(t / 3.0, 0.0, 1.0) if fase == 0 else 1.0
	var centro := Vector2(w * 0.42, suelo - 90)
	if fase == 0:
		var p := Vector2(vx + 55, 80).lerp(centro, u)
		draw_circle(p, 10, Color(MORADO, 0.8))
		draw_circle(p, 22, Color(MORADO, 0.2))
		for k in 8:
			draw_circle(p.lerp(Vector2(vx + 110, 60), k / 8.0), 4 - k * 0.4, Color(MORADO, 0.4 - k * 0.04))
	elif fase < 3:
		# humo que se arremolina y forma los ojos
		for k in 14:
			var ang := TAU * k / 14.0 + total * 0.8
			var rr := 40.0 + 18.0 * sin(total * 1.3 + k)
			draw_circle(centro + Vector2(cos(ang), sin(ang) * 0.6) * rr, 18, Color("#3a1060", 0.35))
		draw_circle(centro, 50, Color("#1a0830", 0.6))
		var bri := 0.6 + 0.4 * sin(total * 4.0)
		for ox in [-16.0, 16.0]:
			draw_circle(centro + Vector2(ox, 0), 9, Color("#ff3050", 0.3 * bri))
			draw_circle(centro + Vector2(ox, 0), 4, Color("#ff6070", bri))
		if fase == 2:
			for r2 in 3:
				var fz := fmod(total * 0.9 + r2 / 3.0, 1.0)
				draw_arc(centro, 30 + fz * 90, 0, TAU, 40, Color(MORADO, 0.4 * (1.0 - fz)), 2)
	else:
		var fz: float = clamp(t / 1.0, 0.0, 1.0)
		draw_circle(centro, 50 * (1.0 - fz), Color("#3a1060", 0.5 * (1.0 - fz)))
		if Juego.heroe.get("vara", -1) >= 0:
			var vc := Color(Mundo.VARAS[Juego.heroe["vara"]][6])
			draw_circle(Vector2(w * 0.3, suelo - 40), 24 + 4 * sin(total * 5), Color(vc, 0.25))
	# tú, de pie junto a la cama
	_persona("heroe", Vector2(w * 0.3, suelo + 4), 2.6, "quieto", 1)

func _estrellas_en(r: Rect2) -> void:
	for k in 14:
		var rr := RandomNumberGenerator.new()
		rr.seed = k * 31
		draw_rect(Rect2(r.position.x + rr.randf() * r.size.x, r.position.y + rr.randf() * r.size.y, 2, 2), Color(1, 1, 1, 0.6))

# ---------------------------------------------------------
# La despedida
# ---------------------------------------------------------
func _casa(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#f0a070"), Color("#ffe0b0"))
	var suelo := hh * 0.7
	draw_circle(Vector2(w * 0.85, hh * 0.25), 26, Color("#fff4d0"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#5a7a3a"))
	var clase: String = str(Juego.heroe.get("clase", "Pueblerino"))
	var cx := w * 0.38
	# la casa, según tu clase
	if clase == "Noble":
		draw_rect(Rect2(cx - 110, suelo - 120, 220, 120), Color("#d8ccb0"))
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 120, suelo - 120), Vector2(cx, suelo - 170), Vector2(cx + 120, suelo - 120)]), Color("#7a3a3a"))
		for k in 4:
			draw_rect(Rect2(cx - 90 + k * 50, suelo - 100, 18, 26), Color("#5a7aa0"))
		draw_rect(Rect2(cx - 14, suelo - 50, 28, 50), Color("#5a3a22"))
	elif clase == "Clase normal":
		draw_rect(Rect2(cx - 70, suelo - 110, 140, 110), Color("#b09a80"))
		draw_rect(Rect2(cx - 76, suelo - 116, 152, 8), Color("#6a5a4a"))
		for k in 3:
			draw_rect(Rect2(cx - 54 + k * 42, suelo - 96, 18, 22), Color("#ffd890"))
		draw_rect(Rect2(cx - 12, suelo - 44, 24, 44), Color("#4a3020"))
	else:
		draw_rect(Rect2(cx - 60, suelo - 70, 120, 70), Color("#a08060"))
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 72, suelo - 70), Vector2(cx, suelo - 115), Vector2(cx + 72, suelo - 70)]), Color("#c8a050"))
		draw_rect(Rect2(cx - 40, suelo - 54, 20, 18), Color("#ffd890"))
		draw_rect(Rect2(cx + 6, suelo - 44, 22, 44), Color("#5a3a22"))
	var padre_c := Color("#4a6a8a")
	var madre_c := Color("#8a4a6a")
	match fase:
		0:
			var u: float = clamp(t / 4.0, 0.0, 1.0)
			_escoba(Vector2(lerp(w + 40.0, cx + 160, u), lerp(suelo - 120, suelo - 30, u)), 2.0, "heroe", ropa)
		1:
			_figura(Vector2(cx + 70, suelo + 4), 2.6, padre_c, Color("#3a2a20"), 1, 1.1)
			_figura(Vector2(cx + 110, suelo + 4), 2.5, madre_c, Color("#6a3a2a"), 1)
			_persona("heroe", Vector2(cx + 170, suelo + 4), 2.6, "quieto", -1)
		2:
			var u2: float = clamp(t / 4.5, 0.0, 1.0)
			_figura(Vector2(cx + 70, suelo + 4), 2.6, padre_c, Color("#3a2a20"), 1, 1.1)
			_figura(Vector2(cx + 110, suelo + 4), 2.5, madre_c, Color("#6a3a2a"), 1)
			# la mano que dice adiós
			draw_rect(Rect2(cx + 118, suelo - 82 + sin(total * 8) * 4, 6, 10), Color("#e0b090"))
			_persona("heroe", Vector2(lerp(cx + 170.0, w + 30.0, u2), suelo + 4), 2.6, "camina" if u2 < 1 else "quieto", -1 if t > 2.0 and t < 3.0 else 1)

# ---------------------------------------------------------
# El juramento de los ocho
# ---------------------------------------------------------
func _juramento(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#3a2a5a"), Color("#f0b080"))
	var suelo := hh * 0.66
	for k in 3:
		var x := w * (0.25 + k * 0.25)
		draw_rect(Rect2(x - 20, 40, 40, 70), Color("#ffd0a0"))
		draw_circle(Vector2(x, 40), 20, Color("#ffd0a0"))
		draw_rect(Rect2(x - 1, 22, 2, 88), Color("#5a4060"))
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a3048"))
	var cx := w / 2
	var luz: float = 0.0 if fase == 0 else (0.5 if fase == 1 else 1.0)
	if fase == 2:
		luz = 0.7 + 0.3 * sin(total * 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 30, 0), Vector2(cx + 30, 0), Vector2(cx + 150, suelo + 30), Vector2(cx - 150, suelo + 30)]), Color(ORO_LUZ, 0.15))
	draw_arc(Vector2(cx, suelo + 22), 140, 0, TAU, 60, Color(ORO_LUZ, 0.3 + 0.6 * luz), 2 + 2 * luz)
	draw_arc(Vector2(cx, suelo + 22), 118, 0, TAU, 60, Color(ORO_LUZ, 0.15 + 0.4 * luz), 1 + luz)
	# los ocho en círculo: cuatro Visionarios (túnicas) y cuatro alumnos
	var gente := ["mentor", "defensor", "", "", "heroe", "rival", "", "amigo2"]
	if Historia.confianza("amigo") >= 2:
		gente[6] = "amigo"
	for k in 8:
		var ang := PI * (0.12 + 0.76 * k / 7.0)
		var x: float = cx - cos(ang) * 200
		var y: float = suelo + 10 + sin(ang) * 18
		var esc: float = 2.0 + 0.3 * sin(ang)
		var q: String = gente[k]
		if q == "":
			if k < 4:
				# un Visionario sin nombre: túnica blanca con borde de oro
				_figura(Vector2(x, y), esc, Color("#d8d0e0").darkened(0.08 * k), Color("#9a9aa8"), 1 if x < cx else -1, 1.15)
			else:
				_figura(Vector2(x, y), esc, Color("#8a3a3a").lightened(0.06 * k), Color("#2a1a1a"), 1 if x < cx else -1)
		else:
			_persona(q, Vector2(x, y), esc, "magia" if fase >= 1 else "quieto", 1 if x < cx else -1)
		if fase >= 1:
			# la mano en alto deja un hilo de luz hacia el centro
			draw_line(Vector2(x, y - 40 * esc * 0.5), Vector2(cx, suelo - 60), Color(ORO_LUZ, 0.25 * luz), 1.5)
	if fase >= 1:
		draw_circle(Vector2(cx, suelo - 60), 10 + 6 * luz + 2 * sin(total * 6), Color(ORO_LUZ, 0.5 * luz))
	if fase == 2:
		# cinco figuras de luz: los primeros reyes
		for k in 5:
			var ang := TAU * k / 5.0 - PI / 2 + total * 0.2
			var p := Vector2(cx, suelo - 110) + Vector2(cos(ang), sin(ang) * 0.45) * 120
			_figura(p, 1.6, Color(ORO_LUZ.darkened(0.05 * k), 0.25), Color(1, 1, 1, 0.2), 1, 1.1)

# ---------------------------------------------------------
# El vuelo y el castillo
# ---------------------------------------------------------
func _vuelo(w: float, hh: float, fase: int) -> void:
	if fase == 0:
		_cielo(w, hh, Color("#f08060"), Color("#ffe0a0"))
		# la torre de la academia
		draw_rect(Rect2(w * 0.1, hh * 0.3, 60, hh), Color("#6a5a7a"))
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.1 - 8, hh * 0.3), Vector2(w * 0.1 + 30, hh * 0.12), Vector2(w * 0.1 + 68, hh * 0.3)]), Color("#4a3a5a"))
		var u: float = clamp(t / 5.0, 0.0, 1.0)
		var quienes := ["mentor", "heroe", "rival", "defensor", "", "", "amigo2", ""]
		for k in 8:
			var ru: float = clamp(u * 1.4 - k * 0.06, 0.0, 1.0)
			var p := Vector2(w * 0.1 + 30, hh * 0.28).lerp(Vector2(w * 0.4 + k * 70, hh * 0.15 + (k % 3) * 40), ru)
			_escoba(p, 1.3 if quienes[k] != "heroe" else 1.6, quienes[k], [MORADO, ropa, Color("#c03040"), ORO_LUZ, Color("#70a0ff"), Color("#60c080"), Color("#e0a020"), Color("#ffffff")][k])
	else:
		_cielo(w, hh, Color("#2a4a9a"), Color("#c0d8ff"))
		# un mar de nubes que pasa rápido
		for k in 10:
			var x := fposmod(k * 110 - total * 260.0, w + 200) - 100
			_nube(Vector2(x, hh * 0.72 + (k % 3) * 14), 90 + (k % 4) * 20, Color(1, 1, 1, 0.9))
		for k in 12:
			var y := 30.0 + k * 22
			var x := fposmod(k * 77 - total * 600.0, w + 100) - 50
			draw_line(Vector2(x, y), Vector2(x + 40, y), Color(1, 1, 1, 0.5), 2)
		# el rastro de luz de las varas, hacia arriba a la derecha
		draw_line(Vector2(0, hh * 0.6), Vector2(w, hh * 0.1), Color(MORADO, 0.35), 6)
		draw_line(Vector2(0, hh * 0.6), Vector2(w, hh * 0.1), Color(1, 1, 1, 0.4), 2)
		_escoba(Vector2(w * 0.32, hh * 0.42), 2.6, "heroe", ropa)
		_escoba(Vector2(w * 0.12, hh * 0.3), 1.6, "rival", Color("#c03040"))
		_escoba(Vector2(w * 0.56, hh * 0.22), 1.4, "mentor", MORADO)

func _castillo(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#0e0824"), Color("#6a3a8a"))
	_estrellas(w, hh * 0.5, 40, 5)
	var u: float = clamp(t / 6.0, 0.0, 1.0)
	var esc: float = 0.8 + 0.4 * u   # la cámara se acerca despacio
	var c := Vector2(w / 2, hh * 0.42 + sin(total * 0.8) * 4)
	# nubes de abajo
	for k in 8:
		_nube(Vector2(k * 100 - fposmod(total * 10, 100), hh * 0.8 + (k % 2) * 10), 120, Color("#8a6aa8"))
	# la roca flotante, al revés como una montaña
	var roca := PackedVector2Array([c + Vector2(-150, 20) * esc, c + Vector2(150, 20) * esc, c + Vector2(60, 90) * esc, c + Vector2(10, 150) * esc, c + Vector2(-40, 100) * esc])
	draw_colored_polygon(roca, Color("#2a1e34"))
	draw_line(c + Vector2(-150, 20) * esc, c + Vector2(150, 20) * esc, Color("#4a3a5a"), 3)
	# torres
	for tw in [[-110, 70, 30], [-50, 120, 36], [10, 170, 44], [70, 110, 34], [120, 80, 26]]:
		var x: float = c.x + tw[0] * esc
		var alto: float = tw[1] * esc
		var ancho: float = tw[2] * esc
		draw_rect(Rect2(x - ancho / 2, c.y + 20 * esc - alto, ancho, alto), Color("#1a1224"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho / 2 - 4, c.y + 20 * esc - alto), Vector2(x, c.y + 20 * esc - alto - 30 * esc), Vector2(x + ancho / 2 + 4, c.y + 20 * esc - alto)]), Color("#120a1a"))
		var bri := 0.6 + 0.4 * sin(total * 3 + x)
		draw_rect(Rect2(x - 3, c.y + 20 * esc - alto + 14 * esc, 6, 9 * esc), Color(MORADO, bri))
	# cadenas que cuelgan hacia la nada
	for k in 4:
		var x := c.x + (-100 + k * 66) * esc
		for j in 10:
			draw_rect(Rect2(x - 2 + (j % 2), c.y + 30 * esc + j * 9 * esc, 4, 6 * esc), Color("#4a4058"))
	# el brillo de las varas en la torre más alta
	draw_circle(Vector2(c.x + 10 * esc, c.y + 20 * esc - 200 * esc), 12 + 4 * sin(total * 4), Color(MORADO, 0.5))
	# los ocho, pequeños, delante
	for k in 8:
		_escoba(Vector2(w * 0.08 + k * 30, hh * 0.62 + (k % 2) * 10), 0.8, "", [MORADO, ropa, Color("#c03040"), ORO_LUZ, Color("#70a0ff"), Color("#60c080"), Color("#e0a020"), Color("#ffffff")][k])

func _terraza(w: float, hh: float, separan: bool) -> void:
	_cielo(w, hh, Color("#0e0824"), Color("#5a2a7a"))
	_estrellas(w, hh * 0.4, 30, 9)
	var suelo := hh * 0.7
	# muralla con tres puertas
	draw_rect(Rect2(0, 40, w, suelo - 40), Color("#2c2438"))
	for k in 3:
		var px := w * (0.2 + k * 0.3)
		draw_rect(Rect2(px - 26, suelo - 90, 52, 90), Color("#0a0610"))
		draw_circle(Vector2(px, suelo - 90), 26, Color("#0a0610"))
		draw_arc(Vector2(px, suelo - 90), 28, PI, TAU, 16, Color(MORADO, 0.6), 2)
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a3048"))
	var u: float = clamp(t / (2.0 if not separan else 3.0), 0.0, 1.0)
	if not separan:
		# aterrizan desde arriba
		var quienes := ["mentor", "defensor", "heroe", "rival", "amigo2"]
		for k in quienes.size():
			var y: float = lerp(-40.0, suelo + 4, clamp(u * 1.3 - k * 0.08, 0.0, 1.0))
			_persona(quienes[k], Vector2(w * (0.18 + k * 0.15), y), 2.2, "quieto", 1)
		for k in 3:
			var y2: float = lerp(-40.0, suelo + 4, clamp(u * 1.3 - 0.4 - k * 0.08, 0.0, 1.0))
			_figura(Vector2(w * (0.12 + k * 0.32) + 40, y2), 2.0, [Color("#d8d0e0"), Color("#8a3a3a"), Color("#d8d0e0")][k], Color("#4a3a3a"))
	else:
		# los demás se van por las puertas de los lados; tú te quedas frente a la del centro
		var izq := ["mentor", "rival"]
		var der := ["defensor", "amigo2"]
		for k in 2:
			_persona(izq[k], Vector2(lerp(w * 0.35 - k * 30, w * 0.2, u), suelo + 4), 2.2, "camina" if u < 1 else "quieto", -1, {}, 1.0 - max(0.0, u - 0.8) * 4.0)
			_persona(der[k], Vector2(lerp(w * 0.62 + k * 30, w * 0.8, u), suelo + 4), 2.2, "camina" if u < 1 else "quieto", 1, {}, 1.0 - max(0.0, u - 0.8) * 4.0)
		# los otros tres se van también, por los lados
		for k in 3:
			var xa: float = w * (0.12 + k * 0.32) + 40
			var xb: float = w * (0.05 if k < 2 else 0.95)
			var al: float = 1.0 - max(0.0, u - 0.6) * 2.5
			if al > 0.0:
				_figura(Vector2(lerp(xa, xb, u), suelo + 4), 2.0, Color([Color("#d8d0e0"), Color("#8a3a3a"), Color("#d8d0e0")][k], al), Color(Color("#4a3a3a"), al), 1 if xb > xa else -1)
		_persona("heroe", Vector2(w * 0.5, suelo + 8), 2.6, "quieto", 1)
		# la puerta del centro se abre con luz morada
		draw_circle(Vector2(w * 0.5, suelo - 70), 30 + 6 * sin(total * 3), Color(MORADO, 0.15 * u))

# ---------------------------------------------------------
# La primera mano cambia de forma
# ---------------------------------------------------------
func _garran(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#0a0620"), Color("#3a1a5a"))
	var suelo := hh * 0.72
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#3a3048"))
	var c := Vector2(w * 0.55, suelo + 4)
	var tex: Texture2D
	var esc := 3.6
	match fase:
		0:
			tex = Arte.mano1("carga", 0, false)
			# late: un brillo que va y viene en el puño
			var bri := 0.5 + 0.5 * sin(total * 6.0)
			draw_circle(c + Vector2(30, -110), 30 + 10 * bri, Color(MORADO, 0.25))
		1:
			tex = Arte.mano1("quieto", int(total * 4), t > 3.5)
			# cristales que trepan
			var u: float = clamp(t / 6.0, 0.0, 1.0)
			for k in 12:
				var ang := -PI * 0.5 + (k - 6) * 0.25
				var p := c + Vector2(20, -100) + Vector2(cos(ang), sin(ang)) * 60 * u
				draw_colored_polygon(PackedVector2Array([p, p + Vector2(-5, 12), p + Vector2(5, 12)]), Color(MORADO, 0.8))
			if fmod(total, 0.7) < 0.1:
				draw_rect(Rect2(0, 0, w, hh), Color(MORADO, 0.2))
		_:
			tex = Arte.mano1("quieto", int(total * 4), true)
			esc = 3.6 + clamp(t / 2.0, 0.0, 1.0) * 0.8
			for r2 in 3:
				var fz := fmod(total * 0.8 + r2 / 3.0, 1.0)
				draw_arc(c + Vector2(0, -100), 40 + fz * 160, 0, TAU, 40, Color(MORADO, 0.4 * (1.0 - fz)), 3)
	var tw := tex.get_width() * esc
	var th := tex.get_height() * esc
	var y_ex := 30.0 if fase == 0 else 0.0
	draw_texture_rect(tex, Rect2(c.x - tw / 2, c.y - th + y_ex, -tw, th), false)
	# tú, a un lado
	_persona("heroe", Vector2(w * 0.16, suelo + 4), 2.6, "quieto", 1)

## Sorel, la segunda mano, en la sala de los velos
const VIOLETA := Color("#b070ff")
const ROSA := Color("#ff60c0")
func _sorel(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#0c0618"), Color("#2a0c3a"))
	var suelo := hh * 0.72
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a2038"))
	# velos colgando del techo, que se mueven
	for k in 9:
		var x := w * (0.05 + k * 0.115)
		var ondea := sin(total * 1.5 + k) * 8.0
		var alto_v: float = 0.0
		if fase == 0:
			alto_v = hh * 0.55
		elif fase == 1:
			alto_v = hh * 0.55 * (1.0 - clamp(t / 4.0, 0.0, 1.0))
		if alto_v > 2:
			draw_colored_polygon(PackedVector2Array([Vector2(x - 14, 14), Vector2(x + 14, 14), Vector2(x + 10 + ondea, 14 + alto_v), Vector2(x - 10 + ondea, 14 + alto_v)]), Color(VIOLETA, 0.14))
	var c := Vector2(w * 0.58, suelo + 4)
	var flota := 0.0
	var ex := {"mascara": Color("#d8d0e8"), "capa": Color("#3a1a5a")}
	var ropa_s := Color("#1c1430")
	var ador := VIOLETA
	match fase:
		0:
			# la grieta en la máscara: una línea de luz que late
			var bri := 0.5 + 0.5 * sin(total * 7.0)
			draw_circle(c + Vector2(0, -150), 26 + 10 * bri, Color(VIOLETA, 0.22))
		1:
			# los hilos vuelan desde los velos hacia ella
			var u: float = clamp(t / 6.0, 0.0, 1.0)
			for k in 18:
				var desde := Vector2(w * (0.05 + (k % 9) * 0.115), 14 + (k / 9) * hh * 0.3)
				var hasta := c + Vector2(sin(k * 1.7) * 30, -90 + cos(k) * 40)
				var p := desde.lerp(hasta, clamp(u * 1.4 - (k % 5) * 0.08, 0.0, 1.0))
				draw_line(desde, p, Color(VIOLETA if k % 2 == 0 else ROSA, 0.55), 1.5)
			if fmod(total, 0.8) < 0.1:
				draw_rect(Rect2(0, 0, w, hh), Color(ROSA, 0.15))
			flota = u * 10.0
		_:
			ex = {"capa": Color("#5a0a4a"), "enfadado": true}
			ropa_s = Color("#2a0c2a")
			ador = ROSA
			flota = 16.0 + sin(total * 2.0) * 4.0
			# el manto de hilos alrededor
			for k in 14:
				var ang := total * 0.9 + k * TAU / 14.0
				var p1 := c + Vector2(0, -110 - flota) + Vector2(cos(ang), sin(ang) * 0.6) * 70
				var p2 := c + Vector2(0, -110 - flota) + Vector2(cos(ang + 0.6), sin(ang + 0.6) * 0.6) * 110
				draw_line(p1, p2, Color(ROSA if k % 2 else VIOLETA, 0.6), 1.5)
			for r2 in 3:
				var fz := fmod(total * 0.8 + r2 / 3.0, 1.0)
				draw_arc(c + Vector2(0, -110 - flota), 40 + fz * 160, 0, TAU, 40, Color(ROSA, 0.35 * (1.0 - fz)), 3)
	var tex: Texture2D = Arte.sorel("magia" if fase == 1 else "quieto", int(total * 3), fase == 2)
	var esc: float = 3.0 if fase < 2 else 3.0 + clamp(t / 2.0, 0.0, 1.0) * 0.5
	var tw: float = tex.get_width() * esc
	var th: float = tex.get_height() * esc
	draw_texture_rect(tex, Rect2(c.x - tw / 2, c.y - th - flota, -tw, th), false)
	# la grieta de la máscara
	if fase == 0:
		var cara := Vector2(c.x, c.y - th * 0.78)
		draw_line(cara + Vector2(-6, -10), cara + Vector2(4, 12), Color(VIOLETA, 0.6 + 0.4 * sin(total * 9.0)), 2)
	_persona("heroe", Vector2(w * 0.16, suelo + 4), 2.6, "quieto", 1)


# ---------------------------------------------------------
# v0.7.9 · La cima del castillo
# ---------------------------------------------------------
const ROJO_H := Color("#ff3058")
## La cima: el villano en el centro del anillo de varas. fase 0 = de rodillas; 1 = saca su
## Magic Cane maldita; 2 = el anillo con un hueco (tu vara ya no está)
func _cima(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#08040e"), Color("#2a0a1a"))
	_estrellas(w, hh * 0.6, 40, 7)
	var suelo := hh * 0.72
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a2030"))
	draw_rect(Rect2(0, suelo, w, 3), Color("#4a3a58"))
	var c := Vector2(w * 0.5, suelo)
	# el anillo de las quince varas, atadas con cadenas rojas
	var falta: int = int(Juego.heroe.get("vara", -1)) if fase == 2 else -1
	# 0.9.3 · él flota en el centro del anillo: las varas de detrás, él, y luego las de delante
	var flota: float = 0.0 if fase == 0 else 18.0 + sin(total * 2.0) * 4.0
	var centro_anillo := c + Vector2(0, -96 - flota)
	_varas_anillo(centro_anillo, 140.0, 34.0, falta, fase == 1, 1)
	draw_circle(centro_anillo + Vector2(0, 10), 70, Color(ROJO_H if fase == 1 else MORADO, 0.12))
	var pose := "dolor" if fase == 0 else "magia"
	var ex := {"capa": Color("#1a0c24"), "enfadado": true, "forma_final": 1 if fase == 0 else 2}
	if fase >= 1:
		ex["varita"] = ROJO_H
		ex["estilo_vara"] = "maldita1"
	_persona("traidor", c + Vector2(0, 4 - flota), 3.0 if fase == 0 else 3.2, pose, -1, ex)
	_varas_anillo(centro_anillo, 140.0, 34.0, falta, fase == 1, 2)
	if fase == 1:
		# la Magic Cane maldita: un relámpago rojo hacia arriba y espinas de luz
		var punta := c + Vector2(-28, -120 - flota)
		for k in 6:
			var ang := -PI / 2 + (k - 2.5) * 0.3
			draw_line(punta, punta + Vector2.from_angle(ang) * (30 + 20 * sin(total * 8 + k)), Color(ROJO_H, 0.7), 2)
		draw_circle(punta, 10 + 4 * sin(total * 10), Color(ROJO_H, 0.5))
		if fmod(total, 0.6) < 0.08:
			draw_rect(Rect2(0, 0, w, hh), Color(ROJO_H, 0.18))
	if fase == 0:
		# la risa: pequeñas sacudidas
		for k in 3:
			var fz := fmod(total * 1.4 + k / 3.0, 1.0)
			draw_arc(c + Vector2(0, -60), 20 + fz * 60, 0, TAU, 30, Color(MORADO, 0.3 * (1.0 - fz)), 2)
	if fase == 2:
		var bri := 0.5 + 0.5 * sin(total * 5.0)
		draw_rect(Rect2(0, 0, w, hh), Color(ROJO_H, 0.06 * bri))
	_persona("heroe", Vector2(w * 0.14, suelo + 4), 2.6, "quieto", 1)

## Las quince Magic Canes en un anillo (con su color); "falta" deja un hueco; "rojas" las tiñe
func _varas_anillo(c: Vector2, rx: float, ry: float, falta: int, rojas: bool, mitad := 0) -> void:
	for i in 15:
		var ang: float = TAU * i / 15.0 + total * 0.25
		# 0.9.3 · mitad 1: solo las de detrás; mitad 2: solo las de delante (para que él quede en medio)
		if (mitad == 1 and sin(ang) > 0) or (mitad == 2 and sin(ang) <= 0):
			continue
		var p := c + Vector2(cos(ang) * rx, sin(ang) * ry)
		if i == falta:
			draw_circle(p, 4, Color(1, 1, 1, 0.15))
			continue
		var col := Color(Mundo.VARAS[i][6]) if i < Mundo.VARAS.size() else Color.WHITE
		if rojas:
			col = col.lerp(ROJO_H, 0.7)
		draw_line(p + Vector2(0, 14), p + Vector2(0, -12), Color("#5a3a2a"), 3)
		draw_circle(p + Vector2(0, -13), 5, col)
		draw_circle(p + Vector2(0, -13), 10, Color(col, 0.25))
		# la cadena roja hacia el centro
		draw_line(p, c + Vector2(0, 40), Color(ROJO_H, 0.35), 1)

## Primer plano: la cara del villano y la línea prohibida que se le abre
func _cara_linea(w: float, hh: float) -> void:
	_cielo(w, hh, Color("#0a0410"), Color("#2a0818"))
	var tr: Dictionary = Juego.heroe.get("traidor", {})
	var _tr := tr
	# v0.7.10 · primer plano de su propio dibujo: la cara gris agrietada y la corona rota
	var tex := Arte.villano_final("quieto", 0, false)
	var region := Rect2(13, 0, 26, 22)
	var esc: float = 8.0 + clamp(t / 8.0, 0.0, 1.0) * 1.2
	var tw: float = region.size.x * esc
	var th: float = region.size.y * esc
	var pos := Vector2(w / 2 - tw / 2, hh * 0.46 - th / 2)
	draw_texture_rect_region(tex, Rect2(pos, Vector2(tw, th)), region)
	# la línea: baja por la mejilla en zigzag, a medida que avanza la escena
	var u: float = clamp((t - 1.0) / 4.0, 0.0, 1.0)
	var p0 := pos + Vector2(tw * 0.6, th * 0.48)
	var pts := PackedVector2Array([p0])
	var p := p0
	# 0.9.3 · seis tramos que terminan en la barbilla (antes seguía bajando por el cuerpo)
	for k in int(6 * u):
		p += Vector2((tw * 0.035) * (1 if k % 2 == 0 else -1), th * 0.055)
		pts.append(p)
	if pts.size() > 1:
		draw_polyline(pts, Color(MORADO, 0.5), 6)
		draw_polyline(pts, Color("#e0b0ff"), 2)
	if u > 0.0 and u < 1.0 and fmod(total, 0.3) < 0.1:
		draw_rect(Rect2(0, 0, w, hh), Color(MORADO, 0.15))

## Tu Magic Cane tira de sus cadenas (fase 0) y se libera y vuela hacia ti (fase 1)
func _anillo_varas(w: float, hh: float, fase: int) -> void:
	_cielo(w, hh, Color("#08040e"), Color("#2a0a1a"))
	_estrellas(w, hh * 0.6, 40, 11)
	var suelo := hh * 0.72
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a2030"))
	var vi: int = max(0, int(Juego.heroe.get("vara", 0)))
	var col := Color(Mundo.VARAS[vi][6])
	var c := Vector2(w * 0.6, hh * 0.34)
	_varas_anillo(c, 140.0, 40.0, vi, true)
	var ang: float = TAU * vi / 15.0 + total * 0.25
	var pv := c + Vector2(cos(ang) * 140.0, sin(ang) * 40.0)
	var mano := Vector2(w * 0.17, suelo - 70)
	if fase == 0:
		# tiembla y tira de la cadena
		pv += Vector2(sin(total * 40.0) * 3, 0)
		draw_line(pv, c + Vector2(0, 40), ROJO_H, 2 + 2 * abs(sin(total * 6.0)))
	else:
		var u: float = ease(clamp(t / 2.5, 0.0, 1.0), 0.5)
		if t < 0.4:
			# las cadenas estallan
			for k in 10:
				var a2 := TAU * k / 10.0
				draw_line(pv, pv + Vector2.from_angle(a2) * 60 * (t / 0.4), Color(ROJO_H, 1.0 - t / 0.4), 2)
			draw_rect(Rect2(0, 0, w, hh), Color(1, 1, 1, 0.6 * (1.0 - t / 0.4)))
		var antes := pv
		pv = pv.lerp(mano, u)
		# estela de su color
		for k in 12:
			draw_circle(antes.lerp(pv, k / 12.0), 2 + k * 0.4, Color(col, 0.15 + k * 0.04))
		if u >= 1.0:
			for r2 in 3:
				var fz := fmod(total * 1.2 + r2 / 3.0, 1.0)
				draw_arc(mano, 10 + fz * 80, 0, TAU, 30, Color(col, 0.6 * (1.0 - fz)), 2)
	draw_line(pv + Vector2(0, 14), pv + Vector2(0, -12), Color("#5a3a2a"), 3)
	draw_circle(pv + Vector2(0, -13), 6, col)
	draw_circle(pv + Vector2(0, -13), 14, Color(col, 0.3))
	_persona("heroe", Vector2(w * 0.14, suelo + 4), 2.6, "magia" if fase == 1 and t > 2.5 else "quieto", 1)


# ---------------------------------------------------------
# v0.7.12 · Cómo nacieron las ocho varas malditas
# ---------------------------------------------------------
const COLORES_MALDITAS := [Color("#9a60ff"), Color("#e0b040"), Color("#ff3058"), Color("#40d0c0"), Color("#606080"), Color("#e8e8f0"), Color("#40c060"), Color("#6080ff")]

## Una vara maldita: negra, torcida, con un brillo de su color en la punta
## 0.9.0 · el santuario: un templo abierto de piedra, con las ocho varas de pie, cada una con sus cadenas
func _santuario(cs: Vector2, brillo_de: Callable, cadenas: float, col_cadena: Color) -> void:
	var piedra := Color("#4a4652")
	# escalones y suelo del templo
	draw_rect(Rect2(cs.x - 112, cs.y - 2, 224, 6), piedra.darkened(0.2))
	draw_rect(Rect2(cs.x - 104, cs.y - 8, 208, 7), piedra)
	# columnas y techo de dos aguas
	for k in 4:
		var px: float = cs.x - 100 + k * 66
		draw_rect(Rect2(px, cs.y - 92, 8, 84), piedra.lightened(0.08))
		draw_rect(Rect2(px - 2, cs.y - 94, 12, 4), piedra.lightened(0.15))
	draw_rect(Rect2(cs.x - 110, cs.y - 100, 220, 8), piedra.lightened(0.1))
	draw_colored_polygon(PackedVector2Array([Vector2(cs.x - 116, cs.y - 100), Vector2(cs.x, cs.y - 128), Vector2(cs.x + 116, cs.y - 100)]), piedra.darkened(0.1))
	# las ocho varas, separadas, cada una en su pedestal y con su cruz de cadenas
	for i in 8:
		var b := cs + Vector2(-77 + i * 22, -8)
		draw_rect(Rect2(b.x - 6, b.y - 5, 12, 5), piedra.darkened(0.3))
		_vara_maldita(b + Vector2(0, -5), 40, COLORES_MALDITAS[i], brillo_de.call(i))
		if cadenas > 0:
			var largo: float = 30.0 * cadenas
			for d in [-1, 1]:
				var a0 := b + Vector2(-8 * d, -40)
				var a1 := a0 + (Vector2(16 * d, 30)).normalized() * largo
				draw_line(a0, a1, col_cadena, 1.5)
				for e in int(largo / 5):
					draw_circle(a0.lerp(a1, (e + 0.5) / (largo / 5)), 1.2, col_cadena.darkened(0.2))

func _vara_maldita(base: Vector2, alto: float, col: Color, brillo: float) -> void:
	var pts := PackedVector2Array()
	for k in 7:
		pts.append(base + Vector2(sin(k * 1.7 + base.x) * 2.0, -alto * k / 6.0))
	draw_polyline(pts, Color("#120a14"), 4.0)
	draw_polyline(pts, col.darkened(0.5), 1.0)
	var punta: Vector2 = pts[pts.size() - 1]
	draw_circle(punta, 9 + 3 * sin(total * 4 + base.x), Color(col, 0.22 * brillo))
	draw_circle(punta, 4, Color(col, brillo))

## fase 0: el campo después de la guerra; 1: las ocho suben de la tierra; 2: un soldado toma una;
## 3: los Visionarios las encadenan; 4: el santuario, de noche
func _malditas(w: float, hh: float, fase: int) -> void:
	var suelo := hh * 0.7
	if fase <= 2:
		_cielo(w, hh, Color("#1a0608"), Color("#4a1410"))
	else:
		_cielo(w, hh, Color("#06060e"), Color("#1a1430"))
		_estrellas(w, hh * 0.6, 40, 21)
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#2a1a18") if fase <= 2 else Color("#1e1c28"))
	draw_rect(Rect2(0, suelo, w, 3), Color("#4a2a20") if fase <= 2 else Color("#3a3448"))
	if fase <= 2:
		# restos de la guerra: lanzas clavadas y estandartes rotos
		for k in 9:
			var x: float = w * (0.06 + k * 0.11)
			var inc: float = sin(k * 2.3) * 0.3
			draw_line(Vector2(x, suelo + 6), Vector2(x + inc * 40, suelo - 50 - (k % 3) * 12), Color("#3a2a24"), 2)
			if k % 3 == 1:
				draw_rect(Rect2(x + inc * 40, suelo - 50 - (k % 3) * 12, 16, 10), Color(Mundo.ESCUELAS[["E", "W", "S"][k % 3]]["color"], 0.6))
		# niebla roja que sube del suelo (la rabia de la guerra)
		for k in 14:
			var fz := fmod(total * 0.25 + k / 14.0, 1.0)
			var x2: float = w * fmod(k * 0.37 + 0.1, 1.0)
			draw_circle(Vector2(x2, suelo - fz * 160), 14 + fz * 20, Color(ROJO_H, 0.12 * (1.0 - fz)))
	match fase:
		1:
			# las ocho varas salen de la tierra, una a una
			for i in 8:
				var u: float = clamp((t - 0.4 - i * 0.45) / 1.2, 0.0, 1.0)
				if u <= 0.0:
					continue
				var x: float = w * (0.18 + i * 0.09)
				var y: float = suelo + 10 - u * 70
				_vara_maldita(Vector2(x, y), 56, COLORES_MALDITAS[i], u)
				for k in 3:
					draw_circle(Vector2(x + sin(total * 6 + k * 2 + i) * 6, suelo - 2), 2, Color(ROJO_H, 0.5 * u))
		2:
			# un soldado con una vara maldita: se hace fuerte y la sombra se lo come
			var c := Vector2(w * 0.5, suelo + 4)
			var u2: float = clamp(t / 6.0, 0.0, 1.0)
			_figura(c, 3.0, Color("#5a4a3a"), Color("#3a2a1a"))
			_vara_maldita(c + Vector2(26, -60), 50, COLORES_MALDITAS[2], 1.0)
			for k in 10:
				var ang := TAU * k / 10.0 + total * 1.5
				var rr := 40.0 + 10.0 * sin(total * 3 + k)
				draw_circle(c + Vector2(cos(ang) * rr, -70 + sin(ang) * rr * 0.8), 5 + 6 * u2, Color(0.05, 0.0, 0.08, 0.35 + 0.4 * u2))
			draw_rect(Rect2(c.x - 70, c.y - 160, 140, 160), Color(0.05, 0.0, 0.08, 0.45 * u2))
			draw_circle(c + Vector2(-5, -108), 2, Color(ROJO_H, u2))
			draw_circle(c + Vector2(6, -108), 2, Color(ROJO_H, u2))
		3:
			# los primeros Visionarios rodean las ocho varas y las encadenan dentro del santuario
			var cs := Vector2(w * 0.5, suelo - 4)
			var u3: float = clamp(t / 4.0, 0.0, 1.0)
			_santuario(cs, func(i): return 0.7, u3, Color("#c8c0b0"))
			for k in 4:
				var lado := -1 if k < 2 else 1
				var px: float = cs.x + lado * (130 + (k % 2) * 60)
				_figura(Vector2(px, suelo + 6), 2.6, Color("#ece6da"), Color("#c0a060"), -lado)
				draw_line(Vector2(px - lado * 10, suelo - 60), cs + Vector2(0, -40), Color(ORO_LUZ, 0.5 + 0.3 * sin(total * 6 + k)), 2)
		4:
			# el santuario de noche, con cadenas; una de las varas brilla y llama
			var cs2 := Vector2(w * 0.5, suelo - 4)
			draw_rect(Rect2(0, suelo - 130, w, 40), Color("#24202e"))  # el muro de la frontera, detrás
			var llama := int(total * 0.7) % 8
			var ul := 0.5 + 0.5 * sin(total * 3.0)
			draw_circle(cs2 + Vector2(-77 + llama * 22, -44), 16 * ul + 8, Color(COLORES_MALDITAS[llama], 0.14))
			_santuario(cs2, func(i): return 1.0 if i == llama else 0.25, 1.0, Color("#8a8478"))

## 0.9.3 · Golpe de efecto al transformarse: destello blanco, rayos que salen del centro,
## un anillo que se expande y el nombre de la forma nueva que cae en grande
func _estallido(w: float, hh: float, col: Color, titulo: String) -> void:
	var c := Vector2(w * 0.55, hh * 0.42)
	# rayos de velocidad girando
	for k in 28:
		var ang := TAU * k / 28.0 + total * 0.6
		var largo: float = w * (0.35 + 0.15 * sin(total * 9.0 + k))
		var a: float = 0.35 if k % 2 == 0 else 0.18
		draw_line(c + Vector2.from_angle(ang) * 60, c + Vector2.from_angle(ang) * largo, Color(col.lightened(0.3), a), 2 if k % 3 == 0 else 1)
	# onda de choque al empezar
	if t < 1.2:
		var u := t / 1.2
		draw_arc(c, 20 + u * w * 0.7, 0, TAU, 64, Color(Color.WHITE, 0.8 * (1.0 - u)), 6)
		draw_arc(c, 10 + u * w * 0.5, 0, TAU, 64, Color(col, 0.7 * (1.0 - u)), 10)
	# destello blanco del principio
	if t < 0.45:
		draw_rect(Rect2(-10, -10, w + 20, hh + 20), Color(1, 1, 1, 0.9 * (1.0 - t / 0.45)))
	# el nombre nuevo: entra grande y se asienta
	if t > 0.5 and t < 3.4:
		var f: Font = ThemeDB.fallback_font
		# entra grande, se asienta y se va antes de tapar al personaje mucho rato
		var u2: float = clamp((t - 0.5) / 0.35, 0.0, 1.0) * clamp((3.4 - t) / 0.5, 0.0, 1.0)
		var tam: int = int(lerp(64.0, 30.0, ease(u2, 0.4)))
		var ancho: float = f.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var pos := Vector2(w / 2 - ancho / 2, hh * 0.17 + tam * 0.5)
		for d in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(3, 3)]:
			draw_string(f, pos + d, titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(0, 0, 0, u2))
		draw_string(f, pos, titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(col.lightened(0.55), u2))
