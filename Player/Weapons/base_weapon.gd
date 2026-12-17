class_name Weapon
extends Node2D

@export var bullet_scene: PackedScene
@export var range: float = 1
@export var fire_rate := 0.1       # seconds between shots
@export var damage := 10
@export var bullet_speed := 900.0
@export var automatic := true     
@export var type = false
@export var size = 1
var base_damage
var base_range
var base_fire_rate
var base_bullet_speed
var base_bullet_size

var cooldown := 0.0
var weapon_id: String
@export var sfxPitch = 1
@export var sfxVolume = 1.0


@onready var muzzle: Marker2D = $Muzzle


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	weapon_id = get_parent().name + "/" + name
	base_damage = damage
	base_range = range
	base_fire_rate = fire_rate
	base_bullet_speed = bullet_speed
	#base_bullet_size = bullet_scene.get_scale()
	apply_upgrades()

func apply_upgrades() -> void:
	damage = base_damage + GameManager.get_weapon_upgrade(weapon_id, "damage")
	range = base_range + GameManager.get_weapon_upgrade(weapon_id, "range")
	# maxf keeps the time between shots from dropping below 0.02 seconds,
	# so stacking many fire rate upgrades can't break the weapon.
	fire_rate = maxf(base_fire_rate + GameManager.get_weapon_upgrade(weapon_id, "fire_rate"), 0.02)
	bullet_speed = base_bullet_speed + GameManager.get_weapon_upgrade(weapon_id, "bullet_speed")
	size *= maxf(GameManager.get_weapon_upgrade(weapon_id, "size"), 1)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if cooldown > 0.0:
		cooldown = max(cooldown - delta, 0.0)

func _try_fire(just_pressed: bool) -> void:
	var ready_at: float = GameManager.weapon_ready_at.get(weapon_id, 0.0)
	if GameManager.game_time < ready_at:
		return
	if !automatic && !just_pressed:
		return
	GameManager.weapon_ready_at[weapon_id] = GameManager.game_time + fire_rate
	_fire()
	
func _fire() -> void:
	$AudioStreamPlayer2D.pitch_scale = sfxPitch
	$AudioStreamPlayer2D.volume_db = sfxVolume
	$AudioStreamPlayer2D.play()
	_spawn_bullet(global_rotation)
	
func _spawn_bullet(angle: float) -> Node:
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = muzzle.global_position
	bullet.rotation = angle
	bullet.velocity = Vector2.from_angle(angle) * bullet_speed
	bullet.damage = damage
	bullet.lifetime = range
	bullet.piercing = type
	bullet.scale *= size
	return bullet
