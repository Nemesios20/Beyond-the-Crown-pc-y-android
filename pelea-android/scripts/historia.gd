extends RefCounted
## Los diálogos entre etapas. Cada línea: {"q": quién habla, "t": texto, "op": opciones}
## Quién: narrador, heroe, amigo, amigo2, rival, mentor, villano, caballo

static func lugar(clase: String) -> Dictionary:
	match clase:
		"Noble":
			return {"{ESTE_LUGAR}": "esta mansión", "{DEL_LUGAR}": "de la mansión", "{EN_LUGAR}": "en la mansión",
				"{LLEGAN}": "Unos saqueadores saltan el muro del jardín de tu familia, buscando oro.",
				"{VECINOS}": "Los sirvientes y los guardias salen al jardín", "{HUYE}": "por encima del muro", "{GENTE}": "mi familia ni a quienes trabajan aquí",
				"{DEL_BARRIO}": "de la ciudad alta", "{EL_BARRIO}": "la ciudad alta"}
		"Clase normal":
			return {"{ESTE_LUGAR}": "esta ciudad", "{DEL_LUGAR}": "de la ciudad", "{EN_LUGAR}": "en el barrio",
				"{LLEGAN}": "Unos saqueadores entran por la puerta norte y corren por tu calle.",
				"{VECINOS}": "Los vecinos se asoman a los balcones", "{HUYE}": "hacia la puerta norte", "{GENTE}": "mis vecinos",
				"{DEL_BARRIO}": "del barrio", "{EL_BARRIO}": "el barrio"}
	return {"{ESTE_LUGAR}": "este pueblo", "{DEL_LUGAR}": "del pueblo", "{EN_LUGAR}": "en el pueblo",
		"{LLEGAN}": "Unos saqueadores bajan por el camino del bosque.",
		"{VECINOS}": "Los vecinos salen de sus casas", "{HUYE}": "hacia el bosque", "{GENTE}": "mi gente",
		"{DEL_BARRIO}": "del pueblo", "{EL_BARRIO}": "el pueblo"}

static func f(t: String) -> String:
	var h: Dictionary = Juego.heroe
	var esc: Dictionary = Mundo.ESCUELAS.get(h.get("escuela", "E"), Mundo.ESCUELAS["E"])
	var rep := {
		"{H}": h.get("nombre", ""), "{AP}": h.get("apellido", ""), "{MAG}": h.get("magia", ""),
		"{N}": str(h.get("lineas", 1)), "{CLASE}": str(h.get("clase", "")).to_lower(),
		"{ESC}": esc["corto"],
		# cuántas Magic Canes tiene el villano: si la tuya te eligió, se llevó catorce
		"{NV}": "catorce" if h.get("vara", -1) >= 0 else "quince",
	}
	# dónde creciste: aldea, ciudad o mansión (según tu clase)
	rep.merge(lugar(str(h.get("clase", ""))))
	for k in ["amigo", "amigo2", "rival", "mentor", "villano", "defensor", "traidor", "visitante"]:
		var p: Dictionary = h.get(k, {})
		if p.is_empty():
			continue
		var tag: String = {"amigo": "{F}", "amigo2": "{F2}", "rival": "{R}", "mentor": "{M}", "villano": "{V}", "defensor": "{DEF}", "traidor": "{T}", "visitante": "{VX}"}[k]
		rep[tag] = p.get("nombre", "")
		if p.has("escuela") and Mundo.ESCUELAS.has(p["escuela"]):
			rep[tag.replace("}", "ESC}")] = Mundo.ESCUELAS[p["escuela"]]["corto"]
	if h.has("mentor"):
		rep["{PUESTO}"] = h["mentor"]["puesto"]
	if h.has("defensor"):
		rep["{DPUESTO}"] = h["defensor"]["puesto"]
		rep["{TPUESTO}"] = h["traidor"]["puesto"]
		rep["{ODEF}"] = "o" if h["defensor"].get("genero", "M") == "M" else "a"
		rep["{OT}"] = "o" if h["traidor"].get("genero", "M") == "M" else "a"
	if h.has("visitante"):
		rep["{VXPUESTO}"] = h["visitante"].get("puesto", "")
		rep["{OVX}"] = "o" if h["visitante"].get("genero", "M") == "M" else "a"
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
	rep["{OR}"] = "o" if h.get("rival", {}).get("genero", "M") == "M" else "a"
	rep["{OV}"] = "o" if h.get("villano", {}).get("genero", "M") == "M" else "a"
	rep["{MM}"] = "tu magia de " + str(h.get("magia", ""))
	for k in rep:
		t = t.replace(k, str(rep[k]))
	# "tu magia de..." al empezar una frase va con mayúscula
	for sep in [". ", "! ", "? ", "\n"]:
		t = t.replace(sep + "tu magia", sep + "Tu magia")
	if t.begins_with("tu magia"):
		t = "T" + t.substr(1)
	return _revisar(t)

static func L(q: String, t: String, op: Array = []) -> Dictionary:
	return {"q": q, "t": f(t), "op": _ops(op)}

## Prueba automática: avisa si queda un nombre sin cambiar, como "{F}"
static func _revisar(t: String) -> String:
	if Juego.prueba and "{" in t:
		print("FALLO TEXTO: ", t.substr(0, 80))
		Juego.partida["fallos_texto"] = Juego.partida.get("fallos_texto", 0) + 1
	return t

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
		3: r.append(L("narrador", "Naciste con 3 líneas. El dios de este mundo te eligió a ti. Tu Segunda Piel y el INVOCAR de una Magic Cane te esperan."))
	if m[2] == 3:
		r.append(L("narrador", "Tu magia es mítica. Casi nadie en la historia del mundo ha nacido con algo así."))
	if h["lineas"] == 3:
		r.append(L("narrador", "Desde pequeñ{O} sueñas con una vara de luz: la {VARA}, de {DEIDAD}. Algún día vendrá a buscarte."))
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
		3: r.append(L("narrador", "Naciste con 3 líneas. El dios de este mundo te eligió a ti. Tu Segunda Piel y el INVOCAR de una Magic Cane te esperan."))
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
		# naciste con 3 líneas: a los 10 años la Magic Cane te elige y te cuenta su historia (cinemática)
		r.append({"q": "narrador", "t": "", "op": [], "cine": "vara"})
		r.append(L("narrador", "Desde esa noche, la {VARA} va contigo a todas partes."))
	# el momento decisivo de los 12 años
	r.append(L("narrador", "— Un desconocido a medianoche —\nA los 12 años, un viajero encapuchado llama a tu puerta. Dice que tu poder merece algo mejor que {ESTE_LUGAR} y te ofrece llevarte consigo. Tus padres duermen."))
	r.append(L("heroe", "(¿Qué haces?)", [["Irte con el desconocido.", "km_str"], ["Quedarte con tu familia.", "km_fam"]]))
	r.append(L("narrador", "Pero antes de que nadie pueda irse a ningún lado, las campanas {DEL_LUGAR} suenan sin parar. Antorchas. Gritos. {LLEGAN}"))
	r.append(L("heroe", "No voy a dejar que toquen a {GENTE}."))
	return r

static func tras_pueblo() -> Array:
	var r := [L("narrador", "El capitán de los saqueadores huye cojeando {HUYE}. {VECINOS} y te miran como nunca antes."),
		L("narrador", "Esa noche, {EN_LUGAR}, todos hablan de {H}.")]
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
	r.append(L("heroe", "(¿Qué le respondes a {R}?)", [["Ignorar a {R} y seguir caminando.", "ignorar"], ["Pelear con {R} aquí mismo.", "pelear_rival"], ["Retar a {R}: \"Nos vemos en el torneo.\"", "retar"]]))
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

static func examen_intro() -> Array:
	return [
		L("narrador", "En el Gran Comedor de las tres escuelas, los nuevos esperan en fila entre las mesas largas. Al fondo, sobre la tarima de los profesores, hay un caballo blanco con los ojos brillantes."),
		L("caballo", "Bienvenid{O}, {H}. Yo soy la voz que decide a qué escuela perteneces."),
		L("caballo", "No me importa tu apellido ni cuántas líneas tienes. Te haré tres preguntas, y por tus respuestas sabré cómo eres por dentro."),
		L("caballo", "Easton, la azul, es para quienes cuidan a los demás y pelean en equipo. Walkis, la roja, es para los rebeldes que piensan rápido en plena pelea. Responde con sinceridad: no hay respuestas malas."),
	]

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
		L("heroe", "(¿Qué le respondo a {R}?)", [["Ignorar a {R} y seguir caminando.", "ignorar"], ["Retar a {R}: \"Nos vemos en el torneo.\"", "retar"]]),
		L("narrador", "Esa tarde suena la campana de alarma: unos monstruos escaparon al Bosque de las Linternas, junto a la academia."),
		L("amigo", "¡Los de primer año tenemos que ayudar! Tú ve delante, yo cuido tu espalda."),
	]

static func escena2() -> Array:
	var h: Dictionary = Juego.heroe
	var r := [L("narrador", "Al salir del bosque, miras atrás: en la última pelea, {F} quedó atrapad{OF} entre unas raíces, herid{OF}. Delante, alguien importante te observa."),
		L("heroe", "(¿Qué haces?)", [["Volver por {F}.", "volver_amigo"], ["Seguir adelante: te están mirando.", "seguir_gloria"]]),
		L("narrador", "La persona que te observaba se acerca."),
		L("mentor", "Soy {M}, {PUESTO}. Uno de los Visionarios Divinos.")]
	if h["clase"] == "Pueblerino" or h["lineas"] == 1:
		r.append(L("mentor", "Vi tu pelea. Para alguien de clase {CLASE} con {N} línea no estuvo mal... Pero no te ilusiones. Los Visionarios no salen de donde tú vienes."))
		r.append(L("heroe", "(¿Qué le respondes?)", [["\"Ya lo veremos.\"", "orgullo"], ["Bajar la mirada en silencio.", "callar"]]))
	else:
		r.append(L("mentor", "Vi tu pelea. Tienes algo. Quiero ver hasta dónde eres capaz de llegar."))
	# el mentor cuenta su historia (del juego de texto original)
	r.append(L("mentor", "Te diré algo de mí. %s" % Mundo.HISTORIAS_MENTOR[randi() % Mundo.HISTORIAS_MENTOR.size()]))
	r.append(L("mentor", Mundo.FRASES["mentor"][randi() % Mundo.FRASES["mentor"].size()]))
	r.append(L("mentor", "Algún día, quizá, los Visionarios te pongan a prueba. Hasta entonces, entrena."))
	r.append(L("amigo", "{H}, prométeme algo: si alguna vez estoy en problemas, no me dejarás atrás."))
	r.append(L("heroe", "(¿Qué le dices a {F}?)", [["\"Te lo prometo.\"", "promesa"], ["\"No puedo prometer algo así.\"", "nopromesa"]]))
	return r

# =========================================================
# CAPÍTULOS 4 Y 5: EL SEGUNDO AÑO (14 años)
# =========================================================
static func segundo_ano() -> Array:
	var r := [L("narrador", "Pasa el invierno. Empieza tu segundo año en {ESC}. Ahora tienes 14 años y los de primero te miran como tú mirabas a los mayores.")]
	r.append_array(escena_texto("SEGUNDO_ANO", 0))
	r.append(L("amigo2", "¿Te enteraste? En el mercado de noche venden varas falsas... copias de las varas malditas. Dicen que los compradores vienen de muy lejos."))
	r.append(L("amigo", "Una vara maldita, aunque sea copia, puede hacer mucho daño. ¿Vamos a ver?"))
	r.append_array(escena_texto("SEGUNDO_ANO", 1))
	r.append(L("narrador", "Entre los puestos, un hombre con abrigo morado esconde algo debajo de una manta. Al verte, silba. De las sombras salen sus contrabandistas."))
	return r

static func tras_mercado() -> Array:
	var r := [L("narrador", "El Mercader de Varas cae sobre su propio puesto. Las copias de varas malditas ruedan por el suelo y se apagan."),
		L("narrador", "\"No sé quién las compra\", jadea. \"Solo sé que pagan con monedas de {REINO}... y que buscaban un libro en la biblioteca de la academia.\"")]
	r.append_array(escena_texto("SEGUNDO_ANO_EXTRA", randi() % Mundo.SEGUNDO_ANO_EXTRA.size()))
	r.append(L("amigo", "¿Un libro en nuestra biblioteca? Esta noche, cuando todos duerman, vamos a la sección prohibida."))
	r.append_array(escena_texto("SEGUNDO_ANO", 2))
	r.append(L("narrador", "De pronto, las páginas de todos los libros empiezan a moverse. La tinta se derrama de las estanterías y toma forma."))
	return r

