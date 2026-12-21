extends RefCounted

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")

static func display(ui, frame: Control) -> void:
	var combat: Combat = ui.combat
	var field := combat.formation
	var plans := field.intentions(combat.player_statuses,combat.block,combat.modifiers.temporary_hp(),combat.effects.turn_state(),combat.hp)
	for unit in field.units:
		if unit.hp <= 0:
			continue
		var model: Dictionary = Combat.Formation.MODELS[unit.model]
		var zone := View.zone(unit.slot,field.units.size())
		var panel := PanelContainer.new()
		frame.add_child(panel)
		var width := minf(zone.size.x-6,222 if unit.has("ai") else 186)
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
		elif plan.has("cancelled"):
			intent = "Action annulée"
		elif plan.has("fatal"):
			intent = "Poison mortel"
		elif plan.has("damage"):
			intent = "Attaque  " + ("%d × %d" % [plan.hits,plan.damage] if plan.hits > 1 else str(plan.damage))
			detail = " · Perte prévue après protection : %d PV" % plan.loss
			if plan.has("returned"):
				intent += " · riposte KO" if plan.has("removed") else " · ↩ %d" % plan.returned
				detail += "\nRiposte après l’action · −%d PV" % plan.returned
		elif plan.has("status"):
			intent = "%s %d" % [Combat.Statuses.catalog()[plan.status].name,plan.duration]
			detail = "\n" + Combat.Statuses.catalog()[plan.status].description
		elif plan.has("block"):
			intent = "Armure +%d" % plan.block
		elif plan.has("effects"):
			intent = plan.name if ui.known_transformation else "???"
			detail = "\nTransformation · remplace cette action sans attaquer."
			if ui.known_transformation:
				detail += "\nLibère un corps, gagne 2 Rage et passe en phase 2."
		elif plan.has("failed"):
			intent = "Cible perdue" if plan.failed else ("Soin +%d" % plan.heal if plan.has("heal") else "Retire Poison") + " → n°" + str(field.find(plan.target).slot+1)
		elif plan.has("pass"):
			intent = "Passe son action"
		if plan.has("name") and not plan.has("effects"):
			detail = "\n" + plan.name + detail
		var caption := "%d · %s" % [unit.slot+1,model.name]
		var tint := ui.PALE as Color
		if unit.has("ai"):
			tint = {"drowned_ringer":Color("90befe"),"bell_ringer":Color("edc07b"),"ash_sister":Color("88e4d6"),"bearer":Color("daa9ec")}.get(unit.model,ui.PALE)
			skin.border_color = tint
			if unit.ai.phase > 1:
				caption += " · II"
				tint = Color("ff997b")
		ui.label_at(lines,caption,14,tint)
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
