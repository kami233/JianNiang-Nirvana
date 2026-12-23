extends SceneTree
const Account=preload("res://scripts/original_brain/original_card_sync_handoff_stage91a3a.gd")
const Store=preload("res://scripts/original_brain/original_card_sync_store_stage91a3a.gd")
const Book=preload("res://scripts/original_brain/original_card_book_roundtrip_stage91a3a.gd")
const TX="A3A_0123456789abcdef0123456789abcdef"
var account: RefCounted=Account.new()
var active: bool=false
var finished: bool=false
var checks: int=0
func finish(code: int) -> void:
    if finished: return
    finished=true
    if active: account.call("close_account")
    quit(code)
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A12O11A3A_CHECK_FAIL "+label)
        finish(2);return false
    checks+=1;print("A12O11A3A_CHECK_PASS "+label);return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A3A_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func card_at(rows: Array,iid: int) -> Dictionary:
    for r in rows:
        if int(r["m_card_inst_id"])==iid: return r
    return {}
func notify(iid: int,hp: Variant,damage: int,max_hp: int) -> Dictionary:
    return {"m_card_inst_id":iid,"m_card_NowHp":hp,"m_NowDamagedState":damage,"m_NowMaxHp":max_hp}
func ops(tx: String,rows: Array) -> Array:
    return [{"kind":"A3A_CARD_SYNC_NOTIFY_V1","wire":{"tx_id":tx,"code":9003090,"body":{"m_cards":rows}}}]
func submit(tx: String,rows: Array,v: Dictionary) -> Dictionary:
    return account.call("submit_test",tx,ops(tx,rows),int(v["generation"]),str(v["token"]))
