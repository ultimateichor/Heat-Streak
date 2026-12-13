extends Control

@export var winCounter : Label
@export var health : Label
@export var counter = 40
@export var healthCounter = 100
var enemiesKilled
@export var enemiesNeeded = 80
@export var nextRoom : PackedScene

@onready var timer = $Timer

@export var nextRoom1 : PackedScene
@export var nextRoom2 : PackedScene
@export var nextRoom3 : PackedScene
@export var bossRoom = false

var winCheck = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("pingus")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GameManager.vehicle_unlocked.connect(_show_unlock)
	winCounter.text = ("Enemies Left: " + str(enemiesNeeded))
	_choose_next_room()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	winCounter.text = ("Enemies Left: " + str(enemiesNeeded))
	if enemiesNeeded <= 0 and winCheck == false and bossRoom == false:
		winCheck = true
		winCounter.text = str("Win")
		# Land animation / walk off time
		
		#await get_tree().create_timer(1.0).timeout
	#	await %ColorRect._fadeOut()
		var roomPath = nextRoom.get_path()
		GameManager._end_game()
		get_tree().change_scene_to_file(roomPath)
		
#	$livesCounter.text = str(livesCounter)

func _decrease_health(amount: int):
	health.text = ("Health: " + str(amount))
	
func _show_unlock(index: int) -> void:
	$CanvasLayer/UnlockMessage.text = GameManager.VEHICLE_NAMES[index] + " unlocked!"
	$CanvasLayer/UnlockMessage.visible = true
	# Wait 3 seconds, then hide it.
	await get_tree().create_timer(3.0).timeout
	$CanvasLayer/UnlockMessage.visible = false
	
func _choose_next_room():
	var level = randi_range(0,2)
	print(level)
	match level:
		0:
			nextRoom = nextRoom1
		1:
			nextRoom = nextRoom2
		2:
			nextRoom = nextRoom3
			
func _killed_boss():
	winCheck = true
	winCounter.text = str("Win")
	# Land animation / walk off time
		
		#await get_tree().create_timer(1.0).timeout
	#	await %ColorRect._fadeOut()
	var roomPath = nextRoom.get_path()
	GameManager._end_game()
	get_tree().change_scene_to_file(roomPath)

	
