extends "res://scripts/a7g_refined_preview.gd"
# A7I replaces A7G's manual artwork and flat FX only; A7E1 static relation
# gate, story isolation, input model and no-ownership guarantee remain intact.
const SOURCE_FX=preload("res://scripts/a7i_scenegraph_fx.gd")
const SOURCE_INHERIT=preload("res://scripts/a7q_inherited_components.gd")
const SOURCE_UI="res://legacy_ui/a7i_ui_layout.json"
var native_scene: Control
var native_nodes: Dictionary={}
var native_layout: Dictionary={}
var card_root_node: Control
var native_scroll_sprite: Control
var native_slot_root: Control
var native_page1: Control
var native_page2: Control
var native_art_loaded: bool=false
var fx_binder_audit: Array[Dictionary]=[]
var geometry_uncertified: bool=true
var info_source_bindings: Dictionary={}
var info_unresolved: Array[String]=[]
var info_asset_bindings: Dictionary={}
var source_inherit_slots: Array[Dictionary]=[]
var a7q_dynamic_models: Array[Dictionary]=[]
var scroll_reading_start: int=0
var scroll_documented_lua_offset: int=355
# The inner source content exceeds view by 92 px (675 - 583). Cocos -355
# converts to a 263px difference at the top-aligned Godot content origin.
# This is a testable CCLReader interpretation, NOT a proven library port.
var scroll_source_view_height: float=583.0
var scroll_source_content_height: float=675.0
var scroll_source_layout_compensation: float=263.0

func _read_layout() -> Dictionary:
    var f:=FileAccess.open(SOURCE_UI,FileAccess.READ)
    if f==null:
        return {}
    var value: Variant=JSON.parse_string(f.get_as_text())
    return value if typeof(value)==TYPE_DICTIONARY else {}

func setup() -> void:
    call_deferred("_a8e_hide_shadow_header")
    super.setup()
    name="A7I_OriginalSceneGraph_Lab"
    for nm in ["OriginalDeskBackdrop","OriginalHeader","idTitleLabel","SourceGuard","ContentShade","FooterShade","A7E_Notice"]:
        var c: CanvasItem=find_child(nm,false,false) as CanvasItem
        if c!=null and c.get_parent()==self:
            c.visible=false
    for nm in ["idPage1","idPage2","idNewClose"]:
        var b: Button=find_child(nm,false,false) as Button
        if b!=null:
            b.visible=false
    if status_label!=null:
        status_label.visible=false

func _activate_page(number: int) -> void:
    call_deferred("_a8f_sync_header_source_truth")
    call_deferred("_a8e_hide_shadow_header")
    # Root artwork is NEVER moved into idDescView. The original Layer owns it.
    if is_instance_valid(native_scene):
        # A11E1: retire the previous native owner before building another.
        # queue_free alone leaves the name, pixels and input alive until frame end.
        native_scene.hide()
        native_scene.queue_free()
        if native_scene.get_parent() == self:
            remove_child(native_scene)
    native_scene=null
    native_nodes.clear()
    _fx_nodes.clear()
    fx_binder_audit.clear()
    info_source_bindings.clear()
    info_unresolved.clear()
    info_asset_bindings.clear()
    source_inherit_slots.clear()
    a7q_dynamic_models.clear()
    super._activate_page(number)
    if page_holder!=null:
        page_holder.visible=(number==2 or number==4)

func _asset(path: String) -> Texture2D:
    return _resource(path)

func _layout_nodes() -> Array:
    if native_layout.is_empty():
        native_layout=_read_layout()
    return native_layout.get("nodes",[])

