extends RefCounted

# Le profil d’origine reste en place. Chaque nouvel essai a son propre dossier,
# y compris pour les sauvegardes de secours et les aventures en pause.
static func allowed(base: String) -> bool:
	return base == "user://sandbox/map" or (base.begins_with("user://tests/") and base.simplify_path() == base)

static func directory(base: String, slot: int) -> String:
	if not allowed(base) or slot < 0:
		return ""
	return base if slot == 0 else base.path_join("essais/%d" % slot)

static func open(ui) -> void:
	var base: String = ui.profile_base
	if not allowed(base) or not ui.sandbox or not ui.map_mode:
		return
	var ids: Array[int] = []
	var folder := DirAccess.open(base.path_join("essais"))
	if folder:
		for key in folder.get_directories():
			if key.is_valid_int() and key.to_int() > 0 and str(key.to_int()) == key:
				ids.append(key.to_int())
	ids.sort()
	ids.reverse()
	var next_id := 1 if ids.is_empty() else ids[0] + 1
	var actions: HBoxContainer = ui.header("Profils de test", "Un nouvel essai commence avec le Guerrier seul. Tes autres aventures restent disponibles.")
	ui.button_at(actions, "Nouvel essai", ui.select_test_profile.bind(next_id))
	ui.button_at(actions, "Retour au sanctuaire", ui.show_classes)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 392
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.page.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	ids.push_front(0)
	for id in ids:
		var label := "Profil habituel" if id == 0 else "Essai n° %d" % id
		var current: bool = id == ui.profile_slot
		ui.button_at(list, label + ("   ·   En cours" if current else ""), ui.select_test_profile.bind(id))
		var button: Button = list.get_child(-1)
		button.custom_minimum_size.x = 360
		button.disabled = current
