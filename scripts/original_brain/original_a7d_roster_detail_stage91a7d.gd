extends "res://scripts/original_brain/original_a7c_roster_detail_stage91a7c.gd"
const DingyuanView=preload("res://scripts/original_brain/original_a7d_dingyuan_detail_view_stage91a7d.gd")
func detail_read(iid: int) -> Dictionary:
    if OS.get_environment("JN_O11A7D_EXPLICIT_TEST")!="1": return {"ok":false,"reason":"A7D_SCOPE_DENIED"}
    var d: Dictionary=super.detail_read(iid)
    if OS.get_environment("JN_O13_STAGE93D6T5C1A_EXPLICIT_TEST")=="1" and int(d.get("card_id",0))==151102922:
        return _t5c1a_wedding_read(d,iid)
    if OS.get_environment("JN_O13_STAGE93D6T5C1_EXPLICIT_TEST")=="1" and d.get("render_ok",false):
        var r: Dictionary=preload("res://scripts/original_brain/original_carddesc_relation_readonly_stage93d6t5c1.gd").new().call("read",_a5_owner,_a5_generation,_a5_token,iid)
        if r.get("ok",false) and int(r.get("card_id",0))==int(d["card_id"]) and r["rows"].size() in [1,2,3,4]:
            d["t5c1_relation"]=r
        else:
            d["render_ok"]=false;d["reason"]="T5C1_RELATION_CONTEXT_UNAVAILABLE"
    if iid!=902 or not d.get("ok",false) or not d.get("attributes",{}).get("ok",false): return d
    var raw: Dictionary=d["packet"]
    var s7_dy: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if int(raw["m_card_id"])!=151102002 or (not s7_dy and (int(raw["m_NowDamagedState"])!=2 or int(raw["m_bt_level"])!=0 or not raw["m_slots"].is_empty())) or not raw["m_protected"] is bool: return d
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",151102002)
    var desc: Dictionary=catalog.call("config","CardDesc",151102002)
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary: return d
    var _is_s7_dy: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    var dy_st: int = clampi(int(raw.get("m_NowDamagedState",0)),0,3) if _is_s7_dy else 2
    var art: String=StateView.portrait_path(str(cfg["c_icon"]),dy_st)
    if _is_s7_dy and not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): art = StateView.portrait_path(str(cfg["c_icon"]),0)
    if not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")) or not ResourceLoader.exists("res://legacy_res/Cards/huashi/esha.png"): return d
    var slots: Array=[]
    for i in range(6):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(i+1),{})
        if rule.is_empty(): return d
        slots.append({"slot":i,"source_rule":rule.duplicate(true),"open":int(raw["m_level"])>=int(rule["level_req"]),"equipped":false,"fabao":{}})
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":0,"renderer_qualified":true,"render_ok":true,"a7d_qualified":true,"a6a_portrait":art,"reason":"A7D_DINGYUAN_DETAIL_READONLY"},true)
    if OS.get_environment("JN_O13_STAGE93D6T5C1_EXPLICIT_TEST")=="1" and not d.has("t5c1_relation"):
        var r_dy: Dictionary=preload("res://scripts/original_brain/original_carddesc_relation_readonly_stage93d6t5c1.gd").new().call("read",_a5_owner,_a5_generation,_a5_token,iid)
        if r_dy.get("ok",false) and r_dy.get("rows",[]).size() in [1,2,3,4]: d["t5c1_relation"]=r_dy
    return d.duplicate(true)
