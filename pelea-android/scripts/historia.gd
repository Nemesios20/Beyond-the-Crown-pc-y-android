extends RefCounted
## Los diálogos entre etapas. Cada línea: {"q": quién habla, "t": texto, "op": opciones}
## Quién: narrador, heroe, amigo, amigo2, rival, mentor, villano, caballo

static func f(t: String) -> String:
	var h: Dictionary = Juego.heroe
	var esc: Dictionary = Mundo.ESCUELAS.get(h.get("escuela", "E"), Mundo.ESCUELAS["E"])
	var rep := {
		"{H}": h.get("nombre", ""), "{AP}": h.get("apellido", ""), "{MAG}": h.get("magia", ""),
		"{N}": str(h.get("lineas", 1)), "{CLASE}": str(h.get("clase", "")).to_lower(),
		"{ESC}": esc["corto"],
	}
	for k in ["amigo", "amigo2", "rival", "mentor", "villano"]:
		var p: Dictionary = h.get(k, {})
		if p.is_empty():
			continue
		var tag: String = {"amigo": "{F}", "amigo2": "{F2}", "rival": "{R}", "mentor": "{M}", "villano": "{V}"}[k]
		rep[tag] = p.get("nombre", "")
		if p.has("escuela") and Mundo.ESCUELAS.has(p["escuela"]):
			rep[tag.replace("}", "ESC}")] = Mundo.ESCUELAS[p["escuela"]]["corto"]
	if h.has("mentor"):
		rep["{PUESTO}"] = h["mentor"]["puesto"]
	if h.has("villano"):
		rep["{REINO}"] = h["villano"]["reino"]
		rep["{MOTIVO}"] = h["villano"]["motivo"]
	if h.get("vara", -1) >= 0:
		var v: Array = Mundo.VARAS[h["vara"]]
		rep["{VARA}"] = v[0]
		rep["{DEIDAD}"] = v[1]
		rep["{PODERVARA}"] = v[2]
	rep["{O}"] = "o" if h.get("genero", "M") == "M" else "a"
	rep["{OF}"] = "o" if h.get("amigo", {}).get("genero", "M") == "M" else "a"
	rep["{OV}"] = "o" if h.get("villano", {}).get("genero", "M") == "M" else "a"
	rep["{MM}"] = "tu magia de " + str(h.get("magia", ""))
	for k in rep:
		t = t.replace(k, str(rep[k]))
	# "tu magia de..." al empezar una frase va con mayúscula
	for sep in [". ", "! ", "? ", "\n"]:
		t = t.replace(sep + "tu magia", sep + "Tu magia")
	if t.begins_with("tu magia"):
		t = "T" + t.substr(1)
	return t

static func L(q: String, t: String, op: Array = []) -> Dictionary:
	return {"q": q, "t": f(t), "op": _ops(op)}

## También cambia los nombres ({F}, {V}...) dentro de las opciones
static func _ops(op: Array) -> Array:
	return op.map(func(o): return [f(o[0]), o[1]])

## Línea con acciones para la escena animada (ver escena_animada.gd)
static func LA(q: String, t: String, acc: Array, op: Array = []) -> Dictionary:
	return {"q": q, "t": f(t), "op": _ops(op), "acc": acc}