func _make_native() -> bool:
    var rows: Array=_layout_nodes()
    if rows.size()<58:
        push_error("A7I missing source XML 58-node layout")
        return false
    native_scene=Control.new()
    native_scene.name="OriginalLayer"
    native_scene.position=Vector2.ZERO
    native_scene.size=Vector2(640,1138)
    native_scene.mouse_filter=Control.MOUSE_FILTER_IGNORE
    native_scene.z_index=100
    add_child(native_scene)
    var by_uid: Dictionary={}
    var source_root_count: int=0
    for raw in rows:
        var r: Dictionary=raw
        var uid: String=str(r.get("uid",""))
        # JSON null is a distinct Variant: str(null) is "<null>", NOT "".
        # The original XML Layer is already represented by OriginalLayer.
        # Register its UID as an alias instead of constructing a duplicate
        # Control and accidentally parenting the portrait under a wrapper.
        var raw_parent: Variant=r.get("parent_uid",null)
        var is_source_root: bool=raw_parent==null or str(raw_parent)==""
        var parent_uid: String="" if is_source_root else str(raw_parent)
        var id_value: String=str(r.get("id",""))
        var tag_value: String=str(r.get("tag",""))
        if is_source_root:
            if tag_value!="Layer" or source_root_count!=0:
                push_error("A7I source root contract violated: uid="+uid+" tag="+tag_value)
                return false
            source_root_count+=1
            native_scene.set_meta("source_uid",uid)
            native_scene.set_meta("source_parent_uid","")
            native_scene.set_meta("source_tag",tag_value)
            by_uid[uid]=native_scene
            continue
        var par: Control=by_uid.get(parent_uid,null)
        if par==null:
            push_error("A7I source parent unresolved: uid="+uid+" id="+id_value+" parent_uid="+parent_uid)
            return false
        var n: Control
        if tag_value=="ScrollView":
            n=ScrollContainer.new()
            (n as ScrollContainer).horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
            (n as ScrollContainer).vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
            n.clip_contents=true
            n.mouse_filter=Control.MOUSE_FILTER_PASS
        else:
            n=Control.new()
            n.mouse_filter=Control.MOUSE_FILTER_IGNORE
        n.name=id_value if not id_value.is_empty() else uid
        n.set_meta("source_uid",uid)
        n.set_meta("source_parent_uid",parent_uid)
        n.set_meta("source_tag",tag_value)
        var rec: Dictionary=r.get("rect",{})
        n.position=Vector2(float(rec.get("x",0.0)),float(rec.get("y",0.0)))
        if id_value=="idScrollRoleActionBG":
            # Derivation: abs(Lua -355) - (XML Content 675 - View 583)
            # = 263px positive Godot-space displacement. The original code
            # placed its content outside the default ScrollContainer top.
            scroll_source_layout_compensation=float(scroll_documented_lua_offset)-(scroll_source_content_height-scroll_source_view_height)
            n.position.y+=scroll_source_layout_compensation
            n.set_meta("cocos_content_offset_translation_px",scroll_source_layout_compensation)
        n.size=Vector2(float(rec.get("w",0.0)),float(rec.get("h",0.0)))
        n.visible=bool(r.get("visible",true))
        n.z_index=clampi(int(r.get("z",0)),-3500,3500)
        # A source Sprite's 3D/2D local pivot is not affected by sibling transforms.
        par.add_child(n)
        by_uid[uid]=n
        if not id_value.is_empty():
            native_nodes[id_value]=n
        if tag_value=="ScrollView":
            detail_scroll=n as ScrollContainer
            # XML Content 640x675 + Lua setContentOffset(0,-355) are recorded
            # as source facts. Their CCLReader-to-Godot sign/anchor mapping is
            # not visually certified. For the LAB, use a top-first reading
            # origin and enough space for the source Timeline's FINAL text
            # block at local Y~=738 plus its 140px dimensions.
            var content:=Control.new()
            content.name="SourceScrollContent"
            # Source furthest child = 738px, Lua text box = 140px, plus
            # offset correction (355-92) and creator local top=-60:
            # total 263-60+738+140 = 1081. Use ceil to 1088; lab only.
            content.custom_minimum_size=Vector2(640,1088)
            content.size=Vector2(640,1088)
            content.set_meta("source_declared_content_height",675)
            content.set_meta("runtime_expansion_unverified",true)
            content.set_meta("reading_order","TOP_FIRST_SOURCE_TIMELINE_Y_SEQUENCE")
            content.mouse_filter=Control.MOUSE_FILTER_PASS
            n.add_child(content)
            by_uid[uid]=content
            detail_content=content
        var image_path: String=str(r.get("image",""))
        if id_value=="idCardSpr1":
            var card: Dictionary=data.get("base_card",{})
            image_path="Res/Cards/Alats/"+str(card.get("c_icon",""))+"_0.png"
        if not image_path.is_empty():
            var tex: Texture2D=_asset(image_path)
            if tex!=null:
                if id_value=="idCardSpr1":
                    var anchor_pos: Vector2=n.position
                    n.size=tex.get_size()
                    n.position=anchor_pos-tex.get_size()*0.5
                    n.pivot_offset=tex.get_size()*0.5
                    n.scale=Vector2(0.8,0.8)
                    native_art_loaded=true
                elif n.size==Vector2.ZERO:
                    n.size=tex.get_size()
                var pic:=TextureRect.new()
                pic.name="OriginalTexture"
                pic.texture=tex
                pic.position=Vector2.ZERO
                pic.size=tex.get_size()
                pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
                pic.stretch_mode=TextureRect.STRETCH_KEEP
                pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
                n.add_child(pic)
        # XML contains the unrotated source frame. OnActivate() applies the
        # missing Lua transform: self.idLeftUpSpr:setRotation(-90).
        # Anchor(0,0) means bottom-left pivot in Cocos coordinates, hence
        # Godot's top-left rect needs a (0,height) pivot.
        if id_value=="idLeftUpSpr":
            n.pivot_offset=Vector2(0.0,n.size.y)
            n.rotation_degrees=-90.0
            n.set_meta("lua_authority","UICardDesc.OnActivate.idLeftUpSpr:setRotation(-90)")
        if id_value=="idTitleLabel":
            var title:=Label.new()
            title.text="舰 娘"
            title.add_theme_font_size_override("font_size",30)
            title.add_theme_color_override("font_color",Color("f4e5c6"))
            var original_bm: String="res://legacy_res/UIFont/30haohan.fnt"
            if ResourceLoader.exists(original_bm):
                var original_font: Font=load(original_bm) as Font
                if original_font!=null:
                    title.add_theme_font_override("font",original_font)
            title.position=Vector2(-65,-20)
            title.size=Vector2(130,40)
            title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
            title.mouse_filter=Control.MOUSE_FILTER_IGNORE
            n.add_child(title)
        if tag_value in ["Button","MenuItemImage"] and id_value in ["idPage1","idPage2","idNewClose"]:
            var btn:=Button.new()
            btn.name="NativeButtonInput"
            btn.flat=true
            btn.position=Vector2.ZERO
            btn.size=n.size
            btn.focus_mode=Control.FOCUS_NONE
            btn.mouse_filter=Control.MOUSE_FILTER_STOP
            if id_value=="idNewClose":
                btn.pressed.connect(_a8e_close_carddesc)
            elif id_value=="idPage1":
                btn.pressed.connect(func(): _activate_page(1))
            else:
                btn.pressed.connect(func(): _activate_page(3))
            n.add_child(btn)
    if source_root_count!=1 or by_uid.size()!=rows.size():
        push_error("A7I source root/UID cardinality mismatch: roots=%d mapped=%d expected=%d" % [source_root_count,by_uid.size(),rows.size()])
        return false
    # Source containment: these remain siblings below OriginalLayer.
    card_root_node=native_nodes.get("idCardSpr1",null)
    native_scroll_sprite=native_nodes.get("idScrollSprite",null)
    native_slot_root=native_nodes.get("idSlots",null)
    native_page1=native_nodes.get("idPage1",null)
    native_page2=native_nodes.get("idPage2",null)
    if is_instance_valid(native_scroll_sprite):
        # Crucial: XML idScrollSprite is a regular Sprite, NOT a ClippingNode.
        # Its child ScrollView begins 245 px ABOVE the background's top in
        # this compiled layout. Clipping the parent erased basic stats/bonds.
        # Only the inner idNewPathView (ScrollContainer) may crop scroll text.
        native_scroll_sprite.clip_contents=false
        native_scroll_sprite.set_meta("clip_authority","XML Sprite: no clipping; child idNewPathView owns viewport clipping")
    _a7q_materialize_dynamic_models()
    if current_page==1:
        native_slot_root.visible=false
        native_nodes["idZhuangBeiSprite"].visible=false
        native_page1.visible=false
        native_page2.visible=true
        native_nodes["idProtectBtnNode"].visible=false
        call_deferred("_restore_native_scroll")
    elif current_page==3:
        native_slot_root.visible=true
        native_nodes["idScrollSprite"].visible=false
        native_page1.visible=true
        native_page2.visible=false
        native_nodes["idProtectBtnNode"].visible=false
    return true