func _instance_request(iid: int) -> void:
    if OS.get_environment("JN_O13_STAGE93D6T5C1A_EXPLICIT_TEST")=="1" and iid==902:
        var wedding: Dictionary=detail_read(iid)
        if int(wedding.get("card_id",0))==151102922:
            if is_instance_valid(_owned_detail): return
            _last_route={"ok":false,"instance_id":iid,"reason":wedding.get("reason","T5C1A_DENIED")}
            if not wedding.get("render_ok",false): return
            var w: Control=preload("res://scripts/original_brain/original_dingyuan_wedding_detail_stage93d6t5c1a.gd").new()
            if not w.call("configure_instance",wedding):
                w.free();_last_route["reason"]="T5C1A_RENDERER_REJECTED";return
            _owned_detail=w
            get_node("UICardTabs").hide();add_child(w)
            w.connect("return_to_signin",_close_owned_fixture);w.call("setup")
            _last_route={"ok":true,"instance_id":iid,"reason":"T5C1A_WEDDING_DETAIL_READONLY","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
            return
    if _marry93_detail_open(iid): return
    if iid!=902:
        super._instance_request(iid);return
    if is_instance_valid(_owned_detail): return
    var d: Dictionary=detail_read(iid)
    _last_route={"ok":false,"instance_id":iid,"reason":d.get("reason","A7D_DENIED")}
    if not d.get("render_ok",false): return
    var detail: Control=DingyuanView.new()
    if not detail.call("configure_instance",d):
        detail.free();_last_route["reason"]="A7D_RENDERER_REJECTED";return
    _owned_detail=detail
    detail.set_meta("s7_account_owner", _a5_owner)
    detail.set_meta("s7_roster_ref", self)
    (get_node("UICardTabs") as Control).hide();add_child(detail)
    detail.connect("return_to_signin",_close_owned_fixture);detail.call("setup")
    detail.set_meta("a7d_scope","A7D_V13_DINGYUAN_DETAIL")
    _last_route={"ok":true,"instance_id":iid,"reason":"A7D_DINGYUAN_DETAIL_READONLY","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
func report() -> Dictionary:
    var d: Dictionary=super.report();d["scope"]="A7D_ISOLATED_V13_DETAIL";return d


# Stage93B2: original UICardList.idLianGong entry; no alternate player/store.
const Eat93=preload("res://scripts/original_brain/original_eatcard_stage93b2.gd")
var _eat93_page: Control
func _eat93_scope(iid: int) -> bool:
    var s7_live_eat: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if OS.get_environment("JN_O13_STAGE93B2_EXPLICIT_TEST")!="1" or _a5_owner==null or (not s7_live_eat and iid!=905): return false
    var v: Dictionary=_a5_owner.call("account_view")
    return (s7_live_eat or int(v.get("generation",0)) in [100,101]) and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14
func _cell(row: Dictionary) -> void:
    var iid: int=int(row["instance_id"])
    if _evolve93_tab:
        if _evolve93_generic_scope():
            if _a5_owner.call("growth93_d4_spec",iid).get("kind")!="evolve": return
        elif iid!=905: return
    super._cell(row)
    if _evolve93_generic_scope():
        var growth_cell: Node=_list.get_node_or_null("CardInstance_"+str(iid))
        if growth_cell!=null:
            for label_id in ["idName","idDef","idHp"]:
                var growth_label: Label=growth_cell.get_node_or_null(label_id) as Label
                if growth_label!=null: growth_label.add_theme_font_override("font",load("res://legacy_res/UIFont/fzzy.ttf") as Font)
            var growth_name: Label=growth_cell.get_node_or_null("idName") as Label
            if growth_name!=null: growth_name.add_theme_color_override("font_color",Color({"white":"FFFFFF","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}.get(str(row["config"]["color"]),"FFFFFF")))
    if _evolve93_tab:
        _evolve93_row(iid);return
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        var cnode: Control = _list.get_node_or_null("CardInstance_" + str(iid)) as Control
        if cnode != null:
            var port_b: BaseButton = cnode.find_child("idSprite", true, false) as BaseButton
            if port_b != null: port_b.tooltip_text = ""
            # 启用「穿戴」按钮(idBtn2 / 第二个按钮)直接打开该舰娘详情装备页!
            var eq_b: BaseButton = cnode.find_child("idEquip", true, false) as BaseButton
            if eq_b == null: eq_b = cnode.find_child("idBtn2", true, false) as BaseButton
            if eq_b == null:
                for sub_b in cnode.find_children("*", "TextureButton", true, false):
                    if sub_b.name != "idLianGong" and sub_b != port_b and (sub_b as Control).size.x > 70 and (sub_b as Control).size.x < 140:
                        eq_b = sub_b as BaseButton; break
            if eq_b != null:
                eq_b.disabled = false; if eq_b is TextureButton: (eq_b as TextureButton).texture_normal = _tex("UIPlay/btn-3-nor.png"); (eq_b as TextureButton).texture_pressed = _tex("UIPlay/btn-3-sel.png")
                if not eq_b.pressed.is_connected(_instance_request):
                    eq_b.pressed.connect(func(): _open_equip_tab_for_card(iid))
            # 补挂原版「已出航」(used.png) / 「支援」(zhiyuan.png) / 「保护锁」(protected.png)
            var st_v: Dictionary = _a5_owner.call("account_view").get("state", {})
            var use_form: int = -1
            for f_row in st_v.get("forms", []):
                for sl_r in f_row.get("m_slots", []):
                    if int(sl_r.get("m_card_inst_id", 0)) == iid: use_form = int(f_row.get("m_form_idx", -1))
            var is_prot: bool = false
            for c_r in st_v.get("cards", []):
                if int(c_r.get("m_card_inst_id", 0)) == iid: is_prot = bool(c_r.get("m_protected", false)); break
            # 原版 UICardBase.lua:136-152: card_id 倒数第2位 1=订婚(flower_small.png), 2=结婚(ring_small.png)!
            var cid_str: String = str(int(row.get("card_id", 0)))
            if cid_str.length() >= 2 and cnode.get_node_or_null("S7MarryBadge") == null:
                var m_digit: String = cid_str.substr(cid_str.length() - 2, 1)
                var m_rel: String = "UIPlay/Marry/flower_small.png" if m_digit == "1" else ("UIPlay/Marry/ring_small.png" if m_digit == "2" else "")
                if not m_rel.is_empty():
                    var mt_t: Texture2D = _tex(m_rel)
                    if mt_t != null:
                        var ms := TextureRect.new(); ms.name = "S7MarryBadge"; ms.texture = mt_t
                        # 对齐 UICardBase.xml idDingHun/idJieHun (头像左下/右下外角)
                        ms.scale = Vector2(0.9, 0.9); ms.z_index = 16; ms.mouse_filter = Control.MOUSE_FILTER_IGNORE
                        if port_b != null:
                            ms.position = Vector2(-5, -8); port_b.add_child(ms)
                        else:
                            ms.position = Vector2(20, 4); cnode.add_child(ms)
            if is_prot and cnode.get_node_or_null("S7ProtBadge") == null:
                var pt_t: Texture2D = _tex("UIPlay/CardList/protected.png")
                if pt_t != null:
                    var ps := TextureRect.new(); ps.name = "S7ProtBadge"; ps.texture = pt_t; ps.position = Vector2(640.0 - 114.0 - pt_t.get_width(), 128.0 - 105.0 - pt_t.get_height() * 0.5); ps.mouse_filter = Control.MOUSE_FILTER_IGNORE; cnode.add_child(ps)
            if use_form == 0 and cnode.get_node_or_null("S7UsedBadge") == null:
                var ut_t: Texture2D = _tex("UIPlay/CardList/used.png")
                if ut_t != null:
                    var us := TextureRect.new(); us.name = "S7UsedBadge"; us.texture = ut_t; us.position = Vector2(640.0 - 38.0 - ut_t.get_width(), 128.0 - 105.0 - ut_t.get_height() * 0.5); us.mouse_filter = Control.MOUSE_FILTER_IGNORE; cnode.add_child(us)
            elif use_form == 8 and cnode.get_node_or_null("S7ZhiYuanBadge") == null:
                var zt_t: Texture2D = _tex("UIPlay/FormMain/zhiyuan.png")
                if zt_t != null:
                    var zs := TextureRect.new(); zs.name = "S7ZhiYuanBadge"; zs.texture = zt_t; zs.position = Vector2(145.0 - zt_t.get_width(), 128.0 - 33.0 - zt_t.get_height() * 0.5); zs.z_index = 15; zs.mouse_filter = Control.MOUSE_FILTER_IGNORE; cnode.add_child(zs)
    if not _eat93_scope(iid) or int(row.get("m_NowDamagedState",3))==3: return
    var cell: Node=_list.get_node_or_null("CardInstance_"+str(iid))
    if cell==null: return
    var b: TextureButton=cell.get_node_or_null("idLianGong") as TextureButton
    if b==null: return
    for c in b.pressed.get_connections(): b.pressed.disconnect(c["callable"])
    b.texture_normal=_tex("UIPlay/btn-3-nor.png");b.texture_pressed=_tex("UIPlay/btn-3-sel.png")
    b.disabled=false;b.pressed.connect(func(): _eat93_open(iid))
func _eat93_open(iid: int) -> void:
    if not _eat93_scope(iid) or is_instance_valid(_eat93_page) or is_instance_valid(_owned_detail): return
    var p: Control=Eat93.new()
    add_child(p);p.z_index=20
    if not p.call("bind_growth",_a5_owner,iid):
        remove_child(p);p.queue_free();return
    _eat93_page=p
    get_node("UICardTabs").hide()
    p.connect("close_requested",_eat93_close)
func _eat93_close() -> void:
    if is_instance_valid(_eat93_page):
        remove_child(_eat93_page);_eat93_page.queue_free();_eat93_page=null
    refresh_real()

# Stage93C2 scoped second tab; other source recipes are not admitted yet.
const EvolvePage93=preload("res://scripts/original_brain/original_card_evolve_stage93c2.gd")
var _evolve93_tab: bool=false
var _evolve93_page: Control
func _evolve93_generic_scope() -> bool:
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1" and _a5_owner!=null: return true
    if OS.get_environment("JN_O13_STAGE93D6A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D4_EXPLICIT_TEST")!="1" or _a5_owner==null: return false
    var h: Dictionary=_a5_owner.call("account_view")
    return int(h.get("generation",0))>=159 and int(h.get("generation",0))<256 and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14
func _evolve93_scope() -> bool:
    if OS.get_environment("JN_O13_STAGE93C2_EXPLICIT_TEST")!="1" or _a5_owner==null: return false
    var v: Dictionary=_a5_owner.call("account_view")
    var generation: int=int(v.get("generation",0))
    if _evolve93_generic_scope(): return true
    return (generation in [102,103] or (OS.get_environment("JN_O13_STAGE93C3_EXPLICIT_TEST")=="1" and generation>=104 and generation<=119) or (OS.get_environment("JN_O13_STAGE93D1_EXPLICIT_TEST")=="1" and generation>=121 and generation<=139) or (OS.get_environment("JN_O13_STAGE93D2_EXPLICIT_TEST")=="1" and generation>=141 and generation<=159)) and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14
var _s8_card_tab: int = 1 # 1=舰娘, 2=突破, 3=核心, 4=出售
var _s8_sell_draft: Array = []

func _s8_refresh_extra_tab() -> void:
    var cs = preload("res://scripts/original_brain/mainline_card_core_sell_stage8b.gd")
    if _s8_card_tab == 3:
        cs.render_core_tab(self, _list, _count, _a5_owner, func(): _s8_refresh_extra_tab())
    elif _s8_card_tab == 4:
        cs.render_sell_tab(self, _list, _count, _a5_owner, _s8_sell_draft, func(): _s8_refresh_extra_tab())

func _tab_request(page: int) -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1" and page in [1,2,3,4]:
        if is_instance_valid(_evolve93_page) or is_instance_valid(_eat93_page) or is_instance_valid(_owned_detail): return
        _s8_card_tab = page
        var old_fb: Node = get_node_or_null("S8SellFooterBar")
        if old_fb != null: old_fb.queue_free()
        if page in [3, 4]:
            _evolve93_tab = false
            for ti in range(1, 5):
                var tb: TextureButton = find_child("idPage" + str(ti), true, false) as TextureButton
                if tb != null: tb.texture_normal = _tex("UIPlay/tab-sel.png" if ti == page else "UIPlay/tab-nor.png")
            _s8_refresh_extra_tab()
            return
        for ti in range(3, 5):
            var tb2: TextureButton = find_child("idPage" + str(ti), true, false) as TextureButton
            if tb2 != null: tb2.texture_normal = _tex("UIPlay/tab-nor.png")
    if not _evolve93_scope() or page not in [1,2]:
        super._tab_request(page);return
    if is_instance_valid(_evolve93_page) or is_instance_valid(_eat93_page) or is_instance_valid(_owned_detail): return
    _evolve93_tab=page==2
    refresh_real()
    _evolve93_tabs()
func _evolve93_tabs() -> void:
    for i in [1,2]:
        var b: TextureButton=find_child("idPage"+str(i),true,false) as TextureButton
        if b!=null: b.texture_normal=_tex("UIPlay/tab-sel.png" if (_evolve93_tab and i==2) or (not _evolve93_tab and i==1) else "UIPlay/tab-nor.png")
    if _evolve93_tab: _count.text=str(_list.get_child_count())+"/"+str(_a5_owner.call("ui_state").get("capacity",0))
func _evolve93_row(iid: int) -> void:
    var n: Control=_list.get_node_or_null("CardInstance_"+str(iid)) as Control
    if n==null: return
    for key in ["idLianGong","idChuanDai"]:
        var child: Node=n.get_node_or_null(key)
        if child!=null: n.remove_child(child);child.queue_free()
    var v: Dictionary=_a5_owner.call("account_view")
    var b: TextureButton=n.get_node("idSprite") as TextureButton
    for c in b.pressed.get_connections(): b.pressed.disconnect(c["callable"])
    var generic_route: bool=_evolve93_generic_scope()
    var source_spec: Dictionary=_a5_owner.call("growth93_d4_spec",iid) if generic_route else {}
    b.disabled=source_spec.get("kind")!="evolve" if generic_route else int(v["generation"])!=102 and _a5_owner.call("evolve93_c3_spec",int(v["generation"])).is_empty()
    b.tooltip_text="" if not b.disabled else "后续配方尚未接线"
    b.pressed.connect(func(): _evolve93_open(iid))
    if not b.disabled:
        var can_upgrade: bool=true
        if generic_route:
            can_upgrade=false
            for material in v["state"]["cards"]:
                var mid: int=int(material["m_card_inst_id"])
                if mid==iid or int(material["m_card_id"])!=int(source_spec["material_cfg"]): continue
                var packet: Dictionary={"m_forms":[],"m_main_card_inst_id":iid,"m_make_item":{"m_card_inst_id":[mid,iid],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":int(source_spec["recipe_id"])}}
                if not _a5_owner.call("growth93_d4_quote",packet,int(v["generation"]),str(v["token"])).is_empty():
                    can_upgrade=true;break
        _label(n,"idUpgradeNotEnough","可突破" if can_upgrade else "材料不足",Vector2(440,65),Vector2(200,36),22,"00FF00" if can_upgrade else "FF0000","UIFont/fzzy.ttf",true)
        var tap:=Button.new();tap.name="idRowTap";tap.flat=true;tap.size=Vector2(640,128);tap.focus_mode=Control.FOCUS_NONE
        for style in ["normal","hover","pressed","disabled","focus"]: tap.add_theme_stylebox_override(style,StyleBoxEmpty.new())
        n.add_child(tap);tap.pressed.connect(func(): _evolve93_open(iid))
func _evolve93_open(iid: int) -> void:
    if not _evolve93_scope() or is_instance_valid(_evolve93_page): return
    if _evolve93_generic_scope():
        if _a5_owner.call("growth93_d4_spec",iid).get("kind")!="evolve": return
    elif iid!=905: return
    var p: Control=EvolvePage93.new();add_child(p);p.z_index=20
    if not p.call("bind_evolve",_a5_owner,iid):
        remove_child(p);p.queue_free();return
    _evolve93_page=p;get_node("UICardTabs").hide();p.connect("close_requested",_evolve93_close)
func _evolve93_close() -> void:
    if is_instance_valid(_evolve93_page):
        remove_child(_evolve93_page);_evolve93_page.queue_free();_evolve93_page=null
    refresh_real();_evolve93_tabs()

# Stage93D6B: detail owns marriage entry, never the breakthrough tab.
const MarryDetail93=preload("res://scripts/original_brain/original_growth_marriage_detail_stage93d6b.gd")
const MarryPage93=preload("res://scripts/original_brain/original_card_marry_stage93d6b.gd")
var _marry93_page: Control
func _marry93_detail_open(iid: int) -> bool:
    if OS.get_environment("JN_O13_STAGE93D6B_EXPLICIT_TEST")!="1" or not _evolve93_generic_scope() or is_instance_valid(_owned_detail): return false
    var d: Dictionary=detail_read(iid)
    if not d.get("render_ok",false) or not d.get("a6a_qualified",false): return false
    var detail: Control=MarryDetail93.new()
    if not detail.call("configure_instance",d):
        detail.free();return false
    _owned_detail=detail
    get_node("UICardTabs").hide();add_child(detail)
    detail.connect("return_to_signin",_close_owned_fixture)
    detail.connect("marriage_requested",_marry93_open.bind(iid));detail.call("setup")
    _last_route={"ok":true,"instance_id":iid,"reason":"93D6B_SOURCE_DETAIL","generation":_a5_generation,"token":_a5_token,"live_player":false,"gameplay_authorized":false}
    return true
func _marry93_open(iid: int) -> void:
    if is_instance_valid(_marry93_page) or not is_instance_valid(_owned_detail): return
    var p: Control=MarryPage93.new();add_child(p);p.z_index=2000
    if not p.call("bind_marry",_a5_owner,iid):
        remove_child(p);p.queue_free();return
    _marry93_page=p;_owned_detail.call("set_marriage_modal",true)
    p.connect("marriage_closed",_marry93_close.bind(iid))
func _marry93_close(published: bool,iid: int) -> void:
    if is_instance_valid(_marry93_page):
        remove_child(_marry93_page);_marry93_page.queue_free();_marry93_page=null
    if is_instance_valid(_owned_detail): _owned_detail.call("set_marriage_modal",false)
    if published:
        refresh_real();_instance_request(iid)

# The existing detail_read owner has already verified roster token, packet and attributes.
func _t5c1a_wedding_read(d: Dictionary,iid: int) -> Dictionary:
    d["render_ok"]=false;d["reason"]="T5C1A_WEDDING_CONTEXT_DENIED"
    if not d.get("ok",false) or not d.get("attributes",{}).get("ok",false) or iid!=902 or _a5_generation!=286 or _a5_owner==null: return d
    var raw: Dictionary=d["packet"]
    if int(raw["m_card_id"])!=151102922 or int(raw["m_NowDamagedState"])!=2 or int(raw["m_bt_level"])!=0 or not raw["m_protected"] is bool or not raw["m_slots"].is_empty(): return d
    var catalog: RefCounted=Catalog.new()
    var cfg: Dictionary=catalog.call("config","Cards",151102922)
    var desc: Dictionary=catalog.call("config","CardDesc",151102922)
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary or str(cfg.get("c_icon"))!="151102002": return d
    var _is_s7_dy: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    var dy_st: int = clampi(int(raw.get("m_NowDamagedState",0)),0,3) if _is_s7_dy else 2
    var art: String=StateView.portrait_path(str(cfg["c_icon"]),dy_st)
    if _is_s7_dy and not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): art = StateView.portrait_path(str(cfg["c_icon"]),0)
    if not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return d
    var slots: Array=[]
    for i in range(6):
        var rule: Dictionary=desc["slotList"].get("$n:"+str(i+1),{})
        if rule.is_empty(): return d
        slots.append({"slot":i,"source_rule":rule.duplicate(true),"open":int(raw["m_level"])>=int(rule["level_req"]),"equipped":false,"fabao":{}})
    var r: Dictionary=preload("res://scripts/original_brain/original_carddesc_relation_readonly_stage93d6t5c1.gd").new().call("read",_a5_owner,_a5_generation,_a5_token,iid)
    if not r.get("ok",false) or int(r.get("card_id",0))!=151102922 or r["rows"].size()!=4: return d
    d.merge({"config":cfg,"desc":desc,"slots":slots,"equipped_count":0,"renderer_qualified":true,"render_ok":true,"a6a_portrait":art,"t5c1a_qualified":true,"t5c1_relation":r,"reason":"T5C1A_WEDDING_DETAIL_READONLY"},true)
    return d.duplicate(true)


func _open_equip_tab_for_card(iid: int) -> void:
    # 严格对齐 SCCardList.lua:40 (打开穿戴界面):
    # 若该舰娘在编队中 -> 直接进入正式 FormMain 并选中该舰娘(6个装备槽全部可真实穿戴/替换/拖拽/卸下!);
    # 若未上阵 -> 进入装备总列表/详情装备页!
    var st_w: Dictionary = _a5_owner.call("account_view").get("state", {}) if _a5_owner != null else {}
    var in_form: bool = false
    for f_w in st_w.get("forms", []):
        for sl_w in f_w.get("m_slots", []):
            if int(sl_w.get("m_card_inst_id", 0)) == iid: in_form = true
    var host_m: Node = get_tree().current_scene
    if in_form and host_m != null and host_m.has_method("_open_a10x_formmain"):
        close_requested.emit()
        host_m.call_deferred("_open_a10x_formmain")
        return
    if host_m != null and host_m.has_method("_open_a11f_fabaotabs"):
        close_requested.emit()
        host_m.call_deferred("_open_a11f_fabaotabs")
        return
    _instance_request(iid)
