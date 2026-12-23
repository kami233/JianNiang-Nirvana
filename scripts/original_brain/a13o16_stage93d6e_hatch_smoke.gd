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
        push_error("93D6E_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6E_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6E_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(159 if mode=="COMMIT" else 161) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    var packet: Dictionary={"m_target_item_id":148201002,"m_soul_quantity":3}
    var body: Dictionary={"m_target_item_id":148201002,"m_quantity":0,"m_begin_time":1700000000}
    if mode=="COMMIT":
        if not check(status(1700000000).get("phase")=="UNSUPPORTED" and account.call("hatch93_e_quote",packet,159,str(h["token"])).is_empty(),"OLD_PLACEHOLDER_FENCE"): return
        if not check(not account.call("hatch93_e_provision_test",159,"wrong").get("ok",false) and unchanged(h),"STALE_STOCK"): return
        var setup: Dictionary=account.call("hatch93_e_provision_test",159,str(h["token"]))
        if not check(setup.get("published",false) and int(head()["generation"])==160,"STOCK",setup.get("reason")): return
        h=head()
        if not check(status(1700000000).get("phase")=="IDLE" and int(h["state"]["resources"]["items"].get("648201002",0))==3,"IDLE_CORE"): return
        var q: Dictionary=account.call("hatch93_e_quote",packet,160,str(h["token"]))
        if not check(q.get("core")=="648201002" and int(q.get("quantity",0))==3,"QUOTE",q): return
        if not check(account.call("hatch93_e_quote",{"m_target_item_id":148201002,"m_soul_quantity":2},160,str(h["token"])).is_empty(),"WRONG_COST"): return
        if not check(account.call("hatch93_e_quote",{"m_target_item_id":148101001,"m_soul_quantity":3},160,str(h["token"])).is_empty(),"MISSING_CORE"): return
        var pending: Dictionary=account.call("hatch93_e_issue",packet,160,str(h["token"]))
        if not check(pending.get("request_code")==2001 and pending.get("dest")==122 and same(pending.get("packet"),packet),"NATIVE_2001"): return
        var ticket: String=str(pending["ticket"])
        if not check(account.call("hatch93_e_issue",packet,160,str(h["token"])).is_empty(),"INFLIGHT_FENCE"): return
        if not check(not account.call("hatch93_e_accept","wrong",2001,122,9009220,body).get("ok",false) and unchanged(h),"WRONG_TICKET"): return
        if not check(not account.call("hatch93_e_accept",ticket,2001,122,9009220,{"m_target_item_id":148101001,"m_quantity":0,"m_begin_time":1700000000}).get("ok",false) and unchanged(h),"BAD_ACK"): return
        if not check(not account.call("hatch93_e_accept",ticket,2001,122,9009220,{"m_target_item_id":148201002,"m_quantity":0,"m_begin_time":0}).get("ok",false) and unchanged(h),"BAD_TIME"): return
        var accepted: Dictionary=account.call("hatch93_e_accept",ticket,2001,122,9009220,body)
        if not check(accepted.get("published",false) and int(head()["generation"])==161,"COMMIT",accepted.get("reason")): return
        h=head()
        if not check(not account.call("hatch93_e_accept",ticket,2001,122,9009220,body).get("ok",false) and unchanged(h),"DUPLICATE"): return
    h=head()
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],body) and not h["state"]["resources"]["items"].has("648201002"),"PERSISTED"): return
    if not check(same(status(1700000000),{"phase":"INCUBATING","remaining":3600}),"T3600"): return
    if not check(same(status(1700003599),{"phase":"INCUBATING","remaining":1}),"T1"): return
    if not check(same(status(1700003600),{"phase":"READY","remaining":0}),"T0"): return
    if not check(same(status(1700003601),{"phase":"READY","remaining":0}),"T_AFTER"): return
    if not check(account.call("hatch93_e_quote",packet,161,str(h["token"])).is_empty() and unchanged(h),"ACTIVE_FENCE"): return
    print("93D6E_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6E_PASS mode="+mode+" checks="+str(count));finish(0)
