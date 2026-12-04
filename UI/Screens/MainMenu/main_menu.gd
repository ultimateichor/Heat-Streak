extends Control
@export var nextRoom : PackedScene


@export var nextRoom1 : PackedScene
@export var nextRoom2 : PackedScene
@export var nextRoom3 : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_choose_next_room()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
		
	var focused_node: Control = get_viewport().gui_get_focus_owner()
	
	if focused_node is HSlider:
		var slider := focused_node as HSlider
		var axis: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		if axis != 0.0:
			var dynamic_range: float = slider.max_value - slider.min_value
			var target_fill_time: float = 2.0
			var speed: float = dynamic_range / target_fill_time
			var engine_delta: float = get_process_delta_time()
			slider.value += axis * speed * engine_delta


func _on_start_pressed() -> void:
	var roomPath = nextRoom.get_path()
	get_tree().change_scene_to_file(roomPath)
	


func _on_quit_pressed() -> void:
	get_tree().quit()

func _get_button():
	$VBoxContainer2/Start.grab_focus() 

func _on_settings_button_down() -> void:
	$VBoxContainer/Volume_Slider.grab_focus() 
	$VBoxContainer2.visible = false
	$VBoxContainer.visible = true
	
func _on_button_pressed() -> void:
	$VBoxContainer2.visible = true
	$VBoxContainer.visible = false
	_get_button()
	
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


	
