extends SceneTree
## 终宴自由料理：任选食材，不计分、不消耗背包。

var hall
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1

func press() -> void:
	var buttons: Array = hall.actions.get_children().filter(func(n): return n is Button and not n is OptionButton and not n.disabled)
	if not buttons.is_empty():
		buttons[0].pressed.emit()
	await process_frame

func run() -> void:
	var state = root.get_node("RunState")
	var story = root.get_node("Ch02State")
	state.progress_path = "user://tmp_final_gift_test.cfg"
	hall = load("res://scenes/final_banquet_hall.tscn").instantiate()
	root.add_child(hall)
	current_scene = hall
	await process_frame
	await process_frame
	hall._finish_cinematic()

	hall._restore_aftermath()
	hall.proof_matched = true
	hall.evidence_step = 3
	hall.core_stable = true
	hall.life_supply_on = true
	story.set_flag("ch03.after_battle_unlocked", true)
	hall._set_phase(hall.Phase.REVEAL)
	check(hall.points.final_boss.visible, "boss point visible in reveal")
	hall.interact("final_boss")
	for i in 13:
		await press()
	check(hall.phase == hall.Phase.FINALE, "truth leads straight to finale: " + str(hall.phase))
	check(hall.points.last_seat.visible, "last seat visible in finale")
	check(not hall.points.has("kitchen"), "kitchen interaction removed")

	state.cooking_inventory.clear()
	state.cooking_inventory.add_ingredient("bread")
	state.cooking_inventory.add_ingredient("cheese")
	state.cooking_inventory.add_dish("dish_pizza")
	var total_before: int = state.cooking_inventory.total_ingredients() + state.cooking_inventory.total_dishes()
	hall.interact("last_seat")
	await press()
	check(hall.player.cooking, "free cooking starts")
	check(hall.travel_menu.final_meal_callback.is_valid(), "no scores or required heat")
	hall.travel_menu._stir()
	hall.travel_menu._serve()
	check(is_instance_valid(hall.gift_item), "final meal visual appears")
	check(hall.panel_body.text.contains("末席，给我留个座吧"), "final note")
	var total_after: int = state.cooking_inventory.total_ingredients() + state.cooking_inventory.total_dishes()
	check(total_after == total_before, "ceremonial meal does not consume earlier supplies")
	await press()
	await press()
	check(hall.final_resolved and hall.phase == hall.Phase.FAREWELL, "farewell cinematic starts")
	hall._finish_cinematic()
	check(hall.selected_ending == "upright", "final journey home")
	print("FINAL_MEAL failures=", failures)
	quit(failures)
