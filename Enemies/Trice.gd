extends Enemy


@export var bullet : PackedScene
@export var playerDistance = 350
@export var fireRate = 1.5
@export var bulletSpeed = 200
var shotCooldown = 0
@export var bullet_scene: PackedScene
@export var distance_variation := 40.0   
@export var orbit_speed := 0.3          
@export var separation_radius := 120.0  
@export var separation_strength := 1.5  

var orbit_angle := 0.0  
var orbit_dir := 1.0     
var my_distance := 0.0

@export var bullet_count: int = 5
@export var spread_angle_degrees: float = 45.0

func _ready() -> void:
	super()
	add_to_group("RangedEnemy")
	orbit_angle= randf() * TAU
	orbit_dir = 1.0 if randf() < 0.5 else -1.0
	my_distance = playerDistance + randf_range(-distance_variation, distance_variation)
	shotCooldown = randf_range(0.0, fireRate)

func _physics_process(delta: float) -> void:
	player = GameManager.player
	if !is_instance_valid(player):
		return
	update_target_position(player.global_position)
	var next_path_position: Vector2 = nav_agent.get_next_path_position()
	nav_agent.velocity = global_position.direction_to(next_path_position)
	look_at(player.global_position)
	if knockback.length() > 10.0:
		velocity = knockback
		knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery * delta)
		move_and_slide()
		return
		
	var to_player: Vector2 = player.global_position - global_position
	var aim_dir := to_player.normalized()
	shotCooldown -= delta
	if shotCooldown <= 0.0:
		attackIsPlaying = true
		shotCooldown = fireRate
		_shoot(aim_dir)
	
func _get_separation() -> Vector2:
	var push := Vector2.ZERO
	for other in get_tree().get_nodes_in_group("RangedEnemy"):
		if other == self:
			continue 
		var offset: Vector2 = global_position - other.global_position
		var dist := offset.length()
		if dist > 0.0 and dist < separation_radius:
			push += offset.normalized() * (1.0 - dist / separation_radius)
	return push
		
func _shoot(direction: Vector2) -> void:
	var bullet = bullet.instantiate()
	
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = $Muzzle.global_position
	bullet.rotation = direction.angle()
	bullet.velocity = direction * bulletSpeed
	bullet.damage = enemyDamage

#func shoot_spread(direction: Vector2) -> void:
	#var base_direction: Vector2 = $Muzzle.global_position.direction_to(direction)
	#var spread_rad: float = deg_to_rad(spread_angle_degrees)
	#var start_angle: float = -spread_rad / 2.0
	#var angle_step: float = spread_rad / max(1, bullet_count - 1)
	#
	#
	#for i in range(bullet_count):
		#var bullet = bullet.instantiate()
		#var current_offset: float = start_angle + (angle_step * i)
		#
		#bullet.global_position = $Muzzle.global_position
		#bullet.direction = base_direction.rotated(current_offset)
		#get_tree().current_scene.add_child(bullet)
func _process(delta) :
	$ProgressBar.value = enemyHealth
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
