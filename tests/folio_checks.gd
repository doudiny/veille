extends RefCounted

const C = preload("res://src/combat.gd")
const Summary = preload("res://src/card_summary.gd")
const Starts = preload("res://veille_visuals/folio/depart/index.gd")
const Warrior = preload("res://veille_visuals/folio/guerrier/index.gd")
const MageTests = preload("res://tests/mage_general_checks.gd")
const WarriorTests = preload("res://tests/general_checks.gd")
const STATS = {"strength":13,"dexterity":14,"vitality":12,"intelligence":15,"luck":10,"charisma":11}
const ORIGINS = {"warrior":"Guerrier","rogue":"Pilleur","mage":"Reliquaire","race":"Peuple","curse":"Malédiction"}
const MOTIFS = {
	"scroll":["c01","c02","l04","r18","l05"],
	"chest":["c03","c04","r09","r10"],
	"coins":["c05","c06","c13","r11","r14","r19","l06"],
	"d20":["c07","c08","r04","l08"],
	"skull":["c09","c10","c17","r15","r16","l07"],
	"dagger":["c11","c14","c15","c16","c18","r12","r13","r17","r20","r21","l09"]
}
const RANKS = {"common":1,"rare":2,"legendary":3}

# Les cartes de peuple et Souvenir noyé apparaissent dans les trois catalogues.
static func models() -> Dictionary:
	var all := {}
	for version in [2,3,4]:
		var catalog := C.Catalog.revision(version)
		for id in catalog.models:
			if all.has(id):
				assert(id in catalog.race_cards.values() or id == "curse.drowned")
				assert(all[id] == catalog.models[id])
			all[id] = catalog.models[id]
	assert(all.size() == 112)
	return all

static func kind(model: Dictionary) -> String:
	if model.id.begins_with("curse."): return "souvenir"
	if model.get("class_id") == "rogue" and model.has("rarity"):
		for motif in MOTIFS:
			if model.id.trim_prefix("rogue.") in MOTIFS[motif]: return motif
		assert(false,model.id)
	if model.has("rarity"): return "guerrier" if model.class_id == "warrior" else "reliquaire"
	if model.id in ["bash","guard","counter"]: return "fallback"
	return "depart"

static func project(model: Dictionary) -> Dictionary:
	var plan := C.Resolver.plan(model,STATS,0,C.Effects.new({}))
	var before := plan.duplicate(true)
	var data := Summary.build(plan,model)
	assert(plan == before and Summary.build(plan,model) == data,model.id)
	assert(data.id == model.id and data.title == model.name,model.id)
	assert(data.cost is int and data.cost == model.cost,model.id)
	var origin: String = ORIGINS.get(model.id.get_slice(".",0),"Guerrier")
	assert(data.source == origin,model.id)
	var rarity: int = 0 if model.id.begins_with("curse.") else RANKS[model.get("rarity","common")]
	assert(data.rarity == rarity and data.rarity is int,model.id)
	assert(data.disabled is bool and data.disabled == (not plan.reason.is_empty()) and data.upgraded is bool and not data.upgraded,model.id)
	assert(data.cost_label == ("—" if model.id == "curse.greed" else str(model.cost)),model.id)
	if model.id == "curse.greed": assert(data.disabled and data.reason == "Injouable")
	assert(data.value is String and not data.value.strip_edges().is_empty(),model.id)
	assert(data.hint is String and data.extra is String,model.id)
	return data

static func costs() -> bool:
	var f := MageTests.battle(["r03","r12"])
	for energy in [0,1,2]:
		f.energy = energy
		var before := f.snapshot()
		var summary := Summary.build(f.preview(10),f.model_for(10))
		assert(summary.cost == energy and summary.sacrifice == 3*(2-energy) and not summary.disabled)
		assert(str(22 if energy < 2 else 16) in summary.value)
		if energy < 2: assert("%d PV" % (3*(2-energy)) in summary.hint)
		var unavailable := Summary.build(f.preview(11),f.model_for(11))
		assert(unavailable.disabled and unavailable.reason == "Défausse vide")
		assert(before == f.snapshot())
	# Réduction du Reliquaire elfe avant la Surcharge, puis récupération gratuite par Mémoire.
	f = MageTests.M.fight(2)
	f.hand.append(C.Instance.create(f.deck,"mage.r03"))
	f.energy = 1
	var reduced := Summary.build(f.preview(10),f.model_for(10))
	assert(reduced.cost == 1 and reduced.sacrifice == 0 and str(6+f.stats().vitality) in reduced.value)
	f = MageTests.battle(["r12"])
	f.draw_pile.erase(1)
	f.discard.append(1)
	assert(f.play(10) and f.choose_card(1))
	assert(f.model_for(1).cost == 1 and Summary.build(f.preview(1),f.model_for(1)).cost == 0)
	f = WarriorTests.battle(["l02","c01"])
	var tithe := Summary.build(f.preview(10),f.model_for(10))
	assert(tithe.cost == 2 and "5 PV" in tithe.hint and "25" in tithe.value)
	f.block = 28
	var hit := f.preview(11)
	assert("28" in Summary.build(hit,f.model_for(11)).value)
	hit.upgrade_id = "spectral_blade"
	assert(Summary.build(hit,f.model_for(11)).upgraded and not Summary.build(f.preview(11),f.model_for(11)).upgraded)
	return true

static func check() -> bool:
	var counts := {"depart":0,"guerrier":0,"reliquaire":0,"souvenir":0}
	for motif in MOTIFS: counts[motif] = 0
	var all := models()
	for model in all.values():
		var data := project(model)
		var group := kind(model)
		counts[group] += 1
		if group in ["depart","guerrier"]:
			var image: Texture2D = Starts.IMAGES[data.id] if group == "depart" else Warrior.illustration(data.id)
			assert(image.resource_path == "res://veille_visuals/folio/%s/%s.png" % [group,data.id],data.id)
	assert(counts == {"depart":18,"guerrier":24,"reliquaire":29,"souvenir":4,
		"scroll":5,"chest":4,"coins":7,"d20":4,"skull":6,"dagger":11})
	assert(Starts.IMAGES.size() == 18 and Warrior.IMAGES.size() == 24)
	assert(Warrior.illustration("warrior.unknown") == Warrior.FALLBACK and Warrior.illustration("mage.unknown") == null)
	assert(not all.has("warrior.fallback"))
	for old in C.Catalog.revision(1).models.values(): project(old)
	assert(costs())
	print("OK / Reliquaire · 112 modèles, 42 illustrations, trois cartes historiques, coûts et projections")
	return true
