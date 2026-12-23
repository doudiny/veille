extends RefCounted

const Legacy = preload("res://tests/behavior_checks.gd")
const Sim = Legacy.Sim
const Pilot = Sim.Pilot
const Tactics = Pilot.Tactics
const Q = Legacy.Bestiary
const Choir = Legacy.World.Choir
const SAMPLE := 2000
const PROFILE := "intermediate"

static func check() -> bool:
	assert(policies() and frequencies() and priorities())
	assert(pairs() and execution() and prior() and bell())
	return true

static func policies() -> bool:
	var limit := Sim.Witness.ACTION_LIMIT
	for version in [7,8]:
		var args := ["1","2",PROFILE,"rogue","runs",str(version),"special"]
		var expected := "modern" if version == 8 else "classic"
		assert(Sim.parse(PackedStringArray(args)).policy == expected)
		assert(Sim.parse(PackedStringArray(args+["unknown"])).is_empty())
		var normal := Sim.run_one(2,0,PROFILE,false,limit,version,true)
		for mode in ["classic","modern"]:
			assert(Sim.parse(PackedStringArray(args+[mode])).policy == mode)
			var row := Sim.run_one(2,0,PROFILE,false,limit,version,true,mode)
			assert(row.result in ["death","complete"])
			if expected == mode: assert(normal == row)
			assert(row == Sim.run_one(2,0,PROFILE,false,limit,version,true,mode))
	var f := Q.battle("twins",9,0)
	var witness := Pilot.new(PROFILE,9)
	var modern := Pilot.new(PROFILE,9,true)
	assert(witness.options(f).is_empty())
	var initial := f.snapshot().duplicate(true)
	var streams := Legacy.random_states(f)
	var state := modern.snapshot().duplicate(true)
	var strategy := modern.options(f)
	var action := modern.plan(f)
	assert(modern.plan(f) == action and modern.options(f) == strategy)
	assert(f.snapshot() == initial and Legacy.random_states(f) == streams and modern.snapshot() == state)
	var other := Q.battle("twins",9,0)
	other.draw_pile.reverse()
	assert(modern.plan(other) == action and modern.decide(f))
	assert(modern.options(f).priority == strategy.priority)
	var copy := Pilot.new(PROFILE,12,true)
	assert(copy.restore(modern.snapshot()) and copy.plan(f) == modern.plan(f))
	return true

# Graines fixées. La tolérance de cinq écarts types porte sur une fréquence
# de décision du pilote, jamais sur le taux de victoire de la classe.
static func rate(hits: int, p: float) -> bool:
	return absf(hits-SAMPLE*p) <= 5*sqrt(SAMPLE*p*(1-p))

static func frequencies() -> bool:
	var widow := Q.battle("candle_widow")
	var twins := Q.battle("twins")
	var matron := Q.battle("matron")
	var executioner := Q.battle("executioner")
	assert(Q.step(widow) and Q.step(executioner) and Q.step(executioner))
	var counts := {"pit_hound":0,"one":0,"matron":0,"eraser":0,"interrupt":0}
	for i in Pilot.PROFILES.size():
		var paired := 0
		var child := 0
		var profile: String = Pilot.PROFILES[i]
		for seed_value in range(1,SAMPLE+1):
			var p := Pilot.new(profile,seed_value,true)
			var old := Pilot.new(profile,seed_value)
			var first := p.options(widow)
			assert(first.priority in ["child",""] and p._roll() == old._roll())
			paired += int(first.pair)
			child += int(first.priority == "child")
			if profile == PROFILE:
				var target: String = p.options(matron).priority
				assert(target in ["pit_hound","one","matron"])
				counts[target] += 1
				counts.eraser += int(p.options(twins).priority == "eraser")
				counts.interrupt += int(p.options(executioner).interrupt)
		assert(rate(paired,[0.25,0.60,0.90][i]) and rate(child,[0.15,0.35,0.65][i]))
		print("Pilote ",profile," · paires ",paired," · Enfant ",child," / ",SAMPLE)
	assert(rate(counts.pit_hound,0.50) and rate(counts.one,0.35) and rate(counts.matron,0.15))
	assert(rate(counts.eraser,0.50) and rate(counts.interrupt,0.50))
	print("Pilote intermédiaire · stratégies sur ",SAMPLE," graines · ",counts)
	return true

