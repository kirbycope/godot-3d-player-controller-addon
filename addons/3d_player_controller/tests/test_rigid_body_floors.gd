extends GutTest

## Purpose: a rigid body the Player stands on is a prop, not a lift. Leaving one must not hand the Player the speed
## of its surface, the way leaving a moving platform does; a snowball rolling away from the Player's legs, its back
## coming up as it turned, used to launch the Player a metre and a half into the air.

const PLAYER_SCENE: PackedScene = preload("res://addons/3d_player_controller/scenes/player.tscn")

var root: Node3D
var player: Player


func before_each() -> void:
	root = Node3D.new()
	add_child_autofree(root)


func _floor(body: PhysicsBody3D) -> PhysicsBody3D:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(20.0, 1.0, 20.0)
	body.add_child(shape)
	body.position.y = -0.5
	root.add_child(body)
	return body


func _stand_on(body: PhysicsBody3D) -> void:
	_floor(body)
	player = PLAYER_SCENE.instantiate()
	root.add_child(player)
	await wait_physics_frames(10)


func test_standing_on_a_rigid_body_takes_none_of_its_speed() -> void:
	var crate := RigidBody3D.new()
	crate.freeze = true # Held still so the Player can settle on it; it is still a RigidBody3D.
	await _stand_on(crate)
	assert_true(player.is_on_floor(), "The Player stands on it")
	assert_true(player.is_touching_rigid_body(), "and knows it is touching a rigid body")
	player.update_movement_and_rotation(1.0 / 60.0)
	assert_true(player._rigid_platform_contact(), "A rigid floor is a prop, not a platform")
	assert_eq(player.platform_floor_layers, 0xFFFFFFFF, "The filter only applies during the move")
	assert_eq(player.platform_on_leave, CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY)


func test_walking_into_a_ball_takes_none_of_its_spin() -> void:
	await _stand_on(StaticBody3D.new())
	var ball := RigidBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	(shape.shape as SphereShape3D).radius = 0.3
	ball.add_child(shape)
	ball.gravity_scale = 0.0
	root.add_child(ball)
	ball.global_position = player.global_position + Vector3(0.0, 0.5, -1.2)
	await wait_physics_frames(2) # Into the physics space before the Player meets it.
	ball.angular_velocity = Vector3(-10.0, 0.0, 0.0) # Its back, toward the Player, coming up as it rolls away.
	var touched: bool = false
	player.controls.current_input_type = Controls.InputType.KEYBOARD_MOUSE
	Input.action_press(&"move_up")
	for step: int in 60:
		await wait_physics_frames(1)
		if player.is_touching_rigid_body():
			touched = true
			player.update_movement_and_rotation(1.0 / 60.0) # The move after the contact is the one that decides.
			assert_false(player._rigid_platform_contact(), "A ball beside the Player is not the floor")
			assert_eq(player.platform_floor_layers, 0xFFFFFFFF)
			assert_eq(player.platform_on_leave, CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY)
			break
	Input.action_release(&"move_up")
	assert_true(touched, "The Player walks into the ball")


func test_standing_on_the_ground_keeps_what_platforms_give() -> void:
	await _stand_on(StaticBody3D.new())
	assert_false(player.is_touching_rigid_body())
	player.update_movement_and_rotation(1.0 / 60.0)
	assert_eq(player.platform_floor_layers, 0xFFFFFFFF, "Anything else still can, so a moving platform carries the Player")
	assert_eq(player.platform_on_leave, CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY, "and off it")


func test_project_platform_policy_survives_moves_on_floor_and_prop() -> void:
	await _stand_on(StaticBody3D.new())
	player.platform_floor_layers = 0
	player.platform_wall_layers = 1 << 4
	player.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY
	await wait_physics_frames(3)
	assert_eq(player.platform_floor_layers, 0)
	assert_eq(player.platform_wall_layers, 1 << 4)
	assert_eq(player.platform_on_leave, CharacterBody3D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY)

	player.global_position.x = 30.0
	var prop := RigidBody3D.new()
	prop.freeze = true
	prop.position.x = player.global_position.x
	_floor(prop)
	await wait_physics_frames(5)
	assert_true(player._rigid_platform_contact())
	assert_eq(player.platform_floor_layers, 0)
	assert_eq(player.platform_wall_layers, 1 << 4)
	assert_eq(player.platform_on_leave, CharacterBody3D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY)


func test_conveyor_carries_only_when_its_layer_is_enabled() -> void:
	var belt := StaticBody3D.new()
	belt.constant_linear_velocity = Vector3(2.0, 0.0, 0.0)
	await _stand_on(belt)
	var carried_from: float = player.position.x
	await wait_physics_frames(8)
	assert_gt(player.position.x - carried_from, 0.1, "The original moving-floor behavior still works")
	player.platform_floor_layers = 0
	var stopped_at: float = player.position.x
	await wait_physics_frames(8)
	assert_almost_eq(player.position.x, stopped_at, 0.02, "A project can disable platform inheritance")
