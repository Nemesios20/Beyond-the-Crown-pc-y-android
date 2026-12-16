extends Node2D
## Cualquier luchador: tu personaje, tu aliado y los enemigos.
## Posición: p.x = avance por la etapa, p.y = profundidad (arriba/abajo), z = altura del salto.

const GRAVEDAD := 520.0
const Y_MIN := 112.0
const Y_MAX := 172.0
const ESCALA := 1.5

## Los jefes y minijefes (tienen barra de vida y escena de remate)
const JEFES := ["golem", "rival", "villano", "capitan", "prefecto", "examinador", "campeon", "mercader", "guardian", "caudillo", "traidor", "mano1", "mano1b", "mano2", "mano2b", "final", "final2", "visionario"]

const TIPOS := {
	"gelatina": {"vida": 30, "vel": 28, "dano": 7, "alcance": 14, "cd": 1.5},
	"diablillo": {"vida": 22, "vel": 55, "dano": 6, "alcance": 12, "cd": 1.1},
	"goblin": {"vida": 26, "vel": 60, "dano": 7, "alcance": 14, "cd": 1.0},
	"orco": {"vida": 78, "vel": 30, "dano": 15, "alcance": 22, "cd": 1.8},
	# v0.8.2 · soldados de Aurenmark: la pica llega lejos; la ballesta dispara de lejos
	"lancero": {"vida": 46, "vel": 36, "dano": 11, "alcance": 26, "cd": 1.5},
	"ballestero": {"vida": 30, "vel": 34, "dano": 8, "alcance": 15, "cd": 1.6},
	# 0.8.3 · gente de Valderach: el minero es lento y pega muy fuerte; el hondero tira piedras de lejos
	"minero": {"vida": 60, "vel": 30, "dano": 13, "alcance": 20, "cd": 1.6},
	"hondero": {"vida": 30, "vel": 38, "dano": 7, "alcance": 15, "cd": 1.5},
	# 0.8.4 · gente de Isla Brumosa: el arponero llega lejos; el lanzabruma tira golpes de niebla que empujan
	"arponero": {"vida": 50, "vel": 34, "dano": 12, "alcance": 28, "cd": 1.6},
	"lanzabruma": {"vida": 32, "vel": 36, "dano": 7, "alcance": 15, "cd": 1.6},
	# 0.8.6 · gente de Cenizal: el forjador pega como un martillo pilón; el lanzaascuas tira piedras al rojo
	"forjador": {"vida": 62, "vel": 29, "dano": 14, "alcance": 20, "cd": 1.7},
	"lanzaascuas": {"vida": 30, "vel": 36, "dano": 7, "alcance": 15, "cd": 1.5},
	# 0.8.7 · gente de Mareluz: el corsario es rápido con el sable; el lanzadagas tira cuchillos de lejos
	"corsario": {"vida": 40, "vel": 46, "dano": 10, "alcance": 18, "cd": 1.15},
	"lanzadagas": {"vida": 30, "vel": 40, "dano": 7, "alcance": 15, "cd": 1.5},
	"caudillo": {"vida": 270, "vel": 34, "dano": 16, "alcance": 26, "cd": 1.6},
	"mano1": {"vida": 300, "vel": 40, "dano": 16, "alcance": 26, "cd": 1.4},
	"mano1b": {"vida": 340, "vel": 46, "dano": 20, "alcance": 30, "cd": 1.15},
	# la segunda mano: rápida, aparece a tu espalda y lanza hilos que atrapan
	"mano2": {"vida": 280, "vel": 64, "dano": 13, "alcance": 34, "cd": 0.9},
	"mano2b": {"vida": 320, "vel": 72, "dano": 16, "alcance": 40, "cd": 0.75},
	"lobo": {"vida": 30, "vel": 74, "dano": 8, "alcance": 15, "cd": 1.1},
	"maton": {"vida": 48, "vel": 38, "dano": 10, "alcance": 16, "cd": 1.3},
	"alumno": {"vida": 42, "vel": 40, "dano": 9, "alcance": 16, "cd": 1.2},
	"golem": {"vida": 300, "vel": 22, "dano": 18, "alcance": 26, "cd": 2.0},
	"saqueador": {"vida": 34, "vel": 44, "dano": 8, "alcance": 15, "cd": 1.3},
	"capitan": {"vida": 210, "vel": 34, "dano": 14, "alcance": 20, "cd": 1.5},
	"muneco": {"vida": 26, "vel": 30, "dano": 6, "alcance": 14, "cd": 1.6},
	"prefecto": {"vida": 230, "vel": 50, "dano": 11, "alcance": 16, "cd": 1.0},
	"examinador": {"vida": 300, "vel": 46, "dano": 13, "alcance": 18, "cd": 1.0},
	"campeon": {"vida": 180, "vel": 50, "dano": 12, "alcance": 16, "cd": 1.0},
	"carterista": {"vida": 24, "vel": 66, "dano": 6, "alcance": 13, "cd": 1.0},
	"contrabandista": {"vida": 50, "vel": 36, "dano": 10, "alcance": 16, "cd": 1.3},
	"mercader": {"vida": 250, "vel": 44, "dano": 12, "alcance": 16, "cd": 1.0},
	"libro": {"vida": 20, "vel": 50, "dano": 6, "alcance": 13, "cd": 1.2},
	"tinta": {"vida": 34, "vel": 26, "dano": 8, "alcance": 14, "cd": 1.5},
	"guardian": {"vida": 320, "vel": 24, "dano": 17, "alcance": 26, "cd": 2.0},
	"rival": {"vida": 200, "vel": 50, "dano": 11, "alcance": 16, "cd": 1.05},
	"villano": {"vida": 420, "vel": 46, "dano": 14, "alcance": 18, "cd": 0.95},
	"traidor": {"vida": 400, "vel": 48, "dano": 13, "alcance": 18, "cd": 0.95},
	# el villano verdadero, sin capucha: primera forma y la forma de la línea prohibida
	"final": {"vida": 300, "vel": 56, "dano": 12, "alcance": 20, "cd": 0.9},
	"visionario": {"vida": 170, "vel": 50, "dano": 9, "alcance": 18, "cd": 1.0},
	"final2": {"vida": 330, "vel": 62, "dano": 13, "alcance": 22, "cd": 0.8},
	"aliado": {"vida": 9999, "vel": 72, "dano": 7, "alcance": 16, "cd": 0.9},
	"mascota": {"vida": 9999, "vel": 76, "dano": 4, "alcance": 14, "cd": 0.8},
	"heroe": {"vida": 100, "vel": 74, "dano": 10, "alcance": 18, "cd": 0},
}

var pelea
var tipo := ""
var equipo := 1
var p := Vector2.ZERO
var z := 0.0
var vz := 0.0
var dir := 1
var vida := 30.0
var vida_max := 30.0
var vel := 40.0
var dano := 6.0
var alcance := 14.0
var cd_max := 1.0
var cd := 1.0
var estado := "quieto"
var t_estado := 0.0
var anim_t := 0.0
var invuln := 0.0
var congelado := 0.0
var aturdido := 0.0
var quemado := 0.0
var destello := 0.0   # brillo blanco corto al recibir un golpe (jefes)
var t_llama := 0.0    # para las llamitas de la quemadura
var dano_total := 0.0  # daño recibido en total (para la prueba de jefes)
var empuje := 0.0
var jefe := false
var aguante := 0
var t_aguante := 0.0
var ap := {}
var ropa := Color.WHITE
var adorno := Color.WHITE
var extra := {}
var ya_golpeo := false
var golpeados := []
var sprite: Sprite2D
var sombra: Sprite2D
var muerto := false
var t_muerte := 0.0
var t_habilidad := 4.0
var invoco := 0
var nombre := ""
var entro := false

# Solo para tu personaje
var mana := 100.0
var linea := 0.0
var piel_t := 0.0
var piel := []
var combo_paso := 0
var cola := false
var cola_adelante := false
var golpe_actual := ""   # el movimiento del combo que se está haciendo
var combo_tipos := {}    # para el logro de combo mixto (puños y patadas)
var cd_rueda := 0.0      # tiempo de espera de la voltereta
var t_tras_rueda := 0.0  # ventana para la embestida después de rodar
var t_combo := 0.0  # 0.9.0 · tiempo para seguir el combo después de un golpe

