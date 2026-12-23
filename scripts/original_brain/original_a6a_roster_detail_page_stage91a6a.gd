extends "res://scripts/original_brain/original_a6_roster_detail_page_stage91a6.gd"
const StateView=preload("res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd")
func detail_read(iid: int) -> Dictionary:
    if OS.get_environment("JN_O11A6A_EXPLICIT_TEST")!="1": return {"ok":false,"reason":"A6A_SCOPE_DENIED"}
    var d: Dictionary=super.detail_read(iid)
    if not d.get("ok",false) or not d.get("attributes",{}).get("ok",false): return d
    var raw: Dictionary=d["packet"]
    var s7_live: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if not s7_live and (not raw.get("m_protected") is bool or int(raw.get("m_bt_level",-1))!=0 or not raw.get("m_slots",[1]).is_empty()):
        d["render_ok"]=false;d["reason"]="A6A_NONEMPTY_OR_MARRIAGE_PENDING";return d
    var state: int=clampi(int(raw.get("m_NowDamagedState",0)),0,3)
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",d["card_id"])
    var desc: Dictionary=catalog.call("config","CardDesc",d["card_id"])
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary: d["render_ok"]=false;d["reason"]="A6A_CONFIG_PENDING";return d
    var art: String=StateView.portrait_path(str(cfg["c_icon"]),state)
    if s7_live and not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")):
        art = StateView.portrait_path(str(cfg["c_icon"]), 0)
    if not s7_live and state in [2,3] and (state!=2 or OS.get_environment("JN_O11A6A_ADMITTED_ART")!="1" or art!="Res/Cards/Alats/156502004_1.png"):
        d["render_ok"]=false;d["reason"]="A6A_EXACT_DAMAGE_ART_PENDING";return d
    if not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")):
        d["render_ok"]=false;d["reason"]="A6A_SOURCE_ART_UNAVAILABLE";return d
    var eq_by_slot: Dictionary = {}
    for s_entry in raw.get("m_slots", []):
        if s_entry is Dictionary and s_entry.has("m_fabao"):
            var fb_i: Dictionary = s_entry["m_fabao"].duplicate(true)
            var fc_i: Dictionary = catalog.call("config", "Fabaos", int(fb_i.get("m_fabao_id", 0)))
            if not fc_i.is_empty():
                fb_i["rate"] = float(fc_i.get("rate", 0.0))
                fb_i["element_type"] = str(fc_i.get("element_type", ""))
            eq_by_slot[int(s_entry.get("m_slot_idx", -1))] = fb_i
    var slots: Array=[]
    for n in range(1,7):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(n),{})
        if rule.is_empty(): d["render_ok"]=false;d["reason"]="A6A_SLOT_RULE_PENDING";return d
        var has_fb: bool = eq_by_slot.has(n - 1)
        slots.append({"slot":n-1,"source_rule":rule.duplicate(true),"open":int(raw["m_level"])>=int(rule["level_req"]),"equipped":has_fb,"fabao":eq_by_slot.get(n-1,{})})
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":eq_by_slot.size(),"renderer_qualified":true,"render_ok":true,"a6a_qualified":true,"a6a_portrait":art,"reason":"A6A_STATE_EQUIPMENT_READONLY"},true)
    return d.duplicate(true)
func _instance_request(iid: int) -> void:
    if is_instance_valid(_owned_detail): return
    var d: Dictionary=detail_read(iid)
    _last_route={"ok":false,"instance_id":iid,"reason":d.get("reason","A6A_DENIED")}
    if not d.get("render_ok",false): return
    var detail: Control=StateView.new()
    if not detail.call("configure_instance",d):
        detail.free();_last_route["reason"]="A6A_RENDERER_REJECTED";return
    _owned_detail=detail
    detail.set_meta("s7_account_owner", _a5_owner)
    detail.set_meta("s7_roster_ref", self)
    (get_node("UICardTabs") as Control).hide();add_child(detail)
    detail.connect("return_to_signin",_close_owned_fixture);detail.call("setup")
    detail.set_meta("a6a_scope","A6A_ISOLATED_STATE_EQUIPMENT")
    _last_route={"ok":true,"instance_id":iid,"reason":"A6A_STATE_EQUIPMENT_READONLY","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
func report() -> Dictionary:
    var d: Dictionary=super.report();d["scope"]="A6A_ISOLATED_UI_TEST";d["owned_detail"]="STATE_EQUIPMENT_READONLY_PARTIAL";return d
