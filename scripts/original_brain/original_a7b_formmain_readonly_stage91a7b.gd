extends "res://scripts/original_brain/original_formal_formmain_stage81b.gd"
# Source SCForm.GetCardInstTabInTwoForm: compact main, pad to five, append support.
var _display: Dictionary={}
var _bound: Dictionary={}
var _damage: Dictionary={}
func bind_account_projection(f: Dictionary,account: Dictionary) -> bool:
    if OS.get_environment("JN_O11A7B_EXPLICIT_TEST")!="1" or not _bound.is_empty(): return false
    if not f.get("ok",false) or f.get("gameplay_authorized",true) or int(f.get("generation",0))!=13 or f.get("token","")!=account.get("token","BAD"): return false
    var ctx: Dictionary=account["state"]["packet_context"]
    if int(ctx["m_MyId"])!=123 or int(ctx["m_level"])!=12 or f["forms"].size()!=2: return false
    var rows: Array=[]
    var attrs: Array=[]
    var ids: Array=[]
    var display: Dictionary={}
    for j in range(2):
        var form: Dictionary=f["forms"][j]
        if int(form["index"])!=j*8: return false
        var members: Array=form["members"]
        if members.size()!=(2 if j==0 else 1): return false
        for member in members:
            var raw: Dictionary=member["packet"]
            var iid: int=int(member["iid"])
            if iid in ids or int(raw["m_card_inst_id"])!=iid or not member["attributes"].get("ok",false): return false
            var gear: Dictionary={}
            for e in member["equipment"]:
                var g: Dictionary=e["packet"]
                var slot: int=int(e["slot"])
                if gear.has(slot) or e["owner"].get("where")!="EQUIPPED" or int(e["owner"]["card"])!=iid or int(e["owner"]["slot"])!=slot: return false
                gear[slot]={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g["m_enchant_level"])}
            display[(0 if j==0 else 5)+members.find(member)]=rows.size()
            rows.append({"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"gear":gear})
            _damage[iid]=int(raw["m_NowDamagedState"])
            if _damage[iid] not in [0,1,2,3]: return false
            ids.append(iid);attrs.append(member["attributes"].duplicate(true))
    if ids!=[901,902,904]: return false
    _display=display
    if not super.bind_fixture(rows,int(ctx["m_level"])):
        print("A12O11A7B_BIND_DENIED SOURCE_FIXTURE_VALIDATION")
        return false
    for i in range(_cards.size()):
        _cards[i]["stats"]=attrs[i]
    _bound=f.duplicate(true)
    _rebuild()
    var queue_btn: BaseButton=_panel.find_child("idListBtn",true,false) as BaseButton
    if is_instance_valid(queue_btn): queue_btn.disabled=true
    if not _missing.is_empty(): print("A12O11A7B_MISSING "+JSON.stringify(_missing))
    return _missing.is_empty()
func bind_fixture(_rows: Array,_player_level: int) -> bool: return false
func bind_wearing_inventory_fixture(_rows: Array) -> bool: return false
func _open_wearing_candidates(_slot: int) -> bool: return false
func _open_queue() -> void: return
func _wearing_slot_hit(_cell: Control,_i: int) -> void: return
func _gesture_available() -> bool: return false
func _o8b_submit_intent(_intent: Dictionary) -> void: return
func _open_unload_confirm() -> void: return
func report() -> Dictionary:
    var d: Dictionary=super.report()
    d["generation"]=int(_bound.get("generation",0));d["token"]=_bound.get("token","")
    d["display_ids"]=[]
    for i in range(_count()):
        var ix: int=int(_display.get(i,-1))
        d["display_ids"].append(int(_cards[ix]["iid"]) if ix>=0 else 0)
    d["wearing_authorized"]=false
    return d
func _rebuild() -> void:
    _missing=_static_missing.duplicate(); _clear(_roster); _clear(_cover)
    for i in range(_count()):
        var cell:=Control.new(); cell.name="FormCell_"+str(i); cell.custom_minimum_size=Vector2(110,110); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; _roster.add_child(cell)
        var row_idx: int=int(_display.get(i,-1))
        var b: TextureButton=_button(cell,"idSprite","UIPlay/110x110card.png",Vector2(55,55),Vector2(110,110),func(): _select(row_idx),row_idx<0)
        if row_idx>=0:
            var roster_row: Dictionary=_cards[row_idx]; var cfg: Dictionary=roster_row["config"]; var color: String=str(cfg["color"])
            _image(b,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55)); _image(b,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(55,55))
            _image(b,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
            _label(b,"idLevel",str(roster_row["level"]),Vector2(25,95),20,"fffbf0",Vector2(0.5,0.5),"UIFont/zhujiemiantili20haowei.fnt")
            _image(b,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(95,15),Vector2(0.5,0.5),0.7)
            # UIFormMainCell.SetBtn: first five occupied cells main, later support. Empty cells hide both.
            _image(cell,"idFriendType" if i<5 else "idFormType","UIPlay/FormMain/zhuli.png" if i<5 else "UIPlay/FormMain/zhiyuan.png",Vector2(90,87))
            cell.set_meta("a7b_iid",int(roster_row["iid"]))
            if row_idx==_selected:
                var select: TextureRect=_image(cell,"idSelect","UIPlay/110x110cover.png",Vector2(54,55),Vector2(0.5,0.5),1.1)
                select.set_meta("source_z_order",1000) # local ordering, not global modal priority
        else:
            var lock: String=_locked(i)
            if not lock.is_empty(): _label(cell,"idOpenLevel",lock,Vector2(55,55),20,"bdfff1")
            else: _image(cell,"idAdd","UIPlay/DeskTop/add.png",Vector2(55,55))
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
    _report={"scope":"A7B_V13_FORMMAIN_READONLY" if _level>=0 else "FORMATION_UNAVAILABLE","selected":int(row.get("iid",-1)),"slots":drawn,"cell_count":_count(),"missing":_missing.duplicate(),"master_blocked":14,"gameplay_authorized":false,"stats_scope":"A7_MEMBER_FORM_ATTR_EXPLICIT_GUILD_ZERO" if not row.is_empty() else "UNKNOWN"}
    print("A11O1A_FORM_REPORT "+JSON.stringify(_report))


func _portrait(p: Control,row: Dictionary) -> void:
    # FormMain's nested 260x400 ScrollView, Menu y=60; scene_id=1 crop from UICardLargeBase.lua.
    var clip: Control=_node(p,"idPortraitClip",Vector2(157.5,-2.5),Vector2(260,400)); clip.clip_contents=true
    var card: Control=_node(clip,"idMainCard",Vector2(35,20),Vector2(190,240)); var center:=Vector2(95,120)
    var cfg: Dictionary=row.get("config",{}); var color: String=str(cfg.get("color",""))
    _image(card,"idBack","UIPlay/card_backg.png" if row.is_empty() else "UIQuality/card_backg_"+color+".png",center,Vector2(0.5,0.5),0.63)
    if not row.is_empty():
        var damage: int=int(_damage.get(int(row["iid"]),-1))
        var suffix: int=1 if damage==2 else (2 if damage==3 else 0)
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_"+str(suffix)+".png")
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