## Movimientos del combo. GOLPE solo = puños; GOLPE + adelante = patadas.
## dur: cuánto dura · en: cuándo golpea · mult: daño · ret: empuje · alc: alcance extra
const MOVIMIENTOS := {
	"jab": {"dur": 0.20, "en": 0.06, "mult": 1.0, "ret": 22, "alc": 0, "tipo": "puno"},
	"jab2": {"dur": 0.22, "en": 0.07, "mult": 1.1, "ret": 26, "alc": 0, "tipo": "puno"},
	"gancho": {"dur": 0.28, "en": 0.10, "mult": 1.3, "ret": 30, "alc": 0, "tipo": "puno", "lanza": 150.0},
	"giro": {"dur": 0.40, "en": 0.15, "mult": 1.7, "ret": 120, "alc": 8, "tipo": "patada", "derriba": true, "dos_lados": true},
	"frontal": {"dur": 0.26, "en": 0.09, "mult": 1.2, "ret": 60, "alc": 6, "tipo": "patada"},
	"rodilla": {"dur": 0.24, "en": 0.07, "mult": 1.3, "ret": 18, "alc": -3, "tipo": "patada"},
	"alta": {"dur": 0.36, "en": 0.12, "mult": 1.6, "ret": 50, "alc": 4, "tipo": "patada", "derriba": true, "lanza": 230.0},
	"embestida": {"dur": 0.32, "en": 0.04, "mult": 1.4, "ret": 110, "alc": 4, "tipo": "puno", "derriba": true},
}
const CADENA_PUNOS := ["jab", "jab2", "gancho", "giro"]
const CADENA_PATADAS := ["frontal", "rodilla", "alta"]
var racha := 0
var uso_magia := false
var recibio_dano := false
var magia_info: Array = []

func iniciar(t: String, eq: int, pos: Vector2) -> void:
	tipo = t
	equipo = eq
	p = pos
	var d: Dictionary = TIPOS[t]
	vida_max = d["vida"]
	vel = d["vel"]
	dano = d["dano"]
	alcance = d["alcance"]
	cd_max = d["cd"]
	cd = randf_range(0.3, 0.9) * cd_max
	jefe = t in JEFES
	sombra = Sprite2D.new()
	sombra.texture = Arte.sombra()
	add_child(sombra)
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(ESCALA, ESCALA)
	sombra.scale = Vector2(ESCALA, ESCALA)
	add_child(sprite)
	match t:
		"heroe":
			ap = Juego.heroe
			nombre = Juego.heroe["nombre"]
			var e: Dictionary = Mundo.ESCUELAS[Juego.heroe["escuela"]]
			ropa = e["color"]
			adorno = e["claro"]
			vida_max = Juego.vida_max()
			dano = Juego.dano_base()
			magia_info = Mundo.magia(Juego.heroe["magia"])
			_poner_vara()
		"mascota":
			# v0.7.12 · el animal mágico que se quedó contigo (suceso de la vida)
			nombre = "Tu animal mágico"
			ropa = Color("#eaf6ff")
			adorno = Color("#80e0ff")
		"aliado":
			# quien te acompaña depende de tus decisiones: tu amigo de otra escuela, o tu rival
			ap = Juego.heroe["rival"] if Juego.partida.get("aliado", "amigo2") == "rival" else Juego.heroe["amigo2"]
			nombre = ap["nombre"]
			ropa = Mundo.ESCUELAS[ap["escuela"]]["color"]
			adorno = Mundo.ESCUELAS[ap["escuela"]]["claro"]
			extra = {"varita": adorno}
		"rival":
			ap = Juego.heroe["rival"]
			nombre = ap["nombre"]
			ropa = Mundo.ESCUELAS[ap["escuela"]]["color"]
			adorno = Mundo.ESCUELAS[ap["escuela"]]["claro"]
			extra = {"enfadado": true, "varita": adorno}
			if Juego.partida.get("reto", false):
				vida_max += 60
				dano += 2
		"villano":
			ap = Juego.heroe["villano"]
			nombre = ap["nombre"]
			ropa = Color("#2a2030")
			adorno = Color("#c02848")
			extra = {"capa": Color("#4a1030"), "varita": Color("#ff3058"), "estilo_vara": "maldita1"}
		"mano2", "mano2b":
			# Sorel, la Mano Izquierda: pelo plateado, velo sobre la cara y un manto de hilos
			# que su "padre" le tejió con magia prohibida
			ap = Juego.ap_sorel()
			if tipo == "mano2":
				nombre = "Sorel, la Mano Izquierda"
				ropa = Color("#1c1430")
				adorno = Color("#b070ff")
				extra = {"mascara": Color("#d8d0e8"), "capa": Color("#3a1a5a")}
			else:
				nombre = "Sorel, la Tejedora del Velo"
				ropa = Color("#2a0c2a")
				adorno = Color("#ff60c0")
				extra = {"capa": Color("#5a0a4a"), "enfadado": true}
		"traidor":
			# el villano verdadero, con capucha: nadie sabe quién es todavía
			Juego.asegurar_traidor()
			ap = Juego.heroe["traidor"]
			nombre = "El encapuchado"
			ropa = Color("#2a1838")
			adorno = Color("#8040c0")
			extra = {"capucha": Color("#241430"), "mascara": Color("#140c18"), "capa": Color("#1a0c24"), "varita": Color("#a040ff"), "estilo_vara": "prohibida"}
		"final", "final2":
			# el villano verdadero ya sin capucha: su nombre y su puesto en el Consejo
			Juego.asegurar_traidor()
			ap = Juego.heroe["traidor"]
			nombre = "%s, %s" % [Juego.heroe["traidor"]["nombre"], Juego.heroe["traidor"]["puesto"]] if t == "final" else "%s, la Línea Prohibida" % Juego.heroe["traidor"]["nombre"]
			ropa = Color("#2a1838") if t == "final" else Color("#1a0a1a")
			adorno = Color("#8040c0") if t == "final" else Color("#ff3080")
			extra = {"capa": Color("#1a0c24") if t == "final" else Color("#3a0820"), "varita": Color("#a040ff") if t == "final" else Color("#ff3080"), "estilo_vara": "prohibida" if t == "final" else "maldita1"}
			if t == "final2":
				extra["enfadado"] = true
		"saqueador", "capitan":
			ap = Juego.apariencia_al_azar()
			ropa = Color("#6a4a30") if t == "saqueador" else Color("#7a2a22")
			adorno = Color("#c0a060") if t == "saqueador" else Color("#e0b040")
			extra = {"capucha": Color("#4a3020")} if t == "saqueador" else {"capa": Color("#3a1a14"), "enfadado": true}
			if t == "capitan":
				nombre = "Capitán de los Saqueadores"
		"visionario":
			# v0.7.11 · el Visionario Divino que visita la academia (un duelo de práctica)
			Juego.asegurar_visitante()
			ap = Juego.heroe["visitante"]
			var ev: Dictionary = Mundo.ESCUELAS.get(ap.get("escuela", "E"), Mundo.ESCUELAS["E"])
			ropa = Color("#ece6da")
			adorno = ev["claro"]
			extra = {"capa": ev["color"], "varita": ev["claro"], "insignia": Color("#ffd700")}
			nombre = "%s, %s" % [ap.get("nombre", ""), ap.get("puesto", "")]
		"examinador":
			# el Examinador de los Visionarios: túnica blanca y dorada
			ap = Juego.apariencia_al_azar()
			ropa = Color("#e8e0d0")
			adorno = Color("#e0b030")
			extra = {"capa": Color("#a08030"), "varita": Color("#fff2a8"), "enfadado": true}
			nombre = "El Examinador de los Visionarios"
		"campeon":
			# los dos mejores alumnos de la escuela de tu rival
			ap = Juego.apariencia_al_azar()
			var ec: String = Juego.heroe["rival"]["escuela"]
			ropa = Mundo.ESCUELAS[ec]["color"].darkened(0.1)
			adorno = Mundo.ESCUELAS[ec]["claro"]
			extra = {"capa": Mundo.ESCUELAS[ec]["color"].darkened(0.45), "varita": adorno, "enfadado": true}
			nombre = "%s · Campeón de %s" % [Juego.nombre_al_azar(ap["genero"]), Mundo.ESCUELAS[ec]["corto"]]
		"prefecto":
			ap = Juego.apariencia_al_azar()
			var otras_p := ["E", "W", "S"].filter(func(x): return x != Juego.heroe["escuela"])
			var ep: String = otras_p[randi() % otras_p.size()]
			ropa = Mundo.ESCUELAS[ep]["color"].darkened(0.2)
			adorno = Mundo.ESCUELAS[ep]["claro"]
			extra = {"capa": Color("#2a2040"), "varita": adorno, "enfadado": true}
			nombre = "%s · Prefecto de %s" % [Juego.nombre_al_azar(ap["genero"]), Mundo.ESCUELAS[ep]["corto"]]
		"muneco":
			ropa = Color("#a0703a")
		"maton":
			ap = Juego.apariencia_al_azar()
			ropa = Color("#3a3040")
			adorno = Color("#802030")
			extra = {"capucha": Color("#2a2030"), "mascara": Color("#1a1418")}
		"alumno":
			ap = Juego.apariencia_al_azar()
			var otras := ["E", "W", "S"].filter(func(x): return x != Juego.heroe["escuela"])
			var es: String = otras[randi() % otras.size()]
			ropa = Mundo.ESCUELAS[es]["color"]
			adorno = Mundo.ESCUELAS[es]["claro"]
			extra = {"varita": adorno}  # los alumnos también lanzan magia con su varita
		"gelatina":
			ropa = [Color("#5fd0a0"), Color("#70a0ff"), Color("#c070e0")][randi() % 3]
		"tinta":
			ropa = [Color("#2a2a5a"), Color("#3a1a4a"), Color("#1a2a3a")][randi() % 3]
		"libro":
			ropa = [Color("#8a2a2a"), Color("#2a4a8a"), Color("#3a6a3a"), Color("#5a2a6a")][randi() % 4]
		"guardian":
			nombre = "El Guardián de Tinta"
		"caudillo":
			nombre = "El Caudillo de la Grieta"
		"mano1":
			nombre = "Garran, la Mano Derecha"
		"mano1b":
			nombre = "Garran, el Brazo del Abismo"
		"lancero":
			nombre = "Lancero de Aurenmark"
		"ballestero":
			nombre = "Ballestero de Aurenmark"
			magia_info = Mundo.magia("Metal").duplicate()
			magia_info[3] = "#d8c090"   # virotes de madera y hierro
		"minero":
			nombre = "Minero de Valderach"
		"hondero":
			nombre = "Hondero de Valderach"
			magia_info = Mundo.magia("Piedra").duplicate()
			magia_info[3] = "#b8b0a0"   # piedras de río
		"arponero":
			nombre = "Arponero de Isla Brumosa"
		"lanzabruma":
			nombre = "Lanzabruma de Isla Brumosa"
			magia_info = Mundo.magia("Viento").duplicate()
			magia_info[3] = "#d8ece8"   # un golpe de niebla que te empuja
		"forjador":
			nombre = "Forjador de Cenizal"
		"lanzaascuas":
			nombre = "Lanzaascuas de Cenizal"
			magia_info = Mundo.magia("Piedra").duplicate()
			magia_info[3] = "#ff8040"   # piedras al rojo vivo
		"corsario":
			nombre = "Corsario de Mareluz"
		"lanzadagas":
			nombre = "Lanzadagas de Mareluz"
			magia_info = Mundo.magia("Metal").duplicate()
			magia_info[3] = "#e0e4ec"   # cuchillos que brillan
		"carterista":
			# ladrones rápidos del mercado de noche
			ap = Juego.apariencia_al_azar()
			ropa = Color("#3a4a3a")
			adorno = Color("#a0a060")
			extra = {"capucha": Color("#2a3a2a"), "mascara": Color("#202820")}
		"contrabandista":
			ap = Juego.apariencia_al_azar()
			ropa = Color("#5a3a5a")
			adorno = Color("#d0a040")
			extra = {"capa": Color("#2a1a2a"), "enfadado": true}
		"mercader":
			# vende copias de varas malditas: abrigo morado y una vara que brilla en rojo
			ap = Juego.apariencia_al_azar()
			ropa = Color("#5a2a80")
			adorno = Color("#f0c040")
			extra = {"capa": Color("#3a1a50"), "varita": Color("#ff4070"), "estilo_vara": "maldita0", "enfadado": true, "sombrero": Color("#2a1a3a")}
			nombre = "El Mercader de Varas"
	if equipo == 1:
		# la dificultad cambia cuánta vida tienen los enemigos y cuánto pegan
		var dif := Juego.dificultad()
		# (v0.6.0: más duros en todas las dificultades, sin exagerar)
		# (v0.8.9.1: Normal un poco más justo; Difícil sigue igual de duro)
		vida_max *= [0.8, 1.0, 1.4][dif]
		dano *= [0.7, 0.95, 1.6][dif]
		if jefe:
			# (v0.7.6: los jefes y minijefes pegan un poco más)
			dano *= 1.15
	vida = vida_max
	actualizar_sprite()