func _a7q_materialize_dynamic_models() -> void:
    # These two real source owners exist in the current XML.
    # The older Lua also references idDescView, but it is absent in this XML,
    # so there is NO fake fallback parent. Keep those three sites unresolved.
    for row in [{"name":"relation_detail", "owner":"idNewPathView", "model":"Relation"},
                {"name":"compose_equip", "owner":"idEquipContent", "model":"Compose"}]:
        var owner_name: String=str(row["owner"])
        var source_owner: Control=native_nodes.get(owner_name,null)
        if source_owner==null:
            a7q_dynamic_models.append({"site":row["name"],"resolved":false,"reason":"source owner missing"})
            continue
        # Godot ScrollContainer has exactly one content child. CCLReader's
        # addChild(idNewPathView) must map through that content; preserve both
        # the physical and original owner identities as metadata.
        var parent_node: Control=detail_content if owner_name=="idNewPathView" else source_owner
        if not is_instance_valid(parent_node):
            a7q_dynamic_models.append({"site":row["name"],"resolved":false,"reason":"content mapping absent"})
            continue
        var prefab: Control=SOURCE_INHERIT.new()
        prefab.name="SourceDynamic_"+str(row["name"])
        prefab.visible=false
        prefab.size=parent_node.size
        prefab.mouse_filter=Control.MOUSE_FILTER_IGNORE
        parent_node.add_child(prefab)
        var accepted: bool=bool(prefab.call("configure",str(row["model"])))
        prefab.set_meta("cocos_owner",owner_name)
        prefab.set_meta("status","INSTANTIATED_HIDDEN_STATIC_ONLY_NO_LUA_DATA")
        a7q_dynamic_models.append({"site":row["name"],"owner":owner_name,
            "actual_parent":str(prefab.get_parent().name),"resolved":accepted,
            "source_count":int(prefab.get("source_expected")),
            "runtime_count":int(prefab.get("created_nodes")),
            "visibility":"hidden_until_original_update_logic_available"})
    for name_string in ["relation_page","compose_page","story_page"]:
        a7q_dynamic_models.append({"site":name_string,"owner":"idDescView",
            "resolved":false,"reason":"idDescView absent in supplied UICardDesc XML"})

func _restore_native_scroll() -> void:
    if is_instance_valid(detail_scroll) and current_page==1:
        # This is a top-aligned Godot viewport after the source-origin
        # correction (abs(-355) - (675-583) = 263px) has been applied to
        # idScrollRoleActionBG. Do not double-apply the Cocos offset here.
        detail_scroll.scroll_vertical=scroll_reading_start
        detail_scroll.set_meta("lua_documented_content_offset_y",-scroll_documented_lua_offset)
        detail_scroll.set_meta("godot_preview_reading_start",scroll_reading_start)
        print("A7K_SCROLL_SOURCE_OFFSET value=",detail_scroll.scroll_vertical," cocos_y=-355 compensation_px=",scroll_source_layout_compensation)

func _source_timeline(stem: String, owner_name: String, delay: float) -> void:
    var owner: Control=native_nodes.get(owner_name,null)
    if owner==null:
        push_error("A7I missing original Lua owner: "+owner_name)
        return
    var fx: Control=SOURCE_FX.new()
    fx.position=Vector2.ZERO
    fx.size=Vector2.ZERO
    fx.mouse_filter=Control.MOUSE_FILTER_IGNORE
    owner.add_child(fx)
    _fx_nodes.append(fx)
    var okay: bool=bool(fx.call("configure",stem,delay,owner_name))
    fx_binder_audit.append({"stem":stem,"owner":owner_name,
        "correct_parent":fx.get_parent()==owner,"configured":okay})

func _attribute_page(_card: Dictionary) -> void:
    if not _make_native():
        return
    _art_loaded=native_art_loaded
    # Lua first waits 0.5sec, then top FX; after 0.2sec scroll entrance,
    # and after another 0.33sec, the bottom detail FX is attached.
    _source_timeline("TLXiangqing_A_01","idTopActionBG",0.5)
    _source_timeline("TLXiangqing_A_02","idScrollRoleActionBG",1.03)
    _bind_known_static_content()
    # Initial Y=-480 in Cocos; 0.33s move +480 after first top FX stage.
    if is_instance_valid(native_scroll_sprite):
        var y0: float=native_scroll_sprite.position.y
        native_scroll_sprite.position.y=y0+480.0
        var tw:=create_tween()
        tw.tween_interval(0.7)
        tw.tween_property(native_scroll_sprite,"position:y",y0,0.33)
    # Dynamic display names and actual character statistics are intentionally
    # not injected at arbitrary screen coordinates. Unbound Timeline sprites
    # remain present in the runtime graph for later Lua-equivalent binders.

