extends RefCounted

# Les valeurs de combat (prix, dégâts après statuts et probabilités) viennent du plan.
static func pact(p: Dictionary) -> Array:
	match p.trigger:
		"ledger": return ["Pioche 2", "+%d armure" % p.amount, "Contrat honoré"]
		"wealth": return ["+1 FOR", "Par %d PO" % p.amount]
		"interest": return ["+%d %% d’or" % p.amount, "À la victoire", "Solde à la pose"]
		"purse": return ["+%d DEX" % p.amount, "Par paiement"]
		"reflex": return ["%d %% DEX" % p.amount, "en armure", "1er crit. du tour"]
		"overdue": return ["%d dégâts" % p.amount, "Si le Contrat", "expire"]
		"cornered": return ["+%d DEX et CHC" % p.amount, "Sous 30 % PV"]
		"last_contract": return ["Contrat par tour", "+%d DEX" % p.amount, "par prime"]
		"fate": return ["Lance %d dés" % p.amount, "Choisis un D20"]
	return []

static func lines(e: Dictionary, m: Dictionary) -> Array:
	var id: String = e.id
	if e.has("pact"):
		var text := pact(e.pact)
		text.append("Pacte unique" if e.pact.get("mode") == "unique" else "Pacte cumulable")
		return text
	var hit := "%d dégâts" % e.damage
	var armor := "+%d armure" % e.block
	var price := "%d PO" % e.get("gold_cost",0)
	var crit := "Crit. %d %%" % e.get("critical",{}).get("chance",0)
	var first: Dictionary = m.effects[0]
	match id:
		"rogue.c01": return ["Contrat", "%d tours" % first.value.base]
		"rogue.c02","rogue.c03","rogue.c15","rogue.r17": return [hit,m.hint]
		"rogue.c04": return [armor,m.hint]
		"rogue.c05": return [hit,"Mise " + price,"Si tué +%d PO" % e.payout]
		"rogue.c13": return [armor,"Pioche %d" % e.draw,"Coût " + price]
		"rogue.c07": return ["%d à %d dégâts" % [e.damage_min,e.damage_max],"1D20"] if e.has("damage_min") else [hit]
		"rogue.c08":
			if not e.has("block_min"): return [armor]
			return ["+%d armure" % e.block_min,"+%d si D20 ≥ 11" % e.block_max,"%d %% de chance" % e.chance_d20]
		"rogue.c09": return ["+%d cadavres" % first.value.base,"Épuisement"]
		"rogue.c10": return [armor,m.hint]
		"rogue.c11": return [hit,crit,"Si crit. pioche 1"]
		"rogue.c14": return [armor,"Pioche 1 après","une attaque"]
		"rogue.c16": return [hit,"Si malus","Faiblesse 1"]
		"rogue.c17": return ["+%d énergie" % e.energy,"Pioche %d" % e.draw,"Coût 1 corps"]
		"rogue.c18": return ["Faiblesse 1","Vulnérabilité 1","si CHA ≥ 12"]
		"rogue.r12": return [hit,"3 coups",crit + " / coup"]
		"rogue.c06":
			# CardSummary intercale le coût mixte avant la dernière ligne.
			if e.sacrifice > 0: return [armor,"Non remboursée"]
			return [armor,"Mise " + price,"Rendue si intact" if e.insurance > 0 else "Sans versement"]
		"rogue.r14": return ["%d dégâts à tous" % first.value.base,"3 fins de tour","Coût " + price]
		"rogue.r15": return ["%d à %d PO" % [first.value.base,first.maximum],"Pioche %d" % e.draw,"Coût 1 corps"]
		"rogue.r16": return ["1 à 3 corps","+%d armure" % first.value.base,"Pioche 1 / corps"]
		"rogue.r04":
			if not e.has("damage_min"): return [hit]
			return ["%d dégâts" % e.damage_min,"%d si D20 ≥ 11" % e.damage_max,"%d %% de chance" % e.chance_d20]
		"rogue.r19": return ["1 PV / %d PO" % first.value.base,"manquantes","Prochaine carte"]
		"rogue.r21": return ["Copie en main","−%d énergie" % first.value.base,"Épuisement"]
		"rogue.l06": return ["Dépenses à 0","Ce tour","Gain net seul"]
		"rogue.l07": return [hit,"Tous les corps",crit + " / coup"]
		"rogue.l10": return [hit + " · tous","+%d PO / tué" % e.payout,"Hors invocations"]
		"rogue.l09": return ["Coût à 0","Pour ce combat","+1 Malédiction"]
		"curse.numb","curse.omen":
			return ["Neutraliser","Malus de %d %s" % [first.value.base,"DEX" if id == "curse.numb" else "CHC"]]
		"curse.greed": return ["Perte de %d PO" % first.value.base,"1re pioche"]
	return []
