extends "res://scripts/epilogo.gd"
## Cinemática del pasado del villano: cuando lo derrotas, cuenta por qué vino.
## Es un recuerdo antiguo, en tonos sepia: cuatro historias distintas según su motivo.
## Usa las mismas ayudas que la cinemática del final (epilogo.gd).

const SEPIA_CLARO := Color("#d8c098")
const SEPIA := Color("#a08060")
const SEPIA_OSCURO := Color("#4a3624")
const ACENTO := Color("#e04050")   # lo único con color fuerte en el recuerdo
const REYES := [Color("#e8b84a"), Color("#c8d8f0"), Color("#5fbf7a"), Color("#ff6a3a"), Color("#4ad0d0")]

var motivo := 0
var reino := 1   # el reino del villano, en el orden de REYES

func _ready() -> void:
	motivo = max(0, Mundo.MOTIVOS.find(Juego.heroe["villano"].get("motivo", "")))
	reino = max(0, Mundo.REINOS.find(Juego.heroe["villano"].get("reino", "")))
	super._ready()
	Sonido.musica("recuerdo")

func _planos() -> Array:
	var p: Array = Historia.PASADOS[motivo]
	var nombres: Array = [["altar", "llevan", "apaga"], ["invasion", "olvido", "abuela"],
		["alzan", "caen", "piedra"], ["reparto", "ninos", "estrellas"], ["prodigio", "tres", "codicia"]][motivo]
	var r := []
	for k in 3:
		r.append([nombres[k], 7.0, Historia.f(p[k])])
	r.append(["yo", 6.0, Historia.f(Historia.PASADOS_CIERRE[motivo])])
	return r

func _empezar_plano() -> void:
	super._empezar_plano()
	match planos[n][0]:
		"llevan", "invasion", "caen": sacudida = 0.3
		"yo": Sonido.tocar("poder", 0.5)
	Sonido.tocar("aire", 0.4)

func _draw() -> void:
	if n >= planos.size():
		return
	var w := size.x
	var hh := size.y
	var off := Vector2(randf_range(-3, 3), randf_range(-3, 3)) * (sacudida / 0.4) if sacudida > 0 else Vector2.ZERO
	draw_set_transform(off)
	draw_rect(Rect2(-10, -10, w + 20, hh + 20), SEPIA_OSCURO.darkened(0.6))
	match planos[n][0]:
		"altar": _altar(w, hh)
		"llevan": _llevan(w, hh)
		"apaga": _apaga(w, hh)
		"invasion": _invasion(w, hh)
		"olvido": _olvido(w, hh)
		"abuela": _abuela(w, hh)
		"alzan": _alzan(w, hh, false)
		"caen": _alzan(w, hh, true)
		"piedra": _piedra(w, hh)
		"reparto": _reparto(w, hh)
		"ninos": _ninos(w, hh)
		"estrellas": _estrellas_nino(w, hh)
		"prodigio": _prodigio(w, hh)
		"tres": _tres(w, hh)
		"codicia": _codicia(w, hh)
		"yo": _yo(w, hh)
	draw_set_transform(Vector2.ZERO)
	# marco de recuerdo: bordes oscuros y granos de polvo
	for k in 8:
		var a := 0.09 * (8 - k) / 8.0
		draw_rect(Rect2(0, 0, 14 + k * 9, hh), Color(0, 0, 0, a))
		draw_rect(Rect2(w - 14 - k * 9, 0, 14 + k * 9, hh), Color(0, 0, 0, a))
	for k in 14:
		var rr := RandomNumberGenerator.new()
		rr.seed = k * 17 + int(total * 8)
		draw_rect(Rect2(rr.randf() * w, rr.randf() * hh * 0.75, 2, 2), Color(1, 0.95, 0.8, 0.12))
	draw_rect(Rect2(0, 0, w, 6), Color.BLACK)
	draw_rect(Rect2(0, hh - 84, w, 84), Color(0, 0, 0, 0.55))
	var dur: float = dur_plano()
	var a2: float = max(1.0 - t / 0.5, (t - (dur - 0.4)) / 0.4)
	if a2 > 0:
		draw_rect(Rect2(0, 0, w, hh), Color(0, 0, 0, clamp(a2, 0.0, 1.0)))

