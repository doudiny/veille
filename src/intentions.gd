extends RefCounted

const Combat = preload("res://src/combat.gd")
const IntentView = preload("res://src/intent_view.gd")
const View = preload("res://src/group_view.gd")

static func display(ui, frame: Control) -> void:
	var combat: Combat = ui.combat
	var field := combat.formation
	var plans := combat.intentions()
	for unit in field.units:
		if unit.hp <= 0:
			continue
		var model: Dictionary = Combat.Formation.MODELS[unit.model]
		var zone := View.unit_zone(unit,field.units.size())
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
			if plan.has("steal_gold"):
				intent = "%d dégâts · Vol %d PO" % [plan.damage,plan.steal_gold]
				detail += "\nVole jusqu’à %d PO si tu perds des PV réels. Tu récupères l’or à sa mort." % model.actions.rogue.steal_gold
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
		elif plan.has("first_rage"):
			intent = "Armure +%d · Rage +%d" % [plan.block,plan.rage]
			detail = "\nPremier Reflux exécuté, +%d Rage. Les suivants accordent +%d Rage chacun." % [plan.first_rage,plan.later_rage]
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
			if plan.get("cleanse",false):
				intent += " · Dissipation"
				detail = "\nRetire tous ses malus, Contrat compris. Le vol de caractéristique reste actif."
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
		elif plan.has("heal") and unit.model == "last_faithful":
			intent = "Prière · Soin +%d PV" % plan.heal
			detail = "\nLe soin ne peut dépasser %d PV." % model.max_hp
		elif plan.get("intent") == "listen":
			intent = "Écouter"
			detail = "\nIl reconnaît les trois coups. Une nouvelle attaque rompra son attention."
		elif plan.has("failed"):
			intent = "Cible perdue" if plan.failed else ("Soin +%d" % plan.heal if plan.has("heal") else "Retire Poison") + " → n°" + str(field.find(plan.target).slot+1)
		elif plan.has("pass"):
			intent = "Passe son action"
		if plan.has("name") and not plan.has("effects"):
			detail = "\n" + plan.name + detail
		if unit.model == "drowned_bell" and unit.ai.known_secret and not unit.ai.heard:
			if unit.ai.knocks <= 3:
				intent += "  " + "●".repeat(unit.ai.knocks) + "○".repeat(3-unit.ai.knocks)
			detail += "\nTrois attaques qui le touchent dans le même tour le font écouter, une fois par combat."
			if unit.ai.knocks > 3: detail += "\nSon attention est rompue pour ce tour."
		if unit.model == "faceless_brother":
			if unit.ai.stolen_gold > 0: detail += "\nOr retenu jusqu’à sa mort · %d PO" % unit.ai.stolen_gold
			if plan.get("intent") == "imitate":
				detail += "\nIl imite ta classe. Sa prochaine attaque sera %s." % model.actions[unit.ai.mimic].name
		if unit.model == "last_faithful" and plan.get("intent") == "extinguish":
			detail += "\nIl éteint sa flamme et renonce à ses soins."
		if unit.model == "choir_knight":
			detail += "\nBriser toute son armure avec une attaque lui applique Vulnérabilité 1."
		if unit.model == "name_devourer":
			detail += "\nDans %d PV retirés, restitution du plus ancien vol." % [model.release_every-unit.ai.theft_loss]
		if unit.model in Combat.Formation.Abbey.THIEVES:
			for source in combat.modifiers.sources:
				if source.get("owner") == unit.id:
					detail += "\nVol actif · −%d %s" % [source.amount,combat.modifiers.SHORT[source.stat]]
		var caption := "%d · %s" % [unit.slot+1,model.name]
		if unit.has("ai") and unit.ai.phase > 1:
			caption += " · II"
		var life := "%d / %d PV" % [unit.hp,model.max_hp]
		if unit.block:
			life += " · Arm. %d" % unit.block
		var marks := PackedStringArray()
		for key in unit.statuses:
			var rule: Dictionary = Combat.Statuses.catalog()[key]
			marks.append("%s %d" % [rule.name if unit.statuses.size()==1 else rule.short,unit.statuses[key].value])
			detail += "\n%s · %s" % [rule.name,rule.description]
		var acting: bool = field.phase and not field.pending.is_empty() and field.pending.front() == unit.id
		IntentView.present(ui, frame, unit.id, zone, caption, life, " · ".join(marks),
			intent, "", caption + " · " + intent + detail, {} if intent == "???" else plan, acting)
