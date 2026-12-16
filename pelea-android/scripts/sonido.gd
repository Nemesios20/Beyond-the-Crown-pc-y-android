extends Node
## Efectos de sonido y música tipo consola antigua.
## MÚSICA: el juego toca los archivos que pongas en la carpeta "musica"
## (por ejemplo musica/bosque.mp3). Si no hay archivo para un momento, no suena nada.

const MR := 22050
var sonidos := {}
var jugadores: Array[AudioStreamPlayer] = []
var siguiente := 0

const CARPETA_MUSICA := "res://musica/"
const EXTENSIONES := ["ogg", "mp3", "wav"]

var musica_player: AudioStreamPlayer
var musica_actual := ""
var musica_cache := {}

func _ready() -> void:
	musica_player = AudioStreamPlayer.new()
	musica_player.volume_db = -15
	add_child(musica_player)
	musica_player.finished.connect(func(): if musica_actual != "": musica_player.play())
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8
		add_child(p)
		jugadores.append(p)
	_crear_sonidos()
	# todos los botones del juego suenan al tocarlos
	get_tree().node_added.connect(_al_crear_nodo)

func _al_crear_nodo(n: Node) -> void:
	if n is BaseButton:
		var b: BaseButton = n
		b.pressed.connect(func():
			var tx: String = b.text if b is Button else ""
			if tx.begins_with("Volver") or tx.begins_with("Salir") or tx.begins_with("Atrás") or tx.begins_with("Cerrar"):
				tocar("atras")
			elif tx == "<" or tx == ">":
				tocar("cursor")
			else:
				tocar("boton"))

