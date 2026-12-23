extends SceneTree
const A12AStore=preload("res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd")
class InputFence:
    extends Node
    const TEST_DEVICE: int=912010
    var seen: int=0
    var blocked: int=0
    var focus_out: int=0
    var focus_in: int=0
    func _input(event: InputEvent) -> void:
        if event.device==TEST_DEVICE and (event is InputEventMouseButton or event is InputEventMouseMotion):
            seen+=1
            return
        blocked+=1
        # Do not log physical keyboard contents. Limit desktop noise logs.
        if blocked<=12:
            var row: Dictionary={"count":blocked,"type":event.get_class(),"device":event.device}
            if event is InputEventMouse:
                row["position"]=[event.position.x,event.position.y]
                row["mask"]=int(event.button_mask)
            print("A14B1_BLOCKED "+JSON.stringify(row))
        get_viewport().set_input_as_handled()
    func _notification(what: int) -> void:
        if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
            focus_out+=1
            print("A14B1_FOCUS_OUT "+str(focus_out))
        elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
            focus_in+=1
            print("A14B1_FOCUS_IN "+str(focus_in))

var main: Node
var signals_seen: Array=[]
var shared_store: RefCounted
var checks: int=0
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A14B2A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A14B2A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return A12AStore.new().call("_same",a,b)
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func list_page() -> Control: return page()
func detail() -> Control: return list_page().get("_develop_detail") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func witness() -> void:
    var v: Dictionary=view();var attrs: Dictionary={};var gear_views: Dictionary={}
    for i in [901,902,903,904,905]: attrs[str(i)]=owner().call("attributes",i)
    for i in [701,702,703,704,705,706]: gear_views[str(i)]=owner().call("runtime_gear",i)
    print("A14B2A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear_views,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A14B2A_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func open_list() -> bool:
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if entry==null: entry=main.get("button_nodes").get("idZhuangBei") as BaseButton
    if entry==null or entry.disabled: return false
    entry.pressed.emit()
    return is_instance_valid(page())
func open_gear(iid: int) -> bool:
    return tap(page().find_child("FabaoInstance_"+str(iid),true,false),"idSprite") and is_instance_valid(detail())
func exact_quantity(value: Variant,expected: int) -> bool:
    return (typeof(value)==TYPE_INT or typeof(value)==TYPE_FLOAT) and float(value)==float(expected)
func projection_ok(lv: int,exp: int,cost: int) -> bool:
    var p: Dictionary=detail().get("projection")
    return p.get("ok",false) and int(p["preview"]["level"])==lv and int(p["preview"]["exp"])==exp and int(p["resource_cost"])==cost and detail().get("missing").is_empty()
func star_count(iid: int) -> int:
    var row: Node=page().find_child("FabaoInstance_"+str(iid),true,false)
    if row==null: return -1
    var n: int=0
    for i in range(1,7):
        if row.find_child("idKaiFaLevel"+str(i),true,false).visible: n+=1
    return n
func entry(id: String) -> bool:
    if is_instance_valid(page()): return false
    var btn: BaseButton=main.get("quick_buttons").get(id) as BaseButton
    if btn==null: btn=main.get("button_nodes").get(id) as BaseButton
    if btn==null or btn.disabled: return false
    btn.pressed.emit();return is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame;await process_frame
func text_visible(view: Control,ix: int,key: String,expected: String) -> bool:
    var fx: Array=view.get("_fx_nodes")
    if fx.size()!=2: return false
    var n: Node=fx[ix].call("_original_node",key)
    var l: Label=n.find_child("A7J_LuaBound_"+key,false,false) as Label if is_instance_valid(n) else null
    if not is_instance_valid(l) or not l.is_visible_in_tree() or l.text!=expected or not view.get("info_source_bindings").get(key,{}).get("bound",false): return false
    # Check the real canvas chain, not only the text-binding report. No production animation override.
    var current: Node=l
    while is_instance_valid(current):
        if current is CanvasItem:
            var canvas: CanvasItem=current as CanvasItem
            if canvas.modulate.a<=0.01 or (current==l and canvas.self_modulate.a<=0.01): return false
        if current==view: return true
        current=current.get_parent()
    return false
func detail_check(iid: int,slot: int,stem: String,props: Array) -> bool:
    if not entry("idJianJi"): return false
    var p: Control=page();var v: Dictionary=view();var d: Dictionary=p.call("detail_read",iid)
    if not d.get("render_ok",false) or d.get("token")!=v["token"] or int(d.get("generation",0))!=int(v["generation"]) or not same(d.get("attributes",{}),owner().call("attributes",iid)): return false
    if not tap(p.find_child("CardInstance_"+str(iid),true,false),"idSprite"): return false
    var view: Control=p.get("_owned_detail") as Control
    if not is_instance_valid(view): return false
    # A14A captured immediately after entry. Wait for native timeline and six-slot tween.
    await create_timer(3.8).timeout
    await process_frame
    var state: Dictionary=view.call("state_report")
    var attrs: Dictionary=d["attributes"]
    var ok: bool=state.get("ok",false) and state.get("token")==v["token"] and int(state.get("iid",0))==iid
    ok=ok and text_visible(view,0,"idTujian_zi_A_01",str(d["config"]["name"])) and text_visible(view,1,"idLV","Lv."+str(int(d["level"])))
    for i in range(3):
        var key: String=["hp","att","def"][i]
        var sid: String=["idTujian_zi_A_07","idTujian_zi_A_08","idTujian_zi_A_09"][i]
        var expected: String=str(view.call("_lang",10+i))+str(int(attrs[key]))
        ok=ok and text_visible(view,1,sid,expected)
    print("A14B2A_DETAIL "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"text_visible":ok,"state":state,"attrs":attrs}))
    if not ok: return false
    if not await capture(stem+"_Detail"): return false
    var tab: Button=view.get("native_nodes")["idPage2"].get_node("NativeButtonInput") as Button
    if not is_instance_valid(tab) or tab.disabled: return false
    tab.pressed.emit();await create_timer(2.0).timeout;await process_frame
    var gear: Dictionary=view.call("equipment_report");var slots: Array=gear.get("slots",[])
    if not gear.get("ok",false) or slots.size()!=6 or int(view.get("current_page"))!=3: return false
    var nodes: Array=view.get("_slot_nodes")
    if nodes.size()!=6: return false
    for i in range(6):
        var node: Control=nodes[i] as Control
        if not is_instance_valid(node) or not node.is_visible_in_tree() or not node.scale.is_equal_approx(Vector2.ONE): return false
        if bool(slots[i]["equipped"])!=(i==slot): return false
        if i==slot and (int(slots[i]["instance_id"])!=702 or slots[i]["level_text"]!="17" or int(slots[i]["enchant_level"])!=3 or not same(slots[i]["enchant_props"],props)): return false
    print("A14B2A_EQUIPMENT "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"report":gear}))
    if not await capture(stem+"_Equipment"): return false
    view.call("next_by_original_swipe",-1);await create_timer(3.8).timeout
    if int(view.get("current_page"))!=1 or not text_visible(view,0,"idTujian_zi_A_01",str(d["config"]["name"])) or not text_visible(view,1,"idLV","Lv."+str(int(d["level"]))): return false
    var close: Button=view.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
    if not is_instance_valid(close) or close.disabled: return false
    close.pressed.emit();await process_frame
    if p.get("_owned_detail")!=null or not p.get_node("UICardTabs").visible or not same(v,view()): return false
    await close_page()
    return not is_instance_valid(page())

