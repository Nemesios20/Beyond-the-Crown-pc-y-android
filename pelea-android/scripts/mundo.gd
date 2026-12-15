extends Node
## Datos del mundo de Beyond the Crown (los mismos del juego de texto).
## Todo es contenido original.

const ESCUELAS := {
	"E": {"n": "Easton Magic Academy", "corto": "Easton", "color": Color("#2f6fdf"), "claro": Color("#9cc0ff"), "animal": "águila",
		"d": "Alumnos normales con talento. Buenos en curación y combate en equipo.",
		"bono": "Te curas poco a poco durante la pelea."},
	"W": {"n": "Walkis Magic Academy", "corto": "Walkis", "color": Color("#d33a3a"), "claro": Color("#ff9d8a"), "animal": "lobo",
		"d": "Problemáticos, pero muy listos peleando.",
		"bono": "Tus golpes hacen un 20% más de daño."},
	"S": {"n": "Saint Ars School", "corto": "Saint Ars", "color": Color("#e8b000"), "claro": Color("#ffe38a"), "animal": "orca",
		"d": "Nobles estrategas. Entran sin examen.",
		"bono": "Tu medidor de línea se llena más rápido."},
	# antes del examen todavía no tienes escuela: ropa de pueblo
	"": {"n": "Sin escuela", "corto": "Pueblo", "color": Color("#8a6a48"), "claro": Color("#e0c890"), "animal": "",
		"d": "Todavía no tienes escuela.", "bono": ""},
}

const CLASES := [["Pueblerino", 40], ["Clase normal", 45], ["Noble", 15]]

const LINEAS_TEXTO := "Existen las líneas: son el poder mágico de cada ser humano en esta tierra y definen lo que serás en el futuro. Las personas de 1 línea son las más comunes y las que más verás en tu historia. Las de 2 son personas raras, elegidas por un poder mayor. Y las de 3 fueron elegidas explícitamente por orden del dios de este mundo: personas que, por sí solas, podrían gobernarlo."

# nombre, peso, rango (0 común, 1 rara, 2 épica, 3 mítica), color, efecto del disparo
const MAGIAS := [
	["Escarcha", 70, 0, "#8fe3ff", "congela"], ["Raíces", 70, 0, "#5fbf4a", "atrapa"],
	["Sombra", 70, 0, "#6b4fa8", "atraviesa"], ["Trueno", 70, 0, "#ffe14a", "aturde"],
	["Fuego", 70, 0, "#ff6a2a", "quema"], ["Viento", 70, 0, "#c8f5e0", "empuja"],
	["Arena", 70, 0, "#e0b56a", "aturde"], ["Marea", 70, 0, "#2fa8e0", "empuja"],
	["Luz", 70, 0, "#fff3b0", "atraviesa"], ["Piedra", 70, 0, "#a08a70", "empuja"],
	["Espejo", 44, 1, "#d8e8ff", "rebota"], ["Gravedad", 44, 1, "#8a5cff", "atrapa"],
	["Veneno", 44, 1, "#9be03a", "quema"], ["Sueños", 44, 1, "#ff9ce0", "aturde"],
	["Metal", 44, 1, "#c0c8d0", "atraviesa"], ["Tiempo", 18, 2, "#7af0d0", "congela"],
	["Vacío", 18, 2, "#30204a", "atraviesa"], ["Sangre", 17, 2, "#c01838", "roba"],
	["Almas", 17, 2, "#a0f0ff", "roba"], ["Nacimiento de Estrellas", 3, 3, "#fff07a", "estalla"],
	["Voz del Origen", 3, 3, "#ffffff", "estalla"], ["Reloj del Mundo", 4, 3, "#ffd08a", "congela"],
]
const RANGOS := ["común", "rara", "épica", "mítica"]

## Mejoras de magia que se eligen cada dos oleadas: [id, nombre, descripción, máximo de veces]
const MEJORAS := [
	["potencia", "Chispa intensa", "Tu magia hace +25% de daño.", 4],
	["doble", "Eco gemelo", "Lanzas un hechizo extra en cada disparo.", 2],
	["ahorro", "Varita ligera", "Cada hechizo gasta 20% menos maná.", 3],
	["duracion", "Hechizo persistente", "Congelar, quemar y aturdir duran +40%.", 3],
	["estalla", "Impacto estallante", "Tus hechizos explotan al chocar y dañan alrededor.", 1],
	["vampiro", "Magia que cura", "Cada hechizo que acierta te cura un poco.", 3],
	["rapido", "Vuelo veloz", "Tus hechizos vuelan más rápido y más lejos.", 2],
	["recarga", "Fuente interior", "Recuperas maná un 35% más rápido.", 3],
]

