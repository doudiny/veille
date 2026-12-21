extends Button

var _icon: String
var _ink: Color

static func pact_text(pact: Dictionary) -> String:
	match pact.trigger:
		"stat", "stat_per_turn":
			var stat: String = preload("res://src/stat_modifiers.gd").SHORT[pact.stat]
			return "+%d %s%s" % [pact.amount, stat, " / tour" if pact.trigger == "stat_per_turn" else ""]
		"turn_started": return "+%d armure / tour" % pact.amount
		"critical_hit": return "+%d armure / crit." % pact.amount
		"attack_bonus": return "+%d dégâts / attaque" % pact.amount
		"knowledge": return "+%d INT · −3 VIT" % pact.amount
		"catalyst": return "Malédiction · délais −%d" % pact.amount
		"cathedral": return "%d %% VIT en armure" % pact.amount
		"clock": return "Premier sort −%d tour" % pact.amount
		"grimoire": return "+%d carte par tour" % pact.amount
	return ""

# Coût réellement projeté, réductions et éventuelle Surcharge déjà appliquées.
static func payment(effect: Dictionary) -> String:
	var text := "%d ÉNERGIE" % effect.cost
	if effect.get("sacrifice", 0) > 0:
		text += " + %d PV" % effect.sacrifice
	return text

static func _mage_value(effect: Dictionary, value: String) -> String:
	if effect.id == "curse.drowned": return "Malédiction"
	if effect.has("damage_min"):
		return "%d à %d dégâts" % [effect.damage_min,effect.damage_max]
	if effect.get("duality", false) and not effect.has("delay"):
		return "Dualité · %d dégâts" % effect.damage
	match effect.id:
		"mage.r02": return "Délais −1"
		"mage.r08": return "Résolution"
		"mage.r11": return "Distorsion"
		"mage.r12": return "Défausse"
	return value

