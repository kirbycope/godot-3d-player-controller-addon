extends GutTest

const PLAYER_SCENE: PackedScene = preload("res://addons/3d_player_controller/scenes/player.tscn")
const States = NodeStateMachine.States

var world: Node3D
var player: Player


func before_each() -> void:
	world = Node3D.new()
	add_child_autofree(world)
	_solid_box(Vector3(0, -0.5, 0), Vector3(30, 1, 30))
	player = PLAYER_SCENE.instantiate()
	world.add_child(player)
	await wait_physics_frames(8)


func _box(body: CollisionObject3D, center: Vector3, size: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	body.add_child(collider)
	body.position = center
	world.add_child(body)


func _solid_box(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	_box(body, center, size)
	return body


func _ceiling(bottom: float) -> StaticBody3D:
	return _solid_box(Vector3(0.0, bottom + 0.1, 0.0), Vector3(2.0, 0.2, 2.0))


func _water(x: float) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = player.collision_layer
	area.add_to_group(&"WATER")
	area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			player.enter_water(area))
	area.body_exited.connect(func(body: Node3D) -> void:
		if body == player:
			player.exit_water(area))
	_box(area, Vector3(x, 0, 0), Vector3(4, 4, 4))
	return area


func test_exit_one_water_volume_stays_swimming_in_the_other() -> void:
	var a := _water(3.0)
	var b := _water(5.0)
	player.position.x = 2.0
	await wait_physics_frames(6)
	assert_eq(player.current_water_area, a)
	player.position.x = 4.0
	await wait_physics_frames(6)
	assert_true(a.overlaps_body(player) and b.overlaps_body(player))
	assert_eq(player.current_water_area, b)
	player.position.x = 2.0
	await wait_physics_frames(6)
	assert_true(a.overlaps_body(player) and not b.overlaps_body(player))
	assert_eq(player.current_water_area, a)
	assert_true(player.is_swimming)
	assert_eq(player.current_state, States.SWIMMING)
	player.position.x = -1.0
	await wait_physics_frames(6)
	assert_null(player.current_water_area)
	assert_false(player.is_swimming)


func test_releasing_crouch_waits_for_headroom() -> void:
	var sender = InputSender.new(Input)
	sender.set_auto_flush_input(true)
	sender.action_down("crouch")
	await wait_physics_frames(3)
	assert_eq(player.current_state, States.CROUCHING)
	var crouched_height: float = player.collision_shape.shape.height
	var ceiling := _ceiling((player.initial_collision_shape_height + crouched_height) * 0.5)
	await wait_physics_frames(3)
	sender.action_up("crouch")
	await wait_physics_frames(3)
	assert_eq(player.current_state, States.CROUCHING)
	assert_eq(player.collision_shape.shape.height, crouched_height)
	ceiling.queue_free()
	await wait_physics_frames(5)
	assert_eq(player.current_state, States.STANDING)
	assert_eq(player.collision_shape.shape.height, player.initial_collision_shape_height)


func test_slide_waits_low_until_there_is_room_to_crouch_then_stand() -> void:
	player.animation_tree.active = false
	player.state_machine.travel(player.current_state, States.SLIDING)
	var slide := player.state_machine.get_node("Sliding") as Sliding
	var slide_height: float = player.collision_shape.shape.height
	var low := _ceiling(1.1)
	var high := _ceiling(1.6)
	await wait_physics_frames(3)
	slide._elapsed = Sliding.TIMEOUT
	await wait_physics_frames(3)
	assert_eq(player.current_state, States.SLIDING)
	assert_eq(player.collision_shape.shape.height, slide_height)
	low.queue_free()
	await wait_physics_frames(5)
	assert_eq(player.current_state, States.CROUCHING)
	assert_almost_eq(player.collision_shape.shape.height, player.initial_collision_shape_height * 0.8, 0.001)
	high.queue_free()
	await wait_physics_frames(5)
	assert_eq(player.current_state, States.STANDING)
	assert_eq(player.collision_shape.shape.height, player.initial_collision_shape_height)