static func tras_biblioteca() -> Array:
	var r := [L("narrador", "El Guardián de Tinta se deshace en un charco negro. En el suelo queda una página arrancada: un mapa de unas ruinas lejanas.")]
	r.append_array(escena_texto("SEGUNDO_ANO", 3))
	r.append(L("mentor", "¿Qué hacían en la sección prohibida? ...No importa. Guarden ese mapa. Algo se está moviendo en {REINO}."))
	r.append(L("narrador", "Pasa el resto del año. Ahora tienes 15 años, y empieza tu tercer año en {ESC}."))
	return r

# ---------------------------------------------------------
# Tercer año: la frontera, la vara maldita y la vuelta para el torneo
# ---------------------------------------------------------
static func tercer_ano() -> Array:
	var r := [L("narrador", "En tercer año, las academias mandan a sus alumnos a la frontera: allí, en el Gran Muro que construyeron los cinco reyes, se aprende de verdad."),
		L("mentor", "Este muro tiene trescientos años. Lo levantaron para que los reinos no volvieran a pelear... y para que lo que hay al otro lado no entrara."),
		L("amigo", "¿Y qué hay al otro lado?"),
		L("mentor", "Nada bueno. Últimamente se abren grietas. Pequeñas. Pero cada vez más.")]
	r.append_array(escena_texto("TERCER_ANO", 0))
	return r

## Una de las 8 varas malditas te llama desde un santuario sellado
static func vara_maldita() -> Array:
	var i := randi() % Mundo.VARAS_MALDITAS.size()
	Juego.partida["maldita_ofrecida"] = i
	var v: Array = Mundo.VARAS_MALDITAS[i]
	var r := [L("narrador", "Al pie del muro hay un santuario viejo, sellado con cadenas. Dicen que allí los Visionarios guardan las ocho varas malditas."),
		L("mentor", "¿Sabes de dónde salieron? Te lo cuento, porque hay que saberlo antes de acercarse."),
		{"q": "narrador", "t": "", "op": [], "cine": "malditas"},
		L("narrador", "Al pasar, una de ellas te llama por tu nombre. Es la %s: %s." % [v[0], v[1]]),
		L("narrador", "Pero todos saben su precio: %s." % v[2])]
	if Juego.heroe.get("vara", -1) >= 0:
		r.append(L("narrador", "Tu Magic Cane tiembla en tu mano, como si no quisiera compartirte."))
	r.append(L("heroe", "(¿Qué haces?)", [["Tomarla.", "maldita_si"], ["Dejarla sellada.", "maldita_no"], ["Romper el sello y destruirla.", "maldita_romper"]]))
	return r

static func tras_frontera() -> Array:
	var r := [L("narrador", "El Caudillo de la Grieta cae de rodillas y su hacha se clava en la tierra. La grieta del muro se cierra con un chasquido."),
		L("mentor", "Ese monstruo no salió de la grieta por casualidad. Alguien la abrió desde este lado."),
		L("narrador", "Entre las piedras hay huellas de botas... y una moneda de {REINO}.")]
	var orden := [1, 2]
	orden.shuffle()
	r.append_array(escena_texto("TERCER_ANO", orden[0]))
	r.append_array(escena_texto("TERCER_ANO", 3))
	if Juego.partida.get("maldita", -1) >= 0:
		var v: Array = Mundo.VARAS_MALDITAS[Juego.partida["maldita"]]
		r.append(L("narrador", "Por la noche, la %s brilla en tu mochila. Ya empiezas a notar su precio: %s." % [v[0], v[2]]))
	r.append(L("narrador", "Vuelven a la academia. Ahora tienes 16 años, y mañana empieza el Torneo de las Tres Escuelas."))
	return r

## Un suceso de la vida entre capítulos (o nada). No se repite en la misma historia.
static func suceso() -> Array:
	var p: Dictionary = Juego.partida
	var vistos: Array = p.get("sucesos", [])
	if vistos.size() >= 3:
		return []
	var libres := range(Mundo.SUCESOS.size()).filter(func(k): return not k in vistos)
	if libres.is_empty():
		return []
	var k: int = libres[randi() % libres.size()]
	vistos.append(k)
	p["sucesos"] = vistos
	if vistos.size() >= 3:
		Juego.logro("suceso")
	var s: Array = Mundo.SUCESOS[k]
	return [L("narrador", "— Un suceso de la vida —\n" + s[0]), L("narrador", efecto_suceso(s[1]))]

static func efecto_suceso(e: String) -> String:
	var p: Dictionary = Juego.partida
	match e:
		"truco":
			p["bono_dano"] = p.get("bono_dano", 0.0) + 0.08
			return "(Desde hoy tus golpes son un poco más fuertes.)"
		"dinero": return "Tu familia no lo olvida." + rel("familia", 1)
		"enfermo":
			p["enfermo"] = true
			return "(Empiezas la próxima pelea con menos vida.)"
		"mascota":
			p["mascota"] = true
			return "(Desde ahora pelea a tu lado en los combates, menos en los duelos uno contra uno, y tu magia se recarga un poco más rápido.)"
		"rumor": return "Hasta tu amigo de otra escuela duda un poco." + rel("amigo2", -1)
		"incendio": return "Ayudas a reconstruir con tus manos, y tu familia lo ve." + rel("familia", 2)
		"amuleto":
			p["bono_vida"] = p.get("bono_vida", 0.0) + 0.1
			return "(Con el amuleto aguantas un poco más: tienes más vida.)"
		"moneda": return f("Se la enseñas a {M}, que la guarda sin decir nada. Pero algo le preocupa.") + rel("mentor", 1)
	return ""

static func derrota_final() -> Array:
	if Juego.partida.get("camino", "") == "sombra":
		return [L("narrador", "{R} te vence entre las ruinas. Las cadenas de sombra se rompen y {V} huye sin mirarte."),
			L("rival", "Se acabó, {H}. Vuelve con nosotros... o no vuelvas nunca."),
			L("narrador", "Te quedas sol{O} entre las piedras, sin bando y sin nombre.")]
	# 0.9.4 · rendirte en las ruinas ya no termina el juego: {M} entra a tiempo y la historia sigue
	return [L("narrador", "Caes de rodillas. {V} te mira desde arriba y se ríe."),
		L("villano", "¿Esto es todo? Ni siquiera vale la pena acabar contigo."),
		L("narrador", "Antes de irse, {V} le hace un corte en la mano a {F} y guarda unas gotas de sangre en un frasco. Luego desaparece en un destello rojo."),
		L("narrador", "{M} entra en las ruinas y rompe las cadenas de {F}. Llegó a tiempo... pero no gracias a ti."),
		L("mentor", "Sin vencer a {V}, los Visionarios no te dejarán hacer la Prueba de Ascenso. Pero esto no termina aquí."),
		L("heroe", "Entonces lo demostraré de otra forma.")]

## 0.9.4 · Días de descanso entre la cima y el final: todos quieren saber cómo fue
static func descanso() -> Array:
	var r := [L("narrador", "— Cuatro días después —\nLas Magic Canes vuelven a su cámara. Por primera vez en semanas, duermes hasta tarde."),
		L("narrador", "Tu familia viene a verte a la academia. Te abrazan tan fuerte que casi no puedes respirar."),
		L("heroe", "(¿Qué les cuentas del castillo?)", [["Toda la verdad, hasta lo que dio miedo.", "descanso_verdad"], ["Que no fue para tanto.", "descanso_quitar"]]),
		L("amigo", "{H}... allí arriba pensé que no volvíamos. ¿Tú tuviste miedo?", [["Sí. Muchísimo.", "descanso_miedo"], ["Un poco. Pero estabas tú.", "descanso_amigo"]]),
		L("rival", "No te creas mucho. Si llego a ir yo primero, también lo habría hecho."),
		L("rival", "...Pero lo hiciste tú. Bien hecho, {H}.")]
	r.append(L("mentor", "Mañana es el día. Descansa esta noche. Pase lo que pase, ya hiciste algo que nadie va a olvidar."))
	return r

# ---------------------------------------------------------
# La Prueba de Ascenso: dos peleas para poder ser Visionario Divino
# ---------------------------------------------------------
const PRUEBA1 := {"olas": [{"x": 0, "e": ["examinador"], "jefe": "examinador"}], "fondo": 12, "titulo": "Primera prueba: el Examinador", "vida": 1.0, "cartel": "¡PRUEBA!", "solo": true, "musica": "prueba"}
## La segunda prueba son dos oleadas: un campeón en cada una, siempre uno contra uno
const PRUEBA2 := {"olas": [{"x": 0, "e": ["campeon"], "jefe": "campeon"}, {"x": 200, "e": ["campeon"], "jefe": "campeon"}], "fondo": 12, "titulo": "Segunda prueba: los campeones de {RESC}", "vida": 1.0, "cartel": "¡PRUEBA!", "solo": true, "musica": "prueba"}

static func prueba_intro() -> Array:
	var r := [L("narrador", "Días después de las ruinas, una carta con el sello de los ocho Visionarios llega a tu cuarto."),
		L("narrador", "— La Prueba de Ascenso —\nPor vencer a {V} y salvar a {F}, los Visionarios Divinos te dan una oportunidad que casi nadie recibe. Quien supere las dos pruebas ocupará uno de los puestos vacíos."),
		L("mentor", "Primera prueba: vencer al Examinador. Esta noche, el Consejo te recibirá. Después vendrá la segunda: los dos campeones de {RESC}, uno contra uno."),
		L("mentor", "Si pierdes, el reino igual recordará lo que hiciste en las ruinas. Pero no podrás ser Visionario Divino.")]
	if confianza("mentor") <= -2:
		r.append(L("mentor", "Te seré sincer{O}: no creo que pases. Pero la ley dice que puedes intentarlo."))
	elif confianza("mentor") >= 2:
		r.append(L("mentor", "Confío en ti. Demuéstrales lo que yo ya vi."))
	return r

static func tras_prueba(n: int, gano: bool) -> Array:
	var r := []
	if n == 1:
		if gano:
			r.append(L("narrador", "El Examinador baja la varita y asiente. \"Primera prueba superada. Esta noche, el Consejo te espera.\""))
		else:
			r.append(L("narrador", "El Examinador niega con la cabeza. \"Hoy no.\" Ya no podrás ser Visionario... pero el Consejo quiere verte igual esta noche."))
		r.append(L("mentor", "Ponte tu mejor ropa, {H}. No todos los días se entra en el Salón del Consejo."))
	else:
		if gano:
			r.append(L("narrador", "Los dos campeones de {RESC} quedan en el suelo. La arena se queda en silencio... y luego estalla."))
		else:
			r.append(L("narrador", "Los campeones de {RESC} te derrotan. Te levantas despacio, con la cabeza alta."))
		if Juego.partida.get("prueba1", false) and Juego.partida.get("prueba2", false):
			r.append(L("mentor", "Pasaste las dos pruebas. Mañana, en el Salón del Consejo, los ocho Visionarios te esperan."))
		else:
			r.append(L("mentor", "No pasaste la Prueba de Ascenso. No serás Visionario Divino... pero detuviste a {T} y salvaste las Magic Canes. Los cinco reinos no lo van a olvidar."))
	return r

# ---------------------------------------------------------
# Entrenamientos: la Segunda Piel (2.º año, con tu mentor) y el INVOCAR
# ---------------------------------------------------------
static func entreno_piel_intro() -> Array:
	var sp: Array = Mundo.SEGUNDA_PIEL[Juego.heroe["magia"]]
	return [L("narrador", "Una mañana de invierno, {M} te despierta antes del amanecer y te lleva al patio vacío."),
		L("mentor", "Tienes más de una línea, {H}. Eso significa que dentro de ti duerme una Segunda Piel: tu magia puede cubrirte como una armadura."),
		L("mentor", "La tuya se llama " + sp[0] + ". Pero no aparece sola. Hay que llamarla con el cuerpo y con la cabeza a la vez."),
		L("mentor", "Haz lo que yo te diga, justo cuando te lo diga. Si fallas, empezamos otra vez. Tenemos toda la mañana.")]

static func entreno_piel_fin() -> Array:
	var sp: Array = Mundo.SEGUNDA_PIEL[Juego.heroe["magia"]]
	return [L("narrador", "Tu magia te envuelve de golpe. " + sp[1]),
		L("mentor", "¡Ahí está! " + sp[0] + ". Desde hoy, cuando tu barra de línea se llene, toca 2ª PIEL en la pelea."),
		L("narrador", "(Aprendiste la Segunda Piel: " + sp[0] + ".)")]

