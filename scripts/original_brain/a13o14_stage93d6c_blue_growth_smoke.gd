extends SceneTree
var scene: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(540.0,true,false,true).timeout.connect(func():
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
        push_error("93D4_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D4_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func row(iid: int) -> Dictionary:
    for v in head()["state"]["cards"]:
        if int(v["m_card_inst_id"])==iid: return v
    return {}
func attrs(iid: int) -> Array:
    var a: Dictionary=account.call("attributes",iid)
    return [int(a["hp"]),int(a["att"]),int(a["def"])] if a.get("ok",false) else []
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D4_MODE")
    var spec: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_STAGE93D4_CASE")))
    if not check(spec is Dictionary and mode in ["COMMIT","REOPEN"],"SPEC"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    var iid: int=int(spec["main"])
    if not check(int(start["generation"])==(159 if mode=="COMMIT" else 159+2*spec["steps"].size()) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    if not check(store.call("growth93_d4_index").get("rows",{}).size()==1694,"INDEX"): return
    if mode=="COMMIT":
        for step in spec["steps"]:
            var g: int=int(step["generation"]);var tag: String="R"+str(int(step["row"]["recipe_id"]))+"_";var h: Dictionary=head()
            if not check(int(h["generation"])==g and (g==159 or int(row(iid).get("m_card_id",0))==int(step["row"]["main"])),tag+"START"): return
            var tx: String=step["setup"]["wire"]["tx_id"]
            if not check(not account.call("growth93_d4_provision_test",tx,g,"wrong").get("ok",false) and unchanged(h),tag+"STALE"): return
            var stock: Dictionary=account.call("growth93_d4_provision_test",tx,g,str(h["token"]))
            if not check(stock.get("published",false) and int(head()["generation"])==g+1,tag+"STOCK",stock.get("reason")): return
            h=head();var packet: Dictionary=step["op"]["wire"]["packet"]
            var offer: Dictionary=account.call("growth93_d4_quote",packet,g+1,str(h["token"]))
            if not check(int(offer.get("target",0))==int(step["row"]["target"]) and int(offer.get("money",-1))==int(step["row"]["money"]),tag+"QUOTE",offer): return
            var invalid: Dictionary=packet.duplicate(true);invalid["m_make_item"]["m_recipe_id"]=0
            if not check(account.call("growth93_d4_quote",invalid,g+1,str(h["token"])).is_empty(),tag+"WRONG_RECIPE"): return
            invalid=packet.duplicate(true);invalid["m_make_item"]["m_card_inst_id"]=[901,iid]
            if not check(account.call("growth93_d4_quote",invalid,g+1,str(h["token"])).is_empty(),tag+"WRONG_MATERIAL"): return
            var intent: Dictionary=account.call("growth93_d4_issue",packet,g+1,str(h["token"]))
            if not check(intent.get("request_code")==1164 and intent.get("dest")==122 and same(intent.get("packet"),packet),tag+"NATIVE_1164"): return
            var ticket: String=str(intent["ticket"])
            if not check(not account.call("growth93_d4_accept",ticket,1164,122,1,{}).get("ok",false) and unchanged(h),tag+"BAD_ACK"): return
            var ack: Dictionary=account.call("growth93_d4_accept",ticket,1164,122,1,null)
            if not check(ack.get("published",false) and int(head()["generation"])==g+2,tag+"COMMIT",ack.get("reason")): return
            var post: Dictionary=head()
            if not check(not account.call("growth93_d4_accept",ticket,1164,122,1,null).get("ok",false) and unchanged(post),tag+"DUPLICATE"): return
            if not check(int(row(iid).get("m_card_id",0))==int(step["row"]["target"]) and same(attrs(iid),step["attrs"]) and int(row(iid)["m_level"])==2 and int(row(iid)["m_exp"])==0,tag+"ATTR",attrs(iid)): return
            if not check(post["state"]["cards"].size()==6 and int(post["state"]["resources"]["m_money"])==2542 and same(attrs(901),[2820,708,404]),tag+"STOCK_CONSERVED"): return
    if not check(int(row(iid).get("m_card_id",0))==int(spec["terminal"]),"FINAL_CARD"): return
    if not check(account.call("growth93_d4_spec",iid).is_empty(),"TERMINAL_FENCE"): return
    if not check(same(attrs(iid),spec["steps"][-1]["attrs"]) and same(attrs(901),[2820,708,404]),"FINAL_ATTR"): return
    var final: Dictionary=head()
    print("93D4_WITNESS "+JSON.stringify({"generation":int(final["generation"]),"token":final["token"],"state":final["state"],"attrs":attrs(iid)}))
    print("93D4_PASS mode="+mode+" checks="+str(count));finish(0)
