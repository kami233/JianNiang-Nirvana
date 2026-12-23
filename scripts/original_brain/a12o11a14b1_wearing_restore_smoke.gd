extends SceneTree
# Same formal page routes and inherited viewport adapter; private ledger only.
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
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
var input_fence: InputFence
var sent: int=0
var checks: int=0
var finished: bool=false
var account: RefCounted
var store: RefCounted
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
        push_error("A14B1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A14B1_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(200.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A14B1_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func head() -> Dictionary: return owner().call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var btn: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(btn) or btn.disabled or not btn.is_visible_in_tree(): return false
    btn.pressed.emit();return true
func entry(id: String) -> bool:
    if is_instance_valid(page()): return false
    var btn: BaseButton=main.get("quick_buttons").get(id) as BaseButton
    if btn==null: btn=main.get("button_nodes").get(id) as BaseButton
    if btn==null or btn.disabled: return false
    btn.pressed.emit();return is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame;await process_frame
func shot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A14B_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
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
func detail_check(iid: int,slot: int,stem: String) -> bool:
    if not entry("idJianJi"): return false
    var p: Control=page();var v: Dictionary=head();var d: Dictionary=p.call("detail_read",iid)
    if not d.get("render_ok",false) or d.get("token")!=v["token"] or int(d.get("generation",0))!=int(v["generation"]) or not same(d.get("attributes",{}),account.call("attributes",iid)): return false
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
    print("A14B1_DETAIL "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"text_visible":ok,"state":state,"attrs":attrs}))
    if not ok: return false
    if not await shot(stem+"_Detail"): return false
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
        if i==slot and (int(slots[i]["instance_id"])!=702 or slots[i]["level_text"]!="17" or int(slots[i]["enchant_level"])!=3 or not same(slots[i]["enchant_props"],[601,75,700])): return false
    print("A14B1_EQUIPMENT "+JSON.stringify({"iid":iid,"generation":v["generation"],"slot":slot,"report":gear}))
    if not await shot(stem+"_Equipment"): return false
    view.call("next_by_original_swipe",-1);await create_timer(3.8).timeout
    if int(view.get("current_page"))!=1 or not text_visible(view,0,"idTujian_zi_A_01",str(d["config"]["name"])) or not text_visible(view,1,"idLV","Lv."+str(int(d["level"]))): return false
    var close: Button=view.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
    if not is_instance_valid(close) or close.disabled: return false
    close.pressed.emit();await process_frame
    if p.get("_owned_detail")!=null or not p.get_node("UICardTabs").visible or not same(v,head()): return false
    await close_page()
    return not is_instance_valid(page())
func select_ninghai() -> bool:
    if not entry("idZhenXing"): return false
    var p: Control=page()
    return tap(p.find_child("FormCell_1",true,false),"idSprite") and int(p.call("report")["selected"])==901 and p.call("report")["token"]==head()["token"]
