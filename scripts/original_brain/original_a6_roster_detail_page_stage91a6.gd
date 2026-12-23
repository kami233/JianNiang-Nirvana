extends "res://scripts/original_brain/original_a5_roster_page_stage91a5.gd"
# Scoped read-only projection; all native detail geometry stays with SourceView.
func bind_owned_detail_fixture(_snapshot: Dictionary,_raw_profile: Dictionary) -> Dictionary:
    return {"ok":false,"reason":"A6_LEGACY_FIXTURE_DENIED"}
func bind_source_detail_fixture(_snapshot: Dictionary,_raw_profile: Dictionary) -> Dictionary:
    return {"ok":false,"reason":"A6_LEGACY_FIXTURE_DENIED"}
func bind_equipment_detail_fixture(_snapshot: Dictionary,_raw_profile: Dictionary) -> Dictionary:
    return {"ok":false,"reason":"A6_LEGACY_FIXTURE_DENIED"}
func detail_read(iid: int) -> Dictionary:
    if OS.get_environment("JN_O11A6_EXPLICIT_TEST")!="1" or _a5_owner==null: return {"ok":false,"reason":"A6_SCOPE_DENIED"}
    var v: Dictionary=_a5_owner.call("account_view")
    var snap: Dictionary=_a5_owner.call("roster_read")
    if not _status.get("ok",false) or v.is_empty() or not snap.get("ok",false) or v.get("token","")!=_a5_token or snap.get("token","")!=_a5_token or int(v.get("generation",0))!=_a5_generation or int(snap.get("generation",0))!=_a5_generation: return {"ok":false,"reason":"A6_STALE_ROSTER"}
    var ctx: Dictionary=v["state"]["packet_context"]
    if int(ctx.get("m_MyId",0))!=123 or int(ctx.get("m_level",0))<Profile.GUIDE_LIMIT: return {"ok":false,"reason":"A6_SOURCE_LEVEL_GATE"}
    var raw: Dictionary={}
    for c in snap["rows"]:
        if int(c["m_card_inst_id"])==iid:
            if not raw.is_empty(): return {"ok":false,"reason":"A6_DUPLICATE_INSTANCE"}
            raw=c.duplicate(true)
    if raw.is_empty(): return {"ok":false,"reason":"A6_INSTANCE_NOT_FOUND"}
    var row: Dictionary={}
    for item in _rows:
        if int(item["instance_id"])==iid: row=item
    if row.is_empty() or int(row["card_id"])!=int(raw["m_card_id"]) or int(row["level"])!=int(raw["m_level"]): return {"ok":false,"reason":"A6_ROSTER_INSTANCE_MISMATCH"}
    var attrs: Dictionary=_a5_owner.call("ui_attributes",iid)
    var d: Dictionary={"ok":true,"render_ok":false,"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"packet":raw,"attributes":attrs,"generation":_a5_generation,"token":_a5_token,"player_level":int(ctx["m_level"]),"mode":"LOCAL_INSTANCE_DETAIL_READONLY","live_player":false,"gameplay_authorized":false,"master_blocked":14}
    if not attrs.get("ok",false):
        d["reason"]="A6_ATTRIBUTES_UNAVAILABLE";return d
    # Do not display normal art for damaged/protected instances. Source requires other controls/art.
    if bool(raw["m_protected"]) or int(raw["m_NowDamagedState"]) not in [0,1]:
        d["reason"]="A6_DAMAGE_PROTECTION_RENDERER_PENDING";return d
    if not raw["m_slots"].is_empty():
        d["reason"]="A6_EQUIPPED_DETAIL_PENDING";return d
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",d["card_id"])
    var desc: Dictionary=catalog.call("config","CardDesc",d["card_id"])
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary:
        d["reason"]="A6_DETAIL_CONFIG_UNAVAILABLE";return d
    var slots: Array=[]
    for n in range(1,7):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(n),{})
        if rule.is_empty():
            d["reason"]="A6_SLOT_RULE_UNAVAILABLE";return d
        slots.append({"slot":n-1,"source_rule":rule.duplicate(true),"open":int(raw["m_level"])>=int(rule["level_req"]),"equipped":false,"fabao":{}})
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":0,"renderer_qualified":true,"render_ok":true,"reason":"A6_SOURCE_DETAIL_READONLY"},true)
    return d.duplicate(true)
func _instance_request(iid: int) -> void:
    if is_instance_valid(_owned_detail): return
    var d: Dictionary=detail_read(iid)
    _last_route={"ok":false,"instance_id":iid,"reason":d.get("reason","A6_DENIED")}
    if not d.get("render_ok",false): return
    var detail: Control=SourceView.new()
    if not detail.call("configure_instance",d):
        detail.free();_last_route["reason"]="A6_SOURCE_RENDERER_REJECTED";return
    _owned_detail=detail
    (get_node("UICardTabs") as Control).hide()
    add_child(detail)
    detail.connect("return_to_signin",_close_owned_fixture)
    detail.call("setup")
    detail.set_meta("a6_scope","A6_ISOLATED_INSTANCE_DETAIL")
    detail.set_meta("a6_token",_a5_token)
    _last_route={"ok":true,"instance_id":iid,"reason":"A6_SOURCE_DETAIL_READONLY","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
func _cell(row: Dictionary) -> void:
    super._cell(row)
    var cell: Node=_list.get_node_or_null("CardInstance_"+str(int(row["instance_id"])))
    var b: BaseButton=cell.find_child("idSprite",true,false) as BaseButton if is_instance_valid(cell) else null
    if is_instance_valid(b):
        var d: Dictionary=detail_read(int(row["instance_id"]))
        b.tooltip_text="" if d.get("render_ok",false) else "详情所有权或原版显示尚未闭合"
func report() -> Dictionary:
    var d: Dictionary=super.report()
    d["scope"]="A6_ISOLATED_UI_TEST"
    d["owned_detail"]="SOURCE_READONLY_PARTIAL"
    return d
