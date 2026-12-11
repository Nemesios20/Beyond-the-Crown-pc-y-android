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
const MOTIVOS := ["recuperar una reliquia que le robaron a su reino", "vengar una invasión de hace cien años",
	"cobrar una deuda de sangre con tu reino", "llevarse las Magic Canes a su propio reino"]
const PUESTOS := ["Gran Custodio de las 15 Varas", "Alto Juez de las Academias", "Comisario de Contención",
	"Soberano de Estrategia", "Rector de Sanación", "Inquisidor del Linaje", "Maestro de Pruebas de Ascenso", "Vigía de Fronteras"]

# Aspecto (los mismos del juego de texto)
const PELOS := [["Negro", "#2b2b3a"], ["Rojo", "#d1453b"], ["Plateado", "#b8bfd0"], ["Castaño", "#7a4b2a"],
	["Rubio", "#e2b93b"], ["Azul oscuro", "#2a4fb0"], ["Rosa", "#ec6aa8"]]
const PEINADOS := ["Corto", "Largo", "Coleta", "Puntas"]
const OJOS := [["Verdes", "#1fa86b"], ["Dorados", "#e0a020"], ["Azules", "#3a7ee0"], ["Marrones", "#6b3d1f"],
	["Grises", "#8a93a6"], ["Violetas", "#9a4fd8"]]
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
