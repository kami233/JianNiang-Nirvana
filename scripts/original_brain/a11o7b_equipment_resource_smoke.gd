extends SceneTree
const ResourceReplayScript=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const ResourceJournalScript=preload("res://scripts/original_brain/original_equipment_resource_journal_stage87b.gd")
const OldJournalScript=preload("res://scripts/original_brain/original_equipment_journal_stage87a.gd")
var checks: int=0
var port: RefCounted=ResourceReplayScript.new()
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O7B_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11O7B_CHECK_PASS "+label)
    return true
func _initialize() -> void: call_deferred("_run")
func gear(iid: int,cfg: int=221111001) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":3,"m_enchant_level":1,"m_enchant_exp":30,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func fixture() -> Dictionary:
    return {"version":1,"scope":"ISOLATED_EQUIPMENT_RESOURCE_REPLAY_V1","snapshot":{
        "m_card_set":{"m_cards":[{"m_card_id":156502004,"m_card_inst_id":1,"m_level":30,"m_NowHp":7,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]},{"m_card_id":156502005,"m_card_inst_id":2,"m_level":12,"m_NowHp":8,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(104)}]}]},
        "m_fabao_set":{"m_fabaos":[gear(102),gear(103),gear(105,257100601)]},
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":617101001,"m_quantity":2},{"m_item_id":7011,"m_quantity":2},{"m_item_id":7012,"m_quantity":1}]},"m_money":12345,"m_gold":17},"responses":[]}
func enhance(seq: int=1) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1058,"dest":122,"response_code":9002005,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_IsAuto":true},"result":{"m_cost_money":120,"m_level_add":[1,2]}}
func develop(seq: int=2) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1450,"dest":122,"response_code":9003530,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_materials":[{"m_item_id":7011,"m_quantity":2},{"m_item_id":7012,"m_quantity":0},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]},"result":{"m_final_exp":10,"m_final_level":2},"context":{"m_cost":20,"m_old_enchant_level":1}}
func reset(seq: int=3) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1451,"dest":122,"response_code":9003531,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_lock_prop_idx1":0,"m_lock_prop_idx2":-1},"result":{"m_prop_id1":151,"m_prop_id2":201,"m_prop_id3":152,"m_cost":15}}
func equip(seq: int=4) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1056,"dest":122,"response_code":1,"packet":{"m_card_inst_id":1,"m_slot_idx":2,"m_fabao_inst_id":102,"m_from_card_inst_id":0,"m_from_card":false}}
func run_doc(d: Dictionary) -> Dictionary: return port.call("replay",d)
func row(r: Dictionary,iid: int=102) -> Dictionary:
    for x in r.get("rows",[]):
        if int(x["fabao"]["m_fabao_inst_id"])==iid: return x
    return {}
func rawgear(r: Dictionary,iid: int=102) -> Dictionary:
    var s: Dictionary=r.get("snapshot",{})
    if s.is_empty(): return {}
    return (port.call("_find_raw",s,iid) as Dictionary).get("gear",{})
func quantity(r: Dictionary,iid: int) -> int:
    for x in r.get("item_rows",[]):
        if int(x["m_item_id"])==iid: return int(x["m_quantity"])
    return 0
func deny(r: Dictionary) -> bool:
    return not r.get("ok",true) and not r.get("published",true) and not r.get("gameplay_authorized",true) and not r.has("snapshot") and not r.has("rows")
func appended(d: Dictionary,op: Dictionary) -> Dictionary:
    var next_doc: Dictionary=d.duplicate(true)
    next_doc["responses"].append(op)
    return next_doc
func commit_next(j: RefCounted,r: Dictionary,op: Dictionary) -> Dictionary:
    return j.call("commit",appended(r["document"],op),int(r["generation"]),str(r["token"]))
