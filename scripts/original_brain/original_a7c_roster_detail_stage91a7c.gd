extends "res://scripts/original_brain/original_a7a_roster_detail_stage91a7a.gd"
const EquippedView=preload("res://scripts/original_brain/original_a7c_equipped_detail_view_stage91a7c.gd")
func detail_read(iid: int) -> Dictionary:
    if OS.get_environment("JN_O11A7C_EXPLICIT_TEST")!="1": return {"ok":false,"reason":"A7C_SCOPE_DENIED"}
    var d: Dictionary=super.detail_read(iid)
    if not d.get("ok",false) or not d.get("attributes",{}).get("ok",false): return d
    if iid==902:
        d["render_ok"]=false;d["reason"]="A7C_DINGYUAN_IDENTITY_PENDING";return d
    if iid!=901: return d
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and _a5_generation>=67:
        return _a14b_qualified_detail(d)
    var raw: Dictionary=d["packet"]
    if int(raw["m_card_id"])!=156502004 or int(raw["m_NowDamagedState"])!=3 or int(raw["m_bt_level"])!=0 or not raw["m_protected"] is bool or raw["m_slots"].size()!=1: return d
    var entry: Dictionary=raw["m_slots"][0]
    var fb: Dictionary=entry["m_fabao"]
    if int(entry["m_slot_idx"])!=0 or int(fb["m_fabao_inst_id"])!=702 or int(fb["m_fabao_id"])!=231111001: return d
    var master: RefCounted=_a5_owner.get("_master") as RefCounted
    if master==null: return d
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return d
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return d
    var live: Dictionary=_equipped_readonly(index,901,0,702)
    if live.is_empty(): return d
    for k in fb:
        if not live.has(k) or typeof(live[k]) not in [TYPE_INT,TYPE_FLOAT] or typeof(fb[k]) not in [TYPE_INT,TYPE_FLOAT] or float(live[k])!=float(fb[k]): return d
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",156502004)
    var desc: Dictionary=catalog.call("config","CardDesc",156502004)
    var gc: Dictionary=catalog.call("config","Fabaos",231111001)
    if cfg.is_empty() or desc.is_empty() or gc.is_empty() or not desc.get("slotList") is Dictionary: return d
    if not live.has("rate") or not live.has("element_type") or float(live["rate"])!=float(gc["rate"]) or live["element_type"]!=gc["element_type"]: return d
    var art: String=StateView.portrait_path(str(cfg["c_icon"]), clampi(int(raw.get("m_NowDamagedState",0)),0,3))
    if not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return d
    var slots: Array=[]
    for i in range(6):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(i+1),{})
        if rule.is_empty(): return d
        var item: Dictionary=fb.duplicate(true) if i==0 else {}
        if i==0:
            item["rate"]=live["rate"];item["element_type"]=live["element_type"]
        slots.append({"slot":i,"source_rule":rule.duplicate(true),"open":int(raw["m_level"])>=int(rule["level_req"]),"equipped":i==0,"fabao":item})
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":1,"renderer_qualified":true,"render_ok":true,"a7c_qualified":true,"a6a_portrait":art,"reason":"A7C_EQUIPPED_DETAIL_READONLY"},true)
    return d.duplicate(true)
func _a14b_qualified_detail(d: Dictionary) -> Dictionary:
    var raw: Dictionary=d["packet"]
    var s7_c: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if not s7_c and (int(raw["m_card_id"])!=156502004 or int(raw["m_NowDamagedState"])!=3 or int(raw["m_bt_level"])!=0 or not raw["m_protected"] is bool): return d
    var master: RefCounted=_a5_owner.get("_master") as RefCounted
    if master==null: return d
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return d
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return d
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",156502004)
    var desc: Dictionary=catalog.call("config","CardDesc",156502004)
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary: return d
    var art: String=StateView.portrait_path(str(cfg["c_icon"]), clampi(int(raw.get("m_NowDamagedState",0)),0,3))
    if not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return d
    var items: Dictionary={}
    for entry in raw["m_slots"]:
        var pos: int=int(entry["m_slot_idx"])
        var fb: Dictionary=entry["m_fabao"]
        var fid: int=int(fb["m_fabao_inst_id"])
        if pos<0 or pos>=6 or items.has(pos): return d
        var live: Dictionary=_equipped_readonly(index,901,pos,fid)
        if live.is_empty(): return d
        for k in fb:
            if not live.has(k) or typeof(live[k]) not in [TYPE_INT,TYPE_FLOAT] or typeof(fb[k]) not in [TYPE_INT,TYPE_FLOAT] or float(live[k])!=float(fb[k]): return d
        var gc: Dictionary=catalog.call("config","Fabaos",int(fb["m_fabao_id"]))
        if gc.is_empty() or not live.has("rate") or not live.has("element_type") or float(live["rate"])!=float(gc["rate"]) or live["element_type"]!=gc["element_type"]: return d
        var item: Dictionary=fb.duplicate(true)
        item["rate"]=live["rate"];item["element_type"]=live["element_type"]
        items[pos]=item
    var slots: Array=[]
    for i in range(6):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(i+1),{})
        if rule.is_empty(): return d
        var opened: bool=int(raw["m_level"])>=int(rule["level_req"])
        if items.has(i) and not opened: return d
        slots.append({"slot":i,"source_rule":rule.duplicate(true),"open":opened,"equipped":items.has(i),"fabao":items.get(i,{})})
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":items.size(),"renderer_qualified":true,"render_ok":true,"a7c_qualified":true,"a14b_qualified":true,"a6a_portrait":art,"reason":"A14B_LIVE_INDEX_DETAIL_READONLY"},true)
    return d.duplicate(true)
func _instance_request(iid: int) -> void:
    if iid!=901:
        super._instance_request(iid);return
    if is_instance_valid(_owned_detail): return
    var d: Dictionary=detail_read(iid)
    _last_route={"ok":false,"instance_id":iid,"reason":d.get("reason","A7C_DENIED")}
    if not d.get("render_ok",false): return
    var detail: Control=EquippedView.new()
    if not detail.call("configure_instance",d):
        detail.free();_last_route["reason"]="A7C_RENDERER_REJECTED";return
    _owned_detail=detail
    (get_node("UICardTabs") as Control).hide();add_child(detail)
    detail.connect("return_to_signin",_close_owned_fixture);detail.call("setup")
    detail.set_meta("a7c_scope","A7C_V13_EQUIPPED_DETAIL")
    _last_route={"ok":true,"instance_id":iid,"reason":"A7C_EQUIPPED_DETAIL_READONLY","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
func report() -> Dictionary:
    var d: Dictionary=super.report();d["scope"]="A7C_ISOLATED_V13_DETAIL";return d
