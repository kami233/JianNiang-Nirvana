extends "res://scripts/original_brain/original_formal_source_carddesc_stage69.gd"
# Only the explicit formal in-memory fixture route constructs this subclass.
# Read-only inherited UIFabaoBase nodes; no game or disk mutation.
const GearCatalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ElementLoop = preload("res://scripts/original_brain/original_equipment_element_loop_stage71.gd")
var _gear_catalog: RefCounted=GearCatalog.new()
var _gear_rows: Array[Dictionary]=[]
var _slot_report: Array[Dictionary]=[]
var _equipment_ok: bool=false

func configure_instance(projected: Dictionary) -> bool:
    if not super.configure_instance(projected): return false
    _gear_rows.clear()
    var slots: Array=projected.get("slots",[])
    if slots.size()!=6: return false # all twelve source identities have six slots
    for i in range(slots.size()):
        var s: Dictionary=slots[i].duplicate(true)
        if int(s["slot"])!=i: return false
        if s["equipped"]:
            var fb: Dictionary=s["fabao"]
            # A10W only qualifies this exact guide equipment source.
            if int(fb.get("m_fabao_id",0))!=221111001 and not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"): return false
            var cfg: Dictionary=_gear_catalog.call("config","Fabaos",221111001)
            if cfg.is_empty(): return false
            s["gear_config"]=cfg
        _gear_rows.append(s)
    set_meta("a11d_equipment_fixture",true)
    return true

func setup() -> void:
    if not get_meta("a11d_equipment_fixture",false): return
    super.setup()
    name="A11D_Formal_Owned_Equipment_CardDesc"
    _enable_fixture_tab()

func _enable_fixture_tab() -> void:
    var tab: Control=native_nodes.get("idPage2" if current_page==1 else "idPage1",null)
    if is_instance_valid(tab):
        var b: Button=tab.get_node_or_null("NativeButtonInput") as Button
        if is_instance_valid(b):
            b.disabled=false
            b.tooltip_text=""

func _activate_page(number: int) -> void:
    if number!=1 and number!=3: return
    if not get_meta("a11d_equipment_fixture",false): return
    _slot_report.clear()
    _equipment_ok=false
    super._activate_page(number)
    _enable_fixture_tab()

func next_by_original_swipe(_direction: int) -> void:
    _activate_page(3 if current_page==1 else 1)

func _rate_text(n: float) -> String:
    if n<=0: return ""
    # Exact Levels.GetRateString branches; the final <0.100 branch is unreachable.
    if n<0.0399: return "很低"
    if n<0.0699: return "有时"
    if n<0.1099: return "普通"
    if n<0.1999: return "容易"
    if n<0.3999: return "平常"
    if n<0.5499: return "经常"
    if n<0.7999: return "常常"
    if n<0.100: return "总是"
    return ""

func _sprite(nodes: Dictionary,key: String,path: String,shown: bool,gray: bool=false) -> bool:
    var node: Control=nodes.get(key,null)
    if not is_instance_valid(node): return false
    node.visible=shown
    if path.is_empty(): return true
    var tex: Texture2D=_asset(path)
    if tex==null: return false
    var pic: TextureRect=node.get_node_or_null("SourceTexture") as TextureRect
    if not is_instance_valid(pic):
        pic=TextureRect.new()
        pic.name="SourceTexture"
        node.add_child(pic)
    pic.texture=tex
    pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    pic.stretch_mode=TextureRect.STRETCH_KEEP
    pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
    pic.size=tex.get_size()
    # A7Q stores a texture-less sprite at its anchor point, with zero size.
    pic.position=(node.size-pic.size)*0.5
    if gray:
        var shader: Shader=Shader.new()
        shader.code="shader_type canvas_item; void fragment(){ vec4 c=texture(TEXTURE,UV); float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a); }"
        var material: ShaderMaterial=ShaderMaterial.new()
        material.shader=shader
        pic.material=material
    else: pic.material=null
    node.set_meta("a11d_gray",gray)
    return true

