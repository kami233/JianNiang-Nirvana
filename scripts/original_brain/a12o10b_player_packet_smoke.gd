extends SceneTree
const Port=preload("res://scripts/original_brain/original_player_packet_contract_stage90b.gd")
var count: int=0
var finished: bool=false
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10B_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A12O10B_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10B_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func sample(spec: Variant) -> Variant:
    if spec is Dictionary:
        var out: Dictionary={}
        for k in spec: out[k]=sample(spec[k])
        return out
    if spec is Array: return [sample(spec[0])]
    if spec=="BOOL": return false
    if spec=="STRING": return ""
    return 0
func leaf_paths(spec: Variant, prefix: Array, out: Array) -> void:
    if spec is Dictionary:
        for k in spec: leaf_paths(spec[k],prefix+[k],out)
    elif spec is Array: leaf_paths(spec[0],prefix+[0],out)
    else: out.append({"path":prefix,"type":spec})
func replace_at(root: Dictionary, path: Array, value: Variant) -> void:
    var node: Variant=root
    for i in range(path.size()-1): node=node[path[i]]
    node[path[-1]]=value
func fixture() -> Dictionary:
    # All nested branches present; explicit test values, NOT new-player policy.
    var b: Dictionary=sample(Port.PACKET_SCHEMA)
    b["m_MyId"]=77
    b["m_name"]="O10B_TEST"
    b["m_money"]=12345
    b["m_gold"]=17
    b["m_num_card_slots"]=1
    b["m_num_fabao_slots"]=1
    var c: Dictionary=b["m_card_set"]["m_cards"][0]
    c["m_card_inst_id"]=1
    c["m_card_id"]=156502004
    c["m_level"]=30
    c["m_NowHp"]=321
    c["m_NowMaxHp"]=456
    c["m_NowDamagedState"]=1
    c["m_slots"][0]["m_slot_idx"]=0
    var equip: Dictionary=c["m_slots"][0]["m_fabao"]
    equip["m_fabao_inst_id"]=101
    equip["m_fabao_id"]=221111001
    equip["m_level"]=3
    var bag: Dictionary=equip.duplicate(true)
    bag["m_fabao_inst_id"]=102
    b["m_fabao_set"]["m_fabaos"]=[bag]
    b["m_form_set"]["m_forms"][0]["m_slots"][0]["m_card_inst_id"]=1
    b["m_other_item_set"]["m_items"]=[{"m_item_id":7006,"m_quantity":4},{"m_item_id":651101005,"m_quantity":15}]
    b["m_offline_item_set"]["m_items"]=[{"m_item_id":7006,"m_quantity":99}]
    b["m_maintain_data"]["m_cards"][0]["m_card_inst_id"]=1
    b["m_waitmaintain_data"]["m_cards"]=[]
    b["m_MyExplitionInfo"]["m_info"][0]["m_target_cards"][0]["m_inst_id"]=9999
    b["m_MyExplitionInfo"]["m_info"][0]["m_target_cards"][0]["m_id"]=156502004
    b["m_mail_box"]["m_mails"][0]["m_item_list"]="opaque_test_attachment"
    b["m_activity_set"]["m_activities"][0]["m_activity_data"]="opaque_test_activity"
    b["m_fight_counter_set"]["m_fight_counters"][0]["m_scene_id"]=-1
    return b
func ack(g: RefCounted,p: Dictionary,code: int,body: Variant) -> bool:
    if p.is_empty(): return false
    return g.call("accept",p["session"],p["ticket"],p["request"],p["dest"],code,body)
func shape_ok(g: RefCounted,v: Variant) -> bool:
    return g.call("validate_shape",v).get("ok",false)
func candidate_ok(g: RefCounted,v: Variant,uid: int=77) -> bool:
    return g.call("validate_candidate",v,uid).get("ok",false)
