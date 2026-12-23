extends "res://scripts/original_brain/original_high_research_stage85d.gd"
# Instance-qualified preview only; no session sender or inventory owner.
const MaterialSelectorScript=preload("res://scripts/original_brain/original_create_material_selector_stage85da.gd")
var instance_rows: Array=[]
var instances_verified: bool=false
var fixture_player_level: int=0
var selected_slots: Dictionary={}
var active_slot: int=0
var request_preview: Dictionary={}
var pending_plan: Dictionary={}
var confirm_modal: Control
func configure_instance_preview(target: int, rows: Array, items: Dictionary, complete: bool, funds: int, player_level: int) -> bool:
    if not complete or not route_session.is_empty() or not route_engine.load_source(): return false
    var seen: Dictionary={}
    var normalized: Array=[]
    for raw in rows:
        if not raw is Dictionary: return false
        for key in ["m_fabao_inst_id","m_fabao_id","m_level","m_host","m_enchant_level"]:
            if not raw.has(key) or not (raw[key] is int or raw[key] is float) or float(raw[key])!=floor(float(raw[key])): return false
        var iid: int=int(raw["m_fabao_inst_id"]); var cid: int=int(raw["m_fabao_id"])
        var cfg: Dictionary=route_engine.catalog.get(str(cid),{})
        if iid<=0 or seen.has(iid) or cfg.is_empty() or int(cfg.get("id",0))!=cid or int(raw["m_level"])<1 or int(raw["m_host"])< -1 or int(raw["m_enchant_level"])< -1 or int(raw["m_enchant_level"])>6: return false
        seen[iid]=true
        var fb: Dictionary=raw.duplicate(true)
        normalized.append({"fabao":fb,"config":cfg.duplicate(true),"instance_id":iid,"host_name":str(raw.get("host_name","")),"host_color":str(raw.get("host_color","white")),"location":{"where":"EQUIPPED" if int(raw["m_host"])>0 else "BAG"}})
    var counts: Dictionary={}
    for key in items:
        if not str(key).is_valid_int() or str(int(key))!=str(key) or not (items[key] is int or items[key] is float) or float(items[key])<0 or float(items[key])!=floor(float(items[key])): return false
        counts[str(key)]=int(items[key])
    instance_rows=normalized; instances_verified=true; fixture_player_level=player_level
    for recipe in route_engine.recipes.values():
        for m in recipe["materials"]:
            if int(m["type"])!=1: continue
            var mid: int=int(m["item_id"]); var lv: int=int(m["item_level"])
            for min_lv in [1,lv]:
                var k: String=str(mid)+":"+str(min_lv)
                if not counts.has(k):
                    counts[k]=0
                    for row in instance_rows:
                        if int(row["fabao"]["m_fabao_id"])==mid and int(row["fabao"]["m_level"])>=min_lv: counts[k]+=1
    return configure_high_preview(target,counts,true,true,funds)
func _candidate_rows(mid: int) -> Array:
    var rows: Array=[]
    for row in instance_rows:
        if int(row["fabao"]["m_fabao_id"])==mid: rows.append(row)
    # GetItemsByIdAndLevel sorts descending; preserve witness order for equal levels.
    var ordered: Array=[]
    for row in rows:
        var at: int=ordered.size()
        for i in range(ordered.size()):
            if int(row["fabao"]["m_level"])>int(ordered[i]["fabao"]["m_level"]): at=i; break
        ordered.insert(at,row)
    return ordered
func _center_button(b: Control,txt: String,fs: int) -> void:
    var font: Font=title_font if fs==30 else _font("res://legacy_res/UIFont/25haohan.fnt")
    var l: Label=_label(b,"idText",txt,b.size*0.5,fs,"FFFFFF",Vector2(0.5,0.5),font)
    l.position=Vector2.ZERO; l.size=b.size; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
