extends Node2D
## Una etapa de pelea: oleadas de enemigos, jefe, cámara, efectos y poderes.

signal terminada(resultado: String)   # "ganada", "reintentar", "titulo"

const Actor := preload("res://scripts/actor.gd")
const Fondo := preload("res://scripts/fondo.gd")
const Dialogo := preload("res://scripts/dialogo.gd")
const Historia := preload("res://scripts/historia.gd")
const Hud := preload("res://scripts/hud.gd")
const Controles := preload("res://scripts/controles.gd")
const Cinematica := preload("res://scripts/cinematica.gd")
const Llegada := preload("res://scripts/llegada.gd")
var llegada_cartel := "¡JEFE!"
var llegada_nombre := ""

const NOMBRES_ETAPA := ["El Bosque de las Linternas", "El Torneo de las Tres Escuelas", "Las Ruinas de %s", "El pueblo de tu infancia", "El patio de %s", "El mercado de noche", "La biblioteca prohibida", "La Prueba de Ascenso", "La frontera de los Muros"]
const NOMBRES_JEFE := {"golem": "Gólem de Musgo", "examinador": "El Examinador de los Visionarios", "mercader": "El Mercader de Varas", "guardian": "El Guardián de Tinta", "caudillo": "El Caudillo de la Grieta", "traidor": "El encapuchado", "mano1": "Garran, la Mano Derecha", "mano1b": "Garran, el Brazo del Abismo", "mano2": "Sorel, la Mano Izquierda", "mano2b": "Sorel, la Tejedora del Velo", "final": "El villano", "final2": "El villano"}

var etapa := 0
var mundo: Node2D
var fondo
var actores_nodo: Node2D
var heroe
var aliado = null
var mascota = null
var actores: Array = []
var proyectiles: Array = []
var efectos: Array = []
var cam := 0.0
var cam_max := 0.0
var largo := 1500.0
var olas: Array = []
var ola := -1
var ola_jefe := -1  # 0.8.9.1 · la oleada del jefe, para reintentar desde ahí
var cola_spawn: Array = []
var t_polvo := 0.0
var t_spawn := 0.0
var estado := "avanzar"
var hitstop := 0.0
var t_magia_enemiga := 0.0  # espera entre magias de enemigos normales (que no lluevan todas a la vez)
var t_inmune := 0.0
var pausa_t := 0.0
var shake := 0.0
var escudo_t := 0.0
var turnos := {}
## Interruptor: las mejoras de magia cada dos oleadas están apagadas por ahora
const MEJORAS_ACTIVAS := false
var objetos: Array = []    # cajas, barriles y faroles que se rompen
var recogibles: Array = [] # comida y cristales en el suelo
var jefe_activo = null
var t_calma := 0.0  # segundos sin enemigos
var jefes_creados: Array = []  # para la prueba automática de jefes
var tiempo := 0.0
var despertado := false
var pausado := false
var capa_ui: CanvasLayer
var hud
var controles
var banner: Label
var sub_banner: Label
var flash: ColorRect
var overlay: Control = null
var bot := {}
var cine = null  # remate cinematográfico en curso (la pelea se detiene)
## Pelea corta que sale de una opción del diálogo (un duelo, una pelea en el pasillo...).
## {"olas": [...], "fondo": etapa del fondo, "titulo": texto, "vida": multiplicador de vida enemiga}
## Si caes no hay que reintentar: la historia sigue con el resultado malo.
var mini: Dictionary = {}
var aviso_despertar := false
## 0.8.1 · Entrada sin cortes: el héroe (y quien venga con él) llega caminando o en escoba
## hasta su sitio, y la pelea empieza ahí mismo.
const ENTRADA_DUR := 1.7
var entrada := ""            # "", "camina" o "escoba"
var entrada_t := 0.0
var entrantes: Array = []    # [actor, desde, hasta, escoba (Node2D o null)]

func _ready() -> void:
	etapa = Juego.etapa if mini.is_empty() else int(mini.get("fondo", 4))
	fondo = Fondo.new()
	fondo.etapa = etapa
	fondo.scale = Vector2(2, 2)
	add_child(fondo)
	mundo = Node2D.new()
	mundo.scale = Vector2(2, 2)
	add_child(mundo)
	actores_nodo = Node2D.new()
	mundo.add_child(actores_nodo)
	var tipo_clima := _tipo_clima()
	if tipo_clima != "":
		var clima := Clima.new()
		clima.tipo = tipo_clima
		clima.scale = Vector2(2, 2)
		clima.z_index = 450
		add_child(clima)
	olas = _olas(etapa) if mini.is_empty() else mini["olas"]
	largo = olas[-1]["x"] + ancho_vista() + 4
	cam_max = olas[0]["x"]
	heroe = _crear("heroe", 0, Vector2(150, 140))  # a la derecha de la palanca
	# v0.7.12 · si el animal mágico se quedó contigo, pelea a tu lado (no en los duelos uno contra uno)
	if Juego.partida.get("mascota", false) and not mini.get("solo", false):
		mascota = _crear("mascota", 0, Vector2(110, 150))
	if etapa == 2 and mini.is_empty() and Juego.partida.get("aliado", "amigo2") != "" and Juego.partida.get("camino", "") != "sombra":
		aliado = _crear("aliado", 0, Vector2(120, 160))
	# los sucesos de la vida y la vara maldita también cambian las peleas
	var pa: Dictionary = Juego.partida
	heroe.vida_max *= 1.0 + float(pa.get("bono_vida", 0.0))
	heroe.dano *= 1.0 + float(pa.get("bono_dano", 0.0))
	if int(pa.get("maldita", -1)) >= 0:
		heroe.dano *= 1.3
		heroe.vida_max *= 0.8
	heroe.vida = heroe.vida_max
	if mini.get("cansado", false):
		heroe.vida = heroe.vida_max * 0.8
	# 0.8.0 · si recogiste muchas estrellas volando, el viento te da fuerza para la primera pelea
	if Juego.partida.get("viento", false):
		Juego.partida.erase("viento")
		heroe.vida_max *= 1.15
		heroe.vida = heroe.vida_max
		heroe.mana = 100.0
	if mini.is_empty() and pa.get("enfermo", false):
		pa["enfermo"] = false
		heroe.vida = heroe.vida_max * 0.7
	if mini.is_empty():
		# lo que elegiste antes cambia esta pelea
		if etapa == 2 and Juego.partida.get("bendicion", false):
			heroe.vida_max *= 1.25
			heroe.vida = heroe.vida_max
		if etapa == 1 and Juego.partida.get("familia_gradas", false):
			heroe.linea = 100.0
		if etapa == 1 and Juego.partida.get("trampa", false):
			heroe.dano *= 1.25
	if mini.is_empty():
		_poner_objetos()
		if Juego.prueba and (etapa == 2 and Juego.partida.get("rendirse", false) or etapa == 1 and Juego.partida.get("perder_torneo", false)):
			get_tree().create_timer(1.0).timeout.connect(func():
				if is_instance_valid(heroe) and heroe.vida > 0:
					heroe.vida = 1
					heroe.recibir(9999, 1, 50, true, null))
	# 0.8.9.1 · reintentar desde el jefe: empiezas justo antes de su oleada
	var desde := int(Juego.partida.get("desde_ola", -1))
	Juego.partida.erase("desde_ola")
	if desde > 0 and desde < olas.size():
		ola = desde - 1
		if Juego.prueba:
			print("PRUEBA EMPIEZA EN LA OLA ", desde, " de ", olas.size(), " (jefe: ", olas[desde].get("jefe", olas[desde]["e"]), ")")
		cam = olas[desde]["x"]
		cam_max = cam
		for a in [heroe, aliado, mascota]:
			if a != null and is_instance_valid(a):
				a.p.x += cam
	_preparar_entrada()
	_crear_ui()
	if not mini.is_empty():
		# si la pelea empieza con un jefe cayendo del cielo, su llegada ya dice quién es
		var olas_m: Array = mini.get("olas", [])
		if olas_m.is_empty() or not olas_m[0].has("jefe") or float(olas_m[0].get("x", 0)) > 0:
			anunciar("¡PELEA!", Historia.f(mini.get("titulo", "")), Color("#ff9d6a"), 1.8)
		Sonido.musica(mini.get("musica", Juego.MUSICA_ETAPA[etapa]))
		Juego.partida["duelos"] = Juego.partida.get("duelos", 0) + 1
		if Juego.prueba and Juego.partida["duelos"] % 2 == 0 and not mini.has("cartel"):
			# la prueba pierde una de cada dos peleas a propósito, para ver que la historia sigue
			get_tree().create_timer(0.5).timeout.connect(func():
				if is_instance_valid(heroe) and estado != "victoria":
					heroe.vida = 1
					heroe.recibir(9999, 1, 50, true, null))
		return
	var titulo: String = NOMBRES_ETAPA[etapa]
	if etapa == 2:
		titulo = titulo % Juego.heroe["villano"]["reino"]
	elif etapa == 4:
		titulo = titulo % Mundo.ESCUELAS[Juego.heroe["escuela"]]["corto"]
	elif etapa == 3:
		titulo = {"Clase normal": "El barrio de tu infancia", "Noble": "La casa de tu infancia"}.get(str(Juego.heroe.get("clase", "")), titulo)
	anunciar("CAPÍTULO %d" % Juego.capitulo_de(etapa), titulo, Color("#f4eedd"), 2.2)
	Sonido.musica(mini.get("musica", Juego.MUSICA_ETAPA[etapa]))
	if Juego.partida.get("mejora_pendiente", false):
		get_tree().create_timer(0.4 if not Juego.prueba else 0.01).timeout.connect(mostrar_mejoras)
	_tutorial()

## 0.9.6 · Un pequeño tutorial: en la primera pelea de todas, unos avisos cortos explican los botones
func _tutorial() -> void:
	if Juego.prueba or not mini.is_empty() or Juego.datos.get("tutorial_visto", false):
		return
	Juego.datos["tutorial_visto"] = true
	Juego.guardar()
	var pasos := [
		["MOVERTE", "Arrastra el círculo de la izquierda para caminar."],
		["GOLPEAR", "Toca el puño. Si lo tocas seguido, encadenas un combo."],
		["ESQUIVAR", "La flecha redonda hace una voltereta: no te dan mientras ruedas."],
		["MAGIA", "La estrella lanza tu magia con la varita. Gasta la barra azul."],
		["SALTAR", "Las flechas hacia arriba te hacen saltar sobre los ataques."],
	]
	var espera := 2.8
	for p in pasos:
		get_tree().create_timer(espera).timeout.connect(func():
			if is_inside_tree():
				anunciar(p[0], p[1], Color("#ffd65a"), 2.6))
		espera += 3.2

func ancho_vista() -> float:
	return get_viewport_rect().size.x / 2.0