static func entreno_invocar_intro(segunda: bool) -> Array:
	var v: Array = Mundo.VARAS[Juego.heroe["vara"]]
	if segunda:
		return [L("narrador", "La última noche antes de partir, tu Magic Cane tiembla en tu mano. Esta vez no espera a que la llames."),
			L("narrador", "—Me rendiste una vez —susurra " + v[1] + "—. Te doy una última oportunidad. Será más difícil. Si fallas, pelearás sin mí.")]
	# primero el mentor te explica qué es INVOCAR y por qué te entrena; después habla la vara
	return [L("narrador", "El tercer día de la semana, {M} te sube a la azotea de la torre más alta. Abajo, la academia entera entrena."),
		L("mentor", "Creo que es momento de contártelo, {H}. Lo que vamos a enfrentar tiene catorce Magic Canes. Tú tienes una. Necesitas que te responda."),
		L("mentor", "¿Recuerdas las quince varas que bajaron del cielo después del tratado? Durante años, todos creyeron que eran solo armas muy fuertes."),
		L("mentor", "Hasta que alguien, a punto de perder una batalla, gritó el nombre de su vara... y la vara le contestó."),
		L("mentor", "Dentro de cada Magic Cane duerme quien la forjó. Si lo llamas y te acepta, viene a pelear a tu lado. A eso lo llamamos INVOCAR."),
		L("mentor", "Funciona así: primero entras en tu Segunda Piel. Cuando tu línea se llene otra vez, llamas a tu vara... y su poder cae sobre tus enemigos."),
		L("mentor", "Pero la vara no obedece a cualquiera. Antes te pondrá a prueba. Por eso te traje aquí arriba: si algo sale mal, no habrá nadie a quien herir."),
		L("narrador", "Como si te hubiera oído, tu Magic Cane empieza a brillar sobre tus rodillas."),
		L("narrador", "Una voz antigua llena la noche: —Soy " + v[1] + ". Me llevas desde niñ{O}, pero nunca me has llamado de verdad."),
		L("narrador", "—Si quieres mi poder, demuéstrame que puedes soportarlo. No será fácil. Puedes intentarlo cuantas veces quieras... o rendirte."),
		L("mentor", "Ya te habló. Desde aquí nadie puede ayudarte: solo tú. Yo estaré en la escalera.")]

static func entreno_invocar_fin(exito: bool, segunda: bool) -> Array:
	var v: Array = Mundo.VARAS[Juego.heroe["vara"]]
	if exito:
		return [L("narrador", "La luz de la vara te atraviesa y por un instante ves detrás de ti la figura de " + v[1] + "."),
			L("narrador", "—Ahora sí —dice—. Cuando estés en tu Segunda Piel y tu línea vuelva a llenarse, llámame: toca INVOCAR."),
			L("narrador", "(Aprendiste a INVOCAR: " + v[3] + ".)")]
	if segunda:
		return [L("narrador", "La luz de la vara se apaga del todo. " + v[1] + " ya no responde."),
			L("heroe", "Entonces lo haré con mis propias manos.")]
	return [L("narrador", "Dejas la vara sobre la mesa. La voz se calla, pero la luz no se apaga del todo."),
		L("narrador", "—Volveré a preguntarte —susurra—. Antes de partir.")]

## La noche antes del torneo: otra decisión con consecuencias
static func antes_torneo() -> Array:
	var r := [L("narrador", "La noche antes del torneo, un alumno encapuchado te para en un pasillo y te enseña un frasco que brilla."),
		L("narrador", "\"Polvo de estrella prohibido. Con esto pegarás más fuerte mañana. Nadie lo sabrá.\""),
		L("heroe", "(¿Qué haces?)", [["Aceptar el frasco.", "trampa_si"], ["Rechazarlo y avisar a {M}.", "trampa_no"]])]
	if confianza("familia") >= 2:
		Juego.partida["familia_gradas"] = true
		r.append(L("narrador", "A la mañana siguiente, en las gradas, ves a tu familia. Vinieron desde tu casa solo para verte. (Empiezas el torneo con la barra de línea llena.)"))
	elif confianza("familia") <= -2:
		r.append(L("narrador", "Buscas a tu familia en las gradas. No vino nadie."))
	if confianza("amigo2") >= 0:
		r.append(L("amigo2", "¡{H}! En el torneo seremos rivales, pero fuera de él seguimos siendo amigos, ¿eh?"))
	else:
		r.append(L("amigo2", "Hoy no somos amigos, {H}. Solo rivales."))
	return r

## Antes de entrar en las ruinas. Si nadie confía en ti, el villano te tienta.
static func antes_ruinas() -> Array:
	if confianza_total() > -3:
		return []
	return [L("narrador", "Frente a las ruinas de {REINO}, una voz suena dentro de tu cabeza."),
		L("villano", "Nadie confía en ti, {H}. Ni tu familia, ni tus amigos, ni tu Visionario. Yo sí. Únete a mí y nadie volverá a darte la espalda."),
		L("heroe", "(¿Qué haces?)", [["Rechazarl{OV}: vas a salvar a {F}.", "rechazar_sombra"], ["Fingir que aceptas... y quedarte con su poder.", "tirano"]])]

# ---------------------------------------------------------
# Confianza: lo que eliges cambia cómo te ven los demás, y eso cambia el futuro
# ---------------------------------------------------------
const NOMBRE_REL := {"familia": "Tu familia", "amigo": "{F}", "amigo2": "{F2}", "rival": "{R}", "mentor": "{M}"}
## Qué persona recuerda cada escena del juego de texto, y cuánto
const REL_ESCENA := {"HOGAR": ["familia", 1], "PRIMER_ANO|0": ["amigo", 2], "PRIMER_ANO|1": ["amigo2", 2], "PRIMER_ANO|2": ["rival", 1],
	"PRIMER_ANO_EXTRA|0": ["amigo", 1], "PRIMER_ANO_EXTRA|1": ["mentor", 1], "PRIMER_ANO_EXTRA|2": ["amigo2", 1],
	"SEGUNDO_ANO|0": ["amigo", 1], "SEGUNDO_ANO|1": ["amigo", 1], "SEGUNDO_ANO|2": ["mentor", 1], "SEGUNDO_ANO|3": ["mentor", 1],
	"SEGUNDO_ANO_EXTRA|0": ["amigo", 1], "SEGUNDO_ANO_EXTRA|1": ["amigo2", 2], "SEGUNDO_ANO_EXTRA|2": ["amigo", 1], "SEGUNDO_ANO_EXTRA|3": ["mentor", 1],
	"TERCER_ANO|0": ["mentor", 1], "TERCER_ANO|1": ["mentor", 1], "TERCER_ANO|2": ["amigo", 2], "TERCER_ANO|3": ["amigo", 1]}

static func confianza(quien: String) -> int:
	return int(Juego.partida.get("rel", {}).get(quien, 0))

## Cuánto confían en ti todos juntos (sin contar al rival)
static func confianza_total() -> int:
	return confianza("familia") + confianza("amigo") + confianza("amigo2") + confianza("mentor")

## Cambia la confianza de alguien y devuelve el aviso, por ejemplo "(Iris recordará esto.)"
static func rel(quien: String, d: int) -> String:
	var r: Dictionary = Juego.partida.get("rel", {})
	r[quien] = int(r.get(quien, 0)) + d
	Juego.partida["rel"] = r
	if d == 0:
		return ""
	var n: String = NOMBRE_REL[quien]
	if quien == "rival":
		return f(" (%s te respeta más.)" % n) if d > 0 else f(" (%s te odia un poco más.)" % n)
	return f(" (%s confía más en ti.)" % n) if d > 0 else f(" (%s recordará esto.)" % n)

## v0.8.3 · Por qué vas al reino del villano: el rastro, la fortaleza de la guerra y el tratado
## 0.8.5 · El tratado deja cruzar a quien va en paz, pero nadie puede entrar a pelear: vais de incógnito
static func rumbo_reino() -> Array:
	var reino: String = Juego.heroe["villano"]["reino"]
	var info: Dictionary = Mundo.INFO_REINOS.get(reino, {})
	var r := [L("mentor", "Seguí el rastro de su magia toda la noche. Se llevó a {F} a {REINO}."),
		L("mentor", "A las ruinas de la Fortaleza Vieja: cayó en la guerra, antes del tratado, y nadie la volvió a levantar."),
		L("mentor", "{REINO} es uno de los reinos donde la marca de aquella guerra nunca se borró. La gente de allí no se acerca a esas ruinas.")]
	if str(info.get("rumbo", "")) != "":
		r.append(L("narrador", "{REINO}. " + str(info["rumbo"])))
	r.append_array([L("heroe", "Entonces vamos ya. ¿Qué esperamos?"),
		L("mentor", "Escucha bien. El tratado deja cruzar a cualquiera que vaya en paz: a visitar a alguien, a comerciar, a vivir allí."),
		L("mentor", "Pero nadie puede entrar en otro reino a pelear. Si nos ven llegar con las varas en alto, {REINO} lo tomará como un ataque... y eso puede empezar otra guerra."),
		L("mentor", "Así que iremos de incógnito: como viajeros, sin los escudos de la academia y con las varas escondidas bajo la capa."),
		L("heroe", "¿Y si en las ruinas nos atacan?"),
		L("mentor", "Defenderse no rompe el tratado. Atacar, sí. Que ellos den el primer golpe."),
		L("mentor", "La escoba nos dejará en el bosque, antes del muro. Volar por encima de la frontera llamaría demasiado la atención.")])
	return r

## 0.8.5 · El paso de la frontera: vais de incógnito y un guardia hace preguntas. Siempre conseguís pasar.
static func paso_frontera() -> Array:
	return [L("narrador", "Al amanecer llegáis a pie al paso del muro. Hay una fila de carretas, mercaderes con sacos y una familia con un burro."),
		L("narrador", "Os ponéis la capucha de viaje. Debajo, la vara pesa más que nunca."),
		L("guardia", "¡Los siguientes! ¿De dónde venís y a qué entráis en {REINO}?"),
		L("heroe", "(¿Qué le dices?)", [["Vamos a visitar a un familiar.", "paso_familia"], ["Somos comerciantes: vendemos tinta y pergamino.", "paso_comercio"], ["No decir nada y mirar al suelo.", "paso_callar"]])]

static func tras_paso() -> Array:
	return [L("guardia", "Bienvenidos a {REINO}. Y un consejo: no os acerquéis a la Fortaleza Vieja. Allí ya no vive nadie... o eso dicen."),
		L("mentor", "(en voz baja) Ya estamos dentro. A partir de aquí, ni una palabra de la academia.")]

