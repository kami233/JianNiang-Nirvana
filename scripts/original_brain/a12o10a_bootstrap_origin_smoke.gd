extends SceneTree
const Gate=preload("res://scripts/original_brain/original_player_bootstrap_origin_stage90a.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var count: int=0
var finished: bool=false
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10A_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A12O10A_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10A_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func ack(g: RefCounted,p: Dictionary,code: int,body: Variant) -> bool:
    if p.is_empty(): return false
    return g.call("accept",p["session"],p["ticket"],p["request"],p["dest"],code,body)
func fence(g: RefCounted) -> bool:
    var r: Dictionary=g.call("report")
    return r["account_balance"]==null and r["player_state"]==null and not r["authority_verified"] and not r["packet_validated"] and not r["real_player_bound"] and not r["migration_authorized"] and r["master_blocked"]==14
func _run() -> void:
    var g: RefCounted=Gate.new()
    var login: Dictionary={"m_login_ok":{"m_login_str":"SYNTHETIC_ONLY","m_ip":"TEST_ONLY_NO_NETWORK","m_port":1,"m_extra_datas":[]}}
    OS.unset_environment("JN_O10A_EXPLICIT_TEST")
    if not check(not g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_DISABLED") and fence(g),"DEFAULT_DENIED"): return
    OS.set_environment("JN_O10A_EXPLICIT_TEST","1")
    for origin in ["PREVIEW","GM","SIGNIN_RECEIPTS","ORIGINAL_SERVER","LOCAL_NEW_ACCOUNT","IMPORTED_JSON"]:
        if g.call("begin",origin,"O10A_TEST_BAD"):
            check(false,"UNVERIFIED_ORIGINS_DENIED")
            return
    if not check(fence(g),"UNVERIFIED_ORIGINS_DENIED"): return
    if not check(not g.call("begin","SYNTHETIC_TRANSCRIPT","REAL_ACCOUNT"),"EXPLICIT_SESSION_NAMESPACE"): return
    if not check(g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_EXISTING") and fence(g),"EXISTING_BEGIN"): return
    if not check(not g.call("accept","O10A_TEST_EXISTING",1,901,0,9000001,login),"UNSOLICITED_DENIED"): return
    var p: Dictionary=g.call("issue")
    if not check(p.get("request")==901 and p.get("dest")==0 and g.call("issue").is_empty(),"LOGIN_ONE_PENDING"): return
    var detached: Dictionary=g.call("report")
    detached["pending"]["request"]=1050
    if not check(g.call("report")["pending"]==p,"REPORT_DETACHED"): return
    if not check(not g.call("accept","O10A_TEST_OTHER",p["ticket"],901,0,9000001,login) and not g.call("accept",p["session"],p["ticket"]+1,901,0,9000001,login) and not g.call("accept",p["session"],p["ticket"],901,109,9000001,login) and g.call("report")["pending"]==p,"WRONG_CORRELATION_DENIED"): return
    if not check(not ack(g,p,9002001,{"m_MyId":1}) and not ack(g,p,9000001,{}) and fence(g),"LOGIN_WRONG_RESPONSE_DENIED"): return
    if not check(ack(g,p,9000001,login) and fence(g) and not ack(g,p,9000001,login),"LOGIN_ACK_NOT_AUTHORITY"): return
    p=g.call("issue")
    if not check(p.get("request")==1000 and p.get("dest")==109 and not ack(g,p,9001001,{"m_need_create_player":0}),"BIND_BOOL_REQUIRED"): return
    if not check(ack(g,p,9001001,{"m_need_create_player":false}) and g.call("report")["phase"]=="ENTER" and fence(g),"EXISTING_SKIPS_CREATE"): return
    p=g.call("issue")
    if not check(p.get("request")==1002 and not ack(g,p,1,{"m_money":12345}) and ack(g,p,1,null) and fence(g),"ENTER_ACK_NOT_ASSETS"): return
    p=g.call("issue")
    if not check(p.get("request")==1050 and p.get("dest")==122 and not ack(g,p,9002001,{}) and not ack(g,p,9002001,{"m_MyId":0}),"PLAYER_ID_REQUIRED"): return
    if not check(ack(g,p,9002001,{"m_MyId":1,"m_money":0,"m_card_set":null}),"PLAYER_RESPONSE_OBSERVED"): return
    var r: Dictionary=g.call("report")
    if not check(r["phase"]=="PACKET_OBSERVED_UNVALIDATED" and r["packet_observed"] and r["missing_fields"].size()==Gate.TOP_FIELDS.size()-2 and r["missing_fields"].has("m_card_set") and not r["missing_fields"].has("m_money") and fence(g),"MISSING_NOT_ZERO_OR_EMPTY"): return
    if not check(g.call("issue").is_empty() and not ack(g,p,9002001,{"m_MyId":1}),"PLAYER_REPLAY_DENIED"): return
    g.call("reset_bootstrap_session")
    if not check(g.call("report")["phase"]=="IDLE" and not g.call("report")["packet_observed"] and not g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_EXISTING"),"DISCONNECT_INVALIDATES_SESSION"): return
    if not check(g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_NEW"),"NEW_BEGIN"): return
    var old: Dictionary=p
    p=g.call("issue")
    if not check(not ack(g,old,9002001,{"m_MyId":1}) and ack(g,p,9000001,login),"STALE_SESSION_DENIED"): return
    p=g.call("issue")
    if not check(ack(g,p,9001001,{"m_need_create_player":true}) and g.call("report")["phase"]=="CREATE", "NEW_REQUIRES_CREATE"): return
    p=g.call("issue")
    if not check(p.get("request")==1001 and p.get("dest")==109 and not ack(g,p,1,{"m_card_id_creation":12}),"CREATE_NO_ASSET_BODY"): return
    if not check(ack(g,p,1,null) and fence(g) and g.call("report")["phase"]=="ENTER","CREATE_ACK_NOT_GENESIS"): return
    p=g.call("issue")
    if not check(p.get("request")==1002 and ack(g,p,1,null),"NEW_ENTER"): return
    p=g.call("issue")
    if not check(p.get("request")==1050 and ack(g,p,9002001,{"m_MyId":2,"m_card_id_creation":12}) and fence(g),"NEW_PLAYER_STILL_UNVALIDATED"): return
    g.call("reset_bootstrap_session")
    for code in [2,9001000,9001002,9001003]:
        if not g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_FAIL_"+str(code)) or not ack(g,g.call("issue"),9000001,login) or not ack(g,g.call("issue"),9001001,{"m_need_create_player":true}):
            check(false,"CREATE_FAILURES_TERMINAL")
            return
        p=g.call("issue")
        if ack(g,p,code,{}) or not ack(g,p,code,null) or g.call("report")["phase"]!="FAILED" or not g.call("issue").is_empty() or not fence(g):
            check(false,"CREATE_FAILURES_TERMINAL")
            return
        g.call("reset_bootstrap_session")
    if not check(true,"CREATE_FAILURES_TERMINAL"): return
    if not check(g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_LOGIN_FAIL") and ack(g,g.call("issue"),2,null) and g.call("report")["phase"]=="FAILED" and fence(g),"LOGIN_FAILURE_TERMINAL"): return
    g.call("reset_bootstrap_session")
    if not check(g.call("begin","SYNTHETIC_TRANSCRIPT","O10A_TEST_BREAK") and not g.call("issue").is_empty(),"PENDING_BEFORE_DISCONNECT"): return
    p=g.call("report")["pending"]
    g.call("reset_bootstrap_session")
    if not check(not ack(g,p,9000001,login) and g.call("report")["pending"].is_empty() and fence(g),"DISCONNECT_CLEARS_PENDING"): return
    var record: RefCounted=Record.new()
    if not check(record.get("m_info")==null and not record.call("is_packet_bound") and fence(g),"MASTER_REMAINS_UNBOUND"): return
    OS.unset_environment("JN_O10A_EXPLICIT_TEST")
    finished=true
    print("A12O10A_PASS checks=%d master_blocked=14" % count)
    quit(0)