## Segunda Piel (nuestra versión del "Secondth"): una transformación avanzada
## que solo alcanza quien tiene 2 líneas o más. Una por magia.
## efectos: fuerza (más daño), coraza (menos daño recibido), prisa (más velocidad),
## vida (te curas), aura (dañas a quien está cerca), eco (tus golpes lanzan magia)
const SEGUNDA_PIEL := {
	"Escarcha": ["Manto de Escarcha Eterna", "Una armadura de hielo te cubre y los golpes apenas te tocan.", ["coraza"]],
	"Raíces": ["Corteza del Bosque Viejo", "Tu piel se vuelve madera viva que se cura sola.", ["vida"]],
	"Sombra": ["Silueta sin Nombre", "Te vuelves una sombra rápida que nadie alcanza a seguir.", ["prisa"]],
	"Trueno": ["Piel de Tormenta", "Chispas te rodean y queman a quien se acerque.", ["aura"]],
	"Fuego": ["Corazón de Brasa", "Tu cuerpo arde y cada golpe pega como un martillo.", ["fuerza"]],
	"Viento": ["Alas de Galerna", "El viento te empuja: corres y golpeas el doble de rápido.", ["prisa"]],
	"Arena": ["Coloso de Dunas", "Una coraza de arena dura como roca te envuelve.", ["coraza"]],
	"Marea": ["Forma de Pleamar", "Cada golpe suelta una ola que sigue avanzando.", ["eco"]],
	"Luz": ["Vestido de Alba", "Una luz cálida te cubre y cierra tus heridas.", ["vida"]],
	"Piedra": ["Armadura de Cantera", "Te cubre una armadura de piedra viva.", ["coraza"]],
	"Espejo": ["Doble de Cristal", "Un reflejo tuyo repite cada golpe que das.", ["eco"]],
	"Gravedad": ["Peso del Mundo", "Tus puños cargan el peso de una montaña.", ["fuerza"]],
	"Veneno": ["Escamas de Belladona", "Un aura venenosa enferma a quien se te acerca.", ["aura"]],
	"Sueños": ["Sonámbulo Despierto", "Te mueves como en un sueño, más rápido que la vista.", ["prisa"]],
	"Metal": ["Filo Viviente", "Tus brazos se vuelven acero y cortan el aire.", ["fuerza"]],
	"Tiempo": ["Segundo Robado", "Le robas segundos al mundo y te mueves dentro de ellos.", ["prisa"]],
	"Vacío": ["Hueco Estelar", "Cada golpe abre un pequeño vacío que viaja hacia delante.", ["eco"]],
	"Sangre": ["Pulso Carmesí", "Tu corazón late con fuerza y cada golpe te devuelve vida.", ["vida"]],
	"Almas": ["Coro de Ánimas", "Las almas te rodean y castigan a tus enemigos.", ["aura"]],
	"Nacimiento de Estrellas": ["Forja Celeste", "Te conviertes en una estrella pequeña que quema todo a su alrededor.", ["fuerza", "aura"]],
	"Voz del Origen": ["Primera Palabra", "Tu voz da órdenes al mundo y cada golpe resuena.", ["fuerza", "eco"]],
	"Reloj del Mundo": ["Hora Cero", "El reloj del mundo se detiene para todos menos para ti.", ["prisa", "coraza"]],
}

## Magic Canes (las 15 de tu documento). Coronación (nuestra versión del "Thirdth"):
## el nivel más alto, solo para 3 líneas: invocas a la deidad de tu vara.
## [nombre, deidad, poder de la vara, nombre de la Coronación, qué hace, efecto, color]
const VARAS := [
	["Aegis-Valkyrie Cane", "Valkiria del Juicio", "Crea escudos cinéticos y lanzas de luz que devuelven el impacto multiplicado.", "Sentencia de Lanzas", "La Valkiria baja del cielo y una lluvia de lanzas de luz cae sobre tus enemigos.", "dano", "#fff0a0"],
	["Chrono-Weaver Cane", "Tejedor del Intervalo", "Congela o acelera el tiempo en un radio corto.", "El Intervalo Detenido", "El Tejedor corta el hilo del tiempo: tus enemigos quedan congelados.", "congela", "#7af0d0"],
	["Nyx-Eclipse Cane", "Soberana del Crepúsculo", "Oculta tu firma mágica y crea ilusiones sólidas.", "Velo del Crepúsculo", "La Soberana apaga el sol: tus enemigos, perdidos, se golpean entre ellos.", "congela", "#8060c0"],
	["Ignis-Titan Cane", "Forjador del Núcleo", "Llamas tan densas que funden defensas mágicas.", "Núcleo Desatado", "El Forjador abre el suelo y columnas de fuego lo arrasan todo.", "dano", "#ff6a2a"],
	["Boreas-Tempest Cane", "Señor de la Galerna", "Corrientes de aire cortantes y ráfagas de presión.", "Galerna Soberana", "El Señor de la Galerna sopla y lanza a todos por los aires.", "empuja", "#c8f5e0"],
	["Terra-Bastion Cane", "Guardián de la Cimentación", "Levanta muros, abre grietas y te ancla al suelo.", "Bastión Primordial", "El Guardián te encierra en roca sagrada y el suelo tiembla bajo tus enemigos.", "escudo", "#b09070"],
	["Aether-Pulse Cane", "Pulso del Vacío", "Ondas de energía pura que atraviesan barreras.", "Pulso Absoluto", "Un rayo de energía pura cruza toda la pantalla.", "dano", "#e0d0ff"],
	["Solis-Zenith Cane", "Heraldo del Cenit", "Destellos solares que purifican maldiciones.", "Cenit Implacable", "El Heraldo enciende un segundo sol: quema a tus enemigos y te cura.", "cura", "#fff3b0"],
	["Moros-Sever Cane", "Segador del Hilo", "Cuchillas oscuras que cortan conjuros en el aire.", "Hilo Cortado", "El Segador corta el hilo de vida de los más débiles.", "remata", "#503070"],
	["Vortex-Maelstrom Cane", "Espiral del Abismo", "Torbellinos gravitatorios que atraen o repelen.", "Ojo del Abismo", "Un torbellino gigante arrastra a todos al centro y los aplasta.", "dano", "#4060c0"],
	["Vitae-Aegis Cane", "Árbol de la Renovación", "Curación en área y barreras vivas.", "Floración Eterna", "El Árbol florece a tu alrededor y te devuelve toda la vida.", "cura", "#7fe07a"],
	["Fulmen-Stratos Cane", "Rayo de la Cumbre", "Descargas eléctricas y desplazamientos relámpago.", "Mil Relámpagos", "Mil rayos caen a la vez desde la cumbre.", "dano", "#ffe14a"],
	["Astral-Mirror Cane", "Reflejo Astral", "Espejos que desvían ataques y copian hechizos.", "Reflejo del Firmamento", "Espejos del cielo te protegen y devuelven cada golpe.", "escudo", "#d8e8ff"],
	["Ferrum-Vanguard Cane", "Mariscal del Acero", "Endurece el cuerpo y las armas con metal mágico.", "Legión de Acero", "Una legión de caballeros de acero carga contra tus enemigos.", "dano", "#c0c8d0"],
	["Sovereign-Crown Cane", "Voluntad del Linaje", "Potencia el trabajo en equipo de tus aliados.", "Voluntad de la Corona", "Todos tus aliados aparecen a tu lado y atacan a la vez.", "dano", "#ffd700"],
]