static func escena3() -> Array:
	# Escena animada: la llegada del villano al estadio del torneo
	var h: Dictionary = Juego.heroe
	var v: Dictionary = h["villano"]
	var r := []
	var perdido: bool = Juego.partida.get("torneo_perdido", false)
	var colocar := [["poner", "mentor", "mentor", 60], ["poner", "amigo2", "amigo2", 120], ["poner", "amigo", "amigo", 170],
		["poner", "heroe", "heroe", 250, 1, "dolor" if perdido else "quieto"], ["poner", "rival", "rival", 390, -1, "quieto" if perdido else "dolor"]]
	if perdido:
		# perdiste el torneo: tu rival gana, pero la historia sigue
		r.append(LA("rival", "Gané yo, {H}. Te dije que no eras rival para mí. Recuérdalo.", colocar))
		r.append(LA("mentor", "Levántate. Perder un torneo no te hace menos. Rendirse sí.", [["pose", "heroe", "quieto"], ["mover", "mentor", 200, 0.8]]))
		r.append(L("heroe", "(¿Qué haces?)", [["Felicitar a {R}.", "felicitar_rival"], ["Irte sin decir nada.", "irse_rival"]]))
	elif Juego.partida.get("reto", false):
		r.append(LA("rival", "Me... ganaste. Acepté tu reto y perdí. No lo olvidaré, {H}.", colocar))
		r.append(L("heroe", "(¿Qué haces con {R}?)", [["Darle la mano para levantarse.", "mano_rival"], ["Darle la espalda.", "espalda_rival"]]))
	else:
		r.append(LA("rival", "Suerte. Fue pura suerte. La próxima vez no será igual.", colocar))
		r.append(L("heroe", "(¿Qué haces con {R}?)", [["Darle la mano para levantarse.", "mano_rival"], ["Darle la espalda.", "espalda_rival"]]))
	r.append(LA("narrador", "De pronto, el cielo del estadio se vuelve rojo. Una figura con capa aparece sobre la torre de {ESC}.",
		[["cielo", "#a0102899", 1.2], ["temblor", 0.6], ["aparece", "villano", "villano", 500, -70],
		 ["mirar", "heroe", 1], ["mirar", "amigo", 1], ["pose", "rival", "quieto"], ["mirar", "rival", 1], ["zoom_a", "villano", 1.5, 1.4]]))
	if v.get("previo", false):
		r.append(L("narrador", "Ese rostro... es {V}. Hace años fue protagonista de otra historia, en esta misma academia. Algo l{OV} cambió para siempre."))
	# primero habla, luego atrapa a tu amigo, y solo al final desaparece
	# solo da pistas: su pasado lo cuenta cuando lo derrotas
	r.append(LA("villano", "Soy {V}. " + PISTAS[motivo_n()],
		[["zoom_a", "villano", 2.0, 0.8]]))
	r.append(L("villano", "Y empezaré llevándome a alguien que te importa."))
	r.append(LA("narrador", "Unas cadenas de sombra salen del suelo y atrapan a {F}.",
		[["zoom", 1.0, 320, 0.6], ["cadenas", "villano", "amigo"], ["pose", "amigo", "dolor"], ["destello", "#c02848"], ["temblor", 0.4]]))
	if confianza("amigo") <= -2:
		r.append(L("amigo", "¡{H}...! No. Tú no vendrás por mí. Nunca estuviste cuando te necesité."))
	else:
		r.append(L("amigo", "¡{H}! ¡Ayúdame!"))
	r.append(L("heroe", "(¿Qué haces?)", [["\"¿Por qué haces esto? Hablemos.\"", "hablar"], ["\"¡Suelta a {F}!\"", "gritar"]]))
	r.append(L("villano", "Si l{OF} quieres de vuelta, ven a las ruinas de {REINO}. Ahí te espero, {H}."))
	r.append(LA("narrador", "{V} se eleva con {F} entre sus cadenas y desaparece en un destello rojo.",
		[["llevarse", "villano", "amigo"], ["destello", "#c02848"], ["temblor", 0.5]]))
	if Juego.partida.get("promesa", false):
		r.append(LA("heroe", "Le hice una promesa a {F}. Voy a buscarl{OF}.", [["cielo", "#a0102800", 1.5], ["mover", "heroe", 340, 1.0], ["zoom_a", "heroe", 1.5, 1.0]]))
	else:
		r.append(LA("heroe", "No puedo quedarme aquí mirando.", [["cielo", "#a0102800", 1.5], ["mover", "heroe", 340, 1.0], ["zoom_a", "heroe", 1.5, 1.0]]))
	# quién te acompaña a las ruinas depende de cómo trataste a cada uno
	r.append(LA("heroe", "(¿Quién vendrá contigo?)", [["zoom", 1.0, 320, 0.7]], [["Mirar a tu alrededor.", "elegir_aliado"]]))
	r.append(LA("mentor", "Los demás Visionarios tardarán en llegar. Iré contigo hasta las ruinas, pero allí dentro pelearás tú. Si vas, no mueras. Es una orden.", [["mover", "mentor", 230, 1.0]]))
	if confianza("mentor") >= 2:
		Juego.partida["bendicion"] = true
		r.append(L("mentor", "Toma mi bendición. (Tendrás más vida en las ruinas.)"))
	elif confianza("mentor") <= -2:
		r.append(L("mentor", "Y no esperes que vaya a salvarte. No después de cómo te has portado."))
	return r

static func despertar() -> Array:
	return [
		L("narrador", "Estás a punto de caer... y algo se rompe dentro de ti. Una tercera línea se enciende en tu piel."),
		L("narrador", "Lejos, en su cámara secreta, una Magic Cane rompe su sello. Cruza el cielo como una estrella fugaz y cae en tu mano: la {VARA}, de {DEIDAD}. Te eligió en el último segundo."),
		L("villano", "¿Una tercera línea? ¡Imposible!"),
	]

## Lo que el villano cuenta de su pasado al caer, según por qué vino
const PASADOS := [
	["Hace cien años, en {REINO} había un templo. Dentro brillaba el Corazón, la reliquia que protegía nuestras tierras.",
		"Cuando se firmó el tratado, los otros reinos se lo llevaron. Dijeron que era para guardar la paz.",
		"Desde entonces mi tierra se apaga. Los árboles se secan y el altar sigue vacío."],
	["Antes del tratado, los ejércitos de los otros reinos marcharon sobre {REINO}. Quemaron nuestros pueblos.",
		"Después, los reyes firmaron la paz... y nadie volvió a hablar de los pueblos quemados.",
		"Mi abuela esperó toda su vida una disculpa. Murió junto a la ventana, sin recibirla."],
	["Los muros del tratado se levantaron con la magia de los magos de {REINO}.",
		"Los alzaron hasta quedarse sin fuerzas. Muchos no volvieron a levantarse.",
		"Nadie escribió sus nombres. Solo hay una piedra lisa, y las flores que llevamos los que quedamos."],
	["Cuando las quince Magic Canes bajaron del cielo, se quedaron en los otros reinos. Allí esperan a quien nazca con tres líneas y las merezca.",
		"A {REINO} no le tocó ninguna. Aquí todos tenemos varas, pero quien nace con tres líneas nunca encuentra una Magic Cane que lo elija. Su mayor poder se queda dormido.",
		"Una noche, mirando las estrellas, juré que algún día traería las varas a casa."],
	["Nadie me quitó nada. Nací con dos líneas y todos me llamaban prodigio.",
		"Pero siempre había alguien con tres líneas. Alguien a quien una Magic Cane elegía... y a mí nunca.",
		"Así que dejé de esperar a los dioses. Si las varas no me eligen, las tomaré yo. Todas."],
]
## Cómo cierra su recuerdo, según el motivo (los hechos de hace cien años no los vivió él)
const PASADOS_CIERRE := [
	"Crecí rezando frente a ese altar vacío, {H}. Y juré llenarlo.",
	"Crecí oyendo a mi abuela contarlo cada noche. Su herida se hizo mía.",
	"Mi familia lleva cien años llevando flores a esa piedra. Yo vine a cobrar lo que se les debe.",
	"Nací con dos líneas en una tierra sin Magic Canes, {H}. Juré que eso cambiaría.",
	"No vine a vengar a nadie, {H}. Vine porque lo quiero todo.",
]
## Lo que dice al aparecer: una pista, sin contarlo todo
const PISTAS := [
	"Los reyes firmaron la paz hace cien años... pero hay cosas que nunca devolvieron. Vengo a recuperarlas.",
	"Los reyes firmaron la paz hace cien años... pero hay pueblos que nadie recuerda. Yo sí.",
	"Los reyes firmaron la paz hace cien años... y alguien pagó esa paz con su vida. Vengo a cobrar.",
	"Los reyes firmaron la paz hace cien años... y repartieron lo que bajó del cielo. A mi tierra no le tocó nada.",
	"Los reyes firmaron su paz, los dioses repartieron sus varas... y nadie me preguntó a mí. Vengo por lo que quiero.",
]
## Lo que dice después de su recuerdo, antes de deshacerse
## (desde la 0.7.1 es un subordinado: su motivo es por qué sirve a su amo)
const PASADOS_FIN := [
	"Mi amo me prometió que el altar de {REINO} volvería a brillar. Por eso le sirvo.",
	"Mi amo me prometió que nadie volvería a olvidar los pueblos quemados. Por eso le sirvo.",
	"Mi amo me prometió que la deuda de los muros se pagaría por fin. Por eso le sirvo.",
	"Mi amo me prometió que {REINO} tendría sus propias Magic Canes. Por eso le sirvo.",
	"Mi amo me prometió una parte de todo lo que tome. Y yo lo quiero todo.",
]
static func motivo_n() -> int:
	return max(0, Mundo.MOTIVOS.find(Juego.heroe["villano"].get("motivo", "")))

static func escena_final() -> Array:
	# Escena animada en las ruinas: el villano cae y, según tu camino, pasa una cosa u otra
	var colocar := [["poner", "heroe", "heroe", 230], ["poner", "villano", "villano", 400, -1, "dolor"],
		["poner", "amigo", "amigo", 520, -1, "dolor"], ["cadenas", "villano", "amigo"]]
	var aliado: String = Juego.partida.get("aliado", "amigo2")
	if aliado in ["amigo2", "rival"]:
		colocar.append(["poner", aliado, aliado, 160])
	match Juego.partida.get("camino", ""):
		"sombra":
			return [LA("narrador", "{R} cae entre las ruinas. “¿Por qué, {H}? Todos creíamos en ti...”", colocar),
				L("heroe", "Nadie creyó en mí. Nunca."),
				LA("villano", "Bien hecho. Desde hoy eres mi mano derecha. Juntos, {REINO} será solo el comienzo.",
					[["pose", "villano", "quieto"], ["zoom_a", "villano", 1.6, 0.8]]),
				L("narrador", "Desde una celda de sombra, {F} te mira sin decir nada.")]
		"tirano":
			# cinemática: le robas el poder al villano
			return [LA("narrador", "{V} cae de rodillas. Te acercas despacio...", colocar + [["mover", "heroe", 340, 1.4]]),
				LA("narrador", "...y las cadenas de sombra sueltan a {F} y se enroscan en tu brazo.",
					[["soltar", "amigo"], ["cadenas", "villano", "heroe"], ["zoom_a", "heroe", 1.6, 0.8]]),
				LA("villano", "¿Qué haces? ¡Ese poder es mío!", [["zoom_a", "villano", 1.8, 0.5], ["temblor", 0.3]]),
				LA("heroe", "Ya no.", [["robar", "villano", "heroe"], ["cielo", "#40108099", 1.5], ["zoom", 1.3, 370, 2.0]]),
				LA("narrador", "Absorbes todo su poder. {V} se desvanece como humo. Las ruinas tiemblan.",
					[["desvanecer", "villano"], ["aura", "heroe", "#a040ff"], ["temblor", 0.8], ["destello", "#a040ff"], ["zoom", 1.0, 320, 1.0]]),
				LA("amigo", "{H}... ¿qué te has hecho?", [["pose", "amigo", "quieto"], ["mover", "amigo", 600, 0.8], ["mirar", "amigo", -1]])]
	var r := [
		LA("narrador", "{V} cae de rodillas entre las ruinas. Las cadenas de sombra se deshacen.", colocar + [["soltar", "amigo"]]),
		LA("villano", "Así que esta es la fuerza de {ESC}... Escucha, {H}. Antes de irme, sabrás por qué vine.",
			[["zoom_a", "villano", 1.7, 0.8]]),
		# la cinemática del recuerdo: cuenta su pasado con imágenes
		{"q": "narrador", "t": "", "op": [], "cine": "villano"},
		LA("villano", PASADOS_FIN[motivo_n()],
			[["zoom", 1.0, 320, 0.8]]),
		LA("narrador", "{V} se deshace en ceniza roja. Entre la ceniza brilla algo pequeño y rojo... y el viento se lo lleva antes de que puedas verlo.",
			[["zoom", 1.0, 320, 0.8], ["desvanecer", "villano"], ["destello", "#c02848"]]),
	]
	if Juego.partida.get("promesa", false):
		r.append(LA("amigo", "¡{H}! Viniste... Cumpliste tu promesa.", [["pose", "amigo", "quieto"], ["mover", "amigo", 300, 0.9]]))
	else:
		r.append(LA("amigo", "Viniste por mí... Gracias, {H}.", [["pose", "amigo", "quieto"], ["mover", "amigo", 300, 0.9]]))
	match aliado:
		"amigo2": r.append(L("amigo2", "¡Lo logramos! Espera a que se enteren en {F2ESC}."))
		"rival": r.append(L("rival", "No te acostumbres. La próxima vez que nos veamos, seremos rivales otra vez."))
	r.append(LA("mentor", "Me quedé fuera cubriendo la salida, pero vi lo suficiente. %s" % ("Me equivoqué contigo." if (Juego.heroe["clase"] == "Pueblerino" or Juego.heroe["lineas"] == 1) else "Lo hiciste bien."),
		[["poner", "mentor", "mentor", -40], ["mover", "mentor", 100, 1.2]]))
	r.append(LA("amigo", "Solo me hizo un corte en la mano y guardó la sangre en un frasco. No sé para qué... qué raro.", [["mirar", "amigo", -1]]))
	r.append(L("mentor", "Ya pasó. Volvamos a la academia: el Consejo querrá verte."))
	return r

