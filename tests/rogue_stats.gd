extends SceneTree

const Q = preload("res://tests/rogue_card_checks.gd")
const C = Q.C
const N = 1000
const LIMIT = 100

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	quit(0 if measure() else 1)

func measure() -> bool:
	var coins := []
	var paired := []
	var faces := []
	for n in range(1,N+1):
		var f := Q.battle(["c09","r15","r21"],n)
		var base := f.gold
		assert(f.play(10) and f.play(12) and f.choose_rogue(11) and 12 in f.exhausted)
		assert(f.play(11) and 11 in f.exhausted)
		var first := f.gold-base
		coins.append(first)
		assert(f.play(13) and 13 in f.exhausted and f.rogue.corpses == 0)
		assert(first in range(10,31) and f.gold-base-first in range(10,31))
		assert(not f.play(11) and not f.play(13) and f.metrics.kills == 0)
		paired.append(f.gold-base)
		f = Q.battle(["c07"],n)
		assert(f.play(10) and f.last_damage.die == 38-f.enemy_hp)
		faces.append(f.last_damage.die)
	var rows := {"Une fouille":coins,"Deux fouilles":paired,"D20":faces}
	for key in rows:
		var values: Array = rows[key]
		print(key," · graines 1–",N," · min/moyenne/max ",values.min(),"/",float(values.reduce(func(a,b): return a+b,0))/N,"/",values.max())
	assert(coins.min() == 10 and coins.max() == 30 and faces.min() == 1 and faces.max() == 20)
	assert(insurance() and cycles())
	print("OK / Pilleur · gains simples et copiés, D20 CHC 10, paiements mixtes et essais bornés")
	return true

func insurance() -> bool:
	for initial in [0,4,14,15]:
		for victory in [false,true]:
			var f := Q.battle(["r19","c06","c02"])
			f.gold = initial
			var hp := f.hp
			assert(f.play(10) and f.play(11))
			if initial < 15: assert(f.choice.kind == "debt" and f.choose_rogue(1))
			assert(f.block == 12 and f.gold == 0 and hp-f.hp == ceili((15-initial)/5.0))
			if victory:
				f.enemy_hp = 7
				assert(f.play(12) and f.outcome == C.Outcome.VICTORY)
			else: assert(f.end_turn())
			print("Assurance · départ ",initial," PO · sacrifice ",hp-f.hp," PV · ",
				"victoire" if victory else "tour suivant"," · solde ",f.gold," PO · net ",f.gold-initial," PO")
			assert(f.gold == (15 if initial == 15 else 0) and f.rogue.insurance == 0)
	# Redonner seulement les deux mêmes exemplaires. Aucun crédit ou soin artificiel.
	var repeat := Q.battle(["r19","c06"])
	var hp_before := repeat.hp
	var wallets := []
	for turn in 6:
		for id in [10,11]:
			if id not in repeat.hand:
				repeat.draw_pile.erase(id)
				repeat.discard.erase(id)
				repeat.hand.append(id)
			assert(repeat.play(id))
		if not repeat.choice.is_empty(): assert(repeat.choose_rogue(1))
		assert(repeat.end_turn())
		assert(repeat.gold == 0 and repeat.rogue.insurance == 0 and repeat.hp == hp_before-3*(turn+1))
		wallets.append(repeat.gold)
	print("Assurance · six tours arrangés sans élimination · soldes ",wallets," · PV perdus ",hp_before-repeat.hp)
	return true

# État limite construit, sans présumer qu'une route normale permet de réunir la main.
func cycles() -> bool:
	var f := Q.battle(["r17","r21"])
	assert(f.play(11) and f.choose_rogue(10) and f.play(12) and f.play(10))
	assert(f.gold == 30 and f.metrics.kills == 0 and 10 in f.exhausted and 12 in f.exhausted)
	print("Vol copié sans élimination · +",f.gold," PO avant épuisement des deux exemplaires")
	f = Q.battle(["c17"])
	assert(f.fouille() and f.play(10) and not f.fouille() and f.energy == 3)
	# Témoin historique : deux Feintes à 0 énergie, +3 dégâts et pioche 1.
	f = Q.battle(["feint"])
	f.hand.append_array(f.draw_pile)
	f.draw_pile.clear()
	var played := 0
	for i in LIMIT:
		if not f.play(8 if i%2 == 0 else 10): break
		played += 1
	assert(f.effects.next_attack == 3*played and f.energy == 3)
	print("Deux pioches gratuites, main arrangée · ",played,"/",LIMIT," actions, bonus ",f.effects.next_attack)
	for free in [false,true]:
		f = Q.battle(["r21","l09"])
		f.hand.append_array(f.draw_pile)
		f.draw_pile.clear()
		if free:
			assert(f.play(11) and f.choose_rogue(10))
			f._draw(1)
		var gold := f.gold
		var energy := f.energy
		played = 0
		for i in LIMIT:
			if not f.play(10): break
			assert(f.choose_rogue(8))
			var id: int = f.deck.instances.back().instance_id
			assert(f.play(id) and id in f.exhausted)
			played += 1
		assert(f.effects.next_attack == 3*played and f.gold == gold)
		assert(played == 1 and f.energy == energy-int(not free))
		assert(10 in f.exhausted and 10 not in f.hand and 8 in f.hand and not f.play(10))
		print("Copie de pioche · gratuité ",free," · ",played,"/",LIMIT," copies · énergie ",energy," → ",f.energy,
			" · bonus ",f.effects.next_attack," · or net ",f.gold-gold," · carte de copie en main ",10 in f.hand)
	return true
