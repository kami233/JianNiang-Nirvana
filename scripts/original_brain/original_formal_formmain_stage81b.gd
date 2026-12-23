extends Control
# Active FormMain (BottomMenu.idZhenXing), NOT the old ShowDesc(2) child.
# Detached fixture or unavailable formation only. Never write player state/options.
signal close_requested
signal queue_opened(owner: Control)
signal queue_closed(owner: Control)
var _queue: Control
var _queue_busy: bool=false
var _queue_forms: Dictionary={}
var _queue_form_id: int=0
var _queue_form_count: int=-1
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const H: float=1028.0
const INNER: Vector2=Vector2(577,483)
const CENTERS=[Vector2(60,32),Vector2(60,184),Vector2(60,334),Vector2(519,32),Vector2(519,184),Vector2(519,334)]
var _catalog: RefCounted=Catalog.new()
var _missing: Array[String]=[]
var _static_missing: Array[String]=[]
var _cards: Array=[]
var _level: int=-1
var _selected: int=-1
var _panel: Control
var _roster: HBoxContainer
var _cover: Control
var _report: Dictionary={}
var _last_intent: String=""

func _tex(rel: String) -> Texture2D:
    return preload("res://scripts/original_brain/original_ccl_runtime.gd").tex(rel)
func _node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new(); n.name=id; n.position=xy; n.size=wh
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.add_child(n); return n

func _image(p: Control,id: String,rel: String,point: Vector2,anchor: Vector2=Vector2(0.5,0.5),sc: float=1.0,wh: Vector2=Vector2.ZERO) -> TextureRect:
    var n:=TextureRect.new(); n.name=id; n.texture=_tex(rel)
    n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode=TextureRect.STRETCH_SCALE
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null: n.size=wh if wh!=Vector2.ZERO else n.texture.get_size()*sc
    n.position=point-n.size*anchor; p.add_child(n); return n

func _label(p: Control,id: String,value: String,point: Vector2,px: int,col: String,anchor: Vector2=Vector2(0.5,0.5),font_rel: String="UIFont/fzzy.ttf") -> Label:
    var n:=Label.new(); n.name=id; n.text=value; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var path: String="res://legacy_res/"+font_rel
    if ResourceLoader.exists(path):
        var f: Font=load(path) as Font
        if f!=null: n.add_theme_font_override("font",f)
    elif not _missing.has(font_rel): _missing.append(font_rel)
    n.add_theme_font_size_override("font_size",px); n.add_theme_color_override("font_color",Color(col))
    p.add_child(n); n.size=n.get_minimum_size(); n.position=point-n.size*anchor; return n

func _button(p: Control,id: String,rel: String,point: Vector2,wh: Vector2,action: Callable,disabled: bool=false) -> TextureButton:
    var b:=TextureButton.new(); b.name=id; b.texture_normal=_tex(rel); b.texture_disabled=b.texture_normal
    b.ignore_texture_size=true; b.stretch_mode=TextureButton.STRETCH_SCALE; b.size=wh; b.position=point-wh*0.5
    b.disabled=disabled; b.pressed.connect(action); p.add_child(b); return b

func _clear(p: Node) -> void:
    if p==_cover:
        _gesture_cleanup(); _finish_unload_confirm(false)
    for child in p.get_children():
        p.remove_child(child); child.queue_free()

