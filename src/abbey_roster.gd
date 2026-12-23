extends RefCounted

# Extension de la distribution v3. Les groupes de duel restent utilisables
# depuis le bestiaire, les compositions ci-dessous sont propres à l’aventure.
const VERSION = 3
const GROUPS = {
	"mourning_bell":{"name":"Le glas des oubliés","positions":["bell_ringer","mourner"],"category":"ordinary"},
	"grave_lament":{"name":"Le deuil des fosses","positions":["mourner","undertaker"],"category":"ordinary"},
	"bound_copy":{"name":"Les archives scellées","positions":["chain_monk","blind_copyist"],"category":"ordinary"},
	"wax_seal":{"name":"Le sceau de cire","positions":["wax_child","blind_copyist","wax_child"],"category":"ordinary"},
	"silent_wake":{"name":"La veillée muette","positions":["mourner","bearer"],"category":"ordinary"},
	"ash_guard":{"name":"La garde des cendres","positions":["choir_knight","ash_sister"],"category":"ordinary"},
	"confession":{"name":"L’aveu des pénitents","positions":["penitent","confessor","penitent"],"category":"ordinary"},
	"broken_hymn":{"name":"L’hymne brisé","positions":["headless_saint","dissonant_cantor"],"category":"ordinary"},
	"lost_relic":{"name":"La relique égarée","positions":["headless_saint","mourner"],"category":"ordinary"},
	"last_choir":{"name":"Le dernier refrain","positions":["choir_knight","dissonant_cantor","wax_child"],"category":"ordinary"},
	"erased_oath":{"name":"Les vœux effacés","positions":["blind_copyist","confessor"],"category":"ordinary"}
}
const EXTRA = {
	"first":{"mourner":1},
	"early":{"mourner":1,"mourning_bell":1,"grave_lament":1},
	"middle":{"bound_copy":1,"wax_seal":1,"silent_wake":1},
	"late":{"ash_guard":10,"confession":10,"broken_hymn":10,"lost_relic":10,"last_choir":10,"erased_oath":10}
}
# Distribution v7 des salles ordinaires non réservées.
const DUO_CHANCE = {4:70,5:90}
const HARD_CHANCE = {7:40,8:55,9:70,10:85}
const HARD = ["bound_copy","wax_office","hound_keeper","grave_watch"]
const DELAYED = ["grave_pack","bound_choir"]
const WINDOWS = {"executioner":[4,9],"matron":[5,11],"prior":[6,13],"name_devourer":[8,14],"twins":[10,14]}

static func valid(e: GDScript) -> bool:
	if not e.valid_choir(e.choir): return false
	for id in GROUPS:
		if e.trials.has(id) or e.catalog.groups.has(id) or e.abbey.groups.has(id): return false
	for area in EXTRA:
		var bounds: Array = e.SIZES[area]
		for id in EXTRA[area]:
			if e.abbey.pools[area].has(id) or not e.positive(EXTRA[area][id]): return false
			var group: Dictionary = e.group(id)
			if group.get("category") != "ordinary": return false
			var members: Array = group.positions
			if members.size() < bounds[0] or members.size() > bounds[1] or members.count("dissonant_cantor") > 1:
				return false
			for model in members:
				if not e.models.has(model): return false
				if model in e.CEMETERY or model == "mourner": continue
				if area in ["middle","late"] and (model in e.CLOISTER or model == "blind_copyist"): continue
				if area != "late" or model not in ["choir_knight","dissonant_cantor","confessor","headless_saint"]:
					return false
	for id in WINDOWS:
		if e.group(id).get("category") != "elite": return false
	return true

# Tirer les identités avant les emplacements pour ne pas favoriser les fenêtres
# les plus larges. Les trois rangs sont choisis ensemble, sans boucle de rejet.
static func ranks(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pool := WINDOWS.keys()
	var chosen := []
	for i in 3:
		chosen.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	var choices: Array[Vector3i] = []
	var a: Array = WINDOWS[chosen[0]]
	var b: Array = WINDOWS[chosen[1]]
	var c: Array = WINDOWS[chosen[2]]
	for x in range(a[0],a[1]+1):
		for y in range(b[0],b[1]+1):
			if absi(x-y) < 2: continue
			for z in range(c[0],c[1]+1):
				if absi(x-z) >= 2 and absi(y-z) >= 2:
					choices.append(Vector3i(x,y,z))
	if choices.is_empty(): return {}
	var positions := choices[rng.randi_range(0,choices.size()-1)]
	var result := {}
	for i in 3:
		result[chosen[i]] = positions[i]
	return result
