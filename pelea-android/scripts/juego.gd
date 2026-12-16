extends Node
## Estado de la partida, guardado y logros.

signal logro_desbloqueado(id)

const RUTA := "user://guardado.json"

## Logros del juego de Android: muchos, sencillos y divertidos.
## [id, nombre, cómo conseguirlo, secreto]
const LOGROS := [
	["primer_golpe", "¡Primer golpe!", "Da tu primer golpe.", false],
	["combo", "Uno, dos, ¡tres!", "Haz un combo completo de tres golpes.", false],
	["patada", "Patada voladora", "Derriba a un enemigo con una patada en el aire.", false],
	["chispa", "Chispa", "Lanza tu primer hechizo.", false],
	["voltereta", "¡Rueda!", "Haz tu primera voltereta.", false],
	["rompe", "¡Crac!", "Rompe una caja, un barril o un farol.", false],
	["rompe10", "Destructor de cajas", "Rompe 10 objetos en una historia.", false],
	["comida", "Buen provecho", "Recoge un pan de miel.", false],
	["cristal", "Brillo azul", "Recoge un cristal de maná.", false],
	# Apagados mientras las mejoras de magia estén desactivadas:
	# ["mejora", "Más poder", "Elige tu primera mejora de magia.", false],
	# ["mejoras5", "Varita legendaria", "Elige 5 mejoras de magia en una historia.", false],
	["esquiva", "Ni me tocaste", "Esquiva un ataque rodando.", false],
	["giro", "Tornado", "Acierta una patada giratoria.", false],
	["cielo", "Directo al cielo", "Lanza a un enemigo por los aires con una patada alta.", false],
	["mixto", "Puños y patadas", "Mezcla puños y patadas en un mismo combo.", false],
	["embestida", "Embestida", "Golpea justo después de rodar.", false],
	["pisoton", "Pisotón", "Cae desde el aire con GOLPE + abajo.", false],
	["ko10", "Calentando motores", "Derrota a 10 enemigos.", false],
	["ko100", "Leyenda del patio", "Derrota a 100 enemigos en total.", false],
	["ko500", "Imparable", "Derrota a 500 enemigos en total.", false],
	["racha", "Racha de diez", "Encadena 10 golpes sin que te toquen.", false],
	["racha25", "Huracán de puños", "Encadena 25 golpes sin que te toquen.", false],
	["solo_punos", "Solo puños", "Termina una etapa sin usar magia.", false],
	["intocable", "Intocable", "Termina una etapa sin recibir daño.", false],
	["pelo", "Por un pelo", "Termina una etapa con menos del 10% de vida.", false],
	["rapido", "Rápido como el rayo", "Termina el Bosque de las Linternas en menos de 2 minutos.", false],
	["golem", "Rompepiedras", "Derrota al Gólem de Musgo.", false],
	["rival", "Ajuste de cuentas", "Vence a tu rival en el torneo.", false],
	["villano", "Cae el telón", "Derrota al villano.", false],
	["escuela", "Golpe de escuela", "Usa el golpe especial de tu escuela.", false],
	["segunda", "Segunda Piel", "Transfórmate con tu Segunda Piel.", false],
	["coronacion", "Invocación", "Invoca a la deidad de tu Magic Cane.", false],
	["despertar", "La tercera chispa", "Despierta tu tercera línea en plena batalla.", false],
	["entreno_piel", "Piel nueva", "Aprende tu Segunda Piel en el entrenamiento.", false],
	["entreno_invocar", "La voz de la vara", "Supera el entrenamiento del INVOCAR.", false],
	["vara_rendido", "Otro día será", "Ríndete en el entrenamiento del INVOCAR.", true],
	["vara", "La vara te eligió", "Consigue una Magic Cane.", false],
	["historia", "Primera leyenda", "Termina una historia.", false],
	["historias5", "Coleccionista de destinos", "Termina 5 historias.", false],
	["azul", "Ala de Easton", "Termina una historia en Easton.", false],
	["rojo", "Colmillo de Walkis", "Termina una historia en Walkis.", false],
	["amarillo", "Aleta de Saint Ars", "Termina una historia en Saint Ars.", false],
	["noble", "Sangre azul", "Juega una historia siendo noble.", false],
	["abajo", "Desde abajo", "Termina una historia siendo pueblerino.", false],
	["una_linea", "Una línea basta", "Termina una historia con una sola línea.", false],
	["mitica", "Magia de leyenda", "Nace con una magia mítica.", false],
	["promesa", "Palabra de amigo", "Cumple la promesa que le hiciste a tu amigo.", false],
	["sin_caer", "De pie hasta el final", "Termina una historia sin caer ni una vez.", false],
	["capitulo1", "Hijo del pueblo", "Termina el capítulo de la infancia.", false],
	["capitan", "Fuera de mi pueblo", "Derrota al Capitán de los Saqueadores.", false],
	["prefecto", "Novato con dientes", "Derrota al prefecto de último año en el patio.", false],
	["muneco10", "Astillas", "Rompe 10 muñecos de práctica.", false],
	["hogar", "Infancia feliz", "Haz que todas tus escenas de infancia salgan bien.", false],
	["desconocido", "Rumbo a lo desconocido", "Vete con el viajero encapuchado.", false],
	["familia", "Mi lugar está aquí", "Quédate con tu familia a los 12 años.", false],
	["marcas", "Piel de leyenda", "Nace con 3 marcas en la piel.", false],
	["maldito", "Contra todo", "Nace con una maldición y sigue adelante.", true],
	["pasillo", "Pelea de pasillo", "Gánale a tu rival en el pasillo de la academia.", false],
	["pendenciero", "Nunca digo que no", "Gana 3 peleas que hayas elegido en los diálogos.", false],
	["rastro", "Siete días", "Termina la semana de entrenamiento antes de ir a buscar las varas.", false],
	["prueba1", "Primera prueba", "Vence al Examinador de los Visionarios.", false],
	["ascenso", "Digno del puesto", "Supera las dos pruebas de la Prueba de Ascenso.", false],
	["rival_aliado", "Enemigo íntimo", "Consigue que tu rival te acompañe a las ruinas.", false],
	["querido", "Querido por todos", "Termina una historia con mucha confianza de todos.", false],
	["traidor", "La mano derecha", "Únete al villano en la cima.", true],
	["tirano", "Más allá de la corona", "Quédate con las quince Magic Canes.", true],
	["redencion", "Las manos vacías", "Roba un poder... y devuélvelo todo al final.", true],
	["mercader", "Mercado cerrado", "Vence al Mercader de Varas en el mercado de noche.", false],
	["tinta", "Silencio en la biblioteca", "Vence al Guardián de Tinta.", false],
	["libros10", "Polilla", "Derrota a 10 libros voladores.", false],
	["segundo", "Segundo año", "Termina el segundo año de la academia.", false],
	["estilo", "Con estilo", "Crea un personaje con un accesorio.", false],
	["volvere", "Volveré", "Acepta la derrota contra el villano.", true],
	["nunca_rendirse", "Perder con la frente en alto", "Pierde el torneo y sigue adelante.", false],
	["caudillo", "La grieta, sellada", "Vence al Caudillo de la Grieta en la frontera.", false],
	["mano1", "El brazo roto", "Vence a la primera mano del villano en sus dos formas.", false],
	["mano2", "El velo rasgado", "Vence a la segunda mano del villano en sus dos formas.", false],
	["final", "Más allá de la Corona", "Vence al villano verdadero en la cima del castillo.", false],
	["aliado", "Aliado de Visionarios", "Gana el duelo contra el Visionario que visita tu academia.", false],
	["juntos", "Nadie se queda atrás", "Salva a tus compañeros en el castillo antes de subir a la cima.", false],
	["libre", "La vara elige", "Tu Magic Cane rompe el hechizo del villano y vuelve a tu mano.", false],
	["volar", "Sobre las nubes", "Llega en escoba al castillo del cielo.", false],
	["viento", "Cazaestrellas", "Recoge 30 estrellas o más en un vuelo en escoba.", false],
	["intacto", "Ni una pluma", "Termina un vuelo en escoba sin que nada te golpee.", false],
	["tercero", "Tercer año", "Termina el capítulo de la frontera.", false],
	["maldita", "El precio de una vara", "Toma una vara maldita.", true],
	["sellada", "Mejor dormida", "Deja sellada la vara maldita que te llama.", false],
	["suceso", "Así es la vida", "Vive 3 sucesos de la vida en una misma historia.", false],
	["capitulos", "Viajero del tiempo", "Empieza una historia desde un capítulo desbloqueado.", false],
	["caballo", "¿Hola, caballo?", "Secreto.", true],
	["conocido", "Viejos conocidos", "Secreto.", true],
	["terco", "Más terco que una mula", "Secreto.", true],
	["pacifico", "Palabras, no puños", "Secreto.", true],
]

