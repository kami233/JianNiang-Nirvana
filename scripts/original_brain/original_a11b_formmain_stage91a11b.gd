extends "res://scripts/original_brain/original_a11_formmain_stage91a11.gd"
var _member_page: Control
var _t5b4_direct: bool=false
var _t5b4_previous: int=-1
var _t5b1_growth_page: Control
var _t5b2_eat_page: Control
var _t5b3b_evolve_page: Control
var _t5c_research: Control
var _t5c_route: Dictionary={}
const T5B1Growth=preload("res://scripts/original_brain/original_formmain_magic_navigation_stage93d6t5b1.gd")
func bind_a11_account(account: RefCounted) -> bool:
    if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a11b_member_ui_account_stage91a11b.gd"): return false
    _account=account;return _refresh_account(-1)
func _refresh_account(selected: int) -> bool:
    var v: Dictionary=_account.call("account_view")
    var found: bool=false
    for form in v.get("state",{}).get("forms",[]):
        for sl in form["m_slots"]:
            if int(sl["m_card_inst_id"])==selected: found=true
    return super._refresh_account(selected if found else -1)
func _open_queue() -> void:
    if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")!="1" or not _can_equip() or _queue_busy or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal): return
    _gesture_cleanup();_queue_form_id=0
    var q: Control=preload("res://scripts/original_brain/original_a11b_selectform_stage91a11b.gd").new()
    var iid: int=int(_cards[_selected]["iid"]) if _selected>=0 else -1
    var anchor: Control=_node(_panel,"idSelectSpr",Vector2(0,204.5),Vector2(640,647));anchor.z_index=112;anchor.add_child(q)
    if not q.call("bind_account",_account,iid):
        _panel.remove_child(anchor);anchor.queue_free();return
    q.connect("member_requested",_open_members);_queue=q;q.position=Vector2(640,50)
    var up: Control=_node(_panel,"idSelectUp",Vector2(0,34),Vector2(640,260));up.z_index=1
    _image(up,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var title: TextureRect=_image(up,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
    _label(title,"idTitleLabel","队 列",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    (_panel.get_node("idListBtn") as Control).hide();q.connect("form_changed",_queue_header);_queue_header(_queue_form_id)
    _queue_busy=true;queue_opened.emit(q)
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",-640.0,0.2);t.tween_property(_cover,"position:x",-640.0,0.2);t.tween_property(q,"position:x",0.0,0.2)
    await t.finished
    _queue_busy=false;q.call("set_input_ready",true)
func _open_members(slot: int) -> void:
    if _queue_busy or not is_instance_valid(_queue) or is_instance_valid(_member_page): return
    var support: bool=_queue.call("is_support")
    if support and not _account.call("support93_ui_scope") and not _account.call("b4d_ui_scope"): return
    var v: Control=preload("res://scripts/original_brain/original_a11b_cardlist_stage91a11b.gd").new()
    add_child(v)
    if not v.call("bind_members",_account,slot,8 if support else 0):
        remove_child(v);v.queue_free();return
    _member_page=v;_queue.call("set_input_ready",false);_panel.hide()
    v.connect("member_closed",_close_members)
func _close_members(committed: bool) -> void:
    if not is_instance_valid(_member_page): return
    var v: Control=_member_page;_member_page=null;remove_child(v);v.queue_free();_panel.show()
    if _t5b4_direct:
        _t5b4_direct=false
        if not _refresh_account(_t5b4_previous): push_error("T5B4_RETURN_REFRESH_FAILED")
        return
    if committed and not _queue.call("refresh_members"):
        push_error("A11B_QUEUE_REFRESH_FAILED");return
    _queue.call("set_input_ready",true)
func _back_or_close() -> void:
    if is_instance_valid(_t5c_research):
        if is_instance_valid(_t5c_research.get("child_detail")):
            _t5c_research.call("_close_child_detail")
        else: _t5c_close_research(_t5c_research)
        return
    if is_instance_valid(_t5b3b_evolve_page):
        if _t5b3b_evolve_page.has_method("marriage_report93"):
            if _t5b3b_evolve_page.call("marriage_report93")["intent"].is_empty(): _t5b3b_close(_t5b3b_evolve_page,902)
        elif _t5b3b_evolve_page.call("evolve_report93")["request"].is_empty(): _t5b3b_close(_t5b3b_evolve_page,902)
        return
    if is_instance_valid(_t5b2_eat_page):
        _t5b2_eat_page.call("t5b2_close");return
    if is_instance_valid(_t5b1_growth_page):
        _t5b1_growth_page.call("close93");return
    if is_instance_valid(_member_page): _close_members(false);return
    super._back_or_close()
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A11B_MEMBER_FORMMAIN";return r

func _open_wearing_candidates(slot: int) -> bool:
    if OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1": return super._open_wearing_candidates(slot)
    if not _can_equip() or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or not _panel.is_visible_in_tree() or wearing_route_preview(slot)!="WEARING_LIST": return false
    _gesture_cleanup()
    var v: Control=preload("res://scripts/original_brain/original_a12a_wearing_stage91a12a.gd").new()
    add_child(v)
    if not v.call("configure",self,slot):
        remove_child(v);v.queue_free();return false
    v.set_meta("a10c_token",_bound["token"]);v.set_meta("a10c_generation",int(_bound["generation"]))
    _wearing_page=v;_wearing_panel_was_visible=_panel.visible;_panel.hide();return true
func refresh_after_enhance(v: Control) -> bool:
    if OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1" or not is_instance_valid(v) or v!=_wearing_page: return false
    var selected: int=int(_wearing_card()["iid"])
    var slot: int=int(v.get("target_slot"))
    _close_wearing_candidates(v)
    if not _refresh_account(selected): return false
    return _open_wearing_candidates(slot)

# T5B: bind the existing formal decoration to the full catalog and current account head.
var _relation_power93: Dictionary={}
func _rebuild() -> void:
    super._rebuild()
    _relation_power93={}
    if _account==null or not _can_equip() or _selected<0 or _selected>=_cards.size(): return
    var iid: int=int(_cards[_selected]["iid"])
    var reader: RefCounted=preload("res://scripts/original_brain/original_formmain_relation_power_stage93d6t5b.gd").new()
    var view: Dictionary=reader.call("read",_account,int(_bound["generation"]),str(_bound["token"]),iid)
    if view.is_empty(): return
    _relation_power93=view
    var rows: Array=view["relations"]
    for i in range(4):
        var r: Dictionary=rows[i] if i<rows.size() else {}
        var point:=Vector2(42+120*(i%2),617 if i<2 else 653)
        var label: Label=_label(_cover,"idJiban"+str(i+1),"["+str(r["name"])+"]" if not r.is_empty() else "",point,25,"ffd15f" if r.get("second",false) else "afafaf",Vector2(0,0.5))
        label.set_meta("source_group",r.get("group",""))
    _label(_cover,"idZhandouli",str(view["power"]),Vector2(533,657),35,"ffeba3")
    # XML x=285, width=230, h=188; runtime Lua reanchors after rich layout.
    # Source screenshot aligns the first line with idJiban1. The Godot font
    # metric is used to map its center to top-left; Cocos line metrics not certified.
    for i in range(view["equipment"].size()):
        _t5b1_equipment_rich(view["equipment"][i],i)
    _t5b1_bind_magic_entry(iid,int(view["card_id"]))
    _t5b2_bind_entry(iid)
    _t5b3b_bind_entry(iid)
    _t5b4_bind_entry()

    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        for add_n in find_children("idAdd", "TextureRect", true, false):
            var tr_a: TextureRect = add_n as TextureRect
            var par_a: Control = tr_a.get_parent() as Control
            if par_a == null or par_a.global_position.y > 220.0: continue
            if par_a.get_node_or_null("S8TopPlusSlotBtn") != null: continue
            var tw_a: Tween = tr_a.create_tween().set_loops()
            tw_a.tween_property(tr_a, "modulate:a", 0.25, 0.9); tw_a.tween_property(tr_a, "modulate:a", 1.0, 0.9)
            var hit_a := Button.new(); hit_a.name = "S8TopPlusSlotBtn"; hit_a.flat = true; hit_a.size = par_a.size; hit_a.focus_mode = Control.FOCUS_NONE
            hit_a.pressed.connect(func(): _t5b4_open())
            par_a.add_child(hit_a)

func _t5b1_equipment_rich(eq: Dictionary,i: int) -> void:
    var rich:=RichTextLabel.new();rich.name="idZhuangbei"+str(i+1)
    var interactive: bool=_account!=null and _account.call("b4d_ui_read_scope") and OS.get_environment("JN_O13_STAGE93D6T5C_EXPLICIT_TEST")=="1"
    rich.mouse_filter=Control.MOUSE_FILTER_PASS if interactive else Control.MOUSE_FILTER_IGNORE;rich.scroll_active=false
    rich.fit_content=false;rich.bbcode_enabled=false
    rich.add_theme_font_size_override("normal_font_size",25)
    rich.add_theme_color_override("default_color",Color("ffd15f" if eq["active"] else "afafaf"))
    rich.add_theme_constant_override("line_separation",15)
    var font: Font=load("res://legacy_res/UIFont/fzzy.ttf") as Font
    if font==null:
        if not _missing.has("UIFont/fzzy.ttf"): _missing.append("UIFont/fzzy.ttf")
        return
    rich.add_theme_font_override("normal_font",font)
    rich.size=Vector2(230,188);rich.position=Vector2(285,617-font.get_height(25)*0.5)
    _cover.add_child(rich)
    var parts: Array=eq["parts"]
    for n in range(parts.size()):
        var part: Dictionary=parts[n];var text_: String=str(part["text"])
        rich.add_text("•")
        var route: String=str(part["route"])
        if not route.is_empty(): rich.push_underline()
        var clickable: bool=interactive and route.begins_with("CREATE_")
        if clickable: rich.push_meta("relation_link:"+str(n))
        rich.add_text(" "+text_+" ")
        if clickable: rich.pop()
        if not route.is_empty(): rich.pop()
        if (n+1)%2==0 or text_.to_utf8_buffer().size()>25: rich.add_text("\n")
    rich.set_meta("source_link",eq["source"]);rich.set_meta("source_parts",parts.duplicate(true))
    rich.set_meta("source_first_line_center_y",617.0);rich.set_meta("navigation_ready",interactive and i==0)
    rich.visible=i==0
    if interactive and i==0:
        # Keep the existing text origin and width; do not leave a full 188px invisible hit region.
        rich.fit_content=true
        rich.size.y=maxf(font.get_height(25),float(rich.get_content_height()))
        rich.meta_clicked.connect(_t5c_link_clicked.bind(rich,i,int(_relation_power93["iid"]),int(_relation_power93["generation"]),str(_relation_power93["token"])))

func _t5b1_magic_allowed(iid: int,cid: int) -> bool:
    if OS.get_environment("JN_O13_STAGE93D6T5B1_EXPLICIT_TEST")!="1" or not _can_equip() or not _account.call("support93_ui_read_scope"): return false
    var h: Dictionary=_account.call("account_view")
    if h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14 or int(h.get("generation",0)) not in [205,212] and not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BRANCH9_LIVE")=="1"): return false
    if iid<=0 or floori(float(cid)/1000000.0) not in [148,158]: return false
    return preload("res://scripts/original_brain/original_hatch_stage93d6m.gd").C93_RECIPES.has(str(cid))

func _t5b1_bind_magic_entry(iid: int,cid: int) -> void:
    if not _t5b1_magic_allowed(iid,cid): return
    for id in ["idLianGong","idTupo"]:
        var btn: TextureButton=_cover.get_node_or_null(id) as TextureButton
        if btn==null: continue
        for link in btn.pressed.get_connections():
            btn.pressed.disconnect(link["callable"])
        btn.texture_normal=_tex("UIPlay/btn-1-nor.png");btn.texture_pressed=_tex("UIPlay/btn-1-sel.png");btn.texture_disabled=_tex("UIPlay/btn-1-dis.png")
        btn.pressed.connect(_t5b1_open_magic.bind(iid,cid));btn.disabled=false
        btn.set_meta("source_route","PeiYang");btn.set_meta("entry_read_only",true)
        if id=="idTupo": (btn.get_node("idText") as Label).text="培 养"

func _t5b1_open_magic(iid: int,cid: int) -> void:
    if is_instance_valid(_t5b1_growth_page) or is_instance_valid(_member_page) or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or not _panel.is_visible_in_tree() or not _t5b1_magic_allowed(iid,cid): return
    if int(_cards[_selected]["iid"])!=iid: return
    var h: Dictionary=_account.call("account_view");var raw: Dictionary={}
    for c in h["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: raw=c;break
    if raw.is_empty() or int(raw["m_card_id"])!=cid or int(raw["m_NowDamagedState"])==3: return
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for r in h["state"]["packet_context"][domain]["m_cards"]:
            if int(r["m_card_inst_id"])==iid: return
    var v: Control=T5B1Growth.new();add_child(v);v.z_index=2000
    if not v.call("bind_hatch",_account,int(OS.get_environment("JN_O13_STAGE93D6M_NOW"))):
        remove_child(v);v.queue_free();return
    v.call("switch_cultivation93",true);v.call("c93_select",iid)
    var report_: Dictionary=v.get("cultivation_report93")
    if int(report_.get("selected",0))!=iid or int(report_.get("config",0))!=cid or not v.call("hatch_report93")["missing"].is_empty():
        remove_child(v);v.queue_free();return
    _gesture_cleanup();_t5b1_growth_page=v;_panel.hide()
    v.connect("close_requested",_t5b1_close_magic.bind(v,iid))

func _t5b1_close_magic(v: Control,iid: int) -> void:
    if not is_instance_valid(v) or v!=_t5b1_growth_page: return
    _t5b1_growth_page=null;remove_child(v);v.queue_free();_panel.show()
    if not _refresh_account(iid): push_error("T5B1_RETURN_REFRESH_FAILED")

func relation_power_report93() -> Dictionary:
    return _relation_power93.duplicate(true)

func _t5b2_bind_entry(iid: int) -> void:
    if not _account.has_method("t5b2_entry") or not _account.call("t5b2_entry",iid): return
    var btn: TextureButton=_cover.get_node_or_null("idLianGong") as TextureButton
    if btn==null: return
    for link in btn.pressed.get_connections(): btn.pressed.disconnect(link["callable"])
    btn.texture_normal=_tex("UIPlay/btn-1-nor.png");btn.texture_pressed=_tex("UIPlay/btn-1-sel.png");btn.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    btn.pressed.connect(_t5b2_open.bind(iid));btn.disabled=false;btn.set_meta("source_route","EatCard")
func _t5b2_open(iid: int) -> void:
    if is_instance_valid(_t5b2_eat_page) or is_instance_valid(_t5b1_growth_page) or is_instance_valid(_member_page) or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or not _panel.is_visible_in_tree() or not _can_equip() or not _account.call("t5b2_entry",iid): return
    if int(_cards[_selected]["iid"])!=iid: return
    var v: Control=preload("res://scripts/original_brain/original_eatcard_stage93b2.gd").new();add_child(v);v.z_index=2000
    if not v.call("bind_t5b2",_account,iid):
        remove_child(v);v.queue_free();return
    _gesture_cleanup();_t5b2_eat_page=v;_panel.hide();v.connect("close_requested",_t5b2_close.bind(v,iid))
func _t5b2_close(v: Control,iid: int) -> void:
    if not is_instance_valid(v) or v!=_t5b2_eat_page: return
    _t5b2_eat_page=null;remove_child(v);v.queue_free();_panel.show()
    if not _refresh_account(iid): push_error("T5B2_RETURN_REFRESH_FAILED")

func _t5b3b_bind_entry(iid: int) -> void:
    if not _account.call("t5b3b_entry",iid): return
    var btn: TextureButton=_cover.get_node_or_null("idTupo") as TextureButton
    if btn==null: return
    for link in btn.pressed.get_connections(): btn.pressed.disconnect(link["callable"])
    btn.texture_normal=_tex("UIPlay/btn-1-nor.png");btn.texture_pressed=_tex("UIPlay/btn-1-sel.png");btn.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    var spec: Dictionary=_account.call("growth93_d4_spec",iid)
    var kind: String=str(spec.get("kind",""))
    var is_marry: bool=kind in ["engagement","wedding"]
    var label: Label=btn.get_node("idText") as Label
    label.text="订 婚" if kind=="engagement" else ("结 婚" if kind=="wedding" else "突 破")
    btn.disabled=false;btn.set_meta("source_route","CardMarry" if is_marry else "CardUpgrade");btn.pressed.connect(_t5b3b_open.bind(iid))
func _t5b3b_open(iid: int) -> void:
    if is_instance_valid(_t5b3b_evolve_page) or is_instance_valid(_t5b2_eat_page) or is_instance_valid(_t5b1_growth_page) or is_instance_valid(_member_page) or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or not _panel.is_visible_in_tree() or not _can_equip() or not _account.call("t5b3b_entry",iid): return
    if int(_cards[_selected]["iid"])!=iid: return
    var spec: Dictionary=_account.call("growth93_d4_spec",iid)
    var is_marry: bool=spec.get("kind") in ["engagement","wedding"]
    var v: Control=(preload("res://scripts/original_brain/original_card_marry_stage93d6b.gd").new() if is_marry else preload("res://scripts/original_brain/original_card_evolve_stage93c2.gd").new()) as Control
    add_child(v);v.z_index=2000
    if not v.call("bind_marry" if is_marry else "bind_evolve",_account,iid):
        remove_child(v);v.queue_free();return
    _gesture_cleanup();_t5b3b_evolve_page=v;_panel.hide()
    if is_marry: v.connect("marriage_closed",_t5b3c_marry_close.bind(v,iid))
    else: v.connect("close_requested",_t5b3b_close.bind(v,iid))
func _t5b3b_close(v: Control,iid: int) -> void:
    if not is_instance_valid(v) or v!=_t5b3b_evolve_page: return
    _t5b3b_evolve_page=null;remove_child(v);v.queue_free();_panel.show()
    if not _refresh_account(iid): push_error("T5B3B_RETURN_REFRESH_FAILED")

func _t5b3c_marry_close(_published: bool,v: Control,iid: int) -> void:
    _t5b3b_close(v,iid)

func _t5b4_bind_entry() -> void:
    if not _account.call("t5b4_member_entry") and not _account.call("b4d_ui_scope"): return
    var btn: TextureButton=_cover.get_node_or_null("idBtnForm") as TextureButton
    if btn==null: return
    for link in btn.pressed.get_connections(): btn.pressed.disconnect(link["callable"])
    btn.texture_normal=_tex("UIPlay/btn-1-nor.png");btn.texture_pressed=_tex("UIPlay/btn-1-sel.png");btn.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    btn.pressed.connect(_t5b4_open);btn.disabled=false;btn.set_meta("source_route","OpenCardList")
func _t5b4_open() -> void:
    if not _can_equip() or (not _account.call("t5b4_member_entry") and not _account.call("b4d_ui_scope")) or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or is_instance_valid(_member_page) or is_instance_valid(_t5b3b_evolve_page) or is_instance_valid(_t5b2_eat_page) or is_instance_valid(_t5b1_growth_page): return
    var v: Control=preload("res://scripts/original_brain/original_a11b_cardlist_stage91a11b.gd").new();add_child(v)
    if not v.call("bind_members",_account,-1,0):
        remove_child(v);v.queue_free();return
    _gesture_cleanup();_t5b4_previous=int(_cards[_selected]["iid"]);_t5b4_direct=true;_member_page=v;_panel.hide()
    v.connect("member_closed",_close_members)

# T5C: source CREATE token dispatch, reuse native FabaoCreate preview. No receipt or mutation.
func _t5c_link_clicked(meta: Variant,rich: RichTextLabel,row: int,iid: int,gen: int,token: String) -> void:
    if OS.get_environment("JN_O13_STAGE93D6T5C_EXPLICIT_TEST")!="1" or not _can_equip() or not _account.call("b4d_ui_read_scope"): return
    if not is_instance_valid(rich) or rich.is_queued_for_deletion() or not rich.is_visible_in_tree() or not _panel.is_visible_in_tree(): return
    if is_instance_valid(_t5c_research) or is_instance_valid(_queue) or is_instance_valid(_member_page) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or is_instance_valid(_t5b1_growth_page) or is_instance_valid(_t5b2_eat_page) or is_instance_valid(_t5b3b_evolve_page): return
    if int(_bound.get("generation",0))!=gen or str(_bound.get("token",""))!=token or int(_cards[_selected]["iid"])!=iid: return
    var fresh: Dictionary=preload("res://scripts/original_brain/original_formmain_relation_power_stage93d6t5b.gd").new().call("read",_account,gen,token,iid)
    if fresh.is_empty() or row!=0 or row>=fresh["equipment"].size(): return
    var eq: Dictionary=fresh["equipment"][row]
    if eq["source"]!=rich.get_meta("source_link","") or eq["parts"]!=rich.get_meta("source_parts",[]): return
    var key: String=str(meta)
    if not key.begins_with("relation_link:"): return
    var suffix: String=key.substr(14)
    if not suffix.is_valid_int() or str(int(suffix))!=suffix: return
    var ordinal: int=int(suffix)
    if ordinal<0 or ordinal>=eq["parts"].size(): return
    var route: String=str(eq["parts"][ordinal]["route"])
    if not route.begins_with("CREATE_"): return
    var target_text: String=route.substr(7)
    if not target_text.is_valid_int() or str(int(target_text))!=target_text: return
    var target: int=int(target_text)
    for other in get_tree().root.find_children("NativePage_FabaoCreate_*","Control",true,false):
        if not other.is_queued_for_deletion(): return
    var v: Control=preload("res://scripts/original_brain/original_high_research_instances_stage85da.gd").new()
    add_child(v)
    if not v.call("configure_high_preview",target,{},false,false,-1):
        remove_child(v);v.queue_free();return
    _gesture_cleanup();_t5c_research=v;_panel.hide();v.z_index=400
    _t5c_route={"iid":iid,"generation":gen,"token":token,"route":route,"target":target,"read_only":true}
    v.connect("close_requested",_t5c_close_research.bind(v))
    print("93D6T5C_ROUTE "+JSON.stringify(_t5c_route))
func _t5c_close_research(v: Control) -> void:
    if not is_instance_valid(v) or v!=_t5c_research: return
    _t5c_research=null;remove_child(v);v.queue_free();_panel.show()
    _t5c_route={}
