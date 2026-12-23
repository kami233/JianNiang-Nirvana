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
var input_fence: InputFence
var sent: int=0
var finished: bool=false
var _perf_last: int=Time.get_ticks_usec()
func perf(tag: String,started: int) -> void:
    print("A14B2BP_PHASE "+JSON.stringify({"tag":tag,"ms":float(Time.get_ticks_usec()-started)/1000.0}))
func wait_ready(test: Callable,limit: int,tag: String) -> bool:
    var started: int=Time.get_ticks_usec()
    while true:
        if test.call():
            perf(tag,started);return true
        if Time.get_ticks_usec()-started>=limit*1000:
            push_error("A14B2BP_WAIT_TIMEOUT "+tag);perf(tag,started);return false
        await process_frame
    return false
func timeline_done(panel: Control,slots: bool=false) -> bool:
    if not is_instance_valid(panel): return false
    var fx: Array=panel.get("_fx_nodes")
    if fx.size()!=2: return false
    for item in fx:
        if not is_instance_valid(item) or item.is_processing() or float(item.get("elapsed"))*float(item.get("fps"))<float(item.get("end_frame")): return false
    if slots:
        var nodes: Array=panel.get("_slot_nodes")
        if nodes.size()!=6: return false
        for node in nodes:
            if not is_instance_valid(node) or not node.is_visible_in_tree() or not node.scale.is_equal_approx(Vector2.ONE): return false
    return true
func effect_ready(d: Control) -> bool:
    if not is_instance_valid(d): return false
    var e: Dictionary=d.call("effect_report")
    return e.get("active",false) and e.get("visible",false) and float(e.get("word_scale",99.0))<=1.3
func result_ready(d: Control) -> bool:
    if not is_instance_valid(d): return false
    var modal: Control=d.get("_result_modal") as Control
    if not is_instance_valid(modal) or not modal.is_visible_in_tree() or not modal.call("report").get("started",false): return false
    var reveal: Tween=modal.get("reveal") as Tween
    if reveal!=null and reveal.is_running(): return false
    var rows: Array=modal.get("rows")
    if rows.size()!=3: return false
    for row in rows:
        if not is_instance_valid(row) or not is_equal_approx(row.modulate.a,1.0): return false
    return true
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
        push_error("A14B2B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A14B2B_CHECK_PASS "+tag);perf(tag,_perf_last);_perf_last=Time.get_ticks_usec();return true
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
    print("A14B2B_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear_views,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A14B2B_CAPTURE")
    if dest.is_empty(): return true
    var started: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
    perf("SHOT_"+stem,started)
    return ok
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
    if not await wait_ready(func(): return timeline_done(view),12000,"DETAIL_TIMELINE"): return false
    var state: Dictionary=view.call("state_report")
    var attrs: Dictionary=d["attributes"]
    var ok: bool=state.get("ok",false) and state.get("token")==v["token"] and int(state.get("iid",0))==iid
    ok=ok and text_visible(view,0,"idTujian_zi_A_01",str(d["config"]["name"])) and text_visible(view,1,"idLV","Lv."+str(int(d["level"])))
    for i in range(3):
        var key: String=["hp","att","def"][i]
        var sid: String=["idTujian_zi_A_07","idTujian_zi_A_08","idTujian_zi_A_09"][i]
        var expected: String=str(view.call("_lang",10+i))+str(int(attrs[key]))
        ok=ok and text_visible(view,1,sid,expected)
    print("A14B2B_DETAIL "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"text_visible":ok,"state":state,"attrs":attrs}))
    if not ok: return false
    if not await capture(stem+"_Detail"): return false
    var tab: Button=view.get("native_nodes")["idPage2"].get_node("NativeButtonInput") as Button
    if not is_instance_valid(tab) or tab.disabled: return false
    tab.pressed.emit()
    if not await wait_ready(func(): return timeline_done(view,true),12000,"EQUIPMENT_TIMELINE"): return false
    var gear: Dictionary=view.call("equipment_report");var slots: Array=gear.get("slots",[])
    if not gear.get("ok",false) or slots.size()!=6 or int(view.get("current_page"))!=3: return false
    var nodes: Array=view.get("_slot_nodes")
    if nodes.size()!=6: return false
    for i in range(6):
        var node: Control=nodes[i] as Control
        if not is_instance_valid(node) or not node.is_visible_in_tree() or not node.scale.is_equal_approx(Vector2.ONE): return false
        if bool(slots[i]["equipped"])!=(i==slot): return false
        if i==slot and (int(slots[i]["instance_id"])!=702 or slots[i]["level_text"]!=str(int(owner().call("runtime_gear",702)["level"])) or int(slots[i]["enchant_level"])!=int(owner().call("runtime_gear",702)["enchant_level"]) or not same(slots[i]["enchant_props"],props)): return false
    print("A14B2B_EQUIPMENT "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"report":gear}))
    if not await capture(stem+"_Equipment"): return false
    view.call("next_by_original_swipe",-1)
    if not await wait_ready(func(): return int(view.get("current_page"))==1 and text_visible(view,0,"idTujian_zi_A_01",str(d["config"]["name"])) and text_visible(view,1,"idLV","Lv."+str(int(d["level"]))),12000,"RETURN_DETAIL_VISIBLE"): return false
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
func center(p: Control,slot: int) -> Vector2:
    var c: Control=p.call("_gesture_cell",slot) as Control
    return c.get_global_transform_with_canvas()*(c.size*0.5)
