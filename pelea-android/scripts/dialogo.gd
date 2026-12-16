extends Control
## Caja de diálogo con retratos, texto que se escribe solo y opciones.

signal terminado
## Una opción de pelea pide una pelea corta; al terminarla se llama a tras_pelea()
signal pelea_pedida(datos: Dictionary, efecto: String)
signal cine_pedida(nombre: String)  # una línea que es una cinemática (por ejemplo, la Magic Cane)

const Historia := preload("res://scripts/historia.gd")
const EscenaAnimada := preload("res://scripts/escena_animada.gd")
var escena = null  # escena animada (si alguna línea trae acciones)

var lineas: Array = []
var i := -1
var escribiendo := false
var visibles := 0.0
var retrato_izq: TextureRect
var expr_actual := ""
var cara_estado := ""
var t_cara := 0.0
var retrato_der: TextureRect
var caja: PanelContainer
var nombre_lbl: Label
var texto_lbl: Label
var opciones_box: VBoxContainer
var aviso: Label
var esperando_opcion := false
var en_pelea := false
var t_auto := 0.0

const MAX_LETRAS := 190  # una página de diálogo cabe en 4 líneas

## Parte un texto largo en páginas, cortando al final de una frase
static func paginar(t: String) -> Array:
	if t.length() <= MAX_LETRAS:
		return [t]
	var paginas: Array = []
	var resto := t
	while resto.length() > MAX_LETRAS:
		var corte := -1
		for sep in [". ", "? ", "! ", ": ", "; ", ", ", " "]:
			var k := resto.rfind(sep, MAX_LETRAS)
			if k > MAX_LETRAS * 0.4:
				corte = k + sep.length()
				break
		if corte < 0:
			corte = MAX_LETRAS
		paginas.append(resto.substr(0, corte).strip_edges())
		resto = resto.substr(corte).strip_edges()
	if resto != "":
		paginas.append(resto)
	return paginas

static func paginar_lineas(l: Array) -> Array:
	var out: Array = []
	for x in l:
		var pags := paginar(x["t"])
		if pags.is_empty() or x.has("cine"):
			out.append(x)
			continue
		for k in pags.size():
			var nueva: Dictionary = x.duplicate()
			nueva["t"] = pags[k]
			if k < pags.size() - 1:
				nueva["op"] = []  # las opciones van en la última página
			if k > 0:
				nueva["acc"] = []  # las acciones van solo en la primera página
			out.append(nueva)
	return out

