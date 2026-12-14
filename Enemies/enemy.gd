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
var is_dead := false
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@export var isBoss = false
var walkIsPlaying = false
var attackIsPlaying = false
@export var isSwarm = false

func _ready() -> void:
	walkIsPlaying = true
	UI = get_tree().get_first_node_in_group("UI")
	enemyHealth = maxEnemyHealth


func _physics_process(delta: float) -> void:
	if !isSwarm:
		_play_ani()
	player = GameManager.player
	if not is_instance_valid(player):
		return

	update_target_position(player.global_position)
	var next_path_position: Vector2 = nav_agent.get_next_path_position()
	nav_agent.velocity = global_position.direction_to(next_path_position)
	look_at(player.global_position)

	if damageTime and knockback.length() <= 10.0:
		for area in $Area2D.get_overlapping_areas():
			if area.is_in_group("Player"):
				area.get_parent()._take_damage(enemyDamage, type)
				damageTime = false
				attackIsPlaying = true
				walkIsPlaying = false
				$DamageTimer.start()
				break
				
func _play_ani():
	if attackIsPlaying and !damageTime and !isSwarm:
		attackIsPlaying = false
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.visible = false
		$AnimatedSprite2D2.visible = true
		$AnimatedSprite2D2.play()
	if walkIsPlaying and damageTime and !isSwarm:
		$AnimatedSprite2D2.stop()
		$AnimatedSprite2D2.visible = false
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.play()


func _enemy_take_damage(damage: int) -> void:
	if enemyHealth > 0:
		enemyHealth -= damage
	if enemyHealth <= 0:
		_enemy_die()


func _enemy_die() -> void:
	if is_dead:
		return
	if isBoss:
		UI._killed_boss()
	is_dead = true
	_drop_loot()
	UI.enemiesNeeded -= 1
	queue_free()


#Stops movement and ability to damage until timeout
func _on_damage_timer_timeout() -> void:
	attackIsPlaying = false
	walkIsPlaying = true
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
	if knockback.length() > 10.0:
		velocity = knockback
		knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery * get_physics_process_delta_time())
	elif not damageTime:
		velocity = Vector2.ZERO
	else:
		velocity = velocity.move_toward(safe_velocity * move_speed, 12.0)
	move_and_slide()