func _olas(e: int) -> Array:
	match e:
		3:
			# el pueblo: solo bandidos (saqueadores y matones) y su capitán; aquí no hay monstruos
			return [
				{"x": 100, "e": ["saqueador", "saqueador"]},
				{"x": 380, "e": ["saqueador", "maton", "saqueador"]},
				{"x": 680, "e": ["saqueador", "maton", "saqueador", "saqueador"]},
				{"x": 980, "e": ["maton", "saqueador", "saqueador", "maton", "saqueador"]},
				{"x": 1280, "e": ["capitan", "saqueador"], "jefe": "capitan"},
			]
		4:
			# el patio: muñecos encantados, alumnos mayores y el prefecto
			return [
				{"x": 100, "e": ["muneco", "muneco", "muneco"]},
				{"x": 380, "e": ["muneco", "alumno", "muneco"]},
				{"x": 680, "e": ["alumno", "muneco", "alumno", "muneco"]},
				{"x": 980, "e": ["muneco", "muneco", "alumno", "alumno", "muneco"]},
				{"x": 1280, "e": ["prefecto", "muneco"], "jefe": "prefecto"},
			]
		0:
			return [
				# el bosque: los monstruos que escaparon (gelatinas, goblins, lobos de sombra, un orco) y el gólem
				{"x": 100, "e": ["gelatina", "goblin", "gelatina"]},
				{"x": 380, "e": ["goblin", "lobo", "goblin", "diablillo"]},
				{"x": 680, "e": ["lobo", "lobo", "goblin", "gelatina", "goblin"]},
				{"x": 980, "e": ["orco", "goblin", "diablillo", "lobo", "goblin"]},
				{"x": 1280, "e": ["golem", "goblin", "gelatina"], "jefe": "golem"},
			]
		5:
			# el mercado de noche: carteristas, contrabandistas y el Mercader de Varas
			return [
				{"x": 100, "e": ["carterista", "carterista"]},
				{"x": 380, "e": ["carterista", "contrabandista", "carterista"]},
				{"x": 680, "e": ["contrabandista", "carterista", "contrabandista", "carterista"]},
				{"x": 980, "e": ["carterista", "contrabandista", "carterista", "contrabandista", "carterista"]},
				{"x": 1280, "e": ["mercader", "contrabandista"], "jefe": "mercader"},
			]
		6:
			# la biblioteca prohibida: libros voladores, manchas de tinta y su guardián
			return [
				{"x": 100, "e": ["libro", "libro", "tinta"]},
				{"x": 380, "e": ["tinta", "libro", "tinta", "libro"]},
				{"x": 680, "e": ["libro", "libro", "libro", "tinta", "tinta"]},
				{"x": 980, "e": ["tinta", "libro", "tinta", "libro", "libro", "tinta"]},
				{"x": 1280, "e": ["guardian", "libro", "libro"], "jefe": "guardian"},
			]
		8:
			# la frontera: los monstruos que salen de la grieta del muro, y su caudillo
			return [
				{"x": 100, "e": ["goblin", "lobo", "goblin"]},
				{"x": 380, "e": ["orco", "goblin", "goblin", "lobo"]},
				{"x": 680, "e": ["lobo", "lobo", "orco", "goblin"]},
				{"x": 980, "e": ["orco", "goblin", "lobo", "orco", "goblin"]},
				{"x": 1280, "e": ["caudillo", "goblin", "lobo"], "jefe": "caudillo"},
			]
		1:
			return [
				{"x": 80, "e": ["alumno", "alumno", "alumno"]},
				{"x": 360, "e": ["alumno", "alumno", "alumno"]},
				{"x": 640, "e": ["alumno", "alumno", "alumno", "alumno"]},
				{"x": 920, "e": ["rival"], "jefe": "rival"},
			]
	if Juego.partida.get("camino", "") == "sombra":
		# te uniste al villano: las academias vienen a detenerte, y al final, tu rival
		return [
			{"x": 100, "e": ["alumno", "alumno", "alumno"]},
			{"x": 380, "e": ["alumno", "muneco", "alumno", "muneco"]},
			{"x": 680, "e": ["alumno", "alumno", "alumno", "alumno"]},
			{"x": 980, "e": ["prefecto", "alumno", "alumno"], "jefe": "prefecto"},
			{"x": 1280, "e": ["rival"], "jefe": "rival"},
		]
	# v0.8.2 · en Aurenmark, el villano tiene a soldados del reino a su servicio
	if Juego.heroe.get("villano", {}).get("reino", "") == "Aurenmark":
		if Juego.prueba:
			Juego.partida["soldados_reino"] = int(Juego.partida.get("soldados_reino", 0)) + 15
		return [
			{"x": 100, "e": ["lancero", "maton", "lancero"]},
			{"x": 380, "e": ["maton", "ballestero", "lancero", "maton"]},
			{"x": 680, "e": ["lancero", "ballestero", "lancero", "ballestero"]},
			{"x": 980, "e": ["lancero", "lancero", "ballestero", "maton", "ballestero"]},
			{"x": 1280, "e": ["villano"], "jefe": "villano"},
		]
	# 0.8.3 · en Valderach, mineros y honderos de las montañas
	if Juego.heroe.get("villano", {}).get("reino", "") == "Valderach":
		if Juego.prueba:
			Juego.partida["soldados_reino"] = int(Juego.partida.get("soldados_reino", 0)) + 15
		return [
			{"x": 100, "e": ["minero", "hondero", "maton"]},
			{"x": 380, "e": ["hondero", "minero", "hondero", "maton"]},
			{"x": 680, "e": ["minero", "minero", "hondero", "lobo"]},
			{"x": 980, "e": ["minero", "hondero", "minero", "hondero", "hondero"]},
			{"x": 1280, "e": ["villano"], "jefe": "villano"},
		]
	# 0.8.4 · en Isla Brumosa, arponeros y lanzabrumas que salen de la niebla
	if Juego.heroe.get("villano", {}).get("reino", "") == "Isla Brumosa":
		if Juego.prueba:
			Juego.partida["soldados_reino"] = int(Juego.partida.get("soldados_reino", 0)) + 15
		return [
			{"x": 100, "e": ["arponero", "lanzabruma", "maton"]},
			{"x": 380, "e": ["lanzabruma", "arponero", "maton", "arponero"]},
			{"x": 680, "e": ["arponero", "lanzabruma", "lanzabruma", "lobo"]},
			{"x": 980, "e": ["arponero", "arponero", "lanzabruma", "maton", "lanzabruma"]},
			{"x": 1280, "e": ["villano"], "jefe": "villano"},
		]
	# 0.8.6 · en Cenizal, forjadores y lanzaascuas entre la ceniza
	if Juego.heroe.get("villano", {}).get("reino", "") == "Cenizal":
		if Juego.prueba:
			Juego.partida["soldados_reino"] = int(Juego.partida.get("soldados_reino", 0)) + 15
		return [
			{"x": 100, "e": ["forjador", "lanzaascuas", "maton"]},
			{"x": 380, "e": ["lanzaascuas", "forjador", "maton", "lanzaascuas"]},
			{"x": 680, "e": ["forjador", "forjador", "lanzaascuas", "orco"]},
			{"x": 980, "e": ["forjador", "lanzaascuas", "forjador", "lanzaascuas", "lanzaascuas"]},
			{"x": 1280, "e": ["villano"], "jefe": "villano"},
		]
	# 0.8.7 · en Mareluz, corsarios y lanzadagas del puerto
	if Juego.heroe.get("villano", {}).get("reino", "") == "Mareluz":
		if Juego.prueba:
			Juego.partida["soldados_reino"] = int(Juego.partida.get("soldados_reino", 0)) + 15
		return [
			{"x": 100, "e": ["corsario", "lanzadagas", "maton"]},
			{"x": 380, "e": ["corsario", "corsario", "lanzadagas", "maton"]},
			{"x": 680, "e": ["lanzadagas", "corsario", "lanzadagas", "orco"]},
			{"x": 980, "e": ["corsario", "lanzadagas", "corsario", "corsario", "lanzadagas"]},
			{"x": 1280, "e": ["villano"], "jefe": "villano"},
		]
	return [
		{"x": 100, "e": ["maton", "maton", "maton"]},
		{"x": 380, "e": ["maton", "goblin", "maton", "goblin"]},
		{"x": 680, "e": ["orco", "maton", "maton", "lobo"]},
		{"x": 980, "e": ["orco", "lobo", "maton", "goblin", "orco"]},
		{"x": 1280, "e": ["villano"], "jefe": "villano"},
	]

func _crear(tipo: String, equipo: int, pos: Vector2):
	var a = Actor.new()
	a.pelea = self
	actores_nodo.add_child(a)
	a.iniciar(tipo, equipo, pos)
	actores.append(a)
	if Juego.prueba and mini.get("solo", false) and equipo == 1 and not tipo in ["campeon", "examinador", "rival", "mano1", "mano1b", "mano2", "mano2b", "final", "final2"]:
		print("FALLO UNO CONTRA UNO: apareció ", tipo)
		Juego.partida["fallos_solo"] = Juego.partida.get("fallos_solo", 0) + 1
	if mini.get("solo", false) and equipo == 1 and tipo in ["campeon", "examinador"]:
		Juego.partida["campeones_vistos"] = Juego.partida.get("campeones_vistos", 0) + 1
	return a

func _crear_ui() -> void:
	capa_ui = CanvasLayer.new()
	capa_ui.layer = 5
	add_child(capa_ui)
	hud = Hud.new()
	hud.pelea = self
	capa_ui.add_child(hud)
	controles = Controles.new()
	controles.pelea = self
	capa_ui.add_child(controles)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.size = get_viewport_rect().size
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_ui.add_child(flash)
	banner = _etiqueta(34)
	banner.position.y = 92
	sub_banner = _etiqueta(17)
	sub_banner.position.y = 136

func _etiqueta(tam: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(get_viewport_rect().size.x - 80, 40)
	l.position.x = 40
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color("#140f24"))
	l.modulate.a = 0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_ui.add_child(l)
	return l

func anunciar(titulo: String, sub: String, color: Color, dur: float = 1.8) -> void:
	banner.text = titulo
	banner.add_theme_color_override("font_color", color)
	sub_banner.text = sub
	for l in [banner, sub_banner]:
		var tw := create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.15)
		tw.tween_interval(dur)
		tw.tween_property(l, "modulate:a", 0.0, 0.4)

func destellar(color: Color, fuerza: float = 0.7) -> void:
	flash.color = Color(color, fuerza)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.5)

# ---------------------------------------------------------
func limite_izq(a) -> float:
	if a.equipo == 0:
		return cam + 8
	return cam + 4 if a.entro else -30.0
func limite_der(a) -> float:
	if a.equipo == 0:
		return cam + ancho_vista() - 8
	return cam + ancho_vista() - 4 if a.entro else largo + 30

func _process(delta: float) -> void:
	if cine != null:
		if cine is Llegada:
			_animar_llegada(delta)
		return
	if entrada_t > 0.0:
		_animar_entrada(delta)
		return
	if Juego.prueba:
		_bot()
		_revisar_estado_heroe()
	if Input.is_action_just_pressed("pausa") and overlay == null and estado != "caido":
		mostrar_pausa()
	if pausado:
		return
	tiempo += delta
	if hitstop > 0:
		hitstop -= delta
		return
	if pausa_t > 0:
		pausa_t -= delta
		_actualizar_efectos(delta)
		return
	if escudo_t > 0:
		escudo_t -= delta
	t_magia_enemiga = max(0.0, t_magia_enemiga - delta)
	t_inmune = max(0.0, t_inmune - delta)
	var x_antes: float = heroe.p.x if is_instance_valid(heroe) else 0.0
	for a in actores.duplicate():
		if is_instance_valid(a):
			a.actualizar(delta)
	# 0.8.8 · polvo a los pies mientras corres
	if is_instance_valid(heroe) and heroe.z <= 0.0 and abs(heroe.p.x - x_antes) > 0.5:
		t_polvo -= delta
		if t_polvo <= 0.0:
			t_polvo = 0.22
			polvo(heroe.p + Vector2(-sign(heroe.p.x - x_antes) * 4.0, 0), sign(heroe.p.x - x_antes), 0.6)
	actores = actores.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())
	_actualizar_proyectiles(delta)
	_actualizar_recogibles(delta)
	_actualizar_efectos(delta)
	_actualizar_zonas(delta)
	_camara(delta)
	_oleadas(delta)
	_revisar_despertar()
	_avisar_despertar()
	if is_instance_valid(heroe) and heroe.vida > 0:
		Juego.partida["vida_min"] = min(Juego.partida.get("vida_min", 1.0), heroe.vida / heroe.vida_max)
	# Prueba: distancia entre el compañero y el héroe mientras avanzan sin enemigos
	t_calma = t_calma + delta if _enemigos_vivos().is_empty() else 0.0
	if Juego.prueba and aliado != null and is_instance_valid(aliado) and estado == "avanzar" and t_calma > 2.0:
		var d: float = abs(aliado.p.x - heroe.p.x)
		Juego.partida["aliado_muestras"] = Juego.partida.get("aliado_muestras", 0) + 1
		Juego.partida["aliado_suma"] = Juego.partida.get("aliado_suma", 0.0) + d
		Juego.partida["aliado_max"] = max(Juego.partida.get("aliado_max", 0.0), d)
		if d > 90 and Juego.partida.get("aviso_aliado", 0) < 8:
			Juego.partida["aviso_aliado"] = Juego.partida.get("aviso_aliado", 0) + 1
			print("ALIADO LEJOS d=%.0f aliado=%s heroe=%s etapa=%d vel_heroe=%s" % [d, aliado.estado, heroe.estado, etapa, str(heroe.get("vel"))])
	if Juego.prueba and tiempo > 900 and estado != "victoria":
		print("ATASCADO etapa ", etapa, " ola ", ola, " estado ", estado, " enemigos ", _enemigos_vivos().size())
		Juego.partida["atascos"] = Juego.partida.get("atascos", 0) + 1
		_victoria()

func _camara(delta: float) -> void:
	if estado == "avanzar":
		var objetivo: float = heroe.p.x - ancho_vista() * 0.42
		cam = max(cam, min(objetivo, cam_max))
	var sx := 0.0
	var sy := 0.0
	if shake > 0:
		shake -= delta
		sx = randf_range(-2, 2)
		sy = randf_range(-2, 2)
	mundo.position = Vector2(round(-cam * 2 + sx), round(sy))
	fondo.cam = cam
	fondo.position = Vector2(sx, sy)

func _enemigos_vivos() -> Array:
	return actores.filter(func(a): return a.equipo == 1 and not a.muerto)

