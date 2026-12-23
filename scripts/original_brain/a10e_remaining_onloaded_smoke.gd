extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_master_remaining_loaders_stage45.gd")
const Gate = preload("res://scripts/original_brain/original_master_remaining_gate_stage45.gd")
var passed: int = 0
var port: RefCounted
class Observer:
    extends RefCounted
    var port: RefCounted
    var events: Array = []
    var snapshots: Array = []
    var tip_before: Dictionary = {}
    var staged: bool = false
    func note(arg: Variant, event_name: String, model: String) -> void:
        events.append([event_name, arg])
        snapshots.append(port.call("snapshot", model))
        if model == "SCTask":
            tip_before = port.call("status")
            staged = true
            for row in [{"m_state":0,"id":1},{"m_state":1,"id":2},{"m_state":1,"id":3},{"m_state":0,"id":4},{"m_state":1,"id":5},{"m_state":1,"id":6}]:
                staged = staged and port.call("stage_task_tip_fixture", row)
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10E_CHECK_PASS " + label)
        return true
    push_error("A10E_REMAINING_ONLOADED_SMOKE_FAILED " + label)
    if port != null:
        print("A10E_FORENSICS " + JSON.stringify({"status":port.call("status"),"stars":port.call("snapshot","SCFightStar"),"tasks":port.call("snapshot","SCTask"),"active":port.call("snapshot","SCActive")}))
    quit(1)
    return false