static func plan(f: Q.C, priority := "", pair := false, interrupt := false) -> Dictionary:
	return Tactics.select_action(f,PROFILE,99,{"priority":priority,"pair":pair,"interrupt":interrupt})

static func priorities() -> bool:
	var f := Q.battle("twins",9,0)
	f.hand.assign([0])
	assert(plan(f).context.target == "foe_1" and plan(f,"eraser").context.target == "foe_2")
	f = Q.battle("matron",9,0)
	f.hand.assign([0])
	assert(plan(f,"one").context.target in ["foe_1","foe_3"] and plan(f,"matron").context.target == "foe_2")
	Choir.hit(f,0,999)
	assert(plan(f,"one").context.target == "foe_2" and plan(f,"pit_hound").context.target == "foe_3")
	f = Q.battle("candle_widow",9,0)
	assert(Q.step(f))
	f.hand.assign([0])
	assert(plan(f).context.target == "foe_2" and plan(f,"child").context.target == "foe_4")
	Choir.hit(f,3,999)
	return plan(f,"child").context.target == "foe_1"

static func pairs() -> bool:
	for hero in 3:
		var f := Q.battle("pit_hound",9,hero)
		f.hand.assign([0,1,4])
		f.hp = 1
		f.energy = 2
		var damage: int = f.preview(0,"foe_1").damage
		f.enemy_hp = damage*2
		var initial := f.snapshot().duplicate(true)
		var action := plan(f,"",true)
		assert(action.context.get("pair",false) and action.context.card in [0,1])
		assert(not plan(f).context.get("pair",false) and f.snapshot() == initial)
		f.energy = 1
		assert(not plan(f,"",true).context.get("pair",false))
		f.energy = 2
		f.enemy_block = 1
		assert(not plan(f,"",true).context.get("pair",false))
		f.enemy_block = 0
		f.hand.assign([0,4])
		assert(not plan(f,"",true).context.get("pair",false))
		# Une mise à mort en un seul coup reste prioritaire.
		f.hand.assign([0,1,4])
		f.enemy_hp = damage
		action = plan(f,"",true)
		assert(not action.context.get("pair",false) and action.context.card in [0,1])
	var pack := Q.battle("pit_pack",9,0)
	pack.hand.assign([0,1,4])
	pack.formation.units[0].hp = 2*pack.preview(0,"foe_1").damage
	return not plan(pack,"",true).context.get("pair",false)

static func execution() -> bool:
	var f := Q.battle("executioner",9,0)
	assert(Q.step(f) and Q.step(f))
	f.hand.assign([0,4])
	f.energy = 1
	f.hp = 20
	Choir.hit(f,0,19)
	assert(f.intentions().foe_1.intent == "execute" and plan(f).context.card == 4)
	var action := plan(f,"",false,true)
	assert(action.context.card == 0 and f.play(0,"foe_1"))
	return f.intentions().foe_1.intent == "stagger"

static func prior() -> bool:
	var f := Q.battle("prior",9,0)
	assert(Q.step(f))
	f.hand.assign([4])
	f.energy = 1
	var old := Tactics.select_action(f,PROFILE,99)
	var action := plan(f)
	assert(action.context.loss > 0 and action.context.card == 4)
	assert(action.context.score == 5*mini(f.preview(4).block,action.context.loss))
	if old.kind == "play": assert(old.context.score == action.context.score-19)
	f.block = 30
	return plan(f).kind == "pass"

static func bell() -> bool:
	var f := Q.battle("great_ringer",9,0)
	for i in 5: assert(Q.free_play(f))
	assert(Q.step(f) and Q.free_play(f) and Q.step(f))
	f.hand.assign([0])
	f.enemy_hp = 96
	assert(Tactics.select_action(f,PROFILE,99).kind == "pass" and plan(f).kind == "play")
	f.enemy_hp = 190
	assert(plan(f).kind == "pass")
	f.hp = 1
	return plan(f).kind == "play"
