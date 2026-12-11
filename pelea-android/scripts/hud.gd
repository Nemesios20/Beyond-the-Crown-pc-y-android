extends Node2D
## Barras de vida, maná y línea, jefe, combo y flecha de avance.

var pelea
var fuente: Font

func _ready() -> void:
	fuente = ThemeDB.fallback_font

func _process(_d: float) -> void:
	queue_redraw()

func _barra(pos: Vector2, ancho: float, alto: float, v: float, color: Color, fondo: Color = Color("#140f24")) -> void:
	draw_rect(Rect2(pos - Vector2(2, 2), Vector2(ancho + 4, alto + 4)), Color("#e8d9a8"))
	draw_rect(Rect2(pos, Vector2(ancho, alto)), fondo)
	draw_rect(Rect2(pos, Vector2(ancho * clamp(v, 0.0, 1.0), alto)), color)
	draw_rect(Rect2(pos, Vector2(ancho * clamp(v, 0.0, 1.0), 2)), color.lightened(0.35))

func _texto(pos: Vector2, t: String, tam: int, color: Color, ancho: float = -1, alin := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string_outline(fuente, pos, t, alin, ancho, tam, 6, Color("#140f24"))
	draw_string(fuente, pos, t, alin, ancho, tam, color)

func _draw() -> void:
	var h = pelea.heroe
	if h == null or not is_instance_valid(h):
		return
	var tam := get_viewport_rect().size
	var e: Dictionary = Mundo.ESCUELAS[Juego.heroe["escuela"]]
	var ex := {}
	if Juego.heroe.get("vara", -1) >= 0:
		ex["insignia"] = Color(Mundo.VARAS[Juego.heroe["vara"]][6])
	draw_rect(Rect2(8, 8, 52, 52), e["color"])
	draw_texture_rect(Arte.retrato(Juego.heroe, e["color"], e["claro"], ex), Rect2(10, 10, 48, 48), false)
	_texto(Vector2(70, 22), "%s · %s · %d %s" % [Juego.heroe["nombre"], e["corto"], Juego.heroe["lineas"], "línea" if Juego.heroe["lineas"] == 1 else "líneas"], 14, Color("#f4eedd"))
	var vr: float = h.vida / h.vida_max
	_barra(Vector2(70, 28), 170, 9, vr, Color("#e04848").lerp(Color("#58d058"), vr))
	_barra(Vector2(70, 42), 120, 5, h.mana / 100.0, Color("#4aa8ff"))
	var esp: String = h.especial_listo()
	var col_linea := Color("#ffd23a") if esp == "" else (Color.WHITE if int(pelea.tiempo * 6) % 2 == 0 else Color("#ffd23a"))
	_barra(Vector2(70, 52), 120, 5, h.linea / 100.0, col_linea)
	var nombre_esp := {"escuela": "GOLPE DE ESCUELA", "segunda": "¡SEGUNDA PIEL!", "coronacion": "¡DESPERTAR! (Coronación)"}
	if esp != "":
		_texto(Vector2(198, 59), nombre_esp[esp], 12, col_linea)
	if h.piel_t > 0:
		var sp: Array = Mundo.SEGUNDA_PIEL[Juego.heroe["magia"]]
		_texto(Vector2(10, 94), "%s  %ds" % [sp[0], ceil(h.piel_t)], 12, Color(h.magia_info[3]).lightened(0.3))
	if pelea.escudo_t > 0:
		_texto(Vector2(10, 108), "Escudo divino %ds" % ceil(pelea.escudo_t), 12, Color("#fff3b0"))
	# Aliado
	if pelea.aliado != null and is_instance_valid(pelea.aliado):
		_texto(Vector2(10, 78), "Aliado: %s" % pelea.aliado.nombre, 12, Mundo.ESCUELAS[pelea.aliado.ap["escuela"]]["claro"])
	# Racha
	if h.racha >= 3:
		_texto(Vector2(tam.x - 210, 84), "%d GOLPES" % h.racha, 22, Color("#ffe14a"), 150, HORIZONTAL_ALIGNMENT_RIGHT)
	# Jefe
	var j = pelea.jefe_activo
	if j != null and is_instance_valid(j) and not j.muerto:
		var w: float = min(360.0, tam.x - 160)
		var x := (tam.x - w) / 2.0
		_texto(Vector2(x, tam.y - 34), j.nombre if j.nombre != "" else "Gólem de Musgo", 14, Color("#ff8098"))
		_barra(Vector2(x, tam.y - 26), w, 9, j.vida / j.vida_max, Color("#d03050"))
	# Flecha de avance
	if pelea.estado == "avanzar" and pelea.ola >= 0 and int(pelea.tiempo * 3) % 2 == 0:
		_texto(Vector2(tam.x - 190, tam.y / 2.0 - 30), "¡ADELANTE! >>", 22, Color("#ffe14a"))
