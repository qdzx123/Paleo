extends "res://scripts/ui/menu.gd"
## Schermo piccolo: comandi sempre visibili e impostazioni scorrevoli.
var colonne: BoxContainer
var copertina: VBoxContainer
var pittura: HBoxContainer
var azioni: BoxContainer
var logo: Label


func _costruisci() -> void:
	vista3d = false
	var margine := MarginContainer.new()
	margine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["top", "bottom", "left", "right"]:
		margine.add_theme_constant_override("margin_" + lato, 18)
	add_child(margine)
	colonne = BoxContainer.new()
	colonne.add_theme_constant_override("separation", 16)
	margine.add_child(colonne)
	copertina = VBoxContainer.new()
	copertina.alignment = BoxContainer.ALIGNMENT_CENTER
	copertina.add_theme_constant_override("separation", 12)
	colonne.add_child(copertina)
	var stemma := HBoxContainer.new()
	stemma.alignment = BoxContainer.ALIGNMENT_CENTER
	stemma.add_theme_constant_override("separation", 22)
	copertina.add_child(stemma)
	logo = UI.titolo("PALEO", 89)
	logo.add_theme_font_override("font", UI.font_logo)
	stemma.add_child(logo)
	pittura = HBoxContainer.new()
	pittura.add_theme_constant_override("separation", 0)
	for k in 5:
		var pezzo := UI.immagine(UI.tex("res://assets/segnalini/pittura%d.webp" % (k + 1)), 34, 100)
		pezzo.stretch_mode = TextureRect.STRETCH_SCALE
		pittura.add_child(pezzo)
	stemma.add_child(pittura)
	var sav := preload("res://scripts/ui/partita.gd").salvataggio()
	var riprendi := not sav.is_empty() and sav.get("config") is Dictionary
	var inizia := UI.bottone(Lingua.t("Nuova partita" if riprendi else "Inizia la partita"), 29)
	inizia.pressed.connect(_inizia)
	if riprendi:
		var continua := UI.bottone(Lingua.t("Riprendi") + "   ·   " + Lingua.t("Giorno %d") % int(sav.get("giorno", 1)), 28)
		continua.pressed.connect(func():
			var cfg: Dictionary = sav["config"].duplicate()
			cfg["storia"] = sav.get("storia", [])
			main.start_game(cfg))
		copertina.add_child(continua)
		_evidenzia(continua)
	else:
		_evidenzia(inizia)
	copertina.add_child(inizia)
	azioni = BoxContainer.new()
	azioni.add_theme_constant_override("separation", 10)
	copertina.add_child(azioni)
	var rete := UI.bottone(Lingua.t("Gioca online"))
	rete.pressed.connect(_pannello_online)
	azioni.add_child(rete)
	var regole := UI.bottone(Lingua.t("Regole"))
	regole.pressed.connect(func(): _salva(); main.show_rules())
	azioni.add_child(regole)
	for b in [rete, regole]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	messaggio = UI.etichetta("", 22, UI.OCRA)
	messaggio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	messaggio.visible = false
	copertina.add_child(messaggio)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colonne.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 16)
	sc.add_child(v)
	_impostazioni(v)
	var cred := UI.etichetta(Lingua.t("Paleo di Peter Rustemeyer — Hans im Glück. Versione digitale amatoriale per la ludoteca."), 20, UI.CENERE)
	cred.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(cred)
	resized.connect(_orienta)
	_orienta()


func _inizia() -> void:
	messaggio.visible = _moduli_scelti().is_empty()
	super._inizia()


func _evidenzia(b: Button) -> void:
	b.custom_minimum_size.y = 78
	b.add_theme_stylebox_override("normal", UI._stile_pietra(Color("e3a55a"), Color("ffd999")))
	b.add_theme_stylebox_override("hover", UI._stile_pietra(Color("f0b770"), Color("ffe1a1")))
	b.add_theme_color_override("font_color", UI.INCHIOSTRO)
	b.add_theme_color_override("font_hover_color", UI.INCHIOSTRO)


func _orienta() -> void:
	var largo := size.x >= 960.0
	colonne.vertical = not largo
	azioni.vertical = largo
	copertina.custom_minimum_size.x = clampf(size.x * 0.39, 360, 530) if largo else 0.0
	pittura.visible = not largo
	logo.add_theme_font_size_override("font_size", 78 if largo else 86)
