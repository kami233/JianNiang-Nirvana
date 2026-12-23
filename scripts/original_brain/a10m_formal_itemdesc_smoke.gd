extends SceneTree
const Adapter = preload("res://scripts/original_brain/original_formal_itemdesc_readonly_stage53.gd")
var checks: int = 0
func check(ok: bool, label: String) -> bool:
    if not ok:
        push_error("A10M_CHECK_FAIL " + label)
        quit(2)
        return false
    checks += 1
    print("A10M_CHECK_PASS " + label)
    return true

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var adapter: RefCounted = Adapter.new()
    var state: Dictionary = {"items":{"8001":3.0,"617101001":1.0,"999999999":2.0}}
    var before: Dictionary = state.duplicate(true)
    var view: Dictionary = adapter.call("resolve_item", 8001, state)
    if not check(view.get("metadata_source") == "A8S_SCITEM" and view.get("name") == "黄金钥匙" and view.get("local_claim_quantity") == 3, "LOCAL_MODEL_QUERY"): return
    if not check(state == before and view.get("global_owned_quantity") == null and view.get("master_activated") == false, "NO_SAVE_OR_GLOBAL_OWNERSHIP"): return
    var unknown: Dictionary = adapter.call("resolve_item", 999999999, state)
    if not check(not unknown.get("metadata_ok", true), "UNKNOWN_CONFIG_BLOCKED"): return
    var chip: Dictionary = adapter.call("resolve_item", 617101001, state)
    if not check(not chip.get("metadata_ok", true), "CHIP_BLOCKED"): return
    var empty: Dictionary = adapter.call("resolve_item", 8001, {"items":{}})
    if not check(empty.get("metadata_source") == "A8S_CONFIG" and empty.get("local_claim_quantity") == 0, "ABSENT_LEDGER_ROW_CONFIG_ONLY"): return
    var invalid: Dictionary = adapter.call("resolve_item", 8001, {"items":{"8001":1.5}})
    if not check(invalid.get("ledger_status") == "INVALID_LOCAL_LEDGER" and invalid.get("local_claim_quantity") == null, "INVALID_LEDGER_FAIL_CLOSED"): return
    var scene: PackedScene = load("res://Main.tscn")
    var main: Node = scene.instantiate()
    root.add_child(main)
    await process_frame
    main.call("_open_signin_shell")
    await process_frame
    var page: Node = main.get("native_page_layer")
    var runtime: Node = page.get_node_or_null("R010A6_SignInRuntime")
    if not check(is_instance_valid(runtime), "FORMAL_SIGNIN_ENTRY"): return
    var data: Dictionary = runtime.get("data")
    var month: String = str(runtime.get("displayed_month"))
    var rows: Array = data.get("months", {}).get(month, [])
    var items: Dictionary = data.get("items", {})
    var reward: Dictionary = {}
    var detail: Dictionary = {}
    var day_index: int = -1
    var current_step: int = int((runtime.get("state") as Dictionary).get("step", 0))
    for i in range(rows.size()):
        var r: Dictionary = rows[i]
        var iid: int = int(r.get("item_id", 0))
        var d: Dictionary = items.get(str(iid), {})
        if int(d.get("runtime_type", -1)) == 2 and not (iid >= 100000 and iid < 400000000) and i != current_step:
            var candidate: Dictionary = adapter.call("resolve_item", iid, runtime.get("state"))
            if bool(candidate.get("metadata_ok", false)):
                reward = r; detail = d; day_index = i + 1
                break
    if not check(day_index > 0, "CURRENT_MONTH_NONCLAIM_ITEM_ROUTE"): return
    var saved_before: Dictionary = (runtime.get("state") as Dictionary).duplicate(true)
    var qty: int = int(runtime.call("_reward_quantity", reward))
    var button: BaseButton = page.find_child("SignInDay%02d" % day_index, true, false) as BaseButton
    if not check(is_instance_valid(button), "REAL_SIGNIN_BUTTON"): return
    button.pressed.emit()
    await process_frame
    var dialog: Node = page.find_child("A6D_Native_ItemDesc", true, false)
    if not check(is_instance_valid(dialog) and dialog.has_meta("a10m_item_model_view"), "FORMAL_ITEMDESC_BOUND"): return
    var actual: Dictionary = dialog.get_meta("a10m_item_model_view")
    var label: Label = dialog.find_child("idName", true, false) as Label
    var desc: Label = dialog.find_child("idDesc", true, false) as Label
    if not check(bool(actual.get("metadata_ok",false)) and is_instance_valid(label) and is_instance_valid(desc) and label.text == actual["name"] and desc.text == actual["desc"], "VISIBLE_SOURCE_FIELDS"): return
    var count: Label = dialog.find_child("idCount", true, false) as Label
    if not check(is_instance_valid(count) and not count.visible and int(dialog.get("source_quantity")) == qty, "COUNT_VISIBILITY_AND_REWARD_UNCHANGED"): return
    if not check(runtime.get("state") == saved_before, "NO_CLAIM_STATE_CHANGE"): return
    dialog.queue_free()
    await process_frame
    if not check(not is_instance_valid(dialog), "DIALOG_TEARDOWN"): return
    print("A10M_FORMAL_ITEMDESC_SMOKE_PASS checks=%d master_blocked=14" % checks)
    main.queue_free()
    await process_frame
    quit(0)