func put(path: String,raw: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    return err==OK
func _process_mode(args: PackedStringArray) -> void:
    var j: RefCounted=ResourceJournalScript.new()
    if args.size()!=2 or not j.call("attach",args[1]):
        push_error("A11O7B_CHECK_FAIL PROCESS_ATTACH")
        quit(2)
        return
    var r: Dictionary={}
    if args[0]=="--journal-write":
        r=j.call("commit",fixture(),0,"")
        if r.get("ok",false): r=commit_next(j,r,enhance())
        if r.get("ok",false): r=commit_next(j,r,develop())
        if not r.get("ok",false) or r.get("generation")!=3 or r["projection"].get("m_money")!=12205 or quantity(r["projection"],7011)!=0 or rawgear(r["projection"]).get("m_enchant_level")!=2:
            push_error("A11O7B_CHECK_FAIL PROCESS_WRITE "+str(r))
            quit(2)
            return
        print("A11O7B_PROCESS_WRITE_PASS generation=3 master_blocked=14")
    elif args[0]=="--journal-read":
        r=j.call("load_latest")
        if not r.get("ok",false) or r.get("generation")!=3 or r["projection"].get("m_money")!=12205 or rawgear(r["projection"]).get("m_level")!=6:
            push_error("A11O7B_CHECK_FAIL PROCESS_LOAD "+str(r))
            quit(2)
            return
        r=commit_next(j,r,reset())
        if r.get("ok",false): r=commit_next(j,r,equip())
        if not r.get("ok",false) or r.get("generation")!=5 or r["projection"].get("m_gold")!=2 or rawgear(r["projection"]).get("m_enchant_prop_id2")!=201 or row(r["projection"]).get("location")!={"where":"EQUIPPED","card":1,"slot":2}:
            push_error("A11O7B_CHECK_FAIL PROCESS_RESTART "+str(r))
            quit(2)
            return
        print("A11O7B_PROCESS_RESTART_PASS generation=5 master_blocked=14")
    else:
        push_error("A11O7B_CHECK_FAIL PROCESS_MODE")
        quit(2)
        return
    quit(0)
func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not args.is_empty():
        _process_mode(args)
        return
    var base: Dictionary=fixture()
    var original: Dictionary=base.duplicate(true)
    var r: Dictionary=run_doc(base)
    if not check(r.get("ok",false) and r.get("equipment_count")==5 and quantity(r,7011)==2 and r.get("m_money")==12345 and r.get("m_gold")==17,"GENESIS_STOCK_AND_OWNER"): return
    var d: Dictionary=appended(base,enhance())
    r=run_doc(d)
    if not check(r.get("ok",false) and rawgear(r).get("m_level")==6 and r.get("m_money")==12225 and quantity(r,7011)==2,"ENHANCE_SERVER_COST_AND_VECTOR"): return
    var bad: Dictionary=enhance()
    bad["result"]["m_cost_money"]=12346
    if not check(deny(run_doc(appended(base,bad))),"ENHANCE_INSUFFICIENT_MONEY"): return
    bad=enhance();bad["result"]["m_level_add"]=[1.5]
    if not check(deny(run_doc(appended(base,bad))),"ENHANCE_FRACTIONAL_VECTOR"): return
    bad=enhance();bad["packet"]["m_card_inst_id"]=1;bad["packet"]["m_from_card"]=true
    if not check(deny(run_doc(appended(base,bad))),"RESOURCE_OWNER_MISMATCH"): return
    bad=enhance();bad["response_code"]=2
    if not check(deny(run_doc(appended(base,bad))),"FAILED_RESPONSE_NO_MUTATION"): return
    var d2: Dictionary=appended(d,develop())
    r=run_doc(d2)
    if not check(r.get("ok",false) and rawgear(r).get("m_enchant_level")==2 and rawgear(r).get("m_enchant_exp")==10 and r.get("m_money")==12205 and quantity(r,7011)==0 and quantity(r,7012)==1,"DEVELOP_MATERIAL_MONEY_LEVEL_ATOMIC"): return
    bad=develop();bad["packet"]["m_materials"][0]["m_quantity"]=3
    if not check(deny(run_doc(appended(d,bad))),"DEVELOP_INSUFFICIENT_STOCK"): return
    bad=develop();bad["packet"]["m_materials"][1]["m_item_id"]=7011
    if not check(deny(run_doc(appended(d,bad))),"DEVELOP_DUPLICATE_MATERIAL"): return
    bad=develop();bad["packet"]["m_materials"][0]["m_item_id"]=617101001
    if not check(deny(run_doc(appended(d,bad))),"CHIP_NOT_DEVELOP_MATERIAL"): return
    bad=develop();bad["context"]["m_cost"]=19
    if not check(deny(run_doc(appended(d,bad))),"DEVELOP_QUOTE_MISMATCH"): return
    bad=develop();bad["result"]["m_final_exp"]=11
    if not check(deny(run_doc(appended(d,bad))),"DEVELOP_RESULT_MISMATCH"): return
    bad=develop();bad["context"]["m_old_enchant_level"]=0
    if not check(deny(run_doc(appended(d,bad))),"DEVELOP_STALE_LEVEL"): return
    var d3: Dictionary=appended(d2,reset())
    r=run_doc(d3)
    if not check(r.get("ok",false) and r.get("m_gold")==2 and rawgear(r).get("m_enchant_prop_id1")==151 and rawgear(r).get("m_enchant_prop_id2")==201 and r.get("m_money")==12205,"RESET_SERVER_GOLD_AND_LOCKS"): return
    bad=reset();bad["result"]["m_prop_id1"]=152
    if not check(deny(run_doc(appended(d2,bad))),"RESET_LOCKED_PROPERTY_FENCE"): return
    bad=reset();bad["result"]["m_cost"]=18
    if not check(deny(run_doc(appended(d2,bad))),"RESET_INSUFFICIENT_GOLD"): return
    bad=reset();bad["result"]["m_prop_id2"]=65535
    if not check(deny(run_doc(appended(d2,bad))),"RESET_UNKNOWN_PROP"): return
    var d4: Dictionary=appended(d3,equip())
    r=run_doc(d4)
    if not check(r.get("ok",false) and row(r).get("location")=={"where":"EQUIPPED","card":1,"slot":2} and rawgear(r).get("m_level")==6 and rawgear(r).get("m_enchant_prop_id2")==201 and r.get("equipment_count")==5,"MIXED_MOVE_PRESERVES_RESOURCE_STATE"): return
    bad=enhance(5);bad["packet"]["m_from_card"]=true;bad["packet"]["m_card_inst_id"]=1;bad["result"]["m_cost_money"]=5
    var equipped: Dictionary=run_doc(appended(d4,bad))
    if not check(equipped.get("ok",false) and rawgear(equipped).get("m_level")==9 and equipped.get("m_money")==12200 and row(equipped).get("location")==row(r).get("location"),"EQUIPPED_RESOURCE_OWNER"): return
    bad=enhance(5);bad["tx_id"]="resource:1"
    if not check(deny(run_doc(appended(d4,bad))),"DUPLICATE_ACROSS_PROTOCOLS"): return
    if not check(base==original and r.get("chip_rows")==[{"m_item_id":617101001,"m_quantity":2}] and quantity(r,8001)==3 and r.get("master_blocked")==14 and not r.get("gameplay_authorized",true),"INPUT_AND_UNRELATED_INVENTORY_UNCHANGED"): return
    var reopened: Dictionary=run_doc(JSON.parse_string(JSON.stringify(d4)))
    if not check(reopened==r,"JSON_ROUNDTRIP"): return
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var root: String=temp.replace("\\","/").path_join("JN_A11O7B_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    if DirAccess.make_dir_absolute(root)!=OK or not put(root.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY"):
        push_error("A11O7B_CHECK_FAIL TEST_ROOT_CREATE")
        quit(2)
        return
    var j: RefCounted=ResourceJournalScript.new()
    if not check(j.call("attach",root) and not OldJournalScript.new().call("attach",root),"JOURNAL_SCOPE_SEPARATION"): return
    var jr: Dictionary=j.call("commit",base,0,"")
    if not check(jr.get("ok",false) and jr.get("generation")==1,"JOURNAL_GENESIS"): return
    jr=commit_next(j,jr,enhance())
    if not check(jr.get("ok",false) and jr.get("generation")==2,"JOURNAL_ENHANCE_COMMIT"): return
    var token: String=jr["token"]
    var old: String=FileAccess.get_file_as_string(root.path_join("commit_000002.json"))
    bad=develop();bad["context"]["m_cost"]=19
    if not check(deny(commit_next(j,jr,bad)) and not FileAccess.file_exists(root.path_join("commit_000003.json")) and FileAccess.get_file_as_string(root.path_join("commit_000002.json"))==old,"FAILED_JOINT_COMMIT_NO_FILE"): return
    jr=commit_next(j,jr,develop())
    if not check(jr.get("ok",false) and jr.get("generation")==3 and jr["projection"].get("m_money")==12205 and quantity(jr["projection"],7011)==0,"JOURNAL_JOINT_COMMIT"): return
    if not check(deny(j.call("commit",d2,2,token)) and FileAccess.get_file_as_string(root.path_join("commit_000002.json"))==old,"STALE_COMMIT_AND_OLD_BYTES"): return
    var j2: RefCounted=ResourceJournalScript.new()
    if not check(j2.call("attach",root) and j2.call("load_latest")==jr,"JOURNAL_REOPEN_EXACT"): return
    for f in DirAccess.get_files_at(root): DirAccess.remove_absolute(root.path_join(f))
    if not check(DirAccess.remove_absolute(root)==OK,"ISOLATED_CLEANUP"): return
    print("A11O7B_RESOURCE_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
