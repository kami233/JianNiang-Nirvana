extends SceneTree
const A14Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var main: Node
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
        push_error("A14A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A14A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(240.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return A14Store.new().call("_same",a,b)
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func entry(id: String) -> bool:
    var b: BaseButton=main.get("quick_buttons").get(id) as BaseButton
    if b==null: b=main.get("button_nodes").get(id) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func text_at(n: Node,path: String) -> String:
    var l: Label
    if path.contains("/"): l=n.get_node_or_null("UIFabaoEnhanceBody/idContent/"+path) as Label
    else: l=n.find_child(path,true,false) as Label
    return l.text if l!=null else ""
func witness() -> void:
    var v: Dictionary=view();var attrs: Dictionary={};var gear: Dictionary={}
    for i in [901,902,903,904,905]: attrs[str(i)]=owner().call("attributes",i)
    for i in [701,702,703,704,705,706]: gear[str(i)]=owner().call("runtime_gear",i)
    print("A14A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func shot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A14A_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func _run() -> void:
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    OS.unset_environment("JN_O11A13B_EXPLICIT_TEST")
    if not check(not main.call("bind_a5_test_ui",path,{}) and owner()==null,"LATEST_SCOPE_FENCE"): return
    OS.set_environment("JN_O11A13B_EXPLICIT_TEST","1")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    var account: RefCounted=owner();var store: RefCounted=account.get("_store");var master: RefCounted=account.get("_master")
    var v: Dictionary=view();var gen: int=int(v["generation"]);var token: String=str(v["token"])
    if not check(gen==67 and v["master_blocked"]==14 and not v["real_player_bound"] and store.get_script()==A14Store and store.call("_journal_limit")==256,"LATEST_HEAD"): return
    witness()
    var rival: RefCounted=A14Store.new()
    if not check(rival.call("attach",path) and not rival.call("acquire"),"SINGLE_WRITER"): return
    var ops: Array=account.call("member_ops",[901],gen,token)
    if not check(not ops.is_empty() and account.call("preview_member",[901],gen,token).get("ok",false),"RETAINED_PREVIEW"): return
    var denied: Dictionary=store.call("commit",ops[0]["wire"]["tx_id"],ops,gen,token)
    if not check(not denied.get("ok",false) and denied.get("reason")=="A14A_READ_ONLY" and same(v,view()),"WRITE_FENCE"): return
    var q: Dictionary=account.call("reset_offer",702,[0,1],false,gen,token)
    if not check(q.get("quote",0)==30 and same(q.get("props",[]),[601,75,700]) and account.call("reset_offer",702,[],false,gen,token).is_empty(),"RESET_READ_PORT"): return
    if not check(entry("idZhenXing"),"FORMATION_ENTRY"): return
    var p: Control=page();var f: Dictionary=p.call("report")
    if not check(f.get("display_ids")==[902,901,0,0,0,904] and f.get("token")==token,"FORMATION_ROWS"): return
    if not check(tap(p.find_child("FormCell_1",true,false),"idSprite") and int(p.call("report")["selected"])==901,"FORMATION_SELECT"): return
    if not check(text_at(p,"idValueHp")=="血量: 1671" and text_at(p,"idValueAtt")=="攻击: 708" and text_at(p,"idValueDef")=="防御: 439","FORMATION_STATS"): return
    if not check(await shot("V67_FormMain"),"CAPTURE_FORM"): return
    if not check(tap(p,"idListBtn"),"QUEUE_ENTRY"): return
    await create_timer(0.3).timeout
    var queue: Control=p.get("_queue") as Control
    if not check(is_instance_valid(queue) and queue.get("_ready_input") and queue.call("report")["token"]==token,"QUEUE_OWNER"): return
    if not check(tap(queue,"idBtnChange"),"MEMBER_ENTRY"): return
    var members: Control=p.get("_member_page") as Control
    if not check(is_instance_valid(members) and members.call("report")["draft"]==[902,901] and members.call("report")["token"]==token,"MEMBER_ROWS"): return
    if not check(tap(members,"idWinClose"),"MEMBER_CLOSE"): return
    p.call("_back_or_close");await create_timer(0.3).timeout
    if not check(same(v,view()),"FORMATION_UNCHANGED"): return
    main.call("_close_native_page");await process_frame
    if not check(entry("idJianJi"),"ROSTER_ENTRY"): return
    p=page();var r: Dictionary=p.call("report")
    if not check(r.get("ok",false) and r.get("rows")==5 and r.get("generation")==67 and r.get("token")==token and r.get("attribute_blocked",[1]).is_empty(),"ROSTER_ROWS"): return
    if not check(await shot("V67_Roster"),"CAPTURE_ROSTER"): return
    for iid in [901,902]:
        var d: Dictionary=p.call("detail_read",iid)
        if not check(d.get("render_ok",false) and d.get("token")==token and same(d.get("attributes",{}),account.call("attributes",iid)),"DETAIL_DATA_"+str(iid)): return
        if not check(tap(p.find_child("CardInstance_"+str(iid),true,false),"idSprite") and is_instance_valid(p.get("_owned_detail")),"DETAIL_NATIVE_"+str(iid)): return
        if not check(await shot("V67_Card_"+str(iid)),"CAPTURE_CARD_"+str(iid)): return
        p.call("_close_owned_fixture");await process_frame
    main.call("_close_native_page");await process_frame
    if not check(entry("idZhuangBei"),"GEAR_ENTRY"): return
    p=page();var ids: Array=[]
    for row in p.get("_rows"): ids.append(int(row["instance_id"]))
    if not check(ids==[702,701,705,706] and p.get("_all_rows").size()==6 and p.get("_a12b_token")==token,"GEAR_LIST"): return
    if not check(await shot("V67_Gear"),"CAPTURE_GEAR"): return
    if not check(tap(p.find_child("FabaoInstance_702",true,false),"idLianGong"),"ENHANCE_ENTRY"): return
    var enh: Control=p.get("_enhance_detail") as Control
    var offer: Dictionary=account.call("enhance_offer",702,gen,token)
    if not check(is_instance_valid(enh) and int(offer.get("level",0))==17 and int(offer.get("power",0))==502 and text_at(enh,"idHeadImage/idLevel")=="17" and text_at(enh,"idPower/idOldValue")=="502" and text_at(enh,"idMoney/idNeedMoney")==str(offer["cost"]),"ENHANCE_DATA"): return
    if not check(await shot("V67_Enhance"),"CAPTURE_ENHANCE"): return
    p.call("_close_enhance_detail");await process_frame
    if not check(tap(p,"idPage3") and int(p.get("_research_page"))==3,"DEVELOP_TAB"): return
    if not check(tap(p.find_child("FabaoInstance_702",true,false),"idSprite"),"DEVELOP_ENTRY"): return
    var dev: Control=p.get("_develop_detail") as Control
    if not check(is_instance_valid(dev),"DEVELOP_OWNER"): return
    var proj: Dictionary=dev.get("projection");var fb: Dictionary=dev.get("fb")
    if not check(proj.get("ok",false) and int(proj["preview"]["level"])==3 and int(proj["preview"]["exp"])==0 and int(proj["resource_cost"])==0 and same([fb["m_enchant_prop_id1"],fb["m_enchant_prop_id2"],fb["m_enchant_prop_id3"]],[601,75,700]),"DEVELOP_DATA"): return
    if not check(await shot("V67_Develop"),"CAPTURE_DEVELOP"): return
    if not check(same(v,view()) and owner()==account and account.get("_store")==store and account.get("_master")==master,"SAME_OWNER_MASTER"): return
    witness()
    p.call("_close_develop_detail");main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui"),"RELEASE"): return
    print("A14A_PASS checks="+str(checks));finish(0)
