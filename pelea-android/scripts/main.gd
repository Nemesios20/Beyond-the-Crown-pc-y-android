extends Node
## Pantallas del juego y orden de la historia.

const Dialogo := preload("res://scripts/dialogo.gd")
const Historia := preload("res://scripts/historia.gd")
const Pelea := preload("res://scripts/pelea.gd")
const Fondo := preload("res://scripts/fondo.gd")
const Menu := preload("res://scripts/menu.gd")
const Intro := preload("res://scripts/intro.gd")
const VillanoCine := preload("res://scripts/villano_cine.gd")
const VaraCine := preload("res://scripts/vara_cine.gd")
const TituloCapitulo := preload("res://scripts/titulo_capitulo.gd")
const CamaraCine := preload("res://scripts/camara_cine.gd")
const PartidaCine := preload("res://scripts/partida_cine.gd")
const Escoba := preload("res://scripts/escoba.gd")
const ReinoCine := preload("res://scripts/reino_cine.gd")
const Epilogo := preload("res://scripts/epilogo.gd")

var pantalla: Node = null
var capa_toast: CanvasLayer
var aspecto := {}
var nuevos_logros: Array = []
# pruebas automáticas
var historias_prueba := 0
var objetivo_prueba := 10
var informe: Array = []
var reintentos := 0
## Selector de etapa para pruebas (solo en la versión web)
var modo_prueba := false
var en_galeria := false   # viendo escenas sueltas (solo en la web)
var empezar_en := 0       # capítulo elegido en "Elegir capítulo" (0 = desde el principio)
var vara_galeria := 0
var sel := {"etapa": 0, "escuela": 0, "lineas": 0, "magia": 0, "vara": 0, "poderes": 0, "animal": 0, "reino": 0}
## Opciones extra del selector de pruebas (después de los capítulos)
const ENTRENOS_PRUEBA := [["Entreno · 2ª Piel", "piel"], ["Entreno · INVOCAR", "invocar"], ["Entreno · INVOCAR 2ª oport.", "invocar2"], ["Vuelo en escoba", "escoba"], ["Castillo · Sorel", "sorel"], ["Castillo · Villano final", "final"]]
var t_prueba := 0

func _ready() -> void:
	get_window().theme = _tema()
	# 0.9.6 · tablets: en pantallas más "cuadradas" que 16:9 el juego se centra con bandas arriba y abajo;
	# en celulares alargados (20:9) se sigue ensanchando para llenar la pantalla
	_ajustar_pantalla()
	get_window().size_changed.connect(_ajustar_pantalla)
	capa_toast = CanvasLayer.new()
	capa_toast.layer = 50
	add_child(capa_toast)
	Juego.logro_desbloqueado.connect(_toast)
	if Juego.prueba:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--historias="):
				objetivo_prueba = int(a.split("=")[1])
		t_prueba = Time.get_ticks_msec()
		_nueva_historia_prueba()
	else:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--captura="):
				_captura(a.split("=")[1])
				return
		titulo()

