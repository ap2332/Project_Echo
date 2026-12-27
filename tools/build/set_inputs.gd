extends SceneTree
## Commit defaults to project.godot. Run this tool again to restore editor bindings.

const BINDINGS := {
    "move_forward": KEY_W, "move_backward": KEY_S, "move_left": KEY_A, "move_right": KEY_D,
    "sprint": KEY_SHIFT, "crouch": KEY_CTRL, "jump": KEY_SPACE, "slow": KEY_ALT,
    "lean_left": KEY_Q, "lean_right": KEY_E, "interact": KEY_F, "flashlight": KEY_T,
    "fire": MOUSE_BUTTON_LEFT, "aim": MOUSE_BUTTON_RIGHT, "inspect": KEY_G, "switch_gear": KEY_X, "lower_gear": KEY_H,
    "bodycam": KEY_V, "performance": KEY_F3, "screenshot": KEY_F12, "pause": KEY_ESCAPE,
}

func _initialize() -> void:
    for action: String in BINDINGS:
        var event: InputEvent
        if action in ["aim","fire"]:
            var button := InputEventMouseButton.new()
            button.button_index = BINDINGS[action]
            event = button
        else:
            var key := InputEventKey.new()
            key.physical_keycode = BINDINGS[action]
            event = key
        ProjectSettings.set_setting("input/" + action, {"deadzone": 0.25, "events": [event]})
    var result := ProjectSettings.save()
    if result != OK:
        push_error("Cannot write project defaults: " + error_string(result))
    quit(result)