func _text_node(nodes: Dictionary,key: String,value: String,px: int,color: Color,shown: bool=true,anchor: Vector2=Vector2(0.5,0.5)) -> bool:
    var node: Control=nodes.get(key,null)
    if not is_instance_valid(node): return false
    node.visible=shown
    var lbl: Label=Label.new()
    lbl.name="A11D_Bound_"+key
    lbl.text=value
    lbl.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var font: Font=_fx_nodes[0].call("_a7k_font") as Font
    if font!=null: lbl.add_theme_font_override("font",font)
    lbl.add_theme_font_size_override("font_size",px)
    lbl.add_theme_color_override("font_color",color)
    node.add_child(lbl)
    lbl.size=lbl.get_minimum_size()
    lbl.position=-lbl.size*anchor
    return true

func _compose_page() -> void:
    if not _make_native(): return
    _slot_nodes.clear()
    for key in ["idNodeDingHun","idMidName","idMidJPName","idScreenMidBtn","idProtectBtnNode","idFabaoCover"]:
        var n: Control=native_nodes.get(key,null)
        if is_instance_valid(n): n.hide()
    var count: int=_gear_rows.size()
    var alternate: bool=count==2
    _source_timeline("TLZhuangbei_A_03" if alternate else "TLZhuangbei_A_01","idTopActionBG",0.5)
    _source_timeline("TLZhuangbei_A_02","idZhuangBeiSprite",0.73)
    if _fx_nodes.size()!=2: return
    var indexes: Array=[2,5,3,4,6,1] if alternate else [1,2,3,4,5,6]
    var timing: Array=[0.16,0.36,0.26,0.46,0.56,0.66]
    var fit: int=0
    var rate: float=0.0
    var special_active: bool=false
    var okay: bool=true
    var specials: Dictionary=_instance_view["desc"].get("spFabaoList",{})
    for i in range(6):
        var node_name: String="idSlot"+str(indexes[i])
        var slot: Control=native_nodes.get(node_name,null)
        if not is_instance_valid(slot): return
        _slot_nodes.append(slot)
        var prefab: Control=SOURCE_INHERIT.new()
        prefab.name="SourceUIFabaoBase_"+node_name
        prefab.position=Vector2.ZERO
        prefab.size=Vector2.ZERO
        prefab.mouse_filter=Control.MOUSE_FILTER_IGNORE
        slot.add_child(prefab)
        var loaded: bool=bool(prefab.call("configure","FabaoBase"))
        source_inherit_slots.append({"slot_id":node_name,"original_inherit":"/Model/Play/UIFabaoBase","parent_valid":prefab.get_parent()==slot,"configured":loaded,"source_count":int(prefab.get("source_expected")),"runtime_count":int(prefab.get("created_nodes")),"texture_count":int(prefab.get("created_textures"))})
        if not loaded: return
        slot.visible=i<count
        if i>=count: continue
        var row: Dictionary=_gear_rows[i]
        var rule: Dictionary=row["source_rule"]
        var equipped: bool=row["equipped"]
        var fb: Dictionary=row["fabao"]
        var cfg: Dictionary=row.get("gear_config",{})
        var locked: bool=not row["open"]
        var elem: String=rule["type"]
        var matched: bool=equipped and cfg.get("element_type")==elem
        var special: bool=false
        if equipped:
            for sp in specials.values():
                if sp is Dictionary and int(sp.get("id",-1))==int(fb["m_fabao_id"]): special=true
            if special: special_active=true
            if matched: fit+=1
            rate+=float(fb.get("rate",cfg["rate"]))
        var nodes: Dictionary=prefab.get("source_ids")
        var aux: bool=equipped and cfg.get("element_type") in ["xb","yb","tb"]
        var enchant: int=int(fb.get("m_enchant_level",0))
        var gz: int=int(floor(float(int(fb.get("m_fabao_id",0))%1000)/100.0))
        var color: String=str(cfg.get("color",""))
        var open_text: String=str(int(rule["level_req"]))+_lang(1) if locked else ""
        var level_text: String=str(int(fb.get("m_level",0))) if equipped and not aux and int(fb.get("m_level",0))>0 else ""
        var rate_text: String=_rate_text(float(fb.get("rate",cfg.get("rate",0.0)))) if equipped else ""
        okay=_sprite(nodes,"idGround","Res/UIPlay/bj-"+color+".png" if equipped else "Res/UIPlay/110x110card.png",true) and okay
        okay=_sprite(nodes,"idHeadImage","Res/Fabaos/MiniFabaos/"+str(cfg.get("c_icon",""))+".png" if equipped else "",equipped) and okay
        okay=_sprite(nodes,"idColor","Res/UIIcon/iconKuang/equie-"+color+".png" if equipped else "",equipped) and okay
        okay=_sprite(nodes,"idSlotType","Res/UIIcon/EquipType/elem-"+elem+".png",true,not matched) and okay
        for key in ["idType","idAdd","idSelect","idCanDo","idElemActive"]:
            okay=_sprite(nodes,key,"",false) and okay
        var active_loop: bool=false
        if matched:
            var active_owner: Control=nodes.get("idElemActive",null)
            if is_instance_valid(active_owner):
                var fx: Control=ElementLoop.new()
                fx.name="SourceElementLoop_A11E"
                active_owner.add_child(fx)
                active_loop=bool(fx.call("configure"))
                active_owner.visible=active_loop
            okay=active_loop and okay
        okay=_sprite(nodes,"idLock","",locked) and okay
        okay=_sprite(nodes,"idSpecial","",special) and okay
        okay=_sprite(nodes,"idKaiFaLevelDi","",equipped and not aux and enchant>=0) and okay
        for star in range(1,7):
            okay=_sprite(nodes,"idKaiFaLevel"+str(star),"",equipped and not aux and star<=enchant) and okay
        okay=_text_node(nodes,"idOpenLevel",open_text,20,Color("afafaf")) and okay
        okay=_text_node(nodes,"idLevel",level_text,20,Color.WHITE,equipped and not aux) and okay
        okay=_text_node(nodes,"idGaiZaoLevel","+"+str(gz),20,Color.WHITE,equipped and gz>0,Vector2(1,0.5)) and okay
        if equipped:
            var round_node: Control=nodes.get("idRound",null)
            if is_instance_valid(round_node): round_node.position=Vector2(165,95)
        okay=_text_node(nodes,"idRound",rate_text,20,Color("bdfff1"),true,Vector2(0.5,0.5) if equipped else Vector2(0,0.5)) and okay
        okay=_text_node(nodes,"idEffect","",22,Color("ffcd93"),true,Vector2(0,0.5)) and okay
        # A11E source loop is owned by the inherited slot, not a global timer.
        _slot_report.append({"slot":i,"owner":node_name,"locked":locked,"open_text":open_text,"type":elem,"matched":matched,"equipped":equipped,"instance_id":int(fb.get("m_fabao_inst_id",0)),"level_text":level_text,"rate_text":rate_text,"enchant_level":enchant,"enchant_props":[fb.get("m_enchant_prop_id1"),fb.get("m_enchant_prop_id2"),fb.get("m_enchant_prop_id3")],"special":special,"active_loop":"SOURCE_LOOP" if active_loop else "OFF"})
        slot.scale=Vector2.ZERO
        var tw: Tween=slot.create_tween()
        tw.tween_interval(0.5+float(timing[i]))
        tw.tween_property(slot,"scale",Vector2.ONE,0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    var lower: Control=_fx_nodes[1]
    var rule: Dictionary=_instance_view["desc"]["slotList"]
    var val: float=float(rule["val"])*100.0
    if fit>0 and fit<count: val=val*fit/count
    var rate_num: float=rate*100.0
    var rate_str: String=str(int(rate_num)) if rate_num==floor(rate_num) else str(rate_num)
    _source_text(lower,"idZhuangbei_zi_A_01",rate_str+"%","SCCard.GetFabaosRate",25,-120)
    _source_text(lower,"idZhuangbei_zi_A_02",_buff(rule["type"])+str(int(floor(val)))+"% ("+str(fit)+"/"+str(count)+")","UICardDesc.UseComposeView",25,-120,210,40,fit==0)
    _source_text(lower,"idZhuangbei_zi_A_03",_identity["special_name"] if specials.has("$n:1") else _lang(2),"UICardDesc.UseComposeView",25,-120,210,40,not special_active)
    if fit>0: _set_bound_color(lower,"idZhuangbei_zi_A_02",Color("ffd15f"))
    if special_active: _set_bound_color(lower,"idZhuangbei_zi_A_03",Color("ffd15f"))
    _equipment_ok=okay and info_unresolved.is_empty() and _slot_report.size()==count

func equipment_report() -> Dictionary:
    return {"ok":_equipment_ok,"slots":_slot_report.duplicate(true),"scope":"EQUIPMENT_FIXTURE_READONLY","gameplay_authorized":false,"master_blocked":14}
