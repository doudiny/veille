extends Button

const Folio = preload("res://veille_visuals/folio/folio.gd")
const Summary = preload("res://src/card_summary.gd")
const Statuses = preload("res://src/statuses.gd")

static var _hand_shadow := _shadow()

var _folio := Folio.new()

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
	return " · ".join(Summary.Rogue.pact(pact))

# Coût réellement projeté, réductions et éventuelle Surcharge déjà appliquées.
static func payment(effect: Dictionary) -> String:
	if effect.get("id") == "curse.greed": return "Injouable"
	var text := "%d ÉNERGIE" % effect.cost
	if effect.has("gold_cost"): text += " + %d PO" % effect.gold_cost
	if effect.get("sacrifice", 0) > 0:
		text += " + %d PV" % effect.sacrifice
	return text

func _init(effect: Dictionary, compact := false, enemy_label := "Guetteur", hand_size := 0, model := {}, mode := {}) -> void:
	disabled = not effect.reason.is_empty()
	custom_minimum_size = Vector2(134 if compact else 172, 202)
	if hand_size in [9,10]: custom_minimum_size.x = floorf(1120.0/hand_size)-6
	if hand_size > 10: custom_minimum_size.y = 184
	# Le bouton conserve clic, glissement et focus. Le cadre dessine tous les états.
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, empty)
	var summary := Summary.build(effect, model)
	if not mode.is_empty():
		# Une face par effet, sans remettre la description des deux modes au survol.
		summary.value = mode.damage
		summary.hint = mode.when_text
		summary.extra = mode.target
	add_child(_folio)
	_folio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not mode.is_empty():
		_folio.offset_top = mode.header_height
	_folio.present_card(summary, 1)
	tooltip_text = _details(effect, enemy_label) if mode.is_empty() else ""
	accessibility_name = "%s · %s · %s" % [effect.name, payment(effect), summary.value]
	accessibility_description = tooltip_text
	if not mode.is_empty():
		accessibility_description = summary.hint + " · " + summary.extra
		if disabled: accessibility_description += " · " + effect.reason

# La main arbitre les chevauchements après rotation et agrandissement.
# Les consultations conservent le rectangle du bouton.
func _has_point(point: Vector2) -> bool:
	var fan := get_parent()
	if fan != null and fan.has_method("owns_card_point"):
		return fan.owns_card_point(self, get_global_transform() * point)
	return Rect2(Vector2.ZERO, size).has_point(point)

static func _shadow() -> StyleBoxFlat:
	var shade := StyleBoxFlat.new()
	shade.bg_color = Color.TRANSPARENT
	shade.set_corner_radius_all(10)
	shade.shadow_size = 6
	shade.shadow_offset = Vector2(1, 4)
	shade.shadow_color = Color("04080c82")
	return shade

func _draw() -> void:
	if get_parent().has_method("owns_card_point"):
		draw_style_box(_hand_shadow, Rect2(Vector2.ZERO, size).grow(-2))
	_folio.set_marked(not disabled and (has_focus() or is_hovered() or button_pressed))

# Les libellés courts du cadre ne remplacent pas l’explication complète au survol.
func _details(effect: Dictionary, enemy_label: String) -> String:
	var lines := PackedStringArray()
	if not effect.reason.is_empty():
		lines.append(effect.reason)
	if effect.get("sacrifice",0) > 0:
		lines.append(payment(effect) + " · Sacrifice de PV réels, potentiellement mortel.")
	elif effect.has("gold_cost"):
		lines.append(payment(effect))
	if effect.has("description"):
		lines.append(Summary.description(effect).replace(". ", ".\n"))
	if effect.has("chance_d20") and effect.id != "rogue.c07":
		lines.append("D20 ≥ 11 · %d %% par dé" % effect.chance_d20)
	for step in effect.steps:
		if step.op == "apply_status":
			var rule: Dictionary = Statuses.catalog()[step.status_id]
			var target: String = "Vous" if step.target == "self" else enemy_label
			lines.append("%s %d · %s\n%s" % [rule.name, step.amount, target, rule.description])
	if effect.has("next_attack"):
		lines.append("La prochaine attaque de ce tour gagne %d dégâts avant critique. Cumulable." % effect.next_attack)
	if effect.has("pact"):
		var mode := "Pacte unique" if effect.pact.get("mode", "stack") == "unique" else "Pacte cumulable"
		lines.append(mode + " · Épuisement\n" + pact_text(effect.pact) + " jusqu’à la fin du combat.")
		if effect.pact.get("stat") == "vitality":
			lines.append("+%d PV temporaires, sans soin." % (effect.pact.amount * 2))
		if effect.pact.trigger == "stat_per_turn":
			lines.append("Dès l’activation puis au début de chaque tour.")
	elif "exhaust" in effect.keywords:
		lines.append("Retirée du combat après utilisation.")
	if effect.has("critical"):
		lines.append("Critique à %d %% · %d dégâts" % [effect.critical.chance, effect.critical_damage])
	if effect.bonus_damage > 0:
		lines.append("Bonus +%d inclus" % effect.bonus_damage)
	if effect.discount > 0:
		lines.append("Coût réduit de %d" % effect.discount)
	if effect.get("id") != "mage.c10" and not effect.has("insurance") and not effect.hint.is_empty() and effect.hint not in "\n".join(lines):
		lines.append(effect.hint)
	return "\n".join(lines)
