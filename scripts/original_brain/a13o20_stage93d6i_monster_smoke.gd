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
        push_error("93D6I_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    count+=1;print("93D6I_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func unchanged(v: Dictionary) -> bool:
    var h: Dictionary=head();return h.get("token")==v.get("token") and same(h["state"],v["state"])
func status(t: int) -> Dictionary:
    return store.call("hatch93_e_status",head()["state"],t)
const STEPS=[{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_170"},"main_cfg":148201002,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7016":1,"7018":3},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":936,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},{"kind":"STAGE93D6I_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93D6I_EVOLVE_171","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":935,"m_make_item":{"m_recipe_id":12045,"m_card_inst_id":[936,935],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}},"result":null}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_172","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7015},"result":{"m_new_level":5,"m_new_exp":1}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_173","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7016},"result":{"m_new_level":5,"m_new_exp":3}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_174","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7017},"result":{"m_new_level":5,"m_new_exp":8}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_175","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":6,"m_new_exp":8}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_176","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7016},"result":{"m_new_level":7,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_177","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":8,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_178","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":9,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_179","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":10,"m_new_exp":0}}},{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_180"},"main_cfg":148201102,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":937,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},{"kind":"STAGE93D6I_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93D6I_EVOLVE_181","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":935,"m_make_item":{"m_recipe_id":12046,"m_card_inst_id":[937,935],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}},"result":null}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_182","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":11,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_183","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":12,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_184","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":13,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_185","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":14,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_186","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":15,"m_new_exp":0}}},{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_187"},"main_cfg":148201202,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":938,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},{"kind":"STAGE93D6I_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93D6I_EVOLVE_188","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":935,"m_make_item":{"m_recipe_id":12047,"m_card_inst_id":[938,935],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}},"result":null}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_189","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":16,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_190","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":17,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_191","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":18,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_192","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":19,"m_new_exp":0}}},{"kind":"STAGE93D6I_FEED_ACK_V1","wire":{"tx_id":"A10B_93D6I_FEED_193","request_code":2004,"response_code":9009221,"dest":122,"packet":{"m_card_inst_id":935,"mitem_id":7018},"result":{"m_new_level":20,"m_new_exp":0}}},{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_194"},"main_cfg":148201302,"money":30000,"items":{"6074":5},"card":null},{"kind":"STAGE93D6I_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93D6I_EVOLVE_195","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":935,"m_make_item":{"m_recipe_id":12048,"m_card_inst_id":[935],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}},"result":null}}]
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6I_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene)
    await process_frame;await process_frame
    if not check(scene.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(170 if mode=="COMMIT" else 196) and int(h["master_blocked"])==14 and not h["real_player_bound"],"HEAD"): return
    if mode=="COMMIT":
        for i in range(STEPS.size()):
            h=head()
            var op: Dictionary=STEPS[i]
            var gen: int=int(h["generation"])
            var token: String=str(h["token"])
            var tag: String="G"+str(gen+1)+"_"
            if op["kind"]=="STAGE93D6I_TEST_STOCK_V1":
                if not check(account.call("magic93_i_provision_test",gen,token).get("published",false),tag+"STOCK"): return
            else:
                var w: Dictionary=op["wire"]
                var code: int=int(w["request_code"])
                var response: int=int(w["response_code"])
                var packet: Dictionary=w["packet"]
                var q: Dictionary=account.call("magic93_i_quote",code,packet,gen,token)
                if not check(not q.is_empty(),tag+"QUOTE",packet): return
                var bad_packet: Dictionary=packet.duplicate(true)
                if code==1164: bad_packet["m_make_item"]["m_recipe_id"]=0
                else: bad_packet["mitem_id"]=6073
                if not check(account.call("magic93_i_quote",code,bad_packet,gen,token).is_empty() and unchanged(h),tag+"BAD_PACKET"): return
                var req: Dictionary=account.call("magic93_i_issue",code,packet,gen,token)
                if not check(not req.is_empty() and same(req["packet"],packet) and int(req["dest"])==122,tag+"NATIVE"): return
                var ticket: String=str(req["ticket"])
                if not check(not account.call("magic93_i_accept",ticket,code,122,response,{"bad":true}).get("ok",false) and unchanged(h),tag+"BAD_ACK"): return
                if not check(not account.call("magic93_i_accept",ticket,code,122,2,null).get("ok",false) and unchanged(h),tag+"NG"): return
                var retry: Dictionary=account.call("magic93_i_issue",code,packet,gen,token)
                if not check(not retry.is_empty(),tag+"RETRY"): return
                var result: Dictionary=account.call("magic93_i_accept",str(retry["ticket"]),code,122,response,w["result"])
                if not check(result.get("published",false),tag+"COMMIT",result): return
                var post: Dictionary=head()
                if not check(not account.call("magic93_i_accept",str(retry["ticket"]),code,122,response,w["result"]).get("ok",false) and unchanged(post),tag+"DUPLICATE"): return
            if not check(int(head()["generation"])==gen+1,tag+"GEN"): return
    h=head()
    var card: Dictionary=store.call("_a10_card",h["state"],935)
    if not check(int(card["m_card_id"])==158301002 and int(card["m_level"])==20 and int(card["m_exp"])==0,"FINAL_CARD",card): return
    if not check(int(h["state"]["resources"]["m_money"])==2542 and h["state"]["cards"].size()==6,"ASSETS"): return
    if not check(same(h["state"]["packet_context"]["m_hatch_info"],{"m_target_item_id":148201002,"m_quantity":3,"m_begin_time":1700007200}),"HATCH_PRESERVED"): return
    if not check(int(card["m_NowHp"])==1701 and int(card["m_NowMaxHp"])==1701,"HP_PRESERVED"): return
    if not check(account.call("magic93_i_quote",2004,{"m_card_inst_id":935,"mitem_id":7018},196,str(h["token"])).is_empty(),"NEXT_DOMAIN_FENCE"): return
    print("93D6I_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"token":h["token"],"state":h["state"]}))
    print("93D6I_PASS mode="+mode+" checks="+str(count));finish(0)
