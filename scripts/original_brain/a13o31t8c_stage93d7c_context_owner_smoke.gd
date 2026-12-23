extends SceneTree
const T8CPreview=preload("res://scripts/original_brain/original_battle_context_owner_preflight_stage93d7c.gd")
const T8CStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var passed: int=0
func ck(ok: bool,tag: String) -> bool:
    if not ok: push_error("93D7C_CHECK_FAIL "+tag);quit(2);return false
    passed+=1;print("93D7C_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func fixture(state: Dictionary,initial: Dictionary) -> Dictionary:
    var out: Dictionary=state.duplicate(true)
    for k in initial:
        if k in ["m_num_card_slots","m_num_fabao_slots"]: out["capacity"][k]=initial[k]
        else: out["packet_context"][k]=initial[k]
    return out.duplicate(true)
func row(phase: String,typ: int,cfg: int,iid: int,lv: int=1) -> Dictionary:
    return {"phase":phase,"row":{"m_type":typ,"m_item_id":cfg,"m_item_inst_id":iid,"m_level":lv}}
func _run() -> void:
    var input: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8C_INPUT")))
    if not ck(input is Dictionary,"INPUT"): return
    var store: RefCounted=T8CStore.new();var preview: RefCounted=T8CPreview.new()
    var state: Dictionary=input["state"];var raw: Dictionary=state.duplicate(true);var config: Dictionary=input["config"]
    if not ck(store.call("valid_state",state) and state["packet_context"]["m_MyId"]==123,"V286_VALID"): return
    OS.unset_environment("JN_O13_T8C_EXPLICIT_TEST")
    if not ck(not preview.call("context_c",state,"AddEnergy",[1],config).get("ok",false),"SCOPE_FENCE"): return
    OS.set_environment("JN_O13_T8C_EXPLICIT_TEST","1")
    var witness: Dictionary={}
    for c in input["context_cases"]:
        var initial: Dictionary=fixture(state,c["initial"]);var before: Dictionary=initial.duplicate(true)
        var r: Dictionary=preview.call("context_c",initial,str(c["operation"]),c["args"],config)
        var ok: bool=r.get("ok",false)==c["valid_packet_range"] and store.call("_same",r.get("source_fields",{}),c["expected"]) and store.call("_same",r.get("events",[]),c["events"]) and store.call("_same",initial,before) and not r.get("published",true) and not r.get("settlement_authorized",true)
        if r.get("ok",false): ok=ok and store.call("_same",r["state"],fixture(state,c["expected"])) and store.call("valid_state",r["state"])
        else: ok=ok and not r.has("state") and r.get("reason")=="PACKET_OR_STATE_RANGE"
        if not ok: print("93D7C_DIFF "+str(c["tag"])+" GOT="+JSON.stringify(r)+" EXPECTED="+JSON.stringify(c))
        if not ck(ok,"CTX_"+str(c["tag"])): return
        witness[str(c["tag"])]=r
    for c in input["scene_cases"]:
        var initial: Dictionary=fixture(state,c["initial"]);var before: Dictionary=initial.duplicate(true)
        var r: Dictionary=preview.call("scene_c",initial,str(c["kind"]),int(c["scene"]),int(c["index"]),int(c["value"]),config)
        var ok: bool=r.get("ok",false)==(c["valid_packet_range"] and not c["held"]) and store.call("_same",r.get("source_fields",{}),c["expected"]) and store.call("_same",r.get("events",[]),c["source_runtime"]["events"]) and store.call("_same",initial,before) and not r.get("published",true) and not r.get("settlement_authorized",true)
        if r.get("ok",false): ok=ok and store.call("_same",r["state"],fixture(state,c["expected"])) and store.call("valid_state",r["state"])
        else: ok=ok and not r.has("state")
        if not ok: print("93D7C_DIFF "+str(c["tag"])+" GOT="+JSON.stringify(r)+" EXPECTED="+JSON.stringify(c))
        if not ck(ok,"SCENE_"+str(c["tag"])): return
        witness[str(c["tag"])]=r
    if not ck(not preview.call("context_c",state,"SceneEnergy",["RestrictScene",1,0],config).get("ok",false) and not preview.call("context_c",state,"SceneEnergy",["MaintainScene",1,0],config).get("ok",false),"INVALID_OLD_SCENE_KEYS"): return
    if not ck(not preview.call("scene_c",state,"counter",10001,0,1,config).get("ok",false),"SPECIAL_INDEX_FENCE"): return
    var dup: Dictionary=state.duplicate(true);var counts: Array=dup["packet_context"]["m_fight_counter_set"]["m_fight_counters"];counts.append(counts[0].duplicate(true))
    if not ck(not preview.call("scene_c",dup,"counter",10001,1,1,config).get("ok",false),"DUPLICATE_COUNTER_FENCE"): return
    var batch: Array=[row("SETTLING",0,156502004,19001),row("SETTLING",1,221111001,19002),row("SETTLING",0,156502004,901),row("SETTLING",1,221111001,709),row("LAST_HIT",0,156502004,19001),row("LAST_HIT",0,156502004,19003),row("BOX_REVEAL_COMPLETE",0,156502004,19004),row("BOX_REVEAL_COMPLETE",1,221111001,19002),row("BOX_REVEAL_COMPLETE",3,1221111001,0),row("BOX_REVEAL_COMPLETE",3,1221111001,0)]
    var r: Dictionary=preview.call("instances_c",state,batch)
    if not ck(r.get("ok",false) and r["rows"].size()==10 and not r["published"] and not r["settlement_authorized"],"INSTANCE_BATCH"): return
    var reports: Array=r["rows"]
    if not ck(reports[0]["candidate"].get("ok",false) and not reports[0]["candidate"].get("commit_allowed",true) and reports[1]["candidate"].get("ok",false) and not reports[1]["candidate"].get("commit_allowed",true),"BOOK_AND_DEFAULTS_HELD"): return
    if not ck(reports[2]["reason"]=="A3_CARD_DUPLICATE_INSTANCE" and reports[3]["reason"]=="A3_GEAR_DUPLICATE_INSTANCE","EXISTING_INSTANCE_FENCE"): return
    if not ck(reports[4]["reason"]=="DUPLICATE_BATCH_INSTANCE" and reports[7]["reason"]=="DUPLICATE_BATCH_INSTANCE","CROSS_PHASE_INSTANCE_FENCE"): return
    if not ck(reports[6]["reason"]=="LOCAL_BATCH_CAPACITY" and r["projected_counts"]["cards"]==8 and r["projected_counts"]["bag"]==3,"BATCH_CAPACITY_FENCE"): return
    if not ck(reports[8]["candidate"].get("ok",false) and reports[8]["candidate"].get("already_owned",false) and reports[9]["reason"]=="DUPLICATE_BATCH_RECIPE","RECIPE_PREFLIGHT"): return
    if not ck(not preview.call("instances_c",state,[batch[4],batch[0]]).get("ok",false),"PHASE_ORDER_FENCE"): return
    if not ck(store.call("_same",state,raw) and store.call("_same",r,preview.call("instances_c",state,batch)),"READONLY_DETERMINISTIC"): return
    witness["INSTANCE_BATCH"]=r
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8C_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS_OPEN"): return
    f.store_string(JSON.stringify(witness,"\t",true,true));f.close()
    print("93D7C_PASS checks=",passed);quit(0)
