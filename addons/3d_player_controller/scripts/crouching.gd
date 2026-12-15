class_name Crouching
extends NodeStateMachine

var _stand_requested: bool = false


## Called when there is an input event.
func _input(event: InputEvent) -> void:

	if not player:
		return

	# Remember a release even if a menu is open. The physics tick waits until play resumes.
	if event.is_action_released(&"crouch"):
		_stand_requested = true
		return
	if event.is_action_pressed(&"crouch"):
		_stand_requested = false
	if player.is_paused or player.is_typing or player.is_ragdolling:
		return

	# Attack; an exhausted Player is catching their breath, and HeavyBreathing has no path into the attack animations
	if event.is_action_pressed(&"attack") and player.inventory.can_player_attack and not player.is_exhausted and player.can_stand():
		player.state_machine.travel(state, States.ATTACKING)
		return

	# Jump
	if event.is_action_pressed(&"jump") and player.can_stand():
		player.is_boxing = false
		player.state_machine.travel(state, States.JUMPING)
		return

## Called every physics frame.
func _physics_process(_delta: float) -> void:

	# Do nothing if the player is not set
	if not player: return

	# Check if the player is no longer on the floor
	if not player.is_on_floor() and not player.falling_raycast.is_colliding():
		# Start "falling"
		player.state_machine.travel(state, States.FALLING)
	elif _stand_requested and not player.is_paused and not player.is_typing and player.can_stand():
		player.state_machine.travel(state, States.STANDING)


## Start "crouching".
func start() -> void:
	super.start()
	# Flag the player as "crouching"
	player.is_crouching = true
	# Reduce the player's collision shape height and adjust its position to match the crouching posture
	_stand_requested = false
	player.set_low_capsule(player.initial_collision_shape_height * 0.8)


## A slide can finish in a crouch and stand as soon as there is room.
func stand_when_clear() -> void:
	_stand_requested = true


## Stop "crouching".
func stop() -> void:
	super.stop()
	# Flag the player as not "crouching"
	player.is_crouching = false
	# Reset the player's collision shape to its initial height and position
	player.restore_standing_capsule()