func _info_text(fx: Control, source_id: String, txt: String, origin: String, size_px: int=22, x: float=0.0, width_px: float=210.0, height_px: float=40.0, grey: bool=false, wrapped: bool=false) -> void:
    var ok: bool=bool(fx.call("bind_source_text",source_id,txt,size_px,x,width_px,height_px,grey,wrapped))
    info_source_bindings[source_id]={"bound":ok,"origin":origin,"text":txt,"requires_player_state":origin=="unverified-player-state"}
    if not ok:
        info_unresolved.append(source_id)

func _info_sprite(fx: Control, source_id: String, source_path: String, origin: String) -> void:
    var ok: bool=bool(fx.call("bind_dynamic_sprite",source_id,source_path))
    info_asset_bindings[source_id]={"bound":ok,"origin":origin,"asset":source_path}
    if not ok:
        info_unresolved.append(source_id+":"+source_path)

func _source_bonus_label(buff_type: String) -> String:
    match buff_type:
        "break": return "破甲专精"
        "hp_max+": return "生命"
        "att+": return "攻击"
        "def+": return "防御"
        _: return buff_type

func _bind_known_static_content() -> void:
    # Every position is the original XML/Lua Timeline binder target, not an
    # arbitrary screen-space overlay. Never present config as owned state.
    if _fx_nodes.size()!=2:
        info_unresolved.append("detail timeline count != 2")
        return
    var top_fx: Control=_fx_nodes[0]
    var detail_fx: Control=_fx_nodes[1]
    var card: Dictionary=data.get("base_card",{})
    var img: Dictionary=data.get("image_lib_record",{})
    var story: Dictionary=data.get("card_story",{})
    var profession: int=int(img.get("profession",-1))
    # Profession=6 is labelled '巡洋舰' in the user-provided original visual
    # reference. This is NOT claimed to have come from an extracted Lang table.
    var ship_class: String="巡洋舰" if profession==6 else "舰种编号 "+str(profession)
    _info_text(top_fx,"idTujian_zi_A_01",str(card.get("name","")),"Cards.name",30,0.0,180.0,40.0)
    _info_text(top_fx,"idTujian_zi_A_02",str(img.get("class","")),"ImageLib.class",30,0.0,190.0,40.0)
    _info_text(top_fx,"idTujian_zi_A_03",ship_class,"visual-reference+profession-code",30,0.0,180.0,40.0)
    _info_text(top_fx,"idTujian_zi_A_04",str(img.get("countries","")),"ImageLib.countries",30,0.0,170.0,40.0)
    var color_name: String=str(card.get("color",""))
    if not color_name.is_empty():
        _info_sprite(top_fx,"idTujian_pinzhi_A","Res/UIPlay/Lib/"+color_name+".png","Cards.color")
    var illustrator: String=str(img.get("huashi",""))
    if not illustrator.is_empty() and illustrator!="无":
        _info_sprite(top_fx,"idTujian_qianming","Res/Cards/huashi/"+illustrator+".png","ImageLib.huashi")

    # The original Lua reads GCard player state here. In a not-owned static
    # lab we can show base CONFIG values, clearly marked; not live stats.
    _info_text(detail_fx,"idLV",_a8e_level_label(card),"A8E_GM_CARD_OR_ORIGINAL_VIRTUAL",25,0,120,40)
    _info_text(detail_fx,"idTujian_zi_A_07","兵力 "+str(card.get("hp",0)),"Cards.hp SOURCE_CONFIG_NOT_OWNED (not GetHpAttandDefNum)",25,-70,220,36)
    _info_text(detail_fx,"idTujian_zi_A_08","攻击 "+str(card.get("att",0)),"Cards.att SOURCE_CONFIG_NOT_OWNED (not GetHpAttandDefNum)",25,-70,220,36)
    _info_text(detail_fx,"idTujian_zi_A_09","防御 "+str(card.get("def",0)),"Cards.def SOURCE_CONFIG_NOT_OWNED (not GetHpAttandDefNum)",25,-70,220,36)
    var talents: Dictionary=data.get("talent_candidates",{})
    var candidate: Dictionary=talents.get("1",{})
    if not candidate.is_empty():
        var tname: String=_source_bonus_label(str(candidate.get("type","")))
        var pct: int=int(floor(float(candidate.get("val",0.0))*100.0))
        _info_text(detail_fx,"idTujian_zi_A_06",tname+"+"+str(pct)+"%","talent candidate, Levels.GetTextByBuff alias",25,-115,245,40)
    var rule: Dictionary=data.get("slot_rule",{})
    var whole: int=int(floor(float(rule.get("effect_val",0.0))*100.0))
    var count: int=(rule.get("slots",[]) as Array).size()
    var effect_label: String=_source_bonus_label(str(rule.get("effect_type","")))
    _info_text(detail_fx,"idTujian_zi_A_05",effect_label+"+"+str(whole)+"%（候选）","CardDesc.slot_rule static candidate; fitnum unknown",20,-115,265,40,true)

    var special: Dictionary=data.get("special_fabao_candidates",{})
    var sp_list: Array=special.get("source_order",[])
    if not sp_list.is_empty():
        var sp: Dictionary=sp_list[0]
        var ratio: int=int(floor(float(sp.get("power_ratio",0.0))*100.0))
        var raw_sp_name: String=str(sp.get("c_name",""))
        var name_sections: PackedStringArray=raw_sp_name.split("】")
        var sp_name: String=name_sections[1].split("【")[0] if name_sections.size()>1 else raw_sp_name
        _info_text(detail_fx,"idTujian_zi_A_16","需专属【"+sp_name+"】","CardDesc.spFabaoList; ownership unknown",18,-100,255,42,true)
        _info_text(detail_fx,"idTujian_zi_A_17","候选加成 +"+str(ratio)+"%","CardDesc.spFabaoList; activation unknown",18,-80,230,42,true)
    _info_text(detail_fx,"idTujian_zi_A_22",str(story.get("c_from","")),"CardStory.c_from",25,-225,450,140,false,true)
    _info_text(detail_fx,"idTujian_zi_A_23",str(story.get("c_story","")),"CardStory.c_story",25,-225,450,140,false,true)
    # GCard:GetRoleRelationList filtered/activated list is unavailable.
    # Show distinct CONFIG candidate groups in grey, never as activated bonds.
    var relations: Dictionary=data.get("relation_candidates",{})
    var selected: Array=[]
    var seen: Dictionary={}
    for rr in relations.get("source_order",[]):
        if typeof(rr)!=TYPE_DICTIONARY:
            continue
        var group: int=int(rr.get("group",0))
        if group<1 or seen.has(group):
            continue
        seen[group]=true
        selected.append(rr)
        if selected.size()>=4:
            break
    for i in range(selected.size()):
        var rr: Dictionary=selected[i]
        var nm: int=24+i*3
        var bonus: int=int(floor(float(rr.get("val",0))*100.0))
        _info_text(detail_fx,"idTujian_zi_A_"+str(nm),str(rr.get("c_name","")),"CardDesc.relationList candidate",20,0,200,35,true)
        _info_text(detail_fx,"idTujian_zi_A_"+str(nm+1),_source_bonus_label(str(rr.get("type","")))+"+"+str(bonus)+"%","CardDesc.relationList; inactive unknown",20,-73,185,35,true)
        _info_text(detail_fx,"idTujian_zi_A_"+str(nm+2),"需舰娘ID "+str(rr.get("card_id","")),"GCard relation activation unavailable",20,-110,250,35,true)