# ---------------------------------------------------------
# Ayudas
# ---------------------------------------------------------
func _fondo(w: float, hh: float) -> float:
	_cielo(w, hh, SEPIA_OSCURO, SEPIA)
	var suelo := hh * 0.66
	draw_rect(Rect2(0, suelo, w, hh - suelo), SEPIA_OSCURO)
	draw_rect(Rect2(0, suelo, w, 2), SEPIA.darkened(0.3))
	return suelo

func _gente(x: float, suelo: float, alto0: float, c: Color, corona := false, a := 1.0) -> void:
	var alto := alto0 * 1.4
	var col := Color(c, a)
	var cab := alto * 0.22
	draw_rect(Rect2(x - alto * 0.16, suelo - alto * 0.78, alto * 0.32, alto * 0.5), col)
	draw_rect(Rect2(x - alto * 0.12, suelo - alto * 0.3, alto * 0.09, alto * 0.3), col)
	draw_rect(Rect2(x + alto * 0.03, suelo - alto * 0.3, alto * 0.09, alto * 0.3), col)
	draw_circle(Vector2(x, suelo - alto * 0.78 - cab * 0.5), cab * 0.5, col)
	if corona:
		draw_rect(Rect2(x - cab * 0.5, suelo - alto * 0.78 - cab - 4, cab, 4), Color("#ffd65a", a))

func _casa(x: float, suelo: float, quemada: bool) -> void:
	draw_rect(Rect2(x - 22, suelo - 30, 44, 30), SEPIA.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 28, suelo - 30), Vector2(x, suelo - 52), Vector2(x + 28, suelo - 30)]), SEPIA_OSCURO)
	draw_rect(Rect2(x - 5, suelo - 16, 10, 16), SEPIA_OSCURO.darkened(0.3))
	if quemada:
		for k in 4:
			var u := fmod(total * 1.6 + k * 0.25, 1.0)
			draw_circle(Vector2(x - 14 + k * 9, suelo - 40 - u * 30), 8 * (1.0 - u) + 2, Color(ACENTO.lerp(Color("#ffb040"), u), 0.8 * (1.0 - u)))

func _estandarte(x: float, suelo: float, col: Color, alto := 60.0) -> void:
	draw_line(Vector2(x, suelo - alto), Vector2(x, suelo), SEPIA_OSCURO, 2)
	var ondea := sin(total * 5 + x) * 2
	draw_colored_polygon(PackedVector2Array([Vector2(x, suelo - alto), Vector2(x + 18, suelo - alto + 2 + ondea),
		Vector2(x + 18, suelo - alto + 14 + ondea), Vector2(x, suelo - alto + 12)]), SEPIA_CLARO.lerp(col, 0.45))

func _gema(c: Vector2, r: float, brillo: float) -> void:
	draw_circle(c, r * 2.4, Color(ACENTO, 0.15 * brillo))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.8, 0), c + Vector2(0, r), c + Vector2(-r * 0.8, 0)]), Color(ACENTO, brillo))
	draw_circle(c + Vector2(-r * 0.2, -r * 0.3), r * 0.25, Color(1, 1, 1, 0.7 * brillo))