func _oleadas(delta: float) -> void:
	match estado:
		"avanzar":
			if ola + 1 < olas.size() and cam >= olas[ola + 1]["x"] - 0.5:
				ola += 1
				estado = "pelea"
				cola_spawn = olas[ola]["e"].duplicate()
				t_spawn = 0
				if olas[ola].has("jefe"):
					ola_jefe = ola
					_entrada_jefe(olas[ola]["jefe"])
					# solo para la prueba del reintento: caer una vez al llegar al jefe
					if Juego.prueba and OS.get_environment("PRUEBA_CAER_JEFE") == "1" and not Juego.partida.get("cayo_jefe", false):
						Juego.partida["cayo_jefe"] = true
						get_tree().create_timer(1.0).timeout.connect(func():
							if is_instance_valid(heroe):
								heroe.vida = 1
								heroe.recibir(9999, 1, 50, true, null))
		"pelea":
			t_spawn -= delta
			var vivos := _enemigos_vivos()
			if not cola_spawn.is_empty() and t_spawn <= 0 and vivos.size() < 4:
				t_spawn = 0.7
				var t: String = cola_spawn.pop_front()
				if t in Actor.JEFES:
					ola_jefe = ola
					continue_jefe(t)
				else:
					var lado := 1 if randf() < 0.65 else -1
					var x := cam + ancho_vista() + 20 if lado == 1 else cam - 20
					var nuevo = _crear(t, 1, Vector2(x, randf_range(118, 168)))
					_ajustar_mini(nuevo)
					# 0.8.8 · algunos entran de un salto
					if randf() < 0.45 and nuevo.estado == "quieto":
						nuevo.z = 1.0
						nuevo.vz = 170.0
						nuevo._estado("salto")
			# Se cuentan los enemigos DESPUÉS de hacer aparecer al nuevo
			vivos = _enemigos_vivos()
			var jefe_vivo: bool = jefe_activo != null and is_instance_valid(jefe_activo) and not jefe_activo.muerto
			if cola_spawn.is_empty() and vivos.is_empty() and not jefe_vivo:
				_contar_oleada()
				if ola + 1 >= olas.size():
					_victoria()
				else:
					estado = "avanzar"
					cam_max = olas[ola + 1]["x"]

# ---------------------------------------------------------
# Objetos que se rompen y cosas para recoger
# ---------------------------------------------------------
## Qué objetos hay en cada etapa (tipo y lugar), repartidos por el camino
func _poner_objetos() -> void:
	var tipos: Array = [["farol", "caja"], ["barril", "caja"], ["caja", "barril"], ["barril", "farol"], ["caja", "barril"], ["caja", "farol"], ["farol", "caja"], ["caja", "barril"], ["barril", "caja"]][etapa]
	var xs := []
	for o in olas:
		xs.append(o["x"] + 120)
		xs.append(o["x"] + 250)
	for k in xs.size():
		var x: float = xs[k] + randf_range(-30, 30)
		if x > largo - 40:
			continue
		var y: float = [120.0, 166.0, 142.0][k % 3] + randf_range(-4, 4)
		_crear_objeto(tipos[k % 2], Vector2(x, y))

func _crear_objeto(tipo: String, pos: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = Arte.objeto(tipo)
	s.centered = false
	s.scale = Vector2(1.5, 1.5)
	s.position = Vector2(pos.x - s.texture.get_width() * 0.75, pos.y - s.texture.get_height() * 1.5 + 2)
	s.z_index = int(pos.y)
	actores_nodo.add_child(s)
	objetos.append({"tipo": tipo, "p": pos, "vida": 2, "s": s})

func _golpear_objetos(desde: Vector2, dir: int, alc: float, dano: float) -> void:
	for ob in objetos.duplicate():
		var dx: float = (ob["p"].x - desde.x) * dir
		if dx > -6 and dx < alc + 10 and abs(ob["p"].y - desde.y) < 10:
			_danar_objeto(ob, dano)

func _danar_objeto(ob: Dictionary, _dano: float) -> void:
	ob["vida"] -= 1
	Sonido.tocar("golpe", 1.4)
	_chispa(ob["p"] + Vector2(0, -14), Color("#e8c890"), 0.7)
	if ob["vida"] > 0:
		ob["s"].texture = Arte.objeto(ob["tipo"], true)
		var tipo: String = ob["tipo"]
		var ref: WeakRef = weakref(ob["s"])  # por si el objeto se rompe antes de volver a su color
		get_tree().create_timer(0.08).timeout.connect(func():
			var spr = ref.get_ref()
			if spr != null:
				spr.texture = Arte.objeto(tipo))
		return
	objetos.erase(ob)
	Sonido.tocar("romper", randf_range(0.9, 1.1))
	ob["s"].queue_free()
	_estallido(ob["p"], Color("#c8945a"))
	Juego.partida["rotos"] = Juego.partida.get("rotos", 0) + 1
	Juego.logro("rompe")
	if Juego.partida["rotos"] >= 10:
		Juego.logro("rompe10")
	# casi siempre sueltan algo: comida si te falta vida, si no cristal
	var r := randf()
	if r < 0.85:
		var falta_vida: bool = is_instance_valid(heroe) and heroe.vida < heroe.vida_max * 0.7
		soltar("comida" if (falta_vida and r < 0.6) or r < 0.35 else "cristal", ob["p"])

## Deja comida o un cristal en el suelo
func soltar(tipo: String, pos: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = Arte.recogible(tipo)
	s.scale = Vector2(1.5, 1.5)
	actores_nodo.add_child(s)
	recogibles.append({"tipo": tipo, "p": pos, "s": s, "t": 0.0})

func _actualizar_recogibles(delta: float) -> void:
	for r in recogibles.duplicate():
		r["t"] += delta
		var s: Sprite2D = r["s"]
		# rebota al salir y luego flota un poco
		var salto: float = max(0.0, 20.0 * sin(min(r["t"], 0.4) / 0.4 * PI)) if r["t"] < 0.4 else 2.0 * sin(r["t"] * 4)
		s.position = Vector2(r["p"].x, r["p"].y - 10 - salto)
		s.z_index = int(r["p"].y)
		if r["t"] > 9.0:
			s.visible = int(r["t"] * 10) % 2 == 0  # parpadea antes de desaparecer
		if r["t"] > 12.0:
			_quitar_recogible(r)
			continue
		if r["t"] > 0.4 and is_instance_valid(heroe) and heroe.vida > 0 and abs(heroe.p.x - r["p"].x) < 14 and abs(heroe.p.y - r["p"].y) < 10:
			_recoger(r)

func _recoger(r: Dictionary) -> void:
	if r["tipo"] == "comida":
		heroe.vida = min(heroe.vida_max, heroe.vida + heroe.vida_max * 0.25)
		Juego.logro("comida")
		anunciar_mini("+VIDA", Color("#7ae07a"), heroe)
	else:
		heroe.mana = min(100.0, heroe.mana + 50.0)
		Juego.logro("cristal")
		anunciar_mini("+MAGIA", Color("#6ac0ff"), heroe)
	Juego.partida["recogidos"] = Juego.partida.get("recogidos", 0) + 1
	Sonido.tocar("vida" if r["tipo"] == "comida" else "cristal")
	_quitar_recogible(r)

func _quitar_recogible(r: Dictionary) -> void:
	recogibles.erase(r)
	if is_instance_valid(r["s"]):
		r["s"].queue_free()

## Texto pequeño que sube sobre la cabeza
func anunciar_mini(txt: String, color: Color, a) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	l.position = Vector2(a.p.x - 14, a.p.y - 62)
	l.z_index = 500
	mundo.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 14, 0.7)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.7)
	tw.tween_callback(l.queue_free)

## Cuenta las oleadas superadas (sin repetir si reintentas) y cada dos ofrece una mejora
func _contar_oleada() -> void:
	if not MEJORAS_ACTIVAS:
		return
	var hechas: Dictionary = Juego.partida.get("olas_hechas", {})
	if ola + 1 <= int(hechas.get(etapa, 0)):
		return
	hechas[etapa] = ola + 1
	Juego.partida["olas_hechas"] = hechas
	var total := 0
	for k in hechas:
		total += int(hechas[k])
	if total % 2 == 0:
		if ola + 1 >= olas.size():
			Juego.partida["mejora_pendiente"] = true  # se ofrece al empezar la siguiente etapa
		else:
			call_deferred("mostrar_mejoras")

## Pantalla para elegir una de tres mejoras de magia
func mostrar_mejoras() -> void:
	Juego.partida["mejora_pendiente"] = false
	var opciones: Array = Mundo.MEJORAS.filter(func(m): return Juego.mejora(m[0]) < m[3])
	opciones.shuffle()
	opciones = opciones.slice(0, 3)
	if opciones.is_empty():
		return
	Sonido.tocar("poder")
	var botones := []
	for m in opciones:
		var id: String = m[0]
		var nivel := Juego.mejora(id)
		var txt := "%s%s\n%s" % [m[1], "" if nivel == 0 else " (nivel %d)" % (nivel + 1), m[2]]
		botones.append([txt, func(): _elegir_mejora(id)])
	_panel("¡Tu magia crece!", "Elige una mejora para el resto de la historia", botones)
	if Juego.prueba:
		_elegir_mejora(opciones[randi() % opciones.size()][0])

func _elegir_mejora(id: String) -> void:
	var m: Dictionary = Juego.partida.get("mejoras", {})
	m[id] = int(m.get(id, 0)) + 1
	Juego.partida["mejoras"] = m
	Juego.logro("mejora")
	var total := 0
	for k in m:
		total += int(m[k])
	if total >= 5:
		Juego.logro("mejoras5")
	Sonido.tocar("logro")
	_cerrar_panel()
	if is_instance_valid(heroe):
		destello(heroe, Color(heroe.magia_info[3]))

## Prueba automática: ningún jefe puede terminar la etapa sin recibir daño
func _revisar_jefes() -> void:
	var esperados := 0
	for o in olas:
		for t in o["e"]:
			if t in Actor.JEFES:
				esperados += 1
	Juego.partida["jefes_revisados"] = Juego.partida.get("jefes_revisados", 0) + jefes_creados.size()
	if jefes_creados.size() != esperados:
		print("FALLO JEFE: etapa ", etapa, " esperaba ", esperados, " jefes y aparecieron ", jefes_creados.size())
		Juego.partida["fallos_jefe"] = Juego.partida.get("fallos_jefe", 0) + 1
	for j in jefes_creados:
		var a = j["actor"]
		var dano: float = j.get("dano", 0.0)
		var vivo := false
		if is_instance_valid(a):
			dano = a.dano_total
			vivo = not a.muerto and a.vida > 0
		if vivo or dano <= 0:
			print("FALLO JEFE: ", j["tipo"], " en etapa ", etapa, " vivo=", vivo, " daño recibido=", dano)
			Juego.partida["fallos_jefe"] = Juego.partida.get("fallos_jefe", 0) + 1

func _entrada_jefe(t: String) -> void:
	var nombre: String = NOMBRES_JEFE.get(t, "")
	if t == "rival":
		nombre = Juego.heroe["rival"]["nombre"] + " · tu rival"
	elif t == "villano":
		nombre = Juego.heroe["villano"]["nombre"] + " de " + Juego.heroe["villano"]["reino"]
	elif t in ["final", "final2"]:
		Juego.asegurar_traidor()
		nombre = Juego.heroe["traidor"]["nombre"] + (", " + Juego.heroe["traidor"]["puesto"] if t == "final" else ", la Línea Prohibida")
	var cartel := "¡JEFE!"
	if t == "capitan":
		cartel = "¡MINIJEFE!"
		nombre = "El Capitán de los Saqueadores"
	elif t == "prefecto":
		cartel = "¡MINIJEFE!"
		nombre = "El prefecto de último año"
	elif t == "campeon":
		var ya := jefes_creados.filter(func(j): return j["tipo"] == "campeon").size()
		nombre = ("Primer" if ya == 0 else "Segundo") + " campeón de " + Mundo.ESCUELAS[Juego.heroe["rival"]["escuela"]]["corto"]
	if not mini.is_empty():
		cartel = mini.get("cartel", "¡DUELO!")
	# v0.7.8: el cartel y el nombre los muestra la llegada, en las franjas de cine
	llegada_cartel = cartel
	llegada_nombre = nombre
	Sonido.musica(_musica_jefe())
	Sonido.repetir("alarma", 3, 0.9)
	shake = 0.4

## En las ruinas sigue sonando la canción del jugador también con el jefe
func _musica_jefe() -> String:
	if mini.has("musica_jefe"):
		return mini["musica_jefe"]
	return "ruinas" if Juego.MUSICA_ETAPA[etapa] == "ruinas" else "jefe"

func _nombre_jefe(a) -> String:
	match a.tipo:
		"rival": return Juego.heroe["rival"]["nombre"]
		"villano": return Juego.heroe["villano"]["nombre"]
	if a.nombre != "":
		return a.nombre
	return NOMBRES_JEFE.get(a.tipo, "El jefe")

