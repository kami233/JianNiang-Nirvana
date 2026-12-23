extends SceneTree
const JournalScript=preload("res://scripts/original_brain/original_equipment_journal_stage87a.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O7A_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11O7A_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func gear(iid: int,cfg: int=221111001) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":3,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func fixture() -> Dictionary:
    return {"version":1,"scope":"ISOLATED_EQUIPMENT_RESPONSE_REPLAY","snapshot":{
        "m_card_set":{"m_cards":[{"m_card_id":156502004,"m_card_inst_id":1,"m_level":30,"m_NowHp":7,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]},{"m_card_id":156502005,"m_card_inst_id":2,"m_level":12,"m_NowHp":8,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(104)}]}]},
        "m_fabao_set":{"m_fabaos":[gear(102),gear(103),gear(105,257100601)]},
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":617101001,"m_quantity":2}]},"m_money":12345,"m_gold":17},"responses":[]}
func response(seq: int,code: int,p: Dictionary) -> Dictionary:
    return {"seq":seq,"tx_id":"fixture:%d"%seq,"request_code":code,"dest":122,"response_code":1,"packet":p}
func equip(seq: int,card: int,slot: int,iid: int,host: int=0) -> Dictionary:
    return response(seq,1056,{"m_card_inst_id":card,"m_slot_idx":slot,"m_fabao_inst_id":iid,"m_from_card_inst_id":host,"m_from_card":host>0})
func loc(r: Dictionary,iid: int) -> Dictionary:
    for row in r.get("rows",[]):
        if int(row["fabao"]["m_fabao_inst_id"])==iid: return row["location"]
    return {}
