extends SceneTree

const Lifecycle = preload("res://scripts/original_brain/original_model_lifecycle_gate_stage6.gd")
const Stage6 = preload("res://scripts/original_brain/original_player_intake_stage6.gd")

func _fail(reason: String) -> void:
    push_error("A8R_LIFECYCLE_SMOKE_FAILED " + reason)
    quit(2)

func _initialize() -> void:
    var unbound: RefCounted = Stage6.new()
    if bool(unbound.call("stage_decoded_packet", {})) or bool(unbound.call("is_staged")):
        _fail("unconfigured packet acceptance")
        return
    var gate: RefCounted = Lifecycle.new()
    if not bool(gate.call("configure")):
        _fail("gate configure " + str(gate.get("last_error")))
        return
    if bool(gate.call("configure")):
        _fail("double configure accepted")
        return
    var report: Dictionary = gate.call("audit_readiness")
    if not bool(report.get("valid", false)) or int(report.get("blocked_count", 0)) != 14 or bool(report.get("activation_allowed", true)):
        _fail("readiness ledger incorrectly declares activation")
        return
    var names: Array = gate.call("get_order")
    if names.size() != 14 or str(names[0]) != "SCBaseInfo" or str(names[13]) != "SCBattle":
        _fail("original OnLoaded order drift")
        return
    var hazards: Dictionary = {}
    for row in report["blockers"]:
        hazards[str(row["component"])] = row["hazards"]
    if not ("external_sdk_payment_analytics" in hazards.get("SCBaseInfo", [])):
        _fail("missing SCBaseInfo external service fence")
        return
    if not ("destructive_form_array_to_position_map" in hazards.get("SCForm", [])):
        _fail("missing SCForm destructive-transform fence")
        return
    if not ("starts_coroutine_FirstShowTip" in hazards.get("SCTask", [])):
        _fail("missing SCTask coroutine fence")
        return
    if not ("rewrites_mail_sender_and_content_in_place" in hazards.get("SCMail", [])):
        _fail("missing SCMail mutation fence")
        return
    var stage: RefCounted = Stage6.new()
    if not bool(stage.call("configure")):
        _fail("stage6 configure " + str(stage.get("last_error")))
        return
    if bool(stage.call("stage_decoded_packet", {})) or bool(stage.call("is_staged")) or bool(stage.call("is_game_model_activated")):
        _fail("invalid empty packet staged or activated")
        return
    var report2: Dictionary = stage.call("audit_model_lifecycle")
    if int(report2.get("blocked_count", 0)) != 14 or bool(report2.get("activation_allowed", true)):
        _fail("stage6 wrapper bypassed lifecycle gate")
        return
    if stage.has_method("activate") or gate.has_method("activate") or stage.has_method("OnLoaded"):
        _fail("an unsafe activation method was unexpectedly exposed")
        return
    print("A8R_LIFECYCLE_SMOKE_PASS original_onloaded=14 blocked=14 sdk=1 coroutine=1 destructive=1 no_activation=1")
    print("A8R_BOUNDARY source_ledger_only=1 no_real_player=1 no_OnLoaded=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
