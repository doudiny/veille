extends RefCounted

const SUPPORTED = ["first_attack_discount", "attack_streak", "retain_block", "unhurt_draw", "debuff_damage"]

var effect := ""
var amount := 0
var discount_used := false
var streak := 0

func _init(definition: Dictionary) -> void:
	if not definition.has("requires"):
		effect = definition.get("effect", "")
		amount = definition.get("amount", 0)

# Lecture pure, commune à l’affichage et à la validation de l’action.
func preview(attack: bool, cost: int, damage: int) -> Dictionary:
	if attack:
		match effect:
			"first_attack_discount":
				if not discount_used:
					cost = maxi(0, cost - amount)
			"attack_streak":
				damage += streak * amount
	return {"cost": cost, "damage": damage}

func target_bonus(negative: bool) -> int:
	return amount if effect == "debuff_damage" and negative else 0

func on_card_played(attack: bool) -> void:
	match effect:
		"first_attack_discount":
			if attack:
				discount_used = true
		"attack_streak":
			streak = streak + 1 if attack else 0

func on_turn_start(remaining_block: int, unhurt: bool) -> Dictionary:
	streak = 0
	return {
		"block": mini(remaining_block, amount) if effect == "retain_block" else 0,
		"draw": amount if effect == "unhurt_draw" and unhurt else 0,
	}

func snapshot() -> Dictionary:
	match effect:
		"first_attack_discount":
			return {"discount_used": discount_used}
		"attack_streak":
			return {"streak": streak}
	return {}

func restore(state: Dictionary) -> void:
	discount_used = state.get("discount_used", false)
	streak = state.get("streak", 0)

func valid_state(state: Variant) -> bool:
	if not state is Dictionary:
		return false
	match effect:
		"first_attack_discount":
			return state.get("discount_used") is bool
		"attack_streak":
			return state.get("streak") is int and state.streak >= 0
	return state.is_empty()
