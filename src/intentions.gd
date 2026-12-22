extends RefCounted

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")

static func display(ui, frame: Control) -> void:
	var combat: Combat = ui.combat
	var field := combat.formation
	var plans := combat.intentions()
	for unit in field.units:
		if unit.hp <= 0:
			continue
		var model: Dictionary = Combat.Formation.MODELS[unit.model]
		var zone := View.zone(unit.slot,field.units.size())
		var panel := PanelContainer.new()
		panel.name = "Intent_" + unit.id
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
			if plan.has("status"):
				var status: Dictionary = Combat.Statuses.catalog()[plan.status]
				intent = "%d dégâts · %s %d" % [plan.damage,status.name,plan.duration]
				detail += "\n" + status.description
			if plan.has("block"):
				intent = "%d dégâts · +%d arm." % [plan.damage,plan.block]
				detail += "\nGagne aussi %d armure." % plan.block
			if plan.get("restore",false):
				intent = "%d dégâts · rend les vols" % plan.damage
				detail += "\nAprès la frappe, restitue tous les points volés."
			if unit.model == "wax_child":
				if plan.get("suicide",false):
					intent = "%d dégâts · fond" % plan.damage
					detail += "\nAprès sa frappe, l’Enfant fond sans laisser de corps."
				else:
					intent = "%d dégâts · fond T3" % plan.damage
					detail += "\nCombustion au tour 3, puis disparition."
			if plan.has("returned"):
				var counter := "riposte KO" if plan.has("removed") and not plan.get("suicide",false) else "↩ %d" % plan.returned
				intent += " · " + counter
				detail += "\nRiposte après l’action · −%d PV" % plan.returned
		elif plan.has("support"):
			var recipients := PackedStringArray()
			for id in plan.targets:
				recipients.append(str(field.find(id).slot+1))
			if plan.failed:
				intent = "Cibles perdues"
			else:
				if plan.has("heal"): intent = "Soin +%d" % plan.heal
				elif plan.has("block"): intent = "Armure +%d" % plan.block
				else: intent = "Rage +%d" % plan.rage
				detail = "\n%s pour chaque cible · %s" % [intent,", ".join(recipients)]
				intent += " → " + ",".join(recipients)
		elif plan.has("steal"):
			intent = "Vol · −%d %s" % [plan.steal,combat.modifiers.SHORT.get(plan.stat,"")] if plan.steal else "Rien à voler"
			detail = "\nVise le meilleur score au moment du vol. Restitution au décès du voleur."
			if plan.stat == "vitality":
				detail += "\n−%d PV max. Perte actuelle de %d PV, sans toucher aux PV temporaires." % [2*plan.steal,plan.hp_cap_loss]
		elif plan.get("guilt",false):
			intent = "Défausse · −3 PV si gardée"
			detail = "\nCulpabilité · 1 énergie pour l’épuiser, −3 PV hors armure si encore en main en fin de tour."
			detail += "\nPlacée dans ta défausse. La défausser avant le contrôle évite la perte. Disparaît après le combat."
		elif plan.get("bind",false):
			intent = "Entrave · −1 énergie"
			detail = "\nAu début de ton prochain tour. Plusieurs Entraves ne se cumulent pas."
		elif plan.has("rage"):
			intent = "Rage +%d" % plan.rage
			if plan.has("self_loss"):
				intent = "−%d PV · " % plan.self_loss + intent
				detail = "\nLe Pénitent perd ses propres PV, même sous son armure."
				if plan.has("removed"):
					intent = "Perte de PV mortelle"
		elif plan.has("status"):
			intent = "%s %d" % [Combat.Statuses.catalog()[plan.status].name,plan.duration]
			detail = "\n" + Combat.Statuses.catalog()[plan.status].description
		elif plan.has("block"):
			intent = "Armure +%d" % plan.block
			if plan.has("resistance"):
				intent = "Arm. +%d · Résist. %d" % [plan.block,plan.resistance]
				detail = "\n" + Combat.Statuses.catalog().resistance.description
		elif plan.has("effects") and unit.model != "bearer":
			intent = plan.name
			detail = "\nPasse en phase 2 sans attaquer."
			for step in plan.effects:
				if step.has("status"):
					detail += "\n%s +%d" % [Combat.Statuses.catalog()[step.status].name,step.amount]
				elif step.has("block"):
					detail += "\nArmure +%d" % step.block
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
		if unit.model == "choir_knight":
			detail += "\nBriser toute son armure avec une attaque lui applique Vulnérabilité 1."
		if unit.model == "name_devourer":
			detail += "\nDans %d PV retirés, restitution du plus ancien vol." % [model.release_every-unit.ai.theft_loss]
		if unit.model in Combat.Formation.Abbey.THIEVES:
			for source in combat.modifiers.sources:
				if source.get("owner") == unit.id:
					detail += "\nVol actif · −%d %s" % [source.amount,combat.modifiers.SHORT[source.stat]]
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
		for child: Label in lines.get_children():
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# Un groupe de cinq laisse 155 px par acteur. Garder tout le détail au survol.
			var px := child.get_theme_font_size("font_size")
			while px > 12 and child.get_minimum_size().x > width-2:
				px -= 1
				child.add_theme_font_size_override("font_size",px)
			if child.get_minimum_size().x > width-2:
				child.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				child.clip_text = true
		panel.tooltip_text = caption + " · " + intent + detail