## La historia de cada Magic Cane (del juego de texto original), en el mismo orden que VARAS
const HISTORIAS_VARA := [
	"Dicen que una guerrera juró no dejar caer a nadie, y su juramento quedó guardado en la vara.",
	"Un relojero perdió a su familia por llegar un segundo tarde; la vara guarda ese segundo.",
	"Nació de una noche sin luna, cuando una reina se escondió de su propia sombra.",
	"Un herrero gigante la forjó con su último aliento para fundir las armaduras de un ejército.",
	"Cuentan que fue el silbido de un viento que se negó a obedecer a cualquier rey.",
	"Una aldea entera se escondió tras un muro de piedra, y la vara recuerda ese muro.",
	"Surgió del primer hechizo sin elemento, cuando nadie sabía cómo nombrarlo.",
	"Un monje la encendió al mediodía para purificar un pueblo entero.",
	"Un segador la usó para cortar los conjuros de sus enemigos y jamás descansó.",
	"Nació en el fondo de un mar donde se hundió una ciudad entera.",
	"Un árbol que sobrevivió a un incendio le dio vida a esta vara.",
	"Un rayo cayó en la cumbre más alta y la vara salió del hueco que dejó.",
	"Un astrónomo vio su reflejo en las estrellas, y la vara guardó esa mirada.",
	"Un mariscal la forjó con las espadas rotas de sus soldados caídos.",
	"Fue la corona de un linaje que cayó unido, y su voluntad sigue viva.",
]

const NOMBRES_M := ["Kael", "Bram", "Orin", "Corwin", "Dax", "Fenn", "Rowan", "Taro", "Hale", "Odan", "Ivo", "Brandt", "Tobin", "Gael"]
const NOMBRES_F := ["Liora", "Nessa", "Tamsin", "Elara", "Mirela", "Isolde", "Sabine", "Yara", "Wren", "Lysa", "Selene", "Maelis", "Ariel", "Neris"]
const APELLIDOS := ["Ashgrove", "Hollin", "Tallow", "Marrow", "Reedwater", "Corvane", "Vexley", "Stonebrook", "Fernwick", "Thistle", "Brackwater", "Oakhelm", "Lowmere", "Pennyfold", "Gravel", "Windlow"]
const NOBLES := [
	["Valtherin", "guerreros de linaje legendario", "Gravedad"], ["Nythra", "realeza olvidada", "Espejo"],
	["Aurelion", "sangre de dragón", "Fuego"], ["Dravenmoor", "cazadores de monstruos", "Sombra"],
	["Solstice", "portadores de luz sagrada", "Luz"], ["Ravenholt", "estrategas de la corte", "Tiempo"],
	["Marenhall", "señores de la costa", "Marea"], ["Ashenvale", "guardianes del bosque", "Raíces"],
	["Crowhurst", "archivistas reales", "Vacío"], ["Ironcrest", "maestros herreros", "Metal"],
	["Duskwhisper", "tejedores de sueños", "Sueños"], ["Stormhaven", "navegantes de tormentas", "Trueno"],
]
const REINOS := ["Aurenmark", "Valderach", "Isla Brumosa", "Cenizal", "Mareluz"]
## v0.8.3 · Cómo es cada reino (inspirado en un lugar real, pero con banderas y nombres inventados)
const INFO_REINOS := {
	"Aurenmark": {"capital": "Aurenmora", "bandera": ["#1c2a5a", "#e0b030", "#f4efe4"],
		"rumbo": "Dicen que en sus campos de trigo todavía aparecen espadas oxidadas de la guerra."},
	"Valderach": {"capital": "Cumbrealta", "bandera": ["#1e5a3a", "#eef2f6", "#b8c4d0"],
		"rumbo": "Sus montañas están llenas de minas de cristal azul. Algunas llevan cien años cerradas... y no por falta de cristal."},
	"Isla Brumosa": {"capital": "Brumaverde", "bandera": ["#1f4a4a", "#e8eef0", "#8aa8a0"],
		"rumbo": "Allí la niebla nunca se levanta del todo. Los pescadores dicen que en las noches más cerradas se oyen voces entre las piedras de las colinas."},
	"Cenizal": {"capital": "Ascuaria", "bandera": ["#2a1a22", "#ff8040", "#e8c8a0"],
		"rumbo": "Viven a los pies del Monte Brasa, un volcán que nunca duerme del todo. La tierra es tan rica que todo crece... y tiembla casi cada semana."},
	"Mareluz": {"capital": "Puerto Coral", "bandera": ["#1a5a7a", "#f0d060", "#f4efe4"],
		"rumbo": "Es el puerto más antiguo de los cinco reinos: barcos de todas partes, calles de piedra de coral y música hasta tarde. Dicen que su vieja fortaleza nunca cayó... hasta la guerra."},
}
const MOTIVOS := ["recuperar una reliquia que le robaron a su reino", "vengar una invasión de hace cien años",
	"cobrar la deuda de los magos que murieron alzando los muros", "llevarse las Magic Canes a su propio reino",
	"robar las Magic Canes para quedárselas"]
