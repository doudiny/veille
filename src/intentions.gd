extends RefCounted

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")

static func display(ui, frame: Control) -> void:
	var combat: Combat = ui.combat
	var field := combat.formation
	var plans := field.intentions(combat.player_statuses,combat.block,combat.modifiers.temporary_hp())
	for unit in field.units:
		if unit.hp <= 0:
			continue
		var model: Dictionary = Combat.Formation.MODELS[unit.model]
		var zone := View.zone(unit.slot,field.units.size())
		var panel := PanelContainer.new()
		frame.add_child(panel)
		var width := minf(zone.size.x-6,186)
		panel.position = Vector2(zone.get_center().x-width/2,116)-ui.page.position
		panel.size = Vector2(width,90)
		var skin := StyleBoxFlat.new()
		skin.bg_color = Color("0b1520ee")
		skin.set_corner_radius_all(7)
		skin.border_width_top = 2
		skin.border_color = ui.GOLD if field.phase and not field.pending.is_empty() and field.pending.front() == unit.id else Color("668d97")
		panel.add_theme_stylebox_override("panel",skin)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation",0)
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(lines)
		var plan: Dictionary = plans.get(unit.id,{})
		var intent := "Action résolue"
		var detail := ""
		if combat.outcome != Combat.Outcome.ACTIVE:
			intent = "Combat terminé"
		elif plan.has("fatal"):
			intent = "Poison mortel"
		elif plan.has("damage"):
			intent = "Attaque  " + ("%d × %d" % [plan.hits,plan.damage] if plan.hits > 1 else str(plan.damage))
			detail = " · Perte prévue après protection : %d PV" % plan.loss
		elif plan.has("status"):
			intent = "%s %d" % [Combat.Statuses.catalog()[plan.status].name,plan.duration]
			detail = "\n" + Combat.Statuses.catalog()[plan.status].description
		elif plan.has("block"):
			intent = "Armure +%d" % plan.block
		var caption := "%d · %s" % [unit.slot+1,model.name]
		ui.label_at(lines,caption,14,ui.PALE)
		ui.label_at(lines,intent,16,ui.GOLD)
		var life := "%d / %d PV" % [unit.hp,model.max_hp]
		if unit.block:
			life += " · Arm. %d" % unit.block
		ui.label_at(lines,life,14,ui.MUTED)
		var marks := PackedStringArray()
		for key in unit.statuses:
			var rule: Dictionary = Combat.Statuses.catalog()[key]
			marks.append("%s %d" % [rule.name if unit.statuses.size()==1 else rule.short,unit.statuses[key].value])
			detail += "\n%s · %s" % [rule.name,rule.description]
		ui.label_at(lines," · ".join(marks),13,Color("ffb9a7"))
		for child in lines.get_children():
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.tooltip_text = caption + " · " + intent + detail