static func prologo() -> Array:
	var h: Dictionary = Juego.heroe
	var r := [L("narrador", Mundo.LINEAS_TEXTO)]
	var m: Array = Mundo.magia(h["magia"])
	if h["clase"] == "Noble":
		r.append(L("narrador", "Naciste como {H} {AP}, de la familia noble {AP}: %s." % h["noble"][1]))
		if h["heredada"]:
			r.append(L("narrador", "Heredaste la magia de tu familia: {MAG}."))
		else:
			r.append(L("narrador", "Tu familia esperaba otra magia, pero naciste con {MAG}, una magia %s." % Mundo.RANGOS[m[2]]))
	else:
		var origen := "en una casa humilde del pueblo" if h["clase"] == "Pueblerino" else "en una familia normal de la ciudad"
		r.append(L("narrador", "Naciste como {H} {AP}, %s. Tu magia es {MAG}, una magia %s." % [origen, Mundo.RANGOS[m[2]]]))
	match int(h["lineas"]):
		1: r.append(L("narrador", "Naciste con 1 línea, como la mayoría. Pero el destino todavía no está escrito del todo."))
		2: r.append(L("narrador", "Naciste con 2 líneas. Algo raro: un poder mayor te eligió. Algún día podrás alcanzar tu Segunda Piel."))
		3: r.append(L("narrador", "Naciste con 3 líneas. El dios de este mundo te eligió a ti. Tu Segunda Piel y tu Coronación te esperan."))
	if m[2] == 3:
		r.append(L("narrador", "Tu magia es mítica. Casi nadie en la historia del mundo ha nacido con algo así."))
	if h["lineas"] == 3:
		r.append(L("narrador", "A los 10 años, una vara te eligió en sueños: la {VARA}, de {DEIDAD}. {PODERVARA}"))
	r.append(L("narrador", "Ahora tienes 13 años. Hoy es el examen que decidirá tu escuela."))
	return r

# =========================================================
# CAPÍTULO 1: LA INFANCIA (de los 5 a los 12 años)
# Con el prólogo, el nacimiento y escenas del juego de texto original.
# =========================================================
const PROLOGO_ORIGINAL := [
	"Dicen que, al principio, el dios de este mundo repartió su poder entre los humanos en forma de líneas. Nadie sabe por qué eligió a quienes eligió, ni por qué dejó a tantos con una sola.",
	"Hoy, tres academias forman a los que quieren más: una azul, una roja y una amarilla. Ocho Visionarios Divinos sostienen el reino, aunque se murmura que no todos los puestos están ocupados y que no todos los Visionarios son lo que parecen.",
	"Quince varas esperan a quien las merezca. Y hay otras, más oscuras, de las que nadie habla en voz alta.",
]

## Una escena con opciones del juego de texto: título y texto, y luego eliges
static func escena_texto(tabla: String, i: int) -> Array:
	var e: Array = Mundo.tabla(tabla)[i]
	var ops: Array = []
	for j in e[2].size():
		ops.append([e[2][j][0], "esc|%s|%d|%d" % [tabla, i, j]])
	return [L("narrador", "— %s —\n%s" % [e[0], e[1]]), L("heroe", "(¿Qué haces?)", ops)]