const PUESTOS := ["Gran Custodio de las 15 Varas", "Alto Juez de las Academias", "Comisario de Contención",
	"Soberano de Estrategia", "Rector de Sanación", "Inquisidor del Linaje", "Maestro de Pruebas de Ascenso", "Vigía de Fronteras"]

# Aspecto (los mismos del juego de texto)
const PELOS := [["Negro", "#2b2b3a"], ["Rojo", "#d1453b"], ["Plateado", "#b8bfd0"], ["Castaño", "#7a4b2a"],
	["Rubio", "#e2b93b"], ["Azul oscuro", "#2a4fb0"], ["Rosa", "#ec6aa8"], ["Blanco", "#eeeae0"], ["Verde", "#3a9a5a"], ["Morado", "#7a3aa0"]]
const PEINADOS := ["Corto", "Largo", "Coleta", "Puntas", "Moño", "Trenza", "Dos coletas", "Rapado", "Flequillo"]
## Detalles para el diseño del personaje
const ACCESORIOS := ["Ninguno", "Cinta", "Gafas", "Aretes", "Flor", "Bufanda", "Cicatriz", "Pecas", "Diadema"]
const ESTILOS := ["Túnica", "Capa corta", "Chaleco", "Abrigo largo"]
const OJOS := [["Verdes", "#1fa86b"], ["Dorados", "#e0a020"], ["Azules", "#3a7ee0"], ["Marrones", "#6b3d1f"],
	["Grises", "#8a93a6"], ["Violetas", "#9a4fd8"], ["Rojos", "#c83040"]]
const PIELES := [["Clara", "#f5d6bd"], ["Trigueña", "#d9a77c"], ["Morena", "#a8704a"], ["Oscura", "#6e4228"]]

## Examen del caballo: 8 preguntas, se hacen 3 al azar. Cada respuesta suma a E o W.
const PREGUNTAS := [
	["Un compañero se cae en plena pelea. ¿Qué haces?", [["Lo levanto y peleamos juntos.", "E"], ["Sigo peleando: él sabrá levantarse.", "W"], ["Me pongo delante para cubrirlo.", "E"]]],
	["Alguien se burla de tu familia.", [["Le respondo con los puños.", "W"], ["Le demuestro lo que valgo con hechos.", "E"], ["Lo reto a un duelo ahora mismo.", "W"]]],
	["Encuentras un libro de hechizos prohibidos.", [["Lo entrego a un maestro.", "E"], ["Lo leo a escondidas, solo un poco.", "W"], ["Lo estudio con mis amigos para entenderlo.", "E"]]],
	["¿Qué prefieres aprender primero?", [["A curar heridas.", "E"], ["A pelear sin magia.", "W"], ["A trabajar en equipo.", "E"]]],
	["Un monstruo bloquea el camino.", [["Lo ataco antes de que me ataque.", "W"], ["Busco otra ruta con mi grupo.", "E"], ["Lo provoco para ver qué hace.", "W"]]],
	["Las reglas de la escuela...", [["...están para cumplirse.", "E"], ["...están para romperse si hace falta.", "W"], ["...depende de quién las ponga.", "W"]]],
	["Tu mejor amigo pierde un duelo.", [["Lo animo y entrenamos juntos.", "E"], ["Busco al ganador para revancha.", "W"], ["Le enseño lo que hizo mal.", "E"]]],
	["¿Qué te da más miedo?", [["Quedarme solo.", "E"], ["Ser débil.", "W"], ["Que alguien sufra por mi culpa.", "E"]]],
]

func magia(nombre: String) -> Array:
	for m in MAGIAS:
		if m[0] == nombre:
			return m
	return MAGIAS[0]