func _poner_vara() -> void:
	if Juego.heroe.get("vara", -1) >= 0:
		extra["vara"] = Color(Mundo.VARAS[Juego.heroe["vara"]][6])
		extra.erase("varita")
	elif tipo == "heroe" and int(Juego.partida.get("maldita", -1)) >= 0:
		# la vara maldita que tomó en la frontera
		extra["varita"] = Color("#c02040")
		extra["estilo_vara"] = "maldita%d" % int(Juego.partida["maldita"])
	else:
		# todos llevan la varita de su escuela; la punta tiene el color de su magia
		extra["varita"] = Color(magia_info[3]) if not magia_info.is_empty() else adorno

func humano() -> bool:
	return tipo in ["heroe", "aliado", "rival", "villano", "traidor", "final", "final2", "visionario", "maton", "alumno", "examinador", "campeon", "prefecto", "saqueador", "capitan", "carterista", "contrabandista", "mercader"]

func vivo() -> bool:
	return not muerto and vida > 0

func puede_ser_golpeado() -> bool:
	return vivo() and invuln <= 0 and estado != "caido"

# ---------------------------------------------------------
func actualizar(delta: float) -> void:
	anim_t += delta
	t_estado += delta
	if invuln > 0:
		invuln -= delta
	if muerto:
		t_muerte += delta
		if tipo == "villano":
			# el villano no desaparece al caer: queda en el suelo y luego habla
			visible = true
			if estado != "caido":
				_estado("caido")
			return
		visible = int(t_muerte * 12) % 2 == 0
		if t_muerte > 0.9:
			queue_free()
		return
	if destello > 0:
		destello -= delta
	if quemado > 0:
		quemado -= delta
		var ritmo := 3.0 if tipo == "heroe" else 4.0
		vida -= ritmo * delta
		dano_total += ritmo * delta
		t_llama -= delta
		if t_llama <= 0:
			t_llama = 0.18
			pelea.llamita(Vector2(p.x + randf_range(-6, 6), p.y - 10 - z - randf() * 18))
		if quemado <= 0:
			quemado = 0
		if vida <= 0:
			vida = 0
			if tipo == "heroe":
				quemado = 0
				_estado("volando")
				vz = 150
				z = max(z, 0.1)
				pelea.heroe_caido()
			else:
				_morir()
				return
	# retroceso
	if abs(empuje) > 1:
		p.x += empuje * delta
		empuje = move_toward(empuje, 0, 400 * delta)
	# gravedad
	if z > 0 or vz != 0:
		vz -= GRAVEDAD * delta
		z += vz * delta
		if z <= 0:
			z = 0
			vz = 0
			_aterrizar()
	if t_aguante > 0:
		t_aguante -= delta
		if t_aguante <= 0:
			aguante = 0
	if congelado > 0:
		congelado = max(0.0, congelado - delta)
	elif aturdido > 0:
		aturdido = max(0.0, aturdido - delta)
	else:
		if tipo == "heroe":
			_control_heroe(delta)
		else:
			_ia(delta)
	p.y = clamp(p.y, Y_MIN, Y_MAX)
	if not entro and p.x > pelea.cam + 4 and p.x < pelea.cam + pelea.ancho_vista() - 4:
		entro = true
	p.x = clamp(p.x, pelea.limite_izq(self), pelea.limite_der(self))
	actualizar_sprite()