static func infancia() -> Array:
	var h: Dictionary = Juego.heroe
	var r := []
	# el principio del mundo y las líneas se cuentan en la introducción animada
	var m: Array = Mundo.magia(h["magia"])
	if h["clase"] == "Noble":
		r.append(L("narrador", "Naciste como {H} {AP}, de la familia noble {AP}: %s." % h["noble"][1]))
		if h["heredada"]:
			r.append(L("narrador", "Heredaste la magia de tu familia: {MAG}."))
		else:
			r.append(L("narrador", "Tu familia esperaba otra magia, pero naciste con {MAG}, una magia %s." % Mundo.RANGOS[m[2]]))
	else:
		var origen := "en una casa humilde del pueblo" if h["clase"] == "Pueblerino" else "en una familia normal"
		r.append(L("narrador", "Naciste como {H} {AP}, %s. Tu magia es {MAG}, una magia %s." % [origen, Mundo.RANGOS[m[2]]]))
	r.append(L("narrador", h.get("prestigio", "Nada especial: una infancia tranquila") + "."))
	match int(h["lineas"]):
		1: r.append(L("narrador", "Naciste con 1 línea, como la mayoría. Pero el destino todavía no está escrito del todo."))
		2: r.append(L("narrador", "Naciste con 2 líneas. Algo raro: un poder mayor te eligió. Algún día podrás alcanzar tu Segunda Piel."))
		3: r.append(L("narrador", "Naciste con 3 líneas. El dios de este mundo te eligió a ti. Tu Segunda Piel y tu Coronación te esperan."))
	var marcas: int = h.get("marcas", 0)
	if marcas > 0:
		r.append(L("narrador", "Tienes %s en la piel. Nadie sabe qué significa%s, pero brilla%s cuando usas tu magia." % ["una marca" if marcas == 1 else "%d marcas" % marcas, "" if marcas == 1 else "n", "" if marcas == 1 else "n"]))
	# la maldición y la decisión de quedarte (como en el juego de texto)
	if h.get("maldicion", "") != "":
		r.append(L("narrador", "Pero naciste con la %s. Una sombra que nadie elige." % h["maldicion"]))
		r.append(L("narrador", "A los 7 años, una noche, escuchas a tus padres a través de la pared: \"%s\"" % Mundo.PALABRAS_DURAS[randi() % Mundo.PALABRAS_DURAS.size()]))
		r.append(L("heroe", "(¿Qué haces?)", [["Quedarte y seguir adelante.", "quedarse"], ["Empezar otra vida (nueva historia).", "reiniciar"]]))
	# dos escenas de la infancia, al azar
	var orden := range(Mundo.HOGAR.size())
	orden.shuffle()
	r.append(L("narrador", "Tienes %d años." % (6 + randi() % 2)))
	r.append_array(escena_texto("HOGAR", orden[0]))
	r.append(L("narrador", "Tienes 9 años."))
	r.append_array(escena_texto("HOGAR", orden[1]))
	if h["lineas"] == 3:
		r.append(L("narrador", "A los 10 años, una vara te eligió en sueños: la {VARA}, de {DEIDAD}. {PODERVARA}"))
	# el momento decisivo de los 12 años
	r.append(L("narrador", "— Un desconocido a medianoche —\nA los 12 años, un viajero encapuchado llama a tu puerta. Dice que tu poder merece algo mejor que este pueblo y te ofrece llevarte consigo. Tus padres duermen."))
	r.append(L("heroe", "(¿Qué haces?)", [["Irte con el desconocido.", "km_str"], ["Quedarte con tu familia.", "km_fam"]]))
	r.append(L("narrador", "Esa misma noche, las campanas del pueblo suenan sin parar. Antorchas. Gritos. Unos saqueadores bajan por el camino del bosque."))
	r.append(L("heroe", "No voy a dejar que toquen mi pueblo."))
	return r

static func tras_pueblo() -> Array:
	var r := [L("narrador", "El capitán de los saqueadores huye cojeando hacia el bosque. Los vecinos salen de sus casas y te miran como nunca antes."),
		L("narrador", "Esa noche, en el pueblo, todos hablan de {H}.")]
	if Juego.partida.get("desconocido", false):
		r.append(L("narrador", "Al amanecer, el viajero encapuchado te espera en el cruce del camino. \"Ya viste lo que puedes hacer. Ahora, vámonos.\" Viajas con él un año entero."))
	else:
		r.append(L("narrador", "Pasas un año más con tu familia. Tu madre cose tu primera capa y tu padre te enseña a no tenerle miedo a la noche."))
	r.append(L("narrador", "Ahora tienes 13 años. Hoy es el examen que decidirá tu escuela."))
	return r

