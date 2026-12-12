class_name SWenemy

extends CharacterBody2D
@export var knockback_recovery := 10000.0
@export var maxEnemyHealth = 5
var enemyHealth
@export var enemyDamage = 5
@export var type = 1
@export var SPEED = 300
@export var move_speed: float = 300.0
var damageTime = true
var knockback := Vector2.ZERO
var player: CharacterBody2D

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
	UI.enemiesNeeded -= 1
	queue_free()
#Stops movement and ability to damage until timeout
func _on_damage_timer_timeout() -> void:
	damageTime = true
	
func apply_knockback(force: Vector2) -> void:
	knockback = force
func update_target_position(target_pos: Vector2):
	nav_agent.target_position = target_pos

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = velocity.move_toward(safe_velocity * move_speed, 12.0)
	move_and_slide()
