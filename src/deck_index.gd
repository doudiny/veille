extends RefCounted

const C = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const PILES = {"deck":"Deck", "draw":"Pioche", "discard":"Défausse", "exhausted":"Épuisées",
	"casting":"Incantations", "pacts":"Pactes"}
const FIELDS = {"number":"Acquisition", "name":"Nom", "cost":"Coût", "type":"Type",
	"origin":"Origine", "upgrade":"Amélioration", "rarity":"Rareté"}
const TYPES = {"attack":"Attaque", "defense":"Défense", "skill":"Technique", "power":"Pacte"}
const CLASSES = {"warrior":"Guerrier","mage":"Reliquaire","rogue":"Pilleur de tombes"}
const TARGETS = {"self":"Soi", "single_enemy":"Un ennemi", "all_enemies":"Tous les ennemis", "random_enemy":"Ennemi aléatoire"}
const OPS = {"damage":"Dégâts", "gain_block":"Armure", "draw":"Pioche", "next_attack":"Prochaine attaque"}
var piles := {}
var stats: Dictionary
var armor := 0
var turn: C.Effects
var critical_bonus := 0
var in_combat := false
var multi := false

# Chaque ligne possède sa projection. Aucun tableau de pile du combat ne sort de ce constructeur.
func _init(deck: Dictionary, hero: Dictionary, fight: C = null, gold := 0, content := {}) -> void:
	in_combat = fight != null
	stats = fight.stats() if fight else hero.stats.duplicate()
	var catalog := fight.catalog if fight else preload("res://src/class_unlocks.gd").apply_to(C.Catalog.revision(deck.catalog_version),content)
	var effects := fight.effects if fight else C.Effects.new(C.Passives.for_hero(hero))
	turn = effects
	critical_bonus = effects.critical_bonus()
	var by_id := {}
	var races := Rules.Races.catalog(Rules.STAT_KEYS)
	var owned := {}
	var active := {}
	var single := ""
	piles.deck = []
	for item in deck.instances:
		owned[item.instance_id] = item
	var items: Array = fight.deck.instances.duplicate() if fight else deck.instances.duplicate()
	if fight:
		armor = fight.block
		var targets := fight.living_targets()
		multi = fight.group and targets.size() > 1
		if fight.group and targets.size()==1: single = targets.front()
		for item in items: active[item.instance_id] = true
		for item in deck.instances:
			if not active.has(item.instance_id): items.append(item)
	for item in items:
		var id: int = item.instance_id
		var model: Dictionary = catalog.models[item.card_id]
		var spell := fight.casting.find(id) if fight else {}
		var plan: Dictionary
		if not spell.is_empty():
			plan = fight.spell_preview(id)
		elif fight and active.has(id):
			plan = fight.plan_instance(model,id,false,single)
		else:
			plan = C.Resolver.plan(model,stats,armor,effects,{},{},false,id,false,false,{"gold":gold})
		var row := {"number":id,"name":model.name,"cost":plan.cost,"type":TYPES.get(model.type,model.type),
			"plan":plan,"model":model,"temporary":not owned.has(id) or item.get("temporary",false)}
		if model.get("curse",false):
			row.curse = true
			row.type = "Malédiction"
			row.origin = "Combat" if row.temporary else "Stèle"
		if model.has("class_id"): row.origin = CLASSES[model.class_id]
		for race in catalog.race_cards:
			if catalog.race_cards[race] == model.id and races.has(race): row.origin = races[race].name
		if model.has("rarity"): row.rarity = {"common":"Commune","rare":"Rare","legendary":"Légendaire"}.get(model.rarity,model.rarity)
		if item.get("upgrade_id") != null: row.upgrade = item.upgrade_id
		if not spell.is_empty():
			var target: String = C.Data.WATCHER.name
			var mode: String = C.Resolver.delayed(model).target
			if mode != "single_enemy":
				target = TARGETS[mode]
			elif fight.group:
				var unit := fight.formation.find(spell.target)
				target = "À rediriger" if unit.is_empty() or unit.hp <= 0 else "Cible %d" % (unit.slot+1)
			var remaining := "1 tour restant" if spell.remaining == 1 else "%d tours restants" % spell.remaining
			row.spell = "%s · %s · déjà payé" % [target,remaining]
		by_id[id] = row
		if not row.temporary: piles.deck.append(row)
	if fight:
		for key in ["draw","discard","exhausted","casting","pacts"]:
			piles[key] = []
		for id in fight.draw_pile: piles.draw.append(by_id[id])
		for id in fight.discard: piles.discard.append(by_id[id])
		for id in fight.exhausted: piles.exhausted.append(by_id[id])
		for entry in fight.casting.entries: piles.casting.append(by_id[entry.instance_id])
		for source in fight.effects.pacts: piles.pacts.append(by_id[source.instance_id])
		# Même la représentation intermédiaire ne conserve pas l’ordre de pioche.
		piles.draw.sort_custom(func(a,b): return a.number < b.number)

func fields(key: String) -> Array:
	return FIELDS.keys().filter(func(field): return piles[key].any(func(row): return row.has(field)))