func configurar(l: Array, etapa_fondo: int = -1) -> void:
	lineas = paginar_lineas(l)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var animada := lineas.any(func(x): return not x.get("acc", []).is_empty())
	if animada:
		escena = EscenaAnimada.new()
		escena.configurar(max(etapa_fondo, 0))
		add_child(escena)
	elif etapa_fondo >= 0:
		var fo = preload("res://scripts/fondo.gd").new()
		fo.etapa = etapa_fondo
		fo.scale = Vector2(2, 2)
		add_child(fo)
	var velo := ColorRect.new()
	velo.color = Color(0.03, 0.02, 0.06, 0.0 if animada else (0.55 if etapa_fondo >= 0 else 0.6))
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(velo)
	retrato_izq = _retrato(true)
	retrato_der = _retrato(false)
	# La caja va pegada abajo y, si el texto es largo, crece HACIA ARRIBA
	caja = PanelContainer.new()
	caja.anchor_left = 0; caja.anchor_right = 1
	caja.anchor_top = 1; caja.anchor_bottom = 1
	caja.offset_left = 14
	caja.offset_right = -14
	caja.offset_bottom = -8
	caja.offset_top = -8 - 96
	caja.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#140f24ee")
	sb.border_color = Color("#e8d9a8")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 6
	sb.content_margin_bottom = 18
	caja.add_theme_stylebox_override("panel", sb)
	add_child(caja)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(vb)
	nombre_lbl = Label.new()
	nombre_lbl.add_theme_font_size_override("font_size", 16)
	vb.add_child(nombre_lbl)
	texto_lbl = Label.new()
	texto_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_lbl.add_theme_font_size_override("font_size", 15)
	texto_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(texto_lbl)
	aviso = Label.new()
	aviso.text = "Toca para seguir >>"
	aviso.add_theme_font_size_override("font_size", 12)
	aviso.add_theme_color_override("font_color", Color("#e8d9a8"))
	aviso.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	aviso.position = Vector2(-150, -28)
	aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(aviso)
	aviso.anchor_left = 1; aviso.anchor_top = 1; aviso.anchor_right = 1; aviso.anchor_bottom = 1
	aviso.offset_left = -150; aviso.offset_top = -27; aviso.offset_right = -26; aviso.offset_bottom = -11
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	opciones_box = VBoxContainer.new()
	opciones_box.add_theme_constant_override("separation", 8)
	opciones_box.set_anchors_preset(Control.PRESET_CENTER)
	opciones_box.anchor_left = 0.5; opciones_box.anchor_right = 0.5; opciones_box.anchor_top = 0.0; opciones_box.anchor_bottom = 0.0
	opciones_box.offset_left = -200; opciones_box.offset_right = 200; opciones_box.offset_top = 52
	add_child(opciones_box)
	var saltar := Button.new()
	saltar.text = "Saltar >>"
	saltar.anchor_left = 1; saltar.anchor_right = 1
	saltar.offset_left = -120; saltar.offset_right = -10; saltar.offset_top = 8; saltar.offset_bottom = 44
	saltar.pressed.connect(_saltar)
	add_child(saltar)
	# 0.9.5 · la caja de texto, los retratos y los botones van por encima de las cadenas de la escena
	for hijo in get_children():
		if hijo != escena and hijo is Control and hijo != velo:
			(hijo as Control).z_index = 2
	_siguiente()

func _retrato(izq: bool) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.anchor_top = 1; tr.anchor_bottom = 1
	if izq:
		tr.anchor_left = 0; tr.anchor_right = 0
		tr.offset_left = 18; tr.offset_right = 18 + 168
	else:
		tr.anchor_left = 1; tr.anchor_right = 1
		tr.offset_left = -186; tr.offset_right = -18
		tr.flip_h = true
	tr.offset_top = -118 - 168; tr.offset_bottom = -118
	add_child(tr)
	return tr

## Datos de quien habla: [nombre, color, retrato, a la izquierda]
## Expresión de una línea: la que diga la línea ("e") o una que se adivina por el texto
func _expresion(l: Dictionary) -> String:
	if l.has("e"):
		return l["e"]
	var q: String = l.get("q", "")
	var tx: String = l.get("t", "").to_lower()
	var malo: bool = q == "villano" or q == "rival"
	if tx.contains("jaja") or tx.contains("gracias") or tx.contains("bien hecho") or tx.contains("felicidades"):
		return "feliz"
	if tx.contains("¿") and tx.contains("¡") or tx.contains("?!") or tx.contains("qué es eso") or tx.contains("cómo es posible"):
		return "sorpresa"
	if tx.begins_with("...") or tx.contains("lo siento") or tx.contains("perdón") or tx.contains("perdóname") or tx.contains("no pude"):
		return "triste"
	if malo:
		return "enfado"
	if tx.contains("¡"):
		return "feliz"
	return ""