# =========================================================
# Escenas del juego de texto original (Beyond the Crown)
# Cada escena: [título, texto, [[opción, tipo, si sale bien, si sale mal], ...]]
# tipo: m magia, r relaciones, e esfuerzo, s estatus
# {MM} = "tu magia de ...", {F} amigo, {F2} amigo de otra escuela, {R} rival
# =========================================================
const HOGAR := [
	["El perro del vecino", "El perro más grande {DEL_BARRIO} te gruñe cada vez que pasas por su casa.", [
			["Acercarte despacio con la mano abierta", "r", "El perro se calma y desde hoy te sigue a todas partes.", "El perro ladra y sales corriendo."],
			["Mirarlo fijo sin moverte", "e", "El perro entiende que no le temes y se aparta.", "El perro te ladra más fuerte y te asustas."],
			["Asustarlo con un destello de {MM}", "m", "El perro huye y tu familia se sorprende de tu poder.", "{MM} se descontrola y el perro te persigue."]]],
	["La feria {DEL_BARRIO}", "Llegan los feriantes con juegos de fuerza, ingenio y labia.", [
			["Probar el juego de fuerza", "e", "Ganas un premio y todos te aplauden.", "Pierdes frente a un chico mayor."],
			["Resolver el concurso de acertijos", "e", "Resuelves el último acertijo y te ganas un libro raro.", "Te equivocas en el último y te ríes de ti."],
			["Convencer al feriante de darte una ronda gratis", "r", "El feriante se ríe y te da dos rondas más.", "El feriante te echa del puesto."]]],
	["La tormenta de nieve", "Una nevada enorme cubre {EL_BARRIO} y nadie puede salir durante tres días.", [
			["Ayudar a repartir leña", "r", "Los vecinos te lo agradecen y te regalan una bufanda.", "Te cansas pronto y tienes que volver."],
			["Construir un refugio en el patio", "e", "Tu refugio resiste y se llena de niños.", "El refugio se derrumba, pero aprendes cómo hacerlo mejor."],
			["Calentar a todos con {MM}", "m", "{MM} convierte el salón en un lugar cálido.", "{MM} se descontrola y deja todo helado."]]],
	["El mapa del abuelo", "En un baúl encuentras un mapa dibujado a mano con una cruz roja.", [
			["Seguir el mapa hasta el final", "e", "Encuentras un cofre con monedas viejas y una nota para ti.", "El mapa te lleva a un charco y vuelves empapado de barro."],
			["Pedirle al abuelo que te cuente su historia", "r", "El abuelo te cuenta una aventura y te regala el mapa.", "El abuelo está cansado y te pide volver mañana."],
			["Llevarlo al maestro {DEL_BARRIO}", "s", "El maestro lo guarda y habla bien de ti.", "El maestro dice que es un simple dibujo."]]],
	["El campanario", "Los niños {DEL_BARRIO} retan a quien se atreva a subir al campanario.", [
			["Subir hasta la campana", "e", "Tocas la campana y todos te vitorean.", "Te mareas a medio camino y bajas."],
			["Subir usando tu magia", "m", "Con {MM} subes sin esfuerzo y nadie lo olvidará.", "{MM} falla y te caes sobre el heno."],
			["Convencer a los demás de que es peligroso", "r", "Todos te hacen caso y el reto se olvida.", "Nadie te escucha y se burlan de ti."]]],
	["El jardín prohibido", "Detrás del muro de una casa vieja hay un jardín que nadie visita.", [
			["Saltar el muro", "e", "Encuentras flores raras y una fuente escondida.", "Te raspas las manos y te regañan."],
			["Tocar la puerta", "r", "Una anciana te abre y te invita a tomar té.", "Nadie contesta y te vas."],
			["Hacer crecer las plantas con {MM}", "m", "El jardín florece y la anciana te sonríe desde la ventana.", "Las plantas se secan por tu descontrol."]]],
	["Una pelea entre amigos", "Dos de tus amigos {DEL_BARRIO} se pelean y te piden que elijas un bando.", [
			["Poner a los dos de acuerdo", "r", "Les haces ver lo tonto del asunto y se abrazan.", "Terminan peleándose contigo también."],
			["Elegir a quien tiene la razón", "s", "Tu juicio se respeta en el barrio.", "El otro amigo se molesta contigo."],
			["Distraerlos con un truco de {MM}", "m", "Un destello los hace reír y todo se olvida.", "El truco los asusta todavía más."]]],
	["El mercado de noche", "Una vez al año {EL_BARRIO} se llena de puestos con luces y objetos extraños.", [
			["Comprar un objeto raro", "s", "Tu objeto raro resulta valioso y todos lo quieren ver.", "Era solo una piedra pintada."],
			["Escuchar historias de los viajeros", "e", "Un viajero te cuenta algo que no olvidarás.", "Las historias eran inventos, pero te diviertes."],
			["Hacer un truco de {MM} para los niños", "m", "Los niños te rodean y piden otro.", "{MM} falla y casi quemas un puesto."]]],
	["El maestro {DEL_BARRIO}", "El maestro {DEL_BARRIO} ofrece lecciones extra a un solo alumno.", [
			["Pedirle que te elija", "e", "Te elige por tu insistencia y aprendes cosas valiosas.", "Elige a otro alumno, pero te da un consejo."],
			["Impresionarlo con tu magia", "m", "{MM} lo deja sin palabras y te acepta.", "{MM} se descontrola y sale mal."],
			["Ayudarlo con sus tareas del día", "r", "Su gratitud te abre la puerta de su biblioteca.", "Se confunde y te agradece sin darte nada."]]],
	["La carrera del río", "Los chicos {DEL_BARRIO} organizan una carrera junto al río.", [
			["Correr con todas tus fuerzas", "e", "Llegas primero y te sientes invencible.", "Tropiezas y quedas último."],
			["Tomar un atajo", "e", "El atajo funciona y todos lo comentan.", "El atajo termina en un barranco."],
			["Animar a los demás", "r", "Tu entusiasmo contagia a todos y la carrera se vuelve fiesta.", "Nadie te escucha entre los gritos."]]],
]