# =========================================================
# CAPÍTULO 2: LA ACADEMIA (13 años)
# =========================================================
static func academia() -> Array:
	var h: Dictionary = Juego.heroe
	var r := [L("narrador", "Primer día en {ESC}. Los pasillos huelen a pergamino y a magia recién usada.")]
	r.append_array(escena_texto("PRIMER_ANO", 0))
	r.append(L("amigo", "¡Hola! Soy {F}. ¿También eres nuev{O}? Me tocó el cuarto al lado del tuyo. %s" % Mundo.FRASES["amigo"][randi() % Mundo.FRASES["amigo"].size()]))
	var burla := "¿{H} {AP}? Nunca oí ese apellido. Alguien de {ESC} con {N} línea... qué ternura."
	if h["clase"] == "Noble":
		burla = "Un {AP}. Veremos si tu apellido sabe pelear por ti."
	elif h["lineas"] >= 2:
		burla = "Dicen que tienes {N} líneas. Las líneas no sirven de nada si no sabes usarlas."
	if h.get("maldicion", "") != "":
		burla = "Tú eres quien carga con la %s, ¿no? Aléjate de mí." % h["maldicion"]
	r.append(L("narrador", "— El rival —\n{R} te bloquea el pasillo y te mide de arriba a abajo."))
	r.append(L("rival", burla))
	r.append(L("heroe", "(¿Qué le respondes a {R}?)", [["Ignorarlo y seguir caminando.", "ignorar"], ["Pelear con {R} aquí mismo.", "pelear_rival"], ["Retarlo: \"Nos vemos en el torneo.\"", "retar"]]))
	r.append_array(escena_texto("PRIMER_ANO_EXTRA", randi() % Mundo.PRIMER_ANO_EXTRA.size()))
	r.append(L("narrador", "Al final de la semana llega la Práctica del Patio: los de último año ponen a prueba a los nuevos con muñecos encantados. Y el prefecto no tiene fama de ser amable."))
	r.append(L("amigo", "Dicen que el prefecto nunca ha perdido contra uno de primero. ¡Vamos a cambiar eso!"))
	return r

static func tras_patio() -> Array:
	var r := [L("narrador", "El prefecto se levanta del suelo, se sacude el polvo y, por primera vez, te mira con respeto.")]
	r.append_array(escena_texto("PRIMER_ANO", 1))
	r.append(L("amigo2", "Soy {F2}, de {F2ESC}. %s" % Mundo.FRASES["amigo2"][randi() % Mundo.FRASES["amigo2"].size()]))
	r.append(L("narrador", "Esa tarde suena la campana de alarma: unos monstruos escaparon al Bosque de las Linternas, junto a la academia."))
	r.append(L("amigo", "¡Los de primer año tenemos que ayudar! Tú ve delante, yo cuido tu espalda."))
	return r

static func examen_noble() -> Array:
	return [
		L("caballo", "Hmm... un miembro de la casa {AP}. Tu apellido ya te abrió las puertas de Saint Ars."),
		L("caballo", "No necesitas mi examen. Pero recuerda: el apellido abre puertas, no gana peleas."),
	]

static func escuela_asignada() -> Array:
	var e: Dictionary = Mundo.ESCUELAS[Juego.heroe["escuela"]]
	return [L("caballo", "Ya veo cómo eres por dentro. Tu lugar es... ¡%s!" % e["n"]),
		L("narrador", "%s %s" % [e["d"], "Bono de escuela: " + e["bono"]])]

static func escena1() -> Array:
	var h: Dictionary = Juego.heroe
	var burla := "¿{H} {AP}? Nunca oí ese apellido. Alguien de {ESC} con {N} línea... qué ternura."
	if h["clase"] == "Noble":
		burla = "Un {AP}. Veremos si tu apellido sabe pelear por ti."
	elif h["lineas"] >= 2:
		burla = "Dicen que tienes {N} líneas. Las líneas no sirven de nada si no sabes usarlas."
	return [
		L("narrador", "Primer día en {ESC}. Los pasillos huelen a pergamino y a magia recién usada."),
		L("amigo", "¡Hola! Soy {F}. ¿También eres nuev{O}? Me tocó el cuarto al lado del tuyo. Creo que vamos a llevarnos muy bien."),
		L("rival", burla),
		L("heroe", "(¿Qué le respondo a {R}?)", [["Ignorarlo y seguir caminando.", "ignorar"], ["Retarlo: \"Nos vemos en el torneo.\"", "retar"]]),
		L("narrador", "Esa tarde suena la campana de alarma: unos monstruos escaparon al Bosque de las Linternas, junto a la academia."),
		L("amigo", "¡Los de primer año tenemos que ayudar! Tú ve delante, yo cuido tu espalda."),
	]