func _selection_portrait(cell: Control,cfg: Dictionary,fb: Dictionary) -> void:
    var n: Control=_portrait(cell,"idSprite",Vector2(92,63),cfg,1.0,false,false,int(fb["m_level"]))
    var dev: TextureRect=_sprite(n,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1)); dev.visible=int(fb["m_enchant_level"])>=0
    for i in range(6):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(i+1),"UIIcon/kf_level_star.png",Vector2(0,dev.size.y-12*i),Vector2(0,1)); star.visible=i<int(fb["m_enchant_level"])
func _high_material_tap(idx: int) -> void:
    if _has_child_detail(): return
    var ms: Array=route_session["recipe"]["materials"]
    if idx<1 or idx>ms.size(): return
    var m: Dictionary=ms[idx-1]
    if not instances_verified or int(m["type"])!=1 or _owned(m)<int(m["num"]):
        super._high_material_tap(idx); return
    var v: Control=MaterialSelectorScript.new(); add_child(v)
    active_slot=idx
    if not v.configure(self,_candidate_rows(int(m["item_id"])),selected_slots.get(idx,[]),int(m["num"])):
        remove_child(v); v.queue_free(); active_slot=0; _intent("SELECTOR_RESOURCE_BLOCKED",int(m["item_id"])); return
    child_detail=v; _intent("SELECT_EQUIPMENT_MATERIAL",int(m["item_id"]))
func _da_close_selector(v: Control,commit: bool,ids: Array) -> void:
    if v!=child_detail or active_slot<=0: return
    if commit: selected_slots[active_slot]=ids.duplicate()
    active_slot=0; child_detail=null; v.hide(); remove_child(v); v.queue_free()
    request_preview.clear(); _refresh_instance_warning()
func _commit_high(s: Dictionary) -> void:
    if _has_child_detail(): return
    selected_slots.clear(); request_preview.clear()
    super._commit_high(s)
func _rebuild_high() -> bool:
    if not super._rebuild_high(): return false
    if instances_verified:
        var b: TextureButton=find_child("idFabaoCreate",true,false) as TextureButton
        for c in b.pressed.get_connections(): b.pressed.disconnect(c["callable"])
        b.pressed.connect(_request_preview)
        b.disabled=not source_satisfy
        _refresh_instance_warning()
    return true
func _chosen(m: Dictionary,idx: int) -> Array:
    var rows: Array=_candidate_rows(int(m["item_id"])); var ids: Array=selected_slots.get(idx,[])
    if ids.is_empty(): return rows.slice(0,int(m["num"]))
    var picked: Array=[]
    for iid in ids:
        for row in rows:
            if int(row["instance_id"])==int(iid): picked.append(row); break
    return picked
func _refresh_instance_warning() -> void:
    var w: Control=find_child("idLvNotEnough",true,false) as Control
    if w==null: return
    w.hide()
    var m: Dictionary=route_session["recipe"]["materials"][0]
    if int(m["type"])!=1: return
    var rows: Array=_chosen(m,1)
    if rows.size()!=int(m["num"]): return
    for row in rows:
        if int(row["fabao"]["m_level"])<int(m["item_level"]): w.show(); return