func continue_jefe(t: String) -> void:
	# cae del cielo delante del héroe, lejos de los botones de la derecha
	var x_cae: float = min(cam + ancho_vista() - 120, heroe.p.x + 170) if is_instance_valid(heroe) else cam + ancho_vista() - 120
	jefe_activo = _crear(t, 1, Vector2(x_cae, 142))
	_ajustar_mini(jefe_activo)
	jefe_activo.dir = -1
	jefes_creados.append({"tipo": t, "actor": jefe_activo})
	_llegada(jefe_activo)

## La escena de llegada del jefe (v0.7.7): la pelea espera mientras se ve
func _llegada(a) -> void:
	if cine != null or not is_instance_valid(a):
		return
	cine = Llegada.new()
	cine.preparar(a, llegada_cartel, llegada_nombre if llegada_nombre != "" else _nombre_jefe(a))
	capa_ui.add_child(cine)
	Juego.partida["llegadas"] = Juego.partida.get("llegadas", 0) + 1
	cine.termino.connect(func():
		cine = null
		if is_instance_valid(a):
			a.z = 0.0
			a.actualizar_sprite())
	llegada_actor = a
	llegada_cayo = false

## v0.7.8 · La llegada pasa dentro del escenario: el jefe cae del cielo delante de ti,
## el suelo tiembla, y la pelea sigue en el mismo sitio, sin cambiar de pantalla.
var llegada_actor = null
var llegada_cayo := false
func _animar_llegada(delta: float) -> void:
	var a = llegada_actor
	var tt: float = cine.t
	if is_instance_valid(a):
		var caida: float = clamp(1.0 - tt / 0.55, 0.0, 1.0)
		a.z = 260.0 * caida * caida
		if tt >= 0.55 and not llegada_cayo:
			llegada_cayo = true
			var col: Color = cine.col
			onda(a.p, col, 60.0, 0.6, 0.35)
			onda(a.p, Color.WHITE, 30.0, 0.35, 0.35)
			for k in 14:
				_chispa(Vector2(a.p.x + (k - 7) * 9, a.p.y - 2), col)
			shake = 0.5
		a.actualizar_sprite()
	# el héroe y su compañero se giran hacia el jefe
	for o in actores:
		if is_instance_valid(o) and o.equipo == 0 and is_instance_valid(a):
			o.dir = 1 if a.p.x > o.p.x else -1
			o.actualizar_sprite()
	_actualizar_efectos(delta)
	_camara(delta)

## 0.8.1 · Prepara la entrada: los capítulos se entran caminando; tras un vuelo, en escoba
func _preparar_entrada() -> void:
	entrada = str(Juego.partida.get("entrada", ""))
	Juego.partida.erase("entrada")
	if entrada == "" and mini.is_empty():
		entrada = "camina"
	if entrada == "":
		return
	entrada_t = ENTRADA_DUR
	var k := 0
	for a in [heroe, aliado, mascota]:
		if a == null or not is_instance_valid(a):
			continue
		var hasta: Vector2 = a.p
		var desde := Vector2(hasta.x - 150.0 - k * 26.0, hasta.y)
		var esc: Node2D = null
		if entrada == "escoba" and a.tipo != "mascota":
			esc = _dibujo_escoba(a)
		entrantes.append([a, desde, hasta, esc])
		a.p = desde
		a.actualizar_sprite()
		k += 1
	if Juego.prueba:
		Juego.partida["entradas_" + entrada] = int(Juego.partida.get("entradas_" + entrada, 0)) + 1

## Una escoba sencilla debajo de los pies del personaje (palo y paja)
func _dibujo_escoba(a) -> Node2D:
	var n := Node2D.new()
	var palo := Line2D.new()
	palo.points = PackedVector2Array([Vector2(-11, 0), Vector2(11, -2)])
	palo.width = 2.0
	palo.default_color = Color("#8a5a30")
	n.add_child(palo)
	var paja := Polygon2D.new()
	paja.polygon = PackedVector2Array([Vector2(-11, -3), Vector2(-19, -5), Vector2(-19, 4), Vector2(-11, 2)])
	paja.color = Color("#d8b060")
	n.add_child(paja)
	a.add_child(n)
	return n

func _animar_entrada(delta: float) -> void:
	entrada_t = max(0.0, entrada_t - delta)
	var u: float = 1.0 - entrada_t / ENTRADA_DUR
	for e in entrantes:
		var a = e[0]
		if not is_instance_valid(a):
			continue
		var anda: float = clamp(u / 0.8, 0.0, 1.0)
		if entrada == "escoba":
			# baja planeando y se posa: la escoba desaparece en chispas al tocar el suelo
			var suave: float = 1.0 - pow(1.0 - anda, 2.0)
			a.p = e[1].lerp(e[2], suave)
			a.z = 70.0 * (1.0 - suave) + sin(u * 9.0) * 2.0 * (1.0 - anda)
			if e[3] != null and is_instance_valid(e[3]):
				e[3].position = Vector2(0, -round(a.z) * 1.0)
				e[3].rotation = -0.12 * (1.0 - anda)
				if anda >= 1.0:
					a.z = 0.0
					onda(a.p, Color("#ffe0a0"), 24.0, 0.35, 0.35)
					for k in 6:
						_chispa(a.p + Vector2(randf_range(-10, 10), -2), Color("#ffd65a"))
					Sonido.tocar("aterriza", 1.0)
					e[3].queue_free()
					e[3] = null
			if a.estado != "quieto":
				a._estado("quieto")
		else:
			a.p = e[1].lerp(e[2], anda)
			var quiere := "camina" if anda < 1.0 else "quieto"
			if a.estado != quiere:
				a._estado(quiere)
		a.dir = 1
		a.anim_t += delta
		a.actualizar_sprite()
	_actualizar_efectos(delta)
	_camara(delta)
	if entrada_t <= 0.0:
		for e in entrantes:
			if is_instance_valid(e[0]):
				e[0].p = e[2]
				e[0].z = 0.0
				e[0]._estado("quieto")
				e[0].actualizar_sprite()
				if e[3] != null and is_instance_valid(e[3]):
					e[3].queue_free()
		entrantes.clear()

## En las peleas cortas los enemigos tienen menos vida
func _ajustar_mini(a) -> void:
	if mini.is_empty():
		return
	a.vida_max *= float(mini.get("vida", 1.0))
	a.vida = a.vida_max

func _victoria() -> void:
	if estado == "victoria":
		return
	estado = "victoria"
	cola_spawn.clear()
	if not mini.is_empty():
		if Juego.prueba:
			_revisar_jefes()
		heroe.piel_t = min(heroe.piel_t, 0.01)
		if heroe.vida > 0:
			heroe._estado("victoria")
		if huida:
			# la persecución: el encapuchado escapa, pero lo hiciste retroceder
			anunciar("¡HUYÓ!", "Lo heriste... pero escapó otra vez", Color("#c080ff"), 1.8)
			Sonido.tocar("logro")
			get_tree().create_timer(2.4 if not Juego.prueba else 0.1).timeout.connect(func(): terminada.emit("ganada"))
			return
		Juego.partida["duelos_ganados"] = Juego.partida.get("duelos_ganados", 0) + 1
		if Juego.partida["duelos_ganados"] >= 3:
			Juego.logro("pendenciero")
		anunciar("¡GANASTE!", "", Color("#ffe14a"), 1.4)
		Sonido.tocar("logro")
		get_tree().create_timer(1.8 if not Juego.prueba else 0.1).timeout.connect(func(): terminada.emit("ganada"))
		return
	if Juego.prueba:
		_revisar_jefes()
	heroe.piel_t = min(heroe.piel_t, 0.01)
	if heroe.vida > 0:
		heroe._estado("victoria")
	if not heroe.uso_magia:
		Juego.logro("solo_punos")
	if not heroe.recibio_dano:
		Juego.logro("intocable")
	if heroe.vida > 0 and heroe.vida < heroe.vida_max * 0.1:
		Juego.logro("pelo")
	if etapa == 0 and tiempo < 120:
		Juego.logro("rapido")
	anunciar("¡ETAPA SUPERADA!", "", Color("#ffe14a"), 1.8)
	Sonido.parar_musica()
	Sonido.tocar("logro")
	get_tree().create_timer(2.6 if not Juego.prueba else 0.1).timeout.connect(func(): terminada.emit("ganada"))

# ---------------------------------------------------------
# Combate
# ---------------------------------------------------------
func rivales_de(a) -> Array:
	return actores.filter(func(o): return is_instance_valid(o) and o.equipo != a.equipo and o.puede_ser_golpeado())

## Prueba automática: el héroe nunca debe quedarse pintado ni quemarse más de 2 segundos
func _revisar_estado_heroe() -> void:
	if heroe == null or not is_instance_valid(heroe) or heroe.vida <= 0:
		return
	var p: Dictionary = Juego.partida
	p["muestras_color"] = p.get("muestras_color", 0) + 1
	if heroe.quemado > 2.01 or heroe.aturdido > 0.51:
		p["fallos_quema"] = p.get("fallos_quema", 0) + 1
	var limpio: bool = heroe.quemado <= 0 and heroe.congelado <= 0 and heroe.aturdido <= 0 and heroe.piel_t <= 0 and heroe.invuln <= 0 and heroe.destello <= 0
	if limpio and heroe.sprite.modulate != Color.WHITE:
		p["fallos_color"] = p.get("fallos_color", 0) + 1

## Si golpeas a un jefe que está en el suelo o levantándose, sale "¡INMUNE!" sobre él
func _avisar_inmune(a, alc: float) -> void:
	if t_inmune > 0:
		return
	for o in actores:
		if not is_instance_valid(o) or o.equipo == a.equipo or not o.jefe or not o.vivo() or o.puede_ser_golpeado() and o.invuln <= 0:
			continue
		var dx: float = (o.p.x - a.p.x) * a.dir
		if dx > -6 and dx < alc + 6 and abs(o.p.y - a.p.y) <= 9:
			anunciar_mini("¡INMUNE!", Color("#ffe080"), o)
			Sonido.tocar("inmune")
			t_inmune = 0.6
			return

## ¿Puede este enemigo lanzar magia ahora? Los jefes siempre; los demás, de uno en uno.
func magia_libre(a) -> bool:
	if a.jefe:
		return true
	if t_magia_enemiga > 0:
		return false
	t_magia_enemiga = [2.4, 1.5, 0.9][Juego.dificultad()]
	return true

## Una llamita que sube y se apaga (quemadura)
func llamita(pos: Vector2) -> void:
	_chispa(pos, Color("#ff9a3a").lerp(Color("#ffe060"), randf()), 0.9)

func golpear(a, alc: float, dano: float, retroceso: float, derriba: bool, excluir: Array = []) -> Array:
	var hits := []
	if a == heroe:
		_golpear_objetos(a.p, a.dir, alc, dano)
		_avisar_inmune(a, alc)
	for o in rivales_de(a):
		if o in excluir:
			continue
		var dx: float = (o.p.x - a.p.x) * a.dir
		if dx < -6 or dx > alc + 6:
			continue
		if abs(o.p.y - a.p.y) > 9:
			continue
		if abs(o.z - a.z) > 24:
			continue
		o.recibir(dano, a.dir, retroceso, derriba, a)
		hits.append(o)
		_chispa(Vector2(o.p.x - a.dir * 4, o.p.y - 16 - o.z), Color.WHITE)
	if not hits.is_empty():
		Sonido.tocar("golpe_fuerte" if derriba else "golpe", randf_range(0.9, 1.1))
		hitstop = 0.08 if derriba else 0.045
		if derriba:
			shake = 0.15
		if a == heroe:
			heroe.racha += hits.size()
			if heroe.racha >= 10:
				Juego.logro("racha")
			if heroe.racha >= 25:
				Juego.logro("racha25")
		elif hits.has(heroe):
			Sonido.tocar("dano")
	return hits

func cerca(a, rx: float, ry: float) -> Array:
	return rivales_de(a).filter(func(o): return abs(o.p.x - a.p.x) <= rx and abs(o.p.y - a.p.y) <= ry)

func objetivo_para(a):
	var mejor = null
	var md := INF
	for o in actores:
		if not is_instance_valid(o) or o.equipo == a.equipo or o.vida <= 0 or o.muerto:
			continue
		if a.equipo == 0 and (o.p.x < cam - 10 or o.p.x > cam + ancho_vista() + 10):
			continue
		var d: float = abs(o.p.x - a.p.x) + abs(o.p.y - a.p.y) * 2
		if o == heroe:
			d *= 0.7
		if d < md:
			md = d
			mejor = o
	return mejor