func put(path: String,raw: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    return err==OK
func deny(r: Dictionary) -> bool:
    return not r.get("ok",true) and not r.get("published",true) and not r.get("gameplay_authorized",true)
func _run_process_mode(args: PackedStringArray) -> void:
    if args.size()!=2:
        push_error("A11O7A_CHECK_FAIL PROCESS_ARGS")
        quit(2)
        return
    var j: RefCounted=JournalScript.new()
    if not j.call("attach",args[1]):
        push_error("A11O7A_CHECK_FAIL PROCESS_ATTACH")
        quit(2)
        return
    if args[0]=="--journal-write":
        var d: Dictionary=fixture()
        var r: Dictionary=j.call("commit",d,0,"")
        if not r.get("ok",false) or r.get("generation")!=1:
            push_error("A11O7A_CHECK_FAIL PROCESS_GENESIS "+str(r))
            quit(2)
            return
        d["responses"].append(equip(1,1,2,102))
        r=j.call("commit",d,1,r["token"])
        if not r.get("ok",false) or r.get("generation")!=2 or loc(r["projection"],102).get("slot")!=2:
            push_error("A11O7A_CHECK_FAIL PROCESS_WRITE "+str(r))
            quit(2)
            return
        print("A11O7A_PROCESS_WRITE_PASS generation=2 master_blocked=14")
    elif args[0]=="--journal-read":
        var r: Dictionary=j.call("load_latest")
        if not r.get("ok",false) or r.get("generation")!=2 or loc(r["projection"],102)!={"where":"EQUIPPED","card":1,"slot":2} or r["projection"].get("equipment_count")!=5 or r["projection"].get("m_gold")!=17:
            push_error("A11O7A_CHECK_FAIL PROCESS_RESTART "+str(r))
            quit(2)
            return
        var d: Dictionary=r["document"].duplicate(true)
        d["responses"].append(response(2,1057,{"m_card_inst_id":1,"m_slot_idx":2}))
        r=j.call("commit",d,2,r["token"])
        if not r.get("ok",false) or r.get("generation")!=3 or loc(r["projection"],102)!={"where":"BAG"}:
            push_error("A11O7A_CHECK_FAIL PROCESS_APPEND "+str(r))
            quit(2)
            return
        print("A11O7A_PROCESS_RESTART_PASS generation=3 master_blocked=14")
    else:
        push_error("A11O7A_CHECK_FAIL PROCESS_MODE")
        quit(2)
        return
    quit(0)
func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not args.is_empty():
        _run_process_mode(args)
        return
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    temp=temp.replace("\\","/")
    var root: String=temp.path_join("JN_A11O7A_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    print("A11O7A_ISOLATED_TEST_ROOT "+root)
    var j: RefCounted=JournalScript.new()
    if not check(not j.call("attach",root) and deny(j.call("load_latest")),"UNATTACHED_FENCE"): return
    if DirAccess.make_dir_absolute(root)!=OK:
        push_error("A11O7A_CHECK_FAIL TEST_ROOT_CREATE")
        quit(2)
        return
    if not check(not j.call("attach",root) and put(root.path_join("ISOLATED_ONLY.txt"),"A11O7A_TEST_ONLY") and j.call("attach",root),"EXPLICIT_ISOLATED_ROOT"): return
    var empty: Dictionary=j.call("load_latest")
    if not check(empty.get("ok",false) and empty.get("generation")==0 and not empty.get("published",true),"EMPTY_JOURNAL"): return
    var d: Dictionary=fixture()
    var bad: Dictionary=d.duplicate(true)
    bad["responses"].append(equip(1,1,2,102))
    if not check(deny(j.call("commit",bad,0,"")) and j.call("load_latest").get("generation")==0,"GENESIS_RESPONSE_FENCE"): return
    var r: Dictionary=j.call("commit",d,0,"")
    if not check(r.get("ok",false) and r.get("generation")==1 and r["projection"].get("equipment_count")==5,"GENESIS_COMMIT"): return
    var p1: String=root.path_join("commit_000001.json")
    var original: String=FileAccess.get_file_as_string(p1)
    var t1: String=r["token"]
    d["responses"].append(equip(1,1,2,102))
    if not check(deny(j.call("commit",d,0,"")) and deny(j.call("commit",d,1,"wrong")),"STALE_GENERATION_AND_TOKEN"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_gold"]=99
    if not check(deny(j.call("commit",bad,1,t1)),"GENESIS_IMMUTABLE"): return
    bad=d.duplicate(true)
    bad["responses"].append(equip(2,1,0,103))
    if not check(deny(j.call("commit",bad,1,t1)),"ONE_RESPONSE_PER_GENERATION"): return
    bad=d.duplicate(true)
    bad["responses"][0]["packet"]["m_slot_idx"]=99
    if not check(deny(j.call("commit",bad,1,t1)) and j.call("load_latest").get("generation")==1,"INVALID_RESPONSE_NO_PUBLISH"): return
    r=j.call("commit",d,1,t1)
    if not check(r.get("ok",false) and r.get("generation")==2 and loc(r["projection"],102).get("slot")==2 and FileAccess.get_file_as_string(p1)==original,"ATOMIC_APPEND_AND_OLD_BYTES"): return
    var t2: String=r["token"]
    var p2: String=root.path_join("commit_000002.json")
    var raw2: String=FileAccess.get_file_as_string(p2)
    var reopened: RefCounted=JournalScript.new()
    if not check(reopened.call("attach",root) and reopened.call("load_latest")==r,"REOPEN_EXACT_PROJECTION"): return
    var orphan: String=root.path_join("pending_interrupted.tmp")
    if not check(put(orphan,"{truncated") and reopened.call("load_latest").get("token")==t2 and reopened.call("load_latest").get("orphans")==1,"INTERRUPTED_TEMP_IGNORED"): return
    bad=d.duplicate(true)
    bad["responses"].append(equip(2,1,0,103))
    bad["responses"][1]["tx_id"]=bad["responses"][0]["tx_id"]
    if not check(deny(reopened.call("commit",bad,2,t2)) and not FileAccess.file_exists(root.path_join("commit_000003.json")),"DUPLICATE_TX_NO_NEW_FILE"): return
    bad=d.duplicate(true)
    bad["responses"][0]["packet"]["m_slot_idx"]=0
    bad["responses"].append(response(2,1057,{"m_card_inst_id":1,"m_slot_idx":0}))
    if not check(deny(reopened.call("commit",bad,2,t2)),"PREFIX_REWRITE_FENCE"): return
    if not check(put(p2,"{broken") and deny(reopened.call("load_latest")) and put(p2,raw2),"TRUNCATED_COMMIT_FAIL_CLOSED"): return
    var env: Dictionary=JSON.parse_string(raw2)
    env["sha256"]="forged"
    if not check(put(p2,JSON.stringify(env)) and deny(reopened.call("load_latest")) and put(p2,raw2),"DIGEST_CORRUPTION_FENCE"): return
    env=JSON.parse_string(raw2)
    var body: Dictionary=JSON.parse_string(env["payload"])
    body["previous"]="forged"
    env["payload"]=JSON.stringify(body)
    env["sha256"]=String(env["payload"]).sha256_text()
    if not check(put(p2,JSON.stringify(env)) and deny(reopened.call("load_latest")) and put(p2,raw2),"CHAIN_MISMATCH_WITH_VALID_DIGEST"): return
    env=JSON.parse_string(raw2)
    body=JSON.parse_string(env["payload"])
    body["document"]["responses"][0]["packet"]["m_slot_idx"]=99
    env["payload"]=JSON.stringify(body)
    env["sha256"]=String(env["payload"]).sha256_text()
    if not check(put(p2,JSON.stringify(env)) and deny(reopened.call("load_latest")) and put(p2,raw2),"REHASHED_INVALID_RESPONSE_REJECTED"): return
    var p3: String=root.path_join("commit_000003.json")
    if not check(DirAccess.rename_absolute(p2,p3)==OK and deny(reopened.call("load_latest")) and DirAccess.rename_absolute(p3,p2)==OK,"GENERATION_GAP_FENCE"): return
    d["responses"].append(response(2,1057,{"m_card_inst_id":1,"m_slot_idx":2}))
    r=reopened.call("commit",d,2,t2)
    if not check(r.get("ok",false) and r.get("generation")==3 and loc(r["projection"],102)=={"where":"BAG"} and r.get("orphans")==1 and r["projection"].get("m_money")==12345 and r["projection"].get("equipment_count")==5,"CONTINUE_AFTER_ORPHAN_RECOVERY"): return
    r["document"]["snapshot"]["m_gold"]=777
    if not check(reopened.call("load_latest")["projection"].get("m_gold")==17 and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACHED_AND_MASTER_FENCE"): return
    for file in [p1,p2,p3,orphan,root.path_join("ISOLATED_ONLY.txt")]:
        if DirAccess.remove_absolute(file)!=OK:
            push_error("A11O7A_CHECK_FAIL CLEANUP_FILE "+file)
            quit(2)
            return
    if not check(DirAccess.remove_absolute(root)==OK,"ISOLATED_CLEANUP"): return
    print("A11O7A_JOURNAL_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