## Modo de capturas para revisar pantallas (solo para pruebas)
func _captura(que: String) -> void:
	Juego.rng.seed = 7
	seed(7)
	aspecto = {"genero": "F", "pelo": 6, "peinado": 1, "ojos": 5, "piel": 2}
	Juego.nuevo_heroe(aspecto)
	Juego.heroe["clase"] = "Noble"
	Juego.heroe["noble"] = Mundo.NOBLES[3]
	Juego.heroe["apellido"] = Mundo.NOBLES[3][0]
	Juego.heroe["lineas"] = 3
	Juego.heroe["vara"] = 3
	Juego.heroe["magia"] = "Nacimiento de Estrellas"
	Juego.heroe["escuela"] = "S"
	Juego.crear_personajes()
	match que:
		"titulo": titulo()
		"titulo_web":
			Juego.forzar_web = true
			titulo()
		"intro": intro(titulo)
		"prueba1": _prueba(1)
		"prueba2": _prueba(2)
		"tentacion":
			Juego.partida["rel"] = {"familia": -2, "amigo": -2, "amigo2": -1, "mentor": -1}
			var l := [Historia.L("narrador", "Esa noche, tu amigo te pide ayuda. (Una opción de ejemplo con consecuencias.)", [["Ayudar.", "promesa"], ["No ayudar.", "nopromesa"]])]
			l.append_array(Historia.antes_ruinas())
			dialogo(l, 2, titulo)
			for k in 60:
				await get_tree().create_timer(0.3).timeout
				if pantalla == null or not is_instance_valid(pantalla) or not pantalla.has_method("_tocar"):
					return
				if pantalla.esperando_opcion and k > 12:
					pantalla._elegir(pantalla.lineas[pantalla.i]["op"][1][1])
				elif not pantalla.esperando_opcion and k % 4 == 0:
					pantalla._tocar()
		"continuar":
			Juego.guardar_partida("pelea|4", aspecto)
			titulo()
			get_tree().create_timer(2.0).timeout.connect(func():
				print("PARTIDA GUARDADA: ", Juego.leer_partida().get("punto", "nada"))
				continuar()
				get_tree().create_timer(0.5).timeout.connect(func(): print("CONTINUÓ EN LA ETAPA ", Juego.etapa, " con ", Juego.heroe["nombre"])))
		"duelo":
			var p = Pelea.new()
			p.mini = Historia.pelea_de("pelear_rival")
			_cambiar(p)
		"opciones_pelea":
			dialogo([Historia.L("heroe", "(¿Qué le respondes a {R}?)", [["Ignorarlo y seguir caminando.", "ignorar"], ["Pelear con {R} aquí mismo.", "pelear_rival"], ["Retarlo: \"Nos vemos en el torneo.\"", "retar"]])], 4, titulo)
		"creador": creador()
		"destino": destino()
		"a_mi_gusto":
			a_mi_gusto()
		"sprites_ahora":
			# guarda cómo se ven hoy cinco personajes, para compararlos con la propuesta de diseño
			var gente := [
				[{"genero": "M", "pelo": 1, "peinado": 0, "ojos": 0, "piel": 1}, "E", "Escarcha"],
				[{"genero": "F", "pelo": 4, "peinado": 3, "ojos": 1, "piel": 0}, "W", "Fuego"],
				[{"genero": "M", "pelo": 2, "peinado": 1, "ojos": 2, "piel": 3}, "S", "Trueno"],
				[{"genero": "M", "pelo": 0, "peinado": 2, "ojos": 0, "piel": 2}, "W", "Fuego"],
				[{"genero": "M", "pelo": 6, "peinado": 0, "ojos": 0, "piel": 1, "adulto": true}, "", "Trueno"],
			]
			for k in gente.size():
				var g: Array = gente[k]
				var e: Dictionary = Mundo.ESCUELAS[g[1]] if g[1] != "" else {"color": Color("#e8e0c8"), "claro": Color("#ffd700")}
				var tex := Arte.personaje(g[0], e["color"], e["claro"], "quieto", 0, {"varita": Color(Mundo.magia(g[2])[3])})
				tex.get_image().save_png(OS.get_environment("SALIDA_SPRITES") + "/ahora%d.png" % k)
			get_tree().quit()
		"logros": logros()
		"como": como_jugar()
		"examen": examen()
		"final": final()
		"dialogo": dialogo(Historia.prologo(), 0, titulo)
		"caras":
			var l := [Historia.L("amigo", "¡Lo logramos! Gracias por venir conmigo."), Historia.L("rival", "Esto no ha terminado. La próxima vez será distinto."),
				Historia.L("mentor", "...Lo siento. No pude llegar a tiempo."), Historia.L("amigo", "¿¡Qué es eso que baja del cielo!?"),
				Historia.L("heroe", "Tranquilos. Vamos juntos."), Historia.L("villano", "Jaja. Qué tiernos.")]
			dialogo(l, 4, titulo)
			for k in 6:
				await get_tree().create_timer(2.2).timeout
				if pantalla != null and is_instance_valid(pantalla) and pantalla.has_method("_tocar"):
					pantalla._tocar()
		"opciones":
			var l := Historia.escena3()
			dialogo(l.slice(l.size() - 6), 1, titulo)
		"selector":
			selector_prueba()
		"qte_piel", "qte_invocar":
			Juego.heroe["lineas"] = 3
			Juego.heroe["vara"] = 2
			entrenamiento("piel" if que == "qte_piel" else "invocar", func(_e): pass)
		"qte_tipos":
			Juego.heroe["lineas"] = 3
			Juego.heroe["vara"] = 5
			entrenamiento("piel", func(_e): pass)
			pantalla.demo = true
			pantalla.t_orden = 2.2
		"qte_input":
			# prueba de toques reales: simula el dedo para cada tipo de orden
			Juego.heroe["lineas"] = 3
			Juego.heroe["vara"] = 5
			for modo in ["piel", "invocar"]:
				var hecho := [false, false]
				entrenamiento(modo, func(e): hecho[0] = true; hecho[1] = e)
				var q = pantalla
				var ultimo := -1
				var tiempo := 0.0
				while not hecho[0] and tiempo < 90.0:
					await get_tree().process_frame
					tiempo += get_process_delta_time()
					if not is_instance_valid(q):
						break
					if q.estado == "orden" and q.n != ultimo:
						ultimo = q.n
						var tipo: String = q.actual["tipo"]
						var p: Vector2 = q.actual["pos"]
						match tipo:
							"toca":
								q._gui_input(_raton(p, true)); q._gui_input(_raton(p, false))
							"rafaga":
								for k in q.veces_rafaga:
									q._gui_input(_raton(p, true)); q._gui_input(_raton(p, false))
							"desliza":
								q._gui_input(_raton(p, true))
								var m := InputEventMouseMotion.new()
								m.position = p + q.actual["dir"] * 80
								q._gui_input(m)
								q._gui_input(_raton(p + q.actual["dir"] * 80, false))
							"manten":
								q._gui_input(_raton(p, true))
								var meta: float = q.actual["zona"] + 0.1
								while is_instance_valid(q) and q.estado == "orden" and q.actual["lleno"] < meta:
									await get_tree().process_frame
								if is_instance_valid(q) and q.estado == "orden":
									q._gui_input(_raton(p, false))
				print("QTE_INPUT ", modo, ": terminado=", hecho[0], " exito=", hecho[1], " tiempo=", snappedf(tiempo, 0.1))
			get_tree().quit()
		"selector_entreno":
			sel["etapa"] = Juego.CAPITULOS.size() + 1
			sel["lineas"] = 2
			selector_prueba()
		"galeria":
			galeria()
		"galeria_uno":
			# un remate y un final, esperando a que terminen solos
			galeria()
			await get_tree().create_timer(1.0).timeout
			_preparar_galeria()
			_ver_remate(0, "golem", "jefe")
			await get_tree().create_timer(9.0).timeout
			print("GALERIA vuelve sola: ", en_galeria and not "heroe" in pantalla)
		"capitulos_todos":
			# empieza una historia en cada capítulo (como "Elegir capítulo") y busca errores
			for k in range(2, Juego.CAPITULOS.size() + 1):
				aspecto = Juego.apariencia_al_azar()
				Juego.nuevo_heroe(aspecto)
				empezar_en = k
				print("CAPITULO salta a ", k)
				_comenzar()
				await get_tree().create_timer(6.0).timeout
			print("CAPITULOS OK")
			titulo()
			await get_tree().create_timer(1.0).timeout
			elegir_capitulo()
		"maldita":
			_preparar_galeria()
			en_galeria = false
			dialogo(Historia.vara_maldita(), 8, titulo)
		"elegir":
			Juego.datos["capitulos"] = 6
			titulo()
			await get_tree().create_timer(1.5).timeout
			elegir_capitulo()
		"reinicio":
			# "Empezar otra vida": la escena debe cortarse justo ahí, sin llegar a los bandidos
			Juego.nuevo_heroe(Juego.apariencia_al_azar())
			Juego.heroe["maldicion"] = "Maldición del Eco"
			Juego.crear_personajes()
			Juego.partida["reiniciar"] = false
			var lin := Historia.infancia()
			var d = Dialogo.new()
			d.configurar(lin, 3)
			_cambiar(d)
			var fin := [false]
			d.terminado.connect(func(): fin[0] = true)
			while not d.esperando_opcion:
				d._tocar()
				await get_tree().process_frame
			var antes: int = d.lineas.size() - d.i - 1
			d._elegir("reiniciar")
			var despues: int = d.lineas.size() - d.i - 1
			for k in 30:
				if fin[0]:
					break
				d._tocar()
				await get_tree().process_frame
			print("PRUEBA REINICIO: quedaban %d líneas, tras elegir quedan %d, el diálogo terminó: %s -> %s" % [antes, despues, fin[0], "OK" if fin[0] and despues <= 2 else "FALLO"])
			get_tree().quit()
		"sucesos":
			# todos los sucesos de la vida, uno tras otro
			Juego.nuevo_heroe(Juego.apariencia_al_azar())
			Juego.crear_personajes()
			for k in Mundo.SUCESOS.size():
				print("SUCESO ", k, ": ", Historia.efecto_suceso(Mundo.SUCESOS[k][1]))
			print("SUCESOS partida: ", Juego.partida)
			pelear(8)
		"galeria_todas":
			# abre cada escena de la galería, espera un poco y vuelve: busca errores
			galeria()
			var n := 0
			for grupo in _escenas_galeria():
				for e in grupo[1]:
					await get_tree().create_timer(0.6).timeout
					print("GALERIA abre: ", e[0])
					_preparar_galeria()
					e[1].call()
					await get_tree().create_timer(5.0).timeout
					galeria()
					n += 1
			print("GALERIA OK ", n)
		"frontera":
			var pf = Pelea.new()
			pf.mini = {"olas": [{"x": 0, "e": ["caudillo", "orco", "goblin", "lobo"], "jefe": "caudillo"}], "fondo": 8, "titulo": "La frontera", "vida": 3.0}
			_cambiar(pf)
		"monstruos":
			# los monstruos nuevos, para verlos de cerca
			var pm = Pelea.new()
			pm.mini = {"olas": [{"x": 0, "e": ["goblin", "orco", "lobo", "goblin", "lobo"]}], "fondo": 0, "titulo": "Monstruos", "vida": 1.0}
			add_child(pm)
		"memoria":
			# cuántas imágenes guarda el juego mientras peleas (para encontrar fugas de memoria)
			pelear(0)
			for k in 6:
				await get_tree().create_timer(10.0).timeout
				print("MEMORIA %ds: imagenes=%d memoria=%.1f MB" % [(k + 1) * 10, Arte.cache.size(), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])
			get_tree().quit()
		"logros_borrar":
			logros()
			await get_tree().process_frame
			var hb2: HBoxContainer = pantalla.find_children("*", "HBoxContainer", true, false)[-1]
			_confirmar_borrar(hb2)
		"cine_voz", "cine_despedida", "cine_juramento", "cine_vuelo", "cine_transforma", "cine_transforma2", "cine_revive", "cine_libera", "cine_malditas":
			Juego.asegurar_traidor()
			var pc = PartidaCine.new()
			pc.modo = que.substr(5)
			add_child(pc)
			for k in 4:
				await get_tree().create_timer(3.0).timeout
				if not is_instance_valid(pc) or pc.n + 1 >= pc.planos.size():
					break
				pc.n += 1
				pc._empezar_plano()
		"escoba":
			Juego.asegurar_traidor()
			var ve = Escoba.new()
			ve.piloto = true
			add_child(ve)
		"vara_noble", "vara_ciudad":
			Juego.heroe["clase"] = "Noble" if que == "vara_noble" else "Clase normal"
			Juego.heroe["vara"] = 3
			var vn = VaraCine.new()
			add_child(vn)
			for k in 7:
				await get_tree().create_timer(3.0).timeout
				if not is_instance_valid(vn):
					break
				vn.n += 1
				vn._empezar_plano()
		"intro_corta":
			var ic = Intro.new()
			ic.planos = Intro.PLANOS_CORTA
			add_child(ic)
		"pelea_mano":
			Juego.asegurar_traidor()
			Juego.heroe["piel_ok"] = true
			var pm = Pelea.new()
			pm.mini = Historia.MANO1_B.duplicate(true)
			_cambiar(pm)
		"pelea_mascota":
			Juego.partida["mascota"] = true
			pelear(0)
		"escoba_frontera", "escoba_ruinas":
			Juego.asegurar_traidor()
			var vf = Escoba.new()
			vf.piloto = true
			vf.destino = que.substr(7)
			add_child(vf)
		"entrada_escoba":
			Juego.partida["entrada"] = "escoba"
			pelear(8)
		"entrada_camina":
			pelear(0)
		"reino_aurenmark", "reino_valderach", "reino_isla", "reino_cenizal", "reino_mareluz":
			var nom_r: String = {"reino_aurenmark": "Aurenmark", "reino_valderach": "Valderach", "reino_isla": "Isla Brumosa", "reino_cenizal": "Cenizal", "reino_mareluz": "Mareluz"}[que]
			Juego.heroe["villano"]["reino"] = nom_r
			var rc = ReinoCine.new()
			rc.reino = nom_r
			add_child(rc)
			for k in 3:
				await get_tree().create_timer(5.0).timeout
				if not is_instance_valid(rc) or rc.n + 1 >= rc.planos.size():
					break
				rc.n += 1
				rc._empezar_plano()
		"soldados":
			var ps = Pelea.new()
			ps.mini = {"olas": [{"x": 0, "e": ["lancero", "ballestero", "lancero", "ballestero"]}], "fondo": 2, "titulo": "Soldados de Aurenmark", "vida": 1.0}
			Juego.heroe["villano"]["reino"] = "Aurenmark"
			_cambiar(ps)
		"ruinas_aurenmark":
			Juego.heroe["villano"]["reino"] = "Aurenmark"
			pelear(2)
		"mineros":
			var pm = Pelea.new()
			pm.mini = {"olas": [{"x": 0, "e": ["minero", "hondero", "minero", "hondero"]}], "fondo": 2, "titulo": "Mineros de Valderach", "vida": 1.0}
			Juego.heroe["villano"]["reino"] = "Valderach"
			_cambiar(pm)
		"ruinas_valderach":
			Juego.heroe["villano"]["reino"] = "Valderach"
			pelear(2)
		"islenos":
			var pi = Pelea.new()
			pi.mini = {"olas": [{"x": 0, "e": ["arponero", "lanzabruma", "arponero", "lanzabruma"]}], "fondo": 2, "titulo": "Gente de Isla Brumosa", "vida": 1.0}
			Juego.heroe["villano"]["reino"] = "Isla Brumosa"
			_cambiar(pi)
		"ruinas_isla":
			Juego.heroe["villano"]["reino"] = "Isla Brumosa"
			pelear(2)
		"cenizanos":
			var pcz = Pelea.new()
			pcz.mini = {"olas": [{"x": 0, "e": ["forjador", "lanzaascuas", "forjador", "lanzaascuas"]}], "fondo": 2, "titulo": "Gente de Cenizal", "vida": 1.0}
			Juego.heroe["villano"]["reino"] = "Cenizal"
			_cambiar(pcz)
		"ruinas_cenizal":
			Juego.heroe["villano"]["reino"] = "Cenizal"
			pelear(2)
		"marenos":
			var pmz = Pelea.new()
			pmz.mini = {"olas": [{"x": 0, "e": ["corsario", "lanzadagas", "corsario", "lanzadagas"]}], "fondo": 2, "titulo": "Gente de Mareluz", "vida": 1.0}
			Juego.heroe["villano"]["reino"] = "Mareluz"
			_cambiar(pmz)
		"ruinas_mareluz":
			Juego.heroe["villano"]["reino"] = "Mareluz"
			pelear(2)
		"patio_e", "patio_w", "patio_s":
			Juego.heroe["escuela"] = que.right(1).to_upper()
			var pp = Pelea.new()
			pp.mini = Historia.PELEA_CLASE.duplicate(true)
			pp.mini["olas"] = [{"x": 0, "e": ["alumno", "alumno"]}]
			_cambiar(pp)
		"retratos_jefes":
			# 0.9.2 · los primeros planos nuevos, ampliados, para revisarlos
			var cont2 := Control.new()
			cont2.set_anchors_preset(Control.PRESET_FULL_RECT)
			var fondo2 := ColorRect.new()
			fondo2.color = Color("#30283a")
			fondo2.set_anchors_preset(Control.PRESET_FULL_RECT)
			cont2.add_child(fondo2)
			var vis := Juego.apariencia_al_azar()
			vis["genero"] = "M"; vis["pelo"] = 2; vis["adulto"] = true
			var lista := [
				Arte.primer_plano(Arte.mano1("quieto", 0, false), 30),
				Arte.primer_plano(Arte.sorel("quieto", 0, false, false), 26),
				Arte.primer_plano(Arte.sorel("quieto", 0, false, true), 26),
				Arte.primer_plano(Arte.villano_final("quieto", 0, false), 30),
				Arte.primer_plano(Arte.villano_final("quieto", 0, true), 30),
				Arte.retrato(vis, Color("#e8e8f0"), Color("#ffd700"), {"insignia": Color("#ffd700")}),
				Arte.retrato(vis, Color("#2a1838"), Color("#8040c0"), {"capucha": Color("#241430"), "mascara": Color("#140c18")}),
				Arte.personaje(vis, Color("#2a1838"), Color("#8040c0"), "quieto", 0, {"capucha": Color("#241430"), "mascara": Color("#140c18"), "capa": Color("#1a0c24")}),
			]
			for i in lista.size():
				var tr2 := TextureRect.new()
				tr2.texture = lista[i]
				tr2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
				tr2.position = Vector2((i % 4) * 158 + 6, (i / 4) * 178 + 6)
				tr2.size = Vector2(150, 170)
				cont2.add_child(tr2)
			add_child(cont2)
		"hoja_ropa":
			# 0.8.9 · hoja de personajes ampliados para revisar la ropa
			var cont := Control.new()
			cont.set_anchors_preset(Control.PRESET_FULL_RECT)
			var fondo_h := ColorRect.new()
			fondo_h.color = Color("#7a9a7a")
			fondo_h.set_anchors_preset(Control.PRESET_FULL_RECT)
			cont.add_child(fondo_h)
			var k := 0
			for esc in ["E", "W", "S"]:
				for gen in ["M", "F"]:
					for est in 4:
						var ap := Juego.apariencia_al_azar()
						ap["genero"] = gen
						ap["estilo"] = est
						var col: Color = Mundo.ESCUELAS[esc]["color"]
						var tr := TextureRect.new()
						tr.texture = Arte.personaje(ap, col, Mundo.ESCUELAS[esc]["claro"], "quieto", 0, {})
						tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
						tr.position = Vector2((k % 12) * 52 + 6, (k / 12) * 72 + 6)
						tr.size = Vector2(48, 64)
						tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						cont.add_child(tr)
						k += 1
			_cambiar(cont)
		"consejo":
			var pc = Pelea.new()
			pc.mini = Historia.PRUEBA1.duplicate(true)
			_cambiar(pc)
		"paso_mareluz":
			Juego.heroe["villano"]["reino"] = "Mareluz"
			Juego.partida["incognito"] = true
			dialogo(Historia.paso_frontera().slice(2), 11, titulo)
		"paso_cenizal":
			Juego.heroe["villano"]["reino"] = "Cenizal"
			Juego.partida["incognito"] = true
			dialogo(Historia.paso_frontera().slice(2), 11, titulo)
		"rumbo":
			Juego.heroe["villano"]["reino"] = "Valderach"
			dialogo(Historia.rumbo_reino(), 4, titulo)
		"paso":
			Juego.heroe["villano"]["reino"] = "Isla Brumosa"
			Juego.asegurar_traidor()
			Juego.partida["incognito"] = true
			dialogo(Historia.paso_frontera().slice(2), 11, func(): dialogo(Historia.tras_paso(), 11, titulo))
		"paso_mentor":
			Juego.heroe["villano"]["reino"] = "Isla Brumosa"
			Juego.partida["incognito"] = true
			dialogo(Historia.tras_paso().slice(1), 11, titulo)
		"jefe_golem", "jefe_examinador", "jefe_mercader", "jefe_guardian", "jefe_capitan", "jefe_caudillo", "jefe_prefecto":
			# v0.7.10 · para ver los ataques propios de cada jefe
			var tj: String = que.substr(5)
			var pj = Pelea.new()
			pj.mini = {"olas": [{"x": 0, "e": [tj], "jefe": tj}], "fondo": 2, "titulo": "Prueba de jefe", "vida": 1.0, "solo": true}
			_cambiar(pj)
		"pelea_final", "pelea_final2":
			Juego.asegurar_traidor()
			Juego.heroe["piel_ok"] = true
			var pf = Pelea.new()
			pf.mini = (Historia.FINAL_B if que == "pelea_final2" else Historia.FINAL_A).duplicate(true)
			_cambiar(pf)
			if que == "pelea_final2":
				# baja su vida para ver la Segunda Piel y el INVOCAR del villano
				await get_tree().create_timer(4.0).timeout
				if is_instance_valid(pf) and pf.jefe_activo != null:
					pf.jefe_activo.vida = pf.jefe_activo.vida_max * 0.5
				await get_tree().create_timer(3.0).timeout
				if is_instance_valid(pf) and pf.jefe_activo != null:
					pf.jefe_activo.vida = pf.jefe_activo.vida_max * 0.24
		"pelea_mano2", "pelea_mano2a":
			Juego.asegurar_traidor()
			Juego.heroe["piel_ok"] = true
			var pm2 = Pelea.new()
			pm2.mini = (Historia.MANO2_B if que == "pelea_mano2" else Historia.MANO2_A).duplicate(true)
			_cambiar(pm2)
		"saltar9", "saltar10", "saltar11":
			# empezar en el capítulo 9 o 10 (como "Elegir capítulo") con un héroe al azar
			Juego.nuevo_heroe(Juego.apariencia_al_azar())
			Juego.heroe["lineas"] = 3
			_saltar_a_capitulo(int(que.substr(6)))
		"camara", "camara_otro":
			# la cámara de las varas, plano a plano (avanza sola cada 3 segundos)
			Juego.asegurar_traidor()
			_forzar_traidor(que == "camara")
			var cc = CamaraCine.new()
			add_child(cc)
			for k in 11:
				await get_tree().create_timer(3.0).timeout
				if not is_instance_valid(cc):
					return
				cc.n = k + 1
				cc._empezar_plano()
		"practica":
			Juego.asegurar_traidor()
			Juego.heroe["piel_ok"] = true
			var pp = Pelea.new()
			pp.mini = Historia.SEMANA_PELEA.duplicate(true)
			_cambiar(pp)
		"robo":
			Juego.asegurar_traidor()
			dialogo(Historia.academia_robo(), 4, titulo)
		"intro_bajan", "intro_guardan":
			var it = Intro.new()
			_cambiar(it)
			it.n = 6 if que == "intro_bajan" else 7
			it.call_deferred("_empezar_plano")
		"lineas_grande", "lineas_grande2":
			# retratos grandes, para ver bien las líneas (las 7 formas y los 3 recorridos)
			var g2 := GridContainer.new()
			g2.columns = 5
			add_child(g2)
			for k in 10:
				var ap := Juego.apariencia_al_azar()
				var m := k + (10 if que == "lineas_grande2" else 0)
				ap["lineas"] = [3, 2, 3, 1, 2, 3, 2, 3, 2, 3][k]
				ap["simbolo"] = m % 7
				ap["ruta"] = (m / 7 + m) % 3
				ap["lados"] = m % 2
				ap["magia"] = Mundo.MAGIAS[(m * 5) % Mundo.MAGIAS.size()][0]
				ap["piel"] = m % Mundo.PIELES.size()
				var tr2 := TextureRect.new()
				tr2.custom_minimum_size = Vector2(126, 176)
				tr2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				var e2: Dictionary = Mundo.ESCUELAS[["E", "W", "S"][k % 3]]
				tr2.texture = Arte.retrato(ap, e2["color"], e2["claro"])
				g2.add_child(tr2)
				var lb := Label.new()
				lb.text = "%s · %s" % [["recta", "curva", "ola", "rayo", "llama", "espiral", "rama"][m % 7], ["ojo-lado", "pómulo", "ojo-barbilla"][(m / 7 + m) % 3]]
				lb.position = Vector2((k % 5) * 126 + 4, (k / 5) * 176 + 2)
				lb.add_theme_font_size_override("font_size", 10)
				add_child(lb)
		"varitas", "varitas_magia":
			# todas las varitas: 22 magias, o las 15 Magic Canes + las malditas + Visionario + la prohibida
			var g3 := GridContainer.new()
			g3.columns = 9
			add_child(g3)
			var lista: Array = []
			if que == "varitas_magia":
				for m in Mundo.MAGIAS:
					lista.append([m[0], {"varita": Color(m[3])}])
			else:
				for i in Mundo.VARAS.size():
					lista.append([Mundo.VARAS[i][0].split(" ")[0], {"vara": Color(Mundo.VARAS[i][6])}])
				for i in 4:
					lista.append(["maldita %d" % i, {"varita": Color("#c02040"), "estilo_vara": "maldita%d" % i}])
				lista.append(["Visionario", {"varita": Color("#ffe890"), "estilo_vara": "visionario"}])
				lista.append(["PROHIBIDA", {"varita": Color("#a040ff"), "estilo_vara": "prohibida"}])
			var ap3 := Juego.apariencia_al_azar()
			for k in lista.size():
				var cel := Control.new()
				cel.custom_minimum_size = Vector2(70, 64)
				g3.add_child(cel)
				for j in 2:
					var tr3 := TextureRect.new()
					tr3.texture = Arte.personaje(ap3, Color("#3050a0"), Color("#80b0ff"), ["quieto", "magia"][j], 0, lista[k][1])
					tr3.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					tr3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					tr3.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
					tr3.position = Vector2(j * 34 - 4, 12)
					tr3.size = Vector2(60, 48)
					cel.add_child(tr3)
				var lb3 := Label.new()
				lb3.text = lista[k][0]
				lb3.add_theme_font_size_override("font_size", 9)
				lb3.position = Vector2(2, 0)
				cel.add_child(lb3)
		"lineas_cara":
			# un retrato y un muñeco por cada número de líneas y cada símbolo
			var g := GridContainer.new()
			g.columns = 8
			add_child(g)
			for fila in 3:
				for k in 8:
					var ap := Juego.apariencia_al_azar()
					ap["lineas"] = [1, 2, 3, 2, 3, 2, 3, 4][k]
					ap["simbolo"] = (k + fila * 3) % 7
					ap["ruta"] = (k + fila) % 3
					ap["lados"] = (k + fila) % 2
					ap["magia"] = Mundo.MAGIAS[(k * 3 + fila) % Mundo.MAGIAS.size()][0]
					var tr := TextureRect.new()
					tr.custom_minimum_size = Vector2(78, 110) if fila == 2 else Vector2(78, 118)
					if fila == 2:
						fila = 2
					tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					var esc_c: Dictionary = Mundo.ESCUELAS[["E", "W", "S"][k % 3]]
					tr.texture = Arte.retrato(ap, esc_c["color"], esc_c["claro"]) if fila < 2 else Arte.personaje(ap, esc_c["color"], esc_c["claro"], "quieto")
					g.add_child(tr)
		"intro_mundo":
			var it = Intro.new()
			_cambiar(it)
			it.n = 3
			it.call_deferred("_empezar_plano")
		"hogares":
			for cl in ["Pueblerino", "Clase normal", "Noble"]:
				Juego.heroe["clase"] = cl
				pelear(3)
				await get_tree().create_timer(1.5).timeout
		"pueblo", "patio":
			pelear(3 if que == "pueblo" else 4)
			await get_tree().create_timer(2.5).timeout
			var hp = pantalla.heroe
			var tipos_cap := ["saqueador", "capitan", "saqueador"] if que == "pueblo" else ["muneco", "prefecto", "muneco"]
			for k in 3:
				var en = pantalla._crear(tipos_cap[k], 1, hp.p + Vector2(70 + k * 40, (k - 1) * 18))
				en.dir = -1
		"mercado", "biblioteca":
			pelear(5 if que == "mercado" else 6)
			await get_tree().create_timer(2.5).timeout
			var hp2 = pantalla.heroe
			var tipos2 := ["carterista", "mercader", "contrabandista", "carterista"] if que == "mercado" else ["libro", "guardian", "tinta", "libro"]
			for k in 4:
				var en2 = pantalla._crear(tipos2[k], 1, hp2.p + Vector2(60 + k * 36, (k % 3 - 1) * 18))
				en2.dir = -1
		"caida_final":
			pelear(2)
			await get_tree().create_timer(1.0).timeout
			pantalla._mostrar_caida()
		"disenos":
			# muestrario: chicos arriba, chicas abajo, con peinados, accesorios y ropa distintos
			var c := _pantalla_base(4, 0.55)
			var grid := GridContainer.new()
			grid.columns = 9
			grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			grid.offset_left = 8; grid.offset_top = 6
			c.add_child(grid)
			var ec: Dictionary = Mundo.ESCUELAS["E"]
			for fila in 4:
				for k in 9:
					var ap := {"genero": "M" if fila < 2 else "F", "pelo": (k + fila * 3) % Mundo.PELOS.size(), "peinado": k, "ojos": k % Mundo.OJOS.size(), "piel": (k + fila) % 4, "accesorio": k, "estilo": (k + fila) % 4}
					var tr := TextureRect.new()
					tr.custom_minimum_size = Vector2(68, 84)
					tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					var esc_c: Dictionary = Mundo.ESCUELAS[["E", "W", "S"][k % 3]]
					tr.texture = Arte.retrato(ap, esc_c["color"], esc_c["claro"]) if fila % 2 == 0 else Arte.personaje(ap, esc_c["color"], esc_c["claro"], "quieto")
					grid.add_child(tr)
		"epilogo_visionario", "epilogo_reconocido", "epilogo_derrota", "epilogo_tirano", "epilogo_sombra":
			match que:
				"epilogo_visionario":
					Juego.partida["prueba1"] = true
					Juego.partida["prueba2"] = true
				"epilogo_derrota": Juego.partida["derrota_final"] = true
				"epilogo_tirano": Juego.partida["camino"] = "tirano"
				"epilogo_sombra": Juego.partida["camino"] = "sombra"
			epilogo()
		"capitulo":
			capitulo(2, titulo)
		"infancia":
			Juego.heroe["maldicion"] = "Maldición del Eco"
			Juego.heroe["marcas"] = 2
			dialogo(Historia.infancia(), 3, titulo)
		"examen_intro":
			dialogo(Historia.examen_intro(), 13, examen)
			for k in 6:
				await get_tree().create_timer(1.5).timeout
				if pantalla != null and is_instance_valid(pantalla) and pantalla.has_method("_tocar"):
					pantalla._tocar()
		"caida_torneo":
			pelear(1)
			await get_tree().create_timer(1.0).timeout
			pantalla._mostrar_caida()
		"jefe_suelo", "quemado":
			pelear(1)
			await get_tree().create_timer(1.5).timeout
			var hj = pantalla.heroe
			for a in pantalla.actores.duplicate():
				if a != hj and a.tipo != "aliado":
					a.queue_free()
			var jf = pantalla._crear("rival", 1, hj.p + Vector2(40, 0))
			jf.dir = -1
			if que == "quemado":
				hj.quemado = 2.0
				return
			await get_tree().create_timer(0.3).timeout
			jf.recibir(5, 1, 60, true, hj)
			for k in 30:
				await get_tree().create_timer(0.1).timeout
				if is_instance_valid(jf):
					jf.p.x = hj.p.x + 20
					jf.p.y = hj.p.y
					pantalla._avisar_inmune(hj, 30)
		"vara":
			Juego.heroe["lineas"] = 3
			Juego.heroe["vara"] = 3
			Juego.heroe["escuela"] = ""
			var vc = VaraCine.new()
			add_child(vc)
		"sonidos":
			for n2 in Sonido.sonidos:
				var st: AudioStreamWAV = Sonido.sonidos[n2]
				var d: PackedByteArray = st.data
				var pico := 0.0
				var suma := 0.0
				var cuantos := d.size() / 2
				for i2 in cuantos:
					var v: float = abs(d.decode_s16(i2 * 2)) / 32767.0
					pico = max(pico, v)
					suma += v * v
				print("SFX %-13s dur=%.2f pico=%.2f rms=%.3f" % [n2, cuantos / 22050.0, pico, sqrt(suma / cuantos)])
				st.save_to_wav("user://sfx_" + n2 + ".wav")
			print("SFX CARPETA ", ProjectSettings.globalize_path("user://"))
			for c in ["titulo", "intro", "pueblo", "patio", "bosque", "mercado", "biblioteca", "torneo", "ruinas", "jefe", "final", "caida", "vara"]:
				var cs = Sonido._cancion(c)
				print("MUSICA %s -> %s" % [c, "%.1f s" % cs.get_length() if cs != null else "FALTA"])
			get_tree().quit()
		"pasado":
			# revisa el recuerdo de las 15 varas y los planos nuevos
			Juego.heroe["lineas"] = 3
			Juego.heroe["escuela"] = ""
			var lista := []
			for k in 15:
				lista.append([k, 3, 6.0])
			lista += [[3, 2, 1.0], [3, 2, 3.0], [3, 4, 1.5], [3, 4, 4.0]]
			for item in lista:
				Juego.heroe["vara"] = item[0]
				var vc2 = VaraCine.new()
				add_child(vc2)
				vc2.n = item[1]
				vc2._empezar_plano()
				vc2.t = item[2]
				vc2.texto.visible_characters = -1
				await get_tree().create_timer(0.4).timeout
				vc2.queue_free()
		"remate_duelo", "remate_coloso", "remate_corte", "remate_segunda", "remate_coronacion", "remate_villano", "remate_tormenta", "remate_combo", "remate_espejo", "remate_red", "remate_eclipse", "remate_eco":
			Juego.asegurar_traidor()
			Juego.heroe["lineas"] = 3
			Juego.heroe["vara"] = 0 if que == "remate_coronacion" else Juego.heroe["vara"]
			Juego.heroe["magia"] = "Fuego"
			pelear(1)
			await get_tree().create_timer(1.5).timeout
			var hr = pantalla.heroe
			var tipo_r: String = {"remate_duelo": "rival", "remate_coloso": "golem", "remate_corte": "capitan", "remate_villano": "villano", "remate_tormenta": "golem", "remate_espejo": "mano1b", "remate_red": "mano2b", "remate_eclipse": "villano", "remate_eco": "villano"}.get(que, "rival")
			var jr = pantalla._crear(tipo_r, 1, hr.p + Vector2(60, 0))
			jr.dir = -1
			var modo_r: String = {"remate_segunda": "segunda", "remate_coronacion": "coronacion", "remate_villano": "villano", "remate_tormenta": "jefe_tormenta", "remate_combo": "jefe_combo", "remate_espejo": "mano_espejo", "remate_red": "mano_red", "remate_eclipse": "villano_eclipse", "remate_eco": "villano_eco"}.get(que, "jefe")
			var nombre_r: String = {"remate_segunda": "SEGUNDA PIEL · Llama Viva", "remate_coronacion": "INVOCAR · " + Mundo.VARAS[0][3]}.get(que, "¡Ha caído!")
			pantalla.remate(hr, jr, Color(Mundo.magia("Fuego")[3]) if modo_r != "coronacion" else Color(Mundo.VARAS[0][6]), nombre_r, Callable(), modo_r)
		"escena3", "escena3_perdido":
			if que == "escena3_perdido":
				Juego.partida["torneo_perdido"] = true
			# la escena animada avanza sola para poder grabarla
			dialogo(Historia.escena3(), 1, titulo)
			for k in 40:
				await get_tree().create_timer(2.0).timeout
				if pantalla == null or not is_instance_valid(pantalla) or not pantalla.has_method("_tocar"):
					return
				if pantalla.esperando_opcion:
					pantalla._elegir("gritar")
				else:
					pantalla._tocar()
		"pasado0", "pasado1", "pasado2", "pasado3", "pasado4":
			Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[int(que[-1])]
			var vc = VillanoCine.new()
			add_child(vc)
		"plano_avaricia":
			# el recuerdo de la avaricia, plano a plano (avanza solo cada 3 segundos)
			Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[4]
			var vc = VillanoCine.new()
			add_child(vc)
			for k in 3:
				await get_tree().create_timer(3.0).timeout
				vc.n = k + 1
				vc._empezar_plano()
		"final_normal", "final_tirano":
			Juego.partida["camino"] = "tirano" if que == "final_tirano" else ""
			Juego.partida["aliado"] = "amigo2"
			dialogo(Historia.escena_final(), 2, titulo)
			for k in 40:
				await get_tree().create_timer(2.2).timeout
				if pantalla == null or not is_instance_valid(pantalla) or not pantalla.has_method("_tocar"):
					return
				pantalla._tocar()
		"magia1", "magia2", "magia3":
			Juego.heroe["lineas"] = int(que[-1])
			Juego.heroe["magia"] = ["Fuego", "Escarcha", "Trueno"][int(que[-1]) - 1]
			if int(que[-1]) < 3:
				Juego.heroe["vara"] = -1
			pelear(0)
			for k in 200:
				await get_tree().create_timer(0.25).timeout
				if pantalla == null or not is_instance_valid(pantalla) or pantalla.heroe == null:
					return
				pantalla.heroe.mana = 100
				pantalla.heroe.dir = 1
				if que == "magia2" and k % 6 == 0:
					# un muñeco delante para ver el golpe de la magia
					pantalla._crear("gelatina", 1, pantalla.heroe.p + Vector2(70, 0))
				if pantalla.heroe.estado in ["quieto", "camina"]:
					pantalla.heroe._intentar_magia()
		"remate", "remate_corona", "remate_villano":
			Juego.heroe["lineas"] = 3 if que == "remate_corona" else 2
			Juego.heroe["magia"] = "Trueno"
			if que != "remate_corona":
				Juego.heroe["vara"] = -1
			pelear(2)
			await get_tree().create_timer(1.0).timeout
			var hr = pantalla.heroe
			var v = pantalla._crear("villano", 1, hr.p + Vector2(110, 0))
			v.dir = -1
			await get_tree().create_timer(0.8).timeout
			match que:
				"remate":
					hr.linea = 100
					hr._especial()
				"remate_corona":
					hr.piel_t = 10.0
					hr.linea = 100
					hr._especial()
				"remate_villano":
					v.jefe = true
					v.recibir(9999, 1, 50, true, hr)
		"objetos":
			pelear(0)
			await get_tree().create_timer(0.5).timeout
			var h = pantalla.heroe
			h.vida = h.vida_max * 0.5
			pantalla._crear_objeto("caja", h.p + Vector2(40, 0))
			pantalla._crear_objeto("farol", h.p + Vector2(80, -18))
			pantalla._crear_objeto("barril", h.p + Vector2(110, 16))
			pantalla.soltar("comida", h.p + Vector2(150, 0))
			pantalla.soltar("cristal", h.p + Vector2(175, 10))
		"pelea", "pausa", "caida", "aliado":
			pelear(2 if que == "aliado" else 0)
			await get_tree().create_timer(1.0).timeout
			if que == "pausa":
				pantalla.mostrar_pausa()
			elif que == "caida":
				pantalla._mostrar_caida()

