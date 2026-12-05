class_name Level
extends Node2D

signal cleared
signal points_scored(amount: int)
signal spawn_requested(amount: int, spawn_position: Vector2)

var brick_obj := preload("res://scenes/bricks/brick.tscn")
var hard_brick_obj := preload("res://scenes/bricks/hard_brick.tscn")
var bomb_brick_obj := preload("res://scenes/bricks/bomb_brick.tscn")
var spawner_brick_obj := preload("res://scenes/bricks/spawner_brick.tscn")

var bricks_count := 0

var levels : Array[Array] = [[
	"0*0000000",
	"0000  000",
	"0* 00*000",
	" 0*000@00",
	"002000 00", 
	"000 00200",
	"00020*000",
	"0@00*00*0",
], [
	"00020*0 0",
	"0@020*000",
	"00@ 0*000",
	"0*020*0*0",
	"00 20*0@0",
	"00020*000",
	"0*@*0*000",
	"0*02@*00*",
]]

var current_level_index : int = -1

func _ready() -> void:
	load_next_level()

func has_nex_level() -> bool:
	return current_level_index < levels.size() - 1

func load_next_level() -> void:
	if has_nex_level():
		current_level_index += 1
		var level : Array = levels[current_level_index]
		var br_rows := 8
		var br_cols := 9
		var top_left := Vector2(20,20)
		
		for y in br_rows:
			for x in br_cols:
				var brick : Brick
				if level[y][x] == "0": 
					brick = brick_obj.instantiate()
				elif  level[y][x] == "2":
					brick = hard_brick_obj.instantiate()
				elif  level[y][x] == "*":
					brick = bomb_brick_obj.instantiate()
				elif  level[y][x] == "@":
					brick = spawner_brick_obj.instantiate()
				if brick != null:
					bricks_count += 1
					brick.destroyed.connect(on_brick_destroyed)
					brick.position = top_left + Vector2(20 * x, 10 * y)
					add_child(brick)

func on_brick_destroyed(brick: Brick) -> void:
	bricks_count -= 1
	points_scored.emit(brick.points)
	if brick.balls_spawned > 0:
		spawn_requested.emit(brick.balls_spawned, brick.position)
	if bricks_count == 0:
		cleared.emit()
