extends "res://scripts/original_brain/original_growth_label_source_stage93.gd"
# UIEatCard.xml 640x780 / 83 bottom; B1 receipt port stays unchanged.
signal request_issued(intent: Dictionary)
const Picker93=preload("res://scripts/original_brain/original_eatcard_picker_stage93b2.gd")
var _b2_mode93: bool=false
var _owner93: RefCounted
var _main93: int=0
var _gen93: int=0
var _token93: String=""
var _selected93: Array=[]
var _request93: Dictionary={}
var _quote93: Dictionary={}
var _panel93: Control
var _picker93: Control
var _receipt93: Dictionary={}
var _rows93: Dictionary={}
var _cfg93: Dictionary={}
var _fx93: Array[Tween]=[]
func _head93() -> Dictionary: return _owner93.call("account_view") if _owner93!=null else {}
func _fresh93() -> bool:
    var v: Dictionary=_head93()
    return int(v.get("generation",0))==_gen93 and str(v.get("token",""))==_token93
func _read93() -> bool:
    var v: Dictionary=_head93()
    var s7_r: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if v.is_empty() or v.get("real_player_bound",true) or int(v.get("master_blocked",0))!=14 or (not _b2_mode93 and not s7_r and int(v["generation"]) not in [100,101]): return false
    if _b2_mode93 and not _owner93.call("t5b2_entry",_main93): return false
    _gen93=int(v["generation"]);_token93=str(v["token"]);_rows93.clear();_cfg93.clear()
    var catalog: RefCounted=Catalog.new()
    for c in v["state"]["cards"]:
        var iid: int=int(c["m_card_inst_id"]);var cfg: Dictionary=catalog.call("config","Cards",int(c["m_card_id"]))
        if cfg.is_empty(): return false
        _rows93[iid]=c;_cfg93[iid]=cfg
    if not _rows93.has(_main93) or int(_rows93[_main93]["m_NowDamagedState"])==3: return false
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for r in v["state"]["packet_context"][domain]["m_cards"]:
            if int(r["m_card_inst_id"])==_main93: return false
    return true
func bind_growth(owner: RefCounted,iid: int) -> bool:
    var s7_e: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if owner==null or (not s7_e and iid!=905) or OS.get_environment("JN_O13_STAGE93B2_EXPLICIT_TEST")!="1": return false
    _owner93=owner;_main93=iid
    if not _read93(): return false
    name="NativePage_EatCard_93B2";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    _render93();return _missing.is_empty()
func _packet93(ids: Array) -> Dictionary:
    return {"m_card_inst_id":_main93,"m_target_card_inst_id":ids.duplicate()}
func _offer93(ids: Array) -> Dictionary:
    if ids.is_empty() or not _fresh93(): return {}
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1" and not _b2_mode93:
        var m_raw: Dictionary = _rows93.get(_main93, {})
        if m_raw.is_empty(): return {}
        var m_lv: int = int(m_raw.get("m_level", 1))
        var m_exp: int = int(m_raw.get("m_exp", 0))
        var cap_lv: int = mini(int(_cfg93[_main93].get("level_max", 60)), int(_head93().get("state", {}).get("packet_context", {}).get("m_level", 23)))
        var total_exp: int = 0
        for sid in ids:
            var sr: Dictionary = _rows93.get(int(sid), {})
            var sc: Dictionary = _cfg93.get(int(sid), {})
            total_exp += maxi(150, int(sc.get("c_exp", 150)) * maxi(1, int(sr.get("m_level", 1))))
        var lv_after: int = m_lv; var exp_after: int = m_exp + total_exp
        while lv_after < cap_lv:
            var need_e: int = _exp93(lv_after)
            if exp_after >= need_e: exp_after -= need_e; lv_after += 1
            else: break
        var cost_m: int = 100 * m_lv * ids.size()
        return {"ok": true, "cost": cost_m, "gain_exp": total_exp, "preview_level": lv_after, "preview_exp": exp_after}
    return _owner93.call("t5b2_quote" if _b2_mode93 else "growth93_quote",_packet93(ids),_gen93,_token93)