func _aterrizar() -> void:
	# 0.8.8 · polvo al tocar el suelo (más fuerte si caes derribado)
	if pelea != null and pelea.has_method("polvo"):
		pelea.polvo(p, 0.0, 1.4 if estado in ["volando", "pisoton"] else 0.8)
	if estado == "pisoton":
		pelea.pisoton(self)
		Juego.logro("pisoton")
		_estado("quieto")
	elif estado in ["salto", "patada"]:
		if self == pelea.heroe:
			Sonido.tocar("aterriza")
		_estado("quieto")
	elif estado == "volando":
		_estado("caido")

func _estado(e: String) -> void:
	estado = e
	t_estado = 0.0
	ya_golpeo = false
	golpeados.clear()

func _vel_mult() -> float:
	return 1.5 if "prisa" in piel and piel_t > 0 else 1.0

# ---------------------------------------------------------
# Tu personaje
# ---------------------------------------------------------
func _control_heroe(delta: float) -> void:
	var dur_mult := 1.0 / _vel_mult()
	mana = min(100.0, mana + 9.0 * (1.0 + 0.35 * Juego.mejora("recarga") + (0.25 if Juego.partida.get("mascota", false) else 0.0)) * delta)
	if piel_t > 0:
		piel_t -= delta
		if "vida" in piel:
			vida = min(vida_max, vida + 5.0 * delta)
		if "aura" in piel and int(anim_t * 4) != int((anim_t - delta) * 4):
			for a in pelea.cerca(self, 34, 14):
				a.recibir(5, sign(a.p.x - p.x), 30, false, self)
		if piel_t <= 0:
			piel.clear()
	elif Juego.heroe["escuela"] == "E":
		vida = min(vida_max, vida + 0.8 * delta)
	var mov := Input.get_vector("izq", "der", "arr", "aba")
	cd_rueda = max(0.0, cd_rueda - delta)
	t_tras_rueda = max(0.0, t_tras_rueda - delta)
	t_combo = max(0.0, t_combo - delta)
	var adelante: bool = mov.x * dir > 0.3
	match estado:
		"quieto", "camina":
			if mov.length() > 0.15:
				p.x += mov.x * vel * _vel_mult() * delta
				p.y += mov.y * vel * 0.6 * _vel_mult() * delta
				if abs(mov.x) > 0.2:
					dir = 1 if mov.x > 0 else -1
				if estado != "camina":
					_estado("camina")
			elif estado != "quieto":
				_estado("quieto")
			if Input.is_action_just_pressed("golpe"):
				# 0.9.0 · si tocas poco después del golpe anterior, el combo sigue
				if t_combo <= 0 or combo_paso >= CADENA_PUNOS.size():
					combo_paso = 0
					combo_tipos.clear()
				t_combo = 0
				if abs(mov.x) > 0.3:
					dir = 1 if mov.x > 0 else -1
				if t_tras_rueda > 0:
					_empezar_golpe("embestida")
				elif not _siguiente_golpe(abs(mov.x) > 0.3):
					# el combo ya había terminado: empieza uno nuevo
					combo_paso = 0
					combo_tipos.clear()
					_siguiente_golpe(abs(mov.x) > 0.3)
			elif Input.is_action_just_pressed("esquive"):
				_rodar(mov)
			elif Input.is_action_just_pressed("salto"):
				vz = 190
				z = 0.1
				_estado("salto")
				Sonido.tocar("salto")
			elif Input.is_action_just_pressed("magia"):
				_intentar_magia()
			elif Input.is_action_just_pressed("especial"):
				_especial()
		"salto":
			p.x += mov.x * vel * _vel_mult() * delta
			if abs(mov.x) > 0.2:
				dir = 1 if mov.x > 0 else -1
			if Input.is_action_just_pressed("golpe"):
				if mov.y > 0.5:
					# en el aire + abajo = pisotón
					vz = -320
					_estado("pisoton")
				else:
					_estado("patada")
				Sonido.tocar("aire")
		"patada":
			p.x += dir * vel * 1.2 * delta
			_golpe_activo(18, dano * 1.4, 110, true, "patada")
		"pisoton":
			pass  # cae rápido; el golpe se da al aterrizar
		"rueda":
			p.x += dir * vel * 2.6 * _vel_mult() * delta * (1.0 - t_estado / 0.42)
			p.y += mov.y * vel * 0.5 * delta
			if t_estado >= 0.38:
				t_tras_rueda = 0.3
				_estado("quieto")
		"golpe":
			var m: Dictionary = MOVIMIENTOS[golpe_actual]
			var dur: float = m["dur"] * dur_mult
			if Input.is_action_just_pressed("golpe"):
				cola = true
				cola_adelante = abs(mov.x) > 0.3
				if cola_adelante:
					dir = 1 if mov.x > 0 else -1
			if golpe_actual == "embestida" and t_estado < 0.2:
				p.x += dir * vel * 2.2 * delta
				_golpe_activo(alcance + m["alc"], dano * m["mult"], m["ret"], true, "embestida")
			elif t_estado >= m["en"] * dur_mult and not ya_golpeo:
				ya_golpeo = true
				_dar_golpe(m)
			if t_estado >= dur:
				if cola and _siguiente_golpe(cola_adelante):
					pass
				else:
					# 0.9.0 · un momento para seguir el combo aunque no toques justo a tiempo
					t_combo = 0.45
					_estado("quieto")
				cola = false
		"magia":
			if t_estado >= 0.12 and not ya_golpeo:
				ya_golpeo = true
				var efecto: String = magia_info[4]
				var pot := potencia_magia()
				var dmg := dano * 1.5 * pot * (1.0 + 0.25 * Juego.mejora("potencia"))
				pelea.lanzamiento(self, Color(magia_info[3]))
				pelea.disparar(self, Color(magia_info[3]), dmg, efecto, 10, 0.0, magia_info[0], pot)
				var extra_tiros: int = Juego.mejora("doble")
				for k in extra_tiros:
					var oy := -6.0 if k == 0 else 6.0
					pelea.disparar(self, Color(magia_info[3]), dmg * 0.7, efecto, 8, oy, magia_info[0], pot)
				Sonido.tocar("magia", 1.15 - pot * 0.15)
			if t_estado >= 0.32 * dur_mult:
				_estado("quieto")
		"dolor":
			if t_estado >= 0.3:
				_estado("quieto")
		"caido":
			if t_estado >= 0.8:
				_estado("levanta")
				invuln = 1.0
		"levanta":
			if t_estado >= 0.25:
				_estado("quieto")
		"victoria":
			pass

## Elige el siguiente golpe del combo según si se pulsa hacia adelante
func _siguiente_golpe(adelante: bool) -> bool:
	var cadena: Array = CADENA_PATADAS if adelante else CADENA_PUNOS
	if combo_paso >= cadena.size():
		return false
	_empezar_golpe(cadena[combo_paso])
	combo_paso += 1
	return true

func _empezar_golpe(nombre_mov: String) -> void:
	golpe_actual = nombre_mov
	cola = false
	# 0.9.0 · cada golpe del combo te acerca un poco, para que el siguiente también llegue
	if combo_paso > 0 and tipo == "heroe":
		p.x += dir * 3.0
	_estado("golpe")
	var m: Dictionary = MOVIMIENTOS[nombre_mov]
	combo_tipos[m["tipo"]] = true
	Sonido.tocar("aire", 0.9 + combo_paso * 0.08)