func _init(effect: Dictionary, compact := false, enemy_label := "Guetteur", hand_size := 0) -> void:
	_icon = effect.icon
	disabled = not effect.reason.is_empty()
	_ink = Color("84dfd0") if _icon == "shield" else Color("f2bf79")
	if effect.id == "curse.drowned":
		_ink = Color("f0ad9c")
	if disabled:
		_ink = Color("94aaaf")
	custom_minimum_size = Vector2(134 if compact else 172, 202)
	if hand_size in [9,10]: custom_minimum_size.x = floorf(1120.0/hand_size)-6
	if hand_size > 10: custom_minimum_size.y = 184
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("142935") if state == "normal" else Color("234352")
		if disabled:
			style.bg_color = Color("101e29")
		style.border_color = _ink if state == "hover" else _ink.darkened(0.5)
		style.set_border_width_all(1)
		style.border_width_top = 3
		style.set_corner_radius_all(10)
		add_theme_stylebox_override(state, style)

	var box := VBoxContainer.new()
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	var price := payment(effect)
	var paid_in_hp: bool = effect.get("sacrifice",0) > 0
	_line(box, price, 14, Color("f0ad9c") if paid_in_hp else _ink)
	var emblem := Control.new()
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.custom_minimum_size.y = 36 if hand_size > 8 else 42
	box.add_child(emblem)
	emblem.draw.connect(_draw_emblem.bind(emblem))
	_line(box, effect.name, 15 if effect.name.length() >= 17 else 17, _ink if disabled else Color("e6f3ee"), true)
	var value := "+%d blocage" % effect.block if effect.block else "%d dégâts" % effect.damage
	for step in effect.steps:
		if step.op == "apply_status":
			var rule: Dictionary = preload("res://src/statuses.gd").catalog()[step.status_id]
			var summary := "%s %d" % [rule.name, step.amount]
			tooltip_text += "%s · %s\n%s\n" % [summary, "Vous" if step.target == "self" else enemy_label, rule.description]
			if not effect.attack and not effect.block:
				value = summary
	if effect.block and effect.damage:
		value = "%d dégâts · +%d armure" % [effect.damage, effect.block]
	if effect.has("focus"):
		value = "Choix"
	var hint: String = effect.hint
	if effect.has("next_attack"):
		value = "Pioche %d" % effect.draw if effect.has("draw") else "Prochaine attaque"
		hint = "Attaque +%d ce tour" % effect.next_attack
		tooltip_text = "La prochaine attaque de ce tour gagne %d dégâts avant critique. Cumulable." % effect.next_attack
	if effect.has("pact"):
		value = pact_text(effect.pact)
		hint = "Pacte unique" if effect.pact.get("mode", "stack") == "unique" else "Pacte cumulable"
		tooltip_text = hint + " · Épuisement\n" + value + " jusqu’à la fin du combat."
		if effect.pact.get("stat") == "vitality":
			tooltip_text += "\n+%d PV temporaires, sans soin." % (effect.pact.amount * 2)
		if effect.pact.trigger == "stat_per_turn":
			tooltip_text += "\nDès l’activation puis au début de chaque tour."
	elif "exhaust" in effect.keywords:
		hint = "Épuisement"
		tooltip_text += "Retirée du combat après utilisation."
	if effect.has("description"):
		if effect.has("energy"): value = "+%d énergie" % effect.energy
		elif effect.has("draw") and not effect.attack and not effect.block: value = "Pioche %d" % effect.draw
		elif effect.icon == "shield" and effect.block == 0 and value == "0 dégâts": value = "+0 armure"
		for step in effect.steps:
			if step.op == "attack_boost": value = "+%d dégâts" % step.amount
			if step.op == "reaction" and step.mode == "wounded": value = "Riposte %d" % step.amount
		if effect.id.begins_with("mage.") or effect.id == "curse.drowned":
			value = _mage_value(effect,value)
	_line(box, value, 15 if effect.has("pact") or (effect.block and effect.damage) else 20, _ink)
	if effect.has("critical"):
		var chance: int = effect.critical.chance
		var text := "Crit. %d %% · %d dégâts" % [chance, effect.critical_damage]
		if chance == 100:
			text = "Crit. garanti · %d dégâts" % effect.critical_damage
		_line(box, text, 13, _ink)
		tooltip_text += "Critique à %d %% · %d dégâts" % [chance, effect.critical_damage]
	if effect.bonus_damage > 0:
		var bonus := "Bonus +%d inclus" % effect.bonus_damage
		if tooltip_text.is_empty() and not effect.has("unarmored_bonus"):
			hint = bonus
		tooltip_text += "\n" + bonus
	elif effect.discount > 0:
		tooltip_text += "\nCoût réduit de %d" % effect.discount
		if not effect.has("delay") and not effect.has("focus") and not effect.block:
			hint = "Coût réduit de %d" % effect.discount
	if not effect.hint.is_empty() and effect.hint not in tooltip_text:
		tooltip_text += "\n" + effect.hint
	tooltip_text = tooltip_text.strip_edges()
	if effect.has("description"):
		hint = effect.hint
		tooltip_text = effect.description.replace(". ",".\n") + ("\n" + tooltip_text if not tooltip_text.is_empty() else "")
		if effect.has("pact"):
			hint = "Pacte"
		if effect.id == "curse.drowned":
			hint = "Neutraliser"
	if paid_in_hp:
		tooltip_text = price + " · Sacrifice de PV réels, potentiellement mortel.\n" + tooltip_text
	if disabled and effect.reason not in tooltip_text:
		tooltip_text = (effect.reason+"\n"+tooltip_text).strip_edges()
	if effect.has("discard_choice"):
		hint = "Défausser"
	_line(box, effect.reason if disabled else hint, 14, Color("f0ad9c") if disabled else Color("abc7c7"))
	accessibility_name = "%s · %s · %s" % [effect.name, price, value]
	accessibility_description = tooltip_text

func _line(box: Control, caption: String, font_size: int, tint: Color, title := false) -> void:
	var item := Label.new()
	item.text = caption
	item.clip_text = true
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var font := item.get_theme_font("font")
	var limit := custom_minimum_size.x - 6
	while font_size > 10 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > limit:
		font_size -= 1
	if title and font_size == 10:
		# Les noms longs restent entiers, même dans une main de dix cartes.
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.max_lines_visible = 2
		font_size = 12
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", tint)
	box.add_child(item)

func _draw_emblem(icon: Control) -> void:
	icon.draw_set_transform(icon.size / 2)
	if _icon != "cross":
		var shield := PackedVector2Array([Vector2(-14,-13), Vector2(0,-17), Vector2(14,-13),
			Vector2(12,5), Vector2(0,17), Vector2(-12,5), Vector2(-14,-13)])
		icon.draw_polyline(shield, _ink, 2, true)
		if _icon == "shield":
			icon.draw_line(Vector2(0,-11), Vector2(0,10), _ink, 3, true)
	if _icon != "shield":
		icon.draw_line(Vector2(-10,9), Vector2(10,-9), _ink, 4, true)
		icon.draw_polyline(PackedVector2Array([Vector2(-1,-9), Vector2(10,-9), Vector2(10,2)]), _ink, 3, true)
		if _icon == "cross":
			icon.draw_line(Vector2(-13,-13), Vector2(13,13), _ink, 3, true)