# ---------------------------------------------------------
# 0.7.4 · El robo de las Magic Canes y la semana de entrenamiento
# ---------------------------------------------------------
## Cuántas Magic Canes se llevó: si tú tienes una, quedaban catorce
static func varas_robadas() -> String:
	return "las catorce que quedaban" if Juego.heroe.get("vara", -1) >= 0 else "las quince"

## En el Salón del Consejo, tras la alarma: los Visionarios cuentan lo que pasó en la cámara
static func academia_robo() -> Array:
	Juego.asegurar_traidor()
	var r := [
		L("narrador", "La ceremonia se acaba. Hay Visionarios por todas partes y los alumnos hablan en voz baja."),
		L("mentor", "Alguien entró en la cámara de las Magic Canes y se llevó " + varas_robadas() + ". {DEF} intentó detenerlo."),
		L("heroe", "¿La cámara de las Magic Canes? Ni siquiera sabía que existía."),
		L("mentor", "Casi nadie lo sabe. Solo los ocho Visionarios Divinos conocen el camino y los sellos. Por eso es tan grave."),
		L("defensor", "Era un encapuchado. Rompió los sellos uno a uno, como si los hubiera estudiado durante años. Le pregunté por qué... y solo dijo: «Tengo mis motivos»."),
		L("defensor", "Pero el último sello no se abre con magia. Lo puso la familia de {F} hace trescientos años: solo se abre con su sangre."),
		L("amigo", "Mi sangre... El frasco. ¡En las ruinas me cortó la mano y se llevó mi sangre!"),
		L("heroe", "Entonces el secuestro nunca fue por {F}. Era para abrir la cámara."),
		L("defensor", "Y mientras todos mirábamos la ceremonia, él bajaba a la cámara. Sé que lo conocía, {H}. Su voz... pero su magia prohibida me borró su cara de la memoria."),
	]
	if Juego.traidor_es_custodio():
		r.append(L("mentor", "Y el Gran Custodio de las 15 Varas ha desaparecido. Su asiento estaba vacío esta noche."))
	else:
		r.append(L("mentor", "{DEF} es el Gran Custodi{ODEF}: proteger esas varas es su deber. Y aun así no pudo con él. Y el asiento vacío del Consejo... ahora sabemos por qué estaba vacío."))
	r.append(L("mentor", "Esa magia no se aprende en ninguna academia. Alguien la inventó... y con las Magic Canes en sus manos podría romper el tratado entero."))
	if Juego.heroe.get("vara", -1) >= 0:
		r.append(L("narrador", "Tu Magic Cane, {VARA}, tiembla en tu mano. Es como si llamara a sus hermanas."))
	r.append(L("mentor", "Las varas dejan un rastro de luz. Va hacia el norte... y después sube, hacia las nubes. Necesitamos tiempo para saber dónde termina."))
	r.append(L("mentor", "Una semana. Mientras los Visionarios siguen el rastro, tú vas a entrenar como nunca, {H}. Cuando lo encontremos, vendrás con nosotros."))
	return r

## Siete días: la semana de entrenamiento antes de ir a buscar las varas
static func semana_inicio() -> Array:
	var r := [L("narrador", "— Día 1 —\nAntes del amanecer, el patio ya está lleno. Nadie habla de otra cosa que no sea el robo."),
		L("rival", "Me enteré de que vienes con nosotros. No me retrases, {H}."),
		L("mentor", "Hoy, lo básico: golpes, esquives y aguante. Mañana, más."),
		L("narrador", "— Día 2 —\n{F} entrena a tu lado aunque todavía tiene la mano vendada.")]
	if confianza("amigo") >= 2:
		r.append(L("amigo", "Esta vez quiero ayudar. No voy a quedarme esperando a que me rescaten otra vez."))
	elif confianza("amigo") <= -2:
		r.append(L("amigo", "No me mires así. Sé que no confías en mí... pero era mi sangre, {H}."))
	else:
		r.append(L("amigo", "Era la sangre de mi familia. Tengo que ayudar a arreglar esto."))
	return r

## Después del INVOCAR (o sin él): el combate de práctica
static func semana_practica() -> Array:
	return [L("narrador", "— Día 5 —\n{M} te lleva al centro del patio. Enfrente te espera {R}."),
		L("mentor", "Allí arriba no habrá segundas oportunidades. Pelead en serio. Sin ayuda."),
		L("rival", "Por fin. Llevo toda la semana esperando esto.")]

static func semana_tras_practica(gano: bool) -> Array:
	if gano:
		return [L("rival", "...Está bien. Has mejorado. No se lo digas a nadie."), L("mentor", "Eso es. Así quiero verte allí arriba.")]
	return [L("rival", "Otra vez será. Pero no estuviste mal, {H}."), L("mentor", "Te levantaste cada vez. Eso es lo que cuenta allí arriba.")]

## Día 7: el rastro termina en el cielo
static func semana_fin() -> Array:
	return [L("narrador", "— Día 7 —\nAl anochecer, {DEF} vuelve con los ojos cansados."),
		L("defensor", "Lo encontramos. El rastro de las varas termina en el cielo, sobre las montañas del norte. Hay un castillo flotando entre las nubes."),
		L("mentor", "Iremos ocho: cuatro Visionarios Divinos y los cuatro alumnos más fuertes de las academias. Tú eres uno de ellos, {H}."),
		L("heroe", "¿Y el tratado? Antes tuvimos que entrar de incógnito."),
		L("defensor", "Esto ya no es un asunto de un solo reino. Con {NV} Magic Canes puede amenazar a todos los reinos a la vez. El tratado le da al Consejo el derecho de detenerlo. Esta vez iremos a la vista de todos."),
		L("heroe", "Entonces vamos a buscarlas."),
		L("mentor", "Partimos pasado mañana, al amanecer. Usa el día de mañana para despedirte de quien tengas que despedirte.")]

## 0.7.5 · Lo que respondes a la voz del villano
static func tras_voz() -> Array:
	var r := [L("heroe", "(Te tiemblan las manos. Pero ya lo decidiste.)")]
	if Juego.heroe.get("vara", -1) >= 0:
		r.append(L("narrador", "Tu Magic Cane, {VARA}, se calienta en tu mano, como si te dijera: «No vamos a ir solos.»"))
	r.append(L("heroe", "Que diga lo que quiera. Mañana me despido. Y después, voy."))
	return r

## En el castillo: la primera mano te espera
static func mano1_intro() -> Array:
	return [L("narrador", "El pasillo del centro sube y sube. Al final hay una sala redonda, abierta al cielo... y alguien sentado en las escaleras."),
		L("narrador", "Un hombre enorme con armadura negra se levanta despacio. Su brazo derecho es un guantelete de cristal morado que late como un corazón."),
		L("heroe", "Así que no estaba solo, después de todo."),
		L("garran", "Soy Garran, la Mano Derecha. Padre dijo que vendrías. Somos los más fuertes de este castillo... y yo soy el primero.", [["Entonces apártate.", "mano_reto"], ["No quiero pelear contigo.", "mano_paz"]])]

## Las dos peleas contra Garran: uno contra uno, en la sala del castillo
const MANO1_A := {"olas": [{"x": 0, "e": ["mano1"], "jefe": "mano1"}], "fondo": 10, "titulo": "El último eco: Garran, la Mano Derecha", "vida": 1.0, "cartel": "¡LA PRIMERA MANO!", "solo": true, "musica": "mano", "musica_jefe": "mano"}
const MANO1_B := {"olas": [{"x": 0, "e": ["mano1b"], "jefe": "mano1b"}], "fondo": 10, "titulo": "El último eco: el Brazo del Abismo", "vida": 1.0, "cartel": "¡SEGUNDA FORMA!", "solo": true, "musica": "mano", "musica_jefe": "mano"}

## Después de vencer (o no) a la segunda forma de Garran
static func mano1_fin(gano: bool) -> Array:
	var r := []
	if gano:
		r.append(L("narrador", "Tu último golpe da en el guantelete. El cristal se raja de arriba abajo... y se rompe en mil pedazos."))
	else:
		r.append(L("narrador", "Garran te levanta del suelo con su brazo de cristal. Entonces {R} entra por una ventana y le da con todo en la espalda."))
		r.append(L("rival", "¡Te dije que no me retrasaras, {H}! ...Ahora, ¡dale!"))
		r.append(L("narrador", "Tu golpe da justo en la grieta del guantelete. El cristal estalla en mil pedazos."))
	r.append(L("narrador", "Debajo del cristal, el brazo de Garran es un brazo normal. Se lo mira como si fuera la primera vez."))
	if Juego.partida.get("mano_paz", false):
		r.append(L("garran", "Dijiste que no querías pelear. Nadie me había dicho eso nunca."))
	r.append(L("garran", "Padre me lo puso cuando tenía tu edad. Nunca me dejó elegir... ni a mí, ni a ella."))
	r.append(L("heroe", "¿Ella?"))
	r.append(L("garran", "Te espera más arriba. Es mucho más fuerte que yo. Y no va a dudar ni un segundo."))
	r.append(L("narrador", "Garran se deja caer contra la pared. No intenta detenerte."))
	return r

## Más arriba en el castillo: la segunda mano te espera
static func mano2_intro() -> Array:
	return [L("narrador", "Las escaleras siguen subiendo. Cada piso está más oscuro, y en el aire cuelgan hilos finos como telarañas que brillan de color violeta."),
		L("narrador", "En lo alto, en una sala llena de velos, una mujer con una máscara blanca te espera de pie. No tiene ojos pintados en la máscara. Aun así, gira la cabeza justo hacia ti."),
		L("sorel", "Garran siempre fue el blando de los dos. Yo no voy a sentarme contra una pared."),
		L("heroe", "¿Tú eres «ella»?"),
		L("sorel", "Soy Sorel, la Mano Izquierda. Padre me tejió este velo para que viera cada hilo que mueves antes de que lo muevas. No puedes sorprenderme.", [["Ya veremos.", "sorel_reto"], ["¿Y tú lo elegiste?", "sorel_duda"]])]

## Las dos peleas contra Sorel: uno contra uno, en la sala de los velos
const MANO2_A := {"olas": [{"x": 0, "e": ["mano2"], "jefe": "mano2"}], "fondo": 10, "titulo": "El último eco: Sorel, la Mano Izquierda", "vida": 1.0, "cartel": "¡LA SEGUNDA MANO!", "solo": true, "musica": "mano2", "musica_jefe": "mano2"}
const MANO2_B := {"olas": [{"x": 0, "e": ["mano2b"], "jefe": "mano2b"}], "fondo": 10, "titulo": "El último eco: la Tejedora del Velo", "vida": 1.0, "cartel": "¡SEGUNDA FORMA!", "solo": true, "musica": "mano2", "musica_jefe": "mano2"}

## Después de vencer (o no) a la segunda forma de Sorel
static func mano2_fin(gano: bool) -> Array:
	var r := []
	if gano:
		r.append(L("narrador", "Tu golpe corta el hilo más grueso. Todos los demás se sueltan a la vez y caen al suelo como lluvia apagada."))
	else:
		r.append(L("narrador", "Los hilos te atan los brazos y las piernas. No puedes moverte. Entonces una luz cae del techo y los corta todos de un tajo."))
		r.append(L("narrador", "Es {DEF}, {DPUESTO}. Viene herid{ODEF}, pero de pie."))
		r.append(L("defensor", "¡Ahora, {H}! ¡Su velo no ve lo que viene de arriba!"))
		r.append(L("narrador", "Saltas por encima de los hilos y tu golpe da justo en la máscara."))
	r.append(L("narrador", "La máscara blanca se parte en dos. Debajo, Sorel tiene los ojos cerrados con fuerza, como una niña que no quiere mirar."))
	if Juego.partida.get("sorel_duda", false):
		r.append(L("sorel", "Me preguntaste si lo elegí. Nadie me había preguntado eso."))
	r.append(L("sorel", "Padre decía que sin el velo yo no veía nada. Que me perdería sin él."))
	r.append(L("narrador", "Abre los ojos despacio. Ve perfectamente."))
	r.append(L("sorel", "...Me mintió. Todos estos años."))
	if Juego.partida.get("camino", "") == "tirano":
		r.append(L("narrador", "Se oyen pasos en la escalera. Llegan dos Visionarios con cadenas de luz. Al verte, se miran entre ellos, pero no dicen nada."))
	else:
		r.append(L("narrador", "Se oyen pasos en la escalera. Llegan dos de los Visionarios que entraron contigo, con cadenas de luz en las manos."))
	r.append(L("sorel", "Que me lleven. Ve tú arriba. Él ya empezó el hechizo, y cuando termine, las {NV} varas solo le obedecerán a él."))
	r.append(L("narrador", "Sorel extiende las muñecas sin pelear. Arriba, el castillo entero empieza a temblar."))
	return r