static func escena2() -> Array:
	var h: Dictionary = Juego.heroe
	var r := [L("narrador", "Al salir del bosque, alguien te observaba apoyad{O} en un árbol."),
		L("mentor", "Soy {M}, {PUESTO}. Uno de los Visionarios Divinos.")]
	if h["clase"] == "Pueblerino" or h["lineas"] == 1:
		r.append(L("mentor", "Vi tu pelea. Para alguien de clase {CLASE} con {N} línea no estuvo mal... Pero no te ilusiones. Los Visionarios no salen de donde tú vienes."))
		r.append(L("heroe", "(¿Qué le respondes?)", [["\"Ya lo veremos.\"", "orgullo"], ["Bajar la mirada en silencio.", "callar"]]))
	else:
		r.append(L("mentor", "Vi tu pelea. Tienes algo. Quiero ver hasta dónde eres capaz de llegar."))
	# el mentor cuenta su historia (del juego de texto original)
	r.append(L("mentor", "Te diré algo de mí. %s" % Mundo.HISTORIAS_MENTOR[randi() % Mundo.HISTORIAS_MENTOR.size()]))
	r.append(L("mentor", Mundo.FRASES["mentor"][randi() % Mundo.FRASES["mentor"].size()]))
	r.append(L("mentor", "Mañana es el Torneo de las Tres Escuelas: Easton, Walkis y Saint Ars, frente a frente. Allí veré de qué estás hech{O}."))
	r.append(L("amigo2", "¡{H}! En el torneo seremos rivales, pero fuera de él seguimos siendo amigos, ¿eh?"))
	r.append(L("amigo", "{H}, prométeme algo: si alguna vez estoy en problemas, no me dejarás atrás."))
	r.append(L("heroe", "(¿Qué le dices a {F}?)", [["\"Te lo prometo.\"", "promesa"], ["\"No puedo prometer algo así.\"", "nopromesa"]]))
	return r

static func escena3() -> Array:
	# Escena animada: la llegada del villano al estadio del torneo
	var h: Dictionary = Juego.heroe
	var v: Dictionary = h["villano"]
	var r := []
	var colocar := [["poner", "mentor", "mentor", 60], ["poner", "amigo2", "amigo2", 120], ["poner", "amigo", "amigo", 170],
		["poner", "heroe", "heroe", 250], ["poner", "rival", "rival", 390, -1, "dolor"]]
	if Juego.partida.get("reto", false):
		r.append(LA("rival", "Me... ganaste. Acepté tu reto y perdí. No lo olvidaré, {H}.", colocar))
	else:
		r.append(LA("rival", "Suerte. Fue pura suerte. La próxima vez no será igual.", colocar))
	r.append(LA("narrador", "De pronto, el cielo del estadio se vuelve rojo. Una figura con capa aparece sobre la torre de {ESC}.",
		[["cielo", "#a0102899", 1.2], ["temblor", 0.6], ["aparece", "villano", "villano", 500, -70],
		 ["mirar", "heroe", 1], ["mirar", "amigo", 1], ["pose", "rival", "quieto"], ["mirar", "rival", 1], ["zoom_a", "villano", 1.5, 1.4]]))
	if v.get("previo", false):
		r.append(L("narrador", "Ese rostro... es {V}. Hace años fue protagonista de otra historia, en esta misma academia. Algo l{OV} cambió para siempre."))
	r.append(LA("villano", "Soy {V}, de {REINO}. Vine a {MOTIVO}. Y empezaré llevándome a alguien que te importa.",
		[["zoom_a", "villano", 2.0, 0.8]]))
	r.append(LA("heroe", "(¿Qué haces?)", [["zoom", 1.0, 320, 0.8]],
		[["\"¿Por qué haces esto? Hablemos.\"", "hablar"], ["\"¡Suelta a {F}!\"", "gritar"]]))
	r.append(LA("narrador", "{V} atrapa a {F} con cadenas de sombra y desaparece hacia las ruinas de {REINO}.",
		[["cadenas", "villano", "amigo"], ["pose", "amigo", "dolor"], ["llevarse", "villano", "amigo"], ["destello", "#c02848"], ["temblor", 0.5]]))
	if Juego.partida.get("promesa", false):
		r.append(LA("heroe", "Le hice una promesa a {F}. Voy a buscarl{OF}.", [["cielo", "#a0102800", 1.5], ["mover", "heroe", 340, 1.0], ["zoom_a", "heroe", 1.5, 1.0]]))
	else:
		r.append(LA("heroe", "No puedo quedarme aquí mirando.", [["cielo", "#a0102800", 1.5], ["mover", "heroe", 340, 1.0], ["zoom_a", "heroe", 1.5, 1.0]]))
	r.append(LA("amigo2", "No irás sol{O}. ¡{F2ESC} también pelea! Te acompaño.", [["zoom", 1.0, 320, 0.7], ["mover", "amigo2", 300, 1.1]]))
	r.append(LA("mentor", "Los demás Visionarios tardarán en llegar. Si vas, no mueras. Es una orden.", [["mover", "mentor", 230, 1.0]]))
	return r

