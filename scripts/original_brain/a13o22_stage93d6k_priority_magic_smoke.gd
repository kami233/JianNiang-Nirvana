extends SceneTree
var scene: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(1700.0,true,false,true).timeout.connect(func():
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
        push_error("93D6K_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6K_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6K_MODE")
    var case_file: FileAccess=FileAccess.open(OS.get_environment("JN_O13_STAGE93D6K_CASE"),FileAccess.READ)
    if not check(case_file!=null,"CASE_FILE"): return
    var case_data: Dictionary=JSON.parse_string(case_file.get_as_text())
    case_file.close()
    var steps: Array=case_data["steps"]
    var iid: int=int(case_data["iid"])
    var end_gen: int=int(case_data["end"])
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(316 if mode=="COMMIT" else end_gen) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    if mode=="COMMIT":
        for i in range(steps.size()):
            h=head()
            var op: Dictionary=steps[i]
            var gen: int=int(h["generation"])
            var token: String=str(h["token"])
            var tag: String="G"+str(gen+1)+"_"
            if op["kind"]=="STAGE93D6J_TEST_STOCK_V1":
                if not check(account.call("magic93_k_provision_test",str(op["wire"]["tx_id"]),gen,token).get("published",false),tag+"STOCK"): return
            else:
                var w: Dictionary=op["wire"]
                var code: int=int(w["request_code"])
                var response: int=int(w["response_code"])
                var packet: Dictionary=w["packet"]
                var q: Dictionary=account.call("magic93_j_quote",code,packet,gen,token)
                if not check(not q.is_empty(),tag+"QUOTE",packet): return
                var bad_packet: Dictionary=packet.duplicate(true)
                if code==1164: bad_packet["m_make_item"]["m_recipe_id"]=0
                else: bad_packet["mitem_id"]=6073
                if not check(account.call("magic93_j_quote",code,bad_packet,gen,token).is_empty() and unchanged(h),tag+"BAD_PACKET"): return
                var req: Dictionary=account.call("magic93_j_issue",code,packet,gen,token)
                if not check(not req.is_empty() and same(req["packet"],packet) and int(req["dest"])==122,tag+"NATIVE"): return
                var ticket: String=str(req["ticket"])
                if not check(not account.call("magic93_j_accept",ticket,code,122,response,{"bad":true}).get("ok",false) and unchanged(h),tag+"BAD_ACK"): return
                if not check(not account.call("magic93_j_accept",ticket,code,122,2,null).get("ok",false) and unchanged(h),tag+"NG"): return
                var retry: Dictionary=account.call("magic93_j_issue",code,packet,gen,token)
                if not check(not retry.is_empty(),tag+"RETRY"): return
                var result: Dictionary=account.call("magic93_j_accept",str(retry["ticket"]),code,122,response,w["result"])
                if not check(result.get("published",false),tag+"COMMIT",result): return
                var post: Dictionary=head()
                if not check(not account.call("magic93_j_accept",str(retry["ticket"]),code,122,response,w["result"]).get("ok",false) and unchanged(post),tag+"DUPLICATE"): return
            if not check(int(head()["generation"])==gen+1,tag+"GEN"): return
    h=head()
    var card: Dictionary=store.call("_a10_card",h["state"],iid)
    if not check(int(card["m_card_id"])==int(case_data["terminal"]) and int(card["m_level"])==int(case_data["level"]) and int(card["m_exp"])==0,"FINAL_CARD",card): return
    if not check(int(h["state"]["resources"]["m_money"])==2542 and h["state"]["cards"].size()==7,"ASSETS"): return
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],{"m_target_item_id":148201002,"m_quantity":3,"m_begin_time":1700007200}),"HATCH_PRESERVED"): return
    if not check(int(card["m_NowHp"])==int(steps[0]["card"]["m_NowHp"]) and int(card["m_NowMaxHp"])==int(steps[0]["card"]["m_NowMaxHp"]),"HP_PRESERVED"): return
    if not check(store.call("magic93_j_spec",int(card["m_card_id"])).is_empty() and account.call("magic93_j_quote",2004,{"m_card_inst_id":iid,"mitem_id":7018},end_gen,str(h["token"])).is_empty(),"NEXT_DOMAIN_FENCE"): return
    print("93D6K_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6K_PASS mode="+mode+" checks="+str(count));finish(0)
