class_name Brick
extends StaticBody2D

signal destroyed(brick: Brick)

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var explotion_area: Area2D = $ExplotionArea
@onready var flash_sprite: Sprite2D = $FlashSprite
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var balls_spawned : int = 0
@export var points : int = 10

var health := 0
var is_dying := false

func _ready() -> void:
	health = sprite_2d.vframes

func tack_damage() -> void:
	if not is_dying:
		health -= 1
		squish()
		audio_stream_player_2d.pitch_scale = randf_range(0.8, 1.2)
		audio_stream_player_2d.play()
		var flash_tween := create_tween()
		flash_tween.tween_property(flash_sprite,"modulate:a", 1.0, 0.05)
		flash_tween.tween_property(flash_sprite, "modulate:a", 0.0, 0.2)
		if health > 0:
			sprite_2d.frame += 1
		else :
			is_dying = true
			destroyed.emit(self)
			flash_tween.tween_callback(queue_free)
			exploade_neighbors()

func squish() -> void:
	create_tween().tween_property(sprite_2d, "scale", Vector2(1,1), 1.0).from(Vector2(1.6, 0.6)).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func exploade_neighbors() -> void:
	var neighbors : Array[Node2D] = explotion_area.get_overlapping_bodies()
	for neighbor : Node2D in neighbors:
		if neighbor is Brick and neighbor != self:
			var brick : Brick = neighbor
			brick.tack_damage()