func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#2a2148")
	normal.border_color = Color("#e8d9a8")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate()
	hover.bg_color = Color("#3c2f66")
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#e8d9a8")
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color("#f4eedd"))
	t.set_color("font_pressed_color", "Button", Color("#140f24"))
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_color", "Label", Color("#f4eedd"))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#140f24e8")
	panel.border_color = Color("#e8d9a8")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 16
	panel.content_margin_right = 16
	panel.content_margin_top = 12
	panel.content_margin_bottom = 12
	t.set_stylebox("panel", "PanelContainer", panel)
	return t

func _ajustar_pantalla() -> void:
	var v := get_window().size
	if v.y <= 0:
		return
	var alargada: bool = float(v.x) / float(v.y) >= 16.0 / 9.0 - 0.01
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if alargada else Window.CONTENT_SCALE_ASPECT_KEEP

func _cambiar(n: Node) -> void:
	Sonido.cortar()
	if pantalla != null:
		pantalla.queue_free()
	pantalla = n
	add_child(n)
	_fundido()

## 0.8.9 · Al cambiar de pantalla, la nueva aparece desde negro en un instante (sin cortes bruscos)
var _velo_fundido: ColorRect = null
func _fundido() -> void:
	if Juego.prueba:
		return
	if _velo_fundido == null or not is_instance_valid(_velo_fundido):
		var capa := CanvasLayer.new()
		capa.layer = 120
		add_child(capa)
		_velo_fundido = ColorRect.new()
		_velo_fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
		_velo_fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capa.add_child(_velo_fundido)
	_velo_fundido.color = Color(0.03, 0.02, 0.06, 1.0)
	var tw := create_tween()
	tw.tween_property(_velo_fundido, "color:a", 0.0, 0.28)

func _pantalla_base(etapa_fondo: int = 0, oscuro: float = 0.45) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var f = Fondo.new()
	f.etapa = etapa_fondo
	f.scale = Vector2(2, 2)
	c.add_child(f)
	c.set_meta("fondo", f)
	var velo := ColorRect.new()
	velo.color = Color(0.04, 0.03, 0.08, oscuro)
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(velo)
	_cambiar(c)
	return c

func _boton(padre: Node, texto: String, accion: Callable, alto: int = 46) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, alto)
	b.pressed.connect(func(): accion.call())
	padre.add_child(b)
	return b

func _label(padre: Node, texto: String, tam: int = 16, color: Color = Color("#f4eedd"), centro: bool = false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if padre is HBoxContainer:
		# en una fila de botones, el texto no puede partirse letra a letra: va en una línea y ocupa lo que sobra
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centro:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	padre.add_child(l)
	return l

func _contorno(l: Label, tam: int = 8) -> void:
	l.add_theme_constant_override("outline_size", tam)
	l.add_theme_color_override("font_outline_color", Color("#140f24"))

# =========================================================
# TÍTULO
# =========================================================
# =========================================================
# SELECTOR DE ETAPA (para probar, solo en la web)
# =========================================================
func selector_prueba() -> void:
	modo_prueba = false
	if aspecto.is_empty():
		aspecto = Juego.apariencia_al_azar()
	var c := _pantalla_base(1, 0.7)
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 24; hb.offset_right = -24; hb.offset_top = 8; hb.offset_bottom = -8
	hb.add_theme_constant_override("separation", 16)
	c.add_child(hb)
	var vista := TextureRect.new()
	vista.custom_minimum_size = Vector2(130, 0)
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hb.add_child(vista)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	hb.add_child(col)
	_label(col, "Probar una etapa", 18, Color("#9ad8ff"))
	var ayuda := _label(col, "", 11, Color("#d8cfee"))
	var escuelas := ["E", "W", "S"]
	var filas := [
		["Capítulo", "etapa", ["1 · Pueblo", "2 · Patio", "3 · Bosque", "4 · Mercado", "5 · Biblioteca", "6 · Torneo", "7 · Ruinas", "8 · Pruebas"] + ENTRENOS_PRUEBA.map(func(x): return x[0])],
		["Escuela", "escuela", escuelas.map(func(e): return Mundo.ESCUELAS[e]["corto"])],
		["Líneas", "lineas", ["1 línea", "2 líneas", "3 líneas"]],
		["Magia", "magia", Mundo.MAGIAS.map(func(m): return m[0])],
		["Magic Cane", "vara", Mundo.VARAS.map(func(v): return v[0])],
		["Poderes", "poderes", ["Ya aprendidos", "Sin aprender"]],
		["Animal mágico", "animal", ["No", "Sí, pelea conmigo"]],
		["Reino del villano", "reino", Mundo.REINOS],
	]
	var ref := [null]
	var etiquetas := {}
	for fdat in filas:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 6)
		col.add_child(fila)
		var nom := _label(fila, fdat[0], 13)
		nom.custom_minimum_size = Vector2(86, 0)
		var clave: String = fdat[1]
		var opciones: Array = fdat[2]
		var valor := Label.new()
		valor.custom_minimum_size = Vector2(190, 0)
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		valor.clip_text = true
		etiquetas[clave] = [valor, opciones, fila]
		for d in [-1, 1]:
			var b := Button.new()
			b.text = "<" if d < 0 else ">"
			b.custom_minimum_size = Vector2(44, 27)
			b.pressed.connect(func():
				sel[clave] = (sel[clave] + d + opciones.size()) % opciones.size()
				ref[0].call())
			fila.add_child(b)
			if d < 0:
				fila.add_child(valor)
	var refrescar := func():
		for k in etiquetas:
			etiquetas[k][0].text = etiquetas[k][1][sel[k]]
		# qué se prueba con cada entrenamiento
		var n_cap: int = Juego.CAPITULOS.size()
		match sel["etapa"] - n_cap:
			0: ayuda.text = "Entrenamiento de la Segunda Piel (2.º año, con tu mentor). Necesita 2 o 3 líneas. No te puedes rendir."
			1: ayuda.text = "Entrenamiento del INVOCAR (la vara te habla). Necesita 3 líneas. Difícil: puedes reintentar o rendirte."
			2: ayuda.text = "Segunda oportunidad del INVOCAR, antes de las ruinas. Aún más difícil. Necesita 3 líneas."
			_: ayuda.text = "Elige la etapa y tu personaje. \"Poderes\": si ya sabes usar la 2ª Piel y el INVOCAR."
		# la Magic Cane solo existe con 3 líneas
		etiquetas["vara"][2].modulate.a = 1.0 if sel["lineas"] == 2 else 0.3
		var m: Array = Mundo.MAGIAS[sel["magia"]]
		etiquetas["magia"][0].add_theme_color_override("font_color", Color(m[3]))
		var e: Dictionary = Mundo.ESCUELAS[escuelas[sel["escuela"]]]
		var ex := {}
		if sel["lineas"] == 2:
			ex["vara"] = Color(Mundo.VARAS[sel["vara"]][6])
		else:
			ex["varita"] = Color(m[3])
		vista.texture = Arte.personaje(aspecto, e["color"], e["claro"], "magia", 0, ex)
	ref[0] = refrescar
	refrescar.call()
	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 8)
	col.add_child(botones)
	_boton(botones, "Otro aspecto", func():
		aspecto = Juego.apariencia_al_azar()
		ref[0].call(), 32)
	_boton(botones, "Volver", titulo, 32)
	var ir := _boton(botones, "¡Pelear! >", _empezar_prueba, 32)
	ir.add_theme_color_override("font_color", Color("#ffe38a"))

# =========================================================
# VER ESCENAS (solo en la web): cada cinemática y escena por separado
# =========================================================
func galeria() -> void:
	en_galeria = true
	modo_prueba = true
	Juego.galeria = true
	Sonido.musica("titulo")
	var c := _pantalla_base(1, 0.75)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 24; vb.offset_right = -24; vb.offset_top = 8; vb.offset_bottom = -8
	vb.add_theme_constant_override("separation", 6)
	c.add_child(vb)
	_label(vb, "Ver escenas", 22, Color("#9ad8ff"))
	_label(vb, "Toca una escena para verla. Al terminar vuelves aquí. Usa el personaje del selector de pruebas.", 12, Color("#d8cfee"))
	# la Magic Cane que se verá en sus escenas
	var fila_vara := HBoxContainer.new()
	fila_vara.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(fila_vara)
	var nombre_vara := Label.new()
	nombre_vara.custom_minimum_size = Vector2(300, 0)
	nombre_vara.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre_vara.add_theme_font_size_override("font_size", 13)
	var poner_vara := func():
		nombre_vara.text = "Magic Cane %d/15: %s" % [vara_galeria + 1, Mundo.VARAS[vara_galeria][0]]
		nombre_vara.add_theme_color_override("font_color", Color(Mundo.VARAS[vara_galeria][6]))
	for d in [-1, 1]:
		var b := Button.new()
		b.text = "<" if d < 0 else ">"
		b.custom_minimum_size = Vector2(40, 28)
		b.pressed.connect(func():
			vara_galeria = posmod(vara_galeria + d, 15)
			poner_vara.call())
		fila_vara.add_child(b)
		if d < 0:
			fila_vara.add_child(nombre_vara)
	poner_vara.call()
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 4)
	scroll.add_child(lista)
	for grupo in _escenas_galeria():
		var tit := _label(lista, grupo[0], 14, Color("#ffe38a"))
		tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var grid := GridContainer.new()
		grid.columns = 3
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 4)
		lista.add_child(grid)
		for e in grupo[1]:
			var b := Button.new()
			b.text = e[0]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 30)
			b.add_theme_font_size_override("font_size", 12)
			b.clip_text = true
			var accion: Callable = e[1]
			b.pressed.connect(func():
				Sonido.tocar("boton")
				_preparar_galeria()
				accion.call())
			grid.add_child(b)
	var volver := _boton(vb, "Volver", titulo, 32)
	volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

## Antes de cada escena: un personaje de prueba nuevo, con 3 líneas y la Magic Cane elegida
func _preparar_galeria() -> void:
	_heroe_de_prueba()
	Juego.heroe["lineas"] = 3
	Juego.heroe["vara"] = vara_galeria
	Juego.heroe["piel_ok"] = true
	Juego.heroe["invocar_ok"] = true
	Juego.partida["aliado"] = "amigo2"
	reintentos = 0

func _ver_cine(nodo: Node) -> void:
	_cambiar(nodo)
	nodo.termino.connect(func():
		pantalla = null
		galeria())

func _ver_final(flags: Dictionary) -> void:
	for k in flags:
		Juego.partida[k] = flags[k]
	var ep = Epilogo.new()
	ep.fin = Juego.final()
	_ver_cine(ep)

func _ver_remate(etapa: int, tipo: String, modo: String) -> void:
	# empieza una pelea, pone al rival delante y lanza la escena; al terminar vuelve aquí
	pelear(etapa)
	await get_tree().create_timer(1.0).timeout
	if not en_galeria or pantalla == null or not is_instance_valid(pantalla) or not "heroe" in pantalla:
		return
	var hr = pantalla.heroe
	var j = pantalla._crear(tipo, 1, hr.p + Vector2(70, 0))
	j.dir = -1
	var h: Dictionary = Juego.heroe
	var color := Color(Mundo.magia(h["magia"])[3])
	var nombre := "¡Ha caído!"
	match modo:
		"segunda": nombre = "SEGUNDA PIEL · " + Mundo.SEGUNDA_PIEL[h["magia"]][0]
		"coronacion":
			nombre = "INVOCAR · " + Mundo.VARAS[h["vara"]][3]
			color = Color(Mundo.VARAS[h["vara"]][6])
	pantalla.remate(hr, j, color, nombre, func():
		if en_galeria:
			galeria(), modo)

