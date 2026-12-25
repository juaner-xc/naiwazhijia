extends SceneTree
## Final dialogue and both actual branches, with isolated save.
var hall
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok: failures += 1

func press(index := 0) -> void:
	var buttons: Array = hall.actions.get_children().filter(func(n): return n is Button and not n is OptionButton and not n.disabled)
	if buttons.size() > index: buttons[index].pressed.emit()
	await process_frame

func run() -> void:
	var state = root.get_node("RunState")
	state.progress_path = "user://ch03_final_dialogue_test.cfg"
	state.player_name = ""
	root.get_node("Ch02State").flags.clear()
	hall = load("res://scenes/final_banquet_hall.tscn").instantiate()
	root.add_child(hall)
	current_scene = hall
	await process_frame
	await process_frame
	hall._finish_cinematic()
	hall.new_story.stage = 4
	hall._set_phase(hall.Phase.OFFER)
	hall._offer()
	for i in 7: await press()
	hall._finish_cinematic()
	for i in 4: await press()
	check(hall.panel_title.text == "最后的交易", "shared transaction choice")
	await press(0)
	for i in 3: await press()
	check(hall.phase == hall.Phase.SHUTDOWN, "accept requires shutting life supply")
	hall.interact("core")
	for i in 2: await press()
	hall._finish_cinematic()
	check(hall.story_page.visible and not hall.life_supply_on, "blank page only after shutdown")
	for i in 9: await press()
	check(hall.selected_ending == "opening", "A reached")
	check(hall.ending_presentation.title_text == "黄金囚笼", "A title")
	hall._reselect_final_choice()
	check(hall.phase == hall.Phase.OFFER and hall.life_supply_on and hall.extraction_on, "reselect restores core")
	await press(1)
	for i in 8: await press()
	hall._finish_cinematic()
	check(hall.phase == hall.Phase.DEFENSE and hall.life_supply_on and not hall.story_page.visible, "B enters original boss")
	hall._on_boss_hit(400)
	await process_frame
	await process_frame
	check(hall.pressure_stage == 1 and hall.panel.visible, "first phase dialogue")
	for i in 5: await press()
	hall._on_boss_hit(400)
	await process_frame
	await process_frame
	check(hall.pressure_stage == 2 and hall.panel.visible, "second phase dialogue")
	for i in 4: await press()
	hall._finish_defense_story()
	check(hall.core_stable and hall.life_supply_on and not hall.extraction_on, "stable core")
	for i in 3: await press()
	check(not hall.points.door.visible and hall.points.memory_box.visible, "evidence cannot be bypassed")
	hall.interact("memory_box")
	for i in 2: await press()
	hall.interact("rail")
	for i in 3: await press()
	hall.interact("truth_lamp")
	hall.heat_slider.value = 50
	await press()
	check(hall.panel_body.text.contains("最后一道，等你上桌"), "revealed message")
	await press()
	hall.interact("final_boss")
	for i in 13: await press()
	check(hall.phase == hall.Phase.FINALE, "truth leads to final meal")
	hall.interact("last_seat")
	await press()
	check(hall.player.cooking and hall.travel_menu.final_meal_callback.is_valid(), "free cooking session")
	hall.travel_menu._stir()
	hall.travel_menu._serve()
	check(hall.panel_body.text.contains("末席，给我留个座吧"), "final note")
	await press()
	await press()
	hall._finish_cinematic()
	check(hall.selected_ending == "upright" and hall.ending_presentation.title_text == "最后的归途", "B ending reached")
	print("CH03 FINAL DIALOGUE failures=", failures)
	quit(failures)
