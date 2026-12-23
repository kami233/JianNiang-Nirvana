extends SceneTree
const Account=preload("res://scripts/original_brain/original_a7_formation_snapshot_handoff_stage91a7.gd")
const Store=preload("res://scripts/original_brain/original_a7_formation_snapshot_store_stage91a7.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const TX="A7_0123456789abcdef0123456789abcdef"
var account: RefCounted=Account.new()
var active: bool=false
var main: Node
var checks: int=0
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if active: account.call("close_account")
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A7_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A7_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A7_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func packet(v: Dictionary) -> Dictionary: return Store.new().call("packet_from_state",v["state"])
func ops(tx: String,p: Dictionary,code: int=9002001) -> Array:
    return [{"kind":"A7_FORM_SUPPORT_SNAPSHOT_V1","wire":{"tx_id":tx,"request_code":1050,"response_code":code,"dest":122,"body":p}}]
func submit(tx: String,p: Dictionary,v: Dictionary,code: int=9002001) -> Dictionary:
    return account.call("submit_test",tx,ops(tx,p,code),int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    var n: Dictionary=view()
    return not n.is_empty() and n["token"]==v["token"] and same(n["state"],v["state"])
func snapshot(v: Dictionary,filled: bool) -> Dictionary:
    var p: Dictionary=packet(v)
    p["m_form_set"]["m_forms"].append({"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}] if filled else []})
    return p
func rows_for(ids: Array) -> Dictionary:
    var d: Dictionary={}
    for iid in ids: d[str(iid)]=account.call("attributes",iid)
    return d
func good_rows(d: Dictionary) -> bool:
    for iid in ["901","902","904"]:
        if not d.get(iid,{}).get("ok",false): return false
    return true
func support_zero(a: Dictionary) -> bool:
    return a.get("support",{})=={"hp":0.0,"att":0.0,"def":0.0}
func source_math(a: Dictionary,c: Dictionary) -> bool:
    if not a.get("ok",false): return false
    var b: Dictionary=Catalog.new().call("base_card",int(c["m_card_id"]),int(c["m_level"]))
    if not b.get("ok",false): return false
    for k in ["hp","att","def"]:
        var bk: String="hp_max" if k=="hp" else k
        var total: float=0.0
        var buff: Dictionary=a["buff"]
        if a["gear"]["equipped"]:
            total=(float(b[k])+float(a["gear"]["flat"][k]))*(1.0+float(buff[bk])+float(a["gear"]["pct"][k])+float(buff[bk+"_relation"]))
        else:
            total=float(b[k])*(1.0+float(buff[bk]))*(1.0+float(buff[bk+"_relation"]))
        if int(floor(total+float(a["support"][k])))!=int(a[k]): return false
    return true
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot() -> bool:
    var dest: String=OS.get_environment("JN_O11A7_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join("Roster_V13_Support_Context.png"))==OK
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A7_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A7_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A7_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"WRONG_ACCOUNT"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view()
    if mode=="COMMIT":
        if not check(v.get("generation",0)==12 and v["state"]["forms"].size()==1,"V12_BASELINE"): return
        var missing: Dictionary=rows_for([901,902])
        if not check(missing["901"].get("reason")=="SUPPORT_FORM_NOT_SUPPLIED" and missing["902"].get("reason")=="SUPPORT_FORM_NOT_SUPPLIED","MISSING_SUPPORT_FENCE"): return
        var full: Dictionary=snapshot(v,true)
        var empty: Dictionary=snapshot(v,false)
        var preview: Dictionary=account.call("candidate_attributes",ops(TX,empty))
        print("A12O11A7_EMPTY_WITNESS "+JSON.stringify(preview))
        if not check(preview.get("ok",false) and good_rows(preview.get("rows",{})) and support_zero(preview["rows"]["901"]) and support_zero(preview["rows"]["902"]) and unchanged(v),"EXPLICIT_EMPTY_SUPPORT_PREVIEW"): return
        var filled: Dictionary=account.call("candidate_attributes",ops(TX,full))
        print("A12O11A7_FILLED_WITNESS "+JSON.stringify(filled))
        if not check(filled.get("ok",false) and good_rows(filled.get("rows",{})) and unchanged(v),"FILLED_SUPPORT_PREVIEW"): return
        var bad: Dictionary=full.duplicate(true);bad["m_form_set"]["m_forms"][1]["m_form_idx"]=9
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"WRONG_PAIR_DENIED"): return
        bad=full.duplicate(true);bad["m_form_set"]["m_forms"][1]["m_slots"][0]["m_card_inst_id"]=999
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"UNKNOWN_MEMBER_DENIED"): return
        bad=full.duplicate(true);bad["m_form_set"]["m_forms"][1]["m_slots"][0]["m_card_inst_id"]=901
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CROSS_FORM_DUPLICATE_DENIED"): return
        bad=full.duplicate(true);bad["m_form_set"]["m_forms"][1]["m_slots"][0]["m_pos"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"SPARSE_SUPPORT_DENIED"): return
        bad=full.duplicate(true);bad["m_card_set"]["m_cards"][0]["m_NowHp"]=301
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"OLD_CARD_MUTATION_DENIED"): return
        bad=full.duplicate(true);bad["m_money"]+=1
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"RESOURCE_MUTATION_DENIED"): return
        if not check(not submit(TX,full,v,9003090).get("ok",false) and unchanged(v),"WRONG_RESPONSE_DENIED"): return
        var stale: Dictionary=v.duplicate(true);stale["generation"]=11
        if not check(not submit(TX,full,stale).get("ok",false) and unchanged(v),"STALE_HEAD_DENIED"): return
        var result: Dictionary=submit(TX,full,v)
        if not check(result.get("ok",false) and result.get("published",false) and result.get("event_intents",["UNEXPECTED"]).is_empty(),"SNAPSHOT_COMMIT"): return
        v=view()
        if not check(same(rows_for([901,902,904]),filled["rows"]),"PREVIEW_PUBLISHED_PARITY"): return
    if not check(v.get("generation",0)==13 and v["state"]["forms"].size()==2 and int(v["state"]["forms"][1]["m_form_idx"])==8 and same(v["state"]["forms"][1]["m_slots"],[{"m_pos":0,"m_card_inst_id":904}]),"V13_FORM_PAIR"): return
    if not check(same(v["master"]["raw"],packet(v)),"PACKET_ROUNDTRIP"): return
    var attrs: Dictionary=rows_for([901,902,903,904,905])
    print("A12O11A7_ATTR_WITNESS "+JSON.stringify(attrs))
    if not check(good_rows(attrs) and attrs["903"].get("ok",false) and attrs["905"].get("ok",false),"FIVE_ATTRIBUTE_ROWS"): return
    var support: Dictionary=attrs["904"]
    var ratio_ok: bool=support_zero(support)
    for iid in ["901","902"]:
        var s: Dictionary=attrs[iid]["support"]
        ratio_ok=ratio_ok and is_equal_approx(float(s["hp"]),0.0) and is_equal_approx(float(s["att"]),float(support["att"])*0.1) and is_equal_approx(float(s["def"]),float(support["def"])*0.15)
    if not check(ratio_ok,"SUPPORT_SOURCE_RATIOS"): return
    var math_ok: bool=true
    for c in v["state"]["cards"]: math_ok=math_ok and source_math(attrs[str(int(c["m_card_inst_id"]))],c)
    if not check(math_ok,"SOURCE_ATTRIBUTE_FORMULAS"): return
    if not check(attrs["901"]["gear"]["equipped"] and not attrs["902"]["gear"]["equipped"] and support_zero(attrs["903"]) and support_zero(attrs["905"]),"EQUIPPED_AND_UNASSIGNED_CONTEXT"): return
    var duplicate: Dictionary=submit(TX,packet(v),v)
    if not check(duplicate.get("ok",false) and duplicate.get("duplicate",false) and duplicate.get("event_intents",["UNEXPECTED"]).is_empty() and unchanged(v),"DUPLICATE_NO_WRITE"): return
    if not check(not submit("A7_fedcba9876543210fedcba9876543210",packet(v),v).get("ok",false) and unchanged(v),"NEW_TX_SAME_SNAPSHOT_DENIED"): return
    if not check(account.call("close_account"),"WRITER_RELEASE"): return
    active=false
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(main.get("_a5_ui_account")==null,"DEFAULT_UNBOUND"): return
    if not check(main.call("bind_a5_test_ui",path,{}),"FORMAL_BIND_V13"): return
    var ui_owner: RefCounted=main.get("_a5_ui_account")
    var ui_head: Dictionary=ui_owner.call("account_view")
    if not check(ui_head.get("token")==v["token"] and same(ui_head["state"],v["state"]) and not ui_owner.call("submit_test","A7_UI_DENIED",[],13,v["token"]).get("ok",true),"READONLY_UI_OWNER"): return
    if not check(tap(main,"idJianJi"),"FORMAL_ROSTER_ENTRY"): return
    await process_frame
    var page: Control=main.get("native_page_layer") as Control
    var report: Dictionary=page.call("report") if is_instance_valid(page) else {}
    print("A12O11A7_ROSTER_REPORT "+JSON.stringify(report))
    if not check(report.get("scope")=="A5_ISOLATED_UI_TEST" and report.get("generation")==13 and report.get("token")==v["token"] and report.get("rows")==5 and report.get("attribute_blocked",[1]).is_empty(),"ROSTER_ALL_ATTRIBUTES"): return
    var ui_rows: Array=[]
    var exact_ui: bool=true
    for c in v["state"]["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        var a: Dictionary=attrs[str(iid)]
        var cell: Control=page.find_child("CardInstance_"+str(iid),true,false) as Control
        if not is_instance_valid(cell): exact_ui=false;break
        var hp: Label=cell.find_child("idHp",true,false) as Label
        var att: Label=cell.find_child("idAtt",true,false) as Label
        var defense: Label=cell.find_child("idDef",true,false) as Label
        if not is_instance_valid(hp) or not is_instance_valid(att) or not is_instance_valid(defense): exact_ui=false;break
        exact_ui=exact_ui and hp.text==str(mini(int(c["m_NowHp"]),int(a["hp"])))+"/"+str(a["hp"]) and att.text==str(a["att"]) and defense.text==str(a["def"])
        ui_rows.append({"iid":iid,"hp":hp.text,"att":att.text,"def":defense.text})
    if not check(exact_ui and ui_rows.size()==5,"FIVE_RENDERED_STATS"): return
    page.call("_instance_request",901)
    main.call("_open_a11o1a_formmain")
    main.call("_open_a11f_fabaotabs")
    if not check(main.get("native_page_layer")==page and page.get("_last_route").get("ok",true)==false,"OLD_DETAIL_FORM_GEAR_FENCE"): return
    if not check(await screenshot(),"CAPTURE"): return
    if not check(same(ui_owner.call("account_view")["state"],v["state"]),"UI_NO_STATE_WRITE"): return
    if not check(tap(page,"idClose"),"ROSTER_CLOSE"): return
    await process_frame
    if not check(main.get("native_page_layer")==null and main.call("detach_a5_test_ui"),"UI_LEASE_RELEASE"): return
    if not check(tap(main,"idJianJi"),"DEFAULT_ROSTER_ENTRY"): return
    await process_frame
    var legacy: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(legacy) and legacy.call("report").get("scope")=="LOCAL_RECEIPT_ONLY","DEFAULT_OWNER_RESTORED"): return
    if not check(tap(legacy,"idClose"),"DEFAULT_CLOSE"): return
    await process_frame
    print("A12O11A7_WITNESS "+JSON.stringify({"generation":13,"token":v["token"],"forms":v["state"]["forms"],"attributes":attrs,"ui_rows":ui_rows,"real_player_bound":false}))
    main.queue_free();await process_frame;main=null
    print("A12O11A7_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