func _run() -> void:
    var g: RefCounted=Port.new()
    var b: Dictionary=fixture()
    if not check(Port.PACKET_SCHEMA.keys()==Port.TOP_FIELDS and b.size()==112,"TOP_LEVEL_SCHEMA"): return
    if not check(shape_ok(g,b),"COMPLETE_NESTED_SHAPE"): return
    var paths: Array=[]
    leaf_paths(Port.PACKET_SCHEMA,[],paths)
    if not check(paths.size()==186,"ALL_LEAF_PATHS"): return
    for key in Port.TOP_FIELDS:
        var missing: Dictionary=b.duplicate(true)
        missing.erase(key)
        if shape_ok(g,missing):
            check(false,"MISSING_ALL_TOP_FIELDS "+key)
            return
    if not check(true,"MISSING_ALL_TOP_FIELDS"): return
    var bad: Dictionary=b.duplicate(true)
    bad["m_card_set"]["m_cards"][0]["m_slots"][0]["m_fabao"].erase("m_enchant_exp")
    if not check(not shape_ok(g,bad),"MISSING_NESTED_FIELD"): return
    bad=b.duplicate(true)
    bad["m_unrecognized"]=0
    if not check(not shape_ok(g,bad),"EXTRA_TOP_FIELD"): return
    bad=b.duplicate(true)
    bad["m_trade_infos"]["m_trade_info"][0]["m_info"][0]["extra"]=1
    if not check(not shape_ok(g,bad),"EXTRA_NESTED_FIELD"): return
    # All 186 leaf paths exercised on a fully populated shape fixture (including wait queue).
    var full: Dictionary=sample(Port.PACKET_SCHEMA)
    var n: int=0
    var numeric: int=0
    for entry in paths:
        var wrong: Dictionary=full.duplicate(true)
        replace_at(wrong,entry["path"],null)
        if shape_ok(g,wrong):
            check(false,"NULL_ALL_LEAVES "+str(entry["path"]))
            return
        wrong=full.duplicate(true)
        replace_at(wrong,entry["path"],0 if entry["type"] in ["BOOL","STRING"] else true)
        if shape_ok(g,wrong):
            check(false,"WRONG_TYPE_ALL_LEAVES "+str(entry["path"]))
            return
        n+=1
        if Port.NUM_RANGES.has(entry["type"]):
            var bounds: Array=Port.NUM_RANGES[entry["type"]]
            for value in [bounds[0],bounds[1]]:
                var valid: Dictionary=full.duplicate(true)
                replace_at(valid,entry["path"],value)
                if not shape_ok(g,valid):
                    check(false,"BOUNDARY_ALL_NUMBERS "+str(entry["path"]))
                    return
            for value in [bounds[0]-1,bounds[1]+1,0.5,1.0]:
                wrong=full.duplicate(true)
                replace_at(wrong,entry["path"],value)
                if shape_ok(g,wrong):
                    check(false,"OUT_OF_RANGE_ALL_NUMBERS "+str(entry["path"]))
                    return
            numeric+=1
    if not check(n==186 and numeric==155,"ALL_LEAF_TYPES_AND_NUMERIC_BOUNDARIES"): return
    print("A12O10B_LEAF_WITNESS paths=",n," numeric=",numeric," missing_top=112")
    bad=b.duplicate(true)
    bad["m_card_book"]=null
    if not check(not shape_ok(g,bad),"NULL_ARRAY_NOT_EMPTY"): return
    bad["m_card_book"]=[]
    if not check(shape_ok(g,bad),"EXPLICIT_EMPTY_ARRAY"): return
    bad["m_card_book"]={}
    if not check(not shape_ok(g,bad),"OBJECT_NOT_ARRAY"): return
    var large: Array=[]
    large.resize(65536)
    bad["m_card_book"]=large
    if not check(not shape_ok(g,bad),"USHORT_ARRAY_LENGTH"): return
    var r: Dictionary=g.call("validate_candidate",b,77)
    if not check(r.get("ok",false),"LOCAL_REFERENCE_PREFLIGHT"): return
    if not check(r["packet"]==b and r["graph"]["cards"].size()==1 and r["graph"]["gear"].size()==2 and r["graph"]["forms"]["0"]["0"]==1,"OWNED_REFERENCE_GRAPH"): return
    if not check(r["graph"]["gear"]["101"]["location"]=={"where":"EQUIPPED","card":1,"slot":0} and r["graph"]["bag"]==[102],"GEAR_OWNER_FROM_CONTAINERS"): return
    if not check(r["items"]=={"7006":4} and r["chips"]=={"651101005":15},"ORIGINAL_ITEM_PARTITION"): return
    if not check(r["packet"]["m_offline_item_set"]["m_items"][0]["m_quantity"]==99 and r["items"]["7006"]==4,"OFFLINE_NOT_DOUBLE_CREDITED"): return
    if not check(not r["graph"]["cards"].has("9999") and r["packet"]["m_MyExplitionInfo"]==b["m_MyExplitionInfo"],"EXPEDITION_NOT_OWNED_ASSET"): return
    if not check(r["packet"]["m_mail_box"]==b["m_mail_box"] and r["packet"]["m_activity_set"]==b["m_activity_set"] and r["packet"]["m_maintain_data"]==b["m_maintain_data"],"OPAQUE_DOMAINS_PRESERVED"): return
    if not check(r["capacity"]["cards"]==1 and r["capacity"]["bag_gear"]==1 and r["capacity"]["observed_total_gear"]==2 and r["capacity"]["card_full"] and r["capacity"]["bag_full"],"CAPACITY_BAG_ONLY"): return
    bad=b.duplicate(true)
    bad["m_num_fabao_slots"]=0
    var cap_result: Dictionary=g.call("validate_candidate",bad,77)
    if not check(cap_result.get("ok",false) and cap_result["capacity"]["bag_full"] and cap_result["graph"]["bag"]==[102],"OVER_CAP_OBSERVED_NOT_DROPPED"): return
    bad=b.duplicate(true)
    bad["m_card_set"]["m_cards"].append(bad["m_card_set"]["m_cards"][0].duplicate(true))
    if not check(not candidate_ok(g,bad),"DUPLICATE_CARD_DENIED"): return
    bad=b.duplicate(true)
    bad["m_fabao_set"]["m_fabaos"][0]["m_fabao_inst_id"]=101
    if not check(not candidate_ok(g,bad),"DUPLICATE_GEAR_OWNER_DENIED"): return
    bad=b.duplicate(true)
    bad["m_form_set"]["m_forms"][0]["m_slots"][0]["m_card_inst_id"]=9999
    if not check(not candidate_ok(g,bad),"ORPHAN_FORM_DENIED"): return
    bad=b.duplicate(true)
    bad["m_card_set"]["m_cards"][0]["m_slots"][0]["m_slot_idx"]=6
    if not check(not candidate_ok(g,bad),"OUT_OF_SCOPE_SLOT_DENIED"): return
    bad=b.duplicate(true)
    bad["m_other_item_set"]["m_items"].append({"m_item_id":7006,"m_quantity":5})
    if not check(not candidate_ok(g,bad),"DUPLICATE_ITEM_DENIED"): return
    bad=b.duplicate(true)
    bad["m_other_item_set"]["m_items"][0]["m_item_id"]=4294967295
    if not check(not candidate_ok(g,bad),"UNKNOWN_ITEM_DENIED"): return
    bad=b.duplicate(true)
    bad["m_fabao_set"]["m_fabaos"][0]["m_fabao_id"]=4294967295
    if not check(not candidate_ok(g,bad),"UNKNOWN_GEAR_CONFIG_DENIED"): return
    if not check(not candidate_ok(g,b,78),"EXPECTED_SYNTHETIC_ID_REQUIRED"): return
    r["packet"]["m_money"]=999
    if not check(b["m_money"]==12345,"DETACHED_VALIDATION_RESULT"): return
    OS.set_environment("JN_O10A_EXPLICIT_TEST","1")
    OS.unset_environment("JN_O10B_EXPLICIT_TEST")
    if not check(not g.call("begin_packet_test","O10A_TEST_PACKET",77),"EXPLICIT_TEST_REQUIRED"): return
    OS.set_environment("JN_O10B_EXPLICIT_TEST","1")
    if not check(g.call("begin_packet_test","O10A_TEST_PACKET",77),"SESSION_BEGIN"): return
    var p: Dictionary=g.call("issue")
    var login: Dictionary={"m_login_ok":{"m_login_str":"SYNTHETIC_ONLY","m_ip":"TEST_ONLY_NO_NETWORK","m_port":1,"m_extra_datas":[]}}
    if not check(ack(g,p,9000001,login),"LOGIN_CORRELATION"): return
    p=g.call("issue")
    if not check(ack(g,p,9001001,{"m_need_create_player":false}),"BIND_CORRELATION"): return
    p=g.call("issue")
    if not check(ack(g,p,1,null),"ENTER_CORRELATION"): return
    p=g.call("issue")
    if not check(not ack(g,p,9002001,{"m_MyId":77}) and g.call("report")["pending"]==p and g.call("candidate_report")["candidate"].is_empty(),"INCOMPLETE_PACKET_PENDING_RETAINED"): return
    if not check(not g.call("accept",p["session"],p["ticket"]+1,p["request"],p["dest"],9002001,b),"WRONG_TICKET_DENIED"): return
    if not check(ack(g,p,9002001,b) and g.call("report")["missing_fields"].is_empty(),"CORRELATED_COMPLETE_CANDIDATE"): return
    if not check(not ack(g,p,9002001,b),"REPLAY_DENIED"): return
    var rep: Dictionary=g.call("candidate_report")
    rep["candidate"]["packet"]["m_money"]=0
    b["m_money"]=1
    if not check(g.call("candidate_report")["candidate"]["packet"]["m_money"]==12345,"SESSION_CANDIDATE_DETACHED"): return
    var base_report: Dictionary=g.call("report")
    if not check(not base_report["packet_validated"] and not base_report["authority_verified"] and base_report["player_state"]==null and base_report["account_balance"]==null and not rep["real_player_bound"] and not rep["migration_authorized"] and rep["master_blocked"]==14,"MASTER_AUTHORITY_FENCE"): return
    g.call("reset_bootstrap_session")
    if not check(g.call("candidate_report")["candidate"].is_empty() and g.call("report")["phase"]=="IDLE" and not ack(g,p,9002001,b),"RESET_REVOKES_CANDIDATE"): return
    finished=true
    print("A12O10B_PASS checks=",count," master_blocked=14")
    quit(0)
