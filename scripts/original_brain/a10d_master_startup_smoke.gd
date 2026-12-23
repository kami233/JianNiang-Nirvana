extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_master_pure_loaders_stage44.gd")
const Gate = preload("res://scripts/original_brain/original_master_startup_audit_stage44.gd")
var passed: int = 0
var port: RefCounted
class Observer:
    extends RefCounted
    var port: RefCounted
    var events: Array = []
    var states: Array = []
    func note(arg: Variant, name: String, model: String) -> void:
        events.append([name, arg])
        states.append(port.call("snapshot", model))
func _ok(ok: bool, label: String) -> bool:
    if ok:
        passed += 1
        print("A10D_CHECK_PASS " + label)
        return true
    push_error("A10D_MASTER_STARTUP_SMOKE_FAILED " + label)
    if port != null: print("A10D_FORENSICS " + JSON.stringify({"status":port.call("status"), "counter":port.call("snapshot","SCFightCounter"), "mail":port.call("snapshot","SCMail"), "book":port.call("snapshot","SCBook")}))
    quit(1)
    return false
func _counter(scene: int, pos: int, times: int, resets: int) -> Dictionary:
    return {"m_scene_id":scene,"m_fight_idx":pos,"m_fight_times":times,"m_reset_times":resets}
func _data() -> Dictionary:
    return {"m_counters":[_counter(0,0,3,2),_counter(10001,0,5,1),_counter(10002,2,6,2),_counter(20001,255,7,3),_counter(-1,0,1,0),_counter(0,0,9,8)],"m_mails":[{"m_sender_id":4294967295,"m_content":"system,keep","m_sender_name":"sys"},{"m_sender_id":4294967294,"m_content":"notice,keep"},{"m_sender_id":3,"m_content":"舰娘,hello,world","m_sender_name":"old"},{"m_sender_id":4,"m_content":"no comma","m_sender_name":"old"},{"m_sender_id":5,"m_content":",body"},{"m_sender_id":6,"m_content":"name,"}],"m_fabao_book":[65,160],"m_card_book":[129,255],"m_cardbook_damagestatus":[3,0],"m_first_card_id":145101001,"m_first_fabao_id":221111001}
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var g: RefCounted = Gate.new()
    var report: Dictionary = g.call("audit_readiness")
    if not _ok(report.get("valid",false) and report.get("master_blocked")==14 and not report.get("activation_allowed",true),"MASTER_ORDER_LOCK"): return
    if not _ok(report.get("prior_coverage")==7 and report.get("pending_new")==4 and report.get("missing")==["SCFightStar","SCTask","SCActive"],"QUALIFICATION_MATRIX"): return
    port = Port.new()
    var rec: RefCounted = Record.new()
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    if not _ok(not port.call("load_next","SCFightCounter"),"UNCONFIGURED_BLOCKED"): return
    var bad: Dictionary = data.duplicate(true)
    bad["m_fabao_book"] = [256]
    if not _ok(not port.call("configure_fixture",rec,bad),"INVALID_BYTE_PRECHECK"): return
    var bound: RefCounted = Record.new()
    bound.call("bind_packet_reference",{"m_name":"TEST"})
    if not _ok(not port.call("configure_fixture",bound,data),"BOUND_RECORD_BLOCKED"): return
    if not _ok(port.call("configure_fixture",rec,data) and not port.call("configure_fixture",rec,data),"CONFIGURE_ONCE"): return
    var observer: Observer = Observer.new()
    observer.port = port
    var bus: RefCounted = port.call("fixture_dispatcher")
    for pair in [["Event_FightCounter_Changed","SCFightCounter"],["Event_MailList_Changed","SCMail"],["Event_FabaoBook_Changed","SCBook"],["Event_CardBook_Changed","SCBook"],["Event_Battle_Changed","SCBattle"]]:
        bus.call("add_listener",pair[0],Callable(observer,"note").bind(pair[0],pair[1]))
    if not _ok(not port.call("load_next","SCMail") and observer.events.is_empty(),"WRONG_SUBORDER_BLOCKED"): return
    if not _ok(port.call("load_next","SCFightCounter"),"COUNTER_LOAD"): return
    var counter: Dictionary = port.call("snapshot","SCFightCounter")
    if not _ok(counter["m_counters"][0][0]==9 and counter["m_resetcounters"][0][0]==8,"COUNTER_DUPLICATE_LAST_WINS"): return
    if not _ok(counter["m_counters"][10001]=={1:5} and counter["m_counters"][10002]=={3:6} and counter["m_counters"][20001]=={256:7},"THREE_SPECIAL_SCENE_OFFSETS"): return
    if not _ok(counter["m_counters"][-1]=={0:1} and counter["m_resetcounters"][20001]=={256:3},"SIGNED_SCENE_AND_RESET_MAP"): return
    if not _ok(observer.events==[["Event_FightCounter_Changed",null]] and observer.states[0]==counter,"COUNTER_MUTATION_BEFORE_EVENT_CLEAN_GLOBALS"): return
    if not _ok(not port.call("load_next","SCFightCounter") and observer.events.size()==1,"COUNTER_REPLAY_BLOCKED"): return
    if not _ok(port.call("load_next","SCMail"),"MAIL_LOAD"): return
    var mails: Array = (port.call("snapshot","SCMail") as Dictionary)["m_mails"]
    if not _ok(mails[0]==data["m_mails"][0] and mails[1]==data["m_mails"][1],"SYSTEM_AND_NOTICE_MAIL_UNCHANGED"): return
    if not _ok(mails[2]["m_sender_name"]=="舰娘" and mails[2]["m_content"]=="hello,world","MAIL_FIRST_COMMA_ONLY"): return
    if not _ok(not mails[3].has("m_sender_name") and not mails[3].has("m_content"),"MAIL_NO_COMMA_LUA_NIL"): return
    if not _ok(mails[4]["m_sender_name"]=="" and mails[4]["m_content"]=="body" and mails[5]["m_sender_name"]=="name" and mails[5]["m_content"]=="","MAIL_EMPTY_CAPTURE_TRUTH"): return
    var raw: Dictionary = port.get("_wire")
    var models: Dictionary = port.get("_models")
    if not _ok(is_same(raw["m_mails"],models["SCMail"]["m_mails"]) and observer.states[1]["m_mails"]==mails,"MAIL_SHARED_PRIVATE_TABLE_BEFORE_EVENT"): return
    if not _ok(port.call("load_next","SCBook"),"BOOK_LOAD"): return
    var book: Dictionary = port.call("snapshot","SCBook")
    var fb: Dictionary = book["m_fabao_book"]
    var cb: Dictionary = book["m_card_book"]
    if not _ok(fb.size()==16 and fb[1]==1 and fb[2]==0 and fb[7]==1 and fb[8]==0 and fb[14]==1 and fb[16]==1 and not fb.has(221111001),"FABAO_BOOK_LSB_ONE_BASED_IGNORES_FIRST_ID"): return
    if not _ok(cb.size()==18 and cb[1]==129 and cb[2]==255 and cb[145101001]==1 and cb[145101008]==1 and cb[145101009]==1 and cb[145101016]==1 and cb[145101002]==0,"CARD_BOOK_OFFSET_AND_RAW_KEYS"): return
    if not _ok(book["m_cardbook_damagestatus"]==[3,0] and is_same(raw["m_card_book"],models["SCBook"]["m_card_book"]) and is_same(raw["m_fabao_book"],models["SCBook"]["m_fabao_book"]),"BOOK_PRIVATE_ALIAS_AND_DAMAGE_STATUS"): return
    if not _ok(observer.events[2]==["Event_FabaoBook_Changed",null] and observer.events[3]==["Event_CardBook_Changed",null] and observer.states[2]==book and observer.states[3]==book,"BOOK_BOTH_MAPS_READY_BEFORE_EVENTS"): return
    if not _ok(port.call("load_next","SCBattle") and observer.events[4]==["Event_Battle_Changed",null] and observer.events.size()==5,"BATTLE_EVENT_ONLY"): return
    if not _ok(data==before and not rec.call("is_packet_bound") and port.call("status").get("completed")==4,"PRIVATE_WIRE_NO_PLAYER_WRITE"): return
    if not _ok(not port.call("load_next","SCBattle") and not port.call("is_master_component_activated") and not port.has_method("activate_master"),"COMPLETE_NO_REPLAY_NO_ACTIVATE"): return
    var bytes: Array = []
    for v in range(256): bytes.append(v)
    var all_bits: Dictionary = port.call("_expand",port.call("_lua_table",bytes),1)
    var correct: bool = all_bits.size()==2048
    for i in range(256):
        for j in range(8):
            if all_bits[i*8+j+1] != ((i >> j)&1): correct=false
    if not _ok(correct,"ALL_256_BYTES_2048_BITS"): return
    var overlap: Dictionary = port.call("_expand",{1:129,2:255},1)
    if not _ok(overlap.size()==16 and overlap[1]==1 and overlap[2]==0 and overlap[16]==1,"BOOK_OVERLAP_READS_SNAPSHOT"): return
    port.call("close_fixture")
    if not _ok(port.call("status").get("phase")=="CLOSED" and port.call("snapshot","SCBook").is_empty() and port.call("fixture_dispatcher")==null,"CLOSE_PRIVATE_STATE"): return
    print("A10D_MASTER_STARTUP_SMOKE_PASS checks="+str(passed)+" master_blocked=14")
    quit(0)