func configure() -> void:
    name="NativePage_FormMain_A11O1A"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_IGNORE
    _panel=_node(self,"UIFormMain",Vector2.ZERO,Vector2(640,H)); _panel.mouse_filter=Control.MOUSE_FILTER_STOP
    # UIFormMain root LeftBottom(0,110), height 100%-110. Default Scale9 thirds is an explicit adapter.
    var bg:=NinePatchRect.new(); bg.name="idRootScale9"; bg.texture=_tex("UIPlay/k-scale.png"); bg.size=_panel.size
    if bg.texture!=null:
        bg.patch_margin_left=int(bg.texture.get_width()/3.0); bg.patch_margin_right=bg.patch_margin_left
        bg.patch_margin_top=int(bg.texture.get_height()/3.0); bg.patch_margin_bottom=bg.patch_margin_top
    bg.mouse_filter=Control.MOUSE_FILTER_IGNORE; _panel.add_child(bg)
    _image(_panel,"idBackground","UIPlay/FormMain/FormMain_bk.jpg",Vector2.ZERO,Vector2.ZERO)
    _image(_panel,"idAnnouncementBG","UIPlay/FormMain/gonggaodi.png",Vector2.ZERO,Vector2.ZERO)
    var up: Control=_node(_panel,"idEquipUp",Vector2(0,34),Vector2(640,260))
    _image(up,"idStrip1","UIPlay/FormMain/FormMain_up.png",Vector2(0,117),Vector2(0,1))
    _image(up,"idStrip2","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var scroll:=ScrollContainer.new(); scroll.name="idTitleView"; scroll.position=Vector2(90,113-110); scroll.size=Vector2(640*0.69,110)
    scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; up.add_child(scroll)
    _roster=HBoxContainer.new(); _roster.name="idTitleCells"; _roster.add_theme_constant_override("separation",0); scroll.add_child(_roster)
    # idEquipContent is a centered Node without Content: immediate parent extent is zero.
    # -3% of that extent is zero, retain -34. Native CCLReader fallback remains unverified.
    _cover=_node(_panel,"idEquipContent",Vector2(0,H*0.5+34-647*0.5),Vector2(640,647))
    var gear: TextureRect=_image(_panel,"idRightUpSpr","UIPlay/FormMain/FormMain_chilun_1.png",Vector2(640,34),Vector2(1,0)); gear.z_index=111
    var left: TextureRect=_image(_panel,"idLeftUpSpr","UIPlay/FormMain/FM_Left_1.png",Vector2(0,34),Vector2.ZERO); left.z_index=111
    var back: TextureButton=_button(_panel,"idClose","UIPlay/btn-back.png",Vector2(60,81),Vector2(65,72),func(): _back_or_close()); back.z_index=113
    var queue: TextureButton=_button(_panel,"idListBtn","UIPlay/FormMain/FormMain_duiliebtn.png",Vector2(580,74),Vector2(75,75),func(): _open_queue()); queue.z_index=112
    _static_missing=_missing.duplicate()
    _rebuild()

# In-memory projection fixture, not a live formation. Unknown data fails closed.
func bind_fixture(rows: Array,level: int) -> bool:
    _o7c_state={}
    if has_meta("o7c_generation"): remove_meta("o7c_generation")
    _invalidate_wearing_page()
    _wearing_known=false; _wearing_rows=[]
    _update_unload_button()
    if level<1 or level>100 or rows.size()>6: return false
    var projected: Array=[]; var ids: Array=[]; var equipment_ids: Array=[]
    for raw in rows:
        if not raw is Dictionary: return false
        var iid: int=int(raw.get("instance_id",0)); var cid: int=int(raw.get("card_id",0)); var lv: int=int(raw.get("level",0))
        if iid<=0 or ids.has(iid): return false
        var cfg: Dictionary=_catalog.call("config","Cards",cid); var desc: Dictionary=_catalog.call("config","CardDesc",cid)
        if cfg.is_empty() or desc.is_empty() or lv<1 or lv>int(cfg.get("level_max",0)): return false
        var slotlist: Dictionary=desc.get("slotList",{}); var slots: Array=[]
        for i in range(6):
            var rule: Dictionary=slotlist.get("$n:"+str(i+1),{})
            if not rule.is_empty(): slots.append(rule.duplicate(true))
        # Original CardDesc p15830110: non-indexed break/val table, #slotList=0.
        var t2_zero: bool=OS.get_environment("JN_O13_STAGE93D6T2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_STAGE93D6T1_EXPLICIT_TEST")=="1" and iid==935 and cid==158301102 and slots.is_empty() and slotlist.get("type")=="break" and is_equal_approx(float(slotlist.get("val",0.0)),0.394) and raw.get("gear",{}).is_empty()
        var t3_zero: bool=false
        # T3H: read-only, exact private live owner; no T2 write switch.
        if OS.get_environment("JN_O13_STAGE93D6T3_EXPLICIT_TEST")=="1" and has_method("bind_a11_account") and iid==935 and slots.is_empty() and slotlist.get("type")=="break" and raw.get("gear",{}).is_empty():
            var owner: RefCounted=get("_account") as RefCounted
            if owner!=null and owner.has_method("support93_ui_read_scope") and owner.call("support93_ui_read_scope") and (not owner.call("support93_ui_scope") or (owner.has_method("t5b4a_support_entry") and owner.call("t5b4a_support_entry"))):
                var live: Dictionary=owner.call("account_view")
                var gen: int=int(live.get("generation",0))
                var stage_ok: bool=(gen>=205 and gen<=211 and cid==158301102 and lv==25+maxi(0,gen-206) and is_equal_approx(float(slotlist.get("val",0.0)),0.394)) or (gen==212 and cid==158301202 and lv==30 and is_equal_approx(float(slotlist.get("val",0.0)),0.418))
                if ((owner.has_method("t5b2_view_scope") and owner.call("t5b2_view_scope") and gen in [205,206,207,208,209,210,211,212,213]) or (owner.has_method("t5b3c_read_scope") and owner.call("t5b3c_read_scope")) or (owner.has_method("t5b3d_read_scope") and owner.call("t5b3d_read_scope")) or (owner.has_method("b4d_ui_read_scope") and owner.call("b4d_ui_read_scope"))) and cid==158301102 and lv==25 and is_equal_approx(float(slotlist.get("val",0.0)),0.394): stage_ok=true
                if stage_ok:
                    for live_card in live.get("state",{}).get("cards",[]):
                        if int(live_card.get("m_card_inst_id",0))==iid and int(live_card.get("m_card_id",0))==cid and int(live_card.get("m_level",0))==lv and live_card.get("m_slots",[]).is_empty():
                            t3_zero=true
                    print("93D6T3H_FORMMAIN_ZERO "+JSON.stringify({"generation":gen,"iid":iid,"cid":cid,"level":lv,"source_val":slotlist.get("val"),"allowed":t3_zero}))
        if not (slots.size() in [2,6]) and not t2_zero and not t3_zero: return false
        var gear: Dictionary={}
        for k in raw.get("gear",{}):
            var index: int=int(k)
            if index<0 or index>=slots.size() or gear.has(index): return false
            if not raw["gear"][k] is Dictionary: return false
            var e: Dictionary=raw["gear"][k]; var ec: Dictionary=_catalog.call("config","Fabaos",int(e.get("id",0)))
            var eid: int=int(e.get("instance_id",0)); var elv: int=int(e.get("level",0))
            if ec.is_empty() or eid<=0 or equipment_ids.has(eid) or elv<1 or elv>int(ec.get("lvlimit",0)) or lv<int(slots[index]["level_req"]): return false
            equipment_ids.append(eid); gear[index]={"config":ec,"instance_id":eid,"level":elv,"enchant":int(e.get("enchant",-1))}
        ids.append(iid); projected.append({"iid":iid,"config":cfg,"desc":desc,"slots":slots,"level":lv,"gear":gear,"stats":_catalog.call("base_card",cid,lv)})
    _cards=projected; _level=level; _selected=0 if not _cards.is_empty() else -1
    _rebuild(); return true

func _count() -> int:
    if _level<0: return 0
    return mini(11,6+int(ceil(float(_level-30)/10.0))) if _level>30 else 6

func _locked(index: int) -> String:
    if _level<=8 and index==3: return "9级开启"
    if _level<=14 and index==4: return "15级开启"
    if index>=5 and _level<index*10-20: return str(index*10-20)+"级开启"
    return ""

func _select(index: int) -> void:
    if index<0 or index>=_cards.size(): return
    _selected=index; _rebuild()

func _gray(pic: TextureRect) -> void:
    var sh:=Shader.new(); sh.code="shader_type canvas_item; void fragment(){ vec4 c=texture(TEXTURE,UV); float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(g,g,g,c.a); }"
    var mat:=ShaderMaterial.new(); mat.shader=sh; pic.material=mat

func _rebuild() -> void:
    _missing=_static_missing.duplicate(); _clear(_roster); _clear(_cover)
    for i in range(_count()):
        var cell:=Control.new(); cell.name="FormCell_"+str(i); cell.custom_minimum_size=Vector2(110,110); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; _roster.add_child(cell)
        var b: TextureButton=_button(cell,"idSprite","UIPlay/110x110card.png",Vector2(55,55),Vector2(110,110),func(): _select(i),i>=_cards.size())
        if i<_cards.size():
            var roster_row: Dictionary=_cards[i]; var cfg: Dictionary=roster_row["config"]; var color: String=str(cfg["color"])
            _image(b,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55)); _image(b,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(55,55))
            _image(b,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
            _label(b,"idLevel",str(roster_row["level"]),Vector2(25,95),20,"fffbf0",Vector2(0.5,0.5),"UIFont/zhujiemiantili20haowei.fnt")
            _image(b,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(95,15),Vector2(0.5,0.5),0.7)
            # UIFormMainCell.SetBtn: first five occupied cells main, later support. Empty cells hide both.
            _image(cell,"idFriendType" if i<5 else "idFormType","UIPlay/FormMain/zhuli.png" if i<5 else "UIPlay/FormMain/zhiyuan.png",Vector2(90,87))
            if i==_selected:
                var select: TextureRect=_image(cell,"idSelect","UIPlay/110x110cover.png",Vector2(54,55),Vector2(0.5,0.5),1.1)
                select.set_meta("source_z_order",1000) # local ordering, not global modal priority
        else:
            var lock: String=_locked(i)
            if not lock.is_empty(): _label(cell,"idOpenLevel",lock,Vector2(55,55),20,"bdfff1")
            else:
                var add_top: TextureRect = _image(cell,"idAdd","UIPlay/DeskTop/add.png",Vector2(55,55))
                if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
                    var tw_top: Tween = add_top.create_tween().set_loops()
                    tw_top.tween_property(add_top, "modulate:a", 0.25, 0.9); tw_top.tween_property(add_top, "modulate:a", 1.0, 0.9)
                    var plus_hit := Button.new(); plus_hit.flat = true; plus_hit.size = cell.size; plus_hit.focus_mode = Control.FOCUS_NONE
                    plus_hit.pressed.connect(func():
                        var ch_b: BaseButton = find_child("idChange", true, false) as BaseButton
                        if ch_b == null: ch_b = find_child("idBtnChange", true, false) as BaseButton
                        if ch_b == null:
                            for bb in find_children("*", "TextureButton", true, false):
                                var lb_c: Label = bb.find_child("*", true, false) as Label
                                if lb_c != null and "变更" in lb_c.text.replace(" ", ""): ch_b = bb as BaseButton; break
                        if ch_b != null and not ch_b.disabled: ch_b.pressed.emit()
                    )
                    cell.add_child(plus_hit)
    var row: Dictionary=_cards[_selected] if _selected>=0 else {}
    var slots: Array=row.get("slots",[]); var count: int=slots.size() if not row.is_empty() else 6
    _image(_cover,"idEquipBG","UIPlay/FormMain/FM_infoBG_"+str(count)+".png",Vector2(320,647*0.5-30))
    _image(_cover,"idJibanBG","UIPlay/FormMain/jiban_BG.png",Vector2(320,627))
    _image(_cover,"idJibanDecor","UIPlay/FormMain/FormMain_jiban.png",Vector2(28,574),Vector2(0,0.5))
    _image(_cover,"idClip","UIPlay/FormMain/FM_clip.png",Vector2(283,627))
    _image(_cover,"idPowerDecor","UIPlay/FormMain/FormMain_zhandouli.png",Vector2(472,610),Vector2(0,0.5))
    var inner: Control=_node(_cover,"idFabaoCover",(Vector2(640,647)-INNER)*0.5,INNER)
    _portrait(inner,row)
    var drawn: Array=[]
    for i in range(6):
        var center: Vector2=CENTERS[i]
        if count==2 and i<2: center=Vector2(60 if i==0 else 519,184)
        var cell: Control=_node(inner,"idItem"+str(i+1),center-Vector2(55,55),Vector2(110,110))
        cell.visible=i<count; cell.set_meta("cocos_center",Vector2(center.x,483-center.y))
        if i>=count: continue
        _slot(cell,row,i)
        drawn.append({"slot":i,"center":[center.x,center.y],"locked":not row.is_empty() and int(row["level"])<int(slots[i]["level_req"]),"equipped":row.get("gear",{}).has(i)})
    for i in range(3):
        var btn: TextureButton=_button(_cover,["idLianGong","idTupo","idBtnForm"][i],"UIPlay/btn-1-dis.png",Vector2(140+180*i,707),Vector2(174,68),func(): _last_intent="TRANSACTION_BLOCKED",true)
        _label(btn,"idText",["升 级","突 破","变 更"][i],Vector2(87,34),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    if not row.is_empty() and not row["gear"].is_empty():
        _unload_button(inner)
    _report={"scope":"DETACHED_CONFIG_FIXTURE" if _level>=0 else "FORMATION_UNAVAILABLE","selected":int(row.get("iid",-1)),"slots":drawn,"cell_count":_count(),"missing":_missing.duplicate(),"master_blocked":14,"gameplay_authorized":false,"stats_scope":"SOURCE_BASE_ONLY" if not row.is_empty() else "UNKNOWN"}
    print("A11O1A_FORM_REPORT "+JSON.stringify(_report))

func _portrait(p: Control,row: Dictionary) -> void:
    # FormMain's nested 260x400 ScrollView, Menu y=60; scene_id=1 crop from UICardLargeBase.lua.
    var clip: Control=_node(p,"idPortraitClip",Vector2(157.5,-2.5),Vector2(260,400)); clip.clip_contents=true
    var card: Control=_node(clip,"idMainCard",Vector2(35,20),Vector2(190,240)); var center:=Vector2(95,120)
    var cfg: Dictionary=row.get("config",{}); var color: String=str(cfg.get("color",""))
    _image(card,"idBack","UIPlay/card_backg.png" if row.is_empty() else "UIQuality/card_backg_"+color+".png",center,Vector2(0.5,0.5),0.63)
    if not row.is_empty():
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_0.png")
        if tex!=null:
            var region:=AtlasTexture.new(); region.atlas=tex; region.region=Rect2(tex.get_width()*0.5-96,tex.get_height()*0.5-350,180,260)
            var pic:=TextureRect.new(); pic.name="idHeadImg"; pic.texture=region; pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; pic.size=Vector2(180,260); pic.position=Vector2(5,-13); pic.mouse_filter=Control.MOUSE_FILTER_IGNORE; card.add_child(pic)
    _image(card,"idColor","UIQuality/color_null.png" if row.is_empty() else "UIQuality/colorB-"+color+".png",center,Vector2(0.5,0.5),0.6 if row.is_empty() else 0.63)
    if row.is_empty(): return
    _image(card,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(24,4))
    for i in range(mini(5,int(cfg["c_star"]))): _image(card,"idStarCon"+str(i+1),"UIPlay/CardList/star-nor.png",Vector2(27,42+28*i))
    _label(card,"idLevel","Lv."+str(row["level"]),Vector2(53,232),20,"ffffff",Vector2(0,0.5),"UIFont/zhujiemiantili20haowei.fnt")
    _label(p,"idName",str(cfg["name"]),Vector2(288.5,-34.5),25,"000000")
    var stats: Dictionary=row["stats"]
    for i in range(3):
        var icon: TextureRect=_image(p,["idTypeHp","idTypeAtt","idTypeDef"][i],["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][i],Vector2(186,328+26*i),Vector2(0.5,0.5),0.9)
        var stat_label: Label=_label(p,["idValueHp","idValueAtt","idValueDef"][i],["血量: ","攻击: ","防御: "][i]+str(stats.get(["hp","att","def"][i],"")),Vector2(icon.position.x+36,328+26*i),25,"fffbf0",Vector2(0,0.5))
        stat_label.scale=Vector2(0.9,0.9); stat_label.position.y=328+26*i-stat_label.size.y*0.45
        icon.z_index=11; stat_label.z_index=11

func _rate_text(rate: float) -> String:
    if rate<=0: return ""
    if rate<0.0399: return "很低"
    if rate<0.0699: return "有时"
    if rate<0.1099: return "普通"
    if rate<0.1999: return "容易"
    if rate<0.3999: return "平常"
    if rate<0.5499: return "经常"
    if rate<0.7999: return "常常"
    if rate<0.100: return "总是" # preserved source dead branch
    return ""

func _slot(cell: Control,row: Dictionary,i: int) -> void:
    _image(cell,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    if row.is_empty(): return
    var rule: Dictionary=row["slots"][i]; var gear: Dictionary=row["gear"].get(i,{}); var locked: bool=int(row["level"])<int(rule["level_req"])
    if not gear.is_empty():
        var cfg: Dictionary=gear["config"]; var color: String=str(cfg["color"])
        _image(cell,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55)); _image(cell,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
        if not (str(cfg["element_type"]) in ["xb","yb","tb"]):
            var en: int=int(gear["enchant"])
            if en>=0:
                var strip: TextureRect=_image(cell,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1))
                for j in range(mini(en,6)): _image(strip,"idKaiFaLevel"+str(j+1),"UIIcon/kf_level_star.png",Vector2(0,strip.size.y-12*j),Vector2(0,1))
        _image(cell,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
        if not (str(cfg["element_type"]) in ["xb","yb","tb"]):
            _label(cell,"idLevel",str(gear["level"]),Vector2(18,96),20,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/20fangzheng.fnt")
        var gz: int=int(floor(float(int(cfg["id"])%1000)/100.0))
        if gz>0: _label(cell,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"ffffff",Vector2(1,0.5),"UIFont/a11g2/20fangzheng.fnt")
        var rate: float=float(cfg.get("rate",0))
        var rt: String=_rate_text(rate)
        if not rt.is_empty():
            var rate_label: Label=_label(cell,"idRound",rt,Vector2(35,95),20,"bdfff1",Vector2(0,0.5)); rate_label.z_index=2
        for sp in row["desc"].get("spFabaoList",{}).values():
            if sp is Dictionary and int(sp.get("id",-1))==int(cfg["id"]):
                _image(cell,"idSpecial","UIPlay/110x110special.png",Vector2(55,55)); break
    elif not locked:
        var add: TextureRect=_image(cell,"idAdd","UIPlay/DeskTop/add.png",Vector2(55,55))
        var tween:=add.create_tween().set_loops(); tween.tween_property(add,"modulate:a",0.0,1.0); tween.tween_property(add,"modulate:a",1.0,1.0)
    if locked:
        _image(cell,"idLock","UIIcon/icon_protected.png",Vector2(55,55))
        _label(cell,"idOpenLevel",str(int(rule["level_req"]))+"级开启",Vector2(55,90),20,"afafaf")
    var elem: TextureRect=_image(cell,"idSlotType","UIIcon/EquipType/elem-"+str(rule["type"])+".png",Vector2(95,17))
    if gear.is_empty() or str(gear["config"]["element_type"])!=str(rule["type"]): _gray(elem)
    _wearing_slot_hit(cell,i)

func report() -> Dictionary:
    var r: Dictionary=_report.duplicate(true); r["missing"]=_missing.duplicate(); return r

# A11O1C: FormMain.idListBtn -> SelectForm under idSelectSpr. Local snapshots only.
func set_queue_fixture(forms: Dictionary,form_count: int) -> bool:
    if _level<1 or is_instance_valid(_queue) or form_count<2 or form_count%2!=0: return false
    _queue_forms=forms.duplicate(true); _queue_form_count=form_count
    return true

func _queue_header(form_id: int) -> void:
    if not is_instance_valid(_queue): return
    for id in ["idAttack","idDef"]:
        var old: Node=_panel.get_node_or_null(id)
        if old!=null: _panel.remove_child(old); old.queue_free()
    if _queue.call("is_support"): return
    var attack: bool=form_id%2==0
    var path: String="UIPlay/FormMain/btn_fangyu_nor.png" if attack else "UIPlay/FormMain/btn_gongji_nor.png"
    var btn: TextureButton=_button(_panel,"idDef" if attack else "idAttack",path,Vector2(575,89),Vector2(129,111),func(): _queue.call("change_form",1 if attack else 0))
    btn.texture_pressed=_tex(path.replace("_nor.png","_sel.png")); btn.z_index=113

func _open_queue() -> void:
    if is_instance_valid(_unload_modal): return
    _gesture_cleanup()
    if _queue_busy or is_instance_valid(_queue): return
    var q: Control=load("res://scripts/original_brain/original_formal_selectform_stage81d.gd").new()
    var iid: int=int(_cards[_selected]["iid"]) if _selected>=0 else -1
    var anchor: Control=_node(_panel,"idSelectSpr",Vector2(0,204.5),Vector2(640,647)); anchor.z_index=112
    anchor.add_child(q)
    if not q.call("setup",_queue_forms,_level,_queue_form_id,false,iid,false,_queue_form_count): _panel.remove_child(anchor); anchor.queue_free(); return
    _queue=q; q.position=Vector2(640,50)
    var up: Control=_node(_panel,"idSelectUp",Vector2(0,34),Vector2(640,260)); up.z_index=1
    _image(up,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var title: TextureRect=_image(up,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
    _label(title,"idTitleLabel","队 列",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    (_panel.get_node("idListBtn") as Control).hide()
    q.connect("form_changed",_queue_header)
    _queue_header(_queue_form_id)
    _queue_busy=true; queue_opened.emit(q)
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",-640.0,0.2)
    t.tween_property(_cover,"position:x",-640.0,0.2)
    t.tween_property(q,"position:x",0.0,0.2)
    await t.finished
    _queue_busy=false

func _back_or_close() -> void:
    if _queue_busy: return
    if not is_instance_valid(_queue): close_requested.emit(); return
    _queue_busy=true
    var q: Control=_queue; var info: Dictionary=q.call("report")
    _queue_form_id=int(info["form_id"])
    for id in ["idAttack","idDef","idSelectUp"]:
        var n: Node=_panel.get_node_or_null(id)
        if n!=null: _panel.remove_child(n); n.queue_free()
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",0.0,0.2)
    t.tween_property(_cover,"position:x",0.0,0.2)
    t.tween_property(q,"position:x",640.0,0.2)
    await t.finished
    # Only an explicitly known snapshot can replace this preview's selected rows.
    if info["scope"]=="DETACHED_FORM_SNAPSHOT":
        var rows: Array=q.call("_active_rows")
        if bind_fixture(rows,_level):
            for i in range(_cards.size()):
                if int(_cards[i]["iid"])==int(info["selected"]): _select(i); break
    queue_closed.emit(q)
    var anchor: Node=q.get_parent(); _panel.remove_child(anchor); anchor.queue_free(); _queue=null
    (_panel.get_node("idListBtn") as Control).show(); _queue_busy=false

# A11O2: detached full-inventory witness, deliberately not a player-state bridge.
const WearingRules=preload("res://scripts/original_brain/original_wearing_rules_stage82.gd")
var _wearing_rows: Array=[]
var _wearing_known: bool=false

func _wearing_main_mode() -> bool:
    return name!="NativePage_FormBattle_A11O1B"

func _wearing_card() -> Dictionary:
    return _cards[_selected] if _selected>=0 and _selected<_cards.size() else {}

func bind_wearing_inventory_fixture(rows: Array) -> bool:
    _o7c_state={}
    if has_meta("o7c_generation"): remove_meta("o7c_generation")
    _invalidate_wearing_page()
    # Clear a previous witness even if the new one fails. Only explicitly complete
    # snapshots may be supplied; do not infer bag contents from the current roster.
    _wearing_known=false; _wearing_rows=[]
    _update_unload_button()
    if _level<1: return false
    var seen: Dictionary={}; var occupied: Dictionary={}; var result: Array=[]
    for raw in rows:
        if not raw is Dictionary: return false
        var iid: int=int(raw.get("instance_id",0)); var fid: int=int(raw.get("id",0))
        var lv: int=int(raw.get("level",0)); var host: int=int(raw.get("host",-1)); var slot: int=int(raw.get("slot",-2))
        var cfg: Dictionary=_catalog.call("config","Fabaos",fid)
        if iid<=0 or iid>4294967295 or seen.has(iid) or cfg.is_empty() or lv<1 or lv>int(cfg.get("lvlimit",0)) or host<0 or host>4294967295: return false
        if (host==0 and slot!=-1) or (host>0 and (slot<0 or slot>5)): return false
        var key: String=str(host)+":"+str(slot)
        if host>0 and occupied.has(key): return false
        if host>0: occupied[key]=iid
        var e: Dictionary={"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":lv,"m_host":host,"m_slot":slot,"color":str(cfg["color"]),"element_type":str(cfg["element_type"]),"skill":str(cfg.get("skill",""))}
        seen[iid]=e; result.append(e)
    for card in _cards:
        for slot in card["gear"]:
            var g: Dictionary=card["gear"][slot]; var eid: int=int(g["instance_id"])
            var e: Dictionary=seen.get(eid,{})
            if e.is_empty() or int(e["m_host"])!=int(card["iid"]) or int(e["m_slot"])!=int(slot) or int(e["m_fabao_id"])!=int(g["config"]["id"]) or int(e["m_level"])!=int(g["level"]): return false
        for e in result:
            if int(e["m_host"])==int(card["iid"]) and not card["gear"].has(int(e["m_slot"])): return false
    _wearing_rows=result; _wearing_known=true; _update_unload_button(); return true

func wearing_route_preview(slot: int) -> String:
    return WearingRules.route(_wearing_card(),slot,_wearing_rows,_wearing_main_mode(),_wearing_known)

func wearing_candidates_preview(slot: int, filter_type: Variant) -> Dictionary:
    var row: Dictionary=_wearing_card()
    if not _wearing_known or not WearingRules.unlocked(row,slot): return {"status":"UNAVAILABLE","rows":[]}
    var current: Dictionary=row["gear"].get(slot,{})
    return {"status":"DETACHED_ONLY","rows":WearingRules.candidates(_wearing_rows,filter_type,int(current.get("instance_id",-1)),_wearing_main_mode())}

func wearing_equip_preview(slot: int,eid: int,filter_type: Variant) -> Dictionary:
    var result: Dictionary=wearing_candidates_preview(slot,filter_type)
    for e in result["rows"]:
        if int(e["m_fabao_inst_id"])==eid: return WearingRules.equip(_wearing_card(),slot,e)
    return WearingRules.blocked("CANDIDATE_UNAVAILABLE")

func wearing_drag_preview(source: int,target: int,delta: Vector2) -> Dictionary:
    return WearingRules.drag(_wearing_card(),source,target,delta)

func wearing_unequip_preview(slot: int) -> Dictionary:
    return WearingRules.unequip(_wearing_card(),slot)

func wearing_unequip_all_preview(confirmed: bool) -> Dictionary:
    return WearingRules.unequip_all(_wearing_card(),confirmed)

# A11O2A: child page of the formal wearing host, never a new public entry.
const WearingCandidates=preload("res://scripts/original_brain/original_wearing_candidates_stage82a.gd")
var _wearing_page: Control
var _wearing_panel_was_visible: bool=false

func _wearing_slot_hit(cell: Control,i: int) -> void:
    if not WearingRules.unlocked(_wearing_card(),i): return
    var hit:=Button.new(); hit.name="idWearingTap"; hit.flat=true; hit.size=Vector2(110,110); hit.focus_mode=Control.FOCUS_NONE
    hit.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND; cell.add_child(hit)
    hit.pressed.connect(Callable(self,"_open_wearing_candidates").bind(i))

func _open_wearing_candidates(slot: int) -> bool:
    if is_instance_valid(_unload_modal): return false
    _gesture_cleanup()
    if is_instance_valid(_wearing_page): return false
    if not _wearing_known:
        _last_intent="INVENTORY_UNKNOWN"; return false
    var route: String=wearing_route_preview(slot)
    _last_intent=route
    if route not in ["WEARING_LIST","RESEARCH_LIST"]: return false
    if _queue_busy or is_instance_valid(_queue) or not _panel.is_visible_in_tree(): return false
    # Dynamic load avoids a preload cycle with the candidate-list base renderer.
    var v: Control
    if route=="RESEARCH_LIST":
        v=load("res://scripts/original_brain/original_wearing_research_stage83a.gd").new()
    else:
        v=WearingCandidates.new()
    add_child(v)
    if not bool(v.call("configure",self,slot)):
        remove_child(v); v.queue_free(); return false
    if not _o7c_state.is_empty():
        var method: String="bind_research_stock_fixture" if route=="RESEARCH_LIST" else "bind_internal_stock_fixture"
        if not bool(v.call(method,int(_o7c_state["money"]),_o7c_state["counts"])):
            remove_child(v); v.queue_free(); return false
        v.set_meta("o7c_generation",_o7c_state["generation"])
    _wearing_page=v; _wearing_panel_was_visible=_panel.visible; _panel.hide()
    return true

func _close_wearing_candidates(v: Control) -> void:
    if not is_instance_valid(_wearing_page) or v!=_wearing_page: return
    v.hide(); remove_child(v); v.queue_free(); _wearing_page=null
    if is_instance_valid(_panel): _panel.visible=_wearing_panel_was_visible

func _invalidate_wearing_page() -> void:
    _gesture_cleanup(); _finish_unload_confirm(false)
    if is_instance_valid(_wearing_page): _close_wearing_candidates(_wearing_page)

# A11O2B: mouse gesture adapter. Original threshold is sticky across MOVED events.
var _drag_source: int=-1
var _drag_origin: Vector2=Vector2.ZERO
var _drag_crossing: Vector2=Vector2.ZERO
var _drag_moved: bool=false
var _drag_ghost: Control
var _drag_hidden: Array[Control]=[]
var _gesture_intent: Dictionary={}
var _unload_modal: Control
var _unload_witness: Dictionary={}

func _gesture_cell(slot: int) -> Control:
    if not is_instance_valid(_cover) or slot<0 or slot>=6: return null
    return _cover.find_child("idItem"+str(slot+1),true,false) as Control

func _gesture_available() -> bool:
    return _wearing_known and is_instance_valid(_panel) and _panel.is_visible_in_tree() and is_instance_valid(_cover) and _cover.is_visible_in_tree() and not _queue_busy and not is_instance_valid(_queue) and not is_instance_valid(_wearing_page) and not is_instance_valid(_unload_modal)

func _gesture_hit(point: Vector2) -> int:
    for i in range(6):
        var cell: Control=_gesture_cell(i)
        if cell!=null and cell.is_visible_in_tree():
            var local: Vector2=cell.get_global_transform_with_canvas().affine_inverse()*point
            if Rect2(Vector2.ZERO,cell.size).has_point(local): return i
    return -1

func _gesture_point(point: Vector2) -> Vector2:
    return _cover.get_global_transform_with_canvas().affine_inverse()*point

func _gesture_cleanup() -> void:
    for n in _drag_hidden:
        if is_instance_valid(n): n.show()
    _drag_hidden.clear()
    if is_instance_valid(_drag_ghost):
        _drag_ghost.hide()
        if _drag_ghost.get_parent()!=null: _drag_ghost.get_parent().remove_child(_drag_ghost)
        _drag_ghost.queue_free()
    _drag_ghost=null; _drag_source=-1; _drag_moved=false; _drag_crossing=Vector2.ZERO

func _gesture_start(slot: int,point: Vector2) -> void:
    _gesture_cleanup(); _gesture_intent={}
    _drag_source=slot; _drag_origin=_gesture_point(point)

func _gesture_motion(point: Vector2) -> void:
    if _drag_source<0: return
    var delta: Vector2=_gesture_point(point)-_drag_origin
    if not _drag_moved:
        if absf(delta.x)<10.0 and absf(delta.y)<10.0: return
        _drag_moved=true; _drag_crossing=delta
        var cell: Control=_gesture_cell(_drag_source)
        if cell!=null and _wearing_card()["gear"].has(_drag_source):
            var parent: Control=cell.get_parent() as Control
            _drag_ghost=_node(parent,"idItemTemp",cell.position,cell.size); _drag_ghost.z_index=1000
            for id in ["idBack","idGround","idHeadImage","idKaiFaLevelDi","idColor","idLevel","idGaiZaoLevel","idRound","idSpecial"]:
                var n: Control=cell.get_node_or_null(id) as Control
                if n!=null and n.visible:
                    var clone: Control=n.duplicate(0) as Control
                    if clone!=null:
                        _drag_ghost.add_child(clone)
                        if id!="idBack": _drag_hidden.append(n); n.hide()
    if is_instance_valid(_drag_ghost):
        var cell: Control=_gesture_cell(_drag_source)
        if cell!=null:
            var parent: Control=cell.get_parent() as Control
            var delta_local: Vector2=parent.get_global_transform_with_canvas().affine_inverse()*point-parent.get_global_transform_with_canvas().affine_inverse()*(_cover.get_global_transform_with_canvas()*_drag_origin)
            _drag_ghost.position=cell.position+delta_local

func _gesture_end(point: Vector2) -> void:
    var src: int=_drag_source; var dst: int=_gesture_hit(point); var moved: bool=_drag_moved; var delta: Vector2=_drag_crossing
    _gesture_cleanup()
    if src<0: return
    if not moved:
        if WearingRules.unlocked(_wearing_card(),dst): _open_wearing_candidates(src)
        return
    _gesture_intent=wearing_drag_preview(src,dst,delta)
    print("A11O2B_DRAG "+JSON.stringify({"source":src,"target":dst,"crossing":[delta.x,delta.y],"intent":_gesture_intent}))
    _o8b_submit_intent(_gesture_intent)

func _input(event: InputEvent) -> void:
    if not _gesture_available():
        if _drag_source>=0: _gesture_cleanup()
        return
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            var slot: int=_gesture_hit(event.position)
            if WearingRules.unlocked(_wearing_card(),slot):
                _gesture_start(slot,event.position); get_viewport().set_input_as_handled()
        elif _drag_source>=0:
            _gesture_end(event.position); get_viewport().set_input_as_handled()
    elif event is InputEventMouseMotion and _drag_source>=0:
        _gesture_motion(event.position); get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or (what==NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
        _gesture_cleanup()

func _update_unload_button() -> void:
    if not is_instance_valid(_cover): return
    var btn: TextureButton=_cover.find_child("idFabaoEquip",true,false) as TextureButton
    if btn!=null:
        btn.disabled=not _wearing_known

func _unload_button(p: Control) -> void:
    var btn: TextureButton=_button(p,"idFabaoEquip","UIPlay/btn-3-nor.png",Vector2(288.5,430),Vector2(105,38),Callable(self,"_open_unload_confirm"),not _wearing_known)
    btn.texture_pressed=_tex("UIPlay/btn-3-sel.png"); btn.texture_disabled=_tex("UIPlay/btn-3-dis.png")
    _label(btn,"idText","卸 下",Vector2(52.5,19),25,"ffffff",Vector2(0.5,0.5),"UIFont/25haohan.fnt")

func _unload_nine(p: Control,id: String,rel: String,wh: Vector2) -> void:
    var n:=NinePatchRect.new(); n.name=id; n.texture=_tex(rel); n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var sz: Vector2=n.texture.get_size()
        n.patch_margin_left=int(sz.x/3.0); n.patch_margin_right=n.patch_margin_left
        n.patch_margin_top=int(sz.y/3.0); n.patch_margin_bottom=n.patch_margin_top
    p.add_child(n)

func _open_unload_confirm() -> void:
    if not _gesture_available() or _wearing_card().get("gear",{}).is_empty(): return
    _gesture_cleanup(); _gesture_intent={}; _unload_witness=_wearing_card().duplicate(true)
    var modal: Control=_node(self,"UnequipAllConfirm_A11O2B",Vector2.ZERO,size); modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; _unload_modal=modal
    _unload_nine(modal,"idScreenCover","UIPlay/screencover.png",size)
    var layer: Control=_node(modal,"idLayer",(size-Vector2(537,400))*0.5,Vector2(537,400))
    _unload_nine(layer,"idFrame","UIPlay/kb-scale.png",layer.size)
    var title: TextureRect=_image(layer,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(268.5,16),Vector2(0.5,1))
    _label(title,"idTitleLab","提 示",title.size*0.5,30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    _image(layer,"idActionDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,393),Vector2(0.5,1))
    _label(layer,"idContent","是否卸下所有装备？",Vector2(276.5,170),25,"ffffff")
    var ok: TextureButton=_button(layer,"idOk","UIPlay/btn-1-nor.png",Vector2(268.5,366),Vector2(174,68),Callable(self,"_finish_unload_confirm").bind(true))
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _label(ok,"idText","确 定",ok.size*0.5,30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    _button(layer,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(488.5,10),Vector2(75,77),Callable(self,"_finish_unload_confirm").bind(false))

func _finish_unload_confirm(accept: bool) -> void:
    if not is_instance_valid(_unload_modal): return
    var valid: bool=_wearing_known and _wearing_card()==_unload_witness
    var modal: Control=_unload_modal; _unload_modal=null; _unload_witness={}
    modal.hide(); remove_child(modal); modal.queue_free()
    _gesture_intent=wearing_unequip_all_preview(true) if accept and valid else WearingRules.blocked("CANCELLED" if not accept else "STALE_WITNESS")
    print("A11O2B_UNLOAD "+JSON.stringify(_gesture_intent))
    if accept and valid: _o8b_submit_intent(_gesture_intent)

# A11O7C: only the explicit roster membership and the complete inventory witness.
var _o7c_state: Dictionary={}
func bind_o7c_state(state: Dictionary) -> bool:
    if not state.get("ok",false) or state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("gameplay_authorized",true) or state.get("master_blocked")!=14: return false
    if not bind_fixture(state["roster"],int(state["level"])): return false
    if not bind_wearing_inventory_fixture(state["inventory"]): return false
    var by_id: Dictionary={}
    for witness in state["inventory"]: by_id[int(witness["instance_id"])]=witness
    for e in _wearing_rows:
        var witness: Dictionary=by_id[int(e["m_fabao_inst_id"])]
        for key in ["m_enchant_level","m_enchant_exp","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3","host_name","host_color"]:
            if witness.has(key): e[key]=witness[key]
    _o7c_state=state.duplicate(true)
    set_meta("o7c_generation",state["generation"])
    return _missing.is_empty()

# A11O7D: keep the selected card by instance ID. Cancel outdated wearing
# candidates and gesture/confirmation witnesses before replacing inventory.
# Queue/battle subviews have no event contract here; fail closed instead.
func refresh_o7d_state(state: Dictionary,events: Array) -> bool:
    if _o7c_state.is_empty() or not state.get("ok",false) or int(state.get("generation",0))<=int(_o7c_state.get("generation",0)): return false
    if _queue_busy or is_instance_valid(_queue): return false
    var selected_iid: int=int(_wearing_card().get("iid",-1))
    _invalidate_wearing_page(); _gesture_intent={}
    if not bind_o7c_state(state): return false
    for i in range(_cards.size()):
        if int(_cards[i]["iid"])==selected_iid:
            if i!=_selected: _select(i)
            break
    set_meta("o7d_source_events",events.duplicate(true))
    return _missing.is_empty()

# Keep read-only intent unchanged. Only the root formal main can own the gate.
func _o8b_submit_intent(intent: Dictionary) -> void:
    if intent.get("status")!="PREVIEW_ONLY" or not _wearing_main_mode(): return
    var owner: Node=get_parent()
    if is_instance_valid(owner) and owner.has_method("_o8b_begin_from_form"):
        owner.call("_o8b_begin_from_form",self,intent)
func _o8b_candidate_intent(candidate: Control,intent: Dictionary) -> void:
    if is_instance_valid(candidate) and candidate==_wearing_page and candidate.get_meta("o7c_generation",-1)==get_meta("o7c_generation",0):
        _o8b_submit_intent(intent)