func proof(gen: int,slot: int) -> bool:
    var v: Dictionary=head();var p: Control=page();var rt: Dictionary=account.call("runtime_gear",702)
    if int(v["generation"])!=gen or owner()!=account or account.get("_store")!=store or v["real_player_bound"] or int(v["master_blocked"])!=14: return false
    var loc: Dictionary=rt.get("location",{})
    if slot<0:
        if loc.get("where")!="BAG": return false
    elif loc.get("where")!="EQUIPPED" or int(loc.get("card",0))!=901 or int(loc.get("slot",-1))!=slot: return false
    if int(rt.get("level",0))!=17 or int(rt.get("enchant_level",0))!=3 or not same(rt.get("props",[]),[601,75,700]): return false
    var a: Dictionary=account.call("attributes",901)
    var r: Dictionary=p.call("report")
    if not a.get("ok",false) or r.get("token")!=v["token"] or int(r.get("selected",0))!=901: return false
    for i in range(3):
        var label: Label=p.find_child(["idValueHp","idValueAtt","idValueDef"][i],true,false) as Label
        if not is_instance_valid(label) or label.text!=["血量: ","攻击: ","防御: "][i]+str(a[["hp","att","def"][i]]): return false
    var rows: Array=r.get("slots",[])
    if rows.size()!=6: return false
    for i in range(6):
        if bool(rows[i].get("equipped",false))!=(i==slot): return false
    print("A14B1_WITNESS "+JSON.stringify({"generation":gen,"token":v["token"],"state":v["state"],"location":loc,"attrs":a,"gear":rt,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
    return true
func gear_list_check(slot: int) -> bool:
    if not entry("idZhuangBei"): return false
    var p: Control=page();var v: Dictionary=head();var found: int=0
    for row in p.get("_all_rows"):
        if int(row["instance_id"])!=702: continue
        found+=1
        var l: Dictionary=row["location"]
        if l.get("where")!=("BAG" if slot<0 else "EQUIPPED") or int(l.get("card",0))!=(0 if slot<0 else 901) or int(l.get("slot",-1))!=slot or int(row["fabao"]["m_level"])!=17: return false
    var ok: bool=found==1 and p.get("_all_rows").size()==6 and p.get("_a12b_token")==v["token"] and int(p.get("_a12b_generation"))==int(v["generation"]) and same(v,head())
    await close_page()
    return ok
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
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A14B_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    input_fence=InputFence.new();root.add_child(input_fence)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN"],"DEFAULT_UNBOUND"): return
    if not OS.get_environment("JN_O11A14B_CAPTURE").is_empty():
        root.grab_focus();await create_timer(0.35).timeout;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    var scope_probe: RefCounted=Store.new()
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var scope_ok: bool=scope_probe.call("a14b_scope_path",path)
    var wrong_path: String=base.path_join("JN_A11O9D_o9e_cb_other_account")
    var wrong_denied: bool=not scope_probe.call("a14b_scope_path",wrong_path)
    print("A14B1H_BIND_CONTEXT "+JSON.stringify({"root":base,"path":path,"scope_ok":scope_ok,"wrong_account_denied":wrong_denied,"directory_present":DirAccess.dir_exists_absolute(path),"marker_present":FileAccess.file_exists(path.path_join("ISOLATED_ONLY.txt"))}))
    # A negative check on the scope predicate must not create a writer lease.
    if not scope_ok or not wrong_denied:
        push_error("A14B1_CHECK_FAIL BIND_SCOPE_CONTEXT");finish(2);return
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=owner();store=account.get("_store") as RefCounted
    var start: Dictionary=head();var gen: int=67 if mode=="COMMIT" else 70
    if not check(store.get_script()==Store and int(start["generation"])==gen and start["master_blocked"]==14 and not start["real_player_bound"],"HEAD"): return
    var rival: RefCounted=Store.new()
    if not check(rival.call("attach",path) and not rival.call("acquire"),"SINGLE_WRITER"): return
    var member_ops: Array=account.call("member_ops",[901],gen,start["token"])
    if not check(not member_ops.is_empty() and not store.call("commit",member_ops[0]["wire"]["tx_id"],member_ops,gen,start["token"]).get("ok",false) and same(start,head()),"OTHER_WRITE_FENCE"): return
    if not check(await detail_check(901,0,"V"+str(gen)+"_Ninghai"),"DETAIL_START"): return
    if not check(await detail_check(902,-1,"V"+str(gen)+"_Dingyuan"),"DINGYUAN_START"): return
    if not check(select_ninghai(),"FORMATION_ENTRY"): return
    if not check(proof(gen,0),"FORMATION_HEAD"): return
    if mode=="COMMIT":
        var p: Control=page();var point: Vector2=center(p,0)
        mouse_button(point,true);mouse_button(point,false);await process_frame
        var cand: Control=p.get("_wearing_page") as Control
        if not check(is_instance_valid(cand) and clean(p) and same(start,head()),"CANDIDATE_OPEN"): return
        if not check(await shot("V67_Candidates"),"CANDIDATE_CAPTURE"): return
        cand.call("close_page");await process_frame
        if not check(not is_instance_valid(p.get("_wearing_page")) and same(start,head()),"CANDIDATE_CANCEL"): return
        move_drag(p,0,2);await process_frame
        if not check(clean(p) and proof(68,2),"DRAG_COMMIT"): return
        await close_page()
        if not check(await detail_check(901,2,"V68_Ninghai"),"DETAIL_MOVED"): return
        if not check(await gear_list_check(2),"LIST_MOVED"): return
        if not check(select_ninghai(),"FORMATION_REENTRY"): return
        p=page();var stable: Dictionary=head()
        if not check(tap(p,"idFabaoEquip"),"UNLOAD_ENTRY"): return
        var modal: Control=p.get("_unload_modal") as Control
        if not check(tap(modal,"idCloseBtn") and same(stable,head()),"UNLOAD_CANCEL"): return
        await process_frame
        if not check(tap(p,"idFabaoEquip") and tap(p.get("_unload_modal") as Control,"idOk"),"UNLOAD_CONFIRM"): return
        await process_frame
        if not check(proof(69,-1),"UNLOAD_COMMIT"): return
        await close_page()
        if not check(await detail_check(901,-1,"V69_Ninghai"),"DETAIL_EMPTY"): return
        if not check(await gear_list_check(-1),"LIST_BAG"): return
        if not check(select_ninghai(),"FORMATION_REEQUIP_ENTRY"): return
        p=page();point=center(p,0)
        mouse_button(point,true);mouse_button(point,false);await process_frame
        cand=p.get("_wearing_page") as Control
        if not check(is_instance_valid(cand) and cand.get("cells").has(702) and tap(cand.get("cells")[702],"idItemPutUpBtn"),"WEAR_CONFIRM"): return
        await process_frame
        if not check(proof(70,0),"WEAR_COMMIT"): return
        if not check(same(start["state"],head()["state"]),"RESTORED_STATE"): return
        var stale: Dictionary={"m_card_inst_id":901,"m_fabao_inst_id":702,"m_from_card_inst_id":901,"m_from_card":true,"m_slot_idx":2}
        var last: Dictionary=head()
        if not check(not account.call("confirm_drag",stale,67,start["token"]).get("ok",false) and same(last,head()),"STALE_DENIED"): return
    await close_page()
    if not check(await detail_check(901,0,"V70_Final_Ninghai"),"DETAIL_FINAL"): return
    if not check(await gear_list_check(0),"LIST_FINAL"): return
    if not check(int(head()["generation"])==70 and owner()==account and account.get("_store")==store,"SAME_OWNER"): return
    if not check(main.call("detach_a5_test_ui") and owner()==null,"RELEASE"): return
    print("A14B1_PASS mode="+mode+" checks="+str(checks));finish(0)