func _escenas_galeria() -> Array:
	return [
		["Cinemáticas", [
			["Introducción completa", func(): _ver_cine(Intro.new())],
			["Introducción corta", func():
				var ic = Intro.new()
				ic.planos = Intro.PLANOS_CORTA
				_ver_cine(ic)],
			["Historia del mundo", func():
				var it = Intro.new()
				_ver_cine(it)
				it.n = 3
				it.call_deferred("_empezar_plano")],
			["Las 15 varas bajan del cielo", func():
				var it2 = Intro.new()
				_ver_cine(it2)
				it2.n = 6
				it2.call_deferred("_empezar_plano")],
			["Magic Cane (la elegida)", func(): _ver_cine(VaraCine.new())],
			["Pasado: la reliquia", func():
				Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[0]
				_ver_cine(VillanoCine.new())],
			["Pasado: la invasión", func():
				Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[1]
				_ver_cine(VillanoCine.new())],
			["Pasado: la avaricia", func():
				Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[4]
				_ver_cine(VillanoCine.new())],
			["Pasado: la deuda", func():
				Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[2]
				_ver_cine(VillanoCine.new())],
			["Pasado: las Magic Canes", func():
				Juego.heroe["villano"]["motivo"] = Mundo.MOTIVOS[3]
				_ver_cine(VillanoCine.new())],
			["La cámara: el traidor es el Custodio", func():
				Juego.asegurar_traidor()
				_forzar_traidor(true)
				_ver_cine(CamaraCine.new())],
			["La cámara: el traidor es otro Visionario", func():
				Juego.asegurar_traidor()
				_forzar_traidor(false)
				_ver_cine(CamaraCine.new())],
		]],
		["Escenas de la historia", [
			["Infancia", func(): dialogo(Historia.infancia(), 3, galeria)],
			["El caballo explica el examen", func(): dialogo(Historia.examen_intro(), 13, galeria)],
			["El mentor explica el INVOCAR", func():
				if Juego.heroe.get("vara", -1) < 0:
					Juego.heroe["vara"] = 0
				dialogo(Historia.entreno_invocar_intro(false), 4, galeria)],
			["Tercer año: la frontera", func(): dialogo(Historia.tercer_ano(), 8, galeria)],
			["La vara maldita", func(): dialogo(Historia.vara_maldita(), 8, galeria)],
			["Un suceso de la vida", func(): dialogo(Historia.suceso(), 4, galeria)],
			["Visita de un Visionario", func(): dialogo(Historia.visita(), 4, galeria)],
			["Noticias del reino", func(): dialogo(Historia.noticia(5) + Historia.noticia(6) + Historia.noticia(8) + Historia.noticia(1) + Historia.noticia(9), 4, galeria)],
			["Cómo nacieron las varas malditas", func(): _cine_partida("malditas", galeria)],
			["Robaste el poder: la vuelta y la sospecha", func():
				Juego.asegurar_traidor()
				Juego.partida["camino"] = "tirano"
				dialogo(Historia.tirano_vuelta() + Historia.tirano_sospecha() + Historia.tirano_solo(), 4, galeria)],
			["Robaste el poder: el castillo y el duelo", func():
				Juego.asegurar_traidor()
				Juego.partida["camino"] = "tirano"
				dialogo(Historia.tirano_ladron() + Historia.tirano_duelo_intro() + Historia.tirano_duelo_fin(true), 10, galeria)],
			["Robaste el poder: la elección final", func():
				Juego.asegurar_traidor()
				Juego.partida["camino"] = "tirano"
				dialogo(Historia.tirano_eleccion(), 10, galeria)],
			["Unirte al villano en la cima", func():
				Juego.asegurar_traidor()
				dialogo(Historia.sombra_cima() + Historia.sombra_cima_fin(true), 10, galeria)],
			["El sacrificio", func():
				Juego.asegurar_traidor()
				dialogo(Historia.sacrificio(), 10, func(): dialogo(Historia.sacrificio_fin(), 10, galeria))],
			["Llegada del villano", func(): dialogo(Historia.escena3(), 1, galeria)],
			["Llegada (torneo perdido)", func():
				Juego.partida["torneo_perdido"] = true
				dialogo(Historia.escena3(), 1, galeria)],
			["Villano derrotado", func(): dialogo(Historia.escena_final(), 2, galeria)],
			["Robarle el poder", func():
				Juego.partida["camino"] = "tirano"
				dialogo(Historia.escena_final(), 2, galeria)],
			["Los Visionarios cuentan el robo", func(): dialogo(Historia.academia_robo(), 4, galeria)],
			["Semana: días 1 y 2", func(): dialogo(Historia.semana_inicio(), 4, galeria)],
			["Semana: día 7, el castillo", func():
				Juego.asegurar_traidor()
				dialogo(Historia.semana_fin(), 4, galeria)],
			["Antes de partir: la voz", func(): _cine_partida("voz", galeria)],
			["Antes de partir: la despedida", func(): _cine_partida("despedida", galeria)],
			["Antes de partir: el juramento", func(): _cine_partida("juramento", galeria)],
			["El vuelo al castillo", func(): _cine_partida("vuelo", galeria)],
			["Vuelo en escoba (se juega)", func(): _vuelo_escoba("castillo", galeria)],
			["Vuelo a la frontera (se juega)", func(): _vuelo_escoba("frontera", galeria)],
			["Vuelo a las ruinas (se juega)", func(): _vuelo_escoba("ruinas", galeria)],
			["Llegada a Aurenmark", func(): _cine_reino("Aurenmark", galeria)],
			["Llegada a Valderach", func(): _cine_reino("Valderach", galeria)],
			["Llegada a Isla Brumosa", func(): _cine_reino("Isla Brumosa", galeria)],
			["Llegada a Cenizal", func(): _cine_reino("Cenizal", galeria)],
			["Llegada a Mareluz", func(): _cine_reino("Mareluz", galeria)],
			["Rumbo al reino del villano", func(): dialogo(Historia.rumbo_reino(), 4, galeria)],
			["El paso de la frontera (de incógnito)", func():
				Juego.partida["incognito"] = true
				dialogo(Historia.paso_frontera(), 11, func():
					dialogo(Historia.tras_paso(), 11, func():
						Juego.partida["incognito"] = false
						galeria()))],
			["Garran: antes de pelear", func(): dialogo(Historia.mano1_intro(), 10, galeria)],
			["Garran cambia de forma", func(): _cine_partida("transforma", galeria)],
			["Garran: al caer", func(): dialogo(Historia.mano1_fin(true), 10, galeria)],
			["Sorel: la segunda mano", func(): dialogo(Historia.mano2_intro(), 10, galeria)],
			["La cima: se quita la capucha", func(): dialogo(Historia.cima_intro(), 10, galeria)],
			["El villano revive", func(): _cine_partida("revive", galeria)],
			["Tu Magic Cane se libera", func():
				if int(Juego.heroe.get("vara", -1)) < 0:
					Juego.heroe["vara"] = 0
				Juego.partida["cane_libre"] = true
				_cine_partida("libera", func(): dialogo(Historia.final_revive(), 10, galeria))],
			["El villano: al caer", func(): dialogo(Historia.final_ganado(), 10, galeria)],
			["El hechizo se completa", func(): dialogo(Historia.final_perdido(), 10, galeria)],
			["Sorel cambia de forma", func(): _cine_partida("transforma2", galeria)],
			["Sorel: al caer", func():
				Juego.partida["sorel_sin_velo"] = true
				dialogo(Historia.mano2_fin(true), 10, galeria)],
			["Unirse al villano", func():
				Juego.partida["camino"] = "sombra"
				Juego.partida["aliado"] = "rival"
				dialogo(Historia.escena_final(), 2, galeria)],
		]],
		["Remates en la pelea", [
			["Segunda Piel", func(): _ver_remate(1, "rival", "segunda")],
			["INVOCAR", func(): _ver_remate(1, "rival", "coronacion")],
			["Jefe: duelo (rival)", func(): _ver_remate(1, "rival", "jefe")],
			["Jefe: coloso (gólem)", func(): _ver_remate(0, "golem", "jefe")],
			["Jefe: corte (capitán)", func(): _ver_remate(3, "capitan", "jefe")],
			["Jefe: coloso (Caudillo)", func(): _ver_remate(8, "caudillo", "jefe")],
			["Jefe: el villano", func(): _ver_remate(2, "villano", "jefe")],
			["Garran: espejo roto", func(): _ver_remate(2, "mano1b", "mano_espejo")],
			["Sorel: la red cortada", func(): _ver_remate(2, "mano2b", "mano_red")],
			["Villano final: eclipse", func(): _ver_remate(2, "villano", "villano_eclipse")],
			["Villano final: el último eco", func(): _ver_remate(2, "villano", "villano_eco")],
		]],
		["Finales", [
			["Visionario Divino", func(): _ver_final({"prueba1": true, "prueba2": true})],
			["Reconocido (1 prueba)", func(): _ver_final({"prueba1": true})],
			["Sin terminar (derrota)", func(): _ver_final({"derrota": true})],
			["El hechizo completo (perder en la cima)", func(): _ver_final({"derrota_final": true})],
			["Visionario Divino: puesto del traidor", func():
				Juego.asegurar_traidor()
				_ver_final({"prueba1": true, "prueba2": true, "final_2": true})],
			["El tirano", func(): _ver_final({"camino": "tirano"})],
			["Las manos vacías (redención)", func(): _ver_final({"camino": "redencion"})],
			["Mano derecha del villano", func(): _ver_final({"camino": "sombra"})],
		]],
	]

## Para la galería: elige si el traidor es el Gran Custodio o no
func _forzar_traidor(custodio: bool) -> void:
	var tr: Dictionary = Juego.heroe["traidor"]
	var de: Dictionary = Juego.heroe["defensor"]
	var otro: String = Mundo.PUESTOS[3] if Juego.heroe["mentor"].get("puesto", "") != Mundo.PUESTOS[3] else Mundo.PUESTOS[4]
	tr["puesto"] = Mundo.PUESTOS[0] if custodio else otro
	de["puesto"] = otro if custodio else Mundo.PUESTOS[0]

## Crea el personaje de prueba con lo elegido y empieza la etapa
func _empezar_prueba() -> void:
	_heroe_de_prueba()
	modo_prueba = true
	reintentos = 0
	var extra: int = sel["etapa"] - Juego.CAPITULOS.size()
	if extra >= 0:
		_probar_entreno(ENTRENOS_PRUEBA[extra][1])
		return
	if Juego.CAPITULOS[sel["etapa"]][0] == Juego.ETAPA_PRUEBAS:
		_prueba(1)  # la Prueba de Ascenso son dos peleas cortas
		return
	if Juego.CAPITULOS[sel["etapa"]][0] == Juego.ETAPA_SEMANA:
		_practica()  # la semana: la pelea de práctica con tu rival
		return
	if Juego.CAPITULOS[sel["etapa"]][0] == Juego.ETAPA_CASTILLO:
		_mano1(1)  # el castillo: las dos formas de Garran
		return
	pelear(Juego.CAPITULOS[sel["etapa"]][0])

## El personaje de prueba, con lo elegido en el selector
func _heroe_de_prueba() -> void:
	if aspecto.is_empty():
		aspecto = Juego.apariencia_al_azar()
	Juego.nuevo_heroe(aspecto)
	var h: Dictionary = Juego.heroe
	h["escuela"] = ["E", "W", "S"][sel["escuela"]]
	# Saint Ars es la escuela de los nobles: si se elige, el personaje es noble
	if h["escuela"] == "S":
		if h["clase"] != "Noble":
			var fam: Array = Mundo.NOBLES[randi() % Mundo.NOBLES.size()]
			h["clase"] = "Noble"; h["noble"] = fam; h["apellido"] = fam[0]
	elif h["clase"] == "Noble":
		h["clase"] = "Clase normal"; h["noble"] = []
		h["apellido"] = Mundo.APELLIDOS[randi() % Mundo.APELLIDOS.size()]
	h["lineas"] = sel["lineas"] + 1
	h["magia"] = Mundo.MAGIAS[sel["magia"]][0]
	h["vara"] = sel["vara"] if h["lineas"] == 3 else -1
	h["destino3"] = false
	h["piel_ok"] = sel["poderes"] == 0
	h["invocar_ok"] = sel["poderes"] == 0
	Juego.crear_personajes()
	Juego.partida["mascota"] = sel.get("animal", 0) == 1
	# v0.8.2 · el reino del villano cambia el escenario y los enemigos de las ruinas
	Juego.heroe["villano"]["reino"] = Mundo.REINOS[int(sel.get("reino", 0)) % Mundo.REINOS.size()]

func titulo() -> void:
	empezar_en = 0
	en_galeria = false
	Juego.galeria = false
	Sonido.musica("titulo")
	var c := Control.new()
	_cambiar(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.size = get_viewport().get_visible_rect().size
	c.add_child(Menu.new())
	# título y subtítulo, centrados arriba (la corona la dibuja el menú)
	var t := _label(c, "BEYOND THE CROWN", 38, Color("#ffe38a"), true)
	t.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	t.offset_top = 30
	t.offset_bottom = 74
	_contorno(t, 10)
	var s := _label(c, "Línea de Batalla  ·  Easton  ·  Walkis  ·  Saint Ars", 14, Color("#d8cfee"), true)
	s.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	s.offset_top = 72
	s.offset_bottom = 92
	_contorno(s, 6)
	# botones abajo: uno grande y una fila de pequeños
	var vb := VBoxContainer.new()
	vb.anchor_left = 0.5; vb.anchor_right = 0.5; vb.anchor_top = 1; vb.anchor_bottom = 1
	vb.offset_left = -300; vb.offset_right = 300; vb.offset_top = -112; vb.offset_bottom = -8
	vb.add_theme_constant_override("separation", 6)
	vb.alignment = BoxContainer.ALIGNMENT_END
	c.add_child(vb)
	var fila1 := HBoxContainer.new()
	fila1.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(fila1)
	if Juego.hay_partida() and not Juego.leer_partida().is_empty():
		var bc := _boton(fila1, "Continuar · Cap. %d" % _capitulo_guardado(), continuar, 40)
		bc.custom_minimum_size.x = 180 if Juego.capitulos_abiertos() >= 2 else 200
		bc.add_theme_font_size_override("font_size", 17)
		bc.add_theme_color_override("font_color", Color("#ffe38a"))
		fila1.add_theme_constant_override("separation", 8)
	var bn := _boton(fila1, "Nueva historia", func():
		empezar_en = 0
		intro(creador, true), 40)
	var con_capitulos := Juego.capitulos_abiertos() >= 2
	bn.custom_minimum_size.x = 180 if con_capitulos else (200 if Juego.hay_partida() else 230)
	if con_capitulos:
		fila1.add_theme_constant_override("separation", 8)
		var be := _boton(fila1, "Elegir capítulo", elegir_capitulo, 40)
		be.custom_minimum_size.x = 180
		be.add_theme_font_size_override("font_size", 17)
	bn.add_theme_font_size_override("font_size", 17)
	var fila2 := HBoxContainer.new()
	fila2.alignment = BoxContainer.ALIGNMENT_CENTER
	fila2.add_theme_constant_override("separation", 6)
	vb.add_child(fila2)
	var chicos := [["Logros %d/%d" % [Juego.logros_conseguidos(), Juego.LOGROS.size()], logros], ["Dificultad: " + Juego.DIFICULTADES[Juego.dificultad()], _cambiar_dificultad], ["Cómo jugar", como_jugar], ["Historia del mundo", func(): intro(titulo)]]
	for ch in chicos:
		var b := _boton(fila2, ch[0], ch[1], 30)
		b.custom_minimum_size.x = 112
		b.add_theme_font_size_override("font_size", 13)
	if Juego.herramientas_prueba():
		# las herramientas de prueba van aparte, arriba a la izquierda, para que siempre quepan
		var fila3 := VBoxContainer.new()
		fila3.position = Vector2(8, 8)
		fila3.add_theme_constant_override("separation", 4)
		c.add_child(fila3)
		for ch in [["Probar una etapa", selector_prueba], ["Ver escenas", galeria]]:
			var b := _boton(fila3, ch[0], ch[1], 24)
			b.custom_minimum_size.x = 116
			b.add_theme_font_size_override("font_size", 13)
			b.add_theme_color_override("font_color", Color("#9ad8ff"))
	var pie := _label(vb, "Historias terminadas: %d" % int(Juego.datos.get("historias", 0)), 11, Color("#b8acd8"), true)
	_contorno(pie, 6)

## Fácil -> Normal -> Difícil -> Fácil...
func _cambiar_dificultad() -> void:
	Juego.datos["dificultad"] = (Juego.dificultad() + 1) % 3
	Juego.guardar()
	titulo()

## Continuar la historia guardada desde el último punto seguro
func continuar() -> void:
	var d := Juego.leer_partida()
	var punto := Juego.cargar_partida()
	if punto == "":
		titulo()
		return
	aspecto = d.get("aspecto", {})
	modo_prueba = false
	var partes := punto.split("|")
	match partes[0]:
		"prologo": _prologo()
		"academia": _tras_examen()
		"pruebas": _pruebas_ascenso()
		"robo": _robo_varas()
		"semana", "persecucion": _semana()
		"partir": _partir()
		"castillo": _castillo()
		"pelea": pelear(int(partes[1]))
		"ganada": _fin_pelea(int(partes[1]), "ganada")
		_: titulo()

## Qué capítulo dice el botón "Continuar"
func _capitulo_guardado() -> int:
	var punto: String = Juego.leer_partida().get("punto", "")
	var partes := punto.split("|")
	match partes[0]:
		"prologo": return 1
		"academia": return 2
		"pruebas": return Juego.capitulo_de(Juego.ETAPA_PRUEBAS)
		"robo": return Juego.capitulo_de(Juego.ETAPA_PRUEBAS)
		"semana", "persecucion", "partir": return Juego.capitulo_de(Juego.ETAPA_SEMANA)
		"castillo": return Juego.capitulo_de(Juego.ETAPA_CASTILLO)
		"pelea", "ganada": return Juego.capitulo_de(int(partes[1]))
	return 1

## La introducción animada: cómo se creó el mundo y de qué trata el juego
func intro(despues: Callable, corta := false) -> void:
	var it = Intro.new()
	if corta:
		it.planos = Intro.PLANOS_CORTA
	_cambiar(it)
	it.termino.connect(func():
		pantalla = null
		despues.call())

func como_jugar() -> void:
	var c := _pantalla_base(1, 0.7)
	var vb := _columna(c)
	_label(vb, "Cómo jugar", 28, Color("#ffe38a"))
	_label(vb, "Celular: palanca a la izquierda para moverte (también arriba y abajo). Botones a la derecha: GOLPE, SALTO, ESQUIVA, MAGIA (la runa) y ESPECIAL.", 15)
	_label(vb, "PC: flechas o WASD para moverte · J golpe · K salto · U o Shift esquiva · L magia · I especial · Esc pausa.", 15)
	_label(vb, "COMBOS: GOLPE varias veces = puños (directo, directo, gancho y patada giratoria). GOLPE mientras empujas hacia adelante = patadas (frontal, rodillazo y patada alta que lanza por los aires). Puedes mezclarlos.", 15)
	_label(vb, "MAGIA: sale de tu varita. Su fuerza depende de tus líneas: con 1 línea es débil, con 2 normal y con 3 muy fuerte (más grande, más daño y atraviesa a más enemigos).", 15)
	_label(vb, "ESQUIVA: una voltereta rápida; mientras ruedas no te pueden golpear. Pulsa GOLPE justo después para una embestida. En el aire: GOLPE = patada voladora, GOLPE + abajo = pisotón.", 15)
	_label(vb, "HISTORIA: en los diálogos, las opciones en rojo con [PELEA] te llevan a una pelea corta. Si ganas pasa lo bueno; si pierdes, lo malo, pero la historia sigue. Las demás opciones dependen de la suerte.", 15)
	_label(vb, "La barra dorada es tu LÍNEA: se llena al pegar y al recibir golpes. Con 1 línea usas el golpe de tu escuela. Con 2 líneas o más te transformas con tu SEGUNDA PIEL. Con 3 líneas, ya transformado y con la barra llena otra vez, invocas a la deidad de tu vara: la CORONACIÓN.", 15)
	_boton(_barra(c), "Volver", titulo)

func _columna(c: Control) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 40; sc.offset_right = -40; sc.offset_top = 16; sc.offset_bottom = -16
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c.add_child(sc)
	c.set_meta("scroll", sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	sc.add_child(vb)
	return vb

## Barra de botones fija abajo, fuera de la lista que se desliza,
## para que los botones siempre se vean en cualquier pantalla
func _barra(c: Control) -> HBoxContainer:
	var sc: ScrollContainer = c.get_meta("scroll")
	sc.offset_bottom = -66
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hb.anchor_left = 0; hb.anchor_right = 1; hb.anchor_top = 1; hb.anchor_bottom = 1
	hb.offset_left = 40; hb.offset_right = -40; hb.offset_top = -58; hb.offset_bottom = -10
	c.add_child(hb)
	return hb

# =========================================================
# CREAR PERSONAJE (aspecto)
# =========================================================
func creador() -> void:
	Sonido.musica("creador")
	if aspecto.is_empty():
		aspecto = Juego.apariencia_al_azar()
	var c := _pantalla_base(1, 0.6)
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 30; hb.offset_right = -30; hb.offset_top = 10; hb.offset_bottom = -10
	hb.add_theme_constant_override("separation", 24)
	c.add_child(hb)
	# a la izquierda: tu cara de cerca y tu cuerpo entero
	var lado := VBoxContainer.new()
	lado.custom_minimum_size = Vector2(150, 0)
	lado.add_theme_constant_override("separation", 2)
	hb.add_child(lado)
	var cara := TextureRect.new()
	cara.custom_minimum_size = Vector2(0, 100)
	cara.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cara.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lado.add_child(cara)
	var vista := TextureRect.new()
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lado.add_child(vista)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 3)
	hb.add_child(col)
	_label(col, "Crea tu personaje", 22, Color("#ffe38a"))
	_label(col, "Tú eliges cómo te ves. Todo lo demás lo decide el destino.", 12, Color("#d8cfee"))
	var filas := [
		["Género", "genero", ["Chico", "Chica"]],
		["Pelo", "pelo", Mundo.PELOS.map(func(x): return x[0])],
		["Peinado", "peinado", Mundo.PEINADOS],
		["Ojos", "ojos", Mundo.OJOS.map(func(x): return x[0])],
		["Piel", "piel", Mundo.PIELES.map(func(x): return x[0])],
		["Accesorio", "accesorio", Mundo.ACCESORIOS],
		["Ropa", "estilo", Mundo.ESTILOS],
	]
	var ref := [null]
	var etiquetas := {}
	for fdat in filas:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 6)
		col.add_child(fila)
		var nom := _label(fila, fdat[0], 14)
		nom.custom_minimum_size = Vector2(84, 0)
		var clave: String = fdat[1]
		var opciones: Array = fdat[2]
		var valor := Label.new()
		valor.custom_minimum_size = Vector2(120, 0)
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		valor.add_theme_font_size_override("font_size", 14)
		etiquetas[clave] = [valor, opciones]
		var menos := Button.new()
		menos.text = "<"
		menos.custom_minimum_size = Vector2(46, 30)
		var mas := Button.new()
		mas.text = ">"
		mas.custom_minimum_size = Vector2(46, 30)
		fila.add_child(menos)
		fila.add_child(valor)
		fila.add_child(mas)
		menos.pressed.connect(func(): _cambiar_aspecto(clave, -1, opciones.size()); ref[0].call())
		mas.pressed.connect(func(): _cambiar_aspecto(clave, 1, opciones.size()); ref[0].call())
	var refrescar := func():
		for k in etiquetas:
			var idx: int = (0 if aspecto["genero"] == "M" else 1) if k == "genero" else int(aspecto.get(k, 0))
			etiquetas[k][0].text = etiquetas[k][1][idx]
		vista.texture = Arte.personaje(aspecto, Color("#8a84a0"), Color("#e8d9a8"), "quieto")
		cara.texture = Arte.retrato(aspecto, Color("#8a84a0"), Color("#e8d9a8"))
	ref[0] = refrescar
	refrescar.call()
	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 8)
	col.add_child(botones)
	_boton(botones, "Aleatorio", func():
		aspecto = Juego.apariencia_al_azar()
		refrescar.call(), 40)
	_boton(botones, "Volver", titulo, 40)
	var ir := _boton(botones, "¡Que decida el destino! >", func():
		if int(aspecto.get("accesorio", 0)) > 0:
			Juego.logro("estilo")
		Juego.nuevo_heroe(aspecto)
		destino(), 40)
	ir.add_theme_color_override("font_color", Color("#ffe38a"))

