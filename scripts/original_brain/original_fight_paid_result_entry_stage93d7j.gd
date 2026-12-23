extends "res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd"
# Same result renderer, no inherited report playback initialization or driver.
func _ready() -> void:
    set_process(false)
    set_physics_process(false)
func start_paid_clock_t8j() -> void:
    set_process(OS.get_environment("JN_O13_T8J_MANUAL_TICK")!="1")
func _process(delta: float) -> void:
    if not paid_scope_t8j():
        set_process(false);return
    if not tick_paid_result_t8j(delta,true):
        set_process(false);return
    if _pve_drop_started_d3b and _pve_age_d3b+0.00001>=0.5:
        if not _kill_dispatched_d3c: open_paid_kill_t8j()
        set_process(false)