## v0.7.9 · La cima del castillo: el encapuchado se quita la capucha
static func cima_intro() -> Array:
	var h: Dictionary = Juego.heroe
	var tr: Dictionary = h.get("traidor", {})
	var padre: String = "padre" if tr.get("genero", "M") == "M" else "madre"
	var papa: String = "Papá" if tr.get("genero", "M") == "M" else "Mamá"
	var r := [L("narrador", "La escalera termina en el cielo. En la cima no hay techo: solo un círculo de piedra, el viento, y las {NV} Magic Canes flotando en un anillo, atadas con cadenas de luz roja."),
		L("narrador", "En el centro, el encapuchado mueve las manos despacio. Está tejiendo un hechizo enorme, y cada vez que termina una palabra, las varas tiemblan."),
		L("traidor", "Llegas tarde, {H}. Garran y Sorel hicieron bien su trabajo."),
		L("heroe", "Sorel me dijo que les mentiste toda la vida. ¿Quién eres?"),
		L("narrador", "El encapuchado se ríe. Se baja la capucha y se quita la máscara negra."),
		L("narrador", "Su cara ya no es del todo humana. La piel es gris como la ceniza y está llena de grietas, y por cada grieta sale una luz morada. El pelo se le ha vuelto blanco. Sobre su cabeza flotan esquirlas de cristal negro, como una corona rota."),
		L("final", "Me conoces. Todo el reino me conoce. Soy {T}, {TPUESTO}. Uno de los ocho que juraron proteger la paz.")]
	if Juego.heroe.get("visitante", {}).get("es_traidor", false):
		r.append(L("heroe", "Tú... Tú viniste a la academia. Me preguntaste si las Magic Canes eligen bien."))
		r.append(L("final", "Y me dijiste «por algo». Esta noche vas a ver por qué."))
	r.append_array([
		L("narrador", "Unos pasos suben corriendo la última escalera. Es {M}, {PUESTO}, sin aliento. Se queda sin palabras al verle."),
		L("mentor", "¿{T}? ...¿Qué te pasó? ¿Por qué te ves así?"),
		L("final", "La magia prohibida no es gratis. Cada hechizo que aprendí me quemó un poco más por dentro. Esto es lo que queda."),
		L("final", "Pero no me importa cómo me veo. Ahora tengo más poder que cualquiera de los ocho. Más que tú, {M}."),
		L("narrador", "{T} cierra el puño. Unas cadenas rojas salen del suelo y atan a {M} contra una columna."),
		L("final", "Tú mira. Esto es entre {H} y yo.")])
	if Juego.traidor_es_custodio():
		r.append(L("final", "Me dieron las quince varas para cuidarlas. Durante treinta años las cuidé... y ninguna me eligió jamás."))
	else:
		r.append(L("final", "Durante treinta años vi pasar las quince varas a otros. Ninguna me eligió jamás. Ni una sola."))
	match int(h.get("hijo_villano", 0)):
		1:
			r.append(L("heroe", "...No. No puede ser. ¿%s?" % papa))
			r.append(L("final", "Siempre te dije que trabajaba hasta tarde en el Consejo. Era verdad, a medias."))
			r.append(L("final", "Te crié para este día, {H}. Ponte a mi lado y las {NV} serán nuestras."))
		2:
			r.append(L("final", "Y tú... tienes mis ojos. Te dejé en una puerta cuando eras un bebé. Tenía cosas más importantes que hacer."))
			r.append(L("heroe", "¿Eres mi %s? ...Entonces ya sé de dónde sale toda esta rabia." % padre))
	r.append(L("final", "Esta noche termino el hechizo. Cuando acabe, las {NV} me obedecerán solo a mí. Y nadie más volverá a decirme que no soy digno."))
	var opciones := [["Pelear", "final_reto"], ["Intentar hacerle entrar en razón", "final_razon"]]
	if Juego.partida.get("camino", "") == "tirano":
		# 0.9.1 · llegaste con el poder robado a su siervo
		r.append(L("final", "Y tú... huelo en ti la sombra de mi siervo. Le robaste su poder en las ruinas, ¿verdad?"))
		r.append(L("final", "Nadie confía en ti. Te dejaron fuera, como a mí. Tú y yo somos iguales, {H}."))
		r.append(L("heroe", "No somos iguales. Yo todavía puedo elegir.", opciones))
		return r
	if confianza_total() <= -3 or int(h.get("hijo_villano", 0)) == 1 or (Juego.prueba and OS.get_environment("PRUEBA_OFERTA") == "1"):
		# 0.9.1 · la oferta del villano llega aquí, en la cima, no en las ruinas
		r.append(L("final", "Mírate, {H}. Tu familia, tus amigos, tu Visionario... ninguno confió nunca en ti. Igual que conmigo."))
		r.append(L("final", "Ponte a mi lado. Cuando las {NV} me obedezcan, nadie volverá a darte la espalda."))
		opciones.append(["Unirte a {T}", "unirse_cima"])
	r.append(L("heroe", "Entonces no lo vas a terminar." if opciones.size() == 2 else "...", opciones))
	return r

## 0.9.1 · Aceptaste: tus compañeros llegan a la cima y tienes que pelear contra ellos
static func sombra_cima() -> Array:
	return [L("narrador", "Te pones al lado de {T}. Las cadenas rojas se apartan para dejarte pasar."),
		L("mentor", "{H}... no. ¡No!"),
		L("narrador", "Por la última escalera suben corriendo {R} y los Visionarios que entraron contigo. Se quedan quietos al verte."),
		L("rival", "Dime que es una broma, {H}."),
		L("final", "Demuéstrame que hablas en serio. Ellos o yo."),
		L("rival", "Si quieres llegar hasta el hechizo... vas a tener que pasar por encima de mí.")]

## Tu pelea contra tu rival en la cima (uno contra uno)
const SOMBRA_CIMA := {"olas": [{"x": 0, "e": ["rival"], "jefe": "rival"}], "fondo": 10, "titulo": "El último eco: contra {R}", "vida": 1.6, "cartel": "¡TRAICIÓN!", "solo": true, "musica": "cima", "musica_jefe": "cima"}

static func sombra_cima_fin(gano: bool) -> Array:
	if gano:
		return [L("narrador", "{R} cae de rodillas. No te mira a ti: mira a {T}, que termina la última palabra del hechizo."),
			L("narrador", "Las {NV} Magic Canes se tiñen de rojo y se inclinan ante {T}. Tú estás a su lado."),
			L("final", "Bien hecho. Desde hoy eres mi mano derecha. Garran y Sorel ya no me hacen falta.")]
	Juego.partida["derrota"] = true
	return [L("narrador", "{R} te tira al suelo y no te deja levantarte."),
		L("rival", "Ya está. Se acabó, {H}."),
		L("narrador", "Mientras tú miras el cielo, los Visionarios rodean a {T} y rompen sus cadenas rojas. El hechizo se apaga."),
		L("narrador", "Nadie te pone cadenas a ti. Ni siquiera te miran. Eso duele más.")]

# ---------------------------------------------------------
# 0.9.1 · El camino del que robó el poder en las ruinas
# ---------------------------------------------------------
static func tirano_vuelta() -> Array:
	return [L("narrador", "Vuelves a la academia con {F}. Por el camino, {F} no te dice ni una palabra."),
		L("amigo", "Te vi aceptar su oferta, {H}. Te vi sonreír. ¿Era de verdad una trampa... o te gustó?"),
		L("heroe", "Te salvé, ¿no? Eso es lo que importa."),
		L("narrador", "En la academia, {M} te espera en la puerta. Ya lo sabe. Todos lo saben."),
		L("mentor", "El poder de ese hombre ahora está dentro de ti. Lo noto desde aquí: frío, como una piedra en el pecho."),
		L("mentor", "El Consejo ha decidido que no harás la Prueba de Ascenso. No hasta que sepamos qué eres ahora."),
		L("narrador", "Esa noche, desde la ventana, ves cómo los demás alumnos entran en el Salón del Consejo para la ceremonia. Tú no.")]

static func tirano_sospecha() -> Array:
	Juego.asegurar_traidor()
	var r := [L("narrador", "Al amanecer, dos Visionarios te sacan de la cama y te llevan al Salón del Consejo."),
		L("defensor", "Alguien entró anoche en la cámara de las quince Magic Canes y se las llevó. Su magia era oscura, retorcida... como la que llevas dentro."),
		L("mentor", "Tú tenías el poder del villano, {H}. Contéstame mirándome a los ojos: ¿fuiste tú?"),
		L("heroe", "¡No! ¡Yo estaba en mi cuarto!"),
		L("narrador", "Nadie dice nada. Nadie te cree."),
		L("defensor", "Las varas dejan un rastro hacia el norte, hacia las nubes. Ocho iremos a buscarlas: cuatro Visionarios y los cuatro alumnos más fuertes."),
		L("mentor", "Tú te quedas aquí. Lo siento, {H}.")]
	return r

static func tirano_solo() -> Array:
	return [L("narrador", "Esa noche, cuando la academia duerme, el poder robado te habla por dentro, como un frío que susurra."),
		L("narrador", "«Quince Magic Canes. Quien las tenga, tendrá el mundo entero. ¿Por qué dejárselas a ellos?»"),
		L("heroe", "Ellos no confían en mí. Pues muy bien. Iré sol{O}."),
		L("narrador", "Coges una escoba del cobertizo y sales por la ventana. Sigues el rastro de luz hacia el norte, sin despedirte de nadie.")]

static func tirano_ladron() -> Array:
	return [L("narrador", "Entras en el castillo por una ventana rota. Los demás ya pelean en los pisos de abajo. Nadie te ha visto."),
		L("garran", "Tú no vienes con ellos. Hueles a la sombra de un siervo de padre."),
		L("garran", "Vienes a robarle a padre lo que él robó. Un ladrón persiguiendo a otro ladrón.")]

## En el castillo te alcanza tu rival: primero tienes que pasar por ahí
static func tirano_duelo_intro() -> Array:
	return [L("narrador", "En la escalera que sube a la cima alguien te corta el paso. Es {R}, con la varita en la mano."),
		L("rival", "Sabía que vendrías. Siempre has querido ser más que todos los demás."),
		L("heroe", "Apártate, {R}. Esto no va contigo."),
		L("rival", "Claro que va conmigo. Primero nos traicionaste a nosotros, {H}. No voy a dejar que subas a quedarte con las {NV}.")]

const TIRANO_DUELO := {"olas": [{"x": 0, "e": ["rival"], "jefe": "rival"}], "fondo": 10, "titulo": "El último eco: {R} te corta el paso", "vida": 1.6, "cartel": "¡DUELO!", "solo": true, "musica": "mano", "musica_jefe": "mano"}

static func tirano_duelo_fin(gano: bool) -> Array:
	if gano:
		return [L("narrador", "{R} cae contra la pared. Intenta levantarse, pero no puede."),
			L("rival", "Si subes ahí arriba... no vuelvas a llamarme amig{OR}."),
			L("narrador", "Subes la última escalera sin mirar atrás.")]
	return [L("narrador", "{R} te tira al suelo. Pero arriba, el castillo entero tiembla: el hechizo está casi terminado."),
		L("rival", "...No puedo pararlo sol{OR}. Y tú tampoco. Ve. Pero no hagas que me arrepienta."),
		L("narrador", "{R} se aparta. Subes la última escalera.")]

## Venciste al villano con el poder robado dentro: ¿qué haces con las quince?
static func tirano_eleccion() -> Array:
	return [L("narrador", "Tu último golpe parte la Magic Cane maldita. {T} cae de rodillas. Las cadenas rojas se apagan una a una."),
		L("narrador", "Las {NV} Magic Canes flotan a tu alrededor, libres. El poder robado que llevas dentro tira de ellas como un imán."),
		L("narrador", "Solo tendrías que alargar la mano. Nadie podría quitártelas. Nadie volvería a dejarte fuera."),
		L("narrador", "Abajo se oyen pasos. Suben {M} y {R}. Te ven ahí, rodeado de luz."),
		L("mentor", "{H}... ¿Qué vas a hacer?", [["Quedarte con las quince Magic Canes", "tirano_quedar"], ["Devolverlas y pedir perdón", "tirano_devolver"]])]

