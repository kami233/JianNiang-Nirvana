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
        push_error("93D6H_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6H_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6H_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(165 if mode=="COMMIT" else 170) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    var packet: Dictionary={"m_card_inst_id":935,"mitem_id":7015}
    if mode=="COMMIT":
        if not check(account.call("feed93_h_quote",packet,165,str(h["token"])).is_empty(),"NO_FOOD"): return
        if not check(account.call("feed93_h_provision_test",165,str(h["token"])).get("published",false),"STOCK"): return
        h=head()
        if not check(account.call("feed93_h_quote",packet,165,str(h["token"])).is_empty(),"STALE_HEAD"): return
        if not check(account.call("feed93_h_quote",{"m_card_inst_id":901,"mitem_id":7015},166,str(h["token"])).is_empty(),"NORMAL_CARD_FENCE"): return
        if not check(account.call("feed93_h_quote",{"m_card_inst_id":935,"mitem_id":6073},166,str(h["token"])).is_empty(),"WRONG_FOOD"): return
        if not check(account.call("feed93_h_quote",{"m_card_inst_id":999999,"mitem_id":7015},166,str(h["token"])).is_empty(),"MISSING_CARD"): return
        var samples: Array=[[7015,1,3],[7016,2,1],[7017,3,0],[7018,5,0]]
        for i in range(samples.size()):
            h=head()
            var sample: Array=samples[i]
            var gen: int=int(h["generation"])
            var food_packet: Dictionary={"m_card_inst_id":935,"mitem_id":sample[0]}
            var body: Dictionary={"m_new_level":sample[1],"m_new_exp":sample[2]}
            var pending: Dictionary=account.call("feed93_h_issue",food_packet,gen,str(h["token"]))
            var tag: String="F"+str(sample[0])+"_"
            if not check(pending.get("request_code")==2004 and pending.get("dest")==122 and same(pending.get("packet"),food_packet),tag+"NATIVE"): return
            var ticket: String=str(pending["ticket"])
            if not check(account.call("feed93_h_issue",food_packet,gen,str(h["token"])).is_empty(),tag+"INFLIGHT"): return
            if not check(not account.call("feed93_h_accept","wrong",2004,122,9009221,body).get("ok",false) and unchanged(h),tag+"WRONG_TICKET"): return
            if not check(not account.call("feed93_h_accept",ticket,2004,122,9009220,body).get("ok",false) and unchanged(h),tag+"WRONG_CODE"): return
            if not check(not account.call("feed93_h_accept",ticket,2004,122,9009221,{"m_new_level":6,"m_new_exp":0}).get("ok",false) and unchanged(h),tag+"CAP"): return
            if not check(not account.call("feed93_h_accept",ticket,2004,122,9009221,{"m_new_level":sample[1],"m_new_exp":10}).get("ok",false) and unchanged(h),tag+"BAD_EXP"): return
            if not check(not account.call("feed93_h_accept",ticket,2004,122,9009221,{"m_new_level":1,"m_new_exp":0}).get("ok",false) and unchanged(h),tag+"NONADVANCING"): return
            if not check(not account.call("feed93_h_accept",ticket,2004,122,2,null).get("ok",false) and unchanged(h),tag+"NG"): return
            var retry: Dictionary=account.call("feed93_h_issue",food_packet,gen,str(h["token"]))
            if not check(not retry.is_empty(),tag+"RETRY"): return
            var accepted: Dictionary=account.call("feed93_h_accept",str(retry["ticket"]),2004,122,9009221,body)
            if not check(accepted.get("published",false) and int(head()["generation"])==gen+1,tag+"COMMIT",accepted): return
            h=head()
            if not check(not account.call("feed93_h_accept",str(retry["ticket"]),2004,122,9009221,body).get("ok",false) and unchanged(h),tag+"DUPLICATE"): return
            var grown: Dictionary=store.call("_a10_card",h["state"],935)
            if not check(int(grown["m_level"])==int(sample[1]) and int(grown["m_exp"])==int(sample[2]) and int(h["state"]["resources"]["items"].get(str(sample[0]),0))==1,tag+"STATE"): return
    h=head()
    var card: Dictionary=store.call("_a10_card",h["state"],935)
    if not check(int(card["m_level"])==5 and int(card["m_exp"])==0,"FINAL_CARD"): return
    var all_food: bool=true
    for food in [7015,7016,7017,7018]:
        all_food=all_food and int(h["state"]["resources"]["items"].get(str(food),0))==1
    if not check(all_food,"ITEMS"): return
    if not check(int(card["m_NowHp"])==1701 and int(card["m_NowMaxHp"])==1701 and int(card["m_NowDamagedState"])==0,"HP_PRESERVED"): return
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],{"m_target_item_id":148201002,"m_quantity":3,"m_begin_time":1700007200}),"HATCH_PRESERVED"): return
    if not check(account.call("feed93_h_quote",packet,170,str(h["token"])).is_empty() and unchanged(h),"MAX_FENCE"): return
    print("93D6H_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6H_PASS mode="+mode+" checks="+str(count));finish(0)