func _dar_golpe(m: Dictionary) -> void:
	var mult: float = m["mult"]
	if "fuerza" in piel and piel_t > 0:
		mult *= 1.6
	var derriba: bool = m.get("derriba", false)
	var hits: Array = pelea.golpear(self, alcance + m["alc"], dano * mult, m["ret"], derriba)
	if m.get("dos_lados", false):
		dir = -dir
		hits.append_array(pelea.golpear(self, alcance + m["alc"], dano * mult, m["ret"], derriba))
		dir = -dir
	for h in hits:
		if m.has("lanza") and is_instance_valid(h) and h.estado == "volando":
			h.vz = m["lanza"]
	if not hits.is_empty():
		Juego.logro("primer_golpe")
		if combo_paso >= 3:
			Juego.logro("combo")
			if Juego.prueba:
				Juego.partida["combos3"] = int(Juego.partida.get("combos3", 0)) + 1
		if golpe_actual == "giro":
			Juego.logro("giro")
		if golpe_actual == "alta":
			Juego.logro("cielo")
		if combo_tipos.size() >= 2:
			Juego.logro("mixto")
	if "eco" in piel and piel_t > 0:
		pelea.disparar(self, Color(magia_info[3]), dano * 0.6, "atraviesa", 6, 0.0, magia_info[0], 0.8)

## Voltereta: rápida, breve invulnerabilidad y tiempo de espera
func _rodar(mov: Vector2) -> void:
	if cd_rueda > 0:
		Sonido.tocar("boton", 0.6)
		return
	if abs(mov.x) > 0.2:
		dir = 1 if mov.x > 0 else -1
	cd_rueda = 0.9
	invuln = max(invuln, 0.3)
	_estado("rueda")
	Sonido.tocar("rueda")
	Juego.logro("voltereta")

func _golpe_activo(alc: float, d: float, ret: float, der: bool, _tag: String) -> void:
	var hits: Array = pelea.golpear(self, alc, d, ret, der, golpeados)
	for h in hits:
		golpeados.append(h)
		Juego.logro("primer_golpe")
		if _tag == "patada":
			Juego.logro("patada")
		if _tag == "embestida":
			Juego.logro("embestida")

## Fuerza de la magia según las líneas: 1 débil, 2 normal, 3 muy fuerte
func potencia_magia() -> float:
	return [1.0, 1.0, 1.2, 1.6][clamp(int(Juego.heroe.get("lineas", 1)), 1, 3)]

func coste_magia() -> float:
	return max(10.0, 25.0 * (1.0 - 0.2 * Juego.mejora("ahorro")))

func _intentar_magia() -> void:
	if mana >= coste_magia():
		mana -= coste_magia()
		uso_magia = true
		Juego.logro("chispa")
		_estado("magia")
	else:
		Sonido.tocar("boton", 0.6)

func especial_listo() -> String:
	# sin la Segunda Piel aprendida, el botón especial es el golpe de escuela
	if not Juego.piel_lista():
		return "escuela" if linea >= 50 else ""
	if piel_t > 0 and Juego.invocar_listo():
		return "coronacion" if linea >= 100 else ""
	return "segunda" if linea >= 100 else ""

func _especial() -> void:
	var tipo_esp := especial_listo()
	match tipo_esp:
		"escuela":
			linea -= 50
			Juego.logro("escuela")
			pelea.golpe_escuela(self)
		"segunda":
			if not Juego.piel_lista():
				Juego.partida["poder_antes"] = Juego.partida.get("poder_antes", 0) + 1
			linea = 0
			var sp: Array = Mundo.SEGUNDA_PIEL[Juego.heroe["magia"]]
			piel = sp[2].duplicate()
			piel_t = 14.0
			Juego.logro("segunda")
			pelea.remate(self, null, Color(magia_info[3]), "SEGUNDA PIEL · " + sp[0], func():
				pelea.rayo_remate(self, Color(magia_info[3]))
				pelea.anunciar_poder("SEGUNDA PIEL", sp[0], sp[1], Color(magia_info[3])), "segunda")
		"coronacion":
			if not Juego.invocar_listo():
				Juego.partida["poder_antes"] = Juego.partida.get("poder_antes", 0) + 1
			linea = 0
			Juego.logro("coronacion")
			var v: Array = Mundo.VARAS[Juego.heroe["vara"]]
			pelea.remate(self, null, Color(v[6]), "INVOCAR · " + v[3], func(): pelea.coronacion(self), "coronacion")
		_:
			Sonido.tocar("boton", 0.6)

func ganar_linea(cant: float) -> void:
	if tipo != "heroe":
		return
	var mult := 1.4 if Juego.heroe["escuela"] == "S" else 1.0
	if piel_t > 0:
		mult *= 1.6
	linea = min(100.0, linea + cant * mult)

