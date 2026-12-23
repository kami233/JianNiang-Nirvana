extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
var mode: String
func _initialize() -> void:
    create_timer(210.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T3_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T3_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func attrs(iid: int) -> Dictionary: return account.call("ui_attributes",iid)
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func queue() -> Control: return page().get("_queue") as Control if is_instance_valid(page()) else null
func button(n: Node,id: String) -> BaseButton:
    return n.find_child(id,true,false) as BaseButton if is_instance_valid(n) else null
func tap(n: Node,id: String) -> bool:
    var b: BaseButton=button(n,id)
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func entry() -> bool:
    if is_instance_valid(page()): return false
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func open_queue() -> bool:
    if not tap(page(),"idListBtn"): return false
    await create_timer(0.26).timeout;await process_frame
    return is_instance_valid(queue()) and bool(queue().get("_ready_input"))
func close_queue() -> bool:
    if not tap(page(),"idClose"): return false
    await create_timer(0.26).timeout;await process_frame
    return not is_instance_valid(queue()) and is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame;await process_frame

func card() -> Dictionary:
    for row in head()["state"]["cards"]:
        if int(row["m_card_inst_id"])==935: return row
    return {}
func attrs_all() -> Dictionary:
    return {"901":attrs(901),"902":attrs(902),"935":attrs(935)}
func support_exact(p: Dictionary) -> bool:
    var m: Dictionary=p["935"]
    if not m.get("ok",false) or m.get("support")!={"hp":0.0,"att":0.0,"def":0.0}: return false
    for key in ["901","902"]:
        var x: Dictionary=p[key]
        if not x.get("ok",false) or float(x["support"]["hp"])!=0.0 or not is_equal_approx(float(x["support"]["att"]),float(m["att"])*0.1) or not is_equal_approx(float(x["support"]["def"]),float(m["def"])*0.15): return false
    return same(head()["state"]["forms"][1]["m_slots"],[{"m_pos":0,"m_card_inst_id":935}])
func linked(old: Dictionary,now: Dictionary) -> bool:
    if not support_exact(now): return false
    for key in ["901","902"]:
        if now[key]["hp"]!=old[key]["hp"]: return false
        for stat in ["att","def"]:
            var expected: float=float(now[key]["support"][stat])-float(old[key]["support"][stat])
            var actual: float=float(now[key][stat])-float(old[key][stat])
            # Final source floor may move by one when the unrounded base is fractional.
            if abs(actual-expected)>=1.000001: return false
    return true
func emit_attrs(label: String,p: Dictionary) -> void:
    print("93D6T3_ATTR "+JSON.stringify({"label":label,"generation":head()["generation"],"card":card(),"forms":head()["state"]["forms"],"attrs":p}))
func no_extra(before: Dictionary,after: Dictionary) -> bool:
    return same(before["state"]["forms"],after["state"]["forms"]) and same(before["state"]["bag"],after["state"]["bag"]) and same(before["state"]["packet_context"],after["state"]["packet_context"])
func quote(code: int,packet: Dictionary) -> Dictionary:
    var h: Dictionary=head()
    return account.call("magic93_j_quote",code,packet,int(h["generation"]),str(h["token"]))
func issue_growth(code: int,packet: Dictionary) -> Dictionary:
    var h: Dictionary=head()
    return account.call("magic93_j_issue",code,packet,int(h["generation"]),str(h["token"]))
func accept_growth(p: Dictionary,code: int,response: int,body: Variant) -> Dictionary:
    return account.call("magic93_j_accept",str(p["ticket"]),code,122,response,body)
func page_fail(step: String, detail: Dictionary={}) -> bool:
    print("93D6T3H_PAGE_DIAGNOSTIC "+JSON.stringify({"step":step,"generation":head().get("generation",0),"detail":detail}))
    return false
func verify_page() -> bool:
    var pre: Dictionary=head()
    var proj: Dictionary=attrs_all()
    if not entry(): return page_fail("FORMMAIN_ENTRY",{"read_scope":account.call("support93_ui_read_scope"),"write_scope":account.call("support93_ui_scope"),"card":card()})
    if not await open_queue(): return page_fail("QUEUE_OPEN",{"report":page().call("report") if is_instance_valid(page()) else {}})
    if not tap(queue(),"idBtnFriend"): return page_fail("SUPPORT_TAB",{"report":queue().call("report")})
    var q: Control=queue()
    var r: Dictionary=q.call("report")
    var al: Label=q.find_child("idAttAdd",true,false) as Label
    var dl: Label=q.find_child("idDefAdd",true,false) as Label
    var change: BaseButton=button(q,"idBtnChange")
    var expected_att: String="+"+str(int(floor(float(proj["935"]["att"])*0.1)))
    var expected_def: String="+"+str(int(floor(float(proj["935"]["def"])*0.15)))
    var ok: bool=q.call("is_support") and same(r.get("slot_iids",[]),[935,0,0,0,0,0]) and r.get("missing",[]).is_empty() and al!=null and dl!=null and al.text==expected_att and dl.text==expected_def and change!=null and change.disabled
    if not ok: return page_fail("SUPPORT_REPORT",{"report":r,"actual_att":al.text if al!=null else "MISSING","actual_def":dl.text if dl!=null else "MISSING","expected_att":expected_att,"expected_def":expected_def,"change_disabled":change.disabled if change!=null else false})
    if not tap(q,"idBtnMain"): return page_fail("MAIN_TAB",{"report":r})
    if not await close_queue(): return page_fail("QUEUE_CLOSE")
    var rmain: Dictionary=page().call("report")
    if rmain.get("display_ids",[]).size()!=6 or int(rmain["display_ids"][5])!=935 or int(rmain["generation"])!=int(pre["generation"]): return page_fail("MAIN_REPORT",{"report":rmain})
    if not tap(page().find_child("FormCell_1",true,false),"idSprite"): return page_fail("MAIN_CARD_SELECT",{"report":rmain})
    var lab: Label=page().find_child("idValueAtt",true,false) as Label
    if lab==null or lab.text!="攻击: "+str(int(proj["901"]["att"])): return page_fail("MAIN_ATTR_LABEL",{"actual":lab.text if lab!=null else "MISSING","expected":"攻击: "+str(int(proj["901"]["att"]))})
    await close_page()
    if not same(pre,head()): return page_fail("PAGE_NO_WRITE")
    print("93D6T3H_PAGE_OK "+JSON.stringify({"generation":pre["generation"],"att":expected_att,"def":expected_def,"write_scope":account.call("support93_ui_scope")}))
    return true
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6T3_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    if not check(store.call("support93_t3_scope") and account.call("support93_ui_read_scope") and not account.call("support93_ui_scope") and not head()["real_player_bound"] and int(head()["master_blocked"])==14,"PRIVATE_SCOPE"): return
    if not check(int(head()["generation"])==(205 if mode=="COMMIT" else 212),"HEAD"): return
    var start: Dictionary=attrs_all()
    emit_attrs("START",start)
    if not check(support_exact(start),"START_SUPPORT"): return
    if mode=="COMMIT":
        if not check(int(card()["m_card_id"])==158301102 and int(card()["m_level"])==25 and start["935"]["att"]==18500 and start["935"]["def"]==2275,"HISTORICAL_BASE"): return
        if not check(await verify_page(),"BASE_PAGE"): return
        var h: Dictionary=head()
        if not check(account.call("magic93_j_provision_test",205,str(h["token"])).get("published",false) and int(head()["generation"])==206 and no_extra(h,head()),"STOCK"): return
        if not check(same(start,attrs_all()),"STOCK_NO_ATTR_CHANGE"): return
        var feed: Dictionary={"m_card_inst_id":935,"mitem_id":7018}
        var old: Dictionary=start
        for lv in range(26,31):
            var pre: Dictionary=head()
            var q: Dictionary=quote(2004,feed)
            if not check(int(q.get("level",0))==lv and int(q.get("exp",-1))==0,"FEED_QUOTE_"+str(lv)): return
            var p: Dictionary=issue_growth(2004,feed)
            if not check(not p.is_empty() and issue_growth(2004,feed).is_empty(),"FEED_ISSUE_"+str(lv)): return
            var body: Dictionary={"m_new_level":lv,"m_new_exp":0}
            if lv==26:
                if not check(not account.call("magic93_j_accept","WRONG",2004,122,9009221,body).get("published",false) and same(pre,head()),"WRONG_TICKET"): return
                if not check(not accept_growth(p,2004,2,null).get("published",false) and not accept_growth(p,2004,9009221,body).get("published",false) and same(pre,head()),"NG_LATE"): return
                p=issue_growth(2004,feed)
            if not check(accept_growth(p,2004,9009221,body).get("published",false) and int(card()["m_level"])==lv and int(head()["generation"])==206+lv-25,"FEED_COMMIT_"+str(lv)): return
            var now: Dictionary=attrs_all()
            emit_attrs("LV"+str(lv),now)
            if not check(linked(old,now) and int(now["935"]["att"])>int(old["935"]["att"]) and int(now["935"]["def"])>int(old["935"]["def"]) and no_extra(pre,head()),"FEED_LINK_"+str(lv)): return
            var posted: Dictionary=head()
            if not check(not accept_growth(p,2004,9009221,body).get("published",false) and same(posted,head()),"FEED_DUP_"+str(lv)): return
            old=now
        if not check(quote(2004,feed).is_empty(),"MAX_FENCE"): return
        if not check(await verify_page(),"MAX_PAGE"): return
        var packet: Dictionary={"m_forms":[],"m_main_card_inst_id":935,"m_make_item":{"m_card_inst_id":[10002,935],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":12050}}
        var q2: Dictionary=quote(1164,packet)
        if not check(int(q2.get("target",0))==158301202 and int(q2.get("material_iid",0))==10002,"EVOLVE_QUOTE"): return
        var pre2: Dictionary=head()
        var p2: Dictionary=issue_growth(1164,packet)
        if not check(not p2.is_empty() and accept_growth(p2,1164,1,null).get("published",false) and int(head()["generation"])==212,"EVOLVE_COMMIT"): return
        var post2: Dictionary=head()
        if not check(not accept_growth(p2,1164,1,null).get("published",false) and same(post2,head()),"EVOLVE_DUP"): return
        var after: Dictionary=attrs_all()
        emit_attrs("EVOLVED",after)
        if not check(linked(old,after) and int(after["935"]["att"])>int(old["935"]["att"]) and int(after["935"]["def"])>int(old["935"]["def"]) and no_extra(pre2,head()),"EVOLVE_LINK"): return
    if not check(int(card()["m_card_id"])==158301202 and int(card()["m_level"])==30 and int(card()["m_exp"])==0 and int(head()["generation"])==212,"FINAL_CARD"): return
    if not check(await verify_page(),"FINAL_PAGE"): return
    var final_attrs: Dictionary=attrs_all()
    emit_attrs("FINAL",final_attrs)
    if not check(support_exact(final_attrs) and store.call("valid_state",head()["state"]) and main.get("_a5_ui_account")==account and not head()["real_player_bound"] and int(head()["master_blocked"])==14,"FINAL_FENCE"): return
    print("93D6T3_PASS mode="+mode+" checks="+str(count));finish(0)