const PRIMER_ANO := [
	["Primer día en {ESC}", "Cruzas las puertas. Un estudiante se sienta a tu lado.", [
			["Presentarte con calma", "r", "{F} sonríe: desde hoy son amigos.", "Dices algo torpe y {F} se aleja, aunque quizá aún haya tiempo."],
			["Observar en silencio", "e", "Notas detalles que otros no ven y un maestro te menciona.", "Pasas desapercibido."],
			["Presumir tu poder", "m", "Todos hablan de ti, y {F} no deja de mirarte con asombro.", "Tu poder se te escapa y haces el ridículo."]]],
	["Un amigo de otra escuela", "En el mercado conoces a alguien de otra academia, con otros colores y otras reglas.", [
			["Invitarle algo de comer", "r", "{F2} acepta y quedan en verse otra vez. Tienes un amigo de otra escuela.", "{F2} tiene prisa y se va."],
			["Retarle a un juego", "m", "{F2} se ríe y te acepta como amigo tras perder contra ti.", "{F2} gana y se burla, aunque con cariño."],
			["Preguntarle por su escuela", "e", "Aprendes cosas que no salen en los libros y {F2} te acepta.", "{F2} desconfía de tus preguntas."]]],
	["El rival", "{R} te bloquea el pasillo y te mide de arriba a abajo.", [
			["Retarle a un duelo amistoso", "m", "Ganas el duelo y {R} te respeta a la fuerza.", "{R} gana y todos lo ven."],
			["Ignorarle con elegancia", "s", "Tu calma deja a {R} sin palabras.", "{R} te empuja y no sabes qué hacer."],
			["Buscar su punto débil", "e", "Descubres algo de {R} que podrás usar después.", "No encuentras nada, solo pierdes tiempo."]]],
]

const PRIMER_ANO_EXTRA := [
	["Clase de combate", "El maestro te pone a practicar contra un compañero que no conoces.", [
			["Atacar con todo", "m", "Ganas con un golpe limpio y el maestro asiente.", "Te pasas de fuerza y pierdes el control."],
			["Defender y esperar", "e", "Cansas a tu rival y ganas por paciencia.", "Te quedas sin energía antes de tiempo."],
			["Hablarle mientras peleas", "r", "Se vuelven amigos aunque pierdas.", "No logras desconcentrarlo."]]],
	["Examen sorpresa", "Un maestro anuncia una prueba de teoría mágica sin avisar.", [
			["Responder con lo que sabes", "e", "Aciertas casi todo y destacas.", "Dejas varias en blanco."],
			["Copiar de un compañero", "r", "Nadie se da cuenta y ganas un aliado.", "El maestro te descubre."],
			["Usar tu magia para ordenar tus ideas", "m", "{MM} te ayuda a recordar todo.", "{MM} se descontrola y dañas el pupitre."]]],
	["Fiesta de bienvenida", "Las tres escuelas se reúnen en una fiesta en la plaza, con música, comida y miradas curiosas.", [
			["Bailar con todos", "r", "Haces amigos de todos los colores.", "Pisas a todo el mundo y se ríen de ti."],
			["Hablar con los nobles", "s", "Un noble te promete una recomendación.", "Te miran con desprecio."],
			["Retar a alguien a un duelo de bromas", "m", "Tu magia hace reír a toda la plaza.", "Tu broma sale mal y alguien se ofende."]]],
]

## Segundo año (14 años): escenas del juego de texto original
const SEGUNDO_ANO := [
	["Una nota sin firma", "Alguien te deja una nota debajo de la puerta: \"No confíes en todos los que sonríen\".", [
			["Investigar quién la dejó", "e", "Descubres que la dejó un aliado inesperado, alguien que vigila el mercado de noche.", "Pierdes días sin respuesta."],
			["Enseñársela a {F}", "r", "{F} te ayuda a buscar pistas y su confianza crece.", "{F} se ofende pensando que desconfías de {OF}."],
			["Ignorarla", "s", "Sigues tu camino sin que pase nada.", "Algo sale mal por no prestar atención."]]],
	["Pelea callejera", "En el mercado de noche, una banda del barrio provoca a unos alumnos de primero y empieza un problema grande.", [
			["Entrar a la pelea", "m", "Ganas y el barrio entero te respeta.", "Te dan una paliza y te regañan en la academia."],
			["Hacer que se detengan", "r", "Tu voz calma a todos.", "Nadie te escucha."],
			["Atraerlos a una trampa", "e", "Tu plan los desarma sin violencia.", "El plan se descubre."]]],
	["Una noche en la biblioteca", "En la sección prohibida encuentras un libro con páginas escritas con tu nombre.", [
			["Leerlo hasta el final", "e", "Descubres algo de tu pasado que nadie te había contado.", "El libro se cierra solo y te deja un dolor de cabeza."],
			["Llevarlo a un maestro", "s", "El maestro lo guarda y te agradece la honestidad.", "El maestro dice que no es nada importante... y lo esconde."],
			["Quemarlo", "m", "Con {MM} destruyes el libro y sientes alivio.", "El libro no se quema, y todos lo ven."]]],
	["La reliquia prohibida", "Detrás de una estantería encuentras un artefacto antiguo guardado donde no debería estar.", [
			["Tocarlo", "m", "El artefacto despierta algo en ti.", "El artefacto te quema y alguien te ve."],
			["Entregarlo a un maestro", "s", "Te felicitan por tu honestidad.", "Nadie te cree y sospechan de ti."],
			["Estudiarlo a escondidas", "e", "Descubres algo que casi nadie sabe.", "Te descubren y te castigan."]]],
]