func _data() -> Dictionary:
    return {"m_copy_map_stars":[228,27], "m_level2_copy_map_stars":[255], "m_copy_map_rewards_taken_flags":[129,1], "m_level2_copy_map_rewards_taken_flags":[2], "m_country_fight_map_stars":{"m_country_map_stars":[{"m_scene_id":999,"m_country_one_map_stars":[1,2,3]},{"m_scene_id":999,"m_country_one_map_stars":[4]},{"m_scene_id":0,"m_country_one_map_stars":[9,9,9]},{"m_scene_id":998,"m_country_one_map_stars":[]}]}, "m_tasks":[{"m_task_id":1,"m_ongoing_step":2}], "m_activities":[{"m_activity_id":1,"m_activity_data":"1,2,3,0,4,5,6,1,7,8,9,0,10,11,12,0,13,14,15,1,16,17,18,0,19,20,21"},{"m_activity_id":3,"m_activity_data":"60,5,7;YWJj,123,0,9,1,10,2;100,3,101,4;ZGVm,456,1,11,3;102,5;"},{"m_activity_id":4,"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|1&200&4&6&|"},{"m_activity_id":5,"m_activity_data":"40;80;1&50&6&7&7011,1,1|"},{"m_activity_id":99,"m_activity_data":"unknown","m_activity_detail":{"keep":1}}]}
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var gate: RefCounted = Gate.new()
    var g: Dictionary = gate.call("audit_readiness")
    if not _ok(g.get("valid",false) and g.get("prior_coverage")==11 and g.get("pending_new")==3 and g.get("fixture_coverage_if_passed")==14 and g.get("master_blocked")==14 and not g.get("activation_allowed",true),"ALL_FOURTEEN_CANDIDATE_PORTS_MASTER_LOCKED"): return
    port = Port.new()
    var rec: RefCounted = Record.new()
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    if not _ok(not port.call("load_next","SCFightStar") and not port.call("advance_task_tip_ms",1500),"UNCONFIGURED_BLOCKED"): return
    var bad: Dictionary = data.duplicate(true)
    bad["m_copy_map_stars"] = [256]
    if not _ok(not port.call("configure_fixture",rec,bad),"INVALID_STAR_BYTE_BLOCKED"): return
    bad = data.duplicate(true)
    bad["m_activities"][1]["m_activity_data"] = "60,5,7;YWJj,123,0"
    if not _ok(not port.call("configure_fixture",rec,bad),"INVALID_ACTIVITY_FORMAT_PREFLIGHT"): return
    var bound: RefCounted = Record.new()
    bound.call("bind_packet_reference",{"m_name":"TEST"})
    if not _ok(not port.call("configure_fixture",bound,data),"BOUND_RECORD_BLOCKED"): return
    if not _ok(port.call("configure_fixture",rec,data) and not port.call("configure_fixture",rec,data),"CONFIGURE_ONCE"): return
    var bus: RefCounted = port.call("fixture_dispatcher")
    var observer: Observer = Observer.new()
    observer.port = port
    for pair in [["Event_FightStar_Changed","SCFightStar"],["Event_TaskList_Changed","SCTask"],["Event_ActiveList_Changed","SCActive"]]:
        bus.call("add_listener",pair[0],Callable(observer,"note").bind(pair[0],pair[1]))
    if not _ok(not port.call("load_next","SCTask") and observer.events.is_empty(),"MASTER_RELATIVE_SUBORDER"): return
    if not _ok(port.call("load_next","SCFightStar"),"FIGHT_STAR_LOAD"): return
    var star: Dictionary = port.call("snapshot","SCFightStar")
    var s: Dictionary = star["m_stars"]
    var t: Dictionary = star["m_takens"]
    if not _ok(s.size()==63 and s[0]=={0:0,1:1,2:2,3:3,4:3} and s[1]=={0:2,1:1,2:0} and s[2].is_empty(),"NORMAL_PACKED_STARS_SPARSE"): return
    if not _ok(s[200]=={0:3,1:3,2:3,3:3} and s[201].is_empty(),"LEVEL2_PACKED_STARS_OFFSET"): return
    if not _ok(s[999]=={0:4,1:2,2:3} and not s.has(998) and s[0][0]==0,"COUNTRY_DUPLICATE_PREFIX_AND_NORMAL_OVERWRITE"): return
    if not _ok(t[0]==1 and t[7]==1 and t[8]==1 and t[1]==0 and not t.has(16) and t[201]==1 and t[200]==0 and not t.has(208),"REWARD_FLAGS_OFFSETS_AND_ABSENCE"): return
    if not _ok(observer.events==[["Event_FightStar_Changed",null]] and observer.snapshots[0]==star,"FIGHT_STAR_EVENT_AFTER_LOAD"): return
    if not _ok(not port.call("load_next","SCFightStar"),"FIGHT_STAR_REPLAY_BLOCKED"): return
    if not _ok(port.call("load_next","SCTask") and observer.staged,"TASK_LOAD_AND_EVENT_STAGING"): return
    var task: Dictionary = port.call("snapshot","SCTask")
    var models: Dictionary = port.get("_models")
    var wire: Dictionary = port.get("_wire")
    if not _ok(task["m_tasks"]==data["m_tasks"] and is_same(models["SCTask"]["m_tasks"],wire["m_tasks"]) and task["taskAddTable"].size()==6,"TASK_RAW_ARRAY_PRIVATE_ALIAS"): return
    if not _ok(observer.tip_before["tip_trace"].is_empty() and observer.tip_before["tip_remaining_ms"]==-1 and not observer.snapshots[1]["isFirst"] and observer.snapshots[1]["taskAddTable"].is_empty(),"TASK_EVENT_BEFORE_COROUTINE"): return
    if not _ok(port.call("status")["tip_trace"]==[["StartCoroutine","FirstShowTip","FirstShowTip"],["WaitForSeconds",1.5]] and port.call("status")["tip_remaining_ms"]==1500,"TASK_1500MS_YIELD_INTENT"): return
    if not _ok(port.call("advance_task_tip_ms",1499) and port.call("status")["tip_remaining_ms"]==1 and port.call("status")["tip_trace"].size()==2,"NO_EARLY_TASK_TIPS"): return
    if not _ok(port.call("load_next","SCActive"),"ACTIVE_LOAD"): return
    var active: Dictionary = port.call("snapshot","SCActive")
    var a: Array = active["m_activities"]
    var d: Dictionary = a[0]["m_activity_detail"]
    if not _ok(d["m_items"].size()==6 and d["m_items"][0]==["1","2","3","0"] and d["m_items"][5]==["16","17","18","0"] and d["m_leftwater"]==19 and d["m_roll_cost"]==20 and d["m_refresh_cost"]==21,"ACTIVITY1_STRING_GROUPS_AND_COSTS"): return
    d = a[1]["m_activity_detail"]
    if not _ok(d["m_lefttime"]==60 and d["m_refreshcost"]==5 and d["m_rollcost"]==7 and d["m_activedata"].size()==2 and d["m_activedata"][0]=={"content":"YWJj","targetid":123,"taken":0,"cardlist":[{"itemid":9,"state":1},{"itemid":10,"state":2}],"chiplist":[{"itemid":100,"quantity":3},{"itemid":101,"quantity":4}]} and d["m_activedata"][1]["chiplist"]==[{"itemid":102,"quantity":5}],"ACTIVITY3_RAW_CONTENT_AND_NESTED_PAIRS"): return
    d = a[2]["m_activity_detail"]
    if not _ok(d["consumed"]==50 and d["lefttime"]==90 and d["rewards"].size()==2 and d["rewards"][0]=={"rewarded":0,"consumed":100,"gold":2,"money":3,"items":[{"id":6071,"level":1,"quantity":2},{"id":7011,"level":1,"quantity":5}]} and d["rewards"][1]["items"].is_empty(),"ACTIVITY4_CONSUMED_REWARDS_AND_EMPTY_ITEMS"): return
    d = a[3]["m_activity_detail"]
    if not _ok(d["charged"]==40 and d["lefttime"]==80 and d["rewards"][0]["charged"]==50 and not d["rewards"][0].has("consumed") and d["rewards"][0]["items"]==[{"id":7011,"level":1,"quantity":1}],"ACTIVITY5_CHARGED_NOT_CONSUMED"): return
    if not _ok(a[4]==data["m_activities"][4] and is_same(models["SCActive"]["m_activities"],wire["m_activities"]) and observer.snapshots[2]==active,"UNKNOWN_ACTIVITY_AND_PRIVATE_ALIAS_BEFORE_EVENT"): return
    if not _ok(port.call("_split",",a,,b,",",")==["a","b"] and port.call("_split",null,",")==[],"SOURCE_SPLIT_NONEMPTY_CAPTURES"): return
    if not _ok(port.call("advance_task_tip_ms",1),"TASK_EXACT_1500MS_RESUME"): return
    var trace: Array = port.call("status")["tip_trace"]
    task = port.call("snapshot","SCTask")
    if not _ok(trace.size()==5 and trace[2]==["ShowTaskTip",{"m_state":1,"id":2}] and trace[3]==["ShowTaskTip",{"m_state":1,"id":3}] and trace[4]==["ShowTaskTip",{"m_state":1,"id":5}] and task["taskAddTable"].is_empty() and task["isFirst"],"TASK_SHOWTIP_FIRST_THREE_AND_CLEAR_ALL"): return
    if not _ok(not port.call("advance_task_tip_ms",1) and not port.call("stage_task_tip_fixture",{"m_state":1}) and not port.call("load_next","SCActive"),"TIP_AND_ONLOADED_REPLAY_BLOCKED"): return
    if not _ok(observer.events==[["Event_FightStar_Changed",null],["Event_TaskList_Changed",null],["Event_ActiveList_Changed",null]] and data==before and not rec.call("is_packet_bound") and not port.call("is_master_component_activated") and not port.has_method("activate_master"),"NO_REAL_PLAYER_NO_MASTER_EVENT_ORDER"): return
    port.call("close_fixture")
    if not _ok(port.call("status")["phase"]=="CLOSED" and port.call("fixture_dispatcher")==null and port.call("snapshot","SCActive").is_empty() and not port.call("advance_task_tip_ms",1),"CLOSE_PRIVATE_STATE"): return
    # Separate full-map case proves all 764 fight slots and 62 flag slots.
    port = Port.new()
    var full: Dictionary = _data()
    var bytes: Array = []
    for i in range(96): bytes.append(i)
    full["m_copy_map_stars"]=bytes
    full["m_level2_copy_map_stars"]=bytes
    full["m_copy_map_rewards_taken_flags"]=[255,255,255,255]
    full["m_level2_copy_map_rewards_taken_flags"]=[255,255,255,255]
    if not _ok(port.call("configure_fixture",Record.new(),full) and port.call("load_next","SCFightStar"),"FULL_SOURCE_MAP_LOAD"): return
    star = port.call("snapshot","SCFightStar")
    var correct: bool = true
    var total: int = 0
    for first in [0,200]:
        var pos: int = 0
        for scene in range(first,first+31):
            var row: Dictionary = star["m_stars"][scene]
            for j in range(row.size()):
                if row[j] != ((int(bytes[pos >> 2]) >> (2 * (pos % 4))) & 3): correct=false
                pos += 1
            if star["m_takens"][scene] != 1: correct=false
        if pos != 382: correct=false
        total += pos
    if not _ok(correct and total==764 and star["m_takens"].size()==62,"ALL_764_FIGHTS_62_REWARD_FLAGS"): return
    port.call("close_fixture")
    # 256 byte cases with sparse data and fresh loader each time.
    var all_ok: bool = true
    for v in range(256):
        var p: RefCounted = Port.new()
        var x: Dictionary = _data()
        x["m_copy_map_stars"]=[v]; x["m_level2_copy_map_stars"]=[v]
        x["m_copy_map_rewards_taken_flags"]=[v]; x["m_level2_copy_map_rewards_taken_flags"]=[v]
        if not p.call("configure_fixture",Record.new(),x) or not p.call("load_next","SCFightStar"):
            all_ok=false
            break
        var z: Dictionary = p.call("snapshot","SCFightStar")
        for first in [0,200]:
            for j in range(4):
                if z["m_stars"][first][j]!=((v>>(2*j))&3): all_ok=false
            for j in range(8):
                if z["m_takens"][first+j]!=((v>>j)&1): all_ok=false
        p.call("close_fixture")
    if not _ok(all_ok,"ALL_256_BYTE_VALUES_6144_BITS_AND_STARS"): return
    port = Port.new()
    if not _ok(port.call("configure_fixture",Record.new(),data) and port.call("load_next","SCFightStar") and port.call("load_next","SCTask"),"TASK_CANCEL_FIXTURE_PREPARE"): return
    port.call("close_fixture")
    if not _ok(not port.call("advance_task_tip_ms",1500) and port.call("status")["tip_trace"].is_empty(),"PENDING_TIP_CANCEL_ON_CLOSE"): return
    print("A10E_REMAINING_ONLOADED_SMOKE_PASS checks="+str(passed)+" master_blocked=14")
    quit(0)