func _hablante(q: String, cara: Dictionary = {}) -> Array:
	var h: Dictionary = Juego.heroe
	match q:
		"narrador":
			return ["", Color("#e8d9a8"), null, true]
		"caballo":
			return ["La voz del caballo", Color("#b49cff"), Arte.caballo(), true]
		"heroe":
			var e: Dictionary = Mundo.ESCUELAS.get(h.get("escuela", ""), {"color": Color("#c8c0d8"), "claro": Color.WHITE})
			var ex := {}
			if h.get("vara", -1) >= 0:
				ex["insignia"] = Color(Mundo.VARAS[h["vara"]][6])
			# 0.8.5 · de incógnito: capa de viaje y sin la insignia de la vara
			if Juego.partida.get("incognito", false):
				ex.erase("insignia")
				ex["viajero"] = true
			ex.merge(cara, true)
			return [h["nombre"], e["claro"], Arte.retrato(h, e["color"], e["claro"], ex), false]
		"villano":
			var v: Dictionary = h["villano"]
			return [v["nombre"], Color("#ff6080"), Arte.retrato(v, Color("#2a2030"), Color("#c02848"), {"capa": Color("#4a1030"), "enfadado": true}.merged(cara, true)), true]
		"garran":
			# la primera mano del villano
			return ["Garran · La Mano Derecha", Color("#c080ff"), Arte.primer_plano(Arte.mano1("quieto", 0, Juego.partida.get("garran_abismo", false)), 30), true]
		"sorel":
			# la segunda mano del villano, con su propio dibujo; con la máscara rota cuando ya la venciste
			return ["Sorel · La Mano Izquierda", Color("#d0a0ff"), Arte.primer_plano(Arte.sorel("quieto", 0, false, Juego.partida.get("sorel_sin_velo", false)), 26), true]
		"final":
			# el villano verdadero, ya sin capucha
			var tf: Dictionary = h.get("traidor", {})
			return ["%s · %s" % [tf.get("nombre", ""), tf.get("puesto", "")], Color("#d080ff"), Arte.primer_plano(Arte.villano_final("quieto", 0, Juego.partida.get("final_1", false)), 30), true]
		"guardia":
			# 0.8.5 · el guardia del paso de la frontera, con el color de la bandera de su reino
			var rg: String = h.get("villano", {}).get("reino", "")
			var bc: Array = Mundo.INFO_REINOS.get(rg, {}).get("bandera", ["#3a3a44", "#c8c8d0", "#888888"])
			if not Juego.partida.has("guardia_ap"):
				Juego.partida["guardia_ap"] = Juego.apariencia_al_azar()
			return ["Guardia de " + rg, Color(bc[1]), Arte.retrato_guardia(Juego.partida["guardia_ap"], rg), true]
		"traidor":
			# el villano verdadero: capucha y ojos rojos; nadie le ve la cara hasta el final
			var tr: Dictionary = h.get("traidor", {})
			return ["El encapuchado", Color("#c080ff"), Arte.retrato(tr, Color("#2a1838"), Color("#8040c0"), {"capucha": Color("#241430"), "mascara": Color("#140c18")}.merged(cara, true)), true]
	var p: Dictionary = h.get(q, {})
	var esc: Dictionary = Mundo.ESCUELAS.get(p.get("escuela", "E"), Mundo.ESCUELAS["E"])
	var ex2 := {}
	if q == "rival":
		ex2["enfadado"] = true
	if q in ["mentor", "defensor", "visitante"]:
		ex2["insignia"] = Color("#ffd700")
	if Juego.partida.get("incognito", false) and q in ["mentor", "amigo2", "rival"]:
		ex2.erase("insignia")
		ex2["viajero"] = true
	ex2.merge(cara, true)
	var titulo: String = p.get("nombre", "?")
	if q == "mentor":
		titulo += " · Visionario Divino"
	elif q in ["defensor", "visitante"]:
		titulo += " · " + str(p.get("puesto", "Visionario Divino"))
	else:
		titulo += " · " + esc["corto"]
	return [titulo, esc["claro"], Arte.retrato(p, esc["color"], esc["claro"], ex2), true]

## Efectos de sonido según lo que cuenta la línea (campanas, truenos, puertas…)
func _sonido_de_linea(t: String) -> void:
	if "campana" in t:
		Sonido.repetir("campana", 2, 2.8)
	elif "cadena" in t:
		Sonido.tocar("cadenas", 1.0)
	elif "tiembla" in t or "temblor" in t or "estruendo" in t or "explota" in t:
		Sonido.tocar("retumbo", 1.0)
	elif "viento" in t:
		Sonido.repetir("viento", 2, 2.5)
	elif "sangre" in t and "gota" in t:
		Sonido.tocar("gota", 1.0)