func consumed(v: Dictionary) -> int:
    for a in v["state"]["packet_context"]["m_activity_set"]["m_activities"]:
        if int(a["m_activity_id"])==4: return int(str(a["m_activity_data"]).split(";")[0])
    return -1
func attrs() -> Dictionary:
    var out: Dictionary={}
    for iid in [901,902,903,904,905]: out[str(iid)]=owner().call("attributes",iid)
    return out
func props_visible(d: Control,ids: Array) -> bool:
    var fb: Dictionary=d.get("fb");var p: Dictionary=d.get("projection");var labels: Dictionary=d.get("_labels")
    if not p.get("ok",false) or not d.get("missing").is_empty() or p.get("props",[]).size()!=3: return false
    for i in range(3):
        var l: Label=labels.get("prop"+str(i)) as Label
        if int(fb.get("m_enchant_prop_id"+str(i+1),0))!=int(ids[i]) or not is_instance_valid(l) or not l.is_visible_in_tree() or l.text!=str(p["props"][i]["text"]) or l.text.is_empty(): return false
    return true
func wire(d: Control,iid: int,host: int,locks: Array,orange: bool,cost: int) -> bool:
    var t: Dictionary=d.call("pending_test")
    var p: Dictionary={"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":iid,"m_lock_prop_idx1":locks[0] if locks.size()>0 else -1,"m_lock_prop_idx2":-1}
    return t.get("kind")=="RESET" and same(t.get("packet"),p) and int(t.get("quoted_cost",0))==cost and t.get("orange_confirmed")==orange and t.get("token")==view()["token"] and int(t.get("generation",0))==int(view()["generation"]) and not signals_seen.is_empty() and same(signals_seen[-1],{"code":1451,"dest":122,"packet":p,"gameplay_authorized":false,"sent":false})
