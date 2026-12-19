extends RefCounted

const Catalog = preload("res://src/card_catalog.gd")

# Les piles ne contiennent que les identifiants. Les données sont déjà sérialisables.
static func create(deck: Dictionary, card_id: String) -> int:
	var id: int = deck.next_instance_id
	deck.instances.append({"instance_id": id, "card_id": card_id, "upgrade_id": null})
	deck.next_instance_id += 1
	return id

static func initial(catalog: Dictionary, race_id := "") -> Dictionary:
	var deck := {"deck_id": catalog.deck_id, "catalog_version": catalog.version,
		"next_instance_id": 0, "instances": []}
	for card_id in catalog.order:
		create(deck, card_id)
	if not catalog.race_cards.is_empty():
		create(deck, catalog.race_cards[race_id])
	return deck

static func find(deck: Dictionary, id: int) -> Dictionary:
	for item in deck.instances:
		if item.instance_id == id:
			return item
	return {}

static func valid(deck: Dictionary, catalog: Dictionary) -> bool:
	if not deck.get("instances") is Array or not deck.get("next_instance_id") is int:
		return false
	# Seule la création fixe la composition. Une suppression peut laisser des trous.
	if deck.instances.is_empty():
		return false
	var fixed: bool = catalog.race_cards.is_empty()
	if fixed and (deck.instances.size() != catalog.order.size() or deck.next_instance_id != deck.instances.size()):
		return false
	var seen := {}
	for i in deck.instances.size():
		var item = deck.instances[i]
		if not item is Dictionary or not item.get("instance_id") is int or not catalog.models.has(item.get("card_id")):
			return false
		var id: int = item.instance_id
		if id < 0 or id >= deck.next_instance_id or seen.has(id):
			return false
		seen[id] = true
		if fixed and (id != i or item.card_id != catalog.order[i]):
			return false
		if item.get("upgrade_id") != null and not Catalog.identifier(item.upgrade_id):
			return false
	return true