func _siguiente() -> void:
	Sonido.cortar()
	i += 1
	if i >= lineas.size():
		terminado.emit()
		queue_free()
		return
	var l: Dictionary = lineas[i]
	if l.has("cine"):
		# el diálogo se esconde, se ve la cinemática y luego sigue
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
		cine_pedida.emit(l["cine"])
		return
	expr_actual = _expresion(l)
	cara_estado = ""
	var hb := _hablante(l["q"], {"expr": expr_actual} if expr_actual != "" else {})
	nombre_lbl.text = hb[0]
	nombre_lbl.visible = hb[0] != ""
	nombre_lbl.add_theme_color_override("font_color", hb[1])
	texto_lbl.text = l["t"]
	_sonido_de_linea(str(l["t"]).to_lower())
	texto_lbl.add_theme_color_override("font_color", Color("#f4eedd") if l["q"] != "narrador" else Color("#d8cfee"))
	retrato_izq.texture = hb[2] if hb[3] else null
	retrato_der.texture = hb[2] if not hb[3] else null
	if l["q"] != "heroe" and l["q"] != "narrador":
		# deja al héroe en gris a la derecha para que se vea la conversación
		var hh := _hablante("heroe")
		retrato_der.texture = hh[2]
		retrato_der.modulate = Color(0.45, 0.45, 0.55)
		retrato_izq.modulate = Color.WHITE
	else:
		retrato_der.modulate = Color.WHITE
	if escena != null:
		# en la escena animada se ven los personajes: los retratos sobran
		retrato_izq.texture = null
		retrato_der.texture = null
		escena.ejecutar(l.get("acc", []))
		escena.hablar(l["q"], expr_actual)
	texto_lbl.visible_characters = 0
	visibles = 0
	escribiendo = true
	esperando_opcion = false
	for c in opciones_box.get_children():
		c.queue_free()
	aviso.visible = false

## Las caras parpadean, mueven la boca mientras hablan y dan saltitos
func _animar_caras(delta: float) -> void:
	t_cara += delta
	if i < 0 or i >= lineas.size() or escena != null:
		return
	var l: Dictionary = lineas[i]
	if not l.has("q") or l["q"] == "narrador" or l["q"] == "caballo":
		return
	var parpadea: bool = fmod(t_cara, 3.2) < 0.13
	var habla: bool = escribiendo and int(t_cara * 9.0) % 2 == 0
	var estado := "%s%s" % ["c" if parpadea else "", "h" if habla else ""]
	if estado != cara_estado:
		cara_estado = estado
		var cara := {}
		if expr_actual != "":
			cara["expr"] = expr_actual
		if parpadea:
			cara["cerrados"] = true
		if habla:
			cara["habla"] = true
		var hb := _hablante(l["q"], cara)
		if hb[3]:
			retrato_izq.texture = hb[2]
		else:
			retrato_der.texture = hb[2]
		if l["q"] != "heroe":
			# el héroe que escucha también parpadea (un poco desfasado)
			var oye: bool = fmod(t_cara + 1.4, 3.2) < 0.13
			retrato_der.texture = _hablante("heroe", {"cerrados": true} if oye else {})[2]

## Los retratos se apoyan siempre encima de la caja, aunque ésta crezca
func _ajustar_retratos() -> void:
	var tope := caja.position.y - size.y  # borde de arriba de la caja (negativo)
	var alto: float = clamp(caja.position.y - 56, 60, 168)
	for tr in [retrato_izq, retrato_der]:
		tr.offset_bottom = tope
		tr.offset_top = tope - alto
		if tr == retrato_izq:
			tr.offset_right = tr.offset_left + alto
		else:
			tr.offset_left = tr.offset_right - alto
		# saltito de quien habla y respiración suave de todos
		var habla_aqui: bool = escribiendo and tr.modulate == Color.WHITE and tr.texture != null
		var dy: float = sin(t_cara * 2.0 + (0.0 if tr == retrato_izq else 1.7)) * 1.5
		if habla_aqui:
			dy -= abs(sin(t_cara * 11.0)) * 3.0
		tr.offset_top += dy
		tr.offset_bottom += dy

