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
	for k in rep:
		t = t.replace(k, str(rep[k]))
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
	r.append(L("mentor", "Mañana es el Torneo de las Tres Escuelas: Easton, Walkis y Saint Ars, frente a frente. Allí veré de qué estás hech{O}."))
	r.append(L("amigo2", "¡Oye! Tú eres {H}, ¿no? Soy {F2}, de {F2ESC}. En el torneo seremos rivales, pero fuera de él... ¿amigos?"))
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
static func aplicar(efecto: String) -> String:
	var p: Dictionary = Juego.partida
	match efecto:
		"ignorar": return f("{R} se ríe: \"Huyes. Lo sabía.\"")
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
