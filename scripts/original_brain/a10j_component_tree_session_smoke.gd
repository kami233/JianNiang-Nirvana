extends SceneTree
const Port = preload("res://scripts/original_brain/original_component_tree_session_stage50.gd")
var passed: int = 0
var port: Port
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10J_CHECK_PASS " + label)
        return true
    push_error("A10J_COMPONENT_TREE_SESSION_SMOKE_FAILED " + label)
    print("A10J_FORENSICS " + JSON.stringify(port.call("report")))
    quit(1)
    return false
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    port = Port.new()
    if not _ok(not port.activate_fixture() and port.configure() and not port.configure(),"ENTRY_AND_CONTRACT"): return
    var c: Dictionary = port.contract
    if not _ok(c["components"].size()==20 and c["components"][0]["name"]=="SCBaseInfo" and c["components"][19]["name"]=="SCMaster" and not c["native_activation_order_verified"],"XML_ORDER_NOT_NATIVE"): return
    if not _ok(c["play_child_calls"].size()==10 and c["play_child_calls"][0][1]=="Model/Play/Master/Master","PLAY_CREATES_MASTER_FIRST"): return
    var n_activate: int = 0
    var n_deactivate: int = 0
    for row in c["components"]:
        if not row["OnActivate"]["explicit_base"] and not row["OnActivate"]["inherited"]: n_activate += 1
        if not row["OnDeactivate"]["explicit_base"] and not row["OnDeactivate"]["inherited"]: n_deactivate += 1
    if not _ok(n_activate==7 and n_deactivate==10,"OVERRIDES_DO_NOT_ASSUME_BASE"): return
    if not _ok(port.activate_fixture(true) and port.trace==[["UI_BIND","UI_ACTIVATE"]] and port.session_num==0,"PRIVATE_BASE_ACTIVATE"): return
    var a: Dictionary = port.endpoint("a")
    var b: Dictionary = port.endpoint("b")
    var f: Dictionary = port.endpoint("f",false)
    if not _ok(port.start_session("login",a) and port.session_num==1 and port.net_refs==1 and a["connection"]=="Main","START_DEFAULT"): return
    if not _ok(port.start_session("login",b,"Other") and a["stops"]==1 and b["connection"]=="Other" and port.session_num==1 and is_same(port.sessions["login"],b),"REPLACE_STOP_THEN_START"): return
    if not _ok(not port.start_session("login",f,"Other",true) and b["stops"]==1 and port.sessions.is_empty() and port.session_num==0 and port.net_refs==0,"REPLACEMENT_FAILURE"): return
    if not _ok(port.retry_intents.size()==1 and is_same(port.retry_intents[0]["endpoint"],f),"FAILURE_RETRY_INTENT_ONLY"): return
    var g: Dictionary = port.endpoint("g")
    if not _ok(port.start_session("finish",g) and port.remove_session("finish") and g["stops"]==0 and port.session_num==0,"REMOVE_WITHOUT_STOP"): return
    if not _ok(not port.remove_session("finish") and port.session_num==0 and port.net_refs==0,"REPLAY_COMPLETION_GUARD"): return
    var r1: Dictionary = port.endpoint("r1")
    var r2: Dictionary = port.endpoint("r2",false)
    if not _ok(port.start_receive("notify",r1) and port.start_receive("notify",r2,"Other") and r1["stops"]==1 and is_same(port.receives["notify"],r2) and port.session_num==0,"RECEIVER_REPLACE_NO_PROGRESS"): return
    if not _ok(port.stop_receive("notify") and not port.stop_receive("notify") and r2["stops"]==1,"RECEIVER_STOP_ONCE"): return
    var h: Dictionary = port.endpoint("h")
    if not _ok(port.start_session("hold",h) and port.request_remove_fixture() and port.visible and not port.request_remove,"REQUEST_YIELDS_FIRST"): return
    if not _ok(port.advance_remove_fixture() and not port.visible and port.request_remove and not port.removed,"PENDING_SESSION_HIDE_UI"): return
    if not _ok(port.remove_session("hold") and port.jobs.has("ModelRemove") and not port.removed,"ZERO_PROGRESS_SCHEDULE_REMOVE"): return
    if not _ok(port.advance_remove_fixture() and port.removed and not port.start_session("late",a),"MODEL_REMOVE_NEXT_STEP"): return
    if not _ok(port.deactivate_fixture() and port.phase=="CLOSED_PRIVATE" and not port.advance_remove_fixture(),"CLOSE_AFTER_REMOVE"): return
    port = Port.new()
    if not _ok(port.configure() and port.activate_fixture(true) and port.request_remove_fixture() and port.advance_remove_fixture() and port.removed,"NO_SESSION_REMOVE_NEXT_STEP"): return
    port.deactivate_fixture()
    port = Port.new()
    port.configure()
    port.activate_fixture(true)
    var x: Dictionary = port.endpoint("x")
    var y: Dictionary = port.endpoint("y")
    port.start_session("x",x)
    port.start_receive("y",y)
    port.request_remove_fixture()
    port.advance_remove_fixture()
    port.trace.clear()
    if not _ok(port.deactivate_fixture() and x["stops"]==1 and y["stops"]==1 and port.net_refs==0 and port.session_num==0,"BULK_TEARDOWN"): return
    if not _ok(port.trace==[["STOP_ALL_COROUTINES"],["STOP_ALL_SESSIONS"],["STOP","x"],["NET_PROGRESS",-1],["SCHEDULE","ModelRemove"],["STOP_ALL_RECEIVES"],["STOP","y"],["UI_STOP_ALL_COROUTINES"],["UI_DEACTIVATE"]],"SOURCE_CLEANUP_ORDER"): return
    if not _ok(port.jobs.is_empty() and port.retry_intents.is_empty() and not port.deactivate_fixture() and port.report()["master_blocked"]==14,"CLOSED_NO_LATE_WORK_MASTER_LOCKED"): return
    print("A10J_COMPONENT_TREE_SESSION_SMOKE_PASS checks=",passed," components=20 master_blocked=14")
    quit(0)
