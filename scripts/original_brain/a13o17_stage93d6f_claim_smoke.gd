extends SceneTree
var scene: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(scene):
        scene.call("_close_native_page")
        if scene.get("_a5_ui_account")!=null and not scene.call("detach_a5_test_ui"): code=2
        scene.queue_free()
    quit(code)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("93D6F_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6F_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6F_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(161 if mode=="COMMIT" else 162) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    var packet: Dictionary={"m_target_item_id":148201002}
    var body: Dictionary={"m_type":0,"m_item_id":148201002,"m_item_inst_id":935,"m_level":1}
    if mode=="COMMIT":
        if not check(status(1700003599).get("phase")=="INCUBATING","T1"): return
        if not check(account.call("hatch93_f_issue",packet,1700003599,161,str(h["token"])).is_empty() and unchanged(h),"EARLY_FENCE"): return
        if not check(status(1700003600).get("phase")=="READY","T0"): return
        if not check(account.call("hatch93_f_quote",{"m_target_item_id":148101001},1700003600,161,str(h["token"])).is_empty(),"WRONG_TARGET"): return
        if not check(account.call("hatch93_f_quote",packet,1700003600,160,str(h["token"])).is_empty(),"STALE_HEAD"): return
        var pending: Dictionary=account.call("hatch93_f_issue",packet,1700003600,161,str(h["token"]))
        if not check(pending.get("request_code")==2003 and pending.get("dest")==122 and same(pending.get("packet"),packet),"NATIVE_2003",pending): return
        var ticket: String=str(pending["ticket"])
        if not check(account.call("hatch93_f_issue",packet,1700003600,161,str(h["token"])).is_empty(),"INFLIGHT_FENCE"): return
        if not check(not account.call("hatch93_f_accept","wrong",2003,122,9002006,body).get("ok",false) and unchanged(h),"WRONG_TICKET"): return
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,9009220,body).get("ok",false) and unchanged(h),"WRONG_CODE"): return
        var bad: Dictionary=body.duplicate(true);bad["m_item_id"]=148101001
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,9002006,bad).get("ok",false) and unchanged(h),"WRONG_CARD"): return
        bad=body.duplicate(true);bad["m_item_inst_id"]=901
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,9002006,bad).get("ok",false) and unchanged(h),"DUPLICATE_ID"): return
        bad=body.duplicate(true);bad["m_level"]=6
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,9002006,bad).get("ok",false) and unchanged(h),"BAD_LEVEL"): return
        bad=body.duplicate(true);bad["m_type"]=1
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,9002006,bad).get("ok",false) and unchanged(h),"BAD_TYPE"): return
        if not check(not account.call("hatch93_f_accept",ticket,2003,122,2,null).get("ok",false) and unchanged(h),"NG_UNCHANGED"): return
        var retry: Dictionary=account.call("hatch93_f_issue",packet,1700003600,161,str(h["token"]))
        if not check(not retry.is_empty(),"RETRY"): return
        var accepted: Dictionary=account.call("hatch93_f_accept",str(retry["ticket"]),2003,122,9002006,body)
        if not check(accepted.get("published",false) and int(head()["generation"])==162,"COMMIT",accepted): return
        h=head()
        if not check(not account.call("hatch93_f_accept",str(retry["ticket"]),2003,122,9002006,body).get("ok",false) and unchanged(h),"DUPLICATE_ACK"): return
    h=head()
    if not check(h["state"]["cards"].size()==6,"CARD_COUNT"): return
    if not check(same(h["state"]["cards"][-1],{"m_card_id":148201002,"m_card_inst_id":935,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":1701,"m_NowMaxHp":1701,"m_NowDamagedState":0,"m_slots":[]}),"CARD_FIELDS",h["state"]["cards"][-1]): return
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],{"m_target_item_id":0,"m_quantity":0,"m_begin_time":0}),"HATCH_EMPTY"): return
    if not check(same(status(1700003601),{"phase":"IDLE","remaining":0}),"IDLE"): return
    if not check(account.call("hatch93_f_quote",packet,1700003601,162,str(h["token"])).is_empty() and unchanged(h),"CLAIM_FENCE"): return
    print("93D6F_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6F_PASS mode="+mode+" checks="+str(count));finish(0)
