extends Area2D

@export var damage := 1
@export var lifetime := 20.0
var type = 2


var velocity = Vector2.ZERO
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
	
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Player"):
		if area.get_parent().currentHealth > 0:
			area.get_parent()._take_damage(damage, type)
			queue_free()
	if area.is_in_group("Destroyable"):
		area.get_parent()._destroy()
		queue_free()
		return

func _on_body_entered(body: Node2D) -> void:
	if !body.is_in_group("Enemy") and !body.is_in_group("Player"):
		queue_free()
