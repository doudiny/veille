extends RefCounted

# Démonstrations accessibles uniquement depuis la sélection de profils isolés.
# Le combat est ordinaire. Seul le deck de cinq cartes est préparé en mémoire.
const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const SAMPLES := {
	"rogue":["l08","c07","c08","r04","c07"],
	"mage":["c10","c10","c10","focus","barrier"]
}

static func open(ui) -> void:
	if not ui.sandbox or not ui.map_mode or not ui.ProfileSelector.allowed(ui.profile_base): return
	ui.ProfileSelector.open(ui)
	var line: HBoxContainer = ui.centered_row()
	ui.label_at(line,"D20    ·    Duels sans sauvegarde",16,ui.GOLD)
	ui.button_at(line,"D20 · Pilleur",_start.bind(ui,"rogue"))
	ui.button_at(line,"D20 · Reliquaire",_start.bind(ui,"mage"))

static func _start(ui, key: String) -> void:
	if not ui.sandbox or not ui.map_mode or not ui.ProfileSelector.allowed(ui.profile_base): return
	var options := Rules.generate(ui.run_seed)
	var hero: Dictionary = options.classes.filter(func(h): return h.id == key).front()
	var sample := Rules.start(ui.run_seed,hero,options.artifacts[0])
	var catalog := Combat.Catalog.starting(key)
	var deck := {"deck_id":catalog.deck_id,"catalog_version":catalog.version,
		"next_instance_id":0,"instances":[]}
	for suffix in SAMPLES[key]:
		Combat.Instance.create(deck,key+"."+suffix)
	sample.deck = deck
	sample.dice_trial = true
	ui.trial_active = true
	ui.journey = null
	ui.run = sample
	ui.hero = hero
	ui.combat = Combat.new(sample,ui.run_seed,deck)
	ui.stage.sync(ui.combat,hero.race_id,hero.id)
	ui.show_combat()
