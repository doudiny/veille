extends RefCounted

# Un compteur par départ simulé. L'aventure peut le conserver en mémoire,
# sans référence inverse, sans écriture dans ses données ni dans ses tirages.
const Relics = preload("res://src/event_relics.gd")

var _totals := {}
var _draws := []
var _energy := []
var _block := []
var _tier := 0

func attach(journey) -> void:
	if journey.state.get("special",false):
		journey.artifact_meter = self

func result() -> Dictionary:
	return _totals.duplicate(true)

# Clou et Croc en dégâts bruts avant armure et plafonnement par les PV.
# Obole en PO effectivement versées. Un aperçu ne passe jamais ici.
func grant(id: String, amount: int) -> void:
	if not _totals.has(id):
		_totals[id] = {"triggers":0,"amount":0}
	_totals[id].triggers += 1
	_totals[id].amount += amount

# Soins en PV effectifs. Si les gains simultanés dépassent le maximum,
# attribuer d'abord les places disponibles au Pain, puis au Calice.
func heal(id: String, gross: int, missing: int) -> void:
	grant(id,clampi(missing,0,gross))
	_totals[id].gross = _totals[id].get("gross",0) + gross

# Les pioches supplémentaires terminent la séquence de pioche courante.
# Une interruption, une victoire ou des piles vides peuvent en priver le joueur.
func schedule(id: String) -> void:
	grant(id,0)
	_totals[id].gross = _totals[id].triggers
	_draws.append(id)

func drawn(remaining: int) -> void:
	if _draws.size() > remaining:
		_totals[_draws.pop_front()].amount += 1

func reset_draw() -> void:
	_draws.clear()

func begin_turn(retained: int) -> void:
	reset_draw()
	_energy.clear()
	if _block.size() > retained:
		_block.resize(retained)

# Les points de blocage et d'énergie sont interchangeables. "used" mesure
# les points absorbés ou dépensés après épuisement des points ordinaires.
# Pour deux bonus, imputer les dépenses dans l'ordre des gains.
func _resource(id: String, amount: int, pending: Array) -> void:
	grant(id,amount)
	if not _totals[id].has("used"): _totals[id].used = 0
	for i in amount: pending.append(id)

func energy(id: String) -> void:
	_resource(id,1,_energy)

func block(id: String, amount: int) -> void:
	_resource(id,amount,_block)

func _spend(pending: Array, remaining: int) -> void:
	while pending.size() > maxi(0,remaining):
		_totals[pending.pop_front()].used += 1

func paid(remaining: int) -> void:
	_spend(_energy,remaining)

func absorbed(remaining: int) -> void:
	_spend(_block,remaining)

# Trésor. Une montée de palier constitue un déclenchement. Compter les
# tranches de 100 PO gagnées et perdues, acquisition comprise. Les lectures
# répétées du même solde ne valent aucun déclenchement supplémentaire.
func treasure(gold: int) -> void:
	@warning_ignore("integer_division")
	var tier := maxi(0,gold) / 100
	if tier == _tier: return
	if tier > _tier:
		grant(Relics.TREASURE,tier-_tier)
		if not _totals[Relics.TREASURE].has("drops"):
			_totals[Relics.TREASURE].merge({"drops":0,"fights":0,"steps":0})
	else:
		_totals[Relics.TREASURE].drops += _tier-tier
	_tier = tier

# "steps" additionne les paliers aux entrées de combat avec bonus.
# Il s'agit de points de DEX et de CHC disponibles, pas de dégâts.
func begin_fight() -> void:
	_block.clear()
	if _tier > 0:
		_totals[Relics.TREASURE].fights += 1
		_totals[Relics.TREASURE].steps += _tier