## Las dos peleas contra el villano en la cima: uno contra uno
const FINAL_A := {"olas": [{"x": 0, "e": ["final"], "jefe": "final"}], "fondo": 10, "titulo": "El último eco: la cima", "vida": 1.0, "cartel": "¡EL VILLANO!", "solo": true, "musica": "cima", "musica_jefe": "cima"}
const FINAL_B := {"olas": [{"x": 0, "e": ["final2"], "jefe": "final2"}], "fondo": 10, "titulo": "El último eco: la Línea Prohibida", "vida": 1.0, "cartel": "¡FORMA FINAL!", "solo": true, "musica": "cima", "musica_jefe": "cima"}

## v0.7.11 · Un Visionario Divino visita la academia (segundo año). A veces, sin que lo sepas, es el traidor.
static func visita() -> Array:
	Juego.asegurar_visitante()
	var r := [L("narrador", "Una mañana suenan las trompetas del patio. Un carruaje blanco cruza la puerta de la academia: viene un Visionario Divino."),
		L("narrador", "Es {VX}, {VXPUESTO}. Recorre el patio despacio, mirando a cada alumno. Se para delante de ti."),
		L("visitante", "Tú eres {H}, ¿verdad? Me han hablado de ti.")]
	if Juego.heroe["visitante"].get("es_traidor", false):
		r.append(L("visitante", "Dime una cosa. ¿Crees que las Magic Canes eligen bien a quién darle su poder?"))
		r.append(L("heroe", "...Supongo que sí. Por algo son las Magic Canes."))
		r.append(L("visitante", "«Por algo.» Ya. Eso dicen todos."))
	else:
		r.append(L("visitante", "Cada año visito las tres academias. Busco a los que algún día podrían sentarse en el Consejo."))
	r.append(L("visitante", "Tienes un momento. ¿Qué quieres hacer con él?", [["Pedirle un consejo", "visita_consejo"], ["Mostrarle lo que sabes (duelo)", "visita_duelo"]]))
	return r

## v0.7.11 · Noticias del reino entre capítulos: lo que pasa en el mundo mientras tú creces
static func noticia(etapa: int) -> Array:
	var t := ""
	match etapa:
		5:
			t = "NOTICIAS DEL REINO · Se ven luces rojas por la noche sobre las Ruinas de {REINO}. El Consejo de los Ocho dice que no hay nada que temer."
		6:
			t = "NOTICIAS DEL REINO · Roban varios libros de la sección prohibida de una biblioteca de Aurenmark. Todos tratan de sellos antiguos. Nadie vio al ladrón."
		8:
			t = "NOTICIAS DEL REINO · Los goblins cruzan la Grieta del Norte por primera vez en cien años. El Vigía de Fronteras pide alumnos voluntarios de las tres academias."
		1:
			t = "NOTICIAS DEL REINO · Vuelve el Torneo de las Tres Escuelas. Todos hablan de {R}, de {RESC}. Y de ti."
		9:
			t = "NOTICIAS DEL REINO · ¡Las quince Magic Canes han desaparecido! El Consejo pide calma. Se busca a un encapuchado con los ojos rojos."
		_:
			return []
	return [L("narrador", t)]

## v0.7.11 · El sacrificio: antes de la cima, el villano te obliga a elegir
static func sacrificio() -> Array:
	return [L("narrador", "Subes al salón del medio del castillo. {R} y los Visionarios que entraron contigo ya están ahí, peleando contra las sombras que salen de las paredes."),
		L("traidor", "{H}. Te estoy esperando arriba. Pero el hechizo está casi terminado."),
		L("narrador", "El techo cruje. Las columnas empiezan a romperse, y las sombras rodean a {R} y a los Visionarios. Si se cae el techo, quedarán atrapados."),
		L("traidor", "Puedes salvarlos... o puedes subir antes de que termine. No te da tiempo para las dos cosas."),
		L("heroe", "...", [["Proteger a tus compañeros", "sacrificio_amigos"], ["Ir directo contra el hechizo", "sacrificio_directo"]])]

static func sacrificio_fin() -> Array:
	if Juego.partida.get("sacrificio", "") == "directo":
		return [L("narrador", "Llegas arriba con todas tus fuerzas. Pero no puedes dejar de pensar en el ruido de las piedras."),
			L("heroe", "Aguanta, {R}. Esto lo termino por los dos.")]
	return [L("narrador", "Mientras peleabas, el hechizo avanzó. Subes la última escalera agotad{O}, con menos vida que nunca."),
		L("rival", "¡Sube, {H}! Ahora te toca a ti. ¡Y no te atrevas a perder!")]

## v0.7.10 · Si caes en el castillo nadie viene a salvarte: te levantas y vuelves a empezar ese combate,
## o te rindes (y entonces el hechizo se completa)
static func caida_castillo(quien: String, intento: int) -> Array:
	var r := []
	match quien:
		"garran":
			r.append(L("narrador", "El guantelete de cristal te lanza contra la pared. Garran se aparta y espera a que te levantes."))
			r.append(L("mano1", "Padre dijo que no eras para tanto. Levántate. Empezamos otra vez."))
		"sorel":
			r.append(L("narrador", "Los hilos te tiran al suelo. Sorel los suelta y vuelve a su sitio, en silencio, como si nada hubiera pasado."))
			r.append(L("sorel", "Vi cada uno de tus movimientos. ¿Quieres que te los enseñe otra vez?"))
		_:
			r.append(L("narrador", "Caes sobre la piedra de la cima. {T} no te remata: prefiere verte intentarlo otra vez."))
			r.append(L("final", "Levántate, {H}. Quiero que veas que no fue suerte."))
	var ops := [["Levantarse y volver a pelear", "reintentar"], ["Rendirse", "rendirse"]]
	# el jugador automático no se queda reintentando para siempre
	# (antes del tercer intento siempre se levanta, para probar de verdad si se puede ganar)
	if Juego.prueba:
		ops = [["Rendirse", "rendirse"]] if intento >= 4 else [["Levantarse y volver a pelear", "reintentar"]]
	r.append(L("heroe", "Todavía puedo... ¿o no?", ops))
	return r

## Después de la primera pelea: el villano no se rinde
static func final_revive() -> Array:
	var h: Dictionary = Juego.heroe
	var r := []
	if Juego.partida.get("cane_libre", false):
		var o: String = "o" if h.get("genero", "M") == "M" else "a"
		r.append(L("final", "¡No... imposible! ¿Cómo un%s estúpid%s niñ%s podría tener el privilegio de semejante poder?" % ["" if o == "o" else "a", o, o]))
		r.append(L("heroe", "No lo tomé. Me eligió."))
		r.append(L("narrador", "{VARA} brilla en tu mano. Por primera vez sientes a {DEIDAD} despierto del todo, a tu lado."))
	else:
		r.append(L("final", "Todavía tengo {NV} varas a mi alrededor y una que hice yo. Y tú solo tienes tu rabia."))
		r.append(L("heroe", "Con eso me basta."))
	return r

## Ganaste la última pelea: el hechizo se rompe y él cuenta por qué lo hizo
static func final_ganado() -> Array:
	var r := [L("narrador", "Tu último golpe da en la Magic Cane maldita. Se parte en dos con un grito que no parece de este mundo."),
		L("narrador", "Las cadenas rojas se apagan una a una. Las quince Magic Canes dejan de temblar... y vuelven a brillar con su propio color."),
		L("narrador", "{T} cae de rodillas. La línea prohibida de su cara se borra como tinta bajo la lluvia."),
		L("final", "Treinta años... Las estudié treinta años. Sabía cada palabra de cada sello. Y aun así ninguna me quiso."),
		L("heroe", "Porque no se trata de saber. Se trata de para qué las quieres."),
		L("final", "...Yo solo quería que alguien me dijera que era digno.")]
	match int(Juego.heroe.get("hijo_villano", 0)):
		1: r.append(L("final", "Y lo eras tú, {H}. Lo fuiste siempre. Perdóname."))
		2: r.append(L("final", "Te dejé en una puerta... y mira en quién te convertiste. Sin mí."))
	if Juego.partida.get("sacrificio", "") == "directo":
		r.append(L("narrador", "Llegan los Visionarios que entraron contigo, cubiertos de polvo. Traen a {R} en brazos: está viv{OR}, pero no podrá volver a pelear en mucho tiempo."))
		r.append(L("rival", "...Te dije que las aguantaba. ¿Ganaste? Bien. Entonces valió la pena."))
		r.append(L("narrador", "Los Visionarios le ponen cadenas de luz a {T}, y esta vez no se resiste."))
	else:
		r.append(L("narrador", "Llegan los Visionarios que entraron contigo, y {R} con ellos. Le ponen cadenas de luz a {T}, y esta vez no se resiste."))
	r.append(L("defensor", "Se acabó. Las quince vuelven a casa, y tú vas a responder ante el Consejo."))
	r.append(L("narrador", "Al amanecer, el castillo baja despacio del cielo, como una hoja. Y en la academia, alguien ya está preparando la arena para tu segunda prueba."))
	return r

## Perdiste la última pelea: el hechizo se completa
static func final_perdido() -> Array:
	if not Juego.partida.get("cima_vista", false):
		# te rendiste antes de llegar a la cima: nunca le viste la cara
		return [L("narrador", "Bajas la varita. Ya no te quedan fuerzas para seguir subiendo."),
			L("narrador", "Arriba, en lo más alto del castillo, el encapuchado pronuncia la última palabra del hechizo. El cielo entero se vuelve rojo."),
			L("traidor", "Os lo dije. Nadie podía detenerme."),
			L("narrador", "Esa noche, las tres academias se apagan. Los muros del tratado se agrietan. Y los cinco reinos aprenden a temer a alguien a quien nunca le vieron la cara.")]
	var r := [L("narrador", "Te rindes, y esta vez no te levantas. {T} pronuncia la última palabra del hechizo."),
		L("narrador", "Las {NV} Magic Canes se vuelven rojas y giran a su alrededor. Una a una, se inclinan hacia {T}... y le obedecen.")]
	if Juego.partida.get("camino", "") == "sombra":
		r.append(L("final", "Bien hecho, mi mano derecha. Ahora mira, desde aquí arriba, cómo cae todo lo que te dio la espalda."))
	else:
		r.append(L("final", "¿Lo ves, {H}? Al final, fui digno."))
	r.append(L("narrador", "Esa noche, las tres academias se apagan. Los muros del tratado se agrietan. Y los cinco reinos aprenden un nombre nuevo que temer."))
	return r

## Antes de la segunda prueba: los campeones de la escuela de tu rival
static func antes_prueba2() -> Array:
	return [L("narrador", "Los dos campeones de {RESC} esperan en la arena. Todos los conocen: son los mejores de su escuela. Pelearás contra ellos de uno en uno, sin ayuda."),
		L("rival", "Esos dos son lo mejor de {RESC}. A ver qué haces, {H}.")]

## La pelea de práctica de la semana: uno contra uno con tu rival
const SEMANA_PELEA := {"olas": [{"x": 0, "e": ["rival"], "jefe": "rival"}], "fondo": 4, "titulo": "Siete días: práctica con {R}", "vida": 0.8, "cartel": "¡PRÁCTICA!", "solo": true, "musica": "patio", "musica_jefe": "patio"}