func _process(delta: float) -> void:
	if caja != null:
		_ajustar_retratos()
		_animar_caras(delta)
	if i < 0 or i >= lineas.size() or en_pelea:
		return
	if escribiendo:
		var antes := int(visibles)
		visibles += delta * 55.0
		texto_lbl.visible_characters = int(visibles)
		if int(visibles) != antes and int(visibles) % 3 == 0:
			Sonido.tocar("texto")
		if visibles >= texto_lbl.text.length():
			_fin_escritura()
	if Juego.prueba:
		t_auto += delta
		if t_auto > 0.05:
			t_auto = 0
			if esperando_opcion:
				var op: Array = lineas[i]["op"]
				# 0.9.1 · para probar la oferta del villano en la cima, a veces se fuerza que la acepte
				if OS.get_environment("PRUEBA_OFERTA") == "1" and op.any(func(o): return o[1] == "unirse_cima"):
					_elegir("unirse_cima")
					return
				# la prueba prefiere las opciones de pelea, para probarlas más
				var de_pelea := op.filter(func(o): return not Historia.pelea_de(o[1]).is_empty())
				if not de_pelea.is_empty() and randf() < 0.7:
					_elegir(de_pelea[randi() % de_pelea.size()][1])
				else:
					_elegir(op[randi() % op.size()][1])
			else:
				_tocar()

func _fin_escritura() -> void:
	escribiendo = false
	texto_lbl.visible_characters = -1
	var op: Array = lineas[i].get("op", [])
	if op.is_empty():
		aviso.visible = true
		return
	esperando_opcion = true
	for o in op:
		var b := Button.new()
		b.text = o[0]
		b.custom_minimum_size = Vector2(0, 40)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var ef: String = o[1]
		if not Historia.pelea_de(ef).is_empty():
			# las opciones de pelea se ven en rojo
			b.text = "[PELEA] " + o[0]
			b.add_theme_color_override("font_color", Color("#ff9d8a"))
		b.pressed.connect(func(): _elegir(ef))
		opciones_box.add_child(b)

func _elegir(efecto: String) -> void:
	if Juego.prueba:
		Sonido.tocar("boton")
	var pel := Historia.pelea_de(efecto)
	if not pel.is_empty():
		esperando_opcion = false
		en_pelea = true
		for c in opciones_box.get_children():
			c.queue_free()
		pelea_pedida.emit(pel, efecto)
		return
	_respuesta(Historia.aplicar(efecto))

## Vuelve de la pelea corta: si ganaste sale lo bueno, si perdiste lo malo
func tras_pelea(efecto: String, gano: bool) -> void:
	en_pelea = false
	_respuesta(Historia.aplicar(efecto, 1 if gano else 0))

func _respuesta(resp: String) -> void:
	if Juego.partida.get("reiniciar", false):
		# "Empezar otra vida": el resto de la escena ya no pasa, la vida nueva empieza aquí
		lineas.resize(i + 1)
	if resp != "":
		var pags := paginar(resp)
		for k in pags.size():
			lineas.insert(i + 1 + k, {"q": "narrador", "t": pags[k], "op": []})
	_siguiente()

func _tocar() -> void:
	if escribiendo:
		_fin_escritura()
	elif not esperando_opcion:
		_siguiente()

func _gui_input(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		_tocar()
		accept_event()

func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("golpe") or ev.is_action_pressed("salto"):
		_tocar()
		get_viewport().set_input_as_handled()

func _saltar() -> void:
	# Salta el texto hasta la siguiente pregunta: las decisiones las tomas tú
	if en_pelea:
		return
	if esperando_opcion:
		return
	var j := i + 1
	while j < lineas.size() and lineas[j].get("op", []).is_empty():
		j += 1
	if j >= lineas.size():
		terminado.emit()
		queue_free()
		return
	i = j - 1
	_siguiente()
	_fin_escritura()

## Vuelve de una cinemática y sigue con la línea siguiente
func tras_cine() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	_siguiente()