# ---------------------------------------------------------
# Inteligencia de enemigos y aliado
# ---------------------------------------------------------
func _ia(delta: float) -> void:
	match estado:
		"dolor":
			if t_estado >= 0.35:
				_estado("quieto")
			return
		"caido":
			if t_estado >= (1.0 if not jefe else 0.7):
				_estado("levanta")
				invuln = 0.6
			return
		"levanta":
			if t_estado >= 0.3:
				_estado("quieto")
			return
		"volando":
			return
		"ataque":
			_ia_ataque()
			return
		"carga", "golpe_suelo":
			_ia_suelo()
			return
		"embiste":
			# Garran se lanza hacia delante con el puño de cristal por delante
			p.x += dir * vel * 4.2 * delta
			var hh = pelea.heroe
			if not ya_golpeo and hh != null and is_instance_valid(hh) and abs(hh.p.x - p.x) < alcance + 6 and abs(hh.p.y - p.y) < 9:
				ya_golpeo = true
				pelea.golpear(self, alcance + 6, dano * 1.2, 110, true)
				Sonido.tocar("golpe_fuerte", 0.9)
			if t_estado >= 0.5 or p.x < pelea.cam + 10 or p.x > pelea.cam + pelea.ancho_vista() - 10:
				_estado("quieto")
			return
		"magia":
			if t_estado >= 0.3 and not ya_golpeo:
				ya_golpeo = true
				var c := Color("#c02848") if tipo == "villano" else (Color("#a040ff") if tipo == "traidor" else Color(adorno))
				if tipo in ["final", "final2"]:
					pelea.lanzamiento(self, c)
					pelea.disparar(self, c, dano, "quema", 9)
					pelea.disparar(self, c, dano * 0.8, "quema", 9, -12)
					pelea.disparar(self, c, dano * 0.8, "quema", 9, 12)
					Sonido.tocar("magia", 0.7)
					_estado("quieto")
					return
				if tipo in ["mano2", "mano2b"]:
					# hilos de sombra que atrapan; en su segunda forma lanza tres a la vez
					pelea.lanzamiento(self, c)
					pelea.disparar(self, c, dano, "atrapa", 9)
					if tipo == "mano2b":
						pelea.disparar(self, c, dano * 0.8, "atrapa", 9, -12)
						pelea.disparar(self, c, dano * 0.8, "atrapa", 9, 12)
					Sonido.tocar("cadenas", 1.3)
					_estado("quieto")
					return
				pelea.lanzamiento(self, c)
				pelea.disparar(self, c, dano * 1.1, "aturde" if tipo in ["rival", "campeon"] else ("congela" if tipo == "examinador" else ("atrapa" if tipo == "mercader" else "quema")), 8)
				if tipo in ["villano", "traidor"] and vida < vida_max * 0.5:
					pelea.disparar(self, c, dano, "quema", 8, -10)
					pelea.disparar(self, c, dano, "quema", 8, 10)
				Sonido.tocar("magia", 0.8)
			if t_estado >= 0.6:
				_estado("quieto")
			return
	var obj = pelea.objetivo_para(self)
	if obj == null:
		if tipo in ["aliado", "mascota"]:
			_seguir_heroe(delta)
		else:
			_estado("quieto")
		return
	cd -= delta
	t_habilidad -= delta
	var dx: float = obj.p.x - p.x
	var dy: float = obj.p.y - p.y
	dir = 1 if dx > 0 else -1
	# 0.9.6 · los enemigos normales también tienen otro movimiento: a media distancia se lanzan
	# de golpe hacia ti (una embestida corta); más a menudo en Difícil
	if not jefe and not tipo in ["aliado", "mascota", "ballestero", "hondero", "lanzaascuas"] and cd <= 0 \
			and abs(dy) < 8 and abs(dx) > alcance + 12 and abs(dx) < 90 \
			and randf() < [0.006, 0.012, 0.02][Juego.dificultad()]:
		_estado("embiste")
		cd = cd_max * 1.5
		return
	# habilidades especiales de jefes
	if jefe and t_habilidad <= 0:
		t_habilidad = randf_range(3.2, 5.5) if not tipo in ["mano1b", "mano2", "mano2b"] else randf_range(2.4, 3.8)
		var rj := randf()
		match tipo:
			"golem":
				# v0.7.10 · el gólem: pisotón, lluvia de rocas o picos de piedra que salen del suelo hacia ti
				if rj < 0.35:
					_estado("carga")
				elif rj < 0.7:
					for k in 3:
						pelea.zona(self, obj.p + Vector2((k - 1) * 40 + randf_range(-8, 8), randf_range(-6, 6)), 20.0, 0.9 + k * 0.2, dano * 0.8, "derriba", Color("#8a7a60"), "roca")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("golpe_fuerte", 0.5)
				else:
					for k in 4:
						var px: float = lerp(p.x, obj.p.x, (k + 1) / 4.0)
						pelea.zona(self, Vector2(px, lerp(p.y, obj.p.y, (k + 1) / 4.0)), 16.0, 0.5 + k * 0.18, dano * 0.7, "derriba", Color("#a08a60"), "pico")
					_estado("carga")
				return
			"capitan":
				# el capitán de los saqueadores: tajo a la carrera o abanico de cuchillos
				if rj < 0.5 and abs(dy) < 10:
					_estado("embiste")
					Sonido.tocar("aire", 0.8)
				elif abs(dy) < 14:
					pelea.lanzamiento(self, Color("#c8c8d0"))
					for k in 3:
						pelea.disparar(self, Color("#d8d8e0"), dano * 0.7, "", 5, (k - 1) * 11)
					Sonido.tocar("aire", 1.3)
					_estado("magia")
					ya_golpeo = true
				return
			"guardian":
				# el guardián de la biblioteca: pisotón, lluvia de páginas o un charco de tinta que pega
				if rj < 0.35:
					_estado("carga")
				elif rj < 0.7:
					for k in 4:
						pelea.zona(self, Vector2(obj.p.x + (k - 1.5) * 36, obj.p.y), 18.0, 0.8 + k * 0.2, dano * 0.7, "", Color("#f0e8d0"), "pilar")
					_estado("magia")
					ya_golpeo = true
					Sonido.repetir("pagina", 3, 0.2)
				else:
					pelea.zona(self, obj.p, 34.0, 0.85, dano * 0.6, "atrapa", Color("#203060"), "charco")
					_estado("magia")
					ya_golpeo = true
				return
			"caudillo":
				# el caudillo orco: pisotón, carga con los cuernos o lanza su hacha
				if rj < 0.35:
					_estado("carga")
				elif rj < 0.7 and abs(dy) < 10:
					_estado("embiste")
					Sonido.tocar("aire", 0.6)
				elif abs(dy) < 14:
					pelea.lanzamiento(self, Color("#a07a40"))
					pelea.disparar(self, Color("#b08850"), dano * 1.1, "aturde", 9)
					Sonido.tocar("aire", 0.9)
					_estado("magia")
					ya_golpeo = true
				return
			"prefecto":
				# el prefecto: "líneas de castigo" (una fila de sellos que cruza el suelo) o su magia
				if rj < 0.5:
					var hueco := randi() % 5
					for k in 5:
						if k != hueco:
							pelea.zona(self, Vector2(obj.p.x + (k - 2) * 30, obj.p.y), 16.0, 0.9, dano * 0.7, "aturde", Color(adorno), "sello")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("sello", 1.4)
					return
				if abs(dy) < 14:
					_estado("magia")
					return
			"examinador":
				# el examinador de hielo: columnas de hielo que caen o picos de hielo bajo tus pies
				if rj < 0.35:
					for k in 3:
						pelea.zona(self, Vector2(obj.p.x + (k - 1) * 42, obj.p.y), 20.0, 0.8 + k * 0.25, dano * 0.8, "congela", Color("#a0e0ff"), "pilar")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("hielo", 1.0)
					return
				if rj < 0.65:
					pelea.zona(self, obj.p, 24.0, 0.75, dano * 0.9, "congela", Color("#c0f0ff"), "pico")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("hielo", 1.2)
					return
				if abs(dy) < 14:
					_estado("magia")
					return
			"mercader":
				# el mercader: lanza monedas, desaparece en una nube de humo o te enreda con su magia
				if rj < 0.35 and abs(dy) < 14:
					pelea.lanzamiento(self, Color("#e0c040"))
					for k in 3:
						pelea.disparar(self, Color("#f0d050"), dano * 0.6, "", 4, (k - 1) * 9)
					Sonido.tocar("moneda", 1.0)
					_estado("magia")
					ya_golpeo = true
					return
				if rj < 0.65:
					var antes := p
					pelea.humo(antes)
					p.x = obj.p.x - obj.dir * 36
					p.y = obj.p.y
					invuln = 0.3
					pelea.humo(p)
					return
				if abs(dy) < 14:
					_estado("magia")
					return
			"mano1", "mano1b":
				# Garran: pisotón que hace temblar el suelo, o embestida con el guantelete
				if randf() < 0.5 or abs(dy) > 10:
					_estado("carga")
				else:
					_estado("embiste")
					Sonido.tocar("aire", 0.6)
				return
			"mano2", "mano2b":
				# Sorel no da golpes ni pisotones: todo lo hace con hilos
				var r := randf()
				if r < 0.3:
					# se deshace en hilos y reaparece a tu espalda
					var antes := p
					p.x = obj.p.x - obj.dir * 34
					p.y = obj.p.y
					invuln = 0.3
					pelea.hilo_visible(antes, p, Color(adorno))
					pelea.destello(self, Color(adorno))
				elif r < 0.6:
					# telaraña bajo tus pies: si sigues ahí cuando se cierra, te atrapa
					pelea.zona(self, obj.p, 30.0, 0.9, dano * 0.8, "atrapa", Color(adorno), "red")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("cadenas", 1.5)
				elif tipo == "mano2b" and r < 0.85:
					# lluvia de hilos: tres columnas caen del techo
					for k in 3:
						pelea.zona(self, Vector2(obj.p.x + (k - 1) * 46, obj.p.y), 22.0, 0.8 + k * 0.25, dano, "derriba", Color(adorno), "pilar")
					_estado("magia")
					ya_golpeo = true
					Sonido.repetir("cadenas", 3, 0.25, 1.6)
				elif abs(dy) < 14:
					_estado("magia")
				return
			"prefecto", "examinador", "mercader":
				if abs(dy) < 14:
					_estado("magia")
					return
			"visionario":
				# un Visionario no se esfuerza contigo: aparece a tu lado con un destello, o lanza su magia
				if rj < 0.4:
					p.x = obj.p.x - obj.dir * 30
					p.y = obj.p.y
					invuln = 0.3
					pelea.destello(self, Color(adorno))
					return
				if abs(dy) < 14:
					_estado("magia")
					return
			"rival", "campeon":
				# tu rival y los campeones: una carrera rápida con el puño, o su magia
				if rj < 0.4 and abs(dy) < 10:
					_estado("embiste")
					Sonido.tocar("aire", 1.1)
					return
				if tipo == "rival" and rj < 0.6:
					# salta hacia atrás para tomar distancia y dispara
					p.x -= dir * 40
					invuln = 0.25
					pelea.destello(self, Color(adorno))
				if abs(dy) < 14:
					_estado("magia")
					return
			"final", "final2":
				# se teletransporta, siembra sellos alrededor de ti o dispara su magia
				var rf := randf()
				if rf < 0.3:
					p.x = obj.p.x - obj.dir * 32
					p.y = obj.p.y
					invuln = 0.3
					pelea.destello(self, Color(adorno))
				elif rf < 0.65:
					var n := 3 if tipo == "final" else 5
					for k in n:
						var ang := TAU * k / n + randf() * 0.5
						var pz: Vector2 = obj.p + Vector2(cos(ang) * 40, sin(ang) * 14) if k > 0 else obj.p
						pelea.zona(self, pz, 22.0, 0.95 + k * 0.1, dano * 0.6, "derriba", Color(adorno), "sello")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("sello", 1.2)
				elif abs(dy) < 14:
					_estado("magia")
				return
			"villano", "traidor":
				if tipo == "villano" and rj < 0.3:
					# cadenas rojas que salen del suelo alrededor de ti
					for k in 3:
						var ang := TAU * k / 3.0 + randf()
						pelea.zona(self, obj.p + Vector2(cos(ang) * 30, sin(ang) * 10) if k > 0 else obj.p, 20.0, 0.9 + k * 0.15, dano * 0.7, "atrapa", Color("#c02848"), "sello")
					_estado("magia")
					ya_golpeo = true
					Sonido.tocar("cadenas", 1.0)
					return
				if randf() < 0.5:
					p.x = obj.p.x - obj.dir * 30
					p.y = obj.p.y
					invuln = 0.3
					pelea.destello(self, Color("#c02848") if tipo == "villano" else (Color(adorno) if tipo in ["mano2", "mano2b"] else Color("#a040ff")))
				else:
					_estado("magia")
					return
	# el villano final: a mitad de vida se pone su Segunda Piel, y casi al final invoca
	if tipo == "final2" and invoco == 0 and vida < vida_max * 0.55:
		invoco = 1
		vel *= 1.25
		dano *= 1.1
		cd_max *= 0.85
		pelea.villano_poder(self, "piel")
	if tipo == "final2" and invoco == 1 and vida < vida_max * 0.25:
		invoco = 2
		pelea.villano_poder(self, "invocar")
	if tipo == "villano" and invoco < 2 and vida < vida_max * (0.6 if invoco == 0 else 0.3):
		invoco += 1
		pelea.invocar_secuaces(self)
	if tipo == "traidor" and invoco < 1 and vida < vida_max * 0.8:
		invoco += 1
		pelea.invocar_secuaces(self, "lobo")
	if tipo == "examinador" and invoco < 1 and vida < vida_max * 0.5:
		invoco += 1
		pelea.invocar_secuaces(self, "alumno")
	if tipo in ["capitan", "prefecto", "mercader", "guardian", "caudillo"] and invoco < 1 and vida < vida_max * 0.5:
		invoco += 1
		pelea.invocar_secuaces(self, {"capitan": "saqueador", "prefecto": "muneco", "mercader": "carterista", "guardian": "libro", "caudillo": "goblin"}[tipo])
	# Disparos a distancia de alumnos y del rival
	if (tipo in ["alumno", "rival", "prefecto", "examinador", "campeon", "mercader", "visionario"] and randf() < 0.01 or tipo in ["ballestero", "hondero", "lanzabruma", "lanzaascuas", "lanzadagas"] and randf() < 0.03) and abs(dy) < 6 and abs(dx) > 60 and cd <= 0 and pelea.magia_libre(self):
		cd = cd_max * 1.5
		_estado("magia")
		return
	var quiero_x: float = obj.p.x - sign(dx) * (alcance - 2)
	var puede_atacar: bool = pelea.turno_ataque(self)
	if not puede_atacar and equipo == 1:
		quiero_x = obj.p.x - sign(dx) * (alcance + 26)
	var ex := quiero_x - p.x
	var ey := dy
	var v := vel * (0.6 if tipo in ["gelatina", "tinta"] and int(anim_t * 2) % 2 == 0 else 1.0)
	if abs(ex) > 3 or abs(ey) > 3:
		if estado != "camina":
			_estado("camina")
		p.x += clamp(ex, -1, 1) * v * delta
		p.y += clamp(ey, -1, 1) * v * 0.6 * delta
	elif estado != "quieto":
		_estado("quieto")
	if puede_atacar and abs(dx) <= alcance + 2 and abs(dy) <= 6 and cd <= 0:
		# en dificultades altas atacan más seguido
		cd = cd_max * randf_range(0.7, 1.1) * [1.0, 0.85, 0.6][Juego.dificultad()]
		_estado("ataque")