func ack(d: Control,t: Dictionary,ids: Array,cost: int,response: int=9003531) -> bool:
    var body: Dictionary={"m_prop_id1":ids[0],"m_prop_id2":ids[1],"m_prop_id3":ids[2],"m_cost":cost}
    return d.call("accept_test",t["ticket"],1451,122,response,body)
func gear_list_truth(iid: int,ids: Array) -> bool:
    var v: Dictionary=view()
    if int(page().get("_a12b_generation"))!=int(v["generation"]) or page().get("_a12b_token")!=v["token"]: return false
    for row in page().get("_all_rows"):
        if int(row["instance_id"])!=iid: continue
        var f: Dictionary=row["fabao"]
        return same([f["m_enchant_prop_id1"],f["m_enchant_prop_id2"],f["m_enchant_prop_id3"]],ids) and same(owner().call("runtime_gear",iid)["props"],ids)
    return false
func reset_cycle(iid: int,host: int,locks: Array,orange: bool,ids: Array,cost: int,gen: int) -> bool:
    var v: Dictionary=view();var old_attrs: Dictionary=attrs();var old_gear: Dictionary=owner().call("runtime_gear",iid);var tag: String=str(gen)
    if not check(open_gear(iid),"OPEN_"+tag): return false
    var d: Control=detail();signals_seen.clear();d.connect("o8c_request_intent",func(i: Dictionary):signals_seen.append(i.duplicate(true)))
    if not check(props_visible(d,old_gear["props"]),"PROPS_BEFORE_"+tag): return false
    for lock in locks:
        if not tap(d,"idLock"+str(int(lock)+1)): return false
    if not check(tap(d,"idReset"),"ADJUST_"+tag): return false
    if orange:
        var modal: Control=d.get("_reset_modal") as Control
        if not check(is_instance_valid(modal) and d.call("pending_test").is_empty() and signals_seen.is_empty() and same(v,view()),"ORANGE_MODAL"): return false
        if not check(await capture("V72_Orange_Confirm"),"ORANGE_CAPTURE"): return false
        if not check(tap(modal,"idCloseBtn") and d.call("pending_test").is_empty() and same(v,view()),"ORANGE_CANCEL"): return false
        if not check(tap(d,"idReset") and tap(d.get("_reset_modal") as Control,"idOk"),"ORANGE_ACCEPT"): return false
    if not check(wire(d,iid,host,locks,orange,cost) and signals_seen.size()==1 and same(v,view()),"WIRE_"+tag): return false
    var t: Dictionary=d.call("pending_test")
    if not check(tap(d,"idReset") and same(t,d.call("pending_test")) and signals_seen.size()==1 and not d.call("accept_test","wrong",1451,122,9003531,{}) and same(v,view()),"DUP_TICKET_"+tag): return false
    if not check(not d.call("accept_test",t["ticket"],1451,122,2,{}) and d.call("pending_test").is_empty() and same(v,view()),"NG_"+tag): return false
    if not tap(d,"idReset"): return false
    if orange and not tap(d.get("_reset_modal") as Control,"idOk"): return false
    var next: Dictionary=d.call("pending_test")
    if not check(wire(d,iid,host,locks,orange,cost) and next["ticket"]!=t["ticket"] and not ack(d,t,ids,cost) and same(v,view()),"RETRY_"+tag): return false
    if not check(not ack(d,next,[65535,ids[1],ids[2]],cost) and same(v,view()),"BAD_PROP_"+tag): return false
    if locks.size()>0:
        if not check(not ack(d,next,[ids[0],74,ids[2]],cost) and same(v,view()),"LOCK_FENCE"): return false
    if not check(not ack(d,next,ids,9999) and same(v,view()),"BALANCE_"+tag): return false
    var bad: Dictionary=next["packet"].duplicate(true);bad["m_card_inst_id"]=999
    var reply: Dictionary={"m_prop_id1":ids[0],"m_prop_id2":ids[1],"m_prop_id3":ids[2],"m_cost":cost}
    if not check(not owner().call("confirm_reset_ui",bad,reply,orange,cost,int(v["generation"]),v["token"]).get("ok",false) and not owner().call("confirm_reset_ui",next["packet"],reply,orange,cost,int(v["generation"]),"stale").get("ok",false) and same(v,view()),"OWNER_STALE_"+tag): return false
    if not check(ack(d,next,ids,cost),"ACK_"+tag): return false
    var after: Dictionary=view();var rt: Dictionary=owner().call("runtime_gear",iid);var expected: Dictionary=old_gear.duplicate(true);expected["props"]=ids
    if not check(int(after["generation"])==gen and same(rt,expected) and int(after["state"]["resources"]["m_gold"])==int(v["state"]["resources"]["m_gold"])-cost and consumed(after)==consumed(v)+cost and same(d.get("receipt")["event_intents"],["Event_FabaoList_Changed","Event_Gold_Changed","Event_ActiveList_Changed"]),"ATOMIC_"+tag): return false
    var a: Dictionary=attrs();var attr_ok: bool=same(a,old_attrs) if host==0 else not same(a["901"],old_attrs["901"])
    for k in ["902","903","904","905"]: attr_ok=attr_ok and same(a[k],old_attrs[k])
    if not check(attr_ok and a["901"].get("ok",false) and props_visible(d,ids) and same(d.get("locked"),locks) and int(d.get("gold"))==int(after["state"]["resources"]["m_gold"]),"REFRESH_"+tag): return false
    witness()
    if not check(not ack(d,next,ids,cost) and same(after,view()) and d.call("pending_test").is_empty(),"REPLAY_"+tag): return false
    if not check(await capture("V"+tag+"_Reset"),"CAPTURE_"+tag): return false
    if not check(tap(d,"idWinClose") and gear_list_truth(iid,ids) and same(after,view()),"LIST_REFRESH_"+tag): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A14B2A_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main);root.add_child(InputFence.new())
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN"],"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("reset_ui_enabled"),"BIND"): return
    shared_store=owner().get("_store") as RefCounted
    var v: Dictionary=view();var gen: int=70 if mode=="COMMIT" else 73
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    # Existing B1H covers the actual writer lock. Confirm the new explicit switch is needed.
    OS.unset_environment("JN_O11A14B2A_EXPLICIT_TEST")
    var blocked: bool=not owner().call("reset_ui_enabled")
    OS.set_environment("JN_O11A14B2A_EXPLICIT_TEST","1")
    if not check(blocked and owner().call("reset_ui_enabled") and same(v,view()),"SCOPE"): return
    witness()
    if not check(open_list() and tap(page(),"idPage3") and int(page().get("_research_page"))==3,"DEVELOP_TAB"): return
    if mode=="COMMIT":
        if not await reset_cycle(701,0,[],false,[153,201,53],5,71): return
        if not await reset_cycle(702,901,[1],false,[601,75,201],15,72): return
        if not await reset_cycle(702,901,[],true,[601,74,700],5,73): return
    else:
        if not check(open_gear(701) and props_visible(detail(),[153,201,53]) and tap(detail(),"idWinClose"),"REOPEN_BAG"): return
        if not check(open_gear(702) and props_visible(detail(),[601,74,700]) and tap(detail(),"idWinClose"),"REOPEN_WORN"): return
    if not check(int(view()["generation"])==73 and int(view()["state"]["resources"]["m_gold"])==6 and consumed(view())==125 and same(owner().call("runtime_gear",702)["props"],[601,74,700]),"FINAL_RESOURCES"): return
    if not check(tap(page(),"idClose"),"LIST_CLOSE"): return
    await process_frame
    if not check(await detail_check(901,0,"V73_Ninghai",[601,74,700]),"DETAIL_PARITY"): return
    if not check(entry("idZhenXing") and tap(page().find_child("FormCell_1",true,false),"idSprite"),"FORMATION_ENTRY"): return
    var a: Dictionary=owner().call("attributes",901);var ok: bool=page().call("report")["token"]==view()["token"]
    for i in range(3):
        var l: Label=page().find_child(["idValueHp","idValueAtt","idValueDef"][i],true,false) as Label
        ok=ok and is_instance_valid(l) and l.text==["血量: ","攻击: ","防御: "][i]+str(a[["hp","att","def"][i]])
    if not check(ok and owner().get("_store")==shared_store,"FORMATION_PARITY"): return
    await close_page()
    if not check(main.call("detach_a5_test_ui"),"RELEASE"): return
    print("A14B2A_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