func verify_v8(v: Dictionary) -> bool:
    if v.is_empty() or int(v["generation"])!=8 or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14: return false
    var a: Dictionary=card_at(v["state"]["cards"],901)
    var b: Dictionary=card_at(v["state"]["cards"],902)
    var raw: Array=v["master"]["raw"]["m_card_set"]["m_cards"]
    return a.get("m_NowHp")==300 and a.get("m_NowDamagedState")==3 and a.get("m_NowMaxHp")==456 and b.get("m_NowHp")==2800 and b.get("m_NowDamagedState")==2 and b.get("m_NowMaxHp")==4000 and same(a,card_at(raw,901)) and same(b,card_at(raw,902))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A3A_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    var book: RefCounted=Book.new()
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A3A_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123) and book.call("decode",[0],[0],1).is_empty(),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A3A_EXPLICIT_TEST","1")
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view()
    if mode=="COMMIT":
        if not check(v.get("generation",0)==7 and v["state"]["cards"].size()==2,"V7_BASELINE"): return
        var ctx: Dictionary=v["state"]["packet_context"]
        var d: Dictionary=book.call("decode",ctx["m_card_book"],ctx["m_fabao_book"],int(ctx["m_first_card_id"]))
        if not check(d.get("ok",false) and d["card_book"]["1"]==129 and d["card_book"]["145101001"]==1 and d["card_book"]["145101002"]==0 and d["card_book"]["145101008"]==1 and d["fabao_book"]["1"]==1 and d["fabao_book"]["7"]==1,"SOURCE_LSB_AND_OFFSET"): return
        var p: Dictionary=book.call("card_write_preview",ctx["m_card_book"],ctx["m_fabao_book"],int(ctx["m_first_card_id"]),35)
        if not check(p.get("ok",false) and not p["representable"] and p["runtime"]["35"]==1 and not p["write_authorized"],"ACTUAL_BOOK_OFFSET_NOT_REPRESENTABLE"): return
        p=book.call("card_write_preview",[0,0,0,0,0],[0],1,35)
        if not check(p.get("representable",false) and same(p["candidate_bytes"],[0,0,0,0,4]) and not p["write_authorized"],"HYPOTHETICAL_FIRST_ONE_ROUNDTRIP"): return
        p=book.call("card_write_preview",[0,0],[0],20,21)
        if not check(p.get("ok",false) and not p["representable"] and p["reason"]=="MIXED_KEY_COLLISION","MIXED_RAW_KEY_COLLISION"): return
        var bytes: Array=[];bytes.resize(24);bytes.fill(0)
        p=book.call("gear_write_preview",[0],bytes,1,145,null)
        if not check(p.get("ok",false) and not p["runtime"].has("145") and not p["representable_as_fixed_bit"] and not p["write_authorized"],"HYPOTHETICAL_NIL_DELETES_GEAR_KEY"): return
        p=book.call("gear_write_preview",[0],bytes,1,145,0)
        if not check(p["runtime"]["145"]==0 and p["requested_state"]==1 and not p["write_authorized"],"HYPOTHETICAL_FREE_STATE_NOT_ARGUMENT"): return
        var reward: Dictionary={"m_type":0,"m_item_id":156502004,"m_item_inst_id":903,"m_level":1}
        p=book.call("card_creation_preview",reward)
        if not check(p.get("ok",false) and not p["commit_allowed"] and not p["before_card_list_event"].has("m_NowHp") and p["after_gain"]["m_NowHp"]==597 and p["after_gain"]["m_nowHp"]==0 and p["missing_packet_fields"].size()==3,"SPARSE_CREATION_EVENT_BEFORE_HP"): return
        var positional: Dictionary=reward.duplicate(true);positional["m_NowHp"]=123
        p=book.call("card_creation_preview",positional,2)
        if not check(p["after_gain"]["m_exp"]==123 and p["after_gain"]["m_bt_level"]==2 and p["after_gain"]["m_NowHp"]==597,"POSITIONAL_EXP_AND_HYPOTHETICAL_BT"): return
        positional["m_NowDamagedState"]=2
        if not check(not book.call("card_creation_preview",positional).get("ok",false),"POSITIONAL_SLOTS_INVALID"): return
        var bad: Dictionary=submit(TX,[notify(901,300,3,999),notify(902,"2800",2,9999)],v)
        if not check(not bad.get("ok",false) and same(view()["state"],v["state"]) and view()["token"]==v["token"],"INVALID_BATCH_NO_WRITE"): return
        bad=submit(TX,[notify(903,597,1,597)],v)
        if not check(not bad.get("ok",false) and view()["token"]==v["token"],"UNKNOWN_ONLY_NO_LOCAL_COMMIT"): return
        var rows: Array=[notify(901,300,3,999),notify(999,100,1,123),notify(902,2800,2,9999)]
        var result: Dictionary=submit(TX,rows,v)
        if not check(result.get("ok",false) and result.get("published",false) and result.get("event_intents",[])==["Event_XueLiang_Changed","Event_XueLiang_Changed"],"SYNC_COMMIT_TWO_MATCHED_EVENTS"): return
        var now: Dictionary=view()
        if not check(verify_v8(now),"MAX_HP_IGNORED_MASTER_EXACT"): return
        var expected: Dictionary=v["state"].duplicate(true)
        var expected_a: Dictionary=card_at(expected["cards"],901)
        var expected_b: Dictionary=card_at(expected["cards"],902)
        expected_a["m_NowHp"]=300
        expected_a["m_NowDamagedState"]=3
        expected_b["m_NowHp"]=2800
        if not check(same(now["state"],expected),"ONLY_SOURCE_OWNED_FIELDS_CHANGED"): return
        var dup: Dictionary=submit(TX,rows,now)
        if not check(dup.get("ok",false) and dup.get("duplicate",false) and dup.get("event_intents",["UNEXPECTED"]).is_empty() and view()["token"]==now["token"] and view()["generation"]==8 and same(view()["state"],now["state"]),"DUPLICATE_NO_NEW_GENERATION"): return
    else:
        if not check(verify_v8(v),"REOPEN_V8_MASTER_EXACT"): return
        var p: Dictionary=book.call("card_write_preview",v["state"]["packet_context"]["m_card_book"],v["state"]["packet_context"]["m_fabao_book"],int(v["state"]["packet_context"]["m_first_card_id"]),35)
        if not check(not p.get("representable",true) and not p.get("write_authorized",true),"REOPEN_BOOK_FENCE"): return
    if not check(account.call("close_account"),"LEASE_RELEASE"): return
    active=false
    if not check(view().is_empty(),"CLOSED_FENCE"): return
    print("A12O11A3A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