var galeria := false   # viendo escenas sueltas: no se guarda ni se ganan logros
var datos := {"logros": {}, "kos": 0, "historias": 0, "ultimo": {}}
var heroe := {}
var etapa := 0          # 0 bosque, 1 torneo, 2 ruinas, 3 pueblo, 4 patio

## Orden de la historia: cada capítulo termina con una etapa de pelea
## [etapa, título del capítulo, edad]
const CAPITULOS := [
	[3, "La infancia", "De los 5 a los 12 años"],
	[4, "La academia", "13 años"],
	[0, "El Bosque de las Linternas", "13 años"],
	[5, "Segundo año: el mercado de noche", "14 años"],
	[6, "Segundo año: la biblioteca prohibida", "14 años"],
	[8, "Tercer año: la frontera", "15 años"],
	[1, "El Torneo de las Tres Escuelas", "16 años"],
	[2, "Las Ruinas de {REINO}", "16 años"],
	[7, "La Prueba de Ascenso", "16 años"],
	[9, "Siete días", "16 años"],
	[10, "El último eco", "16 años"],
]
## La Prueba de Ascenso no es una etapa: son dos peleas cortas al final
const ETAPA_PRUEBAS := 7
## Música de cada etapa (nombre del archivo en la carpeta musica/)
const MUSICA_ETAPA := ["bosque", "torneo", "ruinas", "pueblo", "patio", "mercado", "biblioteca", "prueba", "frontera", "patio", "castillo", "frontera", "prueba", "patio"]
## La frontera: el capítulo del tercer año
const ETAPA_FRONTERA := 8
## Siete días: la semana de entrenamiento tras el robo de las Magic Canes
const ETAPA_SEMANA := 9
## El último eco: el castillo del cielo, donde esperan las manos del villano
const ETAPA_CASTILLO := 10