const SEGUNDO_ANO_EXTRA := [
	["Monstruo en la práctica", "Una criatura mágica ataca a un grupo de alumnos durante una práctica.", [
			["Enfrentarla con tu magia", "m", "Con {MM} derrotas a la criatura y salvas al grupo.", "La criatura te supera y te tienen que rescatar."],
			["Guiar al grupo en retirada", "r", "Todos salen ilesos gracias a ti.", "El grupo se dispersa y hay heridos."],
			["Atraerla a una trampa", "e", "Tu plan funciona y los maestros toman nota.", "La trampa falla por poco."]]],
	["Práctica conjunta", "La escuela de {F2} invita a los alumnos de {ESC} a una práctica compartida.", [
			["Aceptar con entusiasmo", "r", "Aprendes técnicas nuevas y {F2} te presenta a sus amigos.", "Te sientes fuera de lugar."],
			["Probar sus métodos", "m", "Tu magia mejora con su estilo.", "Su estilo no encaja contigo."],
			["Competir con ellos", "s", "Ganas respeto por tu valentía.", "Pierdes delante de todos."]]],
	["Guardia de curación", "Un grupo de alumnos regresa herido de una práctica y la enfermería te pide ayuda.", [
			["Curar a los más graves", "r", "Salvas a los heridos y ganan confianza en ti.", "Tu ayuda llega tarde para uno de ellos."],
			["Coordinar al equipo", "e", "Todo funciona perfecto bajo tu dirección.", "El orden se pierde en medio del caos."],
			["Estabilizar a todos con tu magia", "m", "{MM} ayuda más de lo esperado.", "{MM} se vuelve inestable."]]],
	["Juego de guerra", "Las academias organizan una simulación táctica y tú comandas un equipo.", [
			["Atacar con velocidad", "m", "Arrasas con la línea enemiga.", "Caes en una emboscada."],
			["Armar una defensa perfecta", "e", "Tu estrategia gana el juego.", "Se rompe tu línea."],
			["Negociar una alianza", "r", "Una alianza inesperada te salva.", "La alianza te traiciona."]]],
]

## Historias que cuenta el mentor (Visionario) sobre su pasado
const HISTORIAS_MENTOR := ["Fui un pueblerino sin apellido y me burlaron durante años, hasta que un derrumbe me obligó a proteger una aldea entera.", "Perdí a mi equipo en una misión por confiar demasiado. Por eso hoy vigilo cada detalle.", "Era el peor alumno de mi generación. Entrené el doble que todos y aun así tardé diez años en ser reconocido.", "Nací noble y lo tuve todo, hasta que descubrí que un apellido no vale nada frente a un monstruo.", "Fui un rebelde expulsado de tres escuelas, hasta que un Visionario me dio una segunda oportunidad.", "Mi poder despertó tarde, cuando ya nadie creía en mí."]

## Giro de prestigio al nacer: [texto, peso]
const PRESTIGIO := [["Tu apellido tuvo un pasado glorioso, pero ya nadie lo recuerda", 20], ["El pueblo cree que estás destinado a algo grande", 20], ["Un pariente lejano esconde un secreto de linaje", 12], ["Creciste con mucho menos que los demás", 18], ["Un benefactor misterioso pagó tu educación", 18], ["Nada especial: una infancia tranquila", 12]]

const MALDICIONES := ["Maldición del Eco", "Maldición de la Sombra Pesada", "Maldición del Nombre Perdido", "Maldición del Hambre"]

## Lo que dicen algunos padres a un hijo con maldición
const PALABRAS_DURAS := ["Nos arruinaste la vida.", "Ojalá fueras como los otros niños.", "No me mires así, me das miedo."]

## Frases sueltas de cada personaje
const FRASES := {"amigo": ["Oye, juntos nos va a ir mejor.", "No te preocupes, yo te cubro.", "Creo que vamos a hacer cosas grandes.", "Siempre me haces reír, aunque no lo notes."], "amigo2": ["En mi escuela hacemos las cosas distinto, ya verás.", "Me da igual el color de tu uniforme, mientras seas buena gente.", "Cuando quieras, nos vemos en el mercado."], "rival": ["No pienso perder contra ti.", "Mírame bien: algún día seré mejor que tú.", "Qué casualidad, siempre estás en mi camino."], "mentor": ["Todo poder tiene un precio.", "Escucha más de lo que hablas.", "Un Visionario no nace, se hace."], "villano": ["Este mundo se pudre desde su base.", "No me estorbes y no saldrás herido.", "Yo también fui como tú alguna vez."]}

