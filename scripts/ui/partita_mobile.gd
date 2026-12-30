extends "res://scripts/ui/partita.gd"
## Riusa motore, salvataggi, rete ed eventi della vista desktop.
## La scelta resta visibile mentre si consultano le tre aree del tavolo.

var corpo: BoxContainer
var pagine: Array[ScrollContainer] = []
var schede: Array[Button] = []
var area_squadre: VBoxContainer
var dettagli: ColorRect
var pagina := 0
var prossimo := -1


func _costruisci() -> void:
	var dist := MarginContainer.new()
	dist.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["top", "bottom", "left", "right"]:
		dist.add_theme_constant_override("margin_" + lato, 10)
	add_child(dist)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	dist.add_child(root)
	var barra := HBoxContainer.new()
	root.add_child(barra)
	barra_giorno = UI.etichetta("", 25, UI.OCRA, true)
	barra_giorno.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra_giorno.clip_text = true
	barra.add_child(barra_giorno)
	var reg := UI.bottone(Lingua.t("Regole"))
	reg.pressed.connect(_mostra_regole)
	barra.add_child(reg)
	var menu := UI.bottone(Lingua.t("Menu"))
	menu.pressed.connect(_torna_menu)
	barra.add_child(menu)
	box_risorse = HBoxContainer.new()
	box_risorse.alignment = BoxContainer.ALIGNMENT_CENTER
	box_risorse.add_theme_constant_override("separation", 14)
	root.add_child(box_risorse)
	corpo = BoxContainer.new()
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 12)
	root.add_child(corpo)
	var tavolo := VBoxContainer.new()
	tavolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tavolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tavolo.add_theme_constant_override("separation", 9)
	corpo.add_child(tavolo)
	var navigazione := HBoxContainer.new()
	tavolo.add_child(navigazione)
	var nomi := ["Tribù", "Campo", "Notte e diario"]
	for k in nomi.size():
		var b := UI.bottone(Lingua.t(nomi[k]), 23)
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_apri.bind(k))
		navigazione.add_child(b)
		schede.append(b)
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tavolo.add_child(sc)
		pagine.append(sc)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 12)
		sc.add_child(v)
	area_squadre = pagine[0].get_child(0)
	col_sx = pagine[1].get_child(0)
	col_dx = pagine[2].get_child(0)
	_apri(0)
	pannello_scelta = UI.pannello(Color("301e14"), UI.OCRA)
	pannello_scelta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pannello_scelta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_child(pannello_scelta)
	scelta_scroll = ScrollContainer.new()
	scelta_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pannello_scelta.add_child(scelta_scroll)
	var voci := VBoxContainer.new()
	voci.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voci.add_theme_constant_override("separation", 8)
	scelta_scroll.add_child(voci)
	stato_online = _testo("", 22, UI.CENERE)
	stato_online.visible = config.has("online")
	scelta_titolo = _testo("", 28, UI.OCRA)
	scelta_testo = _testo("", 23, UI.PERGAMENA)
	for l in [stato_online, scelta_titolo, scelta_testo]:
		voci.add_child(l)
	scelta_opzioni = VBoxContainer.new()
	scelta_opzioni.add_theme_constant_override("separation", 10)
	voci.add_child(scelta_opzioni)
	overlay_dadi = CenterContainer.new()
	overlay_dadi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_dadi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay_dadi)
	resized.connect(_orienta)
	_orienta()


func _orienta() -> void:
	corpo.vertical = size.x < 1040
	pannello_scelta.size_flags_stretch_ratio = 0.88 if corpo.vertical else 1.0


func _apri(k: int) -> void:
	pagina = k
	for j in pagine.size():
		pagine[j].visible = j == k
		schede[j].set_pressed_no_signal(j == k)
		schede[j].add_theme_color_override("font_color", UI.OCRA if j == k else UI.PERGAMENA)