## Todos los efectos se fabrican aquí con ondas sencillas (sin archivos)
func _crear_sonidos() -> void:
	# golpe: un "pum" grave que baja de tono más un chasquido de ruido
	sonidos["golpe"] = _crear(0.13, func(t, k): return (_ruido_suave(0.5) * pow(1.0 - k, 3.0) * 0.8 + sin(t * TAU * (160.0 - 110.0 * k)) * pow(1.0 - k, 2.0) * 0.9), 0.7)
	# golpe fuerte (remate de combo): más largo y grave, con eco
	sonidos["golpe_fuerte"] = _crear(0.3, func(t, k): return (_ruido_suave(0.35) * pow(1.0 - k, 2.5) * 0.9 + sin(t * TAU * (120.0 - 85.0 * k)) * pow(1.0 - k, 1.5) + _cuadrada(t, 70.0) * pow(1.0 - k, 4.0) * 0.3), 0.6)
	# aire: un zumbido de ruido que sube y baja (puño que corta el aire)
	sonidos["aire"] = _crear(0.1, func(t, k): return _ruido_suave(0.15 + k * 0.5) * sin(k * PI) * 0.5)
	# voltereta: un "fiuuu" de ruido que se abre
	sonidos["rueda"] = _crear(0.22, func(t, k): return _ruido_suave(0.08 + k * 0.4) * sin(k * PI) * 0.55 + _triangulo(t, 220.0 + 260.0 * k) * (1.0 - k) * 0.12)
	sonidos["magia"] = _crear(0.3, func(t, k): return (_cuadrada(t, 300.0 + 900.0 * k) * 0.25 + _triangulo(t, 600.0 + 1400.0 * k) * 0.25) * (1.0 - k) * (0.7 + 0.3 * sin(t * 90.0)))
	sonidos["salto"] = _crear(0.14, func(t, k): return _cuadrada(t, 220.0 + 520.0 * k) * (1.0 - k) * 0.3)
	sonidos["aterriza"] = _crear(0.08, func(t, k): return (_ruido_suave(0.3) * 0.4 + sin(t * TAU * 90.0) * 0.6) * pow(1.0 - k, 2.0), 0.9)
	sonidos["ko"] = _crear(0.45, func(t, k): return _cuadrada(t, 420.0 - 340.0 * k) * (1.0 - k) * 0.4 + _ruido_suave(0.2) * pow(1.0 - k, 3.0) * 0.3)
	sonidos["dano"] = _crear(0.2, func(t, k): return _cuadrada(t, 200.0 - 110.0 * k) * (1.0 - k) * 0.45 + _ruido_suave(0.4) * 0.25 * (1.0 - k))
	sonidos["poder"] = _crear(0.9, func(t, k): return (_cuadrada(t, [262, 330, 392, 523, 659, 784][int(k * 6) % 6]) * 0.25 + _triangulo(t, [523, 659, 784, 1046, 1318, 1568][int(k * 6) % 6]) * 0.2) * (1.0 - k * 0.7))
	sonidos["texto"] = _crear(0.025, func(t, k): return _triangulo(t, 700.0) * (1.0 - k) * 0.3)
	# botones del menú
	sonidos["boton"] = _crear(0.08, func(t, k): return (_cuadrada(t, 660.0) if k < 0.4 else _cuadrada(t, 990.0)) * (1.0 - k) * 0.28)
	sonidos["atras"] = _crear(0.09, func(t, k): return (_cuadrada(t, 660.0) if k < 0.4 else _cuadrada(t, 440.0)) * (1.0 - k) * 0.28)
	sonidos["cursor"] = _crear(0.04, func(t, k): return _triangulo(t, 880.0) * (1.0 - k) * 0.4)
	sonidos["pausa"] = _crear(0.22, func(t, k): return _cuadrada(t, [784, 523, 784, 1046][int(k * 4) % 4]) * (1.0 - k * 0.5) * 0.25)
	# cajas que se rompen: crujido de ruido con chasquidos
	sonidos["romper"] = _crear(0.3, func(t, k): return _ruido_suave(0.7) * pow(1.0 - k, 2.0) * (0.6 + 0.4 * float(int(t * 60.0) % 2)) * 0.8 + sin(t * TAU * 110.0) * pow(1.0 - k, 4.0) * 0.5, 0.7)
	# recoger: comida (notas que suben) y cristal (campanita brillante)
	sonidos["vida"] = _crear(0.3, func(t, k): return _triangulo(t, [523, 659, 784, 1046][int(k * 4) % 4]) * (1.0 - k * 0.6) * 0.45)
	sonidos["cristal"] = _crear(0.4, func(t, k): return (sin(t * TAU * 1568.0) * 0.4 + sin(t * TAU * 2093.0) * 0.25) * pow(1.0 - k, 2.0) + _triangulo(t, 1046.0 if k < 0.25 else 1318.0) * (1.0 - k) * 0.2)
	# golpe a un jefe que no recibe daño: un "clinc" metálico
	sonidos["inmune"] = _crear(0.25, func(t, k): return (sin(t * TAU * 1200.0) * 0.5 + sin(t * TAU * 1730.0) * 0.35) * pow(1.0 - k, 3.0))
	# aparece un jefe: dos notas graves de alarma
	sonidos["alarma"] = _crear(0.8, func(t, k): return _cuadrada(t, 110.0 if fmod(k * 4.0, 2.0) < 1.0 else 98.0) * (1.0 - k * 0.6) * 0.35 + _ruido_suave(0.1) * 0.15 * (1.0 - k))
	# --- efectos de las cinemáticas ---
	# campana de alarma: notas metálicas con armónicos que se apagan despacio
	sonidos["campana"] = _crear(3.2, func(t, k): return (sin(t * TAU * 523.0) * 0.45 + sin(t * TAU * 1307.0) * 0.25 + sin(t * TAU * 2093.0) * 0.12) * pow(1.0 - fmod(t, 0.8) / 0.8, 1.6) * (1.0 - k * 0.5))
	# gota: un "plic" que sube
	sonidos["gota"] = _crear(0.18, func(t, k): return sin(t * TAU * (600.0 + 1400.0 * k)) * pow(1.0 - k, 2.0) * 0.6)
	# sello que se rompe: crujido de cristal y un golpe grave
	sonidos["sello"] = _crear(0.9, func(t, k): return _ruido_suave(0.8) * pow(1.0 - k, 3.0) * 0.6 * (1.0 if int(t * 40.0) % 3 != 0 else 0.3) + sin(t * TAU * (90.0 - 40.0 * k)) * pow(1.0 - k, 1.5) * 0.7, 0.8)
	# v0.7.10 · ataques de los jefes
	# página: un "fsss" de papel
	sonidos["pagina"] = _crear(0.16, func(t, k): return _ruido_suave(0.3 + k * 0.6) * sin(k * PI) * 0.45)
	# moneda: un "tin" metálico que sube
	sonidos["moneda"] = _crear(0.2, func(t, k): return (sin(t * TAU * 1568.0) * 0.4 + sin(t * TAU * 2637.0) * 0.2) * pow(1.0 - k, 2.0))
	# hielo: crujido agudo que se rompe
	sonidos["hielo"] = _crear(0.4, func(t, k): return _ruido_suave(0.95) * pow(1.0 - k, 2.5) * 0.4 * (1.0 if int(t * 60.0) % 2 == 0 else 0.4) + sin(t * TAU * (2200.0 - 900.0 * k)) * pow(1.0 - k, 3.0) * 0.25)
	# viento: escobas y nubes
	sonidos["viento"] = _crear(3.0, func(t, k): return _ruido_suave(0.05 + 0.08 * sin(k * PI * 3.0)) * sin(k * PI) * 0.7)
	# retumbo: algo enorme aparece
	sonidos["retumbo"] = _crear(2.4, func(t, k): return (sin(t * TAU * 48.0) * 0.6 + _ruido_suave(0.03) * 0.8) * sin(min(k * 6.0, 1.0) * PI * 0.5) * pow(1.0 - k, 1.2), 0.9)
	# latido: dos golpes graves, como un corazón
	sonidos["latido"] = _crear(0.9, func(t, k): return sin(t * TAU * 55.0) * (pow(max(0.0, 1.0 - abs(k - 0.08) * 12.0), 2.0) + pow(max(0.0, 1.0 - abs(k - 0.3) * 12.0), 2.0)) * 0.9)
	# coro: un acorde que crece (el juramento)
	sonidos["coro"] = _crear(3.5, func(t, k): return (_triangulo(t, 262.0) + _triangulo(t, 330.0) * 0.8 + _triangulo(t, 392.0) * 0.7 + sin(t * TAU * 523.0) * 0.4) * 0.16 * sin(k * PI) * (0.9 + 0.1 * sin(t * 30.0)))
	# cadenas: chasquidos metálicos seguidos
	sonidos["cadenas"] = _crear(1.4, func(t, k): return (sin(t * TAU * 1900.0) * 0.4 + _ruido_suave(0.9) * 0.3) * pow(1.0 - fmod(k * 6.0, 1.0), 4.0) * (1.0 - k))
	sonidos["logro"] = _crear(0.6, func(t, k): return (_cuadrada(t, [523, 659, 784, 1046, 1046][int(k * 5) % 5]) * 0.22 + _triangulo(t, [1046, 1318, 1568, 2093, 2093][int(k * 5) % 5]) * 0.18) * (1.0 if k < 0.8 else (1.0 - k) * 5.0))

