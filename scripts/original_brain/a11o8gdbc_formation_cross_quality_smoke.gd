extends "res://scripts/original_brain/a11o8gda_cross_quality_ui_smoke.gd"
const GDBC_SLOTS={"jp":[156502004,0],"yl":[151101005,1],"fj":[155102001,0],"dd":[156502004,1],"hd":[152202002,0],"gr":[154402001,0]}
var gdbc_checks: int=0
func _initialize() -> void:
    create_timer(180.0).timeout.connect(func(): push_error("A11O8GDBC_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func gc_check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("A11O8GDBC_CHECK_FAIL "+tag+" "+JSON.stringify(detail));quit(2);return false
    gdbc_checks+=1;print("A11O8GDBC_CHECK_PASS "+tag);return true
func gc_open(page: Control,slot: int) -> Control:
    if not is_instance_valid(page):
        print("A11O8GDBCA_ROUTE_FAIL FORMATION_PAGE_ABSENT slot="+str(slot))
        return null
    var cell: Control=page.call("_gesture_cell",slot) as Control
    if not is_instance_valid(cell) or not tap(cell,"idWearingTap"):
        print("A11O8GDBCA_ROUTE_FAIL SLOT_OR_TAP "+str(slot))
        return null
    var v: Control=candidate_of(page)
    if not is_instance_valid(v) or not tap(v,"UIFabaoList/idLayer/idFuMo"):
        print("A11O8GDBCA_ROUTE_FAIL CANDIDATE_OR_UPGRADE slot="+str(slot))
        return null
    return v.get("_route_child") as Control
func _run() -> void:
    var key: String="jp_blue"
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--o8gdbc-case="): key=arg.trim_prefix("--o8gdbc-case=")
    if not gc_check(CROSS_CASES.has(key),"CASE"): return
    var c: Dictionary=CROSS_CASES[key]
    var element: String=key.get_slice("_",0)
    var dest: Array=GDBC_SLOTS[element]
    var slot: int=int(dest[1])
    var cat: RefCounted=CatalogScript.new()
    var desc: Dictionary=cat.call("config","CardDesc",int(dest[0]))
    var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(slot+1),{})
    var card_cfg: Dictionary=cat.call("config","Cards",int(dest[0]))
    var icon: String=str(card_cfg.get("c_icon",""))
    var color: String=str(card_cfg.get("color",""))
    var required: Array=["Cards/head/"+icon+".png","Cards/Alats/"+icon+"_0.png","UIQuality/card_backg_"+color+".png","UIQuality/colorB-"+color+".png","UIPlay/bj-"+color+".png","UIIcon/iconKuang/equie-"+color+".png","UIIcon/Profession/"+str(int(card_cfg.get("c_profession",0)))+".png","UIPlay/FormMain/FM_infoBG_6.png"]
    for i in range(1,7):
        var slot_rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(i),{})
        required.append("UIIcon/EquipType/elem-"+str(slot_rule.get("type",""))+".png")
    for k in ["cfg","target"]:
        var equip_cfg: Dictionary=cat.call("config","Fabaos",int(c[k]))
        required.append("Fabaos/MiniFabaos/"+str(equip_cfg.get("c_icon",""))+".png")
    var missing: Array=[]
    for rel in required:
        var res_path: String="res://legacy_res/"+str(rel)
        if not ResourceLoader.exists(res_path) or not (load(res_path) is Texture2D): missing.append(rel)
    if not gc_check(rule.get("type")==element and int(rule.get("level_req",999))<=50 and int(card_cfg.get("level_max",0))>=50 and missing.is_empty(),"SOURCE_SLOT",{"rule":rule,"card":dest[0],"missing":missing}): return
    print("A11O8GDBCA_ASSET_PASS "+key+" card="+str(dest[0])+" slot="+str(slot))
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDBC_UI_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not gc_check(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var s: Dictionary=genesis["snapshot"]
    s["m_money"]=100000
    var card: Dictionary=s["m_card_set"]["m_cards"][0]
    card["m_card_id"]=int(dest[0]);card["m_level"]=50
    var primary: Dictionary=gear(101,int(c["cfg"]),int(c["level"]))
    for i in range(3): primary["m_enchant_prop_id%d"%(i+1)]=c["props"][i]
    card["m_slots"]=[{"m_slot_idx":slot,"m_fabao":primary}]
    for item in c["items"]: s["m_other_item_set"]["m_items"].append({"m_item_id":int(item),"m_quantity":int(c["items"][item])})
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not gc_check(r.get("ok",false) and stable(j,r,1),"GENESIS",r.get("reason","")): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not gc_check(is_instance_valid(entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    var child: Control=gc_open(page,slot)
    if not gc_check(is_instance_valid(child) and not child.get("_o8f_enabled") and pending(main).is_empty() and stable(j,r,1),"READONLY_ENTRY",main.get("_o7c_last_status")): return
    await close_page(main)
    if not gc_check(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"SESSION"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    child=gc_open(page,slot)
    var v: Control=candidate_of(page) if is_instance_valid(page) else null
    if not gc_check(is_instance_valid(child) and child.get("_o8f_enabled") and child.get("projection").get("multi_material",false) and not main.call("_gdba_begin_internal",page,v,child).get("ok",true),"ENTRY",main.get("_o7c_last_status")): return
    if not await shot("FormationCross_"+key): gc_check(false,"SHOT");return
    var p: Dictionary=make_packet(int(c["rid"]),[101],slot,1)
    var clicked: bool=tap(child,F_UPGRADE)
    var t: Dictionary=pending(main)
    if not gc_check(clicked and packet_is(t,1059,p,1) and stable(j,r,1),"PENDING",{"ticket":t,"last":main.get("_o8b_last")}): return
    var gain: Dictionary=make_gain(int(c["target"]),202,int(c["cap"]))
    if not gc_check(not f_ack(main,t,9002006,gain).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"SHORT_ACK_REJECT"): return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not gc_check(clicked and packet_is(t,1059,p,1),"RETRY"): return
    if not gc_check(not f_ack(main,t,9002021,make_long(gain,(slot+1)%3,1)).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"WRONG_SLOT_REJECT"): return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not gc_check(clicked and packet_is(t,1059,p,1) and tap(child,"idWinClose") and pending(main).is_empty() and stable(j,r,1),"CHILD_CLOSE_CANCEL"): return
    if not gc_check(not f_ack(main,t,9002021,make_long(gain,slot,1)).get("ok",true) and stable(j,r,1),"LATE_ACK"): return
    if not gc_check(tap(v,"UIFabaoList/idLayer/idFuMo"),"REOPEN"): return
    child=v.get("_route_child") as Control
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not gc_check(clicked and packet_is(t,1059,p,1),"FINAL_PENDING"): return
    var old: Dictionary=r
    var body: Dictionary=make_long(gain,slot,1)
    r=f_ack(main,t,9002021,body);await process_frame;await process_frame
    var actual: Dictionary=make_row(r,202)
    var fb: Dictionary=actual.get("fabao",{})
    var loc: Dictionary=actual.get("location",{})
    var cfg: Dictionary=cat.call("config","Fabaos",int(c["target"]))
    var good: bool=r.get("ok",false) and stable(j,r,2) and page_of(main)==page and not is_instance_valid(v) and page.get_meta("o7c_generation",0)==2 and iid_at(page,slot)==202 and make_row(r,101).is_empty() and int(fb.get("m_fabao_id",0))==int(c["target"]) and int(fb.get("m_level",0))==int(c["cap"]) and int(fb.get("m_enchant_level",-1))==0 and int(fb.get("m_enchant_exp",-1))==0 and loc.get("where")=="EQUIPPED" and int(loc.get("card",0))==1 and int(loc.get("slot",-1))==slot and int(r.get("projection",{}).get("m_money",-1))==100000-int(c["cost"])
    for i in range(1,4): good=good and int(fb.get("m_enchant_prop_id%d"%i,-1))==int(cfg.get("enchant_prop_id%d"%i,-2))
    for item in c["items"]: good=good and make_stock(r,int(item))==0
    for iid in [102,103,104,105]: good=good and make_row(r,iid)==make_row(old,iid)
    if not gc_check(good,"ACK_REFRESH",{"receipt":r.get("reason",""),"new":actual}): return
    var events: Array=[_event_row("Event_CardList_Changed",null),_event_row("Event_Card_Changed",1),_event_row("Event_FabaoList_Changed",null)]
    for item in c["items"]: events.append(_event_row("Event_ItemList_Changed",null))
    events.append_array([_event_row("Event_FabaoList_Changed",202),_event_row("Event_FabaoList_Changed",202),_event_row("Event_Card_Changed",1),_event_row("Event_Money_Changed",null)])
    if not gc_check(make_event_sequence(r,"FORMATION_CROSS",events),"EVENTS"): return
    if not gc_check(not f_ack(main,t,9002021,body).get("ok",true) and stable(j,r,2),"DUPLICATE"): return
    child=gc_open(page,slot)
    if not gc_check(is_instance_valid(child) and int(child.get("projection").get("instance_id",0))==202,"NEW_INSTANCE_REENTRY"): return
    await close_page(main)
    if not gc_check(main.call("detach_o7c_isolated_journal") and pending(main).is_empty() and stable(j,r,2),"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    var reopened: RefCounted=WriterScript.new()
    if not gc_check(reopened.call("attach",path) and reopened.call("load_latest")==r,"DURABLE_REOPEN"): return
    reopened=null;j=null
    var exact: Array=["ISOLATED_ONLY.txt","commit_000001.json","commit_000002.json"]
    var files: PackedStringArray=DirAccess.get_files_at(path)
    if not gc_check(files.size()==3 and DirAccess.get_directories_at(path).is_empty(),"CLEANUP_FILESET"): return
    for f in files:
        if not exact.has(f) or DirAccess.remove_absolute(path.path_join(f))!=OK: gc_check(false,"CLEANUP_FILE",f);return
    if not gc_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8GDBC_UI_PASS case="+key+" checks="+str(gdbc_checks)+" master_blocked=14");quit(0)