func _testo(s: String, px := 23, colore := UI.PERGAMENA) -> Label:
	var l := UI.etichetta(s, px, colore, px >= 25)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _aggiorna() -> void:
	_da_aggiornare = false
	if motore == null:
		return
	var fase := Lingua.t("notte") if motore.fase == "notte" else Lingua.t("si esplora")
	barra_giorno.text = Lingua.t("Giorno %d — %s") % [motore.giorno, fase]
	_svuota(box_risorse)
	for r in ["cibo", "legno", "pietra"]:
		box_risorse.add_child(UI.contatore(UI.icona(r), motore.risorse[r], 27, Dati.RISORSE[r]))
	box_risorse.add_child(UI.immagine(UI.attrezzo_tex("teschio"), 36, 36))
	box_risorse.add_child(UI.etichetta("%d/5" % motore.teschi, 23, UI.PERGAMENA, true))
	var murale := HBoxContainer.new()
	murale.add_theme_constant_override("separation", 0)
	for k in 5:
		var parte := UI.immagine(UI.attrezzo_tex("pittura%d" % (k + 1)), 14, 38)
		if k >= motore.vittorie:
			parte.modulate = Color(0.65, 0.6, 0.55, 0.65)
		murale.add_child(parte)
	box_risorse.add_child(murale)
	box_risorse.add_child(UI.etichetta("%d/5" % motore.vittorie, 23, UI.OCRA, true))
	_aggiorna_colonna_sx()
	_aggiorna_colonna_dx()
	registro.add_theme_font_size_override("normal_font_size", 23)
	registro.fit_content = true
	registro.scroll_active = false
	registro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	registro.custom_minimum_size.y = 0
	_svuota(area_squadre)
	for i in motore.giocatori.size():
		area_squadre.add_child(_squadra(i))
	area_squadre.add_child(_testo(Lingua.t("Tocca una carta scoperta per leggerla."), 22, UI.CENERE))
	if prossimo >= 0 and prossimo < motore.giocatori.size():
		var target := area_squadre.get_child(prossimo)
		prossimo = -1
		_mostra_squadra.call_deferred(target)