var _ultimo_ruido := 0.0
## Ruido "suave": filtrado para que suene menos áspero (0 = muy grave, 1 = áspero)
func _ruido_suave(brillo: float) -> float:
	_ultimo_ruido = lerpf(_ultimo_ruido, _ruido(), clamp(brillo, 0.02, 1.0))
	return _ultimo_ruido * (1.0 + (1.0 - brillo) * 1.5)

func _triangulo(t: float, f: float) -> float:
	var x := fmod(t * f, 1.0)
	return 4.0 * x - 1.0 if x < 0.5 else 3.0 - 4.0 * x

func _ruido() -> float:
	return randf() * 2.0 - 1.0

func _cuadrada(t: float, f: float) -> float:
	return 1.0 if fmod(t * f, 1.0) < 0.5 else -1.0

func _crear(dur: float, f: Callable, ganancia: float = 1.0) -> AudioStreamWAV:
	var n := int(MR * dur)
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var t := float(i) / MR
		var v: float = clamp(f.call(t, float(i) / n) * ganancia, -1.0, 1.0)
		bytes.encode_s16(i * 2, int(v * 20000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MR
	s.data = bytes
	return s

## Toca un efecto varias veces seguidas (una campana que no para, viento que sigue soplando…)
## 0.9.5 · sonidos de ambiente que se cortan al pasar de escena o de línea (campanas, viento...)
const LARGOS := ["campana", "viento", "retumbo", "coro", "latido", "cadenas", "lluvia", "alarma", "sello"]
var _generacion := 0
var _sonando := {}   # jugador -> nombre del sonido

func repetir(nombre: String, veces: int, cada: float, tono: float = 1.0) -> void:
	var gen := _generacion
	for k in veces:
		if gen != _generacion:
			return   # se pasó la escena: no sigue sonando
		tocar(nombre, tono)
		if k < veces - 1:
			await get_tree().create_timer(cada).timeout

## Para los sonidos de ambiente que siguen sonando y cancela sus repeticiones pendientes
func cortar() -> void:
	_generacion += 1
	for p in _sonando.keys():
		if is_instance_valid(p) and p.playing and _sonando[p] in LARGOS:
			p.stop()
	_sonando.clear()

func tocar(nombre: String, tono: float = 1.0) -> void:
	if not sonidos.has(nombre) or Juego.prueba:
		return
	var p := jugadores[siguiente]
	siguiente = (siguiente + 1) % jugadores.size()
	p.stream = sonidos[nombre]
	p.pitch_scale = tono
	p.play()
	_sonando[p] = nombre

# ---------------------------------------------------------
# Música
# ---------------------------------------------------------
func musica_activa() -> bool:
	return Juego.datos.get("musica", true) and not Juego.prueba

## Toca la canción de un momento del juego (titulo, bosque, torneo, ruinas, jefe, final, caida)
func musica(nombre: String) -> void:
	if not musica_activa():
		return
	if nombre == musica_actual and musica_player.playing:
		return
	var st := _cancion(nombre)
	if st == null:
		# si no hay canción de jefe o de caída, sigue sonando la de la etapa
		if not nombre in ["jefe", "caida"]:
			parar_musica()
		return
	musica_actual = nombre
	musica_player.stream = st
	musica_player.play()

func parar_musica() -> void:
	musica_actual = ""
	musica_player.stop()

## Busca tu archivo en la carpeta musica; si no está, devuelve null (silencio)
func _cancion(nombre: String) -> AudioStream:
	for ext in EXTENSIONES:
		var ruta: String = CARPETA_MUSICA + nombre + "." + ext
		if ResourceLoader.exists(ruta):
			var st = load(ruta)
			if st is AudioStreamOggVorbis or st is AudioStreamMP3:
				st.loop = true
			return st
	return null