## Número de capítulo (1, 2...) de una etapa
func capitulo_de(e: int) -> int:
	for k in CAPITULOS.size():
		if CAPITULOS[k][0] == e:
			return k + 1
	return 0
var partida := {}       # contadores de esta historia
var prueba := false     # modo de prueba automática (sin pantalla)
var forzar_web := false # para las capturas: enseña los botones que solo salen en la web
var rng := RandomNumberGenerator.new()

## ¿Ya aprendió la Segunda Piel? (partidas viejas sin la marca: sí)
func piel_lista() -> bool:
	return heroe["lineas"] >= 2 and heroe.get("piel_ok", true)

## ¿Ya domina el INVOCAR de su Magic Cane?
func invocar_listo() -> bool:
	return heroe["lineas"] == 3 and heroe.get("invocar_ok", true)

func _ready() -> void:
	rng.randomize()
	# en el navegador, 60 cuadros por segundo como máximo para no cargar de más la computadora
	if OS.has_feature("web"):
		Engine.max_fps = 60
	_crear_controles()
	cargar()
	prueba = "--prueba" in OS.get_cmdline_user_args()

## Las herramientas de prueba ("Probar una etapa" y "Ver escenas") salen en la web
## y en la app de pruebas (la tuya), pero no en la de tus amigos
func herramientas_prueba() -> bool:
	return OS.has_feature("web") or OS.has_feature("pruebas") or forzar_web

func _crear_controles() -> void:
	var teclas := {
		"izq": [KEY_LEFT, KEY_A], "der": [KEY_RIGHT, KEY_D], "arr": [KEY_UP, KEY_W], "aba": [KEY_DOWN, KEY_S],
		"golpe": [KEY_J, KEY_Z], "salto": [KEY_K, KEY_SPACE], "magia": [KEY_L, KEY_X], "especial": [KEY_I, KEY_C],
		"pausa": [KEY_ESCAPE, KEY_P], "esquive": [KEY_U, KEY_SHIFT],
	}
	for accion in teclas:
		if not InputMap.has_action(accion):
			InputMap.add_action(accion, 0.2)
		for k in teclas[accion]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(accion, ev)

