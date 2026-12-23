extends "res://scripts/original_brain/original_formal_cardtabs_readonly_stage64.gd"
var _a5_owner: RefCounted
var _a5_generation: int=0
var _a5_token: String=""
var _a5_attr_blocked: Array=[]
func set_test_owner(owner: RefCounted) -> void: _a5_owner=owner
func bind_snapshot(_snapshot: Dictionary) -> void:
    # Do not admit any old receipt/fixture into the scoped page.
    refresh_real()
func refresh_real() -> void:
    _close_owned_fixture();_fixture_profile.clear();_rows.clear();_last_route={};_a5_attr_blocked.clear()
    for child in _list.get_children():
        _list.remove_child(child);child.queue_free()
    _status={"ok":false,"reason":"A5_OWNER_UNAVAILABLE"};_a5_generation=0;_a5_token=""
    var snap: Dictionary=_a5_owner.call("roster_read") if _a5_owner!=null else {}
    var head: Dictionary=_a5_owner.call("ui_state") if _a5_owner!=null else {}
    if snap.get("ok",false) and snap.get("token","")==head.get("token","BAD"):
        var catalog: RefCounted=Catalog.new()
        for c in snap["rows"]:
            var iid: int=int(c["m_card_inst_id"])
            var cfg: Dictionary=catalog.call("config","Cards",int(c["m_card_id"]))
            if cfg.is_empty():
                _rows.clear();break
            var attrs: Dictionary=_a5_owner.call("ui_attributes",iid)
            if not attrs.get("ok",false): _a5_attr_blocked.append({"instance_id":iid,"reason":attrs.get("reason","")})
            _rows.append({"instance_id":iid,"card_id":int(c["m_card_id"]),"level":int(c["m_level"]),"config":cfg,"attributes":attrs,"m_NowHp":c["m_NowHp"],"m_NowMaxHp":c["m_NowMaxHp"],"m_protected":c["m_protected"],"m_NowDamagedState":c["m_NowDamagedState"],"weight":source_weight(cfg,int(c["m_level"]))})
        if _rows.size()==snap["rows"].size():
            _status={"ok":true,"reason":"A5_ISOLATED_ROSTER"};_a5_generation=int(snap["generation"]);_a5_token=str(snap["token"])
        else: _rows.clear()
    _rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else a["instance_id"]<b["instance_id"])
    for row in _rows: _cell(row)
    _empty.visible=_rows.is_empty();_empty.text="当前没有可进行此操作的舰娘" if _status.get("ok",false) else ""
    _count.text=str(_rows.size())+"/"+str(head.get("capacity",0)) if _status.get("ok",false) else ""
func _instance_request(iid: int) -> void:
    _last_route={"ok":false,"instance_id":iid,"reason":"A5_DETAIL_OWNER_NOT_CERTIFIED"}
func report() -> Dictionary:
    return {"ok":_status.get("ok",false),"rows":_rows.size(),"scope":"A5_ISOLATED_UI_TEST","generation":_a5_generation,"token":_a5_token,"missing_resources":_missing.duplicate(),"attribute_blocked":_a5_attr_blocked.duplicate(true),"master_blocked":14,"real_player_bound":false,"owned_detail":"BLOCKED"}