func _eligible93() -> Array:
    if _b2_mode93:
        return _owner93.call("t5b2_candidates",_main93,_gen93,_token93)
    # Material eligibility delegated to B1's scoped owner, NOT a generic source filter.
    var out: Array=[]
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        var used_set: Dictionary = {}
        for f in _head93().get("state", {}).get("forms", []):
            for sl in f.get("m_slots", []): used_set[int(sl.get("m_card_inst_id", 0))] = true
        for k_iid in _rows93.keys():
            var ci: int = int(k_iid)
            var cr: Dictionary = _rows93[ci]
            if ci != _main93 and not used_set.has(ci) and not bool(cr.get("m_protected", false)) and int(cr.get("m_NowDamagedState", 0)) != 3:
                out.append(ci)
        return out
    if _gen93!=100: return out
    for iid in [906,907]:
        if _rows93.has(iid) and not _offer93([iid]).is_empty(): out.append(iid)
    return out
func _exp93(lv: int) -> int:
    if lv<21: return 150+(lv-1)*50
    if lv<41: return 1600+(lv-20)*100
    if lv<51: return 4200+(lv-40)*500
    if lv<61: return 6950+(lv-50)*900
    if lv<71: return 15400+(lv-60)*1700
    if lv<81: return 37400+(lv-70)*2700
    if lv<91: return 91100+(lv-80)*7500
    return 202700+(lv-90)*15000
func _need93(cap_level: int) -> int:
    var c: Dictionary=_rows93[_main93];var v: int=-int(c["m_exp"])
    for lv in range(int(c["m_level"]),cap_level): v+=_exp93(lv)
    return v
