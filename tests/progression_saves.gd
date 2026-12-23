extends RefCounted

const T = preload("res://tests/map_checks.gd")
const World = preload("res://tests/abbey_world_checks.gd")
const XP = preload("res://src/class_progression.gd")
const Store = T.Store
const Book = Store.Chronicle

static func closed(book: Book, dir: String) -> bool:
	var disk := Store.new(dir)
	assert(disk.save(book))
	var expected := book.document().duplicate(true)
	for i in 2:
		var copy := disk.load_profile()
		assert(not disk.locked and copy.document() == expected,disk.notice)
		assert(copy.resume().is_empty() and not copy.abandon() and copy.document() == expected)
	# Simuler une interruption d’écriture, en conservant la copie de secours.
	var file := FileAccess.open(disk.path,FileAccess.WRITE)
	assert(file)
	file.store_string("{")
	file.close()
	assert(disk.load_profile().document() == expected and not disk.locked)
	return true

# Décoder un document isolé tel qu’il existait avant l’ajout de l’XP.
# Le cas v1 vierge sans somme a son propre traitement dans le lecteur.
static func historical(disk: Store, book: Book, version: int) -> Book:
	assert(disk.path.begins_with("user://tests/"))
	var data := book.document().duplicate(true)
	data.profile.erase("class_xp")
	data.profile.erase("legacy_classes")
	for entry in data.history:
		for field in ["progression","custom_seed","experience"]: entry.erase(field)
	if data.active.has("journey"):
		for field in ["progression","custom_seed"]: data.active.journey.erase(field)
	data.version = version
	if version == 2: data.checksum = JSON.stringify(data).sha256_text()
	assert(disk._replace(disk.path,JSON.stringify(data)))
	var copy := disk.load_profile()
	assert(not disk.locked and copy.active == data.active and copy.history == data.history,disk.notice)
	for id in ["warrior","mage","rogue"]:
		var s := XP.status(copy.profile,id)
		assert(s.level == 1 and s.xp == 0 and s.unlocked == (id == "warrior" or data.profile.started > 0))
	return copy

static func legacy(dir: String) -> bool:
	for version in [1,2]:
		var folder := dir.path_join("vierge_"+str(version))
		assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) == OK)
		var copy := historical(Store.new(folder),Book.new(),version)
		assert(T.Rules.generate_progression(2,copy.profile).classes.all(func(h): return h.id == "warrior"))
	# Une offre déjà payée dans une ancienne v8 doit rester jouable à l’identique.
	var options := T.Rules.generate(2)
	var j := T.J.new(Book.new())
	assert(j.start(T.Rules.start(2,options.classes[0],options.artifacts[1]),8,true))
	assert(j.travel("1c") and World.clear_fight(j) and j.state.mode == "reward")
	var frozen := j.visit.duplicate(true)
	var disk := Store.new(dir.path_join("actif"))
	assert(disk.save(j.book))
	var old := historical(disk,j.book,2)
	var loaded := T.J.new(old)
	loaded.resume()
	assert(loaded.run.hero.id == "rogue" and loaded.run.hero.stats == j.run.hero.stats)
	assert(loaded.run.hero.race_id == j.run.hero.race_id and loaded.run.seed == j.run.seed)
	assert(loaded.visit == frozen and loaded.state.gold == j.state.gold)
	assert(loaded.reward(frozen.offers[0]) and not loaded.reward(frozen.offers[0]))
	assert(old.abandon() and not old.history.back().has("experience"))
	assert(disk.save(old))
	old = disk.load_profile()
	assert(not disk.locked and old.profile.abandons == 1)
	options = T.Rules.generate_progression(2,old.profile)
	var index: int = options.classes.find_custom(func(h): return h.id == "rogue")
	assert(index >= 0)
	loaded = T.J.new(old)
	assert(loaded.start(T.Rules.start(2,options.classes[index],options.artifacts[1]),8,true,true))
	assert(old.profile.legacy_classes and old.profile.class_xp == {"warrior":0,"mage":0,"rogue":0})
	assert(loaded.travel("1c") and old.abandon() and old.profile.class_xp.rogue == 5)
	return closed(old,dir.path_join("migre"))

# Conserver une somme valide pour tester les invariants métier du lecteur.
# Aucun secours dans ces dossiers privés, afin qu’un refus soit observable.
static func rejected(doc: Dictionary, dir: String) -> bool:
	assert(dir.begins_with("user://tests/"))
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir)) == OK)
	var disk := Store.new(dir)
	doc.version = Store.VERSION
	doc.checksum = JSON.stringify(doc).sha256_text()
	var raw := JSON.stringify(doc)
	assert(disk._replace(disk.path,raw))
	disk.load_profile()
	assert(disk.locked and FileAccess.get_file_as_string(disk.path) == raw,dir)
	return true

static func reject_active(book: Book, dir: String) -> bool:
	var doc := book.document().duplicate(true)
	doc.history.back().depth += 1
	assert(rejected(doc,dir.path_join("rang")))
	for field in ["progression","custom_seed"]:
		doc = book.document().duplicate(true)
		doc.active.journey[field] = not doc.active.journey.get(field,false)
		assert(rejected(doc,dir.path_join(field)))
	doc = book.document().duplicate(true)
	doc.history.back().experience = doc.history[0].experience.duplicate(true)
	return rejected(doc,dir.path_join("versement_anticipe"))

static func reject_closed(book: Book, dir: String) -> bool:
	var corrupt := {"class_id":"mage","before":90,"after":105,"gained":10,"depth":2,"boss":true,"unlocked":[]}
	for field in corrupt:
		var changed := book.document().duplicate(true)
		changed.history.back().experience[field] = corrupt[field]
		assert(rejected(changed,dir.path_join("bilan_"+field)))
	var doc := book.document().duplicate(true)
	doc.profile.class_xp.warrior += 5
	assert(rejected(doc,dir.path_join("cumul_faux")))
	doc = book.document().duplicate(true)
	doc.history.back().erase("experience")
	assert(rejected(doc,dir.path_join("bilan_absent")))
	doc = book.document().duplicate(true)
	doc.profile.class_xp.erase("rogue")
	return rejected(doc,dir.path_join("classe_absente"))
