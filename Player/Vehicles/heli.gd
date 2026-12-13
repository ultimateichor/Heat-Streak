extends Player
@onready var transformAni = $Transform

func _ready():
	super()
	_play_transform_ani()

func _shoot_primary():
	pass
func _shoot_secondary():
	pass
func _take_damage(amount: int, type: int) -> void:
	if type == 2:
		amount = amount/1.5
	currentHealth -= amount
	GameManager.currentPlayerHealth = currentHealth
	print(currentHealth)
	UI._decrease_health(currentHealth)
	if currentHealth <= 0:
		_die()


func _on_area_2d_2_body_entered(body: Node2D) -> void:
	canTransform = false
	print("Pingus")


func _on_area_2d_2_body_exited(body: Node2D) -> void:
	canTransform = true
	print("Bitch")
