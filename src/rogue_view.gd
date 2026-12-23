extends RefCounted

const GOLD = Color("f1cc8b")
const MINT = Color("92ddc4")
const DANGER = Color("ff9982")

static func _button(row: Control, key: String, title: String, callback: Callable, help: String) -> Button:
	var b := Button.new()
	b.name = key
	b.text = title
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", MINT)
	b.tooltip_text = help
	b.accessibility_description = help
	b.pressed.connect(callback)
	row.add_child(b)
	return b

static func purse(page: Control, row: HBoxContainer, fight) -> void:
	row.add_theme_constant_override("separation", 14)
	if fight.show_fouille() or fight.rogue.get("corpses", 0) > 0:
		page.label_at(row, "Cadavres · %d" % fight.rogue.get("corpses",0), 14, MINT)
	var info := PackedStringArray()
	var r: Dictionary = fight.rogue
	if r.get("last_die",0) > 0: info.append("Dernier dé · %d" % r.last_die)
	if r.get("free",false): info.append("PO offerts")
	if r.get("debt",false): info.append("Paiement en PV")
	if not r.get("mercenaries",[]).is_empty(): info.append("Mercenaires · %d" % r.mercenaries.size())
	if not info.is_empty():
		var note: Label = page.label_at(row,"   ·   ".join(info),14,GOLD)
		note.mouse_filter = Control.MOUSE_FILTER_STOP
		note.tooltip_text = note.text
	if not fight.effects.pacts.is_empty():
		var names := PackedStringArray()
		for pact in fight.effects.pacts:
			var model: Dictionary = fight.catalog.models[pact.card_id]
			names.append(model.name + " · " + model.description)
		var badge: Label = page.label_at(row, "Pactes · %d" % names.size(), 14, MINT)
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "\n".join(names)

static func search(page: Control, row: Control, fight) -> void:
	if not fight.show_fouille(): return
	var cost: int = fight.dig_cost()
	var label := "Fouiller · %d énergie" % cost
	var hint := "Crée 1 cadavre si la réserve est vide. Une fois par tour, même contre un boss."
	if fight.rogue.get("searched",false): hint += "\nDéjà utilisé ce tour."
	elif fight.rogue.get("corpses",0) > 0: hint += "\nIl reste des cadavres."
	elif fight.energy < cost: hint += "\nÉnergie insuffisante."
	var action := _button(row,"Fouille",label,page.fouille,hint)
	action.disabled = not fight.can_fouille()

static func choices(page: Control, row: HBoxContainer, fight) -> void:
	var choice: Dictionary = fight.choice
	row.add_theme_constant_override("separation", 12)
	var no_refund := false
	match choice.kind:
		"copy":
			page.label_at(row, "Choisis la carte à copier  ·  La cible reste en main. La carte jouée s’épuise, puis la copie à son utilisation.", 17, GOLD)
			return
		"heritage":
			page.label_at(row, "Choisis une carte gratuite pour ce combat  ·  Une Malédiction rejoint la défausse", 17, GOLD)
			return
		"debt":
			var lethal: bool = choice.sacrifice >= fight.hp
			var warning := "Sacrifice mortel" if lethal else "Compléter avec des PV ?"
			var plan: Dictionary = fight.rogue_preview(choice.options[0])
			no_refund = plan.get("insurance", -1) == 0
			if no_refund: warning += "  ·  Aucun remboursement"
			page.label_at(row, warning, 17, DANGER if lethal else GOLD)
		"die": page.label_at(row, "Choisis un dé  ·  Jet définitif", 16, GOLD)
		"corpses": page.label_at(row, "Cadavres à consommer", 16, GOLD)
	for value in choice.options:
		var title := ""
		var hint := ""
		match choice.kind:
			"debt":
				title = "Payer %d PO et sacrifier %d PV" % [choice.gold_cost,choice.sacrifice]
				hint = "Le sacrifice ignore l’armure et les PV temporaires."
				if no_refund: hint += " Aucun remboursement de la mise."
			"corpses":
				var plan: Dictionary = fight.rogue_preview(value)
				title = "%d corps  ·  +%d armure" % [value,plan.block]
				for step in plan.steps:
					if step.op == "draw": title += "  ·  Pioche %d" % step.amount
				hint = "La réserve diminue seulement après confirmation."
			"die":
				var plan: Dictionary = fight.rogue_preview(value)
				title = "Dé %d" % choice.dice[value]
				if choice.dice[value] != choice.values[value]: title += " → %d" % choice.values[value]
				title += ("  ·  %d dégâts" % plan.damage) if plan.attack else ("  ·  +%d armure" % plan.block)
				hint = "Face naturelle puis résultat après application de la Chance."
		_button(row,"RogueOption_%d" % value,title,page.choose_rogue.bind(value),hint)
