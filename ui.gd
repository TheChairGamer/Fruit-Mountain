extends CanvasLayer

@export var wait_time: float = 0.5
@export var dialouges: Array[String]
@export var speaker: Array[String]

@export var normal_cutscene: bool = false

var dialogue_box_target: float = 0

var in_dialogue: bool = false

func _ready() -> void:
	await get_tree().create_timer(wait_time).timeout
	if normal_cutscene:
		for x in dialouges.size():
			if speaker[x] == "player":
				dialogue_box_target = 224
			else:
				dialogue_box_target = 0
			$ColorRect/DialogueBox.text = dialouges[x]
			for y in dialouges[x].length():
				$ColorRect/DialogueBox.visible_characters += 1
				await get_tree().create_timer(0.01).timeout
			while !Input.is_action_just_pressed("Dialogue"):
				await get_tree().create_timer(0.01).timeout
			$ColorRect/DialogueBox.visible_characters = 0
		$ColorRect/DialogueBox.text = ""
		LevelManager.intro_cutscene_done = true

func _process(_delta: float) -> void:
	$ColorRect.position.x = lerp($ColorRect.position.x, dialogue_box_target, 0.2)
