class_name Enemy

extends CharacterBody2D
@export var knockback_recovery := 1500.0
@export var maxEnemyHealth = 30
var enemyHealth
@export var enemyDamage = 25
@export var type = 1
@export var SPEED = 250
@export var move_speed: float = 200.0
var damageTime = true
var knockback := Vector2.ZERO
var player: CharacterBody2D
@export var health_pickup: PackedScene
@export var big_health_pickup: PackedScene
@export_range(0.0, 1.0) var health_drop_chance := 0.2
@export_range(0.0, 1.0) var big_health_drop_chance := 0.05
var UI: Control 
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
func _ready() -> void:
	UI = get_tree().get_first_node_in_group("UI")
	player = get_tree().get_first_node_in_group("Player")
	enemyHealth = maxEnemyHealth

func _physics_process(delta: float) -> void:
	var current_position: Vector2 = self.global_transform.origin
	var next_path_position: Vector2 = nav_agent.get_next_path_position()
	var new_velocity: Vector2 = current_position.direction_to(next_path_position)
	nav_agent.velocity = new_velocity 
	update_target_position(player.global_transform.origin)
	if player: 
		look_at(player.global_position)
func _enemy_take_damage(damage: int) -> void:
	if enemyHealth > 0:
		enemyHealth -= damage
	if enemyHealth <= 0:
		_enemy_die()
		
func _enemy_die() -> void:
	_drop_loot()
	UI.enemiesNeeded -= 1
	queue_free()
#Stops movement and ability to damage until timeout
func _on_damage_timer_timeout() -> void:
	damageTime = true
	
func apply_knockback(force: Vector2) -> void:
	knockback = force
	
func _drop_loot() -> void:
	var roll := randf()
	var scene: PackedScene = null

	if roll < big_health_drop_chance:
		scene = big_health_pickup
	elif roll < big_health_drop_chance + health_drop_chance:
		scene = health_pickup

	if scene == null:
		return

	var pickup = scene.instantiate()
	var level = get_tree().current_scene
	pickup.position = level.to_local(global_position)
	level.add_child.call_deferred(pickup)

func update_target_position(target_pos: Vector2):
	nav_agent.target_position = target_pos

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = velocity.move_toward(safe_velocity * move_speed, 12.0)
	move_and_slide()