func select(key: String, order := "number", descending := false, search := "", filters := {}) -> Array:
	var rows := []
	var query := search.strip_edges()
	for row in piles[key]:
		if not query.is_empty() and row.name.findn(query) < 0 and query != "#"+str(row.number): continue
		if filters.keys().all(func(field): return row.get(field) == filters[field]): rows.append(row)
	rows.sort_custom(func(a,b):
		if not a.has(order) or not b.has(order):
			if a.has(order) != b.has(order): return a.has(order)
		elif a[order] != b[order]:
			return a[order] > b[order] if descending else a[order] < b[order]
		return a.number < b.number)
	return rows

func details(row: Dictionary) -> String:
	var m: Dictionary = row.model
	var p: Dictionary = row.plan
	var lines := PackedStringArray()
	lines.append("Exemplaire n°%d   ·   %s" % [row.number,row.type])
	for field in ["origin","rarity","upgrade"]:
		if row.has(field): lines.append(FIELDS[field]+"   ·   "+str(row[field]))
	if row.temporary: lines.append("Temporaire · ce combat seulement")
	if row.has("spell") and m.has("duality"):
		m = C.Resolver.delayed(m)
	if m.get("unplayable",false):
		lines.append("Injouable")
	else:
		lines.append("%d énergie   ·   %s" % [p.cost,TARGETS.get(m.target,m.target)])
	if p.has("gold_cost"): lines.append("Coût actuel   ·   %d PO" % p.gold_cost)
	if p.has("chance_d20") and m.id != "rogue.c07":
		lines.append("D20 ≥ 11   ·   %d %% par dé" % p.chance_d20)
	if p.get("sacrifice",0) > 0 and not row.has("spell"):
		lines.append("Sacrifice   ·   %d PV" % p.sacrifice)
	if p.discount: lines.append("Réduction actuelle de %d énergie" % p.discount)
	if row.has("spell"): lines.append(row.spell)
	if m.has("delay"):
		var delay := "1 tour" if m.delay == 1 else "%d tours" % m.delay
		lines.append("Incantation · délai initial de %s. Valeurs recalculées à la résolution." % delay)
	if m.has("pact"):
		lines.append("Pacte · actif jusqu’à la fin du combat. " + ("Unique." if m.pact.get("mode")=="unique" else "Cumulable."))
	if "exhaust" in p.keywords or m.has("pact"): lines.append("Épuisement · ne revient plus en main durant ce combat.")
	if m.has("description"): lines.append(m.description)
	elif not p.hint.is_empty() and not m.has("delay") and not p.has("focus"): lines.append(p.hint)
	lines.append("")
	for effect in m.effects:
		if effect.op == "focus":
			lines.append("Accélère une incantation de 1 tour. Sinon, pioche puis défausse une carte au choix.")
			continue
		if m.has("description") and not effect.value.has("source"): continue
		var title: String = OPS.get(effect.op,effect.op)
		if effect.op == "apply_status":
			var status: Dictionary = C.Statuses.catalog()[effect.status_id]
			title = status.name + (" sur soi" if effect.get("target",m.target)=="self" else " sur la cible")
			lines.append(status.description)
		var v: Dictionary = effect.value
		var formula := str(v.base)
		if v.has("source"):
			var state: bool = v.source == "state"
			var label: String = {"block":"Armure","attacks":"Attaques jouées","sacrificed":"PV sacrifiés"}[v.key] if state else Rules.STAT_LABELS[v.key]
			var current: int = armor if state else stats[v.key]
			if state and v.key != "block": current = turn.get(v.key)
			var bonus := "⌊%d × %d / %d⌋" % [current,v.factor,v.divisor]
			if v.has("cap"): bonus = "min(%s, %d)" % [bonus,v.cap]
			formula += " + %s = %d" % [bonus,C.Resolver.amount(v,stats,armor,turn)]
			lines.append("%s   ·   %d" % [label,current])
		if effect.get("when") == "critical": title += " sur critique"
		if effect.get("when") == "casting": title += " si incantation"
		lines.append(title+"   ·   "+formula)
		if effect.has("unarmored_bonus"): lines.append("+%d sans armure" % effect.unarmored_bonus)
	if p.bonus_damage: lines.append("Bonus d’attaque inclus   +%d" % p.bonus_damage)
	if p.has("critical"):
		var parts := PackedStringArray(["Base %d %%" % m.critical.base_chance])
		if m.critical.get("use_luck",false):
			parts.append("Chance %d (%+d pts)" % [stats.luck,C.Effects.luck_modifier(stats.luck)])
		if critical_bonus: parts.append("Passif %+d pts" % critical_bonus)
		lines.append(" · ".join(parts))
		lines.append("Critique %d %%   ·   %d dégâts (×%s)" % [p.critical.chance,p.critical_damage,str(float(p.critical.factor)/p.critical.divisor)])
	if p.attack:
		if p.has("damage_min"):
			lines.append("Aperçu   ·   %d à %d dégâts avant absorption" % [p.damage_min,p.damage_max])
		else:
			lines.append("Aperçu   ·   %d dégâts avant absorption" % p.damage)
		if multi and not row.has("spell"): lines.append("Hors statuts propres à chaque cible.")
	if p.has("block_min"): lines.append("Armure obtenue   +%d ou +%d" % [p.block_min,p.block_max])
	elif p.block: lines.append("Armure obtenue   +%d" % p.block)
	return "\n".join(lines)