## El compañero camina detrás del héroe a corta distancia y se para cuando él se para
func _seguir_heroe(delta: float) -> void:
	var h = pelea.heroe
	if h == null or not is_instance_valid(h):
		_estado("quieto")
		return
	var lado: int = -h.dir
	var meta := Vector2(h.p.x + lado * 26, clamp(h.p.y + 8, 112, 172))
	if tipo == "mascota":
		meta = Vector2(h.p.x + lado * 18, clamp(h.p.y - 6, 112, 172))
	var ex := meta.x - p.x
	var ey := meta.y - p.y
	var lejos: bool = abs(ex) > 60
	if abs(ex) > 6 or abs(ey) > 4:
		if estado != "camina":
			_estado("camina")
		var v := vel * ((3.6 if abs(ex) > 80 else 1.9) if lejos else 1.35)
		p.x += clamp(ex / 10.0, -1, 1) * v * delta
		p.y += clamp(ey / 6.0, -1, 1) * v * 0.6 * delta
		dir = 1 if ex > 0 else -1
	else:
		if estado != "quieto":
			_estado("quieto")
		dir = h.dir

func _ia_ataque() -> void:
	var preparar := 0.28 if not tipo in ["golem", "guardian", "orco", "caudillo", "mano1", "mano1b"] else 0.46
	if tipo in ["aliado", "rival", "campeon", "mascota"]:
		preparar = 0.2
	if t_estado >= preparar and not ya_golpeo:
		ya_golpeo = true
		if tipo == "mascota" and Juego.prueba:
			Juego.partida["mascota_ataques"] = Juego.partida.get("mascota_ataques", 0) + 1
			if pelea.mini.get("solo", false):
				Juego.partida["mascota_en_solo"] = Juego.partida.get("mascota_en_solo", 0) + 1
		var derriba := tipo in ["golem", "guardian", "villano", "traidor", "final2"] or (tipo in ["rival", "campeon"] and randf() < 0.3) or (tipo == "orco" and randf() < 0.5) or (tipo == "caudillo" and randf() < 0.6) or (tipo in ["mano1", "mano1b"] and randf() < 0.5)
		var h = pelea.heroe
		if h != null and is_instance_valid(h) and h.estado == "rueda" and abs(h.p.x - p.x) < alcance + 8 and abs(h.p.y - p.y) < 9:
			Juego.logro("esquiva")
		pelea.golpear(self, alcance, dano, 90 if derriba else 30, derriba)
		Sonido.tocar("aire", 0.8)
	if t_estado >= preparar + 0.3:
		_estado("quieto")

func _ia_suelo() -> void:
	if estado == "carga":
		if t_estado >= 0.9:
			_estado("golpe_suelo")
			pelea.onda_suelo(self)
	elif t_estado >= 0.5:
		_estado("quieto")

# ---------------------------------------------------------
# Recibir golpes
# ---------------------------------------------------------
func recibir(cant: float, desde: float, retroceso: float, derriba: bool, atacante = null) -> void:
	if not puede_ser_golpeado():
		return
	if tipo in ["aliado", "mascota"]:
		cant = 0
	if tipo == "heroe":
		if "coraza" in piel and piel_t > 0:
			cant *= 0.4
		if pelea.escudo_t > 0:
			cant = 0
		recibio_dano = recibio_dano or cant > 0
		racha = 0
		ganar_linea(cant * 0.6)
	vida -= cant
	dano_total += cant
	if tipo == "traidor" and vida <= vida_max * float(pelea.mini.get("huye", 0.5)):
		# el encapuchado nunca cae aquí: cuando lo hieres lo bastante, huye
		vida = vida_max * float(pelea.mini.get("huye", 0.5))
		pelea.traidor_huye(self)
		return
	if desde != 0:
		dir = -int(sign(desde))
	if atacante != null and atacante.tipo == "heroe":
		atacante.ganar_linea(4)
	if vida <= 0:
		vida = 0
		vz = 150
		z = max(z, 0.1)
		empuje = desde * 120
		_estado("volando")
		if tipo != "heroe":
			_morir_pronto()
		else:
			pelea.heroe_caido()
		return
	# v0.8.9.1 · tras recibir un golpe tienes un instante de protección (en Difícil, más corto),
	# para que varios enemigos no te encadenen golpes sin que puedas hacer nada
	if tipo == "heroe" and cant > 0:
		invuln = max(invuln, [0.7, 0.55, 0.3][Juego.dificultad()])
	# y al enemigo que golpeas le cuesta un momento devolverte el golpe
	if equipo == 1 and atacante != null and atacante.equipo == 0 and not jefe:
		cd = max(cd, 0.55)
	if jefe and not derriba:
		aguante += 1
		t_aguante = 1.2
		if aguante < 4:
			destello = 0.08
			return
		aguante = 0
		derriba = true
	empuje = desde * retroceso
	if derriba or z > 0:
		vz = 120
		z = max(z, 0.1)
		_estado("volando")
	else:
		_estado("dolor")