func _cambiar_aspecto(clave: String, d: int, n: int) -> void:
	if clave == "genero":
		aspecto["genero"] = "F" if aspecto["genero"] == "M" else "M"
	else:
		aspecto[clave] = posmod(int(aspecto.get(clave, 0)) + d, n)

# =========================================================
# EL DESTINO
# =========================================================
func destino() -> void:
	var h: Dictionary = Juego.heroe
	var c := _pantalla_base(0, 0.65)
	var vb := _columna(c)
	_label(vb, "El destino ha hablado", 26, Color("#ffe38a"))
	var m: Array = Mundo.magia(h["magia"])
	var colores_rango := [Color("#c8c0d8"), Color("#58b0ff"), Color("#c070ff"), Color("#ffd23a")]
	var datos := [
		["Nombre", "%s %s" % [h["nombre"], h["apellido"]], Color("#f4eedd")],
		["Clase", h["clase"] + ((" · familia %s: %s" % [h["noble"][0], h["noble"][1]]) if h["clase"] == "Noble" else ""), Color("#f4eedd")],
		["Líneas", "%d de 3%s" % [h["lineas"], ["", "  (la más común)", "  (rara: elegida por un poder mayor)", "  (elegida por el dios de este mundo)"][h["lineas"]]], Color("#ffd23a")],
		["Magia", "%s · %s%s" % [m[0], Mundo.RANGOS[m[2]], " · heredada" if h["heredada"] else ""], colores_rango[m[2]]],
	]
	if h["lineas"] >= 2:
		var sp: Array = Mundo.SEGUNDA_PIEL[h["magia"]]
		datos.append(["Segunda Piel", "%s: %s" % [sp[0], sp[1]], Color(m[3]).lightened(0.3)])
	else:
		var e_txt := "Con 1 línea no hay Segunda Piel, pero tu escuela te dará un golpe especial."
		datos.append(["Especial", e_txt, Color("#d8cfee")])
	if h["lineas"] == 3:
		var v: Array = Mundo.VARAS[h["vara"]]
		datos.append(["Magic Cane", "%s (%s)" % [v[0], v[1]], Color(v[6])])
		datos.append(["Invocar", "%s: %s" % [v[3], v[4]], Color(v[6])])
		Juego.logro("vara")
	# lo que venía en el juego de texto: giro de prestigio, marcas y maldición
	datos.append(["Prestigio", h.get("prestigio", ""), Color("#d8cfee")])
	var marcas: int = h.get("marcas", 0)
	datos.append(["Marcas", "Ninguna" if marcas == 0 else "%d en la piel" % marcas, Color("#9ad8ff")])
	if h.get("maldicion", "") != "":
		datos.append(["Maldición", h["maldicion"], Color("#ff7080")])
	if marcas == 3:
		Juego.logro("marcas")
	if m[2] == 3:
		Juego.logro("mitica")
	if h["clase"] == "Noble":
		Juego.logro("noble")
	for d in datos:
		var fila := HBoxContainer.new()
		vb.add_child(fila)
		var a := _label(fila, d[0], 15, Color("#b8acd8"))
		a.custom_minimum_size = Vector2(120, 0)
		var b := _label(fila, d[1], 15, d[2])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var barra := _barra(c)
	if Juego.herramientas_prueba():
		# solo en tu app de pruebas y en la web: elige tu destino en vez de dejarlo a la suerte
		var bg := _boton(barra, "A mi gusto", a_mi_gusto, 46)
		bg.add_theme_color_override("font_color", Color("#9ad8ff"))
	_boton(barra, "Comenzar la historia >" if empezar_en <= 1 else "Ir al capítulo %d >" % empezar_en, _comenzar, 46)

## "Historia a mi gusto" (solo app de pruebas y web): eliges clase, líneas, magia, Magic Cane, escuela
## y si eres hijo del villano. Al terminar vuelves a la pantalla del destino con tus elecciones.
func a_mi_gusto() -> void:
	var h: Dictionary = Juego.heroe
	var clases: Array = Mundo.CLASES.map(func(x): return x[0])
	var magias: Array = Mundo.MAGIAS.map(func(m): return m[0])
	var escuelas := ["", "E", "W", "S"]
	var g := {
		"clase": maxi(0, clases.find(h["clase"])),
		"lineas": int(h["lineas"]) - 1,
		"magia": maxi(0, magias.find(h["magia"])),
		"vara": maxi(0, int(h.get("vara", 0))),
		"escuela": maxi(0, escuelas.find(h.get("escuela", ""))),
		"hijo": int(h.get("hijo_villano", 0)),
	}
	var c := _pantalla_base(0, 0.72)
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 40; col.offset_right = -40; col.offset_top = 8; col.offset_bottom = -64
	col.add_theme_constant_override("separation", 3)
	c.add_child(col)
	_label(col, "Historia a mi gusto", 22, Color("#9ad8ff"))
	var filas := [
		["Clase", "clase", clases],
		["Líneas", "lineas", ["1 línea", "2 líneas", "3 líneas"]],
		["Magia", "magia", magias],
		["Magic Cane", "vara", Mundo.VARAS.map(func(v): return v[0])],
		["Escuela", "escuela", ["La decide el examen", "Easton", "Walkis", "Saint Ars"]],
		["Hijo del villano", "hijo", ["No", "Sí: te crió él", "Sí: te abandonó"]],
	]
	var etiquetas := {}
	var ref := [null]
	for fdat in filas:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 6)
		col.add_child(fila)
		var nom := _label(fila, fdat[0], 14)
		nom.custom_minimum_size = Vector2(120, 0)
		var clave: String = fdat[1]
		var opciones: Array = fdat[2]
		var valor := Label.new()
		valor.custom_minimum_size = Vector2(230, 0)
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		valor.clip_text = true
		etiquetas[clave] = [valor, opciones, fila]
		for d in [-1, 1]:
			var b := Button.new()
			b.text = "<" if d < 0 else ">"
			b.custom_minimum_size = Vector2(44, 32)
			b.pressed.connect(func():
				g[clave] = posmod(g[clave] + d, opciones.size())
				Sonido.tocar("cursor")
				ref[0].call())
			fila.add_child(b)
			if d < 0:
				fila.add_child(valor)
	var nota := _label(col, "", 12, Color("#d8cfee"))
	var refrescar := func():
		for k in etiquetas:
			etiquetas[k][0].text = etiquetas[k][1][g[k]]
		etiquetas["vara"][2].modulate.a = 1.0 if g["lineas"] == 2 else 0.3
		etiquetas["magia"][0].add_theme_color_override("font_color", Color(Mundo.MAGIAS[g["magia"]][3]))
		nota.text = "La Magic Cane solo cuenta con 3 líneas. Ser hijo del villano se guarda ya, pero se verá en la historia a partir de la 0.7.7." if g["hijo"] > 0 else "La Magic Cane solo cuenta con 3 líneas."
	ref[0] = refrescar
	refrescar.call()
	var barra := _barra_simple(c)
	_boton(barra, "< Volver", destino, 44)
	var listo := _boton(barra, "Usar este destino >", func():
		var clase: String = clases[g["clase"]]
		if clase != h["clase"]:
			h["clase"] = clase
			if clase == "Noble":
				var fam: Array = Mundo.NOBLES[randi() % Mundo.NOBLES.size()]
				h["noble"] = fam
				h["apellido"] = fam[0]
			else:
				h["noble"] = []
				h["apellido"] = Mundo.APELLIDOS[randi() % Mundo.APELLIDOS.size()]
		h["lineas"] = g["lineas"] + 1
		h["magia"] = magias[g["magia"]]
		h["heredada"] = false
		h["vara"] = g["vara"] if h["lineas"] == 3 else -1
		h["destino3"] = false
		var esc: String = escuelas[g["escuela"]]
		h["escuela"] = esc if esc != "" else ("S" if clase == "Noble" else "")
		h["hijo_villano"] = g["hijo"]
		destino(), 44)
	listo.add_theme_color_override("font_color", Color("#ffe38a"))

## Una barra de botones abajo, para pantallas sin desplazamiento
func _barra_simple(c: Control) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hb.anchor_left = 0; hb.anchor_right = 1; hb.anchor_top = 1; hb.anchor_bottom = 1
	hb.offset_left = 40; hb.offset_right = -40; hb.offset_top = -58; hb.offset_bottom = -10
	c.add_child(hb)
	return hb

## Empieza la historia: desde el principio o desde el capítulo elegido
func _comenzar() -> void:
	var k := empezar_en
	empezar_en = 0
	if k <= 1:
		_prologo()
		return
	Juego.logro("capitulos")
	_saltar_a_capitulo(k)

## Empieza directamente en el capítulo k: lo de antes se da por vivido
func _saltar_a_capitulo(k: int) -> void:
	var h: Dictionary = Juego.heroe
	if k == 2:
		_capitulo_academia()
		return
	if h["escuela"] == "":
		h["escuela"] = ["E", "W"][randi() % 2]
	Juego.crear_personajes()
	# los poderes que se aprenden en los capítulos que te saltas
	if k > Juego.capitulo_de(5):
		h["piel_ok"] = true
	if k > Juego.capitulo_de(Juego.ETAPA_SEMANA):
		h["invocar_ok"] = true
	match int(Juego.CAPITULOS[k - 1][0]):
		0: capitulo(k, func(): pelear(0))
		5: capitulo(k, _segundo_ano)
		6: capitulo(k, func(): pelear(6))
		8: capitulo(k, _tercer_ano)
		1: dialogo(Historia.antes_torneo(), 1, func(): capitulo(k, func(): pelear(1)))
		2: dialogo(Historia.escena3(), 1, func(): capitulo(k, _antes_ruinas))
		7: _pruebas_ascenso()
		9: capitulo(k, _semana)
		10: capitulo(k, _castillo)
		_: _prologo()

## Elegir capítulo: los que ya jugaste quedan abiertos
func elegir_capitulo() -> void:
	var c := _pantalla_base(1, 0.75)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 30; vb.offset_right = -30; vb.offset_top = 8; vb.offset_bottom = -8
	vb.add_theme_constant_override("separation", 6)
	c.add_child(vb)
	_label(vb, "Elegir capítulo", 22, Color("#ffe38a"), true)
	_label(vb, "Los capítulos que ya jugaste quedan abiertos. Diseñas tu personaje y empiezas ahí, sin la introducción.", 12, Color("#d8cfee"), true)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)
	var abiertos := Juego.capitulos_abiertos()
	for k in Juego.CAPITULOS.size():
		var n := k + 1
		var cap: Array = Juego.CAPITULOS[k]
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 50)
		b.add_theme_font_size_override("font_size", 12)
		b.clip_text = true
		if n <= abiertos:
			var nombre := str(cap[1]).replace("{REINO}", "un reino lejano")
			var sub: String = cap[2]
			if ": " in nombre:
				# "Segundo año: el mercado de noche" -> "El mercado de noche" / "Segundo año · 14 años"
				var partes := nombre.split(": ")
				sub = partes[0] + " · " + sub
				nombre = partes[1].substr(0, 1).to_upper() + partes[1].substr(1)
			b.text = "%d · %s\n%s" % [n, nombre, sub]
			b.pressed.connect(func():
				Sonido.tocar("boton")
				empezar_en = n
				aspecto = {}
				creador())
		else:
			b.text = "%d · Bloqueado\nJuega la historia para abrirlo" % n
			b.disabled = true
		grid.add_child(b)
	var volver := _boton(vb, "Volver", titulo, 32)
	volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


# =========================================================
# HISTORIA
# =========================================================
func dialogo(lineas: Array, fondo: int, siguiente: Callable) -> void:
	Sonido.musica("historia")
	var d = Dialogo.new()
	d.configurar(lineas, fondo)
	_cambiar(d)
	d.terminado.connect(func():
		pantalla = null
		siguiente.call())
	d.pelea_pedida.connect(func(datos, efecto): _pelea_corta(d, datos, efecto))
	d.cine_pedida.connect(func(nombre): _cine_en_dialogo(d, nombre))

## Una cinemática en mitad de un diálogo (por ahora, la de la Magic Cane)
func _cine_en_dialogo(d: Node, nombre: String) -> void:
	if Juego.prueba:
		var clave := "cine_" + nombre
		Juego.partida[clave] = Juego.partida.get(clave, 0) + 1
		d.call_deferred("tras_cine")
		return
	var c
	if nombre == "malditas":
		# v0.7.12 · el nacimiento de las ocho varas malditas
		c = PartidaCine.new()
		c.modo = "malditas"
	else:
		c = VaraCine.new() if nombre == "vara" else (CamaraCine.new() if nombre == "camara" else VillanoCine.new())
	add_child(c)
	c.termino.connect(func():
		Sonido.musica("historia")
		if is_instance_valid(d):
			d.tras_cine())

## Una opción de pelea del diálogo: el diálogo se esconde, peleas, y vuelve
func _pelea_corta(d: Node, datos: Dictionary, efecto: String) -> void:
	d.visible = false
	d.process_mode = Node.PROCESS_MODE_DISABLED
	var p = Pelea.new()
	p.mini = datos
	add_child(p)
	p.terminada.connect(func(r):
		p.queue_free()
		if r == "titulo":
			titulo()
			return
		if not is_instance_valid(d):
			return
		d.visible = true
		d.process_mode = Node.PROCESS_MODE_INHERIT
		Sonido.musica("historia")
		d.tras_pelea(efecto, r == "ganada"))

## Pantalla de título de cada capítulo (se toca para seguir)
func capitulo(n: int, siguiente: Callable) -> void:
	# v0.7.11 · noticias del reino entre capítulos, y la visita de un Visionario en el segundo año
	var etapa_cap: int = Juego.CAPITULOS[n - 1][0] if n >= 1 and n <= Juego.CAPITULOS.size() else -1
	if not modo_prueba and not Juego.partida.get("noticia_cap_%d" % n, false):
		Juego.partida["noticia_cap_%d" % n] = true
		var nt := Historia.noticia(etapa_cap)
		if not nt.is_empty():
			dialogo(nt, 4, func(): capitulo(n, siguiente))
			return
	if etapa_cap == 6 and not modo_prueba and not Juego.partida.get("visita_hecha", false):
		Juego.partida["visita_hecha"] = true
		dialogo(Historia.visita(), 4, func(): capitulo(n, siguiente))
		return
	# a veces, entre capítulos, pasa algo en tu vida
	var con_suceso := [Juego.capitulo_de(5), Juego.capitulo_de(Juego.ETAPA_FRONTERA), Juego.capitulo_de(1)]
	if n in con_suceso and not modo_prueba and not Juego.partida.get("suceso_cap_%d" % n, false):
		Juego.partida["suceso_cap_%d" % n] = true
		if randf() < 0.6:
			var l := Historia.suceso()
			if not l.is_empty():
				dialogo(l, 4, func(): capitulo(n, siguiente))
				return
	if not modo_prueba:
		Juego.abrir_capitulo(n)
	if Juego.prueba:
		siguiente.call()
		return
	var cap: Array = Juego.CAPITULOS[n - 1]
	var c := _pantalla_base({Juego.ETAPA_PRUEBAS: 1, Juego.ETAPA_SEMANA: 4}.get(cap[0], cap[0]), 0.75)
	var tc = TituloCapitulo.new()
	tc.preparar(n, Historia.f(cap[1]), cap[2])
	c.add_child(tc)
	var hecho := [false]
	tc.seguir.connect(func():
		if hecho[0] or pantalla != c:
			return
		hecho[0] = true
		siguiente.call())