static func despertar() -> Array:
	return [
		L("narrador", "Estás a punto de caer... y algo se rompe dentro de ti. Una tercera línea se enciende en tu piel."),
		L("narrador", "Del cielo desciende una vara envuelta en luz: la {VARA}, de {DEIDAD}. Te eligió en el último segundo."),
		L("villano", "¿Una tercera línea? ¡Imposible!"),
	]

static func escena_final() -> Array:
	var r := [
		L("narrador", "{V} cae de rodillas entre las ruinas. Las cadenas de sombra se deshacen."),
		L("villano", "Así que esta es la fuerza de {ESC}... Hoy pierdo yo. Pero {REINO} no olvidará tu nombre, {H}."),
	]
	if Juego.partida.get("promesa", false):
		r.append(L("amigo", "¡{H}! Viniste... Cumpliste tu promesa."))
	else:
		r.append(L("amigo", "Viniste por mí... Gracias, {H}."))
	r.append(L("amigo2", "¡Lo logramos! Espera a que se enteren en {F2ESC}."))
	r.append(L("mentor", "Llegué tarde. Lo vi todo. %s" % ("Me equivoqué contigo." if (Juego.heroe["clase"] == "Pueblerino" or Juego.heroe["lineas"] == 1) else "Esto es solo el comienzo.")))
	return r

## Lo que pasa al elegir una opción
## Opciones que son una pelea: al elegirlas empieza una pelea corta.
## Si ganas pasa lo bueno; si pierdes, lo malo.
const PELEA_CLASE := {"titulo": "Clase de combate", "e": ["alumno"], "vida": 1.5, "fondo": 4}
const PELEA_RIVAL := {"titulo": "{R} en el pasillo", "e": ["rival"], "jefe": "rival", "vida": 0.3, "fondo": 4}
const PELEAS := {
	"Retarle a un duelo amistoso": PELEA_RIVAL,
	"Atacar con todo": PELEA_CLASE,
	"Defender y esperar": PELEA_CLASE,
	"Hablarle mientras peleas": PELEA_CLASE,
	"pelear_rival": PELEA_RIVAL,
}