# ---------------- guardado ----------------
func cargar() -> void:
	if not FileAccess.file_exists(RUTA):
		return
	var f := FileAccess.open(RUTA, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		for k in d:
			datos[k] = d[k]

## El capítulo más alto que ya jugaste (para "Elegir capítulo")
func capitulos_abiertos() -> int:
	if not datos.has("capitulos"):
		# partidas de antes de la v0.6.5: se deduce de los logros
		var n := 1
		for par in [["capitulo1", 2], ["prefecto", 3], ["golem", 4], ["mercader", 5], ["segundo", 6], ["rival", 8], ["nunca_rendirse", 8], ["villano", 9], ["volvere", 9]]:
			if datos.get("logros", {}).has(par[0]):
				n = max(n, par[1])
		datos["capitulos"] = n
	return int(datos["capitulos"])

func abrir_capitulo(n: int) -> void:
	if prueba or galeria:
		return
	if n > capitulos_abiertos():
		datos["capitulos"] = n
		guardar()

func guardar() -> void:
	if prueba:
		return
	var f := FileAccess.open(RUTA, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(datos))

# ---------------- partida guardada ----------------
## La historia se guarda sola en puntos seguros (al empezar cada pelea y al ganarla),
## para que puedas salir del juego y continuar después.
const RUTA_PARTIDA := "user://partida.dat"

func guardar_partida(punto: String, aspecto: Dictionary = {}) -> void:
	if prueba or galeria:
		return
	var f := FileAccess.open(RUTA_PARTIDA, FileAccess.WRITE)
	if f:
		f.store_var({"punto": punto, "heroe": heroe, "partida": partida, "aspecto": aspecto, "version": 1})

func hay_partida() -> bool:
	return not prueba and FileAccess.file_exists(RUTA_PARTIDA)

## Devuelve lo guardado ({} si no hay nada o el archivo está roto)
func leer_partida() -> Dictionary:
	if not hay_partida():
		return {}
	var f := FileAccess.open(RUTA_PARTIDA, FileAccess.READ)
	if f == null:
		return {}
	var d = f.get_var()
	return d if d is Dictionary and d.has("punto") else {}

func cargar_partida() -> String:
	var d := leer_partida()
	if d.is_empty():
		return ""
	heroe = d["heroe"]
	partida = d["partida"]
	if heroe.has("mentor"):
		heroe["mentor"]["adulto"] = true
	return d["punto"]

func borrar_partida() -> void:
	if FileAccess.file_exists(RUTA_PARTIDA):
		DirAccess.remove_absolute(RUTA_PARTIDA)

# ---------------- dificultad ----------------
const DIFICULTADES := ["Fácil", "Normal", "Difícil"]

func dificultad() -> int:
	return 1 if prueba else int(datos.get("dificultad", 1))

func borrar_logros() -> void:
	datos = {"logros": {}, "kos": 0, "historias": 0, "ultimo": datos.get("ultimo", {})}
	guardar()

func tiene(id: String) -> bool:
	return datos["logros"].has(id)

## Cuántas veces elegiste una mejora de magia en esta historia
func mejora(id: String) -> int:
	return int(partida.get("mejoras", {}).get(id, 0))

## Cuántos logros de la lista tienes (ignora logros guardados que ya no existen)
func logros_conseguidos() -> int:
	var n := 0
	for l in LOGROS:
		if tiene(l[0]):
			n += 1
	return n

func logro(id: String) -> void:
	if galeria:
		return  # viendo escenas sueltas no se ganan logros
	if info_logro(id)[2] == "":
		return  # logro que no está en la lista (por ejemplo, apagado)
	if tiene(id):
		return
	datos["logros"][id] = true
	guardar()
	logro_desbloqueado.emit(id)

func info_logro(id: String) -> Array:
	for l in LOGROS:
		if l[0] == id:
			return l
	return [id, id, "", false]

# ---------------- destino ----------------
func elegir_peso(lista: Array, idx_peso: int) -> Array:
	var total := 0.0
	for x in lista:
		total += x[idx_peso]
	var r := rng.randf() * total
	for x in lista:
		r -= x[idx_peso]
		if r <= 0:
			return x
	return lista[-1]

## La apariencia de Sorel, la segunda mano (siempre la misma)
func ap_sorel() -> Dictionary:
	return {"genero": "F", "pelo": 2, "peinado": 1, "ojos": 5, "piel": 0, "adulto": true}

func apariencia_al_azar() -> Dictionary:
	return {"genero": ["M", "F"][rng.randi() % 2], "pelo": rng.randi() % Mundo.PELOS.size(),
		"peinado": rng.randi() % Mundo.PEINADOS.size(), "ojos": rng.randi() % Mundo.OJOS.size(),
		"piel": rng.randi() % Mundo.PIELES.size(),
		"accesorio": 0 if rng.randf() < 0.5 else 1 + rng.randi() % (Mundo.ACCESORIOS.size() - 1),
		"estilo": rng.randi() % Mundo.ESTILOS.size(),
		# casi todos nacen con 1 línea; algunos con 2; muy pocos con 3
		"lineas": 1 if rng.randf() < 0.75 else (2 if rng.randf() < 0.9 else 3), "simbolo": rng.randi() % 7, "ruta": rng.randi() % 3, "lados": rng.randi() % 2}

func nombre_al_azar(genero: String) -> String:
	var lista: Array = Mundo.NOMBRES_M if genero == "M" else Mundo.NOMBRES_F
	return lista[rng.randi() % lista.size()]

func npc(escuela: String, evitar: Array = []) -> Dictionary:
	var a := apariencia_al_azar()
	var n := nombre_al_azar(a["genero"])
	var intentos := 0
	while n in evitar and intentos < 20:
		n = nombre_al_azar(a["genero"])
		intentos += 1
	a["nombre"] = n
	a["apellido"] = Mundo.APELLIDOS[rng.randi() % Mundo.APELLIDOS.size()]
	a["escuela"] = escuela
	return a

## Crea al protagonista: tú eliges el aspecto y el destino decide lo demás.
func nuevo_heroe(apariencia: Dictionary) -> void:
	var h := apariencia.duplicate()
	h["nombre"] = nombre_al_azar(h["genero"])
	h["clase"] = elegir_peso(Mundo.CLASES, 1)[0]
	h["noble"] = []
	h["heredada"] = false
	var m: Array = elegir_peso(Mundo.MAGIAS, 1)
	if h["clase"] == "Noble":
		var fam: Array = Mundo.NOBLES[rng.randi() % Mundo.NOBLES.size()]
		h["noble"] = fam
		h["apellido"] = fam[0]
		if rng.randf() < 0.6:
			m = Mundo.magia(fam[2])
			h["heredada"] = true
	else:
		h["apellido"] = Mundo.APELLIDOS[rng.randi() % Mundo.APELLIDOS.size()]
	h["magia"] = m[0]
	var r := rng.randf()
	h["lineas"] = 1 if r < 0.70 else (2 if r < 0.95 else 3)
	h["destino3"] = h["lineas"] == 2 and rng.randf() < 0.35
	# la Segunda Piel y el INVOCAR se ganan entrenando (no se saben desde el principio)
	h["piel_ok"] = false
	h["invocar_ok"] = false
	h["invocar_rendido"] = false
	h["vara"] = rng.randi() % Mundo.VARAS.size() if h["lineas"] == 3 else -1
	h["escuela"] = "S" if h["clase"] == "Noble" else ""
	# lo mismo que en el juego de texto: giro de prestigio, marcas y maldición
	h["prestigio"] = elegir_peso(Mundo.PRESTIGIO, 1)[0]
	var rm := rng.randf()
	h["marcas"] = 0 if rm < 0.40 else (1 if rm < 0.75 else (2 if rm < 0.95 else 3))
	h["maldicion"] = Mundo.MALDICIONES[rng.randi() % Mundo.MALDICIONES.size()] if rng.randf() < 0.15 else ""
	# v0.7.9: muy pocas veces eres hijo o hija del villano verdadero.
	# 1 = te crió él (nunca supiste lo que tramaba); 2 = te abandonó y te crió otra familia
	var dado := rng.randf()
	h["hijo_villano"] = 1 if dado < 0.04 else (2 if dado < 0.06 else 0)
	heroe = h
	partida = {"caidas": 0, "kos": 0, "promesa": false, "reto": false, "ayudo": false, "inicio": Time.get_ticks_msec()}
	etapa = 0

## Se llama después del examen: reparte a los demás personajes.
func crear_personajes() -> void:
	var e: String = heroe["escuela"]
	var otras := ["E", "W", "S"].filter(func(x): return x != e)
	var usados := [heroe["nombre"]]
	var amigo := npc(e, usados); usados.append(amigo["nombre"])
	var amigo2 := npc(otras[rng.randi() % 2], usados); usados.append(amigo2["nombre"])
	var rival := npc(otras[rng.randi() % 2], usados); usados.append(rival["nombre"])
	var mentor := npc(["E", "W", "S"][rng.randi() % 3], usados); usados.append(mentor["nombre"])
	# tu mentor nunca es el Gran Custodio: ese puesto es el de la cámara de las varas
	mentor["puesto"] = Mundo.PUESTOS[1 + rng.randi() % (Mundo.PUESTOS.size() - 1)]
	mentor["adulto"] = true  # los Visionarios ya no visten como alumnos
	mentor["lineas"] = 2 + rng.randi() % 2   # un Visionario Divino tiene 2 o 3 líneas
	rival["lineas"] = 2                     # tu rival es fuerte: tiene 2 líneas
	var villano := npc("V", usados)
	villano["reino"] = Mundo.REINOS[rng.randi() % Mundo.REINOS.size()]
	villano["motivo"] = Mundo.MOTIVOS[rng.randi() % Mundo.MOTIVOS.size()]
	villano["previo"] = false
	villano["lineas"] = 2   # nació con 2; la tercera se la fabricará con magia prohibida
	# El villano puede ser el protagonista de tu historia anterior
	var ult: Dictionary = datos.get("ultimo", {})
	if not ult.is_empty() and rng.randf() < 0.35:
		for k in ["nombre", "apellido", "genero", "pelo", "peinado", "ojos", "piel"]:
			if ult.has(k):
				villano[k] = ult[k]
		villano["previo"] = true
	heroe["amigo"] = amigo
	heroe["amigo2"] = amigo2
	heroe["rival"] = rival
	heroe["mentor"] = mentor
	heroe["villano"] = villano
	_crear_traidor(usados)

## El villano verdadero: uno de los ocho Visionarios Divinos. Cada partida es uno distinto:
## a veces el Gran Custodio de las 15 Varas, a veces otro. Lleva capucha hasta la batalla final.
func _crear_traidor(usados: Array = []) -> void:
	var puestos_libres: Array = Mundo.PUESTOS.filter(func(x): return x != heroe["mentor"].get("puesto", ""))
	var traidor := npc(["E", "W", "S"][rng.randi() % 3], usados + [heroe["villano"]["nombre"]])
	traidor["adulto"] = true
	traidor["lineas"] = 2   # nació con 2: la tercera se la hará con magia prohibida
	traidor["puesto"] = Mundo.PUESTOS[0] if rng.randf() < 0.5 else puestos_libres[1 + rng.randi() % (puestos_libres.size() - 1)]
	var defensor := npc(["E", "W", "S"][rng.randi() % 3], usados + [traidor["nombre"], heroe["villano"]["nombre"]])
	defensor["adulto"] = true
	defensor["lineas"] = 2 + rng.randi() % 2
	if traidor["puesto"] == Mundo.PUESTOS[0]:
		# el traidor es el propio Custodio: lo descubre otro Visionario
		var otros: Array = puestos_libres.filter(func(x): return x != Mundo.PUESTOS[0])
		defensor["puesto"] = otros[rng.randi() % otros.size()]
	else:
		defensor["puesto"] = Mundo.PUESTOS[0]
	heroe["traidor"] = traidor
	heroe["defensor"] = defensor

## Las partidas guardadas antes de la versión 0.7.1 no tienen traidor: se crea al vuelo
func asegurar_traidor() -> void:
	if not heroe.has("traidor") and heroe.has("mentor"):
		if heroe["mentor"].get("puesto", "") == Mundo.PUESTOS[0]:
			heroe["mentor"]["puesto"] = Mundo.PUESTOS[1]
		_crear_traidor([heroe.get("nombre", "")])

## v0.7.11 · El Visionario que visita la academia. Una de cada tres veces es el traidor (sin capucha, nadie lo sabe aún)
func asegurar_visitante() -> void:
	if heroe.has("visitante"):
		return
	asegurar_traidor()
	if rng.randf() < 0.35:
		var v: Dictionary = heroe["traidor"].duplicate(true)
		v["es_traidor"] = true
		heroe["visitante"] = v
		return
	var ocupados := [heroe["mentor"].get("puesto", ""), heroe["traidor"]["puesto"], heroe["defensor"]["puesto"]]
	var libres: Array = Mundo.PUESTOS.filter(func(x): return not x in ocupados)
	var usados := [heroe.get("nombre", ""), heroe["traidor"]["nombre"], heroe["defensor"]["nombre"], heroe["mentor"].get("nombre", "")]
	var v2 := npc(["E", "W", "S"][rng.randi() % 3], usados)
	v2["adulto"] = true
	v2["lineas"] = 2 + rng.randi() % 2
	v2["puesto"] = libres[rng.randi() % libres.size()]
	heroe["visitante"] = v2

## ¿El traidor es el Gran Custodio?
func traidor_es_custodio() -> bool:
	asegurar_traidor()
	return heroe["traidor"]["puesto"] == Mundo.PUESTOS[0]

func nombre_completo(p: Dictionary) -> String:
	return "%s %s" % [p.get("nombre", "?"), p.get("apellido", "")]

## Valores de combate según el destino
func vida_max() -> float:
	var v := 100.0
	if heroe.get("clase") == "Pueblerino":
		v += 15
	if heroe.get("lineas", 1) == 1:
		v += 15
	return v

func dano_base() -> float:
	return 10.0 * (1.2 if heroe.get("escuela") == "W" else 1.0)

func registrar_ko() -> void:
	partida["kos"] = partida.get("kos", 0) + 1
	datos["kos"] = int(datos.get("kos", 0)) + 1
	if partida["kos"] >= 10:
		logro("ko10")
	if datos["kos"] >= 100:
		logro("ko100")
	if datos["kos"] >= 500:
		logro("ko500")

func terminar_historia() -> void:
	datos["historias"] = int(datos.get("historias", 0)) + 1
	var u := {}
	for k in ["nombre", "apellido", "genero", "pelo", "peinado", "ojos", "piel", "escuela"]:
		u[k] = heroe.get(k)
	datos["ultimo"] = u
	logro("historia")
	if datos["historias"] >= 5:
		logro("historias5")
	logro({"E": "azul", "W": "rojo", "S": "amarillo"}[heroe["escuela"]])
	if heroe["clase"] == "Pueblerino":
		logro("abajo")
	if heroe["lineas"] == 1:
		logro("una_linea")
	if partida.get("caidas", 0) == 0:
		logro("sin_caer")
	if partida.get("promesa", false):
		logro("promesa")
	guardar()

## Texto del final según cómo jugaste
## v0.7.9 · Los ocho finales de Visionario Divino: el puesto que dejó vacío el traidor
## pasa a ser tuyo, y cada uno cuenta una vida distinta.
const FINALES_PUESTO := [
	"Las quince Magic Canes vuelven a su cámara, y %s te da la llave. Eres el nuevo Gran Custodio. Cada noche bajas a verlas, y cada noche te prometes lo mismo: nunca querer una para ti.",
	"Te sientas en la silla del Alto Juez. %s te recuerda que el último que la ocupó juzgó a todos menos a sí mismo. Tú empiezas por lo contrario: cada mañana, te juzgas primero.",
	"Como Comisario de Contención, cierras el santuario de las varas malditas con un sello nuevo. %s dice que es el más fuerte que ha visto. Tú solo esperas que nadie tenga que romperlo.",
	"Eres el nuevo Soberano de Estrategia. %s te enseña los mapas de los cinco reinos, y tú dibujas en ellos algo que nadie había dibujado: caminos entre los muros, no más muros.",
	"Como Rector de Sanación, abres las puertas de las academias a los heridos de la guerra en el castillo. %s te ve curar a Garran y a Sorel, y no dice nada. Pero sonríe.",
	"Eres el Inquisidor del Linaje. Tu primera decisión, delante de %s y de todo el Consejo: la magia de nadie dependerá nunca más de su familia ni de su apellido.",
	"Te nombran Maestro de las Pruebas de Ascenso. %s se ríe: ahora eres tú quien pone los exámenes. El primero que preparas tiene una sola pregunta: «¿Para qué quieres el poder?»",
	"Como Vigía de Fronteras, vives en lo alto de los muros del tratado. %s viene a visitarte cada invierno. Desde allí ves los cinco reinos a la vez, y por primera vez en cien años, ninguno está en guerra.",
]

func final() -> Array:
	var h := heroe
	var c: int = partida.get("caidas", 0)
	var esc: String = Mundo.ESCUELAS[h["escuela"]]["corto"]
	# el título del final cambia si eres chico o chica
	var o: String = "o" if h["genero"] == "M" else "a"
	var of: String = "o" if h["amigo"].get("genero", "M") == "M" else "a"
	if partida.get("derrota_final", false):
		# v0.7.9: perdiste en la cima y el hechizo se completó
		var tn: String = h.get("traidor", {}).get("nombre", "el traidor")
		if partida.get("camino", "") == "sombra":
			return ["A la sombra del trono", "Estuviste a su lado cuando las quince varas se inclinaron ante %s. Ahora eres la mano que firma sus órdenes... y cada noche te preguntas qué habría pasado si hubieras elegido distinto." % tn]
		return ["El hechizo completo", "Nadie pudo detener a %s. Las quince Magic Canes le obedecen, las academias están cerradas y los muros del tratado se caen a pedazos. Pero en algún sótano, alguien guarda tu nombre como una promesa: la historia todavía no ha terminado." % tn]
	if partida.get("derrota", false):
		if partida.get("camino", "") == "sombra":
			return ["Sin bando", "Traicionaste a todos y aun así perdiste. %s huyó, las academias te dieron la espalda, y ahora caminas sol%s por los caminos del reino." % [h["villano"]["nombre"], "o" if h["genero"] == "M" else "a"]]
		return ["Una historia sin terminar", "No pudiste vencer a %s, y %s sigue prisioner%s en %s. Sin esa victoria, los Visionarios no te dejaron hacer la Prueba de Ascenso. Pero cada mañana entrenas antes que nadie: algún día volverás." % [h["villano"]["nombre"], h["amigo"]["nombre"], of, h["villano"]["reino"]]]
	var tr_n: String = h.get("traidor", {}).get("nombre", h["villano"]["nombre"])
	match partida.get("camino", ""):
		"sombra":
			return ["La mano derecha de %s" % tr_n, "Nadie confió en ti, y tú dejaste de confiar en todos. En la cima elegiste a %s, y las quince Magic Canes se inclinaron ante él. Las academias cuentan tu historia como una advertencia." % tr_n]
		"tirano":
			return ["El nuevo villano" if o == "o" else "La nueva villana", "Le robaste su poder al siervo y las quince Magic Canes al amo. Venciste a %s... y ocupaste su lugar. Los cinco reinos tienen un nuevo nombre que temer: el tuyo." % tr_n]
		"redencion":
			return ["Las manos vacías", "Pudiste quedarte con las quince Magic Canes y las devolviste. No serás Visionari%s Divin%s, y a muchos les costará volver a confiar en ti. Pero %s fue el primero en darte la mano." % [o, o, h["mentor"]["nombre"]]]
	if partida.get("prueba1", false) and partida.get("prueba2", false):
		# v0.7.9: ocupas el puesto que dejó vacío el traidor; cada puesto tiene su propio final
		if h.has("traidor") and partida.has("final_2"):
			var pu: String = h["traidor"]["puesto"]
			var i: int = max(0, Mundo.PUESTOS.find(pu))
			return [pu, FINALES_PUESTO[i] % [h["mentor"]["nombre"]]]
		return ["Visionari%s Divin%s" % [o, o], "Detuviste a %s y superaste la Prueba de Ascenso. %s te entrega el emblema: ocupas uno de los puestos vacíos de los ocho Visionarios Divinos. Eres el primero de %s en años." % [tr_n, h["mentor"]["nombre"], esc]]
	if partida.get("prueba1", false) or partida.get("prueba2", false):
		return ["Casi Visionari%s" % o, "Superaste una de las dos pruebas. Este año no ocuparás un puesto, pero %s dice que el año que viene la Prueba de Ascenso te estará esperando." % h["mentor"]["nombre"]]
	# vencer al villano y perder las pruebas: no eres Visionario, pero el reino te reconoce
	if c >= 5:
		return ["El más terco del reino" if o == "o" else "La más terca del reino", "Caíste muchas veces, pero siempre volviste a levantarte. No llevas el emblema de los Visionarios, pero los cinco reinos conocen tu nombre: detuviste a %s en el castillo del cielo." % tr_n]
	# 0.9.4 · "Recordado igual": venciste al villano verdadero aunque no tengas el emblema
	return ["Recordad%s igual" % o, "No serás Visionari%s Divin%s, pero detuviste a %s y salvaste las Magic Canes. Los cinco reinos te dan la Medalla de las Tres Escuelas, y en %s hay una placa con tu nombre." % [o, o, tr_n, esc]]
