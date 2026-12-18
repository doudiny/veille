extends RefCounted

const WATCHER = {"id": "watcher", "name": "Guetteur", "max_hp": 38, "attacks": [6, 10, 4]}

const CARDS = {
	"bash": {"name": "Heurt du bouclier", "cost": 1, "attack": true},
	"guard": {"name": "Garde", "cost": 1, "attack": false},
	"counter": {"name": "Contre", "cost": 2, "attack": true},
}

# L’indice dans le deck identifie un exemplaire, la valeur son modèle.
const DECK = [
	"bash", "bash", "bash", "bash",
	"guard", "guard", "guard", "guard",
	"counter", "counter",
]