func _morir_pronto() -> void:
	var tw := get_tree().create_timer(0.7)
	tw.timeout.connect(_morir)

func _morir() -> void:
	if muerto:
		return
	muerto = true
	vida = 0
	pelea.enemigo_vencido(self)

# ---------------------------------------------------------
# Dibujo
# ---------------------------------------------------------
func actualizar_sprite() -> void:
	position = Vector2(round(p.x), round(p.y))
	z_index = int(p.y)
	sombra.position = Vector2(0, 0)
	sprite.flip_h = dir < 0
	if estado == "golpe" and golpe_actual == "giro" and t_estado > 0.08 and t_estado < 0.2:
		sprite.flip_h = not sprite.flip_h
	var tex: Texture2D = _textura()
	sprite.texture = tex
	var w := tex.get_width()
	var h := tex.get_height()
	sprite.position = Vector2(-w * ESCALA / 2.0, (-h + 1) * ESCALA - round(z))
	if tipo in ["diablillo", "libro", "mascota"]:
		sprite.position.y -= 8 + sin(anim_t * 6) * 2
	if tipo == "mano2b":
		# la Tejedora flota
		sprite.position.y -= 7 + sin(anim_t * 3) * 2
	if tipo == "final2":
		# la Línea Prohibida también flota
		sprite.position.y -= 5 + sin(anim_t * 2.5) * 2
	sprite.modulate = color_actual()

## El color del personaje se calcula de nuevo en cada fotograma a partir de su estado,
## así nunca se queda pintado (antes, al terminar la quemadura, se quedaba rojo).
func color_actual() -> Color:
	var c := Color.WHITE
	if destello > 0:
		c = Color(1.6, 1.6, 1.6)
	elif congelado > 0:
		c = Color(0.6, 0.9, 1.4)
	elif quemado > 0:
		c = Color(1.4, 0.75, 0.55) if int(anim_t * 8) % 2 == 0 else Color(1.15, 0.95, 0.85)
	elif aturdido > 0:
		c = Color(1.25, 1.25, 0.75) if int(anim_t * 8) % 2 == 0 else Color.WHITE
	elif tipo == "heroe" and piel_t > 0:
		c = Color(magia_info[3]).lightened(0.5) if int(anim_t * 10) % 2 == 0 else Color.WHITE
	if tipo == "heroe":
		if invuln > 0:
			c.a = 0.5 if int(anim_t * 16) % 2 == 0 else 1.0
	elif not muerto and (estado in ["caido", "levanta"] or invuln > 0):
		# en el suelo o levantándose no recibe daño: parpadea para que se note
		c.a = 0.3 if int(anim_t * 14) % 2 == 0 else 1.0
	return c

func _pose() -> String:
	match estado:
		"quieto", "levanta": return "quieto"
		"camina": return "camina"
		"golpe":
			match golpe_actual:
				"jab": return "golpe1"
				"jab2": return "golpe2"
				_: return golpe_actual
		"rueda": return "rueda"
		"pisoton": return "pisoton"
		"patada": return "patada"
		"salto": return "salto"
		"magia": return "magia"
		"dolor", "volando": return "dolor"
		"caido": return "suelo"
		"victoria": return "victoria"
		"ataque": return "golpe1" if t_estado > 0.25 else "quieto"
		"carga": return "magia"
		"embiste": return "golpe1"
	return "quieto"

func _textura() -> Texture2D:
	var fase := int(anim_t * (10 if estado == "camina" else 3))
	if estado == "rueda":
		fase = int(t_estado * 20)
	match tipo:
		"gelatina", "tinta":
			return Arte.gelatina(ropa, fase if estado != "dolor" else 2)
		"libro":
			return Arte.libro(int(anim_t * 8), ropa)
		"diablillo":
			return Arte.diablillo(int(anim_t * 8))
		"mascota":
			return Arte.mascota(int(anim_t * 4), estado == "ataque")
		"final", "final2":
			# v0.7.10 · el villano verdadero tiene su propio dibujo
			var pose_v := "quieto"
			if estado == "camina":
				pose_v = "camina"
			elif estado == "ataque" and t_estado > 0.15:
				pose_v = "ataque"
			elif estado in ["magia", "carga"]:
				pose_v = "magia"
			return Arte.villano_final(pose_v, int(anim_t * (6 if estado == "camina" else 3)), tipo == "final2")
		"mano2", "mano2b":
			var pose_s := "quieto"
			if estado == "camina":
				pose_s = "camina"
			elif estado == "ataque" and t_estado > 0.15:
				pose_s = "ataque"
			elif estado in ["magia", "carga"]:
				pose_s = "magia"
			return Arte.sorel(pose_s, int(anim_t * (6 if estado == "camina" else 3)), tipo == "mano2b")
		"lancero", "ballestero":
			var pose_l := "quieto"
			if estado == "camina":
				pose_l = "camina"
			elif estado == "magia":
				pose_l = "magia"
			elif estado == "ataque" and t_estado > 0.25:
				pose_l = "ataque"
			return Arte.soldado(tipo, pose_l, int(anim_t * 6))
		"minero", "hondero":
			var pose_v := "quieto"
			if estado == "camina":
				pose_v = "camina"
			elif estado == "magia":
				pose_v = "magia"
			elif estado == "ataque":
				pose_v = "ataque" if t_estado > 0.25 else "carga"
			return Arte.montanes(tipo, pose_v, int(anim_t * 6))
		"arponero", "lanzabruma":
			var pose_i := "quieto"
			if estado == "camina":
				pose_i = "camina"
			elif estado == "magia":
				pose_i = "magia"
			elif estado == "ataque" and t_estado > 0.25:
				pose_i = "ataque"
			return Arte.isleno(tipo, pose_i, int(anim_t * 6))
		"forjador", "lanzaascuas":
			var pose_c := "quieto"
			if estado == "camina":
				pose_c = "camina"
			elif estado == "magia":
				pose_c = "magia"
			elif estado == "ataque":
				pose_c = "ataque" if t_estado > 0.25 else "carga"
			return Arte.cenizano(tipo, pose_c, int(anim_t * 6))
		"corsario", "lanzadagas":
			var pose_r := "quieto"
			if estado == "camina":
				pose_r = "camina"
			elif estado == "magia":
				pose_r = "magia"
			elif estado == "ataque" and t_estado > 0.2:
				pose_r = "ataque"
			return Arte.mareno(tipo, pose_r, int(anim_t * 6))
		"goblin", "orco", "lobo", "caudillo", "mano1", "mano1b":
			var pose_m := "quieto"
			if estado == "camina":
				pose_m = "camina"
			elif estado == "carga":
				pose_m = "carga"
			elif estado == "embiste" or (estado in ["ataque", "golpe_suelo"] and t_estado > (0.45 if tipo in ["orco", "caudillo", "mano1", "mano1b"] else 0.2)):
				pose_m = "ataque"
			var fase_m := int(anim_t * (8 if tipo == "lobo" else 6))
			match tipo:
				"goblin": return Arte.goblin(pose_m, fase_m)
				"orco": return Arte.orco(pose_m, fase_m)
				"caudillo": return Arte.caudillo(pose_m, fase_m)
				"mano1", "mano1b": return Arte.mano1(pose_m, fase_m, tipo == "mano1b")
				_: return Arte.lobo(pose_m, fase_m)
		"muneco":
			return Arte.muneco(int(anim_t * 4), estado in ["dolor", "volando", "caido"])
		"golem", "guardian":
			var pose := "quieto"
			if estado == "carga":
				pose = "carga"
			elif estado in ["ataque", "golpe_suelo"]:
				pose = "ataque" if t_estado > 0.3 or estado == "golpe_suelo" else "carga"
			elif estado in ["dolor", "volando", "caido"]:
				pose = "dolor"
			return Arte.golem(pose, int(anim_t * 2), tipo == "guardian")
	return Arte.personaje(ap, ropa, adorno, _pose(), fase, extra)