## Después de las ruinas: si venciste al villano, llega la Prueba de Ascenso
func _tras_ruinas() -> void:
	if Juego.partida.get("camino", "") == "tirano":
		# 0.9.1 · robaste su poder: nadie confía en ti y no haces la Prueba de Ascenso, pero la historia sigue
		dialogo(Historia.tirano_vuelta(), 4, _robo_varas)
	else:
		_pruebas_ascenso()

## 0.7.4: tras la primera prueba, la ceremonia en el Salón del Consejo... y el robo de las Magic Canes
func _robo_varas() -> void:
	Juego.asegurar_traidor()
	if not modo_prueba:
		Juego.guardar_partida("robo", aspecto)
	var despues := func():
		if Juego.partida.get("camino", "") == "tirano":
			dialogo(Historia.tirano_sospecha(), 12, func():
				dialogo(Historia.tirano_solo(), 4, func():
					capitulo(Juego.capitulo_de(Juego.ETAPA_CASTILLO), _castillo)))
			return
		dialogo(Historia.academia_robo(), 1, func():
			capitulo(Juego.capitulo_de(Juego.ETAPA_SEMANA), _semana))
	if Juego.prueba:
		Juego.partida["cine_camara"] = Juego.partida.get("cine_camara", 0) + 1
		despues.call()
		return
	var cc = CamaraCine.new()
	_cambiar(cc)
	cc.termino.connect(func():
		pantalla = null
		despues.call())

## Siete días: entrenamiento, el INVOCAR (con 3 líneas), la práctica con tu rival y el rastro de las varas
func _semana() -> void:
	Juego.asegurar_traidor()
	if Juego.prueba:
		var orden: Array = Juego.partida.get("orden", [])
		orden.append("S")
		Juego.partida["orden"] = orden
	if not modo_prueba:
		Juego.guardar_partida("semana", aspecto)
	dialogo(Historia.semana_inicio(), 4, func(): _si_entreno_invocar(false, func():
		dialogo(Historia.semana_practica(), 4, _practica)))

## La pelea de práctica (día 5). Perder no detiene la historia.
func _practica() -> void:
	var p = Pelea.new()
	p.mini = Historia.SEMANA_PELEA.duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["practica"] = gano
		if modo_prueba:
			selector_prueba()
			return
		dialogo(Historia.semana_tras_practica(gano), 4, func():
			Juego.partida["semana_hecha"] = true
			Juego.logro("rastro")
			dialogo(Historia.semana_fin(), 4, _antes_de_partir)))

## Por ahora (hasta la 0.7.5): la segunda oportunidad del INVOCAR y después la segunda prueba
func _antes_de_partir() -> void:
	if Juego.heroe["lineas"] == 3 and not Juego.invocar_listo() and Juego.heroe.get("invocar_rendido", false) and not Juego.partida.get("invocar2_hecho", false):
		Juego.partida["invocar2_hecho"] = true
		_si_entreno_invocar(true, _antes_de_partir)
		return
	_partir()

## 0.7.5 · Antes de partir: la voz del villano, la despedida y el juramento (cada una con su música)
func _partir() -> void:
	if not modo_prueba:
		Juego.guardar_partida("partir", aspecto)
	_cine_partida("voz", func(): dialogo(Historia.tras_voz(), 4, func():
		_cine_partida("despedida", func():
			_cine_partida("juramento", func():
				capitulo(Juego.capitulo_de(Juego.ETAPA_CASTILLO), _castillo)))))

## El último eco: el vuelo, el castillo y la primera mano
func _castillo() -> void:
	Juego.asegurar_traidor()
	if not modo_prueba:
		Juego.guardar_partida("castillo", aspecto)
	if Juego.partida.get("camino", "") == "tirano":
		# 0.9.1 · vas sol@: el vuelo, y entras por una ventana rota
		_vuelo_escoba("castillo", func():
			dialogo(Historia.tirano_ladron(), 10, func():
				dialogo(Historia.mano1_intro(), 10, func(): _mano1(1))))
		return
	# 0.8.0 · el despegue, el vuelo que se juega y la llegada
	_cine_partida("despegue", func():
		_vuelo_escoba("castillo", func():
			_cine_partida("llegada", func():
				Juego.logro("volar")
				dialogo(Historia.mano1_intro(), 10, func(): _mano1(1)))))

## 0.8.2 · La llegada a un reino (en la prueba automática solo se cuenta)
func _cine_reino(reino: String, despues: Callable) -> void:
	if Juego.prueba:
		Juego.partida["cines_reino"] = int(Juego.partida.get("cines_reino", 0)) + 1
		despues.call()
		return
	var rc = ReinoCine.new()
	rc.reino = reino
	_cambiar(rc)
	rc.termino.connect(func():
		pantalla = null
		despues.call())

## 0.8.0 · Un vuelo en escoba que se juega (también en la prueba automática, con piloto)
func _vuelo_escoba(destino: String, despues: Callable) -> void:
	var v = Escoba.new()
	v.destino = destino
	_cambiar(v)
	v.termino.connect(func():
		pantalla = null
		despues.call())

## Las dos peleas contra Garran, con su cambio de forma en medio. Perder no detiene la historia.
func _mano1(n: int) -> void:
	if Juego.prueba and n == 1:
		var orden: Array = Juego.partida.get("orden", [])
		if not "M1" in orden:
			orden.append("M1")
		Juego.partida["orden"] = orden
	Juego.partida["garran_abismo"] = n == 2
	var p = Pelea.new()
	p.mini = (Historia.MANO1_A if n == 1 else Historia.MANO1_B).duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["mano1_%d" % n] = gano
		if modo_prueba and (n == 2 or not gano):
			selector_prueba()
			return
		if not gano:
			# nadie viene a salvarte: vuelves a empezar el combate contra Garran desde el principio
			_caer_castillo("garran", func(): _mano1(1))
			return
		if n == 1:
			_cine_partida("transforma", func(): _mano1(2))
			return
		dialogo(Historia.mano1_fin(gano), 10, func():
			Juego.partida["sorel_sin_velo"] = false
			dialogo(Historia.mano2_intro(), 10, func(): _mano2(1))))

## Las dos peleas contra Sorel, con su cambio de forma en medio. Perder no detiene la historia.
func _mano2(n: int) -> void:
	if Juego.prueba and n == 1:
		var orden: Array = Juego.partida.get("orden", [])
		if not "M2" in orden:
			orden.append("M2")
		Juego.partida["orden"] = orden
	var p = Pelea.new()
	p.mini = (Historia.MANO2_A if n == 1 else Historia.MANO2_B).duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["mano2_%d" % n] = gano
		if modo_prueba and (n == 2 or not gano):
			selector_prueba()
			return
		if not gano:
			_caer_castillo("sorel", func(): _mano2(1))
			return
		if n == 1:
			_cine_partida("transforma2", func(): _mano2(2))
			return
		Juego.partida["sorel_sin_velo"] = true
		dialogo(Historia.mano2_fin(gano), 10, func():
			if Juego.partida.get("camino", "") == "tirano":
				dialogo(Historia.tirano_duelo_intro(), 10, _tirano_duelo)
				return
			# v0.7.11 · el sacrificio: salvar a tus compañeros o subir directo
			dialogo(Historia.sacrificio(), 10, func():
				dialogo(Historia.sacrificio_fin(), 10, func():
					Juego.partida["cima_vista"] = true
					dialogo(Historia.cima_intro(), 10, func(): _final(1))))))

## v0.7.9 · La cima: dos peleas contra el villano, con su resurrección en medio.
## Perder la primera no detiene la historia; perder la segunda es el final malo.
func _final(n: int) -> void:
	if n == 1 and Juego.partida.get("camino", "") == "sombra":
		dialogo(Historia.sombra_cima(), 10, _sombra_cima)
		return
	if Juego.prueba and n == 1:
		var orden: Array = Juego.partida.get("orden", [])
		if not "VF" in orden:
			orden.append("VF")
		Juego.partida["orden"] = orden
	var p = Pelea.new()
	p.mini = (Historia.FINAL_A if n == 1 else Historia.FINAL_B).duplicate(true)
	if n == 1 and Juego.partida.get("sacrificio", "") == "amigos":
		# salvaste a tus compañeros: llegas a la cima cansad@
		p.mini["cansado"] = true
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["final_%d" % n] = gano
		if modo_prueba and (n == 2 or not gano):
			selector_prueba()
			return
		if not gano:
			# te levantas y repites la forma del villano en la que caíste (su resurrección ya pasó)
			_caer_castillo("final", func(): _final(n))
			return
		if n == 1:
			var seguir := func():
				_cine_partida("revive", func():
					# si eres dign@ y tu Magic Cane ya despertó, rompe el hechizo y vuelve a ti
					var h: Dictionary = Juego.heroe
					if int(h.get("vara", -1)) >= 0 and Juego.invocar_listo():
						Juego.partida["cane_libre"] = true
						Juego.logro("libre")
						_cine_partida("libera", func():
							dialogo(Historia.final_revive(), 10, func(): _final(2)))
					else:
						dialogo(Historia.final_revive(), 10, func(): _final(2)))
			seguir.call()
			return
		if Juego.partida.get("camino", "") == "tirano":
			dialogo(Historia.tirano_eleccion(), 10, epilogo)
			return
		# 0.9.4 · unos días de descanso antes del final; si te rendiste en las ruinas no hay segunda prueba
		dialogo(Historia.final_ganado(), 10, func():
			dialogo(Historia.descanso(), 4, func():
				if Juego.partida.get("rendido_ruinas", false):
					epilogo()
				else:
					dialogo(Historia.antes_prueba2(), 1, func(): _prueba(2)))))

## 0.9.1 · Con el poder robado: tu rival te corta el paso antes de la cima. Perder no te detiene.
func _tirano_duelo() -> void:
	if Juego.prueba:
		var orden: Array = Juego.partida.get("orden", [])
		orden.append("D")
		Juego.partida["orden"] = orden
	var p = Pelea.new()
	p.mini = Historia.TIRANO_DUELO.duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["duelo_tirano"] = gano
		if modo_prueba:
			selector_prueba()
			return
		dialogo(Historia.tirano_duelo_fin(gano), 10, func():
			Juego.partida["cima_vista"] = true
			dialogo(Historia.cima_intro(), 10, func(): _final(1))))

## 0.9.1 · Te uniste al villano en la cima: peleas contra tu rival
func _sombra_cima() -> void:
	if Juego.prueba:
		var orden: Array = Juego.partida.get("orden", [])
		orden.append("SC")
		Juego.partida["orden"] = orden
	var p = Pelea.new()
	p.mini = Historia.SOMBRA_CIMA.duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		if modo_prueba:
			selector_prueba()
			return
		dialogo(Historia.sombra_cima_fin(gano), 10, epilogo))

## v0.7.10 · Caíste contra Garran, Sorel o el villano: te levantas y repites el combate, o te rindes
func _caer_castillo(quien: String, reintentar: Callable) -> void:
	var clave := "reint_" + quien
	var k := int(Juego.partida.get(clave, 0)) + 1
	Juego.partida[clave] = k
	Juego.partida["reintentos"] = int(Juego.partida.get("reintentos", 0)) + 1
	Juego.partida["rendirse"] = false
	dialogo(Historia.caida_castillo(quien, k), 10, func():
		if Juego.partida.get("rendirse", false):
			Juego.partida["rindio_en"] = quien
			Juego.partida["derrota"] = true
			Juego.partida["derrota_final"] = true
			dialogo(Historia.final_perdido(), 10, epilogo)
		else:
			reintentar.call())

## Una cinemática de partida_cine.gd y, al terminar, "despues"
func _cine_partida(modo: String, despues: Callable) -> void:
	if Juego.prueba:
		Juego.partida["cines_partida"] = Juego.partida.get("cines_partida", 0) + 1
		despues.call()
		return
	var pc = PartidaCine.new()
	pc.modo = modo
	_cambiar(pc)
	pc.termino.connect(func():
		pantalla = null
		despues.call())

## Último capítulo: la Prueba de Ascenso (dos peleas; perderlas no detiene la historia)
func _pruebas_ascenso() -> void:
	Juego.guardar_partida("pruebas", aspecto)
	capitulo(Juego.capitulo_de(Juego.ETAPA_PRUEBAS), func(): dialogo(Historia.prueba_intro(), 12, func(): _prueba(1)))

## La cinemática del final: cómo termina la historia de tu personaje
func epilogo() -> void:
	if Juego.prueba:
		final()
		return
	var ep = Epilogo.new()
	ep.fin = Juego.final()
	_cambiar(ep)
	ep.termino.connect(func():
		pantalla = null
		final())

## Tercer año: la frontera. Allí la Magic Cane te habla y una vara maldita te tienta.
func _tercer_ano() -> void:
	# 0.8.1 · la frontera también está lejos: el viaje en escoba hasta el Gran Muro
	if not modo_prueba and not Juego.partida.get("vuelo_frontera", false):
		Juego.partida["vuelo_frontera"] = true
		_vuelo_escoba("frontera", _tercer_ano)
		return
	dialogo(Historia.tercer_ano(), 8, func():
		dialogo(Historia.vara_maldita(), 8, func(): pelear(8)))

## Capítulo 4: empieza el segundo año
func _segundo_ano() -> void:
	dialogo(Historia.segundo_ano(), 5, func(): pelear(5))

func _prueba(n: int) -> void:
	if Juego.prueba:
		var orden: Array = Juego.partida.get("orden", [])
		orden.append("P%d" % n)
		Juego.partida["orden"] = orden
	var p = Pelea.new()
	p.mini = (Historia.PRUEBA1 if n == 1 else Historia.PRUEBA2).duplicate(true)
	_cambiar(p)
	p.terminada.connect(func(r):
		if r == "titulo":
			titulo()
			return
		var gano: bool = r == "ganada"
		Juego.partida["prueba%d" % n] = gano
		if gano and n == 1:
			Juego.logro("prueba1")
		if n == 2 and gano and Juego.partida.get("prueba1", false):
			Juego.logro("ascenso")
		if modo_prueba:
			if n == 1:
				_prueba(2)
			else:
				selector_prueba()
			return
		if n == 1:
			dialogo(Historia.tras_prueba(1, gano), 12, _robo_varas)
		else:
			dialogo(Historia.tras_prueba(2, gano), 12, epilogo))

## Capítulo 6: antes de las ruinas, si nadie confía en ti, el villano te tienta
func _antes_ruinas() -> void:
	# 0.8.1 · las ruinas están lejos, en el reino del villano: se llega en escoba
	if not modo_prueba and not Juego.partida.get("vuelo_ruinas", false):
		Juego.partida["vuelo_ruinas"] = true
		# 0.8.3 · antes de volar, tu mentor explica por qué vais a ese reino
		# 0.8.5 · y que tenéis que entrar de incógnito
		dialogo(Historia.rumbo_reino(), 4, func():
			Juego.partida["incognito"] = true
			_vuelo_escoba("ruinas", _antes_ruinas))
		return
	# 0.8.5 · el paso del muro: un guardia os pregunta y siempre conseguís pasar
	if not modo_prueba and not Juego.partida.get("paso_hecho", false):
		Juego.partida["paso_hecho"] = true
		Juego.partida["incognito"] = true
		dialogo(Historia.paso_frontera(), 11, func(): dialogo(Historia.tras_paso(), 11, _antes_ruinas))
		return
	# 0.8.2 · al llegar, una cinemática corta enseña cómo es el reino del villano
	var reino: String = Juego.heroe["villano"]["reino"]
	if not modo_prueba and reino in ReinoCine.LISTOS and not Juego.partida.get("cine_reino", false):
		Juego.partida["cine_reino"] = true
		_cine_reino(reino, _antes_ruinas)
		return
	# 0.8.5 · en las ruinas ya no hace falta esconderse: os atacan y os defendéis
	Juego.partida["incognito"] = false
	var l := Historia.antes_ruinas()
	if l.is_empty():
		pelear(2)
	else:
		dialogo(l, 2, func(): pelear(2))

# ---------------------------------------------------------
# Entrenamientos con quick time events
# ---------------------------------------------------------
## La Segunda Piel: solo con 2 o 3 líneas y si aún no la aprendiste
func _si_entreno_piel(siguiente: Callable) -> void:
	if Juego.heroe["lineas"] < 2 or Juego.piel_lista():
		siguiente.call()
		return
	dialogo(Historia.entreno_piel_intro(), 4, func(): entrenamiento("piel", func(_exito):
		Juego.heroe["piel_ok"] = true
		Juego.logro("entreno_piel")
		Juego.partida["qte_piel"] = true
		dialogo(Historia.entreno_piel_fin(), 4, siguiente)))

## El INVOCAR: solo con 3 líneas. Puedes rendirte; hay una segunda oportunidad más difícil.
func _si_entreno_invocar(segunda: bool, siguiente: Callable) -> void:
	if Juego.heroe["lineas"] != 3 or Juego.invocar_listo():
		siguiente.call()
		return
	dialogo(Historia.entreno_invocar_intro(segunda), 4, func(): entrenamiento("invocar2" if segunda else "invocar", func(exito):
		if exito:
			Juego.heroe["invocar_ok"] = true
			Juego.logro("entreno_invocar")
			Juego.partida["qte_invocar"] = true
		else:
			Juego.heroe["invocar_rendido"] = true
			Juego.logro("vara_rendido")
			Juego.partida["qte_rendido"] = Juego.partida.get("qte_rendido", 0) + 1
		if segunda:
			Juego.partida["qte_segunda"] = true
		dialogo(Historia.entreno_invocar_fin(exito, segunda), 4, siguiente)))

