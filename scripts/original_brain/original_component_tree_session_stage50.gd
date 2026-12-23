extends RefCounted
# Private SCBase endpoint fixture. No network, native model manager, or real UI.
const CONTRACT_PATH = "res://legacy_ui/original_brain/A10J_COMPONENT_TREE_SESSION_SOURCE_CONTRACT.json"
var contract: Dictionary = {}
var phase: String = "NEW"
var sessions: Dictionary = {}
var receives: Dictionary = {}
var session_table_exists: bool = false
var receive_table_exists: bool = false
var session_num: int = 0
var net_refs: int = 0
var request_remove: bool = false
var removed: bool = false
var visible: bool = true
var ui_bound: bool = false
var jobs: Dictionary = {}
var trace: Array = []
var retry_intents: Array = []
var last_error: String = ""

func configure() -> bool:
    if phase != "NEW": return false
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null: return false
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if not parsed is Dictionary: return false
    contract = parsed
    if contract.get("components", []).size() != 20 or contract.get("activation_allowed", true) or contract.get("native_activation_order_verified", true): return false
    phase = "CONFIGURED"
    return true

func activate_fixture(has_ui: bool = false) -> bool:
    if phase != "CONFIGURED": return false
    session_num = 0
    request_remove = false
    ui_bound = has_ui
    phase = "ACTIVE_PRIVATE"
    if ui_bound: trace.append(["UI_BIND", "UI_ACTIVATE"])
    return true

func endpoint(id: String, start_ok: bool = true) -> Dictionary:
    return {"id":id,"start_ok":start_ok,"starts":0,"stops":0,"connection":""}

func _active() -> bool:
    return phase == "ACTIVE_PRIVATE" and not removed

func _start(ep: Dictionary, connection: String) -> bool:
    ep["starts"] += 1
    ep["connection"] = connection
    trace.append(["START", ep["id"], connection])
    return ep["start_ok"]

func _stop(ep: Dictionary) -> void:
    ep["stops"] += 1
    trace.append(["STOP",ep["id"]])

func _progress(delta: int) -> void:
    session_num += delta
    net_refs += delta
    trace.append(["NET_PROGRESS",delta])
    if session_num <= 0 and request_remove:
        jobs["ModelRemove"] = true
        trace.append(["SCHEDULE","ModelRemove"])

func start_session(name: String, ep: Dictionary, connection: String = "Main", failed_listener: bool = false) -> bool:
    if not _active() or name.is_empty(): return false
    session_table_exists = true
    if sessions.has(name): stop_session(name)
    if not _start(ep, connection):
        if failed_listener: retry_intents.append({"name":name,"endpoint":ep,"connection":connection})
        return false
    sessions[name] = ep
    _progress(1)
    return true

func stop_session(name: String) -> bool:
    if not _active() or not sessions.has(name): return false
    var ep: Dictionary = sessions[name]
    sessions.erase(name)
    _progress(-1)
    _stop(ep)
    return true

func remove_session(name: String) -> bool:
    # Original RemoveSession decrements if the table exists even when name is absent.
    # Guard the malformed/replayed completion rather than corrupting progress.
    if not _active() or not sessions.has(name):
        last_error = "MISSING_SESSION_COMPLETION_BLOCKED"
        return false
    sessions.erase(name)
    _progress(-1)
    return true

func stop_all_sessions() -> void:
    if not session_table_exists: return
    for ep in sessions.values(): _stop(ep)
    sessions.clear()
    session_table_exists = false
    if session_num != 0: _progress(-session_num)

func start_receive(name: String, ep: Dictionary, connection: String = "Main") -> bool:
    if not _active() or name.is_empty(): return false
    # NTBase.Start has no success return; source SCBase stores it unconditionally.
    receive_table_exists = true
    if receives.has(name): stop_receive(name)
    _start(ep, connection)
    receives[name] = ep
    return true

func stop_receive(name: String) -> bool:
    if not _active() or not receives.has(name): return false
    var ep: Dictionary = receives[name]
    receives.erase(name)
    _stop(ep)
    return true

func stop_all_receives() -> void:
    if not receive_table_exists: return
    for ep in receives.values(): _stop(ep)
    receives.clear()
    receive_table_exists = false

func request_remove_fixture() -> bool:
    if not _active() or not ui_bound or request_remove: return false
    # RequestRemove yields once before inspecting session count.
    jobs["RequestRemove"] = true
    trace.append(["SCHEDULE","RequestRemove"])
    return true

func advance_remove_fixture() -> bool:
    if not _active(): return false
    if jobs.has("RequestRemove"):
        jobs.erase("RequestRemove")
        if session_num <= 0: removed = true
        else:
            request_remove = true
            visible = false
        return true
    if jobs.has("ModelRemove"):
        jobs.erase("ModelRemove")
        removed = true
        return true
    return false

func deactivate_fixture() -> bool:
    if phase != "ACTIVE_PRIVATE": return false
    trace.append(["STOP_ALL_COROUTINES"])
    jobs.clear()
    trace.append(["STOP_ALL_SESSIONS"])
    stop_all_sessions()
    trace.append(["STOP_ALL_RECEIVES"])
    stop_all_receives()
    if ui_bound:
        trace.append(["UI_STOP_ALL_COROUTINES"])
        trace.append(["UI_DEACTIVATE"])
    # Source StopAllSessions may schedule ModelRemove during teardown. Do not run
    # newly scheduled work after the private fixture is closed.
    jobs.clear()
    retry_intents.clear()
    phase = "CLOSED_PRIVATE"
    return true

func report() -> Dictionary:
    return {"phase":phase,"session_num":session_num,"net_refs":net_refs,"sessions":sessions.keys(),"receives":receives.keys(),"jobs":jobs.keys(),"trace":trace,"master_blocked":14}