## Solo dos enemigos atacan a la vez (los demás rodean y esperan)
func turno_ataque(a) -> bool:
	if a.equipo == 0 or a.jefe:
		return true
	for k in turnos.keys():
		if not is_instance_valid(k) or k.muerto or turnos[k] < tiempo:
			turnos.erase(k)
	if turnos.has(a):
		return true
	# cuántos enemigos pueden atacarte a la vez (Fácil 1, Normal 2, Difícil 3)
	if turnos.size() < [1, 2, 3][Juego.dificultad()]:
		turnos[a] = tiempo + randf_range(1.8, 3.0)
		return true
	return false

## Lanza un hechizo desde la punta de la varita.
## magia: nombre de la magia (decide la forma) · pot: fuerza (1 línea 0.6, 2 líneas 1.0, 3 líneas 1.6)
func disparar(a, color: Color, dano: float, efecto: String, tam: int, oy: float = 0.0, magia: String = "", pot: float = 1.0) -> void:
	var s := Sprite2D.new()
	var forma: String = Arte.forma_de(magia)
	var u := int(round(max(4, tam / 2) * (0.8 + pot * 0.3)))
	s.texture = Arte.proyectil(forma, color, u, 0)
	s.flip_h = a.dir < 0
	mundo.add_child(s)
	# halo de luz detrás del hechizo, que late
	var halo := Sprite2D.new()
	halo.texture = Arte.orbe(color, 16)
	halo.modulate = Color(1, 1, 1, 0.45)
	halo.show_behind_parent = true
	halo.scale = Vector2.ONE * (0.6 + pot * 0.35) * (u / 6.0)
	s.add_child(halo)
	onda(Vector2(a.p.x + a.dir * 24, a.p.y - a.z - 27), color.lightened(0.3), 9 + pot * 4, 0.22, 1.0)
	var perfora := 3 if efecto == "rebota" else (99 if efecto == "atraviesa" else 1)
	if pot >= 1.5:
		perfora += 1
	var es_heroe: bool = a == heroe
	var veloz: float = 1.0 + (0.3 * Juego.mejora("rapido") if es_heroe else 0.0)
	var pr := {"s": s, "p": Vector2(a.p.x + a.dir * 22, a.p.y), "z": 24.0, "vx": a.dir * (180.0 + pot * 30.0) * veloz,
		"vy": oy * 3.0, "dano": dano, "efecto": efecto, "equipo": a.equipo, "vida": 1.6 * veloz, "heroe": es_heroe,
		"golpeados": [], "dueno": weakref(a), "color": color, "perfora": perfora,
		"forma": forma, "u": u, "pot": pot, "t": 0.0, "halo": halo, "halo_base": halo.scale}
	proyectiles.append(pr)

## Destello en la varita y círculo mágico al lanzar
func lanzamiento(a, color: Color) -> void:
	var punta := Vector2(a.p.x + a.dir * 24, a.p.y - a.z - 27)
	var c := Sprite2D.new()
	c.texture = Arte.circulo_magico(color)
	c.position = punta
	c.z_index = 401
	c.scale = Vector2(0.3, 0.3)
	mundo.add_child(c)
	efectos.append({"s": c, "t": 0.0, "tipo": "circulo"})
	for k in 6:
		var ang := k * TAU / 6.0
		_chispa(punta + Vector2(cos(ang), sin(ang)) * 7, color.lightened(0.3), 0.6)
	destellar(color, 0.12)

func _actualizar_proyectiles(delta: float) -> void:
	for pr in proyectiles.duplicate():
		pr["vida"] -= delta
		pr["p"].x += pr["vx"] * delta
		pr["p"].y += pr["vy"] * delta
		var s: Sprite2D = pr["s"]
		s.position = Vector2(pr["p"].x, pr["p"].y - pr["z"])
		s.z_index = int(pr["p"].y) + 1
		pr["t"] += delta
		if pr["forma"] in Arte.FORMAS_GIRAN:
			s.rotation += delta * 8 * sign(pr["vx"])
		s.texture = Arte.proyectil(pr["forma"], pr["color"], pr["u"], int(pr["t"] / 0.08) % 4)
		# el hechizo late, y aparece con un pequeño estirón
		var crece: float = min(1.0, pr["t"] / 0.08)
		var latido := 1.0 + 0.12 * sin(pr["t"] * 30.0)
		s.scale = Vector2(crece * latido, crece / latido)
		pr["halo"].scale = pr["halo_base"] * (1.0 + 0.25 * sin(pr["t"] * 18.0))
		if randf() < 0.35 + pr["pot"] * 0.2:
			var atras := Vector2(-sign(pr["vx"]) * pr["u"] * 1.5, randf_range(-3, 3))
			_chispa(s.position + atras, pr["color"].lightened(randf() * 0.4), 0.35 + pr["pot"] * 0.15)
		if pr.get("heroe", false):
			for ob in objetos.duplicate():
				if abs(ob["p"].x - pr["p"].x) < 10 and abs(ob["p"].y - pr["p"].y) < 10:
					_danar_objeto(ob, pr["dano"])
		for o in actores:
			if not is_instance_valid(o) or o.equipo == pr["equipo"] or not o.puede_ser_golpeado() or o in pr["golpeados"]:
				continue
			if abs(o.p.x - pr["p"].x) < 10 and abs(o.p.y - pr["p"].y) < 9 and o.z < 30:
				_impacto(pr, o)
				if pr["perfora"] <= 0:
					break
		if pr["vida"] <= 0 or pr["perfora"] <= 0 or pr["p"].x < cam - 30 or pr["p"].x > cam + ancho_vista() + 30:
			proyectiles.erase(pr)
			s.queue_free()

func _impacto(pr: Dictionary, o) -> void:
	pr["golpeados"].append(o)
	pr["perfora"] -= 1
	var dueno = pr["dueno"].get_ref()
	var dir: float = sign(pr["vx"])
	var vida_antes: float = o.vida
	o.recibir(pr["dano"], dir, 40 if pr["efecto"] != "empuja" else 140, pr["efecto"] == "empuja", dueno)
	var pot: float = pr.get("pot", 1.0)
	# si el golpe no hizo daño (escudo, voltereta, aliado) la magia no deja efectos
	var bloqueado: bool = o.vida >= vida_antes and o.vida > 0
	_impacto_magico(Vector2(o.p.x, o.p.y - 16 - o.z), pr["color"], pr["efecto"], pot)
	Sonido.tocar("golpe", 1.3)
	if pr.get("heroe", false):
		pot *= 1.0 + 0.4 * Juego.mejora("duracion")
		if Juego.mejora("vampiro") > 0 and is_instance_valid(heroe):
			heroe.vida = min(heroe.vida_max, heroe.vida + 2.0 * Juego.mejora("vampiro"))
		if Juego.mejora("estalla") > 0 and pr["efecto"] != "estalla":
			for x in cerca(o, 30, 14):
				if x != o:
					x.recibir(pr["dano"] * 0.5, dir, 60, false, dueno)
			_estallido(o.p, pr["color"])
	if bloqueado:
		return
	# en el héroe los efectos duran poco, para que no se sienta injusto
	var es_heroe: bool = o.tipo == "heroe"
	match pr["efecto"]:
		"congela": o.congelado = min(1.6 * pot, 0.8) if es_heroe else 1.6 * pot
		"atrapa": o.congelado = min(1.0 * pot, 0.6) if es_heroe else 1.0 * pot
		"aturde": o.aturdido = min(1.2 * pot, 0.5) if es_heroe else 1.2 * pot
		"quema": o.quemado = min(3.0 * pot, 2.0) if es_heroe else 3.0 * pot
		"roba":
			if dueno != null and is_instance_valid(dueno):
				dueno.vida = min(dueno.vida_max, dueno.vida + pr["dano"] * 0.4)
		"estalla":
			for x in cerca(o, 34, 16):
				if x != o:
					x.recibir(pr["dano"] * 0.7, dir, 80, true, dueno)
			_estallido(o.p, pr["color"])

# ---------------------------------------------------------
# Poderes
# ---------------------------------------------------------
## Pisotón: golpe al caer desde el aire que derriba a los de alrededor
func pisoton(h) -> void:
	shake = 0.2
	Sonido.tocar("golpe", 0.7)
	for x in cerca(h, 28, 12):
		x.recibir(h.dano * 1.5, sign(x.p.x - h.p.x), 90, true, h)
	_estallido(h.p, Color("#e8d9a8"))

func golpe_escuela(h) -> void:
	var e: String = Juego.heroe["escuela"]
	Sonido.tocar("poder")
	match e:
		"":
			anunciar("PUÑO DEL PUEBLO", "Todo lo que aprendiste en las calles, en un solo golpe.", Mundo.ESCUELAS[""]["claro"], 1.2)
			for o in cerca(h, 70, 30):
				o.recibir(h.dano * 1.6, sign(o.p.x - h.p.x), 140, true, h)
				_chispa(Vector2(o.p.x, o.p.y - 20), Mundo.ESCUELAS[""]["claro"])
		"E":
			anunciar("ALA DE EASTON", "Te curas y empujas a todos con una ráfaga de plumas.", Mundo.ESCUELAS["E"]["claro"], 1.2)
			h.vida = min(h.vida_max, h.vida + 25)
			for o in cerca(h, 70, 30):
				o.recibir(h.dano * 1.3, sign(o.p.x - h.p.x), 120, true, h)
			_estallido(h.p, Mundo.ESCUELAS["E"]["claro"])
		"W":
			anunciar("COLMILLO DE WALKIS", "Una embestida feroz que atraviesa a todos.", Mundo.ESCUELAS["W"]["claro"], 1.2)
			for k in 8:
				_chispa(Vector2(h.p.x + h.dir * k * 9, h.p.y - 14), Mundo.ESCUELAS["W"]["color"])
			for o in rivales_de(h):
				var dx: float = (o.p.x - h.p.x) * h.dir
				if dx > -5 and dx < 80 and abs(o.p.y - h.p.y) < 14:
					o.recibir(h.dano * 2.5, h.dir, 140, true, h)
			h.p.x += h.dir * 70
		_:
			anunciar("ALETA DE SAINT ARS", "Una estrategia perfecta: todos los enemigos quedan aturdidos.", Mundo.ESCUELAS["S"]["claro"], 1.2)
			for o in rivales_de(h):
				o.recibir(h.dano, 0, 0, false, h)
				o.aturdido = 2.5
				_chispa(Vector2(o.p.x, o.p.y - 30), Mundo.ESCUELAS["S"]["color"])
	destellar(Color.WHITE, 0.4)
	hitstop = 0.15

## v0.7.9 · El villano final también usa Segunda Piel e INVOCAR
func villano_poder(v, que: String) -> void:
	var col: Color = Color(v.adorno)
	if que == "piel":
		anunciar("¡SEGUNDA PIEL!", "%s se envuelve en magia prohibida" % Juego.heroe["traidor"]["nombre"], col, 1.6)
		destellar(col, 0.6)
		Sonido.tocar("poder", 0.6)
		_estallido(v.p, col)
		shake = 0.4
	else:
		anunciar("¡INVOCAR!", "La Magic Cane que nadie bendijo despierta", col, 1.8)
		destellar(col, 0.9)
		Sonido.tocar("poder", 0.45)
		Sonido.repetir("campana", 3, 0.4, 0.6)
		shake = 0.7
		pausa_t = 0.6
		# una fila de sellos cruza todo el suelo, de un lado a otro
		# deja un hueco seguro (al azar) para que se pueda esquivar
		var hueco: int = randi() % 7 + 1
		for k in 9:
			if k == hueco or k == hueco + 1:
				continue
			var x: float = cam + 30 + k * (ancho_vista() - 60) / 8.0
			for fila in 2:
				zona(v, Vector2(x, 128 + fila * 30), 24.0, 1.2 + k * 0.12, v.dano * 0.7, "derriba", col, "sello")

func anunciar_poder(titulo: String, nombre: String, desc: String, color: Color) -> void:
	anunciar(titulo, nombre + "\n" + desc, color, 1.8)
	destellar(color, 0.8)
	Sonido.tocar("poder")
	pausa_t = 0.7
	_estallido(heroe.p, color)

func coronacion(h) -> void:
	var v: Array = Mundo.VARAS[Juego.heroe["vara"]]
	var color := Color(v[6])
	anunciar("CORONACIÓN", "%s\n%s" % [v[3], v[4]], color, 2.0)
	Sonido.tocar("poder", 0.8)
	destellar(color, 0.9)
	pausa_t = 1.6
	var d := Sprite2D.new()
	d.texture = Arte.deidad(color)
	d.position = Vector2(cam + ancho_vista() / 2.0, 70)
	d.z_index = 500
	d.scale = Vector2(0.2, 0.2)
	d.modulate.a = 0
	mundo.add_child(d)
	var tw := create_tween()
	tw.tween_property(d, "scale", Vector2(1.6, 1.6), 0.6).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(d, "modulate:a", 1.0, 0.4)
	tw.tween_interval(0.7)
	tw.tween_callback(func(): _efecto_coronacion(h, v[5], color))
	tw.tween_property(d, "modulate:a", 0.0, 0.6)
	tw.tween_callback(d.queue_free)