func _raton(p: Vector2, abajo: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = abajo
	e.position = p
	return e

## Desde el selector de pruebas: el diálogo del entrenamiento, el entrenamiento y vuelta al selector
func _probar_entreno(modo: String) -> void:
	var h: Dictionary = Juego.heroe
	if modo == "final":
		Juego.asegurar_traidor()
		h["lineas"] = 3
		if int(h["vara"]) < 0:
			h["vara"] = sel["vara"]
		h["piel_ok"] = true
		h["invocar_ok"] = true
		_final(1)  # la cima: las dos peleas contra el villano
		return
	if modo == "escoba":
		Juego.asegurar_traidor()
		_vuelo_escoba("castillo", selector_prueba)
		return
	if modo == "sorel":
		Juego.asegurar_traidor()
		_mano2(1)  # la segunda mano: sus dos formas
		return
	if modo == "piel" and h["lineas"] < 2:
		h["lineas"] = 2
	if modo != "piel":
		h["lineas"] = 3
		if int(h["vara"]) < 0:
			h["vara"] = sel["vara"]
		h["piel_ok"] = true
	if modo == "piel":
		h["piel_ok"] = false
		_si_entreno_piel(selector_prueba)
	else:
		h["invocar_ok"] = false
		h["invocar_rendido"] = modo == "invocar2"
		_si_entreno_invocar(modo == "invocar2", selector_prueba)

## Muestra la pantalla de entrenamiento y llama a "al_terminar(exito)"
func entrenamiento(modo: String, al_terminar: Callable) -> void:
	var h: Dictionary = Juego.heroe
	var q = preload("res://scripts/qte.gd").new()
	if modo == "piel":
		var sp: Array = Mundo.SEGUNDA_PIEL[h["magia"]]
		q.preparar(modo, Color(Mundo.magia(h["magia"])[3]), "Entrenamiento · " + sp[0])
		Sonido.musica("entreno")
	else:
		var v: Array = Mundo.VARAS[h["vara"]]
		q.preparar(modo, Color(v[6]), ("Última oportunidad · " if modo == "invocar2" else "La prueba de la vara · ") + v[1])
		Sonido.musica("vara")
	_cambiar(q)
	q.terminado.connect(func(exito):
		pantalla = null
		al_terminar.call(exito))

## Capítulo 1: la infancia
func _prologo() -> void:
	Juego.guardar_partida("prologo", aspecto)
	capitulo(1, func(): dialogo(Historia.infancia(), 3, _tras_infancia))

func _tras_infancia() -> void:
	if Juego.partida.get("reiniciar", false):
		# el jugador eligió empezar otra vida: el destino vuelve a tirar
		Juego.nuevo_heroe(aspecto)
		if Juego.prueba:
			# la vida nueva puede nacer con otras líneas: la prueba lo vuelve a anotar
			Juego.partida["tres_desde_inicio"] = int(Juego.heroe["lineas"]) == 3
			_prologo()
		else:
			destino()
		return
	pelear(3)

## Capítulo 2: el examen y la academia
func _capitulo_academia() -> void:
	capitulo(2, func():
		if Juego.heroe["clase"] == "Noble":
			dialogo(Historia.examen_noble(), 13, _tras_examen)
		else:
			dialogo(Historia.examen_intro(), 13, examen))

func examen() -> void:
	var c := _pantalla_base(13, 0.72)
	var preguntas := Mundo.PREGUNTAS.duplicate()
	preguntas.shuffle()
	preguntas = preguntas.slice(0, 3)
	var puntos := {"E": 0, "W": 0}
	var idx := [0]
	var toques := [0]
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 24; hb.offset_right = -24; hb.offset_top = 16; hb.offset_bottom = -16
	hb.add_theme_constant_override("separation", 18)
	c.add_child(hb)
	var cab := TextureButton.new()
	cab.texture_normal = Arte.caballo()
	cab.ignore_texture_size = true
	cab.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	cab.custom_minimum_size = Vector2(160, 0)
	cab.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cab.pressed.connect(func():
		toques[0] += 1
		Sonido.tocar("texto", 0.5)
		if toques[0] >= 5:
			Juego.logro("caballo"))
	hb.add_child(cab)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	hb.add_child(col)
	var titulo_l := _label(col, "", 14, Color("#b49cff"))
	var preg := _label(col, "", 19)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	col.add_child(caja)
	var ref := [null]
	var mostrar := func():
		for b in caja.get_children():
			b.queue_free()
		if idx[0] >= preguntas.size():
			var e: String = "E" if puntos["E"] > puntos["W"] else ("W" if puntos["W"] > puntos["E"] else ["E", "W"][randi() % 2])
			Juego.heroe["escuela"] = e
			dialogo(Historia.escuela_asignada(), 13, _tras_examen)
			return
		var q: Array = preguntas[idx[0]]
		titulo_l.text = "La voz del caballo · pregunta %d de 3" % (idx[0] + 1)
		preg.text = q[0]
		var resp: Array = q[1].duplicate()
		resp.shuffle()
		for r in resp:
			var esc: String = r[1]
			_boton(caja, r[0], func():
				puntos[esc] += 1
				idx[0] += 1
				ref[0].call())
	ref[0] = mostrar
	mostrar.call()
	if Juego.prueba:
		Juego.heroe["escuela"] = ["E", "W"][randi() % 2]
		dialogo(Historia.escuela_asignada(), 13, _tras_examen)

func _tras_examen() -> void:
	Juego.crear_personajes()
	if Juego.prueba and randi() % 2 == 0:
		# la prueba automática da el animal mágico a la mitad de las historias, para probarlo peleando
		Juego.partida["mascota"] = true
	Juego.guardar_partida("academia", aspecto)
	var e: String = Juego.heroe["escuela"]
	if Juego.heroe["villano"].get("previo", false):
		Juego.logro("conocido")
	dialogo(Historia.academia(), 4, func(): pelear(4))

func pelear(etapa: int) -> void:
	if Juego.prueba:
		# el orden de la historia, para comprobarlo al final
		var orden: Array = Juego.partida.get("orden", [])
		if orden.is_empty() or orden[-1] != etapa:
			orden.append(etapa)
		Juego.partida["orden"] = orden
	if not modo_prueba:
		Juego.guardar_partida("pelea|%d" % etapa, aspecto)
	Juego.etapa = etapa
	var p = Pelea.new()
	_cambiar(p)
	p.terminada.connect(func(r): _fin_pelea(etapa, r))

func _fin_pelea(etapa: int, r: String) -> void:
	if en_galeria:
		galeria()
		return
	if modo_prueba and r in ["titulo", "ganada"]:
		selector_prueba()
		return
	match r:
		"titulo":
			titulo()
		"rendido":
			# aceptaste la derrota en las ruinas: no hay Prueba de Ascenso
			reintentos = 0
			# 0.9.4 · rendirte ya no termina la historia: {M} salva a tu amigo y sigues, pero sin Prueba de Ascenso
			Juego.partida["rendido_ruinas"] = true
			Juego.logro("volvere")
			if modo_prueba:
				selector_prueba()
				return
			dialogo(Historia.derrota_final(), 2, _robo_varas)
		"torneo_perdido":
			# perdiste el torneo: tu rival gana, pero la historia sigue igual
			reintentos = 0
			Juego.partida["torneo_perdido"] = true
			Historia.rel("mentor", 1)
			Historia.rel("amigo", 1)
			Juego.logro("nunca_rendirse")
			if modo_prueba:
				selector_prueba()
				return
			Juego.guardar_partida("ganada|1", aspecto)
			dialogo(Historia.escena3(), 1, func(): capitulo(Juego.capitulo_de(2), _antes_ruinas))
		"reintentar":
			reintentos += 1
			if Juego.prueba and reintentos > 12:
				print("DEMASIADOS REINTENTOS en etapa ", etapa)
				reintentos = 0
				_fin_pelea(etapa, "ganada")
				return
			pelear(etapa)
		"ganada":
			reintentos = 0
			Juego.guardar_partida("ganada|%d" % etapa, aspecto)
			match etapa:
				3:
					Juego.logro("capitulo1")
					if Juego.partida.get("hogar_total", 0) >= 2 and Juego.partida.get("hogar_bien", 0) == Juego.partida.get("hogar_total", 0):
						Juego.logro("hogar")
					dialogo(Historia.tras_pueblo(), 3, _capitulo_academia)
				4: dialogo(Historia.tras_patio(), 4, func(): capitulo(3, func(): pelear(0)))
				0: dialogo(Historia.escena2(), 0, func(): capitulo(Juego.capitulo_de(5), _segundo_ano))
				5: dialogo(Historia.tras_mercado(), 5, func(): _si_entreno_piel(func(): capitulo(Juego.capitulo_de(6), func(): pelear(6))))
				6:
					Juego.logro("segundo")
					dialogo(Historia.tras_biblioteca(), 6, func(): capitulo(Juego.capitulo_de(Juego.ETAPA_FRONTERA), _tercer_ano))
				8:
					Juego.logro("tercero")
					dialogo(Historia.tras_frontera(), 8, func():
						dialogo(Historia.antes_torneo(), 1, func(): capitulo(Juego.capitulo_de(1), func(): pelear(1))))
				1: dialogo(Historia.escena3(), 1, func(): capitulo(Juego.capitulo_de(2), _antes_ruinas))
				_: dialogo(Historia.escena_final(), 2, _tras_ruinas)

func final() -> void:
	Juego.borrar_partida()
	if Historia.confianza_total() >= 8:
		Juego.logro("querido")
	Juego.terminar_historia()
	var fin := Juego.final()
	if Juego.prueba:
		_registrar_prueba(fin)
		return
	Sonido.musica("final")
	var c := _pantalla_base(2, 0.7)
	var vb := _columna(c)
	_label(vb, "Fin de la historia", 15, Color("#b8acd8"))
	_label(vb, Historia.f(fin[0]), 30, Color("#ffe38a"))
	_label(vb, Historia.f(fin[1]), 16)
	var h: Dictionary = Juego.heroe
	var e: Dictionary = Mundo.ESCUELAS[h["escuela"]]
	var lineas_txt := "%d" % h["lineas"]
	if h.get("desperto", false):
		lineas_txt += " (¡despertaste la tercera en batalla!)"
	_label(vb, "%s %s · %s · %s líneas · magia %s" % [h["nombre"], h["apellido"], e["n"], lineas_txt, h["magia"]], 14, e["claro"])
	_label(vb, "Enemigos derrotados: %d · Caídas: %d" % [Juego.partida.get("kos", 0), Juego.partida.get("caidas", 0)], 14, Color("#d8cfee"))
	var mej: Dictionary = Juego.partida.get("mejoras", {})
	if not mej.is_empty():
		var partes := []
		for m in Mundo.MEJORAS:
			if mej.has(m[0]):
				partes.append("%s x%d" % [m[1], mej[m[0]]])
		_label(vb, "Mejoras de magia: " + ", ".join(partes), 14, Color("#b49cff"))
	if not nuevos_logros.is_empty():
		_label(vb, "Logros nuevos en esta historia:", 15, Color("#ffd23a"))
		for id in nuevos_logros:
			var l: Array = Juego.info_logro(id)
			_label(vb, "* %s: %s" % [l[1], l[2] if not l[3] else "¡Secreto descubierto!"], 14)
	nuevos_logros.clear()
	var hb := _barra(c)
	_boton(hb, "Nueva historia", creador, 46)
	_boton(hb, "Título", titulo, 46)

# =========================================================
# LOGROS
# =========================================================
func logros() -> void:
	var c := _pantalla_base(0, 0.75)
	var vb := _columna(c)
	_label(vb, "Logros · %d de %d" % [Juego.logros_conseguidos(), Juego.LOGROS.size()], 26, Color("#ffe38a"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)
	for l in Juego.LOGROS:
		var tiene := Juego.tiene(l[0])
		var txt := ""
		if tiene:
			txt = "[LOGRADO] %s\n%s" % [l[1], l[2] if not l[3] else "¡Secreto descubierto!"]
		elif l[3]:
			txt = "? ? ?\nLogro secreto"
		else:
			txt = "%s\n%s" % [l[1], l[2]]
		var lb := _label(grid, txt, 13, Color("#ffe38a") if tiene else Color("#9a90b8"))
		lb.custom_minimum_size = Vector2(250, 0)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hb := _barra(c)
	_boton(hb, "Volver", titulo)
	_boton(hb, "Reiniciar logros", func(): _confirmar_borrar(hb))

func _confirmar_borrar(hb: HBoxContainer) -> void:
	for x in hb.get_children():
		hb.remove_child(x)
		x.queue_free()
	_label(hb, "¿Seguro? Se borrarán todos tus logros.", 14, Color("#ff8098"))
	_boton(hb, "Sí, borrar", func():
		Juego.borrar_logros()
		logros())
	_boton(hb, "No", logros)

# =========================================================
# Aviso de logro
# =========================================================
func _toast(id: String) -> void:
	nuevos_logros.append(id)
	if Juego.prueba:
		return
	Sonido.tocar("logro")
	var l: Array = Juego.info_logro(id)
	var pc := PanelContainer.new()
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	# sin ajuste de línea: si no, el aviso se estiraba hacia abajo y tapaba la pantalla
	for lb in [_label(vb, "¡Logro desbloqueado!", 12, Color("#ffd23a")), _label(vb, l[1], 16)]:
		lb.autowrap_mode = TextServer.AUTOWRAP_OFF
		lb.clip_text = true
	pc.position = Vector2(get_viewport().get_visible_rect().size.x - 270, -80)
	pc.custom_minimum_size = Vector2(250, 0)
	capa_toast.add_child(pc)
	pc.reset_size()
	var orden := capa_toast.get_child_count() - 1
	var tw := pc.create_tween()
	tw.tween_property(pc, "position:y", 10.0 + orden * 50, 0.3)
	tw.tween_interval(2.4)
	tw.tween_property(pc, "modulate:a", 0.0, 0.4)
	tw.tween_callback(pc.queue_free)

# =========================================================
# Pruebas automáticas (godot --headless -- --prueba)
# =========================================================
func _nueva_historia_prueba() -> void:
	nuevos_logros.clear()
	aspecto = Juego.apariencia_al_azar()
	Juego.nuevo_heroe(aspecto)
	# fuerza variedad de líneas en las pruebas
	var r := historias_prueba % 4
	if r == 2:
		Juego.heroe["lineas"] = 2
		Juego.heroe["destino3"] = true
	elif r == 3:
		Juego.heroe["lineas"] = 3
		Juego.heroe["vara"] = randi() % Mundo.VARAS.size()
	if historias_prueba % 3 == 1:
		# una de cada tres historias empieza con todos desconfiando, para probar los caminos oscuros
		Juego.partida["rel"] = {"familia": -3, "amigo": -3, "amigo2": -3, "mentor": -3}
	Juego.partida["tres_desde_inicio"] = int(Juego.heroe["lineas"]) == 3
	if historias_prueba % 4 == 2:
		# una de cada cuatro pierde el torneo: la historia debe seguir igual
		Juego.partida["perder_torneo"] = true
	if historias_prueba % 6 == 5:
		# una de cada seis acepta la derrota en las ruinas: no debe haber Prueba de Ascenso
		Juego.partida["rendirse"] = true
	_prologo()

func _registrar_prueba(fin: Array) -> void:
	var h: Dictionary = Juego.heroe
	informe.append({"escuela": h["escuela"], "lineas": h["lineas"], "magia": h["magia"], "caidas": Juego.partida["caidas"], "kos": Juego.partida["kos"], "vida_min": snappedf(Juego.partida.get("vida_min", 1.0), 0.01), "final": fin[0], "logros": nuevos_logros.size(), "jefes": Juego.partida.get("jefes_revisados", 0), "fallos_jefe": Juego.partida.get("fallos_jefe", 0), "atascos": Juego.partida.get("atascos", 0), "aliado_dist_media": snappedf(Juego.partida.get("aliado_suma", 0.0) / max(1, Juego.partida.get("aliado_muestras", 0)), 0.1), "aliado_dist_max": snappedf(Juego.partida.get("aliado_max", 0.0), 0.1), "rotos": Juego.partida.get("rotos", 0), "recogidos": Juego.partida.get("recogidos", 0), "remates": Juego.partida.get("remates", 0), "rayo": Juego.partida.get("rayo_golpes", 0), "rayos": Juego.partida.get("rayos", 0), "rayo_vacio": Juego.partida.get("rayo_vacio", 0), "rayo_fallos": Juego.partida.get("rayo_fallos", 0), "duelos": Juego.partida.get("duelos", 0), "duelos_ganados": Juego.partida.get("duelos_ganados", 0), "camino": Juego.partida.get("camino", "normal"), "aliado": Juego.partida.get("aliado", "amigo2"), "pruebas": int(Juego.partida.get("prueba1", false)) + int(Juego.partida.get("prueba2", false)), "final_t": fin[0], "fallos_solo": Juego.partida.get("fallos_solo", 0), "campeones": Juego.partida.get("campeones_vistos", 0), "orden": Juego.partida.get("orden", []), "derrota": Juego.partida.get("derrota", false) and not Juego.partida.get("derrota_final", false), "derrota_final": Juego.partida.get("derrota_final", false), "torneo_perdido": Juego.partida.get("torneo_perdido", false), "fallos_color": Juego.partida.get("fallos_color", 0), "fallos_quema": Juego.partida.get("fallos_quema", 0), "muestras_color": Juego.partida.get("muestras_color", 0), "fallos_texto": Juego.partida.get("fallos_texto", 0), "cine_vara": Juego.partida.get("cine_vara", 0), "cine_villano": Juego.partida.get("cine_villano", 0), "cine_camara": Juego.partida.get("cine_camara", 0), "semana": Juego.partida.get("semana_hecha", false), "practica": Juego.partida.has("practica"), "mano1": Juego.partida.has("mano1_1") and Juego.partida.has("mano1_2"), "mano2": Juego.partida.has("mano2_1") and Juego.partida.has("mano2_2"), "vf": Juego.partida.has("final_1") and Juego.partida.has("final_2"), "cane_libre": Juego.partida.get("cane_libre", false), "cines_partida": Juego.partida.get("cines_partida", 0), "tres_desde_inicio": Juego.partida.get("tres_desde_inicio", false), "piel_ok": h.get("piel_ok", false), "invocar_ok": h.get("invocar_ok", false), "qte_piel": Juego.partida.get("qte_piel", false), "qte_invocar": Juego.partida.get("qte_invocar", false), "qte_rendido": Juego.partida.get("qte_rendido", 0), "qte_segunda": Juego.partida.get("qte_segunda", false), "desperto": h.get("desperto", false), "poder_antes": Juego.partida.get("poder_antes", 0), "llego_mercado": 5 in Juego.partida.get("orden", []), "maldita": Juego.partida.get("maldita", -1), "sucesos": Juego.partida.get("sucesos", []).size(), "frontera": Juego.ETAPA_FRONTERA in Juego.partida.get("orden", []), "rindio_en": Juego.partida.get("rindio_en", ""), "reintentos": Juego.partida.get("reintentos", 0), "visita": Juego.partida.get("visita_hecha", false), "sacrificio": Juego.partida.get("sacrificio", ""), "cine_malditas": Juego.partida.get("cine_malditas", 0), "mascota": Juego.partida.get("mascota", false), "mascota_ataques": Juego.partida.get("mascota_ataques", 0), "mascota_en_solo": Juego.partida.get("mascota_en_solo", 0), "vuelos": Juego.partida.get("vuelos", 0), "vuelo_estrellas": Juego.partida.get("vuelo_estrellas", 0), "vuelos_dest": Juego.partida.get("vuelos_dest", []), "reino": h["villano"]["reino"], "cines_reino": Juego.partida.get("cines_reino", 0), "soldados": Juego.partida.get("soldados_reino", 0), "entradas_escoba": Juego.partida.get("entradas_escoba", 0), "entradas_camina": Juego.partida.get("entradas_camina", 0), "paso": Juego.partida.get("paso", ""), "incognito_fin": Juego.partida.get("incognito", false), "combos3": Juego.partida.get("combos3", 0), "rendido_ruinas": Juego.partida.get("rendido_ruinas", false)})
	print("HISTORIA ", historias_prueba + 1, ": ", JSON.stringify(informe[-1]))
	print("MEMORIA: estatica=%.1f MB objetos=%d recursos=%d nodos=%d texturas_video=%.1f MB cache_arte=%d" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Arte.cache.size() if "cache" in Arte else -1])
	historias_prueba += 1
	if historias_prueba >= objetivo_prueba:
		var caidas := 0
		var jefes := 0
		var fallos := 0
		var atascos := 0
		var dmax := 0.0
		for x in informe:
			caidas += x["caidas"]
			jefes += x["jefes"]
			fallos += x["fallos_jefe"]
			atascos += x["atascos"]
			dmax = max(dmax, x["aliado_dist_max"])
		print("RESUMEN: historias=%d caidas_promedio=%.2f logros_totales=%d tiempo_real=%ds" % [informe.size(), float(caidas) / informe.size(), Juego.datos["logros"].size(), (Time.get_ticks_msec() - t_prueba) / 1000])
		var faltan := []
		for l in Juego.LOGROS:
			if not Juego.tiene(l[0]):
				faltan.append(l[0])
		print("LOGROS SIN CONSEGUIR: ", faltan)
		print("PRUEBA JEFES: %d jefes revisados, %d fallos, %d atascos -> %s" % [jefes, fallos, atascos, "OK" if fallos == 0 and atascos == 0 and jefes > 0 else "FALLO"])
		var rotos := 0
		var recogidos := 0
		for x in informe:
			rotos += x["rotos"]
			recogidos += x["recogidos"]
		print("PRUEBA OBJETOS: %d rotos, %d recogidos -> %s" % [rotos, recogidos, "OK" if rotos > 0 and recogidos > 0 else "FALLO"])
		var remates := 0
		var rayo := 0
		for x in informe:
			remates += x["remates"]
			rayo += x["rayo"]
		var rs := 0
		var rv := 0
		var rf := 0
		for x in informe:
			rs += x["rayos"]
			rv += x["rayo_vacio"]
			rf += x["rayo_fallos"]
		print("PRUEBA RAYO: %d rayos de Segunda Piel, %d sin tocar a un enemigo cercano, %d golpes sin daño -> %s" % [rs, rv, rf, "OK" if rs > 0 and rv == 0 and rf == 0 else "FALLO"])
		var piel_mal := 0
		var inv_mal := 0
		var con_piel := 0
		var con_inv := 0
		var rendic := 0
		var segundas := 0
		var antes := 0
		for x in informe:
			antes += x["poder_antes"]
			if x["lineas"] >= 2 and x["llego_mercado"] and not x["desperto"]:
				con_piel += 1
				if not x["piel_ok"] or not x["qte_piel"]:
					piel_mal += 1
			if x["lineas"] == 3 and not x["desperto"]:
				con_inv += 1
				rendic += x["qte_rendido"]
				segundas += int(x["qte_segunda"])
				# o lo aprendió entrenando, o se rindió (y entonces no lo tiene)
				if x["invocar_ok"] != x["qte_invocar"]:
					inv_mal += 1
		print("PRUEBA ENTRENAMIENTOS: %d con Segunda Piel entrenada (%d mal), %d con INVOCAR (%d rendiciones, %d segundas oportunidades, %d mal), %d poderes usados antes de aprenderlos -> %s" % [con_piel, piel_mal, con_inv, rendic, segundas, inv_mal, antes, "OK" if piel_mal == 0 and inv_mal == 0 and antes == 0 else "FALLO"])
		print("PRUEBA REMATES: %d escenas de remate vistas, el rayo golpeó %d veces -> %s" % [remates, rayo, "OK" if remates >= jefes and jefes > 0 and rayo > 0 else "FALLO"])
		var duelos := 0
		var ganados := 0
		for x in informe:
			duelos += x["duelos"]
			ganados += x["duelos_ganados"]
		print("PRUEBA PELEAS DE DIÁLOGO: %d peleas elegidas, %d ganadas, %d perdidas (la historia siguió) -> %s" % [duelos, ganados, duelos - ganados, "OK" if duelos > 0 else "FALLO"])
		var caminos := {}
		var aliados := {}
		var finales := {}
		var pruebas := 0
		for x in informe:
			caminos[x["camino"]] = caminos.get(x["camino"], 0) + 1
			aliados[x["aliado"] if x["aliado"] != "" else "nadie"] = aliados.get(x["aliado"] if x["aliado"] != "" else "nadie", 0) + 1
			finales[x["final_t"]] = finales.get(x["final_t"], 0) + 1
			pruebas += x["pruebas"]
		print("PRUEBA CONSECUENCIAS: caminos=", caminos, " acompañante=", aliados, " pruebas de ascenso superadas=", pruebas, "/", informe.size() * 2)
		print("FINALES: ", finales)
		var fs := 0
		var cv := 0
		for x in informe:
			fs += x["fallos_solo"]
			cv += x["campeones"]
		# 0.9.1 · los caminos: "tir" robó el poder en las ruinas; "som" se unió al villano en la cima;
		# "ruinas_ok" venció al siervo sin rendirse (y entonces sigue la historia normal hasta el castillo)
		for x in informe:
			x["som"] = "SC" in x["orden"]
			x["tir"] = x["camino"] == "tirano" or x["camino"] == "redencion"
			x["ruinas_ok"] = not x["tir"] and not (x["derrota"] and not x["som"])
		# el orden de la historia: las pruebas solo después de vencer al villano
		var mal_orden := 0
		var con_pruebas := 0
		var esperados_cv := 0
		var rendidos := 0
		for x in informe:
			var o: Array = x["orden"]
			# quien robó el poder no hace la primera prueba ni la semana: va solo al castillo
			var sin_pruebas: bool = not x["ruinas_ok"] or x.get("rendido_ruinas", false) or x["tir"]
			# el orden sale de la lista de capítulos (sin la Prueba de Ascenso, que son "P1" y "P2")
			var esperado: Array = []
			for cap in Juego.CAPITULOS:
				if cap[0] == Juego.ETAPA_PRUEBAS:
					if not sin_pruebas:
						esperado.append("P1")
				elif cap[0] == Juego.ETAPA_SEMANA:
					if not sin_pruebas or x.get("rendido_ruinas", false):
						esperado.append("S")
				elif cap[0] == Juego.ETAPA_CASTILLO:
					if x["tir"]:
						match x["rindio_en"]:
							"garran": esperado.append("M1")
							"sorel": esperado.append_array(["M1", "M2"])
							_: esperado.append_array(["M1", "M2", "D", "VF"])
					elif x["som"]:
						esperado.append_array(["M1", "M2", "SC"])
					elif x.get("rendido_ruinas", false):
						match x["rindio_en"]:
							"garran": esperado.append("M1")
							"sorel": esperado.append_array(["M1", "M2"])
							_: esperado.append_array(["M1", "M2", "VF"])
					elif not sin_pruebas:
						# si te rendiste en el castillo, el orden se corta donde te rendiste
						match x["rindio_en"]:
							"garran": esperado.append("M1")
							"sorel": esperado.append_array(["M1", "M2"])
							"final": esperado.append_array(["M1", "M2", "VF"])
							_: esperado.append_array(["M1", "M2", "VF", "P2"])
				else:
					esperado.append(cap[0])
			if x["derrota"]:
				rendidos += 1
			if not sin_pruebas:
				con_pruebas += 1
				esperados_cv += 1 if (x["som"] or x["derrota_final"]) else 3
			if o != esperado:
				mal_orden += 1
				print("ORDEN RARO: ", o, " (camino ", x["camino"], ", derrota ", x["derrota"], ")")
		var fr := informe.filter(func(x): return x["frontera"]).size()
		var mal := informe.filter(func(x): return x["maldita"] >= 0).size()
		var suc := 0
		for x in informe:
			suc += x["sucesos"]
		print("PRUEBA TERCER AÑO: %d de %d historias pasaron por la frontera, %d tomaron una vara maldita, %d sucesos de la vida -> %s" % [fr, informe.size(), mal, suc, "OK" if fr == informe.size() else "FALLO"])
		print("PRUEBA ORDEN: %d historias con Prueba de Ascenso al final, %d se rindieron ante el villano (sin pruebas), %d en mal orden -> %s" % [con_pruebas, rendidos, mal_orden, "OK" if mal_orden == 0 else "FALLO"])
		print("PRUEBA UNO CONTRA UNO: %d jefes en las pruebas (3 por historia con pruebas; 1 si perdió en la cima), %d enemigos de más -> %s" % [cv, fs, "OK" if fs == 0 and cv == esperados_cv else "FALLO"])
		var tp := informe.filter(func(x): return x["torneo_perdido"]).size()
		var fc := 0
		var fq := 0
		var mc := 0
		for x in informe:
			fc += x["fallos_color"]; fq += x["fallos_quema"]; mc += x["muestras_color"]
		print("PRUEBA TORNEO PERDIDO: %d historias perdieron el torneo y siguieron hasta el final -> %s" % [tp, "OK" if tp > 0 or informe.size() < 4 else "FALLO"])
		var ft := 0
		for x in informe:
			ft += x["fallos_texto"]
		print("PRUEBA TEXTOS: %d frases con un nombre sin cambiar (como {F}) -> %s" % [ft, "OK" if ft == 0 else "FALLO"])
		var vara_ok := true
		var con_tres := 0
		for x in informe:
			if x["tres_desde_inicio"]:
				con_tres += 1
			if (x["cine_vara"] == 1) != x["tres_desde_inicio"]:
				vara_ok = false
		var pasado_ok := true
		var con_pasado := 0
		for x in informe:
			var debe: bool = x["ruinas_ok"] and not x.get("rendido_ruinas", false)
			con_pasado += x["cine_villano"]
			if (x["cine_villano"] == 1) != debe:
				pasado_ok = false
		print("PRUEBA PASADO DEL VILLANO: %d cinemáticas del pasado, solo al vencerlo por el camino normal -> %s" % [con_pasado, "OK" if pasado_ok else "FALLO"])
		var cam_ok := true
		var con_cam := 0
		for x in informe:
			var debe2: bool = x["ruinas_ok"] or x["tir"]
			con_cam += x["cine_camara"]
			if (x["cine_camara"] == 1) != debe2:
				cam_ok = false
		var sem_ok := true
		var con_sem := 0
		for x in informe:
			var debe3: bool = x["ruinas_ok"]
			if x["semana"]:
				con_sem += 1
			if x["semana"] != debe3 or x["practica"] != debe3:
				sem_ok = false
		var mano_ok := true
		var con_mano := 0
		var reint_total := 0
		var rendidos_castillo := 0
		for x in informe:
			var debe4: bool = x["ruinas_ok"] or x["tir"]
			if x["mano1"] or x["rindio_en"] == "garran":
				con_mano += 1
			# si se rindió, solo llegó hasta ese jefe; con reintentos puede ver alguna cinemática más de una vez
			var r_en: String = x["rindio_en"]
			var ok_m1: bool = r_en == "garran" or x["mano1"] == debe4
			var ok_m2: bool = (r_en == "garran" and not x["mano2"]) or r_en == "sorel" or x["mano2"] == debe4
			var ok_vf: bool = (r_en in ["garran", "sorel"] and not x["vf"]) or r_en == "final" or x["vf"] == (debe4 and not x["som"])
			var cines_min := 8 + int(x["cane_libre"])  # v0.8.0: el vuelo son dos cinemáticas (despegue y llegada)
			if x["tir"]:
				cines_min = 3 + int(x["cane_libre"])  # 0.9.1 · sol@: sin voz, despedida, juramento, despegue ni llegada
			elif x["som"]:
				cines_min = 7  # 0.9.1 · se unió al villano: no hay resurrección
			var llego: bool = debe4 and r_en == ""
			if not (ok_m1 and ok_m2 and ok_vf) or (llego and (x["cines_partida"] < cines_min or (x["reintentos"] == 0 and x["cines_partida"] != cines_min))):
				mano_ok = false
			reint_total += x["reintentos"]
			if r_en != "":
				rendidos_castillo += 1
		# v0.7.11 · todas pasan por la visita; el sacrificio sale en todas las que vencen a Sorel
		var vis := informe.filter(func(x): return x["visita"]).size()
		var sac_ok := true
		var sacs := {}
		for x in informe:
			var debe_sac: bool = x["mano2"] and x["rindio_en"] in ["", "final"] and not x["tir"]
			if (x["sacrificio"] != "") != debe_sac:
				sac_ok = false
			if x["sacrificio"] != "":
				sacs[x["sacrificio"]] = sacs.get(x["sacrificio"], 0) + 1
		print("PRUEBA VISITA Y SACRIFICIO: %d de %d historias con la visita de un Visionario; sacrificios=%s -> %s" % [vis, informe.size(), sacs, "OK" if sac_ok and vis == informe.size() else "FALLO"])
		# v0.7.12 · la cinemática de las malditas sale una vez por historia que pasa por la frontera; el animal pelea
		var mal_ok := informe.all(func(x): return x["cine_malditas"] == (1 if x["frontera"] else 0))
		var con_masc := informe.filter(func(x): return x["mascota"])
		var masc_ok: bool = con_masc.all(func(x): return x["mascota_ataques"] > 0) and informe.all(func(x): return x["mascota_en_solo"] == 0) and informe.filter(func(x): return not x["mascota"]).all(func(x): return x["mascota_ataques"] == 0)
		var golpes_m := 0
		for x in con_masc:
			golpes_m += x["mascota_ataques"]
		print("PRUEBA VARAS MALDITAS Y ANIMAL: cinemática de las malditas bien en todas = %s; %d historias con animal mágico, %d ataques suyos, 0 en duelos uno contra uno -> %s" % [mal_ok, con_masc.size(), golpes_m, "OK" if mal_ok and masc_ok else "FALLO"])
		# v0.8.0 · el vuelo en escoba se juega una vez en cada historia que llega al castillo
		var con_vuelo := informe.filter(func(x): return x["vuelos"] > 0)
		# v0.8.1 · también se vuela a la frontera y a las ruinas, y tras esos vuelos se entra a la pelea en escoba
		var vuelo_ok: bool = informe.all(func(x): return x["vuelos_dest"].count("castillo") == (1 if (x["mano1"] or x["rindio_en"] == "garran") else 0) and x["vuelos_dest"].count("frontera") == (1 if x["frontera"] else 0) and x["vuelos_dest"].count("ruinas") == (1 if 2 in x["orden"] else 0) and x["entradas_escoba"] == x["vuelos_dest"].count("frontera") and x["entradas_camina"] > 0)
		var n_vuelos := 0
		var n_esc := 0
		var n_cam := 0
		for x in informe:
			n_vuelos += x["vuelos_dest"].size()
			n_esc += x["entradas_escoba"]
			n_cam += x["entradas_camina"]
		var n_combos := 0
		for x in informe:
			n_combos += int(x.get("combos3", 0))
		print("PRUEBA COMBOS: %d combos de 3 golpes o más (el bot toca a ratos despacio, como en el celular) -> %s" % [n_combos, "OK" if n_combos >= informe.size() * 20 else "FALLO"])
		print("PRUEBA ESCOBA: %d vuelos jugados (frontera, ruinas y castillo); %d peleas empezaron bajando de la escoba y %d entrando a pie -> %s" % [n_vuelos, n_esc, n_cam, "OK" if vuelo_ok else "FALLO"])
		# v0.8.2 · en Aurenmark, la llegada tiene su cinemática y en las ruinas hay soldados del reino
		# (si te uniste al villano, en las ruinas peleas contra tus amigos, no contra sus soldados)
		# 0.8.3 · ahora vale para todos los reinos que ya tienen su cinemática (Aurenmark y Valderach)
		var listos: Array = ReinoCine.LISTOS
		var con_aur := informe.filter(func(x): return x["reino"] in listos and 2 in x["orden"] and x["camino"] != "sombra")
		var aur_ok: bool = con_aur.all(func(x): return x["cines_reino"] == 1 and x["soldados"] > 0) and informe.filter(func(x): return x["reino"] in listos and 2 in x["orden"]).all(func(x): return x["cines_reino"] == 1) and informe.filter(func(x): return not (x["reino"] in listos)).all(func(x): return x["cines_reino"] == 0 and x["soldados"] == 0)
		var sold := 0
		for x in con_aur:
			sold += x["soldados"]
		if not aur_ok:
			for x in informe:
				print("  REINO %s cines=%d soldados=%d ruinas=%s camino=%s orden=%s" % [x["reino"], x["cines_reino"], x["soldados"], 2 in x["orden"], x["camino"], x["orden"]])
		var por_reino := {}
		for x in con_aur:
			por_reino[x["reino"]] = int(por_reino.get(x["reino"], 0)) + 1
		# 0.8.5 · todas las historias que van a las ruinas cruzan el muro de incógnito, y al final ya no lo van
		var con_paso := informe.filter(func(x): return 2 in x["orden"])
		var paso_ok: bool = con_paso.all(func(x): return x["paso"] != "") and informe.all(func(x): return not x["incognito_fin"])
		var respuestas := {}
		for x in con_paso:
			respuestas[x["paso"]] = int(respuestas.get(x["paso"], 0)) + 1
		print("PRUEBA INCÓGNITO: %d historias cruzaron el muro de incógnito %s; ninguna terminó todavía disfrazada -> %s" % [con_paso.size(), str(respuestas), "OK" if paso_ok else "FALLO"])
		print("PRUEBA REINOS: %d historias con las ruinas en un reino ya hecho %s (cinemática de llegada y %d enemigos del reino); en los demás reinos, nada de eso -> %s" % [con_aur.size(), str(por_reino), sold, "OK" if aur_ok else "FALLO"])
		print("PRUEBA CASTILLO: %d historias llegaron al castillo (sus cinemáticas, las dos formas de Garran, las dos de Sorel y las dos del villano); %d veces se levantó para repetir un combate, %d se rindieron -> %s" % [con_mano, reint_total, rendidos_castillo, "OK" if mano_ok else "FALLO"])
		print("PRUEBA SEMANA: %d historias pasaron la semana de entrenamiento (con su práctica), solo las del camino normal -> %s" % [con_sem, "OK" if sem_ok else "FALLO"])
		print("PRUEBA CÁMARA DE LAS VARAS: %d cinemáticas del robo, solo tras vencer al subordinado por el camino normal -> %s" % [con_cam, "OK" if cam_ok else "FALLO"])
		print("PRUEBA MAGIC CANE: %d historias con 3 líneas desde el principio; la cinemática salió solo en esas -> %s" % [con_tres, "OK" if vara_ok else "FALLO"])
		print("PRUEBA COLOR Y QUEMADURA: %d fotogramas revisados, %d con el héroe pintado sin motivo, %d con quemadura o aturdimiento de más -> %s" % [mc, fc, fq, "OK" if fc == 0 and fq == 0 else "FALLO"])
		print("PRUEBA ALIADO: distancia máxima al héroe sin enemigos = %.1f -> %s" % [dmax, "OK" if dmax > 0 and dmax < 90 else "FALLO"])
		get_tree().quit()
		return
	_nueva_historia_prueba()