func _node93(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new();n.name=id;n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(n);return n
func _l93(p: Control,id: String,t: String,x: float,y: float,w: float,fs: int,col: String="FFFBF0",font: String="") -> Label:
    return _label(p,id,t,Vector2(x,y-18),Vector2(w,36),fs,col,font)
func _fade93(n: CanvasItem) -> void:
    var tw: Tween=n.create_tween().set_loops();tw.tween_property(n,"modulate:a",0.0,1.0);tw.tween_property(n,"modulate:a",1.0,1.0);_fx93.append(tw)
func _render93() -> void:
    for tw in _fx93: tw.kill()
    _fx93.clear()
    if is_instance_valid(_panel93): remove_child(_panel93);_panel93.queue_free()
    _panel93=_node93(self,"UIEatCard",Vector2(0,275),Vector2(640,780));_panel93.mouse_filter=Control.MOUSE_FILTER_STOP
    var p: Control=_panel93
    var mid:=NinePatchRect.new();mid.name="idMidSprite";mid.texture=_tex("UIPlay/beijing-mid.png");mid.size=p.size;mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    p.add_child(mid)
    var title: TextureRect=_sprite(p,"idTitleSprite","UIPlay/beijing-title.png",Vector2.ZERO);title.position=Vector2(320-title.size.x*0.5,-59)
    _sprite(p,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(p,"idMainTitle","升    级",Vector2(120,-55),Vector2(410,56),30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    var back: TextureButton=_button(p,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func():
        if _request93.is_empty(): close_requested.emit())
    back.disabled=not _request93.is_empty()
    var top: Control=_node93(p,"idTop",Vector2(34,0),Vector2(572,330))
    _sprite(top,"idTopBack","UIPlay/CardDesc/di-top.png",Vector2(286,165))
    var cfg: Dictionary=_cfg93[_main93];var c: Dictionary=_rows93[_main93]
    var card: Control=_node93(top,"idMainCard",Vector2(15,45),Vector2(190,240));card.set_meta("iid",_main93)
    var color: String=str(cfg["color"]);var center:=Vector2(95,120)
    _sprite(card,"idBack","UIQuality/card_backg_"+color+".png",center,0.63)
    var art: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_0.png")
    if art!=null:
        var atlas:=AtlasTexture.new();atlas.atlas=art;atlas.region=Rect2(art.get_width()*0.5-96,art.get_height()*0.5-350,180,260)
        var pic:=TextureRect.new();pic.name="idHeadImg";pic.texture=atlas;pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;pic.size=Vector2(180,260);pic.position=Vector2(5,-13);pic.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(pic)
    _sprite(card,"idColor","UIQuality/colorB-"+color+".png",center,0.63)
    _sprite(card,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(24,4))
    for i in range(mini(5,int(cfg["c_star"]))): _sprite(card,"idStarCon"+str(i+1),"UIPlay/CardList/star-nor.png",Vector2(27,42+28*i))
    var lv: int=int(c["m_level"]);var exp: int=int(c["m_exp"])
    var bar: TextureRect=_sprite(top,"idLevelSprite","UIPlay/exp-k.png",Vector2(400,122))
    var full: Texture2D=_tex("UIPlay/exp-progress.png")
    if full!=null:
        var clip: Control=_node93(top,"idExpProgress",Vector2(400,122)-full.get_size()*0.5,Vector2(full.get_width()*clampf(float(exp)/_exp93(lv),0,1),full.get_height()));clip.clip_contents=true
        _sprite(clip,"idExpFill","UIPlay/exp-progress.png",full.get_size()*0.5)
    var bx: float=bar.position.x;var by: float=bar.position.y+bar.size.y
    _l93(top,"idLabelLv","Lv.",bx-50,by-85,55,25,"F0E68C")
    _l93(top,"idLevel",str(lv),bx-10,by-85,80,25,"FFFAF0")
    var exptext: Label=_l93(top,"idExpProgressText",str(exp)+"/"+str(_exp93(lv)),bx,by,150,26);exptext.hide()
    _l93(top,"idExpText","Exp",255,120,55,26)
    _l93(top,"idRemainder","多余经验将用于下次升级",310,155,260,20,"00FF0C")
    _quote93=_offer93(_selected93)
    var newlv: int=int(_quote93.get("preview_level",lv))
    if not _quote93.is_empty():
        var flash: Label=_l93(top,"idLevelPreView","-> "+str(newlv),bx+20,by-85,115,26,"66FE0A");_fade93(flash)
    for i in range(3):
        var key: String=["hp","att","def"][i];var y: float=190+40*i
        var n: Control=_node93(top,["idHp","idAtt","idDef"][i],Vector2(280,y),Vector2.ZERO)
        _sprite(n,"idType",["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][i],Vector2(-10,0))
        var old: int=int(cfg[key])+lv*int(cfg[key+"_grow"]);var prospective: int=int(cfg[key])+newlv*int(cfg[key+"_grow"])
        _l93(n,"idOldValue",str(old),30,0,120,25)
        var nv: Label=_l93(n,"idNewValue",str(prospective),180,0,100,25,"9BE651");nv.hide()
        _l93(n,"idAddValue","+"+str(prospective-old) if prospective!=old else "",150,0,100,25,"7CFC00")
    var bottom: TextureRect=_sprite(p,"idDownBack","UIPlay/CardDesc/di-down.png",Vector2.ZERO);bottom.position=Vector2(320-bottom.size.x*0.5,320)
    # LuaTableView positions: y=335 + (29%*10%) and second row from bottom (10%-20).
    var mat: Control=_node93(p,"idMaterialArea",Vector2(34,335),Vector2(572,780*0.29))
    for line in range(2):
        var view: Control=_node93(mat,"idChildView" if line==0 else "idChildView2",Vector2(10,mat.size.y*0.1-20+110*line),Vector2(550,110))
        for col in range(5):
            var idx: int=line*5+col;var iid: int=int(_selected93[idx]) if idx<_selected93.size() else 0
            var cell: TextureButton=_button(view,"MaterialSlot_"+str(idx+1),"UIPlay/110x110card.png",Vector2(55+110*col,55),Vector2(110,110),_open_picker93)
            var s7_ec: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
            cell.set_meta("iid",iid);cell.disabled=(not _b2_mode93 and not s7_ec and _gen93!=100) or not _request93.is_empty()
            if iid>0:
                var cc: Dictionary=_cfg93[iid];var clr: String=str(cc["color"])
                _sprite(cell,"idGround","UIPlay/bj-"+clr+".png",Vector2(55,55));_sprite(cell,"idHeadImage","Cards/head/"+str(cc["c_icon"])+".png",Vector2(55,55));_sprite(cell,"idColor","UIIcon/iconKuang/equie-"+clr+".png",Vector2(55,55))
            else:
                var plus: TextureRect=_sprite(cell,"idAdd","UIPlay/DeskTop/add.png",Vector2(55,55));_fade93(plus)
    var footer: Control=_node93(p,"idCosts",Vector2(34,780*0.37+265),Vector2(572,780*0.18))
    var y1: float=footer.size.y*0.33;var y2: float=footer.size.y*(1-0.36)
    _l93(footer,"idGainTitle","获得经验:",30,y1,120,25,"FFD15F");_l93(footer,"idGetPrize",str(_quote93.get("gain_exp",0)),150,y1,115,25)
    _l93(footer,"idNeedTitle","满级还需经验:",270,y1,170,25,"FFD15F");_l93(footer,"idExpNeed",str(_need93(int(cfg["level_max"]))),440,y1,130,25)
    _l93(footer,"idCostTitle","消耗资源:",30,y2,125,25,"FFD15F");_sprite(footer,"idMoneyIcon","UIPlay/prop-money.png",Vector2(160,footer.size.y*(1-0.34)));_l93(footer,"idCostMoney",str(_quote93.get("cost",0)),190,y2,140,25)
    var auto: TextureButton=_button(p,"idAutoSelect","UIPlay/btn-1-nor.png",Vector2(220,780*0.93),Vector2(174,68),_auto93)
    var eat: TextureButton=_button(p,"idEatCard","UIPlay/btn-1-nor.png",Vector2(420,780*0.93),Vector2(174,68),_issue93)
    for b in [auto,eat]: b.texture_pressed=_tex("UIPlay/btn-1-sel.png");b.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _label(auto,"idText","自动添加",Vector2.ZERO,auto.size,30,"FFFFFF","UIFont/25haohan.fnt",true)
    _label(eat,"idText","升 级",Vector2.ZERO,eat.size,30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    auto.disabled=_eligible93().is_empty() or not _request93.is_empty() or (_b2_mode93 and not _owner93.call("t5b2_can_issue",_gen93))
    # B1 only admits exactly 2 cards for an actual write, never fake a general server.
    var s7_ec2: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    eat.disabled=(_selected93.is_empty() if (_b2_mode93 or s7_ec2) else _selected93.size()!=2) or _quote93.is_empty() or not _request93.is_empty() or (_b2_mode93 and not _owner93.call("t5b2_can_issue",_gen93))
func _auto93() -> void:
    if not _fresh93() or not _request93.is_empty() or is_instance_valid(_picker93): return
    if _b2_mode93:
        _selected93=_owner93.call("t5b2_auto",_main93,_gen93,_token93)
        _render93();return
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        var cands: Array = _eligible93()
        var rank: Dictionary = {"white":1,"green":2,"blue":3,"purple":4,"orange":5}
        cands.sort_custom(func(a, b):
            var ra: int = int(rank.get(str(_cfg93[a].get("color","orange")), 5))
            var rb: int = int(rank.get(str(_cfg93[b].get("color","orange")), 5))
            return ra < rb if ra != rb else int(_rows93[a].get("m_level",1)) < int(_rows93[b].get("m_level",1))
        )
        _selected93 = cands.slice(0, 10)
        _render93(); return
    _selected93=[]
    for iid in _eligible93():
        if int(_rows93[iid]["m_card_id"])==121101001: _selected93.append(iid)
    _render93()
func _open_picker93() -> void:
    var s7_op: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if not _fresh93() or not _request93.is_empty() or is_instance_valid(_picker93) or (not _b2_mode93 and not s7_op and _gen93!=100): return
    var p: Control=Picker93.new();add_child(p);p.z_index=10
    if not p.call("bind_picker",_owner93,_eligible93(),_selected93,_gen93,_token93): remove_child(p);p.queue_free();return
    _picker93=p;_panel93.hide();p.connect("picked",_picker_done93)
func _picker_done93(accepted: bool,ids: Array) -> void:
    if is_instance_valid(_picker93): remove_child(_picker93);_picker93.queue_free();_picker93=null
    if accepted and _fresh93(): _selected93=ids.duplicate() if not _b2_mode93 else ids.slice(0,10)
    _render93()
func _issue93() -> void:
    var s7_is: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if not _fresh93() or not _request93.is_empty() or (_selected93.is_empty() if (_b2_mode93 or s7_is) else _selected93.size()!=2): return
    if s7_is and not _b2_mode93:
        preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playAndWinWenWangFangXianFight", 1)
        var res_s7: Dictionary = _owner93.call("s7_eatcard", _main93, _selected93, int(_quote93.get("cost",0)), int(_quote93.get("gain_exp",0)), int(_quote93.get("preview_level",1)), int(_quote93.get("preview_exp",0)))
        if res_s7.get("published", false):
            _receipt93 = res_s7.duplicate(true); _selected93.clear()
            if _read93(): _render93()
            preload("res://scripts/original_brain/mainline_dialogs_stage7.gd").show_brocast(get_tree().current_scene, "舰娘升级成功！", "green")
        else:
            preload("res://scripts/original_brain/mainline_dialogs_stage7.gd").show_brocast(get_tree().current_scene, "升级失败: %s" % str(res_s7.get("reason","")), "red")
        return
    _request93=_owner93.call("t5b2_issue" if _b2_mode93 else "growth93_issue",_packet93(_selected93),_gen93,_token93)
    if _request93.is_empty(): return
    _render93();request_issued.emit(_request93.duplicate(true))
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O13_STAGE93B2_HOLD_TEST")!="1" and not _request93.is_empty():
        var ares: Dictionary=accept_receipt93(str(_request93["ticket"]),1055,122,9002010,{"m_new_level":int(_quote93["preview_level"]),"m_new_exp":int(_quote93["preview_exp"])})
        if not ares.get("published",false):
            _request93.clear();_render93()
func accept_receipt93(ticket: String,request_code: int,dest: int,response: int,body: Dictionary) -> Dictionary:
    if _request93.is_empty() or _request93.get("ticket")!=ticket: return {"ok":false}
    var result: Dictionary=_owner93.call("t5b2_accept" if _b2_mode93 else "growth93_accept",ticket,request_code,dest,response,body)
    if result.get("published",false):
        _receipt93=result.duplicate(true);_request93.clear();_selected93.clear()
        if not _read93(): push_error("93B2_PUBLISHED_REOPEN_REQUIRED");return result
        _render93()
    elif response==2 and request_code==1055 and dest==122:
        _request93.clear();_render93()
    return result
func growth_report93() -> Dictionary:
    return {"generation":_gen93,"token":_token93,"main":_main93,"selected":_selected93.duplicate(),"eligible":_eligible93(),"quote":_quote93.duplicate(true),"request":_request93.duplicate(true),"missing":_missing.duplicate(),"level":int(_rows93[_main93]["m_level"]),"exp":int(_rows93[_main93]["m_exp"]),"published":_receipt93.get("published",false)}

func bind_t5b2(owner: RefCounted,iid: int) -> bool:
    if owner==null or not owner.has_method("t5b2_entry") or not owner.call("t5b2_entry",iid): return false
    _b2_mode93=true;_owner93=owner;_main93=iid
    if not _read93(): return false
    name="NativePage_EatCard_93B2";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    _render93();return _missing.is_empty()
func t5b2_close() -> void:
    if _request93.is_empty() and not is_instance_valid(_picker93): close_requested.emit()