func push_test_mouse(e: InputEvent) -> void:
    e.device=InputFence.TEST_DEVICE
    sent+=1
    if root.get_child(root.get_child_count()-1)!=input_fence:
        push_error("A14B1_FENCE_NOT_LAST")
    root.push_input(e,true)
    if input_fence.seen!=sent:
        push_error("A14B1_INJECTED_ROUTE_MISMATCH sent="+str(sent)+" seen="+str(input_fence.seen))
func mouse_button(pos: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=pos;e.global_position=pos;e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    push_test_mouse(e)
func mouse_move(pos: Vector2,previous: Vector2) -> void:
    var e:=InputEventMouseMotion.new();e.position=pos;e.global_position=pos;e.relative=pos-previous;e.button_mask=MOUSE_BUTTON_MASK_LEFT
    push_test_mouse(e)
func move_drag(p: Control,src: int,dst: int) -> void:
    var a: Vector2=center(p,src);var b: Vector2=center(p,dst)
    mouse_button(a,true);mouse_move(b,a);mouse_button(b,false)
func clean(p: Control) -> bool:
    return int(p.get("_drag_source"))==-1 and not is_instance_valid(p.get("_drag_ghost")) and p.get("_drag_hidden").is_empty() and p.get("_drag_binding").is_empty()

func select_ninghai() -> bool:
    if not entry("idZhenXing"): return false
    return tap(page().find_child("FormCell_1",true,false),"idSprite") and int(page().call("report")["selected"])==901 and page().call("report")["token"]==view()["token"]
func list_truth(iid: int) -> bool:
    if int(page().get("_a12b_generation"))!=int(view()["generation"]) or page().get("_a12b_token")!=view()["token"]: return false
    var rt: Dictionary=owner().call("runtime_gear",iid)
    var count: int=0
    for row in page().get("_all_rows"):
        if int(row["instance_id"])!=iid: continue
        count+=1
        var fb: Dictionary=row["fabao"]
        var loc: Dictionary=row["location"]
        if int(fb["m_level"])!=int(rt["level"]) or int(fb["m_enchant_level"])!=int(rt["enchant_level"]) or int(fb["m_enchant_exp"])!=int(rt["enchant_exp"]) or not same([fb["m_enchant_prop_id1"],fb["m_enchant_prop_id2"],fb["m_enchant_prop_id3"]],rt["props"]): return false
        if loc["where"]!=rt["location"]["where"] or int(loc["card"])!=int(rt["location"].get("card",0)) or int(loc["slot"])!=int(rt["location"].get("slot",-1)): return false
    return count==1 and page().get("_all_rows").size()==6
func enhance_cycle(iid: int,host: int,auto: bool,deltas: Array,cost: int,gen: int) -> bool:
    var v: Dictionary=view();var tag: String=str(gen);var rt: Dictionary=owner().call("runtime_gear",iid)
    var old_attrs: Dictionary=attrs()
    var row: Node=page().find_child("FabaoInstance_"+str(iid),true,false)
    if not check(tap(row,"idLianGong"),"ENHANCE_OPEN_"+tag): return false
    var d: Control=page().get("_enhance_detail") as Control
    if not check(is_instance_valid(d) and int(d.get("projection")["level"])==int(rt["level"]),"ENHANCE_LABEL_"+tag): return false
    var button: String="idAutoEnhance" if auto else "idEnhance"
    if not check(tap(d,button),"ENHANCE_TAP_"+tag): return false
    var t: Dictionary=d.call("pending_test");var packet: Dictionary={"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":iid,"m_IsAuto":auto}
    if not check(same(t.get("packet"),packet) and t["token"]==v["token"] and same(v,view()),"ENHANCE_WIRE_"+tag): return false
    var reply: Dictionary={"m_cost_money":cost,"m_level_add":deltas}
    if not check(not d.call("accept_test","bad",1058,122,9002005,reply) and not d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":cost,"m_level_add":[0]}) and same(v,view()),"ENHANCE_BAD_"+tag): return false
    OS.unset_environment("JN_O11A14B2B_EXPLICIT_TEST")
    var denied: bool=not d.call("accept_test",t["ticket"],1058,122,9002005,reply) and same(v,view())
    OS.set_environment("JN_O11A14B2B_EXPLICIT_TEST","1")
    if not check(denied,"ENHANCE_SCOPE_"+tag): return false
    if not check(d.call("accept_test",t["ticket"],1058,122,9002005,reply),"ENHANCE_ACK_"+tag): return false
    var after: Dictionary=view();var final_level: int=int(rt["level"]);var steps: Array=[]
    for delta in deltas: final_level+=int(delta);steps.append(final_level)
    var now: Dictionary=owner().call("runtime_gear",iid)
    if not check(int(after["generation"])==gen and int(now["level"])==final_level and same(now["location"],rt["location"]) and same(now["props"],rt["props"]) and int(now["enchant_level"])==int(rt["enchant_level"]) and int(after["state"]["resources"]["m_money"])==int(v["state"]["resources"]["m_money"])-cost,"ENHANCE_ATOMIC_"+tag): return false
    witness()
    if not check(not d.call("accept_test",t["ticket"],1058,122,9002005,reply) and same(after,view()),"ENHANCE_REPLAY_"+tag): return false
    if not await wait_ready(func(): return effect_ready(d),10000,"ENHANCE_EFFECT_READY_"+tag): return false
    var effect: Dictionary=d.call("effect_report")
    if not check(effect.get("active",false) and effect.get("visible",false) and same(after,view()),"ENHANCE_EFFECT_"+tag): return false
    if not check(await capture("V"+tag+"_Enhance_Effect"),"ENHANCE_CAPTURE_"+tag): return false
    if not await wait_ready(func(): return is_instance_valid(d) and not d.get("playing"),12000,"ENHANCE_END_READY_"+tag): return false
    if not check(not d.get("playing") and same(d.get("displayed_steps"),steps) and int(d.get("projection")["level"])==final_level and same(after,view()),"ENHANCE_END_"+tag): return false
    if not check(tap(d,"idWinClose") and list_truth(iid),"ENHANCE_REFRESH_"+tag): return false
    if not check(same(attrs(),old_attrs),"ENHANCE_ATTR_"+tag): return false
    return true
func develop_cycle(iid: int,host: int,qty: int,final_level: int,final_exp: int,gen: int) -> bool:
    var v: Dictionary=view();var tag: String=str(gen);var rt: Dictionary=owner().call("runtime_gear",iid);var old_attrs: Dictionary=attrs()
    if not check(open_gear(iid),"DEVELOP_OPEN_"+tag): return false
    var d: Control=detail()
    if not check(tap(d,"idEnchant") and d.call("pending_test").is_empty() and same(v,view()),"DEVELOP_EMPTY_"+tag): return false
    var selected_ok: bool=tap(d.find_child("idItem1",true,false),"idMaterialTap") if qty==1 else tap(d,"idEnchantAuto")
    if not check(selected_ok and projection_ok(final_level,final_exp,qty*10) and int(d.get("selected").get("7011",0))==qty,"DEVELOP_SELECT_"+tag): return false
    if not check(tap(d,"idEnchant"),"DEVELOP_TAP_"+tag): return false
    var t: Dictionary=d.call("pending_test");var mats: Array=[]
    for i in range(7011,7015): mats.append({"m_item_id":i,"m_quantity":qty if i==7011 else 0})
    var packet: Dictionary={"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":iid,"m_materials":mats}
    if not check(same(t.get("packet"),packet) and t["token"]==v["token"] and same(v,view()),"DEVELOP_WIRE_"+tag): return false
    var reply: Dictionary={"m_final_level":final_level,"m_final_exp":final_exp}
    if not check(not d.call("accept_test","bad",1450,122,9003530,reply) and not d.call("accept_test",t["ticket"],1450,122,9003530,{"m_final_level":final_level,"m_final_exp":final_exp+1}) and same(v,view()),"DEVELOP_BAD_"+tag): return false
    OS.unset_environment("JN_O11A14B2B_EXPLICIT_TEST")
    var denied: bool=not d.call("accept_test",t["ticket"],1450,122,9003530,reply) and same(v,view())
    OS.set_environment("JN_O11A14B2B_EXPLICIT_TEST","1")
    if not check(denied,"DEVELOP_SCOPE_"+tag): return false
    if not check(d.call("accept_test",t["ticket"],1450,122,9003530,reply),"DEVELOP_ACK_"+tag): return false
    var after: Dictionary=view();var now: Dictionary=owner().call("runtime_gear",iid)
    if not check(int(after["generation"])==gen and int(now["enchant_level"])==final_level and int(now["enchant_exp"])==final_exp and int(now["level"])==int(rt["level"]) and same(now["props"],rt["props"]) and same(now["location"],rt["location"]) and int(after["state"]["resources"]["m_money"])==int(v["state"]["resources"]["m_money"])-qty*10 and int(after["state"]["resources"]["items"].get("7011",0))==int(v["state"]["resources"]["items"]["7011"])-qty,"DEVELOP_ATOMIC_"+tag): return false
    witness()
    if not check(not d.call("accept_test",t["ticket"],1450,122,9003530,reply) and same(after,view()),"DEVELOP_REPLAY_"+tag): return false
    if not await wait_ready(func(): return result_ready(d),12000,"DEVELOP_REVEAL_READY_"+tag): return false
    var modal: Control=d.get("_result_modal") as Control
    if not check(is_instance_valid(modal) and modal.is_visible_in_tree() and int(modal.call("report").get("old",-1))==int(rt["enchant_level"]) and int(modal.call("report").get("new",-1))==final_level and same(after,view()),"DEVELOP_RESULT_"+tag): return false
    if not check(await capture("V"+tag+"_Develop_Result"),"DEVELOP_CAPTURE_"+tag): return false
    if not check(tap(modal,"idGetPrize") and tap(d,"idWinClose") and list_truth(iid) and star_count(iid)==final_level,"DEVELOP_REFRESH_"+tag): return false
    if not check(same(attrs(),old_attrs) if host==0 else not same(attrs()["901"],old_attrs["901"]),"DEVELOP_ATTR_"+tag): return false
    return true
func formation_truth(slot: int) -> bool:
    var v: Dictionary=view();var r: Dictionary=page().call("report");var a: Dictionary=owner().call("attributes",901)
    var rt: Dictionary=owner().call("runtime_gear",702)
    if r.get("token")!=v["token"] or int(r.get("selected",0))!=901 or r.get("slots",[]).size()!=6 or int(rt["location"].get("slot",-1))!=slot: return false
    for i in range(6):
        if bool(r["slots"][i].get("equipped",false))!=(i==slot): return false
    for i in range(3):
        var l: Label=page().find_child(["idValueHp","idValueAtt","idValueDef"][i],true,false) as Label
        if l==null or l.text!=["血量: ","攻击: ","防御: "][i]+str(a[["hp","att","def"][i]]): return false
    return true
func _probe_file(path: String,raw: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw);f.flush();var err: int=f.get_error();f.close()
    return err==OK and FileAccess.get_file_as_string(path)==raw
func probe_check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A14B2BP_PROBE_FAIL "+tag);finish(2);return false
    print("A14B2BP_PROBE_PASS "+tag);return true
func perf_probe() -> void:
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    var store: RefCounted=load("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd").new()
    if not probe_check(store.call("attach",path) and store.call("acquire"),"LEASE"): return
    var cold: Dictionary=store.call("load_latest")
    if not probe_check(cold.get("ok",false) and int(cold.get("generation",0))==80,"COLD_80"): return
    var warm: Dictionary=store.call("load_latest")
    if not probe_check(same(cold,warm),"WARM_EXACT"): return
    warm["state"]["resources"]["m_money"]=999999
    if not probe_check(same(store.call("load_latest"),cold),"DETACHED_RESULT"): return
    var first: String=path.path_join("commit_000001.json")
    var raw: String=FileAccess.get_file_as_string(first)
    var first_envelope: Dictionary=JSON.parse_string(raw)
    first_envelope["sha256"]="0".repeat(64)
    if not _probe_file(first,JSON.stringify(first_envelope)):
        push_error("A14B2BP_PROBE_FAIL WRITE_COPY");finish(2);return
    var bad: Dictionary=store.call("load_latest")
    var restored: bool=_probe_file(first,raw)
    if not probe_check(not bad.get("ok",true) and bad.get("reason")=="DIGEST_MISMATCH" and restored and same(store.call("load_latest"),cold),"TAMPER_FIRST"): return
    var last: String=path.path_join("commit_000080.json")
    raw=FileAccess.get_file_as_string(last)
    var envelope: Dictionary=JSON.parse_string(raw)
    var body: Dictionary=JSON.parse_string(envelope["payload"])
    body["state"]["resources"]["m_money"]=7608
    var altered: String=JSON.stringify(body,"",true,true)
    if not _probe_file(last,JSON.stringify({"payload":altered,"sha256":altered.sha256_text()})):
        push_error("A14B2BP_PROBE_FAIL WRITE_COPY_TAIL");finish(2);return
    bad=store.call("load_latest");restored=_probe_file(last,raw)
    if not probe_check(not bad.get("ok",true) and bad.get("reason")=="SEMANTIC_REPLAY_MISMATCH" and restored and same(store.call("load_latest"),cold),"TAMPER_REHASHED_TAIL"): return
    var extra: String=path.path_join("unexpected.txt")
    if not _probe_file(extra,"x"):
        push_error("A14B2BP_PROBE_FAIL EXTRA_COPY");finish(2);return
    bad=store.call("load_latest");var removed: bool=DirAccess.remove_absolute(extra)==OK
    if not probe_check(not bad.get("ok",true) and bad.get("reason")=="UNEXPECTED_FILE" and removed and same(store.call("load_latest"),cold),"UNEXPECTED_FILE"): return
    # A warm cached V80 must still fail when a real historical derive gate is removed.
    # V50 is the first A12 enhancement; V80 contains ten A12 receipts.
    var enhance_gate: String=OS.get_environment("JN_O11A12_EXPLICIT_TEST")
    OS.unset_environment("JN_O11A12_EXPLICIT_TEST")
    var denied_env: Dictionary=store.call("load_latest")
    OS.set_environment("JN_O11A12_EXPLICIT_TEST",enhance_gate)
    if not probe_check(enhance_gate=="1" and not denied_env.get("ok",true) and denied_env.get("reason")=="SEMANTIC_REPLAY_MISMATCH" and same(store.call("load_latest"),cold),"ENV_GATE_REVOKED"): return
    OS.unset_environment("JN_O11A14B2BP_FAST_TEST")
    var uncached: Dictionary=store.call("load_latest")
    OS.set_environment("JN_O11A14B2BP_FAST_TEST","1")
    if not probe_check(same(uncached,cold) and same(store.call("load_latest"),cold),"OPT_OUT_COLD"): return
    if not probe_check(store.call("release") and same(store.call("load_latest"),cold),"RELEASE_COLD"): return
    print("A14B2BP_PROBE_DONE checks=10 master_blocked=14");finish(0)
func _run() -> void:
    if OS.get_environment("JN_O11A14B2B_MODE")=="PERF_PROBE":
        perf_probe();return
    var mode: String=OS.get_environment("JN_O11A14B2B_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main);input_fence=InputFence.new();root.add_child(input_fence)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN"],"DEFAULT_UNBOUND"): return
    if not OS.get_environment("JN_O11A14B2B_CAPTURE").is_empty():
        root.grab_focus();await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2b_enabled") and owner().call("reset_ui_enabled"),"BIND"): return
    shared_store=owner().get("_store") as RefCounted
    var v: Dictionary=view();var gen: int=73 if mode=="COMMIT" else 80
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    var rival: RefCounted=shared_store.get_script().new()
    if not check(rival.call("attach",path) and not rival.call("acquire"),"SINGLE_WRITER"): return
    var member_ops: Array=owner().call("member_ops",[901],gen,v["token"])
    if not check(not member_ops.is_empty() and not shared_store.call("commit",member_ops[0]["wire"]["tx_id"],member_ops,gen,v["token"]).get("ok",false) and same(v,view()),"OTHER_WRITE_FENCE"): return
    witness()
    if mode=="COMMIT":
        OS.unset_environment("JN_O11A14B2B_EXPLICIT_TEST")
        var denied: bool=not owner().call("provision_a14b2b_test",73,v["token"]).get("ok",false) and same(v,view())
        OS.set_environment("JN_O11A14B2B_EXPLICIT_TEST","1")
        if not check(denied and not owner().call("provision_a14b2b_test",73,"wrong").get("ok",false),"STOCK_FENCE"): return
        if not check(owner().call("provision_a14b2b_test",73,v["token"]).get("ok",false),"STOCK_COMMIT"): return
        if not check(int(view()["generation"])==74 and int(view()["state"]["resources"]["items"].get("7011",0))==24 and not owner().call("provision_a14b2b_test",74,view()["token"]).get("ok",false),"STOCK_ONCE"): return
        witness()
        if not check(open_list(),"ENHANCE_LIST"): return
        if not await enhance_cycle(701,0,false,[1],102,75): return
        if not await enhance_cycle(702,901,true,[1,2],2055,76): return
        if not check(tap(page(),"idPage3") and int(page().get("_research_page"))==3,"DEVELOP_TAB"): return
        if not await develop_cycle(705,0,1,1,0,77): return
        if not await develop_cycle(702,901,23,4,0,78): return
        if not await reset_cycle(702,901,[],false,[601,75,700],5,79): return
        await close_page()
        if not check(select_ninghai() and formation_truth(0),"FORMATION_BEFORE"): return
        move_drag(page(),0,2);await process_frame
        if not check(clean(page()) and int(view()["generation"])==80 and formation_truth(2),"DRAG_COMMIT"): return
        witness()
        if not check(await capture("V80_Formation"),"FORMATION_CAPTURE"): return
        await close_page()
    else:
        if not check(select_ninghai() and formation_truth(2),"REOPEN_FORMATION"): return
        await close_page()
    if not check(int(view()["generation"])==80 and int(view()["state"]["resources"]["m_money"])==7607 and int(view()["state"]["resources"]["m_gold"])==1 and consumed(view())==130 and same(view()["state"]["resources"]["items"],{"8001":14}),"FINAL_RESOURCES"): return
    if not check(await detail_check(901,2,"V80_Ninghai",[601,75,700]),"DETAIL_PARITY"): return
    if not check(open_list() and list_truth(701) and list_truth(702) and list_truth(705),"FINAL_LIST"): return
    if not check(tap(page(),"idPage3") and open_gear(702) and props_visible(detail(),[601,75,700]) and projection_ok(4,0,0),"FINAL_DEVELOP_RESET"): return
    if not check(tap(detail(),"idWinClose") and tap(page(),"idPage1") and tap(page().find_child("FabaoInstance_702",true,false),"idLianGong"),"FINAL_ENHANCE"): return
    var ed: Control=page().get("_enhance_detail") as Control
    if not check(is_instance_valid(ed) and int(ed.get("projection")["level"])==20 and tap(ed,"idWinClose"),"FINAL_ENHANCE_LABEL"): return
    await close_page()
    if not check(owner().get("_store")==shared_store and owner().call("a14b2b_enabled") and owner().call("reset_ui_enabled"),"SAME_OWNER"): return
    if not check(main.call("detach_a5_test_ui"),"RELEASE"): return
    print("A14B2B_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
