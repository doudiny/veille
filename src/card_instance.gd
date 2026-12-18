extends RefCounted

const Catalog = preload("res://src/card_catalog.gd")

# Les piles ne contiennent que les identifiants. Les données sont déjà sérialisables.
static func create(deck: Dictionary, card_id: String) -> int:
	var id: int = deck.next_instance_id
	deck.instances.append({"instance_id": id, "card_id": card_id, "upgrade_id": null})
	deck.next_instance_id += 1
	return id

static func initial(catalog: Dictionary) -> Dictionary:
	var deck := {"deck_id": Catalog.DECK_ID, "catalog_version": catalog.version,
		"next_instance_id": 0, "instances": []}
	for card_id in catalog.order:
		create(deck, card_id)
	return deck

static func valid(deck: Dictionary, catalog: Dictionary) -> bool:
	if not deck.get("instances") is Array or not deck.get("next_instance_id") is int:
		return false
	# Le prototype ne permet encore aucune addition ou suppression en cours de partie.
	if deck.instances.size() != catalog.order.size() or deck.next_instance_id != deck.instances.size():
		return false
	for i in deck.instances.size():
		var item = deck.instances[i]
		if not item is Dictionary or item.get("instance_id") != i or item.get("card_id") != catalog.order[i]:
			return false
		if item.get("upgrade_id") != null and not Catalog.identifier(item.upgrade_id):
			return false
	return true
