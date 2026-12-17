extends Node

var player: Player
signal vehicle_unlocked(index: int)
const VEHICLE_NAMES := ["Car", "Helicopter", "Tank", "Jet"]

var currentGameSpeed: float = 0
var defaultGameSpeed: float = 0.5
var shouldSpeedUp: bool = true

var gameStarted: bool = false
var readyToStart: bool = false
var maxPlayerHealth = 100
var currentPlayerHealth = 100

var useHim = false

var highScore : int

var wheel_open := false

const ROBOT_SCENE := "res://Player/Player.tscn"
const VEHICLE_SCENES := [
	"res://Player/Vehicles/Car.tscn","res://Player/Vehicles/Heli.tscn","res://Player/Vehicles/Tank.tscn"
]

var weapon_upgrades := {}

var unlocked_vehicles: Array[int] = []
var selected_vehicle := 0

var debug_unlocks_applied = false

var game_time := 0.0

var weapon_ready_at := {}

func _process(_delta: float) -> void:
	game_time += _delta

func _start_game():
	gameStarted = true
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0

func _end_game():
	weapon_ready_at.clear()
	gameStarted = false
	readyToStart = false
	currentGameSpeed = 0
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0
	
func _reset():
	selected_vehicle = 0
	currentPlayerHealth = maxPlayerHealth
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0
	
func _unlock_vehicle(index: int) -> void:
	if index in unlocked_vehicles:
		return
	unlocked_vehicles.append(index)
	if unlocked_vehicles.size() == 1:
		selected_vehicle = index
	vehicle_unlocked.emit(index)

func _select_vehicle(index: int) -> void:
	if index in unlocked_vehicles:
		selected_vehicle = index
		
func add_weapon_upgrade(weapon_id: String, stat: String, amount: float) -> void:
	# First upgrade for this weapon: create its own empty Dictionary.
	if not weapon_upgrades.has(weapon_id):
		weapon_upgrades[weapon_id] = {}
	var stats: Dictionary = weapon_upgrades[weapon_id]
	# .get(stat, 0.0) = the current bonus, or 0 if this stat has none yet.
	stats[stat] = stats.get(stat, 0.0) + amount


# Returns one stat's total bonus for one weapon (0 if never upgraded).
func get_weapon_upgrade(weapon_id: String, stat: String) -> float:
	# The {} default means "no upgrades for this weapon" if it isn't listed.
	return weapon_upgrades.get(weapon_id, {}).get(stat, 0.0)

func load_images_from_dir(path: String, outArray: Array) -> void:
	if not path.ends_with("/"):
		path += "/"
		
	if DirAccess.dir_exists_absolute(path):
		var dir = DirAccess.open(path)
		if dir:
			dir.list_dir_begin()
			var file_name = dir.get_next()
			
			while file_name != "":
				# Ignore directories and hidden/dot files
				if not dir.current_is_dir() and not file_name.begins_with("."):
					if file_name.ends_with(".remap"):
						file_name = file_name.trim_suffix(".remap")
					if file_name.ends_with(".import"):
						file_name = file_name.trim_suffix(".import")
					# Check for common image extensions
					var ext = file_name.get_extension().to_lower()
					if ext in ["png", "jpg", "jpeg", "svg", "webp"]:
						var full_path = path + file_name
						var texture = load(full_path)
						if texture:
							outArray.append(texture)
							
				file_name = dir.get_next()
			dir.list_dir_end()
			print("Successfully loaded ", outArray.size(), " images.")
		else:
			print("An error occurred when trying to access the path.")
	else:
		print("Path does not exist: ", path)