func _efecto_coronacion(h, efecto: String, color: Color) -> void:
	destellar(Color.WHITE, 1.0)
	shake = 0.6
	for o in rivales_de(h):
		if o.p.x < cam - 10 or o.p.x > cam + ancho_vista() + 10:
			continue
		var cant := 70.0
		if efecto == "dano":
			cant = 110.0
		if efecto == "remata" and o.vida < o.vida_max * 0.4:
			cant = o.vida + 1
		o.recibir(cant, sign(o.p.x - h.p.x), 150 if efecto == "empuja" else 60, true, h)
		if efecto == "congela":
			o.congelado = 5.0
		_estallido(o.p, color)
	match efecto:
		"cura":
			h.vida = h.vida_max
		"escudo":
			escudo_t = 8.0

func onda_suelo(g) -> void:
	shake = 0.35
	Sonido.tocar("golpe", 0.5)
	if str(g.tipo).begins_with("mano") or g.tipo == "caudillo":
		Sonido.tocar("retumbo", 1.0)
	var col_onda := Color("#b060ff") if str(g.tipo).begins_with("mano") else Color("#c0b090")
	for k in (16 if g.tipo == "mano1b" else 10):
		_chispa(Vector2(g.p.x + (k - 5) * 12, g.p.y - 2), col_onda)
	for o in rivales_de(g):
		if o.z < 4 and abs(o.p.x - g.p.x) < 90:
			o.recibir(g.dano, sign(o.p.x - g.p.x), 70, true, g)

func destello(a, color: Color) -> void:
	for k in 5:
		_chispa(a.p + Vector2(randf_range(-10, 10), randf_range(-30, 0)), color)

func invocar_secuaces(v, tipo_secuaz: String = "maton") -> void:
	if mini.get("solo", false):
		return  # uno contra uno: aquí nadie puede llamar ayuda
	var quien: String = v.nombre if v.nombre != "" else "El jefe"
	anunciar("", "¡%s llama a sus secuaces!" % quien, Color("#ff6080"), 1.2)
	for k in 2:
		var x := cam + ancho_vista() + 20 if k == 0 else cam - 20
		_crear(tipo_secuaz, 1, Vector2(x, randf_range(120, 166)))

## Remate cinematográfico: detiene la pelea, muestra la escena y al
## terminar (o al saltarla) ejecuta "despues".
func remate(h, rival, color: Color, nombre: String, despues: Callable = Callable(), modo: String = "jefe") -> void:
	if cine != null or not is_instance_valid(h):
		if despues.is_valid():
			despues.call()
		return
	if rival == null:
		rival = _rival_cercano(h)
	cine = Cinematica.new()
	cine.preparar(h, rival, color, nombre, modo)
	capa_ui.add_child(cine)
	Juego.partida["remates"] = Juego.partida.get("remates", 0) + 1
	cine.termino.connect(func():
		cine = null
		if despues.is_valid():
			despues.call())

## El rayo de luz del final de la escena de Segunda Piel: hace daño de verdad
## a todos los enemigos que estén delante del héroe, en su misma franja.
func rayo_remate(h, color: Color) -> void:
	if not is_instance_valid(h):
		return
	# Apunta al enemigo más cercano, aunque esté más arriba o más abajo en la calle
	var objetivo = _rival_cercano(h)
	var origen := Vector2(h.p.x, h.p.y)
	var direccion := Vector2(h.dir, 0)
	if objetivo != null and is_instance_valid(objetivo):
		if abs(objetivo.p.x - h.p.x) > 2:
			h.dir = int(sign(objetivo.p.x - h.p.x))
		direccion = Vector2(objetivo.p.x - h.p.x, objetivo.p.y - h.p.y)
		if abs(direccion.x) < 30:
			direccion.x = h.dir * 30.0
		direccion = direccion.normalized()
	var fin_x: float = cam + ancho_vista() + 20 if h.dir > 0 else cam - 20
	var largo_rayo: float = max(abs(fin_x - h.p.x) / max(abs(direccion.x), 0.3), 60.0)
	var fin := origen + direccion * largo_rayo
	var rayo = preload("res://scripts/rayo.gd").new()
	rayo.desde = origen + direccion * 12 + Vector2(0, -20)
	rayo.hasta = fin + Vector2(0, -20)
	rayo.ancho = 14.0
	rayo.col = color
	rayo.dur = 0.65
	rayo.z_index = 400
	mundo.add_child(rayo)
	destellar(color, 0.6)
	shake = 0.4
	Sonido.tocar("magia", 0.5)
	var dano: float = h.dano * 6.0 * h.potencia_magia()
	var golpes_antes: int = Juego.partida.get("rayo_golpes", 0)
	# Todos los enemigos vivos, también los que están en el suelo (rivales_de los dejaría fuera)
	for o in actores.filter(func(x): return is_instance_valid(x) and x.equipo != h.equipo and x.vivo()):
		var punto := Vector2(o.p.x, o.p.y)
		var cerca: Vector2 = Geometry2D.get_closest_point_to_segment(punto, origen, fin)
		if punto.distance_to(cerca) < 30:
			# El rayo atraviesa la protección de quien está en el suelo o levantándose
			o.invuln = 0.0
			if o.estado == "caido":
				o._estado("levanta")
			if not o.puede_ser_golpeado():
				continue   # p. ej. el encapuchado justo mientras se teletransporta: el rayo lo atraviesa
			var antes: float = o.vida
			o.recibir(dano, h.dir, 160, true, h)
			# el encapuchado no baja de cierta vida (al llegar ahí huye): eso no es un fallo del rayo
			if o.vida >= antes and o.tipo != "traidor":
				Juego.partida["rayo_fallos"] = Juego.partida.get("rayo_fallos", 0) + 1
			_estallido(o.p, color)
			Juego.partida["rayo_golpes"] = Juego.partida.get("rayo_golpes", 0) + 1
	Juego.partida["rayos"] = Juego.partida.get("rayos", 0) + 1
	if objetivo != null and is_instance_valid(objetivo) and objetivo.vivo() and Juego.partida.get("rayo_golpes", 0) == golpes_antes and abs(objetivo.p.x - h.p.x) < ancho_vista():
		Juego.partida["rayo_vacio"] = Juego.partida.get("rayo_vacio", 0) + 1
	for k in 10:
		_chispa(origen + direccion * (k * largo_rayo / 10.0) + Vector2(0, -18), color)

## Avisa una vez cuando la Coronación (INVOCAR) está lista
func _avisar_despertar() -> void:
	var listo: bool = is_instance_valid(heroe) and heroe.especial_listo() == "coronacion"
	if listo and not aviso_despertar:
		var v: Array = Mundo.VARAS[Juego.heroe["vara"]]
		anunciar("¡INVOCAR!", "Toca INVOCAR para llamar a " + v[1], Color(v[6]), 1.4)
		Sonido.tocar("logro", 1.2)
	aviso_despertar = listo

func _rival_cercano(h):
	if jefe_activo != null and is_instance_valid(jefe_activo) and not jefe_activo.muerto:
		return jefe_activo
	var mejor = null
	for o in _enemigos_vivos():
		if mejor == null or abs(o.p.x - h.p.x) < abs(mejor.p.x - h.p.x):
			mejor = o
	return mejor

func enemigo_vencido(a) -> void:
	if a.jefe and is_instance_valid(heroe) and heroe.vida > 0:
		var c := Color(heroe.magia_info[3]) if not heroe.magia_info.is_empty() else Color.WHITE
		remate(heroe, a, c, "¡" + _nombre_jefe(a) + " ha caído!", Callable(), "villano" if a.tipo == "villano" else "jefe")
	Sonido.tocar("ko")
	if not a.jefe and randf() < 0.12:
		soltar("comida" if randf() < 0.5 else "cristal", a.p)
	Juego.registrar_ko()
	if a.tipo == "libro":
		Juego.datos["libros"] = Juego.datos.get("libros", 0) + 1
		if Juego.datos["libros"] >= 10:
			Juego.logro("libros10")
	if a.tipo == "muneco":
		Juego.datos["munecos"] = Juego.datos.get("munecos", 0) + 1
		if Juego.datos["munecos"] >= 10:
			Juego.logro("muneco10")
	if a.jefe:
		if mini.is_empty():
			match a.tipo:
				"golem": Juego.logro("golem")
				"rival": Juego.logro("rival")
				"villano": Juego.logro("villano")
				"capitan": Juego.logro("capitan")
				"prefecto": Juego.logro("prefecto")
				"mercader": Juego.logro("mercader")
				"guardian": Juego.logro("tinta")
				"caudillo": Juego.logro("caudillo")
				"mano1b": Juego.logro("mano1")
				"mano2b": Juego.logro("mano2")
				"final2": Juego.logro("final")
		if a == jefe_activo:
			jefe_activo = null
		for j in jefes_creados:
			if j["actor"] == a:
				j["dano"] = a.dano_total
		var otros_jefes := _enemigos_vivos().filter(func(o): return o != a and o.jefe)
		if otros_jefes.is_empty():
			for o in _enemigos_vivos():
				if o != a:
					o.recibir(999, sign(o.p.x - a.p.x), 100, true, heroe)
		elif jefe_activo == null:
			jefe_activo = otros_jefes[0]

## El encapuchado huye cuando lo hieres lo bastante: se va en un destello y la pelea termina
var huida := false
func traidor_huye(a) -> void:
	if huida or estado in ["victoria", "caido"]:
		return
	huida = true
	destello(a, Color("#a040ff"))
	shake = 0.6
	Sonido.tocar("poder", 0.7)
	a.muerto = true
	a.visible = false
	for o in _enemigos_vivos():
		if o != a:
			o.recibir(999, sign(o.p.x - a.p.x), 100, true, heroe)
	_victoria()

func heroe_caido() -> void:
	if estado == "caido" or estado == "victoria":
		return
	estado = "caido"
	if not mini.is_empty():
		# perder una pelea corta no te obliga a repetirla: la historia sigue
		Sonido.tocar("ko", 0.6)
		anunciar("PERDISTE", "La historia sigue...", Color("#ff8080"), 1.6)
		get_tree().create_timer(2.0 if not Juego.prueba else 0.05).timeout.connect(func(): terminada.emit("perdida"))
		return
	Juego.partida["caidas"] = Juego.partida.get("caidas", 0) + 1
	if Juego.partida["caidas"] >= 5:
		Juego.logro("terco")
	Sonido.tocar("ko", 0.6)
	get_tree().create_timer(1.4 if not Juego.prueba else 0.05).timeout.connect(_mostrar_caida)

func _revisar_despertar() -> void:
	if despertado or etapa != 2 or jefe_activo == null or jefe_activo.tipo != "villano":
		return
	var h: Dictionary = Juego.heroe
	if h["lineas"] != 2 or not h["destino3"]:
		return
	if heroe.vida <= 0 or heroe.vida > heroe.vida_max * 0.25:
		return
	despertado = true
	h["lineas"] = 3
	h["vara"] = randi() % Mundo.VARAS.size()
	h["desperto"] = true
	h["invocar_ok"] = true
	heroe._poner_vara()
	Juego.logro("despertar")
	Juego.logro("vara")
	destellar(Color.WHITE, 1.0)
	Sonido.tocar("poder")
	_mostrar_dialogo(Historia.despertar(), func():
		heroe.vida = min(heroe.vida_max, heroe.vida + heroe.vida_max * 0.5)
		heroe.linea = 100
		heroe.invuln = 1.5)

# ---------------------------------------------------------
# Efectos visuales
# ---------------------------------------------------------
## 0.8.8 · Nubecitas de polvo a los pies: al correr, al caer de un salto y al ser derribado
class Polvo extends Node2D:
	var t := 0.0
	var dur := 0.45
	var dir := 0.0
	var fuerza := 1.0
	var color := Color(0.85, 0.8, 0.7)
	var bolas: Array = []
	func _ready() -> void:
		for k in int(3 * fuerza) + 1:
			bolas.append([Vector2(randf_range(-6, 6) * fuerza, randf_range(-1, 1)),
				Vector2(randf_range(-22, 22) * fuerza - dir * 16.0, randf_range(-14, -4)), randf_range(1.8, 3.2) * (0.7 + fuerza * 0.3)])
	func _process(d: float) -> void:
		t += d
		if t >= dur:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		var k: float = t / dur
		for b in bolas:
			draw_circle(b[0] + b[1] * t, b[2] * (1.0 + k * 1.3), Color(color, 0.5 * (1.0 - k)))