# ---------------------------------------------------------
# 1. La reliquia robada
# ---------------------------------------------------------
func _altar(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	for k in 4:
		var x := w * (0.2 + k * 0.2)
		draw_rect(Rect2(x - 10, suelo - 150, 20, 150), SEPIA.darkened(0.15))
		draw_rect(Rect2(x - 14, suelo - 156, 28, 8), SEPIA_CLARO.darkened(0.2))
	draw_rect(Rect2(w * 0.5 - 30, suelo - 40, 60, 40), SEPIA_CLARO.darkened(0.25))
	_gema(Vector2(w * 0.5, suelo - 62 + sin(total * 2) * 3), 12, 1.0)
	for k in 6:
		var x := w * 0.5 + (k - 2.5) * 46
		_gente(x, suelo + 22, 30, SEPIA_OSCURO.darkened(0.2))

func _llevan(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	var u: float = clamp(t / 5.0, 0.0, 1.0)
	for k in 5:
		_estandarte(w * (0.15 + k * 0.08), suelo, REYES[k])
	# soldados se llevan la reliquia hacia el borde
	var x: float = lerp(w * 0.35, w * 1.05, u)
	for k in 4:
		_gente(x - k * 22, suelo + 14, 34, SEPIA_OSCURO.darkened(0.3))
	_gema(Vector2(x - 30, suelo - 34), 9, 0.9)
	# la gente del reino mira desde atrás
	for k in 3:
		_gente(w * 0.1 + k * 18, suelo + 4, 24, SEPIA.darkened(0.1))

func _apaga(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	var u: float = clamp(t / 5.0, 0.0, 1.0)
	# los árboles se secan
	for k in 6:
		var x := w * (0.08 + k * 0.17)
		draw_rect(Rect2(x - 3, suelo - 50, 6, 50), SEPIA_OSCURO.darkened(0.2))
		var copa: float = 22.0 * (1.0 - u * 0.8)
		if copa > 2:
			draw_circle(Vector2(x, suelo - 56), copa, SEPIA.lerp(SEPIA_OSCURO, u))
	# el altar vacío y el niño solo
	draw_rect(Rect2(w * 0.5 - 30, suelo - 40, 60, 40), SEPIA_CLARO.darkened(0.35))
	_gente(w * 0.5 + 50, suelo + 10, 26, SEPIA_OSCURO.darkened(0.4))

# ---------------------------------------------------------
# 2. La invasión de hace cien años
# ---------------------------------------------------------
func _invasion(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	draw_rect(Rect2(0, 0, w, suelo), Color(ACENTO, 0.12 + 0.05 * sin(total * 4)))
	for k in 4:
		_casa(w * (0.45 + k * 0.15), suelo, t > 1.5 + k * 0.4)
	var u: float = clamp(t / 4.0, 0.0, 1.0)
	for fila in 2:
		for k in 5:
			var x: float = lerp(-60.0, w * 0.32, u) - k * 26 - fila * 12
			_gente(x, suelo + 12 + fila * 12, 32, SEPIA_OSCURO.darkened(0.4))
			draw_line(Vector2(x + 4, suelo - 14 + fila * 12), Vector2(x + 14, suelo - 32 + fila * 12), SEPIA_CLARO, 1.5)

func _olvido(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	# a lo lejos, los reyes firman la paz, pequeños y con luz
	var c := Vector2(w * 0.72, suelo - 70)
	draw_circle(c, 50, Color(1, 0.9, 0.6, 0.15))
	draw_rect(Rect2(c.x - 50, c.y + 6, 100, 5), SEPIA_OSCURO)
	for k in 5:
		_gente(c.x - 40 + k * 20, c.y + 6, 22, SEPIA_CLARO.lerp(REYES[k], 0.4), true)
	# delante, el pueblo quemado que nadie mira
	for k in 3:
		var x := w * (0.12 + k * 0.13)
		draw_rect(Rect2(x - 20, suelo - 14, 40, 14), SEPIA_OSCURO.darkened(0.4))
		for i in 3:
			var sube := fmod(total * 0.4 + i * 0.3 + k * 0.1, 1.0)
			draw_circle(Vector2(x + sin(i * 2.0 + k) * 8, suelo - 20 - sube * 60), 6 + sube * 10, Color(0.1, 0.08, 0.06, 0.4 * (1.0 - sube)))

func _abuela(w: float, hh: float) -> void:
	draw_rect(Rect2(0, 0, w, hh), SEPIA_OSCURO.darkened(0.2))
	# una ventana con luz
	var vx := w * 0.62
	draw_rect(Rect2(vx, hh * 0.12, 120, 100), SEPIA_CLARO.darkened(0.1))
	draw_rect(Rect2(vx + 58, hh * 0.12, 4, 100), SEPIA_OSCURO)
	draw_rect(Rect2(vx, hh * 0.12 + 48, 120, 4), SEPIA_OSCURO)
	var suelo := hh * 0.66
	draw_rect(Rect2(0, suelo, w, hh - suelo), SEPIA_OSCURO.darkened(0.4))
	# la abuela en su silla, que poco a poco se desvanece
	var a: float = 1.0 - clamp((t - 3.5) / 2.0, 0.0, 1.0)
	draw_rect(Rect2(w * 0.4 - 22, suelo - 44, 44, 44), Color(SEPIA.darkened(0.3), 1.0))
	_gente(w * 0.4, suelo - 6, 46, SEPIA_CLARO.darkened(0.15), false, a)
	draw_rect(Rect2(w * 0.4 - 12, suelo - 62, 24, 6), Color(SEPIA_CLARO, 0.6 * a))
	# el niño a su lado
	_gente(w * 0.4 + 48, suelo + 2, 30, SEPIA.darkened(0.1))

# ---------------------------------------------------------
# 3. La deuda de los muros
# ---------------------------------------------------------
func _alzan(w: float, hh: float, caen: bool) -> void:
	var suelo := _fondo(w, hh)
	var crece: float = 1.0 if caen else clamp(t / 4.5, 0.0, 1.0)
	var alto := 110.0 * crece
	# el muro
	for k in int(w / 20):
		draw_rect(Rect2(k * 20, suelo - 40 - alto, 19, alto), SEPIA_CLARO.darkened(0.15 + 0.1 * (k % 2)))
		if k % 2 == 0:
			draw_rect(Rect2(k * 20, suelo - 48 - alto, 10, 8), SEPIA_CLARO.darkened(0.1))
	for k in 6:
		var x := w * (0.12 + k * 0.15)
		if caen:
			# los magos caen agotados, uno tras otro
			var cae: float = clamp((t - 0.6 - k * 0.5) / 0.5, 0.0, 1.0)
			if cae < 1.0:
				_gente(x, suelo + 30, 32, SEPIA_OSCURO.darkened(0.3))
			else:
				draw_rect(Rect2(x - 16, suelo + 22, 32, 8), SEPIA_OSCURO.darkened(0.3))
		else:
			_gente(x, suelo + 30, 32, SEPIA_OSCURO.darkened(0.3))
			# rayos de magia que levantan el muro
			draw_line(Vector2(x, suelo + 2), Vector2(x, suelo - 40 - alto), Color(ACENTO.lightened(0.3), 0.5 + 0.3 * sin(total * 10 + k)), 3)

func _piedra(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	draw_rect(Rect2(0, suelo - 150, w, 150), SEPIA_CLARO.darkened(0.25))
	for k in int(w / 20):
		draw_line(Vector2(k * 20, suelo - 150), Vector2(k * 20, suelo), SEPIA.darkened(0.2), 1)
	for f in 7:
		draw_line(Vector2(0, suelo - f * 22), Vector2(w, suelo - f * 22), SEPIA.darkened(0.2), 1)
	# una placa lisa, sin ningún nombre
	draw_rect(Rect2(w * 0.5 - 40, suelo - 110, 80, 50), SEPIA_CLARO)
	draw_rect(Rect2(w * 0.5 - 40, suelo - 110, 80, 50), SEPIA_OSCURO, false, 2)
	# el niño deja una flor roja
	var x := w * 0.5 + 10
	_gente(x, suelo + 10, 28, SEPIA_OSCURO.darkened(0.3))
	if t > 2.5:
		draw_line(Vector2(w * 0.5 - 12, suelo + 6), Vector2(w * 0.5 - 12, suelo - 6), SEPIA_OSCURO, 1.5)
		draw_circle(Vector2(w * 0.5 - 12, suelo - 8), 4, ACENTO)

# ---------------------------------------------------------
# 4. Las varas que nunca llegaron
# ---------------------------------------------------------
func _reparto(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	for k in 5:
		var x := w * (0.14 + k * 0.18)
		_estandarte(x, suelo, REYES[k], 70)
		if k == reino:
			continue  # a este reino no le llega ninguna vara
		for i in 3:
			var u: float = clamp((t - 0.5 - k * 0.3 - i * 0.4) / 2.0, 0.0, 1.0)
			var p := Vector2(x + 8 + (i - 1) * 10, lerp(-20.0, suelo - 20.0, u))
			draw_line(p, p + Vector2(0, 24), SEPIA_CLARO, 2)
			draw_circle(p, 5, Color(1, 0.95, 0.7, 0.9))
	# el reino sin varas: su estandarte se queda en sombra
	var bx := w * (0.14 + reino * 0.18)
	draw_circle(Vector2(bx + 8, suelo - 64), 26, Color(ACENTO, 0.15 + 0.08 * sin(total * 3)))

func _ninos(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	for k in 5:
		var x := w * (0.15 + k * 0.17)
		_gente(x, suelo + 10, 34, SEPIA_OSCURO.darkened(0.3))
		# todos tienen su vara normal, con una chispa pequeña
		var punta := Vector2(x + 14, suelo - 30)
		draw_line(Vector2(x + 8, suelo - 16), punta, SEPIA_CLARO, 2)
		draw_circle(punta, 2.5 + sin(total * 6 + k), Color(1, 0.95, 0.7, 0.8))
	# la del centro nació con tres líneas: una Magic Cane de luz se acerca... y se desvanece
	var cx := w * (0.15 + 2 * 0.17)
	for i in 3:
		draw_line(Vector2(cx - 9, suelo - 20 - i * 5), Vector2(cx + 9, suelo - 20 - i * 5), Color(ACENTO.lightened(0.3), 0.9), 2)
	var baja: float = clamp(t / 2.5, 0.0, 1.0)
	var se_va: float = clamp((t - 2.8) / 1.8, 0.0, 1.0)
	var a := 0.8 * (1.0 - se_va)
	if a > 0:
		var top := Vector2(cx, lerp(10.0, suelo - 120.0, baja) - se_va * 30)
		draw_circle(top, 26, Color(1, 0.9, 0.5, 0.15 * a))
		draw_line(top, top + Vector2(0, 50), Color(1, 0.92, 0.6, a), 4)
		draw_circle(top, 7, Color(1, 0.97, 0.8, a))
		draw_arc(top, 11, 0, TAU, 16, Color(1, 0.9, 0.5, a * 0.8), 2)

func _estrellas_nino(w: float, hh: float) -> void:
	draw_rect(Rect2(0, 0, w, hh), SEPIA_OSCURO.darkened(0.5))
	for k in 40:
		var rr := RandomNumberGenerator.new()
		rr.seed = k * 11
		draw_rect(Rect2(rr.randf() * w, rr.randf() * hh * 0.55, 2, 2), Color(1, 0.95, 0.8, 0.4 + 0.4 * sin(total * 2 + k)))
	var suelo := hh * 0.66
	draw_colored_polygon(PackedVector2Array([Vector2(0, suelo), Vector2(w * 0.3, suelo - 30), Vector2(w * 0.6, suelo - 10), Vector2(w, suelo - 40), Vector2(w, hh), Vector2(0, hh)]), SEPIA_OSCURO.darkened(0.3))
	# el niño levanta el puño hacia el cielo
	var x := w * 0.5
	_gente(x, suelo - 14, 34, SEPIA_OSCURO.darkened(0.6))
	var sube: float = clamp((t - 2.0) / 1.0, 0.0, 1.0)
	draw_line(Vector2(x + 4, suelo - 40), Vector2(x + 8, suelo - 40 - 18 * sube), SEPIA_OSCURO.darkened(0.6), 4)
	if sube >= 1.0:
		draw_circle(Vector2(x + 8, suelo - 60), 5 + sin(total * 6), Color(ACENTO, 0.6))

# ---------------------------------------------------------
# 5. La avaricia
# ---------------------------------------------------------
## Un niño con dos líneas en el centro; la gente aplaude a su alrededor
func _prodigio(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	var x := w * 0.5
	for k in 6:
		var gx := w * (0.12 + k * 0.152)
		if abs(gx - x) < 40:
			continue
		var salta: float = abs(sin(total * 5 + k)) * 4
		_gente(gx, suelo + 10 - salta, 30, SEPIA_OSCURO.darkened(0.2))
	_gente(x, suelo - 4, 36, SEPIA_OSCURO.darkened(0.5))
	for i in 2:
		draw_line(Vector2(x - 9, suelo - 30 - i * 6), Vector2(x + 9, suelo - 30 - i * 6), Color(ACENTO.lightened(0.3), 0.9), 2)
	# su vara normal lanza chispas y todos miran
	var punta := Vector2(x + 18, suelo - 52)
	draw_line(Vector2(x + 8, suelo - 30), punta, SEPIA_CLARO, 2)
	for j in 6:
		var a := j * TAU / 6 + total * 2
		draw_circle(punta + Vector2.from_angle(a) * (6 + fmod(total * 20, 10)), 2, Color(1, 0.95, 0.7, 0.8))

## A otro niño con tres líneas le baja una Magic Cane; él mira desde la sombra
func _tres(w: float, hh: float) -> void:
	var suelo := _fondo(w, hh)
	var otro := w * 0.62
	_gente(otro, suelo + 6, 34, SEPIA_OSCURO.darkened(0.3))
	for i in 3:
		draw_line(Vector2(otro - 9, suelo - 26 - i * 5), Vector2(otro + 9, suelo - 26 - i * 5), Color(1, 0.92, 0.6, 0.9), 2)
	var baja: float = clamp(t / 2.5, 0.0, 1.0)
	var top := Vector2(otro + 14, lerp(-30.0, suelo - 90.0, baja))
	draw_circle(top, 30, Color(1, 0.9, 0.5, 0.18))
	draw_line(top, top + Vector2(0, 50), Color(1, 0.92, 0.6, 0.9), 4)
	draw_circle(top, 7, Color(1, 0.97, 0.8))
	# él, a la izquierda, en sombra, aprieta su vara normal
	var x := w * 0.25
	draw_rect(Rect2(0, 0, w * 0.4, hh), Color(0, 0, 0, 0.35))
	_gente(x, suelo + 4, 36, SEPIA_OSCURO.darkened(0.7))
	for i in 2:
		draw_line(Vector2(x - 9, suelo - 28 - i * 6), Vector2(x + 9, suelo - 28 - i * 6), Color(ACENTO, 0.6 + 0.3 * sin(total * 4)), 2)

## Ya adulto, alarga la mano hacia las quince Magic Canes del cielo, en rojo
func _codicia(w: float, hh: float) -> void:
	draw_rect(Rect2(0, 0, w, hh), Color("#1a0810").lerp(Color("#3a0a18"), clamp(t / 4.0, 0.0, 1.0)))
	var c := Vector2(w * 0.5, hh * 0.3)
	for k in 15:
		var a := k * TAU / 15 + total * 0.2
		var p := c + Vector2(cos(a) * w * 0.32, sin(a) * hh * 0.18)
		var tira: float = clamp((t - 2.5) / 2.0, 0.0, 1.0)
		p = p.lerp(Vector2(w * 0.5, hh * 0.55), tira * 0.35)
		draw_line(p, p + Vector2(0, 18), Color(1, 0.9, 0.6, 0.85), 2)
		draw_circle(p, 3, Color(1, 0.97, 0.8))
	var suelo := hh * 0.72
	draw_rect(Rect2(0, suelo, w, hh - suelo), Color("#140608"))
	var x := w * 0.5
	_gente(x, suelo, 46, Color("#0c0406"))
	var sube: float = clamp((t - 1.0) / 1.5, 0.0, 1.0)
	draw_line(Vector2(x + 6, suelo - 50), Vector2(x + 14, suelo - 50 - 40 * sube), Color("#0c0406"), 5)
	# hilos rojos de su magia prohibida, que tiran de las varas
	if sube >= 1.0:
		for k in 5:
			var a := -PI / 2 + (k - 2) * 0.35
			draw_line(Vector2(x + 14, suelo - 92), Vector2(x + 14, suelo - 92) + Vector2.from_angle(a) * (60 + 20 * sin(total * 3 + k)), Color(ACENTO, 0.6), 2)

# ---------------------------------------------------------
# Final: el niño del recuerdo se convierte en el villano
# ---------------------------------------------------------
func _yo(w: float, hh: float) -> void:
	draw_rect(Rect2(0, 0, w, hh), Color("#140810"))
	var u: float = clamp((t - 1.0) / 2.5, 0.0, 1.0)
	var suelo := hh * 0.7
	draw_circle(Vector2(w / 2, suelo - 60), 90 + 20 * u, Color(ACENTO, 0.08 + 0.1 * u))
	_gente(w / 2, suelo, 40, Color(SEPIA_CLARO, 1.0 - u))
	_persona("villano", Vector2(w / 2, suelo), 3.0, "quieto", -1, {}, u)
