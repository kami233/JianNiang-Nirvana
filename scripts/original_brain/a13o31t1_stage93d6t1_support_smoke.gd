extends SceneTree
var scene: Node
var account: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(210.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(scene):
        if scene.get("_a5_ui_account")!=null and not scene.call("detach_a5_test_ui"): code=2
        scene.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T1_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func attrs(iid: int) -> Dictionary: return account.call("ui_attributes",iid)
func row_enabled(c: Dictionary,iid: int) -> bool:
    for row in c.get("rows",[]):
        if int(row["iid"])==iid: return bool(row["enabled"])
    return false
func candidate() -> Dictionary:
    var h: Dictionary=head()
    return account.call("support93_candidates",int(h["generation"]),str(h["token"]))
func issue(selected: Array) -> Dictionary:
    var h: Dictionary=head()
    return account.call("support93_issue",selected,int(h["generation"]),str(h["token"]))
func ack(p: Dictionary,code: int) -> Dictionary:
    return account.call("support93_accept",str(p["ticket"]),1054,122,code,null)
func same_assets(a: Dictionary,b: Dictionary) -> bool:
    var x: Dictionary=a["state"].duplicate(true);var y: Dictionary=b["state"].duplicate(true)
    x.erase("forms");y.erase("forms")
    return x==y and a["state"]["forms"][0]==b["state"]["forms"][0]
func zero_support(a: Dictionary) -> bool:
    return a.get("ok",false) and a.get("support")=={"hp":0.0,"att":0.0,"def":0.0}
# Ledger JSON uses integral floats; require exact schema and numeric values,
# not container-level int/float identity. Do not coerce strings or fractions.
func exact_number(value: Variant,wanted: int) -> bool:
    if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT: return false
    var n: float=float(value)
    return is_finite(n) and n==float(wanted)
func support_slot_exact(value: Variant) -> bool:
    if not value is Array or value.size()!=1: return false
    var row: Variant=value[0]
    if not row is Dictionary or row.size()!=2 or not row.has("m_pos") or not row.has("m_card_inst_id"): return false
    return exact_number(row["m_pos"],0) and exact_number(row["m_card_inst_id"],935)
func supported(projected: Dictionary) -> bool:
    var sub: Dictionary=projected["935"]
    if not zero_support(sub): return false
    for iid in [901,902]:
        var a: Dictionary=projected[str(iid)]
        if not a.get("ok",false) or not is_equal_approx(float(a["support"]["att"]),float(sub["att"])*0.1) or not is_equal_approx(float(a["support"]["def"]),float(sub["def"])*0.15) or float(a["support"]["hp"])!=0.0: return false
    return true
func witness(label: String) -> void:
    print("93D6T1_WITNESS "+JSON.stringify({"label":label,"generation":head()["generation"],"forms":head()["state"]["forms"],"attrs":{"901":attrs(901),"902":attrs(902),"935":attrs(935)}}))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6T1_MODE")
    if not check(mode in ["ADD","REMOVE","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    if not check(store.call("support93_t1_scope") and not head()["real_player_bound"] and int(head()["master_blocked"])==14,"SCOPE"): return
    if not check(int(head()["generation"])==int({"ADD":203,"REMOVE":205,"REOPEN":206}[mode]),"HEAD"): return
    if mode=="ADD":
        var h: Dictionary=head()
        var good: bool=true
        var limits: Dictionary={1:0,23:0,29:0,30:1,39:1,40:2,49:2,50:3,59:3,60:4,69:4,70:5,79:5,80:6,99:6}
        for lv in limits:
            if int(store.call("support93_t1_limit",lv))!=int(limits[lv]): good=false
        if not check(good and candidate().is_empty() and issue([935]).is_empty(),"SOURCE_LEVEL_LIMITS"): return
        if not check(account.call("support93_provision",203,str(h["token"])).get("published",false) and int(head()["generation"])==204,"SETUP"): return
        var pre: Dictionary=head()
        if not check(int(pre["state"]["packet_context"]["m_level"])==30 and pre["state"]["forms"][1]["m_slots"].is_empty() and zero_support(attrs(901)) and zero_support(attrs(902)),"EMPTY_BASELINE"): return
        witness("EMPTY")
        var c: Dictionary=candidate()
        if not check(c.get("limit")==1 and row_enabled(c,935) and not row_enabled(c,901) and not row_enabled(c,903) and not row_enabled(c,904),"CANDIDATE_FAMILY"): return
        if not check(issue([935,905]).is_empty() and issue([999999]).is_empty() and issue([901]).is_empty() and head()==pre,"INVALID_SELECTION"): return
        var p: Dictionary=issue([935])
        if not check(not p.is_empty() and p["body"]=={"m_form":{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":935}]}} and issue([935]).is_empty(),"WIRE_BUSY"): return
        if not check(not account.call("support93_accept","WRONG",1054,122,1,null).get("published",false) and not account.call("support93_accept",p["ticket"],1054,122,1,{}).get("published",false) and head()==pre,"CORRELATION"): return
        if not check(not ack(p,2).get("published",false) and not ack(p,1).get("published",false) and head()==pre,"NG_LATE"): return
        p=issue([935])
        if not check(not p.is_empty() and ack(p,1).get("published",false) and int(head()["generation"])==205,"ADD_COMMIT"): return
        if not check(not ack(p,1).get("published",false) and same_assets(pre,head()),"ADD_NO_OTHER_ASSETS"): return
    if mode in ["ADD","REMOVE"]:
        var h: Dictionary=head()
        var form: Dictionary=h["state"]["forms"][1]
        var slots: Array=form["m_slots"]
        var projected: Dictionary={"901":attrs(901),"902":attrs(902),"935":attrs(935)}
        var raw_equal: bool=slots==[{"m_pos":0,"m_card_inst_id":935}]
        var slot_ok: bool=exact_number(form["m_form_idx"],8) and support_slot_exact(slots)
        var attr_ok: bool=supported(projected)
        # Always emit both results before either assertion can stop execution.
        print("93D6T1H_DIAGNOSTIC "+JSON.stringify({"mode":mode,"generation":h["generation"],"form":form,"raw_equal":raw_equal,"slot_ok":slot_ok,"attr_ok":attr_ok,"attrs":projected}))
        if not check(slot_ok,"SUPPORT_FORM_LINK"): return
        if not check(attr_ok,"SUPPORT_ATTR_LINK"): return
        witness("SUPPORTED")
        if not check(candidate().get("selected")==[935] and row_enabled(candidate(),935) and not row_enabled(candidate(),905),"FULL_LIMIT"): return
    if mode=="REMOVE":
        var pre: Dictionary=head();var p: Dictionary=issue([])
        if not check(not p.is_empty() and p["body"]=={"m_form":{"m_form_idx":8,"m_slots":[]}},"REMOVE_WIRE"): return
        if not check(ack(p,1).get("published",false) and int(head()["generation"])==206,"REMOVE_COMMIT"): return
        if not check(not ack(p,1).get("published",false) and same_assets(pre,head()),"REMOVE_NO_OTHER_ASSETS"): return
    if mode in ["REMOVE","REOPEN"]:
        if not check(head()["state"]["forms"][1]["m_slots"].is_empty() and zero_support(attrs(901)) and zero_support(attrs(902)),"REMOVE_ATTR_LINK"): return
        witness("REMOVED")
    if not check(store.call("valid_state",head()["state"]) and not head()["real_player_bound"] and int(head()["master_blocked"])==14,"MASTER_FENCE"): return
    print("93D6T1_PASS mode="+mode+" checks="+str(count));finish(0)