## 0.8.8 · El clima de cada escenario, por encima de todo: hojas, nieve, llovizna, ceniza,
## pétalos, paja, polvo de viento, motas de luz o chispas moradas
class Clima extends Node2D:
	var tipo := ""
	var parts: Array = []
	var t := 0.0
	func _ready() -> void:
		var n: int = {"hojas": 22, "nieve": 60, "llovizna": 70, "ceniza": 45, "petalos": 26, "paja": 30, "viento": 26, "motas": 30, "chispas": 30, "luciernagas": 18}.get(tipo, 0)
		for k in n:
			parts.append(_nueva(true))
	func _nueva(al_azar: bool) -> Dictionary:
		var q := {"x": randf_range(0, 340), "y": randf_range(-10, 190) if al_azar else -8.0, "f": randf() * TAU, "s": randf_range(0.6, 1.4)}
		match tipo:
			"hojas":
				q["v"] = Vector2(randf_range(-10, 4), randf_range(14, 24)); q["c"] = [Color("#7aa040"), Color("#c8902a"), Color("#a85a2a")][randi() % 3]
			"nieve":
				q["v"] = Vector2(randf_range(-6, 4), randf_range(14, 30)); q["c"] = Color(1, 1, 1, 0.85)
			"llovizna":
				q["v"] = Vector2(-30, randf_range(150, 190)); q["c"] = Color(0.85, 0.92, 1.0, 0.35)
			"ceniza":
				q["v"] = Vector2(randf_range(-8, 8), randf_range(6, 14)); q["c"] = Color("#8a8484") if randf() < 0.7 else Color("#ff9040")
				if q["c"] == Color("#ff9040"):
					q["v"] = Vector2(randf_range(-6, 6), randf_range(-22, -10))
					if not al_azar:
						q["y"] = 190.0
			"petalos":
				q["v"] = Vector2(randf_range(-16, -6), randf_range(10, 18)); q["c"] = Color("#ff70c0") if randf() < 0.6 else Color("#ffffff")
			"paja":
				q["v"] = Vector2(randf_range(-26, -14), randf_range(-2, 4)); q["c"] = Color("#f4dc80")
				if not al_azar:
					q["x"] = 330.0
					q["y"] = randf_range(40, 170)
			"viento":
				q["v"] = Vector2(randf_range(-90, -60), randf_range(-2, 2)); q["c"] = Color(0.9, 0.85, 0.75, 0.35)
				if not al_azar:
					q["x"] = 340.0
					q["y"] = randf_range(60, 175)
			"motas":
				q["v"] = Vector2(randf_range(-3, 3), randf_range(-5, -1)); q["c"] = Color(1.0, 0.92, 0.7, 0.6)
				if not al_azar:
					q["y"] = 185.0
			"chispas":
				q["v"] = Vector2(randf_range(-4, 4), randf_range(-16, -6)); q["c"] = Color(0.75, 0.45, 1.0, 0.8)
				if not al_azar:
					q["y"] = 185.0
			"luciernagas":
				q["v"] = Vector2(randf_range(-4, 4), randf_range(-3, 3)); q["c"] = Color(1.0, 0.95, 0.5, 0.9)
		return q
	func _process(d: float) -> void:
		t += d
		for i in parts.size():
			var q: Dictionary = parts[i]
			var v: Vector2 = q["v"]
			q["x"] += (v.x + sin(t * 1.6 + q["f"]) * (8.0 if tipo in ["hojas", "nieve", "petalos", "luciernagas"] else 0.0)) * d
			q["y"] += v.y * d
			if q["y"] > 195 or q["y"] < -14 or q["x"] < -20 or q["x"] > 350:
				parts[i] = _nueva(false)
		queue_redraw()
	func _draw() -> void:
		for q in parts:
			var p := Vector2(q["x"], q["y"])
			var c: Color = q["c"]
			match tipo:
				"llovizna":
					draw_line(p, p + Vector2(-1.5, 6), c, 1.0)
				"viento":
					draw_line(p, p + Vector2(10 * q["s"], 0), c, 1.0)
				"hojas", "petalos":
					var a: float = sin(t * 3.0 + q["f"])
					draw_rect(Rect2(p, Vector2(2.0 + abs(a), 1.5)), c)
				"luciernagas", "motas", "chispas":
					var brillo: float = 0.5 + 0.5 * sin(t * 4.0 + q["f"])
					draw_circle(p, 0.8 + brillo * 0.5, Color(c, c.a * brillo))
				_:
					draw_rect(Rect2(p, Vector2(1, 1) * (1.0 if q["s"] < 1.0 else 2.0)), c)

## El tipo de clima que toca en cada escenario
func _tipo_clima() -> String:
	var reino: String = str(Juego.heroe.get("villano", {}).get("reino", ""))
	match int(fondo.etapa):
		0:
			return "luciernagas"
		2:
			return {"Valderach": "nieve", "Isla Brumosa": "llovizna", "Cenizal": "ceniza", "Mareluz": "petalos", "Aurenmark": "paja"}.get(reino, "ceniza")
		4:
			return {"W": "viento", "S": "petalos"}.get(str(Juego.heroe.get("escuela", "E")), "hojas")
		6, 12:
			return "motas"
		8:
			return "viento"
		10:
			return "chispas"
	return ""

## El color del polvo según el suelo de cada escenario
func _color_polvo() -> Color:
	var reino: String = str(Juego.heroe.get("villano", {}).get("reino", ""))
	match int(fondo.etapa):
		0, 4:
			return Color("#a89a78")
		2:
			return {"Valderach": Color("#f4f8ff"), "Isla Brumosa": Color("#a8b8a0"), "Cenizal": Color("#8a8282"), "Mareluz": Color("#d8ccb0"), "Aurenmark": Color("#e0c890")}.get(reino, Color("#a89a88"))
		10:
			return Color("#8a70b0")
		12:
			return Color("#b0a8c0")
	return Color("#c8bca8")

func polvo(pos: Vector2, dir: float = 0.0, fuerza: float = 1.0) -> void:
	if mundo == null or mundo.get_child_count() > 260:
		return
	var nube := Polvo.new()
	nube.position = pos
	nube.dir = dir
	nube.fuerza = fuerza
	nube.color = _color_polvo()
	nube.z_index = int(pos.y) - 1
	mundo.add_child(nube)

## Un anillo de luz que se agranda y se apaga (al lanzar y al golpear con magia)
class Onda extends Node2D:
	var color := Color.WHITE
	var radio := 16.0
	var dur := 0.3
	var t := 0.0
	var achatado := 0.6   # los anillos en el suelo se ven aplastados
	var relleno := false
	func _process(d: float) -> void:
		t += d
		if t >= dur:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		var k: float = t / dur
		var r: float = radio * (0.25 + 0.75 * sqrt(k))
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, achatado))
		if relleno:
			draw_circle(Vector2.ZERO, r, Color(color, 0.35 * (1.0 - k)))
		draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(color, 1.0 - k), 2.0 * (1.0 - k) + 0.6)

## v0.7.9 · Zona de peligro en el suelo: se avisa, y al cabo de "retraso" segundos
## golpea a quien esté dentro. Formas: "red" (telaraña de Sorel), "pilar" (hilos o
## luz que caen del techo) y "sello" (círculo de runas del villano).
class Zona extends Node2D:
	var color := Color.WHITE
	var radio := 26.0
	var retraso := 0.9
	var forma := "red"
	var t := 0.0
	var dur := 1.3
	func _process(d: float) -> void:
		t += d
		if t >= dur:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		var aviso: float = clamp(t / retraso, 0.0, 1.0)
		var fin: float = clamp((t - retraso) / (dur - retraso), 0.0, 1.0)
		var a: float = 1.0 - fin
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
		match forma:
			"red":
				for k in 8:
					var ang := TAU * k / 8.0
					draw_line(Vector2.ZERO, Vector2.from_angle(ang) * radio * aviso, Color(color, 0.8 * a), 1.0)
				for r in 3:
					var pts := PackedVector2Array()
					for k in 9:
						pts.append(Vector2.from_angle(TAU * k / 8.0) * radio * aviso * (r + 1) / 3.0)
					draw_polyline(pts, Color(color, 0.7 * a), 1.0)
			"sello":
				draw_arc(Vector2.ZERO, radio, 0, TAU, 32, Color(color, 0.9 * a), 2.0)
				draw_arc(Vector2.ZERO, radio * 0.7, 0, TAU, 32, Color(color, 0.6 * a), 1.0)
				for k in 6:
					var ang := TAU * k / 6.0 + t * 2.0
					draw_rect(Rect2(Vector2.from_angle(ang) * radio * 0.85 - Vector2(2, 2), Vector2(4, 4)), Color(color.lightened(0.4), a))
				draw_circle(Vector2.ZERO, radio * aviso, Color(color, 0.15 * a))
			"charco":
				# un charco que se extiende (la tinta del guardián)
				draw_circle(Vector2.ZERO, radio * aviso, Color(color, 0.55 * a))
				draw_arc(Vector2.ZERO, radio * aviso, 0, TAU, 24, Color(color.lightened(0.4), 0.8 * a), 1.0)
			_:
				# la sombra de lo que va a caer o a salir del suelo
				draw_circle(Vector2.ZERO, radio * 0.6 * aviso, Color(0, 0, 0, 0.3 * a))
				draw_arc(Vector2.ZERO, radio * 0.6, 0, TAU, 24, Color(color, 0.8 * a), 1.5)
		draw_set_transform(Vector2.ZERO)
		if t >= retraso and fin < 1.0:
			if forma == "pilar":
				# columna de hilos o de luz que cae del techo
				for k in 5:
					var x: float = (k - 2) * radio * 0.25
					draw_line(Vector2(x, -170), Vector2(x, 0), Color(color.lightened(0.3), a), 2.0 if k == 2 else 1.0)
				draw_rect(Rect2(-radio * 0.5, -170, radio, 170), Color(color, 0.18 * a))
			elif forma == "sello":
				draw_rect(Rect2(-radio * 0.6, -150 * (1.0 - fin), radio * 1.2, 150 * (1.0 - fin)), Color(color.lightened(0.3), 0.45 * a))
			elif forma == "roca":
				# una roca cae del cielo y se rompe al tocar el suelo
				var caida: float = clamp(fin * 4.0, 0.0, 1.0)
				var y: float = -160.0 * (1.0 - caida)
				if caida < 1.0:
					draw_rect(Rect2(-radio * 0.5, y - radio * 0.8, radio, radio * 0.8), color)
					draw_rect(Rect2(-radio * 0.5, y - radio * 0.8, radio, 3), color.lightened(0.3))
				else:
					for k in 5:
						var ang := PI + PI * k / 4.0
						draw_rect(Rect2(Vector2.from_angle(ang) * radio * fin * 1.2 - Vector2(2, 2), Vector2(4, 4)), Color(color, a))
			elif forma == "pico":
				# picos que salen del suelo (de piedra o de hielo)
				var sube: float = clamp(fin * 5.0, 0.0, 1.0)
				for k in 3:
					var x: float = (k - 1) * radio * 0.45
					var alto: float = (18.0 if k == 1 else 12.0) * sube
					draw_colored_polygon(PackedVector2Array([Vector2(x - 4, 0), Vector2(x + 4, 0), Vector2(x, -alto)]), Color(color, a))
					draw_line(Vector2(x, 0), Vector2(x, -alto), Color(color.lightened(0.5), a), 1.0)
			else:
				draw_circle(Vector2(0, -3), radio * 0.3 * a, Color(color.lightened(0.5), 0.5 * a))

## v0.7.10 · Una nube de humo gris (el mercader desaparece y aparece en otro sitio)
func humo(pos: Vector2) -> void:
	for k in 10:
		_particula(pos + Vector2(randf_range(-10, 10), randf_range(-30, -4)), Vector2(randf_range(-40, 40), randf_range(-50, -10)), Color("#9a9aa0"), 0.5, 1.6)
	Sonido.tocar("aire", 0.5)

## Un hilo que se ve un instante entre dos puntos (cuando Sorel se mueve por sus hilos)
func hilo_visible(desde: Vector2, hasta: Vector2, color: Color) -> void:
	var l := Line2D.new()
	l.points = PackedVector2Array([desde + Vector2(0, -30), hasta + Vector2(0, -30)])
	l.width = 1.5
	l.default_color = color.lightened(0.3)
	l.z_index = 401
	mundo.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

var zonas: Array = []
func zona(autor, pos: Vector2, radio: float, retraso: float, dano: float, efecto: String, color: Color, forma: String) -> void:
	var z := Zona.new()
	z.position = pos
	z.color = color
	z.radio = radio
	z.retraso = retraso
	z.forma = forma
	z.dur = retraso + 0.4
	z.z_index = 3
	mundo.add_child(z)
	zonas.append({"n": z, "autor": autor, "t": 0.0, "retraso": retraso, "radio": radio, "dano": dano, "efecto": efecto, "pos": pos, "hecho": false, "color": color})