## Devuelve una tabla de escenas por su nombre
## El tercer año (del juego de texto)
const TERCER_ANO := [
	["Una misión de práctica", "Los maestros te envían a sellar una anomalía en la frontera: una grieta pequeña de la que salen chispas moradas.", [
			["Ir por tu cuenta", "e", "Cumples la misión sin ayuda y la grieta se cierra.", "La anomalía te supera y tienen que rescatarte."],
			["Ir con {F}", "r", "Con {F} a tu lado, todo sale perfecto.", "Discuten en pleno peligro y la grieta se ensancha."],
			["Usar tu magia al máximo", "m", "{MAG} brilla como nunca y sella la grieta de un golpe.", "{MAG} se descontrola y la grieta escupe más chispas."]]],
	["El día del Consejo", "Los Visionarios bajan a la frontera para revisar los muros, y alguien te pide opinar frente a todos.", [
			["Hablar con franqueza", "s", "Tus palabras impresionan a todo el Consejo.", "Tu franqueza ofende a alguien importante."],
			["Dejar que hable {F}", "r", "{F} brilla y tú ganas respeto por confiar en {OF}.", "A {F} le tiemblan las manos y todo se enreda."],
			["Mostrar tu poder", "m", "{MAG} llena la sala y nadie dice nada.", "{MAG} se descontrola y rompe una ventana de la torre."]]],
	["Un aliado en peligro", "{F} no vuelve de una patrulla y nadie sabe dónde está.", [
			["Buscarl{OF} por tu cuenta", "e", "L{OF} encuentras atrapad{OF} entre las rocas y l{OF} sacas a tiempo.", "Llegas tarde: otros l{OF} encontraron antes, aunque aprendes algo."],
			["Pedir ayuda a los Visionarios", "s", "Los Visionarios l{OF} rescatan gracias a tu aviso.", "Nadie te toma en serio hasta que es casi tarde."],
			["Rastrearl{OF} con tu magia", "m", "{MAG} te guía hasta {OF}.", "{MAG} se pierde en el viento de la montaña."]]],
	["La noche antes de volver", "Termina la misión en la frontera. Mañana vuelven a la academia, y luego llega el torneo. No puedes dormir.", [
			["Entrenar hasta el amanecer", "e", "Llegas con el cuerpo listo.", "Llegas sin fuerzas."],
			["Hablar con tus amigos junto al fuego", "r", "Te dan fuerzas para lo que viene.", "Terminan discutiendo por una tontería."],
			["Meditar en silencio", "m", "Tu magia se siente más clara que nunca.", "Tu mente no se calla."]]],
]

## Las 8 varas malditas: [nombre, poder, precio]
const VARAS_MALDITAS := [
	["Vara del Ojo Hueco", "muestra el punto débil de cualquier enemigo", "tus recuerdos pierden poco a poco su color"],
	["Vara de la Deuda", "convierte cada promesa en poder", "cada favor que recibes se cobra con intereses"],
	["Vara del Último Latido", "te da fuerza justo antes de caer", "cada victoria te cuesta algo de salud"],
	["Vara del Eco Hambriento", "repite tu magia dos veces", "tu voz suena cada vez menos humana"],
	["Vara de Cuervos", "convoca bandadas que ven por ti", "la gente empieza a temerte"],
	["Vara de la Niebla Blanca", "borra tu rastro y el de tus enemigos", "olvidas los nombres de quienes te rodean"],
	["Vara Espina", "hiere a quien te hiere", "te sangra la mano cada vez que la usas"],
	["Vara del Sueño Roto", "sueña las batallas antes de que ocurran", "casi no vuelves a dormir"],
]

## Sucesos de la vida que pasan entre capítulos: [texto, efecto]
const SUCESOS := [
	["Un maestro misterioso te enseña un truco en el patio y desaparece sin decir su nombre.", "truco"],
	["Tu familia pierde mucho dinero por una mala inversión. Les mandas lo poco que ahorras.", "dinero"],
	["Una enfermedad rara te deja semanas en cama. Te recuperas, pero todavía te cuesta respirar.", "enfermo"],
	["Un animal mágico, pequeño y de ojos brillantes, te sigue hasta tu cuarto y decide quedarse contigo.", "mascota"],
	["Un rumor falso sobre tu familia corre por la academia. Algunos dejan de hablarte.", "rumor"],
	["Un incendio destruye parte de tu casa, pero los vecinos ayudan a reconstruirla.", "incendio"],
	["Llega una carta de casa con un amuleto tejido a mano por tu familia.", "amuleto"],
	["Encuentras en el patio una moneda antigua de {REINO}. Nadie sabe cómo llegó ahí.", "moneda"],
]

func tabla(nombre: String) -> Array:
	match nombre:
		"TERCER_ANO": return TERCER_ANO
		"HOGAR": return HOGAR
		"PRIMER_ANO": return PRIMER_ANO
		"PRIMER_ANO_EXTRA": return PRIMER_ANO_EXTRA
		"SEGUNDO_ANO": return SEGUNDO_ANO
		"SEGUNDO_ANO_EXTRA": return SEGUNDO_ANO_EXTRA
	return []
