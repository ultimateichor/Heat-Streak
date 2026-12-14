extends Enemy
const SWARM_SCENE = preload("res://Enemies/SWenemy.tscn")

func _physics_process(delta: float) -> void:
	player = GameManager.player
	if not is_instance_valid(player):
		return

	update_target_position(player.global_position)
	var next_path_position: Vector2 = nav_agent.get_next_path_position()
	nav_agent.velocity = global_position.direction_to(next_path_position)
	look_at(player.global_position)

func _on_timer_timeout() -> void:
	spawn_minion()

func spawn_minion() -> void:
	
	var SWARM = SWARM_SCENE.instantiate()
	
	
	SWARM.global_position = global_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	
	 
	get_tree().current_scene.add_child(SWARM)
func update_target_position(target_pos: Vector2):
	nav_agent.target_position = target_pos


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if knockback.length() > 10.0:
		velocity = knockback
		knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery * get_physics_process_delta_time())
	elif not damageTime:
		velocity = Vector2.ZERO
	else:
		velocity = velocity.move_toward(safe_velocity * move_speed, 12.0)
	move_and_slide()
