extends Node

var collectables = []

var total_oranges: int = 0
var level_oranges: int = 0
var max_orange_collect_cooldown: float = 0.5
var orange_collect_cooldown: float = max_orange_collect_cooldown
var max_oranges = {
	"1": 1,
}

var player_last_position = []
var player_last_pos_size = 100

func detect_collectable_place(id, collectable):
	return collectables.size() > id and collectables[id] == collectable