## Lo que pasa al elegir una opción
## Opciones que son una pelea: al elegirlas empieza una pelea corta.
## Si ganas pasa lo bueno; si pierdes, lo malo.
const PELEA_CLASE := {"titulo": "Clase de combate", "e": ["alumno"], "vida": 1.5, "fondo": 4}
const PELEA_RIVAL := {"titulo": "{R} en el pasillo", "e": ["rival"], "jefe": "rival", "vida": 0.3, "fondo": 4}
const PELEA_CALLE := {"titulo": "Pelea callejera", "e": ["carterista", "contrabandista", "carterista"], "vida": 1.0, "fondo": 5}
const PELEA_MONSTRUO := {"titulo": "Una criatura en la práctica", "e": ["goblin", "lobo", "goblin"], "vida": 1.0, "fondo": 0}
const PELEA_GRIETA := {"titulo": "La anomalía de la frontera", "e": ["diablillo", "goblin", "diablillo"], "vida": 1.0, "fondo": 8}
const PELEA_RESCATE := {"titulo": "Rescate en la montaña", "e": ["lobo", "lobo", "goblin"], "vida": 1.0, "fondo": 8}
const PELEA_VARA := {"titulo": "La sombra de la vara maldita", "e": ["tinta", "diablillo", "tinta"], "vida": 1.3, "fondo": 8}
const PELEA_VISITA := {"e": ["visionario"], "jefe": "visionario", "fondo": 4, "titulo": "Duelo con un Visionario", "vida": 0.8}
const PELEA_SACRIFICIO := {"e": ["lobo", "lobo", "diablillo", "orco"], "fondo": 10, "titulo": "Salvar a tus compañeros", "vida": 1.0}
const PELEAS := {
	"visita_duelo": PELEA_VISITA,
	"sacrificio_amigos": PELEA_SACRIFICIO,
	"Entrar a la pelea": PELEA_CALLE,
	"Enfrentarla con tu magia": PELEA_MONSTRUO,
	"Competir con ellos": PELEA_CLASE,
	"Atacar con velocidad": PELEA_CLASE,
	"Retarle a un duelo amistoso": PELEA_RIVAL,
	"Atacar con todo": PELEA_CLASE,
	"Defender y esperar": PELEA_CLASE,
	"Hablarle mientras peleas": PELEA_CLASE,
	"pelear_rival": PELEA_RIVAL,
	"Ir por tu cuenta": PELEA_GRIETA,
	"Usar tu magia al máximo": PELEA_GRIETA,
	"Buscarl{OF} por tu cuenta": PELEA_RESCATE,
	"maldita_romper": PELEA_VARA,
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
		var quien: Array = REL_ESCENA.get(partes[1], REL_ESCENA.get(partes[1] + "|" + partes[2], []))
		var aviso := rel(quien[0], quien[1] if bien else -quien[1]) if not quien.is_empty() else ""
		if gano >= 0:
			return f(("¡Ganaste la pelea! " + o[2]) if bien else ("Perdiste la pelea. " + o[3])) + aviso
		return f(("Salió bien. " + o[2]) if bien else ("Salió mal. " + o[3])) + aviso
	match efecto:
		"quedarse":
			Juego.logro("maldito")
			return f("Aprietas los puños. Esta es tu vida y vas a vivirla.") + rel("familia", -1)
		"reiniciar":
			p["reiniciar"] = true
			return "Cierras los ojos. El destino vuelve a tirar los dados..."
		"km_str":
			p["desconocido"] = true
			Juego.logro("desconocido")
			return f("Dices que sí. El viajero sonríe bajo la capucha: \"Partimos al amanecer.\" Pero antes de que salga el sol, algo pasa {EN_LUGAR}...") + rel("familia", -2)
		"km_fam":
			p["familia"] = true
			Juego.logro("familia")
			return "Cierras la puerta. Te quedas, y esa decisión te hará crecer cerca de los tuyos." + rel("familia", 2)
		"ignorar": return f("{R} se ríe: \"Huyes. Lo sabía.\"")
		"maldita_si":
			var i: int = p.get("maldita_ofrecida", 0)
			p["maldita"] = i
			Juego.logro("maldita")
			var v: Array = Mundo.VARAS_MALDITAS[i]
			return f("Rompes una cadena y la %s salta a tu mano, fría como el hielo. Sientes su poder... y también su precio. (Tus golpes y tu magia pegan mucho más fuerte, pero tienes menos vida.)" % v[0]) + rel("mentor", -2)
		"mano_reto":
			return f("Garran sonríe por primera vez. «Eso es lo que padre dijo que dirías.»") + rel("rival", 1)
		"final_reto":
			return f("{T} sonríe. «Así me gusta. Que nadie diga que no te di una oportunidad.»") + rel("rival", 1)
		"final_razon":
			Juego.partida["final_razon"] = true
			return f("Por un momento, la mano de {T} se detiene. «...Demasiado tarde para eso.»") + rel("mentor", 1)
		"visita_consejo":
			if Juego.heroe["visitante"].get("es_traidor", false):
				Juego.partida["visita_pista"] = true
				return f("{VX} se queda callad{OVX} un momento. «Un consejo: nunca dejes que nadie decida si eres digno. Ni el Consejo... ni una vara.» Te da la espalda y se va. Hay algo en su voz que no te gusta.")
			return f("{VX} se agacha a tu altura. «La magia no se fuerza. Respira antes de cada golpe, y nunca pelees solo si puedes evitarlo.» Te sirve más de lo que esperabas.") + rel("mentor", 1)
		"visita_duelo":
			if gano == 1 or (gano < 0 and randf() < 0.5):
				Juego.logro("aliado")
				Juego.partida["visita_gano"] = true
				return f("{VX} baja la varita y sonríe. «Hacía años que un alumno no me tocaba. Me acordaré de tu nombre, {H}.» Todo el patio te mira.") + rel("mentor", 1)
			return f("{VX} te ayuda a levantarte. «Bien. Eres valiente. Ahora te falta paciencia.» No ganaste, pero aprendiste algo.")
		"sacrificio_amigos":
			Juego.partida["sacrificio"] = "amigos"
			if gano == 1 or (gano < 0 and randf() < 0.6):
				Juego.logro("juntos")
				return f("La última sombra se deshace. {R} y los Visionarios salen de entre las piedras, llenos de polvo pero vivos. Te has cansado mucho... pero nadie se ha quedado atrás.") + rel("rival", 2)
			Juego.partida["sacrificio_herido"] = true
			return f("Las sombras te tiran al suelo, pero les das el tiempo justo: {R} y los Visionarios logran salir. Subes la escalera cojeando.") + rel("rival", 1)
		"sacrificio_directo":
			Juego.partida["sacrificio"] = "directo"
			return f("Das la espalda al salón y corres escaleras arriba. Detrás de ti, {R} grita: «¡Vete! ¡Yo las aguanto!». Luego, un estruendo de piedras. Y después, silencio.") + rel("rival", -1)
		"reintentar":
			return f("Te limpias la sangre del labio, respiras hondo y te pones en guardia otra vez.")
		"rendirse":
			Juego.partida["rendirse"] = true
			return f("Bajas la varita. Ya no te quedan fuerzas.")
		"sorel_reto":
			return f("Sorel ladea la cabeza. «Eso mismo pensó Garran.»") + rel("rival", 1)
		"sorel_duda":
			Juego.partida["sorel_duda"] = true
			return f("Sorel se queda quieta. Por un momento los hilos dejan de brillar. «...Eso no importa.»")
		"mano_paz":
			Juego.partida["mano_paz"] = true
			return f("Garran duda un segundo. Solo un segundo. «Yo tampoco quería. Pero padre no me dio a elegir.»")
		"maldita_no":
			Juego.logro("sellada")
			return f("Sigues de largo. La voz se apaga a tu espalda. Hay poderes que es mejor dejar dormidos.") + rel("mentor", 1)
		"maldita_romper":
			if gano == 0 or (gano < 0 and randf() < 0.4):
				return f("La sombra de la vara te tira al suelo y vuelve a su santuario. Las cadenas se cierran solas. Al menos no se la llevó nadie.")
			Juego.logro("sellada")
			return f("Rompes la vara contra el muro y su sombra se deshace en humo. {M} llega corriendo y no dice nada, pero sonríe.") + rel("mentor", 2)
		"pelear_rival":
			if gano == 0 or (gano < 0 and randf() < 0.5):
				p["reto"] = true
				return f("{R} te deja en el suelo delante de todo el pasillo. \"Lo sabía. No eres nada.\" (En el torneo, {R} será más fuerte.)") + rel("rival", -1)
			Juego.logro("pasillo")
			return f("{R} cae de espaldas delante de todo el pasillo. Se levanta rojo de rabia: \"Esto no termina aquí. En el torneo te aplastaré.\"") + rel("rival", -1)
		"retar":
			p["reto"] = true
			return f("{R} sonríe con desprecio: \"Te estaré esperando.\" (En el torneo, {R} será más fuerte.)") + rel("rival", -1)
		"orgullo":
			p["orgullo"] = true
			return f("{M} levanta una ceja. \"Eso espero.\"") + rel("mentor", 1)
		"callar": return f("{M} se da la vuelta sin decir nada más.") + rel("mentor", -1)
		"promesa":
			p["promesa"] = true
			return f("{F} sonríe aliviad{OF}. \"Gracias. Yo tampoco te dejaré atrás.\"") + rel("amigo", 2)
		"nopromesa": return f("{F} asiente despacio. \"Lo entiendo.\"") + rel("amigo", -2)
		"volver_amigo": return f("Vuelves entre las raíces y sacas a {F} en brazos.") + rel("amigo", 2)
		"seguir_gloria": return f("Sigues adelante sin mirar atrás. {F} sale sol{OF}, cojeando, mucho después.") + rel("amigo", -2) + rel("mentor", 1)
		"trampa_si":
			p["trampa"] = true
			return f("Guardas el frasco. Mañana pegarás más fuerte... pero estas cosas siempre se saben.") + rel("mentor", -2) + rel("amigo2", -1)
		"trampa_no": return f("Le cuentas todo a {M}. El encapuchado desaparece antes del amanecer.") + rel("mentor", 1)
		"mano_rival": return f("{R} duda... y acepta tu mano. \"No te debo nada.\" Pero no te suelta enseguida.") + rel("rival", 2)
		"felicitar_rival": return f("{R} te mira, sorprendid{OR}. \"...Peleaste bien. No se lo digas a nadie.\"") + rel("rival", 2)
		"irse_rival": return f("Te alejas. {R} sonríe con burla a tu espalda.") + rel("rival", -1)
		"espalda_rival": return f("Te alejas. Oyes a {R} escupir al suelo detrás de ti.") + rel("rival", -1)
		"elegir_aliado":
			if confianza("amigo2") >= 0:
				p["aliado"] = "amigo2"
				return f("{F2} da un paso al frente: \"No irás sol{O}. ¡{F2ESC} también pelea!\" ({F2} te acompañará.)")
			if confianza("rival") >= 1:
				p["aliado"] = "rival"
				Juego.logro("rival_aliado")
				return f("{F2} se da la vuelta: nunca confió en ti. Pero {R} se pone a tu lado: \"No lo hago por ti. Bueno... sí. Me diste la mano.\" ({R} te acompañará.)")
			p["aliado"] = ""
			return f("Miras a {F2}. Te mira un momento... y se da la vuelta. Nadie viene contigo. (Irás sol{O} a las ruinas.)")
		"rechazar_sombra": return f("\"Sal de mi cabeza.\" La voz se ríe y se apaga. Entras en las ruinas.")
		# 0.8.5 · lo que contestas al guardia de la frontera (siempre pasáis)
		"paso_familia":
			p["paso"] = "familia"
			return f("El guardia te mira de arriba abajo... y asiente. \"Que tengas buena visita.\" Abre la barrera sin más preguntas.")
		"paso_comercio":
			p["paso"] = "comercio"
			return f("\"¿Tinta y pergamino? Mi hija aprende a escribir.\" El guardia te compra un frasco de tinta, sonriendo, y os deja pasar.")
		"paso_callar":
			p["paso"] = "callar"
			return f("El guardia frunce el ceño y da un paso hacia ti. Entonces {M} se adelanta: \"Perdone a mi aprendiz, es muy tímido con los uniformes.\" El guardia se ríe y os deja pasar.")
		"unirse_sombra":
			p["camino"] = "sombra"
			Juego.logro("traidor")
			return f("\"Sí.\" Las cadenas de sombra te rodean sin tocarte. {V} te espera dentro. Pero alguien ha venido a detenerte...")
		"unirse_cima":
			p["camino"] = "sombra"
			Juego.logro("traidor")
			return f("\"Sí.\" {T} sonríe por primera vez. Las cadenas rojas que atan a {M} se aprietan un poco más.")
		"tirano_quedar":
			p["camino"] = "tirano"
			Juego.logro("tirano")
			return f("Alargas la mano. Las {NV} Magic Canes se tiñen de rojo y se inclinan ante ti. {M} cierra los ojos.")
		"descanso_verdad":
			return f("Les cuentas todo. Tu madre no dice nada, solo te aprieta la mano.")
		"descanso_quitar":
			return f("Te ríes y dices que no fue para tanto. Nadie te cree, pero todos se ríen contigo.")
		"descanso_miedo":
			return f("{F} se ríe bajito. «Menos mal. Creía que era el único.»")
		"descanso_amigo":
			return f("{F} se pone rojo y mira hacia otro lado. «No digas esas cosas...»")
		"tirano_devolver":
			p["camino"] = "redencion"
			Juego.logro("redencion")
			return f("Bajas la mano. El poder robado sale de tu pecho como humo frío y se deshace en el viento. Las quince Magic Canes vuelven a brillar con su propio color.")
		"tirano":
			p["camino"] = "tirano"
			return f("\"Acepto.\" Sonríes. {V} cree que has caído en su trampa. No sabe que la trampa es tuya.")
		"hablar":
			Juego.logro("pacifico")
			return f("{V} duda un segundo. \"Palabras... Hace mucho yo también creía en ellas.\"")
		"gritar": return f("{V} se ríe. \"Qué valiente... y qué inútil.\"")
	return ""
