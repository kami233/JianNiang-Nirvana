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
        push_error("93D6G_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6G_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6G_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(162 if mode=="COMMIT" else 165) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    var packet: Dictionary={"m_item_id":6073,"m_quantity":3}
    var body: Dictionary={"m_target_item_id":148201002,"m_quantity":3,"m_begin_time":1700007200}
    var now: int=1700007260
    if mode=="COMMIT":
        if not check(account.call("hatch93_g_quote",packet,now,162,str(h["token"])).is_empty(),"IDLE_FENCE"): return
        if not check(account.call("hatch93_g_provision_test",162,str(h["token"])).get("published",false),"STOCK"): return
        h=head()
        var begin: Dictionary=account.call("hatch93_e_issue",{"m_target_item_id":148201002,"m_soul_quantity":3},163,str(h["token"]))
        if not check(begin.get("request_code")==2001 and begin.get("dest")==122,"NATIVE_2001"): return
        if not check(account.call("hatch93_e_accept",str(begin["ticket"]),2001,122,9009220,{"m_target_item_id":148201002,"m_quantity":0,"m_begin_time":1700007200}).get("published",false),"BEGIN"): return
        h=head()
        if not check(int(h["generation"])==164 and status(now).get("remaining")==3540,"ACTIVE"): return
        if not check(account.call("hatch93_g_quote",packet,now,163,str(h["token"])).is_empty(),"STALE_HEAD"): return
        if not check(account.call("hatch93_g_quote",{"m_item_id":6074,"m_quantity":3},now,164,str(h["token"])).is_empty(),"WRONG_ITEM"): return
        if not check(account.call("hatch93_g_quote",{"m_item_id":6073,"m_quantity":0},now,164,str(h["token"])).is_empty(),"ZERO_FENCE"): return
        if not check(account.call("hatch93_g_quote",{"m_item_id":6073,"m_quantity":7},now,164,str(h["token"])).is_empty(),"MAX_FENCE"): return
        if not check(account.call("hatch93_g_quote",packet,1700007199,164,str(h["token"])).is_empty(),"BEFORE_FENCE"): return
        if not check(account.call("hatch93_g_quote",packet,1700010800,164,str(h["token"])).is_empty(),"READY_FENCE"): return
        var odds_ok: bool=true
        for n in range(1,7):
            var q: Dictionary=account.call("hatch93_g_quote",{"m_item_id":6073,"m_quantity":n},now,164,str(h["token"]))
            odds_ok=odds_ok and int(q.get("display_percent",0))==n*5
        if not check(odds_ok,"DISPLAY_ODDS"): return
        var pending: Dictionary=account.call("hatch93_g_issue",packet,now,164,str(h["token"]))
        if not check(pending.get("request_code")==2002 and pending.get("dest")==122 and same(pending.get("packet"),packet),"NATIVE_2002"): return
        var ticket: String=str(pending["ticket"])
        if not check(account.call("hatch93_g_issue",packet,now,164,str(h["token"])).is_empty(),"INFLIGHT_FENCE"): return
        if not check(not account.call("hatch93_g_accept","wrong",2002,122,9009220,body).get("ok",false) and unchanged(h),"WRONG_TICKET"): return
        if not check(not account.call("hatch93_g_accept",ticket,2002,122,9002006,body).get("ok",false) and unchanged(h),"WRONG_CODE"): return
        var bad: Dictionary=body.duplicate(true);bad["m_target_item_id"]=158403001
        if not check(not account.call("hatch93_g_accept",ticket,2002,122,9009220,bad).get("ok",false) and unchanged(h),"UNKNOWN_TARGET"): return
        bad=body.duplicate(true);bad["m_quantity"]=0
        if not check(not account.call("hatch93_g_accept",ticket,2002,122,9009220,bad).get("ok",false) and unchanged(h),"BAD_QUANTITY"): return
        bad=body.duplicate(true);bad["m_begin_time"]=1700007260
        if not check(not account.call("hatch93_g_accept",ticket,2002,122,9009220,bad).get("ok",false) and unchanged(h),"CHANGED_TIME"): return
        if not check(not account.call("hatch93_g_accept",ticket,2002,122,2,null).get("ok",false) and unchanged(h),"NG_UNCHANGED"): return
        var retry: Dictionary=account.call("hatch93_g_issue",packet,now,164,str(h["token"]))
        if not check(not retry.is_empty(),"RETRY"): return
        var accepted: Dictionary=account.call("hatch93_g_accept",str(retry["ticket"]),2002,122,9009220,body)
        if not check(accepted.get("published",false) and int(head()["generation"])==165,"COMMIT",accepted): return
        h=head()
        if not check(not account.call("hatch93_g_accept",str(retry["ticket"]),2002,122,9009220,body).get("ok",false) and unchanged(h),"DUPLICATE_ACK"): return
    h=head()
    if not check(int(h["state"]["resources"]["items"].get("6073",0))==3 and not h["state"]["resources"]["items"].has("648201002"),"ITEMS"): return
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],body),"HATCH_FIELDS"): return
    if not check(h["state"]["cards"].size()==6 and int(h["state"]["cards"][-1]["m_card_inst_id"])==935,"CARDS"): return
    if not check(status(now).get("remaining")==3540 and status(1700010800).get("phase")=="READY","TIME_PRESERVED"): return
    if not check(account.call("hatch93_g_quote",packet,now,165,str(h["token"])).is_empty() and unchanged(h),"ONCE_FENCE"): return
    print("93D6G_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6G_PASS mode="+mode+" checks="+str(count));finish(0)