## Devuelve la pelea de una opción, o {} si la opción no es de pelea
static func pelea_de(efecto: String) -> Dictionary:
	var clave := efecto
	if efecto.begins_with("esc|"):
		var partes := efecto.split("|")
		clave = Mundo.tabla(partes[1])[int(partes[2])][2][int(partes[3])][0]
	if not PELEAS.has(clave):
		return {}
	var d: Dictionary = PELEAS[clave]
	var ola := {"x": 0, "e": d["e"]}
	if d.has("jefe"):
		ola["jefe"] = d["jefe"]
	return {"olas": [ola], "fondo": d["fondo"], "titulo": d["titulo"], "vida": d["vida"]}

## gano: -1 = la suerte decide, 1 = ganaste la pelea, 0 = la perdiste
static func aplicar(efecto: String, gano: int = -1) -> String:
	var p: Dictionary = Juego.partida
	# escenas del juego de texto: "esc|TABLA|escena|opción"
	if efecto.begins_with("esc|"):
		var partes := efecto.split("|")
		var o: Array = Mundo.tabla(partes[1])[int(partes[2])][2][int(partes[3])]
		var prob := 0.65
		match o[1]:
			"m": prob += 0.08 * (int(Juego.heroe["lineas"]) - 1)
			"s": prob += 0.15 if Juego.heroe["clase"] == "Noble" else -0.1
			"r": prob += 0.05
		var bien := randf() < prob if gano < 0 else gano == 1
		if partes[1] == "HOGAR":
			p["hogar_bien"] = p.get("hogar_bien", 0) + (1 if bien else 0)
			p["hogar_total"] = p.get("hogar_total", 0) + 1
		if gano >= 0:
			return f(("¡Ganaste la pelea! " + o[2]) if bien else ("Perdiste la pelea. " + o[3]))
		return f(("Salió bien. " + o[2]) if bien else ("Salió mal. " + o[3]))
	match efecto:
		"quedarse":
			Juego.logro("maldito")
			return f("Aprietas los puños. Esta es tu vida y vas a vivirla.")
		"reiniciar":
			p["reiniciar"] = true
			return "Cierras los ojos. El destino vuelve a tirar los dados..."
		"km_str":
			p["desconocido"] = true
			Juego.logro("desconocido")
			return "Dices que sí. El viajero sonríe bajo la capucha: \"Partimos al amanecer.\" Pero antes de que salga el sol, algo pasa en el pueblo..."
		"km_fam":
			p["familia"] = true
			Juego.logro("familia")
			return "Cierras la puerta. Te quedas, y esa decisión te hará crecer cerca de los tuyos."
		"ignorar": return f("{R} se ríe: \"Huyes. Lo sabía.\"")
		"pelear_rival":
			if gano == 0 or (gano < 0 and randf() < 0.5):
				p["reto"] = true
				return f("{R} te deja en el suelo delante de todo el pasillo. \"Lo sabía. No eres nada.\" (En el torneo, {R} será más fuerte.)")
			Juego.logro("pasillo")
			return f("{R} cae de espaldas delante de todo el pasillo. Se levanta rojo de rabia: \"Esto no termina aquí. En el torneo te aplastaré.\"")
		"retar":
			p["reto"] = true
			return f("{R} sonríe con desprecio: \"Te estaré esperando.\" (En el torneo, {R} será más fuerte.)")
		"orgullo":
			p["orgullo"] = true
			return f("{M} levanta una ceja. \"Eso espero.\"")
		"callar": return f("{M} se da la vuelta sin decir nada más.")
		"promesa":
			p["promesa"] = true
			return f("{F} sonríe aliviad{OF}. \"Gracias. Yo tampoco te dejaré atrás.\"")
		"nopromesa": return f("{F} asiente despacio. \"Lo entiendo.\"")
		"hablar":
			Juego.logro("pacifico")
			return f("{V} duda un segundo. \"Palabras... Hace mucho yo también creía en ellas.\"")
		"gritar": return f("{V} se ríe. \"Ven a buscarl{OF}, si te atreves.\"")
	return ""