func _actualizar_zonas(delta: float) -> void:
	for zz in zonas.duplicate():
		zz["t"] += delta
		if not zz["hecho"] and zz["t"] >= zz["retraso"]:
			zz["hecho"] = true
			var autor = zz["autor"]
			if is_instance_valid(autor):
				Sonido.tocar("golpe", 0.7)
				for o in rivales_de(autor):
					var d: Vector2 = o.p - zz["pos"]
					if abs(d.x) < zz["radio"] and abs(d.y) < zz["radio"] * 0.5 and o.z < 6:
						o.recibir(zz["dano"], sign(d.x) if d.x != 0 else 1.0, 20, zz["efecto"] == "derriba", autor)
						if zz["efecto"] == "atrapa" and o.vida > 0:
							o.congelado = max(o.congelado, 0.7)
						elif zz["efecto"] == "congela" and o.vida > 0:
							o.congelado = max(o.congelado, 0.8)
						elif zz["efecto"] == "aturde" and o.vida > 0:
							o.aturdido = max(o.aturdido, 0.5)
			for k in 6:
				_particula(zz["pos"], Vector2(randf_range(-60, 60), randf_range(-80, -20)), zz["color"], 0.35)
		if zz["t"] > zz["retraso"] + 0.5:
			zonas.erase(zz)

## Chispa que vuela con velocidad propia (para que las explosiones de magia se abran)
func _particula(pos: Vector2, vel: Vector2, color: Color, vida: float = 0.4, escala: float = 1.0, gravedad: float = 0.0) -> void:
	var s := Sprite2D.new()
	s.texture = Arte.chispa(0)
	s.position = pos
	s.modulate = color
	s.scale = Vector2(escala, escala)
	s.z_index = 402
	mundo.add_child(s)
	efectos.append({"s": s, "t": 0.0, "tipo": "particula", "v": vel, "vida": vida, "g": gravedad})

func onda(pos: Vector2, color: Color, radio: float = 16.0, dur: float = 0.3, achatado: float = 0.6, relleno: bool = false) -> void:
	var o := Onda.new()
	o.position = pos
	o.color = color
	o.radio = radio
	o.dur = dur
	o.achatado = achatado
	o.relleno = relleno
	o.z_index = 403
	mundo.add_child(o)

## El golpe de la magia: anillo, chispas que se abren y un detalle según el efecto
func _impacto_magico(pos: Vector2, color: Color, efecto: String, pot: float) -> void:
	onda(pos, color.lightened(0.3), 10 + 8 * pot, 0.28, 1.0, true)
	onda(pos + Vector2(0, 14), color, 16 + 10 * pot, 0.35, 0.35)
	var n := 6 + int(pot * 4)
	for k in n:
		var a := TAU * k / n + randf() * 0.4
		_particula(pos, Vector2(cos(a), sin(a) * 0.7) * randf_range(50, 90) * (0.8 + pot * 0.3), color.lightened(randf() * 0.5), 0.35, 0.9)
	match efecto:
		"congela":
			# cristales de hielo que caen
			for k in 5:
				_particula(pos + Vector2(randf_range(-8, 8), -6), Vector2(randf_range(-30, 30), -40), Color("#e0f8ff"), 0.6, 1.1, 220.0)
		"quema":
			# llamitas que suben
			for k in 6:
				_particula(pos + Vector2(randf_range(-7, 7), 4), Vector2(randf_range(-10, 10), randf_range(-70, -40)), Color("#ffb040").lerp(Color("#ff4020"), randf()), 0.55, 1.0)
		"aturde":
			# estrellitas que giran sobre la cabeza
			for k in 4:
				var a := TAU * k / 4
				_particula(pos + Vector2(cos(a) * 9, -14 + sin(a) * 3), Vector2(-sin(a), cos(a) * 0.3) * 40, Color("#fff27a"), 0.7, 1.0)
		"atrapa":
			# hojas que brotan del suelo
			for k in 6:
				_particula(pos + Vector2(randf_range(-10, 10), 14), Vector2(randf_range(-15, 15), randf_range(-60, -30)), Color("#7ae05a"), 0.5, 1.0, 120.0)
		"empuja":
			for k in 5:
				_particula(pos, Vector2(randf_range(90, 140) * (1 if randf() < 0.5 else -1), randf_range(-10, 10)), Color("#e8fff4"), 0.3, 0.8)
func _chispa(pos: Vector2, color: Color, escala: float = 1.0) -> void:
	var s := Sprite2D.new()
	s.texture = Arte.chispa(0)
	s.position = pos
	s.modulate = color
	s.scale = Vector2(escala, escala)
	s.z_index = 400
	mundo.add_child(s)
	efectos.append({"s": s, "t": 0.0})

func _estallido(pos: Vector2, color: Color) -> void:
	for k in 8:
		var a := k * TAU / 8.0
		_chispa(Vector2(pos.x + cos(a) * 16, pos.y - 14 + sin(a) * 10), color, 1.3)

func _actualizar_efectos(delta: float) -> void:
	for e in efectos.duplicate():
		e["t"] += delta
		if e.get("tipo", "") == "particula":
			e["v"].y += e["g"] * delta
			e["s"].position += e["v"] * delta
			var kp: float = e["t"] / e["vida"]
			e["s"].modulate.a = 1.0 - kp
			e["s"].texture = Arte.chispa(min(3, int(kp * 4)))
			if kp >= 1.0:
				e["s"].queue_free()
				efectos.erase(e)
			continue
		if e.get("tipo", "") == "circulo":
			var k: float = e["t"] / 0.35
			e["s"].scale = Vector2.ONE * (0.3 + k * 0.9)
			e["s"].rotation += delta * 5
			e["s"].modulate.a = 1.0 - k
			if k >= 1.0:
				e["s"].queue_free()
				efectos.erase(e)
			continue
		var fase := int(e["t"] / 0.05)
		if fase > 3:
			e["s"].queue_free()
			efectos.erase(e)
		else:
			e["s"].texture = Arte.chispa(fase)

# ---------------------------------------------------------
# Pantallas encima de la pelea
# ---------------------------------------------------------
func _mostrar_dialogo(lineas: Array, al_terminar: Callable) -> void:
	pausado = true
	var d = Dialogo.new()
	d.configurar(lineas, -1)
	capa_ui.add_child(d)
	d.terminado.connect(func():
		pausado = false
		al_terminar.call())

func _panel(titulo: String, texto: String, botones: Array) -> void:
	if overlay != null:
		overlay.queue_free()
	pausado = true
	# Un Control que ocupa toda la pantalla y un contenedor que centra la caja
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	capa_ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.03, 0.02, 0.08, 0.78)
	overlay.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	overlay.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var marco := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#140f24f0")
	sb.border_color = Color("#e8d9a8")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(16)
	marco.add_theme_stylebox_override("panel", sb)
	centro.add_child(marco)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	vb.custom_minimum_size = Vector2(400, 0)
	marco.add_child(vb)
	var t := Label.new()
	t.text = titulo
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 30)
	vb.add_child(t)
	if texto != "":
		var x := Label.new()
		x.text = texto
		x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x.add_theme_font_size_override("font_size", 14)
		vb.add_child(x)
	for b in botones:
		var bt := Button.new()
		bt.text = b[0]
		bt.custom_minimum_size = Vector2(360, 54 if "\n" in b[0] else 44)
		bt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bt.pressed.connect(b[1])
		vb.add_child(bt)

func _cerrar_panel() -> void:
	if overlay:
		overlay.queue_free()
		overlay = null
	pausado = false

func mostrar_pausa() -> void:
	Sonido.tocar("pausa")
	var tactil_txt := "Controles táctiles: %s" % ("SÍ" if controles.activo else "NO")
	_panel("Pausa", "Teclado: flechas/WASD mover · J golpe · K salto\nU esquiva · L magia · I especial · Esc pausa", [
		["Continuar", _cerrar_panel],
		[tactil_txt, func():
			controles.activo = not controles.activo
			Juego.datos["tactil"] = controles.activo
			Juego.guardar()
			mostrar_pausa()],
		["Música: %s" % ("SÍ" if Juego.datos.get("musica", true) else "NO"), func():
			Juego.datos["musica"] = not Juego.datos.get("musica", true)
			Juego.guardar()
			if Juego.datos["musica"]:
				Sonido.musica(Juego.MUSICA_ETAPA[etapa] if jefe_activo == null else _musica_jefe())
			else:
				Sonido.parar_musica()
			mostrar_pausa()],
		["Volver al título", func(): terminada.emit("titulo")],
	])

func _mostrar_caida() -> void:
	# en las ruinas puedes aceptar la derrota: la historia termina sin la Prueba de Ascenso
	var final := etapa == 2 and mini.is_empty()
	var torneo := etapa == 1 and mini.is_empty()
	if Juego.prueba:
		if torneo and Juego.partida.get("perder_torneo", false):
			terminada.emit("torneo_perdido")
			return
		if ola_jefe > 0 and (randf() < 0.5 or OS.get_environment("PRUEBA_CAER_JEFE") == "1"):
			Juego.partida["desde_ola"] = ola_jefe
			print("PRUEBA REINTENTO DESDE JEFE etapa ", etapa, " ola ", ola_jefe)
		terminada.emit("rendido" if final and Juego.partida.get("rendirse", false) else "reintentar")
		return
	Sonido.musica("caida")
	var botones := []
	if ola_jefe > 0:
		botones.append(["Reintentar desde el jefe", func():
			Juego.partida["desde_ola"] = ola_jefe
			terminada.emit("reintentar")])
	botones.append(["Reintentar desde el principio" if ola_jefe > 0 else "Levantarte y reintentar", func(): terminada.emit("reintentar")])
	if final:
		botones.append(["Aceptar la derrota", func(): terminada.emit("rendido")])
	if torneo:
		botones.append(["Seguir la historia", func(): terminada.emit("torneo_perdido")])
	botones.append(["Volver al título", func(): terminada.emit("titulo")])
	_panel("Has caído", ("Puedes reintentar o aceptar que {R} ganó el torneo: la historia sigue igual.".replace("{R}", Juego.heroe["rival"]["nombre"]) if torneo else "Pero las leyendas siempre se levantan.") if not final else "Si aceptas la derrota, {V} escapará y no habrá Prueba de Ascenso.".replace("{V}", Juego.heroe["villano"]["nombre"]), botones)

# ---------------------------------------------------------
# Jugador automático para las pruebas
# ---------------------------------------------------------
func _bot() -> void:
	for a in ["izq", "der", "arr", "aba", "golpe", "salto", "magia", "especial", "esquive"]:
		Input.action_release(a)
	if heroe == null or not is_instance_valid(heroe) or pausado:
		return
	var f := Engine.get_process_frames()
	var obj = objetivo_para(heroe)
	if obj == null:
		if estado == "avanzar":
			Input.action_press("der")
		return
	var dx: float = obj.p.x - heroe.p.x
	var dy: float = obj.p.y - heroe.p.y
	# como una persona que ve el aviso: si está encima de una zona que va a golpear, sale de ella
	for zz in zonas:
		if not zz["hecho"] and zz["retraso"] - zz["t"] < 0.6:
			var dz: Vector2 = heroe.p - zz["pos"]
			if abs(dz.x) < zz["radio"] + 4 and abs(dz.y) < zz["radio"] * 0.5 + 4:
				Input.action_press("aba" if dz.y >= 0 else "arr")
				Input.action_press("der" if dz.x >= 0 else "izq")
				if f % 8 == 0:
					Input.action_press("esquive")
				return
	if abs(dy) > 4:
		Input.action_press("aba" if dy > 0 else "arr")
	if abs(dx) > 16:
		Input.action_press("der" if dx > 0 else "izq")
	elif sign(dx) != heroe.dir and abs(dx) > 2:
		Input.action_press("der" if dx > 0 else "izq")
	# 0.9.0 · a ratos toca más despacio, como una persona en el celular (después de que termine el golpe)
	var ritmo := 17 if (f / 300) % 2 == 1 else 6
	if abs(dx) < 24 and abs(dy) < 7 and f % ritmo == 0:
		Input.action_press("golpe")
	elif heroe.mana >= 25 and abs(dy) < 6 and abs(dx) > 40 and f % 30 == 0:
		Input.action_press("magia")
	if heroe.especial_listo() != "" and f % 20 == 0:
		Input.action_press("especial")
	if f % 97 == 0:
		Input.action_press("salto")
	# el bot también prueba patadas, voltereta y pisotón
	if abs(dx) < 24 and abs(dy) < 7 and f % 6 == 3 and f % 36 < 18:
		Input.action_press("golpe")
		Input.action_press("der" if dx > 0 else "izq")
	if f % 131 == 0:
		Input.action_press("esquive")
	if heroe.estado == "salto" and heroe.vz < 0 and f % 2 == 0:
		Input.action_press("aba")
		Input.action_press("golpe")