func _plan() -> Dictionary:
    if not instances_verified: return {"gate":"UNKNOWN_INSTANCES"}
    if fixture_money_value<0: return {"gate":"UNKNOWN_MONEY"}
    var recipe: Dictionary=route_session["recipe"]
    if fixture_money_value<int(recipe["money"]): return {"gate":"资源不足，是否前往获取资源？"}
    var ids: Array=[]; var items: Array=[]; var used: bool=false; var i: int=0
    for m in recipe["materials"]:
        i+=1
        if int(m["type"])==1:
            var picked: Array=_chosen(m,i)
            if picked.size()!=int(m["num"]): return {"gate":"缺少装备"}
            for row in picked:
                var fb: Dictionary=row["fabao"]; var iid: int=int(row["instance_id"])
                if ids.has(iid): return {"gate":"DUPLICATE_INSTANCE"}
                if int(fb["m_level"])<int(m["item_level"]): return {"gate":"材料装备等级不足"}
                ids.append(iid); used=used or int(fb["m_host"])>0
        elif int(m["type"])==2:
            if _owned(m)<int(m["num"]): return {"gate":"缺少物品"}
            items.append({"item_id":int(m["item_id"]),"num":int(m["num"])})
        else: return {"gate":"UNSUPPORTED_MATERIAL"}
    var next: Dictionary=route_engine.next_index_preview(route_session,_candidate_rows(int(route_session["current_id"])).size(),true)
    return {"gate":"EQUIPPED_CONFIRM" if used else "READY_PREVIEW", "protocol":1059,"destination":122,"wire":{"m_recipe_id":int(recipe["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":ids,"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0},"items":items,"next_index":int(next.get("next_index",route_session["index"])),"target":int(route_session["current_id"]),"sent":false,"transaction_authorized":false}
func _request_preview() -> void:
    if _has_child_detail(): return
    request_preview=_plan()
    if request_preview.get("gate","")=="EQUIPPED_CONFIRM": _show_da_confirm(request_preview)
    _intent(str(request_preview.get("gate","BLOCKED")),int(route_session["current_id"]))
func _scale9(p: Control,id: String,rel: String,xy: Vector2,wh: Vector2) -> void:
    var n:=NinePatchRect.new(); n.name=id; n.texture=_tex(rel); n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var ts: Vector2=n.texture.get_size()
        for side in [SIDE_LEFT,SIDE_RIGHT]: n.set_patch_margin(side,int(ts.x/3.0))
        for side in [SIDE_TOP,SIDE_BOTTOM]: n.set_patch_margin(side,int(ts.y/3.0))
    p.add_child(n); n.position=xy; n.size=wh
func _show_da_confirm(plan: Dictionary) -> void:
    var modal:=Control.new(); modal.name="BigComfirm_A11O5DA"; modal.size=size; modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; add_child(modal)
    var cover: TextureRect=_sprite(modal,"idScreenCover","UIPlay/screencover.png",Vector2.ZERO,Vector2.ZERO); cover.size=size
    var panel: Control=_node(modal,"idDialog",(size-Vector2(534,400))*0.5,Vector2(534,400))
    _scale9(panel,"idDialogFrame","UIPlay/kb-scale.png",Vector2.ZERO,panel.size)
    var title_bg: TextureRect=_sprite(panel,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(267,16),Vector2(0.5,1))
    _label(title_bg,"idTitleLab","提 示",title_bg.size*0.5,30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var content: Label=_label(panel,"idContent","材料中的装备已经被装备,\n你确定研制吗？",Vector2(275,170),25,"FFFFFF")
    content.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; content.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    _scale9(panel,"idBottomDecor","UIPlay/kb-scale_zs.png",Vector2(43,333.5),Vector2(448,57))
    for yes in [true,false]:
        var b: TextureButton=_button(panel,"idOk" if yes else "idExtern","UIPlay/btn-1-nor.png",Vector2(177 if yes else 357,362),Vector2(174,68),Callable(self,"_close_da_confirm").bind(yes)); b.texture_pressed=_tex("UIPlay/btn-1-sel.png")
        _center_button(b,"确 定" if yes else "取 消",30)
    _button(panel,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(483,14),Vector2(75,77),Callable(self,"_close_da_confirm").bind(false))
    if not missing.is_empty() or content.size.x>=450:
        remove_child(modal); modal.queue_free(); request_preview={"gate":"CONFIRM_RESOURCE_BLOCKED"}; return
    confirm_modal=modal; child_detail=modal; pending_plan=plan.duplicate(true)
func _close_da_confirm(yes: bool) -> void:
    if not is_instance_valid(confirm_modal): return
    var modal: Control=confirm_modal; confirm_modal=null; child_detail=null; modal.hide(); remove_child(modal); modal.queue_free()
    var now: Dictionary=_plan()
    if yes and now==pending_plan and now.get("gate","")=="EQUIPPED_CONFIRM":
        request_preview=now.duplicate(true); request_preview["confirmed"]=true; request_preview["gate"]="CONFIRMED_PREVIEW"
    else: request_preview={"gate":"STALE_CONFIRM" if yes else "CANCELLED","sent":false}
    pending_plan.clear()