func _mostra_squadra(target: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(target) and pagina == 0:
		pagine[0].scroll_vertical = int(target.position.y)


func _squadra(i: int) -> Control:
	var g: Dictionary = motore.giocatori[i]
	var attivo: bool = _in_attesa and _richiesta.get("posto", -1) == i
	var p := UI.pannello(Color("412b1c") if attivo else Color("2f2119"), UI.OCRA if attivo else UI.OCRA_SCURA)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var titolo: String = g["nome"]
	if g["ia"]:
		titolo += Lingua.t("  IA")
	if g["dorme"]:
		titolo += Lingua.t("  · dorme")
	var riga := HBoxContainer.new()
	v.add_child(riga)
	riga.add_child(_testo(titolo, 28, UI.OCRA if attivo else UI.PERGAMENA))
	riga.add_child(UI.etichetta(Lingua.t("Mazzo: %d carte") % g["mazzo"].size(), 22, UI.CENERE))
	var ab := motore.abilita_permanenti([i])
	v.add_child(_testo(Lingua.t("Forza %d · Percezione %d · Destrezza %d") % [ab["F"], ab["P"], ab["D"]]))
	var carte := HFlowContainer.new()
	carte.add_theme_constant_override("h_separation", 8)
	v.add_child(carte)
	if g["rivelata"] >= 0:
		carte.add_child(_carta(g["rivelata"], 118, 180))
	for id in g["gruppo"]:
		carte.add_child(_carta_gruppo(i, id, 1.18))
	var attrezzi := HFlowContainer.new()
	attrezzi.add_theme_constant_override("h_separation", 14)
	v.add_child(attrezzi)
	for t in g["attrezzi"]:
		var icona := UI.contatore(UI.attrezzo_tex(t), int(g["attrezzi"][t]), 28)
		attrezzi.add_child(icona)
		_tocco(icona, _dettaglio.bind(Dati.nome_attrezzo(t), _testo_attrezzo(t), UI.attrezzo_tex(t), true))
	if not g["mazzo"].is_empty():
		var mazzo := HFlowContainer.new()
		mazzo.add_theme_constant_override("h_separation", 2)
		v.add_child(mazzo)
		for id in g["mazzo"]:
			mazzo.add_child(_dorso(int(motore.C[id]["dorso"]), 33, 50))
	return p


func _mostra_richiesta(posto: int, req: Dictionary) -> void:
	_apri(0)
	prossimo = posto
	scelta_scroll.scroll_vertical = 0
	scelta_titolo.text = req.get("titolo", "")
	scelta_testo.text = req.get("testo", "")
	if motore.giocatori.filter(func(g): return not g["ia"]).size() > 1:
		scelta_testo.text = Lingua.t("Tocca a %s. ") % motore.giocatori[posto]["nome"] + scelta_testo.text
	_svuota(scelta_opzioni)
	if req.get("tipo") == "visione":
		var fila := HFlowContainer.new()
		for c in req.get("carte", []):
			fila.add_child(_carta(c, 98, 150))
		scelta_opzioni.add_child(fila)
	if req.has("carta"):
		var id := int(req["carta"])
		var leggi := UI.bottone(String(motore.C[id]["nome"]) + "    +")
		leggi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		leggi.icon = UI.carta_tex(id)
		leggi.expand_icon = true
		leggi.custom_minimum_size.y = 84
		leggi.pressed.connect(_leggi.bind(id))
		scelta_opzioni.add_child(leggi)
	var esplora: bool = req.get("tipo", "") == "scegli_carta"
	var dorsi: HBoxContainer
	if esplora:
		dorsi = HBoxContainer.new()
		dorsi.add_theme_constant_override("separation", 10)
		scelta_opzioni.add_child(dorsi)
	var opz: Array = req.get("opzioni", [])
	for k in opz.size():
		var o: Dictionary = opz[k]
		if esplora and o.get("k") == "carta":
			var id := int(o["carta"])
			var b := UI.bottone(motore._nome_dorso(id), 23)
			b.icon = UI.dorso_tex(int(motore.C[id]["dorso"]))
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.expand_icon = true
			b.custom_minimum_size.y = 208
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(_premi.bind(k))
			dorsi.add_child(b)
		else:
			var b := UI.bottone(o["testo"])
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			if o.get("voce", {}).get("neg", false):
				b.add_theme_color_override("font_color", Color(1.0, 0.72, 0.62))
			b.pressed.connect(_premi.bind(k))
			scelta_opzioni.add_child(b)


func _carta(id: int, w: float, h: float) -> TextureRect:
	var r := UI.immagine(UI.carta_tex(id), w, h)
	_tocco(r, _leggi.bind(id))
	return r


func _tocco(c: Control, azione: Callable) -> void:
	var b := Button.new()
	b.flat = true
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.focus_mode = Control.FOCUS_NONE
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.pressed.connect(azione)
	# La scelta avviene al rilascio, non durante uno scorrimento.
	if c is Container:
		var t := Control.new()
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		t.custom_minimum_size = c.get_combined_minimum_size()
		c.add_sibling(t)
		c.reparent(t, false)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		t.add_child(b)
	else:
		c.add_child(b)


func _leggi(id: int) -> void:
	var corpo_carta := motore.descrivi_carta(id)
	var nota := Spiegazioni.testo(id)
	_dettaglio(motore.C[id]["nome"], _tipo_carta(motore.C[id]) + "\n\n" + corpo_carta + ("\n\n" + nota if nota != "" else ""), UI.carta_tex(id), false)


func _dettaglio(titolo: String, info: String, tex: Texture2D, piccolo: bool) -> void:
	_nascondi_zoom()
	dettagli = ColorRect.new()
	dettagli.color = Color(0.08, 0.05, 0.03, 0.99)
	dettagli.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dettagli.z_index = 50
	add_child(dettagli)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["top", "bottom", "left", "right"]:
		m.add_theme_constant_override("margin_" + lato, 22)
	dettagli.add_child(m)
	var v := VBoxContainer.new()
	m.add_child(v)
	var h := HBoxContainer.new()
	h.add_child(_testo(titolo, 30, UI.OCRA))
	var chiudi := UI.bottone(Lingua.t("Chiudi"))
	chiudi.pressed.connect(_nascondi_zoom)
	h.add_child(chiudi)
	v.add_child(h)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var contenuto := VBoxContainer.new()
	contenuto.add_theme_constant_override("separation", 20)
	contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(contenuto)
	contenuto.add_child(UI.immagine(tex, 200, 154 if piccolo else 510))
	contenuto.add_child(_testo(info, 26))


func _nascondi_zoom() -> void:
	if is_instance_valid(dettagli):
		dettagli.queue_free()
		dettagli = null


func _unhandled_key_input(ev: InputEvent) -> void:
	if is_instance_valid(dettagli):
		if ev.is_action_pressed("ui_cancel"):
			_nascondi_zoom()
		return
	super._unhandled_key_input(ev)
