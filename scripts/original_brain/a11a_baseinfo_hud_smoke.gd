extends SceneTree
const Profile=preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd")
const Truth=preload("res://scripts/headinfo_original_truth.gd")
var checks: int=0
var _scratch: String=""
func check(ok: bool, label: String) -> bool:
    if not ok:
        if not _scratch.is_empty() and FileAccess.file_exists(_scratch):
            DirAccess.remove_absolute(_scratch)
        push_error("A11A_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11A_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func _write_fixture(path: String, data: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(data)
    f.close()
    return true
func _run() -> void:
    var port: RefCounted=Profile.new()
    var truth: RefCounted=Truth.new()
    var f: FileAccess=FileAccess.open("res://legacy_ui/original_brain/A11A_BASEINFO_ORACLE.json",FileAccess.READ)
    if not check(f!=null and truth.call("configure"),"SOURCE_CONTRACT"): return
    var oracle: Variant=JSON.parse_string(f.get_as_text())
    f.close()
    var ok: bool=typeof(oracle)==TYPE_DICTIONARY and oracle.get("vip",[]).size()==39 and oracle.get("exp",[]).size()==201
    if not check(ok,"ORACLE_SHAPE"): return
    ok=true
    for row in oracle["vip"]:
        if int(truth.call("get_vip_level",int(row[0])))!=int(row[1]): ok=false
    if not check(ok,"VIP_39_SOURCE_BOUNDARIES"): return
    ok=true
    for row in oracle["exp"]:
        if int(truth.call("get_master_level_exp",int(row[0])))!=int(row[1]): ok=false
    if not check(ok,"EXP_201_SOURCE_LEVELS"): return
    var raw: Dictionary={"m_name":"A11A验收","m_level":6,"m_exp":32,"m_money":12345,"m_gold":678,"m_energy":105,"m_total_gold_charged":5000,"m_num_card_slots":144,"m_icon":0}
    var p: Dictionary=port.call("project_response",raw)
    if not check(p.get("ok",false) and p.get("vip")==6 and p.get("next_exp")==64 and p.get("exp_percentage")==50.0 and p.get("card_capacity")==144 and p.get("energy_percentage")==105.0 and p.get("labels",{}).get("idEnergyProgressText")=="105/100" and p.get("avatar_path")=="res://legacy_res/Cards/head/head-0.png","SOURCE_RESPONSE_FIELDS"): return
    if not check(p.get("source_gate_pass")==true and p.get("source_gate_limit")==6 and p.get("source_gate_message")=="7级开启" and p.get("owned_detail")==false and p.get("live_player")==false,"LEVEL_SIX_NOT_SEVEN"): return
    var changed: Dictionary=raw.duplicate(true)
    changed["m_level"]=5
    var low: Dictionary=port.call("project_response",changed)
    if not check(low.get("ok",false) and low.get("source_gate_pass")==false and low.get("owned_detail")==false,"LEVEL_FIVE_BLOCKED"): return
    changed=raw.duplicate(true)
    changed["m_gold"]=0
    var zero: Dictionary=port.call("project_response",changed)
    if not check(zero.get("vip")==6 and zero.get("labels",{}).get("idGold")=="0" and not p.get("labels",{}).has("idLevel") and p.get("level_pos")=="UNRESOLVED_3x","VIP_NOT_BALANCE_LEVEL_POS_FENCED"): return
    ok=true
    for bad in [null,true,"6",6.5,-1,65536]:
        changed=raw.duplicate(true)
        changed["m_level"]=bad
        if port.call("project_response",changed).get("ok",true): ok=false
    changed=raw.duplicate(true)
    changed["m_level"]=6.0
    if not check(ok and port.call("project_response",changed).get("ok",false),"WIRE_TYPE_FENCES"): return
    var gm: Dictionary={"player":{"master_name":"GM验收","level":99,"vip_level":3},"dev_resources":{"money":12345.0,"diamonds":0,"fuel":105}}
    var g: Dictionary=port.call("project_gm",gm)
    if not check(g.get("ok",false) and g.get("scope")=="GM_DEV_ONLY" and g.get("level")==99 and g.get("labels",{}).get("idGold")=="0" and not g.get("owned_detail",true) and not g.get("live_player",true),"GM_DEV_NOT_AUTHORITY"): return
    var malformed: Dictionary=port.call("project_gm",{"player":{"level":"99","vip_level":3.5},"dev_resources":{"money":-1,"diamonds":true,"fuel":256}})
    if not check(malformed.get("ok",false) and malformed.get("labels",{}).is_empty() and malformed.get("level")==null,"GM_INVALID_FIELDS_NOT_ZERO"): return
    var local: Dictionary=port.call("local_account_status",{"ok":true,"state":{}})
    if not check(local.get("ok",false) and local.get("labels",{}).is_empty() and local.get("scope")=="LOCAL_RECEIPT_ONLY" and not local.get("live_player",true),"LOCAL_ACCOUNT_NOT_GLOBAL"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var hud: Control=main.get("headinfo_source_bindings")
    if not check(is_instance_valid(hud) and hud.get("_items").size()==5 and not hud.get("_items").has("idLevel"),"FORMAL_HUD_NODES"): return
    var labels: Dictionary=hud.get("_items")
    hud.call("_apply_labels",p)
    ok=true
    for key in p["labels"]:
        if not labels.has(key) or not labels[key].visible or labels[key].text!=p["labels"][key]: ok=false
    if not check(ok,"FORMAL_RESPONSE_FIXTURE_LABELS"): return
    var real_path: String=hud.get("_gm_path")
    var scratch_path: String=ProjectSettings.globalize_path("user://a11a_gm_fixture_%d_%d.json" % [OS.get_process_id(),Time.get_ticks_usec()])
    if FileAccess.file_exists(scratch_path):
        check(false,"GM_SCRATCH_COLLISION")
        return
    _scratch=scratch_path
    hud.set("_gm_path",_scratch)
    if not check(_write_fixture(_scratch,JSON.stringify(gm)),"SCRATCH_GM_CREATED"): return
    hud.call("_refresh_from_gm",true)
    var loaded: bool=labels["idName"].visible and labels["idName"].text=="GM验收" and labels["idGold"].text=="0"
    var wrote: bool=_write_fixture(_scratch,"not json")
    hud.call("_refresh_from_gm",false)
    ok=true
    for key in labels:
        if labels[key].visible or not labels[key].text.is_empty(): ok=false
    if not check(loaded and wrote and ok,"GM_MALFORMED_CLEARS_STALE"): return
    wrote=_write_fixture(_scratch,JSON.stringify(gm))
    hud.call("_refresh_from_gm",false)
    loaded=labels["idName"].visible
    var removed: bool=DirAccess.remove_absolute(_scratch)==OK
    hud.call("_refresh_from_gm",false)
    ok=true
    for key in labels:
        if labels[key].visible or not labels[key].text.is_empty(): ok=false
    if not check(wrote and loaded and removed and ok,"GM_REMOVAL_CLEARS_STALE"): return
    _scratch=""
    hud.set("_gm_path",real_path)
    hud.call("_refresh_from_gm",true)
    var status: Dictionary=hud.call("qualification_status")
    var btn: TextureButton=main.get("quick_buttons").get("idJianJi")
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    var route: Dictionary=page.call("report") if is_instance_valid(page) else {}
    print("A11A_REAL_QUALIFICATION "+JSON.stringify(status))
    if not check(status.get("source_gate_limit")==6 and status.get("master_blocked")==14 and status.get("live_player")==false and route.get("source_gate_limit")==6 and route.get("owned_detail")=="BLOCKED" and route.get("player_level")=="UNKNOWN","FORMAL_GATE_AND_MASTER_FENCE"): return
    main.queue_free()
    await process_frame
    print("A11A_BASEINFO_HUD_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