func a7j_probe() -> Dictionary:
    var out: Dictionary={"page":current_page,"source_bound_ids":info_source_bindings.keys(),
        "source_binding_count":info_source_bindings.size(),"source_bindings":info_source_bindings,
        "asset_bindings":info_asset_bindings,"unresolved_bindings":info_unresolved,
        "lua_documented_offset":-scroll_documented_lua_offset,
        "preview_reading_start":scroll_reading_start,"player_state_not_claimed":true}
    if is_instance_valid(detail_scroll):
        out["actual_scroll_y"]=detail_scroll.scroll_vertical
        out["visible_height"]=detail_scroll.size.y
        out["scroll_content_height"]=detail_content.size.y
        out["max_scroll_y"]=detail_scroll.get_v_scroll_bar().max_value-detail_scroll.size.y
    return out

func _compose_page() -> void:
    if not _make_native():
        return
    _slot_nodes.clear()
    var rule: Dictionary=data.get("slot_rule",{})
    var slots: Array=rule.get("slots",[])
    var count: int=slots.size()
    var alternate: bool=count==2
    # Lua: branch A03 ONLY if num==2; A01 otherwise; second stage +0.23s.
    _source_timeline("TLZhuangbei_A_03" if alternate else "TLZhuangbei_A_01","idTopActionBG",0.5)
    _source_timeline("TLZhuangbei_A_02","idZhuangBeiSprite",0.73)
    var indexes: Array=[2,5,3,4,6,1] if alternate else [1,2,3,4,5,6]
    for i in range(6):
        var node_name: String="idSlot"+str(indexes[i])
        var slot: Control=native_nodes.get(node_name,null)
        if slot==null:
            continue
        _slot_nodes.append(slot)
        # A7Q: materialize original XML /Model/Play/UIFabaoBase under the
        # actual idSlot owner. The previous arbitrary 110x110 image and
        # invented plus/lock symbols have been REMOVED from this render path.
        var prefab: Control=SOURCE_INHERIT.new()
        prefab.name="SourceUIFabaoBase_"+node_name
        prefab.position=Vector2.ZERO
        prefab.size=Vector2.ZERO
        prefab.mouse_filter=Control.MOUSE_FILTER_IGNORE
        slot.add_child(prefab)
        var loaded: bool=bool(prefab.call("configure","FabaoBase"))
        source_inherit_slots.append({"slot_id":node_name,"original_inherit":"/Model/Play/UIFabaoBase",
            "parent_valid":prefab.get_parent()==slot,"configured":loaded,
            "source_count":int(prefab.get("source_expected")),
            "runtime_count":int(prefab.get("created_nodes")),
            "texture_count":int(prefab.get("created_textures"))})
        if not loaded:
            push_error("A7Q source inherited prefab failed to load for "+node_name)
        # Source-backed empty slot: no fabricated ownership, upgrade, enchant.
        slot.visible=i<count
        slot.scale=Vector2.ZERO
        var tw:=create_tween()
        tw.tween_interval(0.5+0.055*float(i))
        tw.tween_property(slot,"scale",Vector2.ONE,0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func a7i_probe() -> Dictionary:
    var out: Dictionary={"current_page":current_page,"original_layer":is_instance_valid(native_scene),
        "art_loaded":native_art_loaded,"owner_binders":fx_binder_audit,
        "visual_certified":false,"pixel_alpha_stencil_certified":false,
        "original_lua_executed":false,"owned_card":false}
    if is_instance_valid(card_root_node):
        out["portrait_root_parent"]=str(card_root_node.get_parent().name)
        out["portrait_bounds"]=str(card_root_node.get_global_rect())
    if is_instance_valid(detail_scroll):
        out["scroll_parent"]=str(detail_scroll.get_parent().name)
        out["scroll_offset"]=detail_scroll.scroll_vertical
        out["view_size"]=[detail_scroll.size.x,detail_scroll.size.y]
    out["slot_count"]=_slot_nodes.size()
    var timelines: Array=[]
    for fx in _fx_nodes:
        if is_instance_valid(fx):
            timelines.append(fx.call("evidence"))
    out["timelines"]=timelines
    return out

# A7K: pixel-space geometry evidence. Previous 44 checks tested source IDs,
# but never whether their actual rendered text escaped an accidental parent clip.
func _a7k_world_aabb(control: Control) -> Rect2:
    var tr: Transform2D=control.get_global_transform()
    var points: Array[Vector2]=[
        tr * Vector2.ZERO,
        tr * Vector2(control.size.x,0),
        tr * Vector2(0,control.size.y),
        tr * control.size]
    var min_x: float=points[0].x
    var max_x: float=points[0].x
    var min_y: float=points[0].y
    var max_y: float=points[0].y
    for pt in points:
        min_x=minf(min_x,pt.x)
        max_x=maxf(max_x,pt.x)
        min_y=minf(min_y,pt.y)
        max_y=maxf(max_y,pt.y)
    return Rect2(Vector2(min_x,min_y),Vector2(max_x-min_x,max_y-min_y))

func a7k_geometry_probe() -> Dictionary:
    var out: Dictionary={"source":"UICardDesc.xml + OnActivate Lua + TLXiangqing_A_01",
        "original_visual_certified":false,"font_parity_certified":false}
    if not is_instance_valid(detail_scroll) or not is_instance_valid(native_scroll_sprite):
        out["ready"]=false
        return out
    var scroll_rect: Rect2=_a7k_world_aabb(detail_scroll)
    var background_rect: Rect2=_a7k_world_aabb(native_scroll_sprite)
    out["ready"]=true
    out["scroll_view_aabb"]=[scroll_rect.position.x,scroll_rect.position.y,scroll_rect.size.x,scroll_rect.size.y]
    out["scroll_background_aabb"]=[background_rect.position.x,background_rect.position.y,background_rect.size.x,background_rect.size.y]
    out["viewport_above_background_px"]=background_rect.position.y-scroll_rect.position.y
    out["lua_content_offset_conversion_px"]=scroll_source_layout_compensation
    out["declared_scroll_content_height"]=scroll_source_content_height
    out["declared_scroll_view_height"]=scroll_source_view_height
    out["outer_sprite_clip_disabled"]=not native_scroll_sprite.clip_contents
    out["inner_scroll_clip_enabled"]=detail_scroll.clip_contents
    var visible_rect: Rect2=scroll_rect.intersection(_a7k_world_aabb(native_scene))
    for entry in [{"id":"idLV","name":"level"},
                  {"id":"idTujian_zi_A_07","name":"hp"},
                  {"id":"idTujian_zi_A_24","name":"bond"}]:
        var label: Control=native_scene.find_child("A7J_LuaBound_"+str(entry.get("id","")),true,false) as Control
        if is_instance_valid(label):
            var bounds: Rect2=_a7k_world_aabb(label)
            var overlap: Rect2=visible_rect.intersection(bounds)
            out[str(entry.get("name",""))+"_aabb"]=[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y]
            out[str(entry.get("name",""))+"_visible_px2"]=overlap.get_area() if label.is_visible_in_tree() else 0.0
            var panel_overlap: Rect2=background_rect.intersection(bounds)
            out[str(entry.get("name",""))+"_inside_panel_px2"]=panel_overlap.get_area() if label.is_visible_in_tree() else 0.0
        else:
            out[str(entry.get("name",""))+"_visible_px2"]=0.0
    var gear: Control=native_nodes.get("idLeftUpSpr",null)
    var back: Control=native_nodes.get("idNewClose",null)
    if is_instance_valid(gear) and is_instance_valid(back):
        var g: Rect2=_a7k_world_aabb(gear)
        var b: Rect2=_a7k_world_aabb(back)
        out["gear_rotation_deg"]=gear.rotation_degrees
        out["gear_aabb"]=[g.position.x,g.position.y,g.size.x,g.size.y]
        out["back_aabb"]=[b.position.x,b.position.y,b.size.x,b.size.y]
        out["gear_back_overlap_px2"]=g.intersection(b).get_area()
    if _fx_nodes.size()>0:
        var fx: Control=_fx_nodes[0]
        var quality: Control=fx.call("_original_node","idTujian_pinzhi_A") as Control
        if is_instance_valid(quality):
            out["quality_scale_x"]=quality.scale.x
            out["quality_scale_y"]=quality.scale.y
            out["quality_rotation_y_final_deg"]=float(quality.get_meta("a7k_effective_rotation_y",999.0))
            out["quality_aabb"]=_a7k_world_aabb(quality)
    return out

# In a visible Godot preview, F8 saves the actual rendered frame to the
# ISOLATED lab project (never to JN_NIRVANA/base_sign/_SAVE).
func _input(event: InputEvent) -> void:
    super._input(event)
    if event is InputEventKey:
        var key: InputEventKey=event as InputEventKey
        if key.pressed and not key.echo and key.keycode==KEY_F8:
            var stage: String="DETAIL" if current_page==1 else ("EQUIPMENT" if current_page==3 else "RELATION")
            var texture: Texture2D=get_viewport().get_texture()
            if texture!=null:
                var picture: Image=texture.get_image()
                if picture!=null:
                    var path_value: String="res://A7K_MANUAL_"+stage+"_"+str(Time.get_unix_time_from_system())+".png"
                    var err: int=picture.save_png(path_value)
                    print("A7K_MANUAL_SCREENSHOT stage="+stage+" result="+str(err==OK)+" file="+path_value)
            get_viewport().set_input_as_handled()

func a7q_probe() -> Dictionary:
    return {"current_page":current_page,"inherited_slots":source_inherit_slots,
        "loaded":source_inherit_slots.size()==6,
        "dynamic_sites":a7q_dynamic_models,
        "source_base":"/Model/Play/UIFabaoBase",
        "fabricated_equipment_state":false,
        "portrait_source_gate_remains_disabled":true,
        "pixel_visual_certified":false}


# A8E: Only the XML-native top navigation is visible; the old A7E static
# lab header buttons may not coexist with the XML idPage1/idPage2 controls.
func _a8e_hide_shadow_header() -> void:
    for nm in ["idPage1", "idPage2", "idNewClose"]:
        var shadow: Node = get_node_or_null(NodePath(nm))
        if shadow is CanvasItem and shadow.get_parent() == self:
            (shadow as CanvasItem).hide()
    for item in get_children():
        if not (item is Button or item is Label):
            continue
        var widget: Control = item as Control
        var visible_text: String = ""
        if item is Button:
            visible_text = (item as Button).text
        else:
            visible_text = (item as Label).text
        if visible_text.replace(" ", "").replace("　", "") == "详情" and widget.position.x >= 380.0 and widget.position.x < 520.0 and widget.position.y < 115.0:
            widget.hide()
    print("A8E_HEADER_GUARD page=", current_page, " shadow_buttons_hidden=1 xml_native_tabs_preserved=1")

# A8E: source virtual preview m_virtualLevel=1; when a matching GM-owned
# instance exists, use its m_level. This is presentation-only, not card grant.
func _a8e_level_label(card: Dictionary) -> String:
    var default_level: int = 1
    var card_id: int = int(card.get("m_card_id", card.get("id", 156502004)))
    var formal_project: String = ProjectSettings.globalize_path("res://project.godot").get_base_dir()
    var gm_path: String = formal_project.get_base_dir().path_join("_SAVE/jn_gm_player_state_v1.json")
    if not FileAccess.file_exists(gm_path):
        print("A8E_LEVEL source=ORIGINAL_VIRTUAL_LV1 reason=no_gm_state card_id=", card_id)
        return "Lv.1"
    var file: FileAccess = FileAccess.open(gm_path, FileAccess.READ)
    if file == null:
        print("A8E_LEVEL source=ORIGINAL_VIRTUAL_LV1 reason=gm_state_unreadable card_id=", card_id)
        return "Lv.1"
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        print("A8E_LEVEL source=ORIGINAL_VIRTUAL_LV1 reason=invalid_gm_state card_id=", card_id)
        return "Lv.1"
    var state: Dictionary = parsed as Dictionary
    var candidates: Variant = state.get("card_instances", [])
    if typeof(candidates) == TYPE_ARRAY:
        for candidate in candidates:
            if typeof(candidate) != TYPE_DICTIONARY:
                continue
            var owned_card: Dictionary = candidate as Dictionary
            if int(owned_card.get("m_card_id", -1)) != card_id:
                continue
            var owned_level: int = int(owned_card.get("m_level", 0))
            if owned_level >= 1 and owned_level <= 999:
                print("A8E_LEVEL source=GM_OWNED_CARD level=", owned_level, " card_id=", card_id)
                return "Lv." + str(owned_level)
    print("A8E_LEVEL source=ORIGINAL_VIRTUAL_LV1 card_id=", card_id)
    return "Lv." + str(default_level)


# A8F: This implements ORIGINAL UICardDesc.lua OnActivate/UpdateTabPage.
# The selected page tab is hidden+disabled; only the other tab is shown.
# Crucially the real source controls live under OriginalLayer and are not
# findable via the old get_node_or_null("idPage1") direct-child lookup.
func _a8f_sync_header_source_truth() -> void:
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var tree: SceneTree = get_tree()
    if tree == null:
        return
    # Wait until A7I's native layer and A7ZB's page binding have rebuilt.
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var shadow_hidden: int = 0
    for key in ["idPage1", "idPage2", "idNewClose"]:
        for item in get_children():
            if str(item.name) == key and item is CanvasItem:
                (item as CanvasItem).hide()
                if item is Control:
                    (item as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
                shadow_hidden += 1
    # Original Cocos/CCLReader: page 1/2 uses idPage2 as its *other*
    # (equipment) switch; page 3 uses idPage1 as its *other* (detail) switch.
    var show_detail: bool = current_page == 3
    var native_ready: bool = native_nodes.has("idPage1") and native_nodes.has("idPage2")
    var native_state: Dictionary = {}
    for key in ["idPage1", "idPage2"]:
        var n: Node = native_nodes.get(key, null)
        if n is CanvasItem and is_instance_valid(n):
            var enabled: bool = (key == "idPage1" and show_detail) or (key == "idPage2" and not show_detail)
            (n as CanvasItem).visible = enabled
            if n is Control:
                (n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
            for child in n.get_children():
                if child is Control and str(child.name) == "NativeButtonInput":
                    (child as Control).mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
            native_state[key] = {"visible": enabled, "scene_tree": n.is_inside_tree(), "parent": str(n.get_parent().name) if n.get_parent()!=null else "<none>", "path":str(n.get_path()) if n.is_inside_tree() else "<detached>"}
    # Read-only forensic: enumerate the exact source tab IDs found anywhere
    # beneath the active CardDesc and distinguish static vs OriginalLayer.
    var live_tab_nodes: Array = []
    var queue: Array[Node] = [self]
    while not queue.is_empty():
        var n: Node = queue.pop_back()
        if str(n.name) in ["idPage1", "idPage2", "idNewClose"]:
            live_tab_nodes.append({"name": str(n.name), "path": str(n.get_path()), "visible": (n as CanvasItem).is_visible_in_tree() if n is CanvasItem else false})
        for ch in n.get_children():
            queue.append(ch)
    print("A8F_HEADER_NATIVE page=",current_page," shadow_hidden=",shadow_hidden," native_ready=",native_ready," source_tabs=",JSON.stringify(native_state)," all_named=",JSON.stringify(live_tab_nodes))
    call_deferred("_a8g_close_mainline_duplicate_tabs")
    call_deferred("_a8h_reconcile_return_source_owner")

# R0.10A8G: The original UICardDesc.xml defines exactly idPage1/idPage2.
# A8C introduced two ADDITIONAL *_SourceTabEntry controls on the formal root.
# Keep native XML buttons; remove only these non-source duplicate controls.
func _a8g_close_mainline_duplicate_tabs() -> void:
    # A11D1: deferred callback can outlive a synchronously detached CardDesc.
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var tree: SceneTree = get_tree()
    if tree == null:
        return
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var native1: Node = native_nodes.get("idPage1", null)
    var native2: Node = native_nodes.get("idPage2", null)
    var native_ready: bool = is_instance_valid(native1) and is_instance_valid(native2) and native1.is_inside_tree() and native2.is_inside_tree()
    var exact_names: Array[String] = ["idPage1_SourceTabEntry", "idPage2_SourceTabEntry"]
    var extras: Array[Control] = []
    var before: Array[Dictionary] = []
    for nm in exact_names:
        var found: Node = get_node_or_null(NodePath(nm))
        if found is Control and found.get_parent() == self:
            var ctrl: Control = found as Control
            extras.append(ctrl)
            before.append({"name":nm,"path":str(ctrl.get_path()),"visible":ctrl.is_visible_in_tree(),"rect":str(ctrl.get_global_rect()),"mouse_filter":ctrl.mouse_filter})
        else:
            before.append({"name":nm,"status":"MISSING_OR_WRONG_OWNER"})
    if not native_ready or extras.size() != 2:
        print("A8G_EXTRA_TABS_GUARD_NO_WRITE native_ready=",native_ready," extra_count=",extras.size()," evidence=",JSON.stringify(before))
        return
    for extra in extras:
        extra.mouse_filter = Control.MOUSE_FILTER_IGNORE
        extra.hide()
        extra.queue_free()
    print("A8G_EXTRA_TABS_REMOVED count=2 original_native_preserved=2 evidence=",JSON.stringify(before))

# A8H: original UICardDesc.xml has exactly ONE idNewClose (btn-back.png).
# A8C formal root adds idNewClose_MainlineReturn, a second input intercept.
# Only the non-XML direct child is released; the XML input and entire
# OriginalLayer stay intact. The original Lua close still calls RemoveSelf.
func _a8h_reconcile_return_source_owner() -> void:
    # A11D1: deferred callback can outlive a synchronously detached CardDesc.
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var tree: SceneTree = get_tree()
    if tree == null:
        return
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var source_node: Node = native_nodes.get("idNewClose", null)
    var native_input: Button = null
    var source_owner_ok: bool = false
    if is_instance_valid(source_node) and source_node is Control and source_node.is_inside_tree():
        # A11E1: ownership is the current native_scene object, not a name.
        source_owner_ok = is_instance_valid(native_scene) and native_scene.is_inside_tree() and not native_scene.is_queued_for_deletion() and native_scene.get_parent() == self and native_scene.is_ancestor_of(source_node)
        native_input = source_node.get_node_or_null(NodePath("NativeButtonInput")) as Button
    var source_input_ok: bool = is_instance_valid(native_input) and native_input.is_inside_tree() and native_input.pressed.get_connections().size() > 0
    var extra: Node = get_node_or_null(NodePath("idNewClose_MainlineReturn"))
    var extra_owner_ok: bool = is_instance_valid(extra) and extra is Control and extra.get_parent() == self
    if not source_owner_ok or not source_input_ok or not has_method("_a8e_close_carddesc"):
        print("A8H_RETURN_GUARD_NO_WRITE reason=SOURCE_NATIVE_NOT_READY original_owner=", source_owner_ok,
            " input_connected=", source_input_ok, " close_method=", has_method("_a8e_close_carddesc"),
            " extra_present=", extra_owner_ok)
        return
    if not extra_owner_ok:
        print("A8H_RETURN_ALREADY_SINGLE_OWNER original=",str(source_node.get_path()),
            " input_connections=",native_input.pressed.get_connections().size())
        return
    var overlay: Control = extra as Control
    var evidence: Dictionary = {
        "name":str(overlay.name), "path":str(overlay.get_path()),
        "rect":str(overlay.get_global_rect()), "visible":overlay.is_visible_in_tree(),
        "mouse_filter":overlay.mouse_filter,
        "source":str(source_node.get_path()),
        "source_input":str(native_input.get_path()),
        "source_input_connections":native_input.pressed.get_connections().size(),
    }
    # No change to XML idNewClose, its NativeButtonInput or RemoveSelf signal.
    overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    overlay.hide()
    overlay.queue_free()
    remove_child(overlay)
    print("A8H_EXTRA_RETURN_REMOVED count=1 original_xml_preserved=1 evidence=",JSON.stringify(evidence))
    if not is_inside_tree() or is_queued_for_deletion():
        return
    await tree.process_frame
    if not is_inside_tree() or is_queued_for_deletion():
        return
    var original_present: bool = is_instance_valid(source_node) and source_node is CanvasItem and source_node.is_inside_tree() and (source_node as CanvasItem).is_visible_in_tree()
    var overlay_gone: bool = get_node_or_null(NodePath("idNewClose_MainlineReturn")) == null
    var signal_alive: bool = is_instance_valid(native_input) and native_input.pressed.get_connections().size() > 0
    print("A8H_RETURN_POST_VERIFY original_present=",original_present,
        " overlay_gone=",overlay_gone," original_signal_alive=",signal_alive)
