extends SceneTree

func _initialize() -> void:
    call_deferred("_run_gameplay_checks")

func _run_gameplay_checks() -> void:
    var packed: PackedScene = load("res://scenes/main.tscn")
    if packed == null:
        push_error("Gameplay test: main scene could not be loaded.")
        quit(1)
        return
    var game: Node = packed.instantiate()
    root.add_child(game)
    await process_frame

    var roster: Array = game.get("enemies")
    var required_kinds := ["bone_hunter", "ember_golem", "void_reaper"]
    for required_kind in required_kinds:
        var found := false
        for enemy in roster:
            if str(enemy.get("kind", "")) == required_kind:
                found = true
                break
        if not found:
            push_error("Gameplay test: missing new monster type " + required_kind)
            game.free()
            quit(1)
            return

    var start_position: Vector2 = game.get("hero")
    await create_timer(2.5).timeout
    if Vector2(game.get("hero")).distance_to(start_position) < 0.25:
        push_error("Gameplay test: auto-battle did not move the hero toward an enemy.")
        game.free()
        quit(1)
        return
    if int(game.get("kills")) < 1:
        push_error("Gameplay test: auto-battle did not defeat a nearby enemy.")
        game.free()
        quit(1)
        return

    var previous_auto: bool = bool(game.get("auto_battle"))
    game.call("_toggle_auto_battle")
    if bool(game.get("auto_battle")) == previous_auto:
        push_error("Gameplay test: AUTO/MANUAL toggle did not change state.")
        game.free()
        quit(1)
        return

    var save := ConfigFile.new()
    if save.load("user://shadow_lord_save.cfg") != OK:
        push_error("Gameplay test: save file was not created.")
        game.free()
        quit(1)
        return
    var saved_auto: bool = bool(save.get_value("player", "auto_battle", not bool(game.get("auto_battle"))))
    if saved_auto != bool(game.get("auto_battle")):
        push_error("Gameplay test: auto-battle setting was not persisted.")
        game.free()
        quit(1)
        return

    print("GAMEPLAY_SMOKE_OK: monster roster, auto movement, combat, toggle, and persistence passed.")
    game.free()
    quit(0)
