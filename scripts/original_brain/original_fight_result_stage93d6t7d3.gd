extends "res://scripts/original_brain/original_fight_drop_stage93d6t7d2.gd"
# Read-only result projection. No Settling, options, guide, network or real player.
var _result_panel_d3: Control
var _result_data_d3: Dictionary={}
var _result_title_d3: Control
var _result_stars_d3: Array[TextureRect]=[]
var _result_hp_d3: Array[TextureProgressBar]=[]
var _result_age_d3: float=0.0
var _result_halo_d3: TextureRect
var _result_pending_d3: bool=false
func project_result_d3(report: Dictionary,kind_s: String) -> Dictionary:
    var r: Dictionary=report.get("m_result",{})
    var typ: int=int(r.get("m_type",0))
    if typ<1 or typ>12 or int(r.get("m_star",0))<0 or int(r.get("m_star",0))>3: return {}
    var out: Dictionary={"m_fightType":kind_s,"m_attacker_win":typ in [1,3,5,7,9,11],"m_star":int(r.get("m_star",0)),"m_consume_cell_pve_times":typ in [7,8],"m_consume_cell_pvp_times":typ in [5,6],"m_cardsXueLiang":[],"m_drop_items":format_drops_d2(report.get("m_drops",[]),r.get("m_box_type"),kind_s)}
    if out["m_drop_items"].is_empty(): return {}
    for k in ["m_exp","m_money","m_gold","m_yuanzhengbi","m_exploit","m_reputation","m_total_hurt","m_rank","m_hurt"]: out[k]=r.get(k,0)
    if report.has("m_fighters_hp"):
        for f in report["m_fighters"]:
            if int(f["m_pos"])>=6: continue
            var mx: float=float(f["m_hp_max"])
            if mx<=0: return {}
            var row: Dictionary={"m_card_id":f["m_card_id"],"m_hp_max":f["m_hp_max"]}
            for h in report["m_fighters_hp"]:
                if int(h["fPos"])==int(f["m_pos"]): row["m_resultHP"]=h["fHP"]
            row["percentage"]=float(row.get("m_resultHP",1))*100.0/mx
            out["m_cardsXueLiang"].append(row)
    return out
func result_bitmap_d3(parent: Control,txt: String,key: String) -> bool:
    var spec: Dictionary=PVE_D3B["font"] if key=="drawn" else RESULT_D3["fonts"][key];var tex: Texture2D=_texture("Res/UIFont/"+key+".png");var x: float=0.0
    if tex==null: return false
    for i in range(txt.length()):
        var g: Array=spec["chars"].get(str(txt.unicode_at(i)),[])
        if g.size()!=7: return false
        var a:=AtlasTexture.new();a.atlas=tex;a.region=Rect2(float(g[0]),float(g[1]),float(g[2]),float(g[3]))
        var n:=TextureRect.new();n.texture=a;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.position=Vector2(x+float(g[4]),float(g[5]));n.size=Vector2(float(g[2]),float(g[3]));parent.add_child(n);x+=float(g[6])
    parent.size=Vector2(x,float(spec["line_height"]));parent.pivot_offset=parent.size*0.5;parent.set_meta("text",txt);return true
func open_result_d3(ctx: Dictionary) -> bool:
    if _catalog_t8i!=null: return false # projection only; native binding held
    if OS.get_environment("JN_O13_T7D3_EXPLICIT_TEST")!="1" or not _drop_ready_d2 or is_instance_valid(_result_panel_d3) or snapshot()["phase"]!="PLAYBACK_COMPLETE" or not _drop_active_d2.is_empty(): return false
    # The original leader comes from GForm/GCard after settling; require an explicit fixture snapshot instead.
    var neutral: bool=_kind=="PVE" and OS.get_environment("JN_O13_T7D3B_EXPLICIT_TEST")=="1" and ctx.get("pve_explicit_d3b",false) and _pve_opening_d3b
    if _kind!="PVC" and not neutral: return false
    var s7_live: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if (not s7_live and ctx.get("leader_icon","")!="151102002") or str(ctx.get("leader_icon","")).is_empty() or int(ctx.get("leader_state",0)) not in [1,2,3]: return false
    if not neutral and (int(ctx.get("sceneid",0))<1 or int(ctx.get("sceneid",0))>=400): return false
    if neutral and (ctx.get("fight_child_type","")!="WORLD_BOSS" or ctx.get("town_name","")!="测试阵营据点" or ctx.get("guide_pending",true) or project_pve_d3b(_drop_report_d2).is_empty()): return false
    if neutral:
        for k in PVE_D3B["assets"]:
            if _texture("Res/"+str(k).trim_prefix("legacy_res/"))==null: return false
    var data: Dictionary=project_result_d3(_drop_report_d2,_kind)
    if data.is_empty(): return false
    var leader: String="Res/Cards/Alats/"+str(ctx["leader_icon"])+"_"+str(int(ctx["leader_state"])-1)+".png"
    if _texture(leader)==null: return false
    for row in data["m_cardsXueLiang"]:
        var cfg: Dictionary=_visuals["Cards"].get(str(int(row["m_card_id"])),{})
        if cfg.is_empty() or _texture("Res/Cards/head/"+str(cfg["c_icon"])+".png")==null: return false
    for k in RESULT_D3["assets"]:
        if _texture("Res/"+str(k).trim_prefix("legacy_res/"))==null: return false
    for k in RESULT_D3["reused"]:
        if _texture("Res/"+str(k).trim_prefix("legacy_res/"))==null: return false
    return render_result_shell_t8j(data,leader,neutral)
func render_result_shell_t8j(data: Dictionary,leader: String,neutral: bool) -> bool:
    if is_instance_valid(_result_panel_d3): return false
    if leader.is_empty() and not paid_scope_t8j(): return false
    var close_atlas: Texture2D=kill_atlas_d3c()
    if close_atlas==null: return false
    _result_data_d3=data.duplicate(true);_result_panel_d3=_group(self,"UIResult",size);_result_panel_d3.z_index=900;_result_panel_d3.mouse_filter=Control.MOUSE_FILTER_STOP
    var p: Control=_result_panel_d3;var w: float=size.x;var h: float=size.y
    var backing:=ColorRect.new();backing.color=Color.BLACK;backing.size=size;backing.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(backing)
    var bg: TextureRect=_sprite(p,"ResultBackground","Res/UIFight/Result/fight_bg.jpg",Vector2(w/2.0,h-569.0));bg.size=Vector2(w,1138);bg.position=Vector2(0,h-1138)
    var win: bool=data["m_attacker_win"];var key: String="drawn" if neutral else ("victory" if win else "lose")
    var top: Control=_group(p,"ResultHeader",Vector2(w,350));top.position=Vector2(0,-20)
    _result_halo_d3=_sprite(top,"idCartoonBack","Res/UIFight/Result/halo.png",Vector2(w/2,240),1.3);_result_halo_d3.pivot_offset=_result_halo_d3.size*0.5;_result_halo_d3.hide()
    var clip: Control=_group(top,"PortraitClip",Vector2(w,300));clip.position=Vector2(0,25);clip.clip_contents=true
    if not leader.is_empty():
        var portrait: TextureRect=_sprite(clip,"idCartoon",leader,Vector2(w/2.0,0));portrait.position.y=clip.size.y+72.0-portrait.size.y*0.5
    if not neutral: _sprite(top,"idTextBack","Res/UIFight/Result/textback-"+("nor" if win else "dis")+".png",Vector2(w/2,310))
    _result_title_d3=_group(top,"idText")
    if not result_bitmap_d3(_result_title_d3,"战斗结算" if neutral else ("战斗胜利" if win else "战斗失败"),key): return false
    _result_title_d3.position=Vector2(w/2,276)-_result_title_d3.size*0.5
    # Original UIResult.xml: idText visible=false; animated but never shown by UIResult.lua.
    _result_title_d3.hide()
    _sprite(top,"idResultBack","Res/UIFight/Result/"+key+".png",Vector2(w/2,297))
    for i in range(3):
        var center:=Vector2(w/2+float(i-1)*80,360)
        var off: TextureRect=_sprite(top,"idStar"+str(i+1)+"Dis","Res/UIFight/Result/star-dis.png",center);off.visible=win and not neutral
        var on: TextureRect=_sprite(top,"idStar"+str(i+1),"Res/UIFight/Result/star-nor.png",center);on.pivot_offset=on.size*0.5;on.set_meta("rest_position",on.position);on.hide();_result_stars_d3.append(on)
    if not win and not neutral:
        _label(p,"idXianTiShengLab1","先提升舰娘、装备实力，或",Vector2(w/2,h*0.766-75),25,"ffd15f")
        _label(p,"idXianTiShengLab2","调整阵型再来挑战吧！",Vector2(w/2,h*0.766-47),25,"ffd15f")
    var mid: float=h*(0.5-0.009375);var mid_h: float=h*0.165625
    if not leader.is_empty():
        var head: TextureRect=_sprite(p,"idDescExpendLabel","Res/UIFight/Result/text-jianjixiaohao.png",Vector2.ZERO);head.position=Vector2(35,mid+mid_h*0.031)
    for i in range(mini(5,data["m_cardsXueLiang"].size())):
        var row: Dictionary=data["m_cardsXueLiang"][i]
        var head_path: String=""
        if _paid_view_t8j.get("combined_k5",false):
            head_path=str(reward_lookup_t8i(row["m_card_id"],0).get("icon",""))
        else:
            var cfg: Dictionary=_visuals["Cards"][str(int(row["m_card_id"]))]
            head_path="Res/Cards/head/"+str(cfg["c_icon"])+".png"
        var center:=Vector2(w/2-230+i*115,mid+mid_h*0.556)
        _sprite(p,"CardBack"+str(i+1),"Res/UIPlay/110x110card.png",center,0.9)
        _sprite(p,"idSprite"+str(i+1),head_path,center,0.9)
        # XML ProgressTimer uses native 89x10 fill; its separate 95x16 child is left -3, centered vertically.
        var bar_center: Vector2=center+Vector2(0,58)
        _sprite(p,"idSpr"+str(i+1)+"ProgressSlot","Res/UIProgress/blood-k.png",bar_center)
        var bar:=TextureProgressBar.new();bar.name="idSpr"+str(i+1)+"Progress";bar.texture_progress=_texture("Res/UIProgress/blood-progress.png");bar.fill_mode=TextureProgressBar.FILL_LEFT_TO_RIGHT;bar.texture_progress_offset=Vector2.ZERO;bar.max_value=100;bar.step=0;bar.value=float(row["percentage"]);bar.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(bar);bar.size=bar.texture_progress.get_size();bar.position=bar_center-bar.size*0.5;_result_hp_d3.append(bar)
    var low: float=h*0.656;var label: TextureRect=_sprite(p,"idDescGetLabel","Res/UIFight/Result/text-huodedaoju.png",Vector2.ZERO);label.position=Vector2(35,low+h*0.24375*0.021)
    if data["m_drop_items"]["m_normaldrops"].is_empty():
        var no_prize: Label=_label(p,"idNoPrize","没有获得道具",Vector2(w/2,low+h*0.24375/2+33),25,"ffd15f")
        if neutral:
            no_prize.hide()
            no_prize.modulate.a=0.0
    # Nonempty item cells and reward panels are fenced until exact inherited resources and guide data close.
    _result_pending_d3=not data["m_drop_items"]["m_normaldrops"].is_empty()
    var close:=TextureButton.new();close.name="idBack";close.texture_normal=_texture("Res/UIPlay/btn-1-nor.png");close.texture_pressed=_texture("Res/UIPlay/btn-1-sel.png");close.ignore_texture_size=true;close.stretch_mode=TextureButton.STRETCH_SCALE;close.size=Vector2(174,68);close.position=Vector2(320-87,h-50-34);p.add_child(close)
    var close_text: Control=_group(close,"Text");close_text.mouse_filter=Control.MOUSE_FILTER_IGNORE
    kill_font_d3c(close_text,"关 闭",close.size*0.5,false,close_atlas)
    close.pressed.connect(func(): get_parent().call_deferred("_close_native_page"))
    tick_result_d3(0.0);return true
func tick_result_d3(dt: float) -> bool:
    if not is_instance_valid(_result_panel_d3) or not is_finite(dt) or dt<0: return false
    _result_age_d3+=dt;var neutral: bool=_kind=="PVE";var win: bool=_result_data_d3["m_attacker_win"] or neutral
    _result_title_d3.scale=Vector2.ONE*lerpf(5.0 if win else 2.0,1.0,clampf(_result_age_d3/(0.2 if win else 0.5),0,1))
    _result_title_d3.modulate.a=clampf(_result_age_d3/0.2,0,1) if win else 1.0
    _result_halo_d3.visible=win and _result_age_d3>=0.05;_result_halo_d3.rotation_degrees=-maxf(0,_result_age_d3-0.05)*72.0
    for i in range(3):
        var n: TextureRect=_result_stars_d3[i];var t: float=_result_age_d3-0.05-i*0.3;n.visible=win and not neutral and i<int(_result_data_d3["m_star"]) and t>=0
        var rest: Vector2=n.get_meta("rest_position")
        var move: float=clampf(t/0.4,0.0,1.0)
        var ease_factor: float=0.0 if move==0.0 else pow(2.0,10.0*(move-1.0))
        n.position=(Vector2(size.x/2.0,750.0)-n.size*0.5).lerp(rest,ease_factor)
        var sc: float=lerpf(5.0,1.0,clampf(t/0.3,0,1))
        if t>=0.3 and t<0.4: sc=lerpf(1.0,1.2,(t-0.3)/0.1)
        elif t>=0.4 and t<0.5: sc=lerpf(1.2,1.0,(t-0.4)/0.1)
        n.scale=Vector2.ONE*sc;n.modulate.a=clampf(t/0.2,0,1)
    return true
func result_report_d3() -> Dictionary:
    var stars: int=0;var bars: Array=[]
    for n in _result_stars_d3:
        if n.visible: stars+=1
    for b in _result_hp_d3: bars.append(b.value)
    return {"ready":is_instance_valid(_result_panel_d3),"data":_result_data_d3.duplicate(true),"stars":stars,"bars":bars,"normal_items_pending":_result_pending_d3,"settlement_authorized":false,"full_original_certified":false,"leader_fixture_only":true,"title":str(_result_title_d3.get_meta("text","")) if is_instance_valid(_result_title_d3) else ""}

const RESULT_D3={"source":{"assets/Model/Fight/SCFight.lua":"C24B395CE6260BABB408D0DA6A7E41B68FF95B86777BBE99374DE22C8F19CA37","assets/Model/Fight/Result/UIResult.lua":"1354882D2A57D5F7030056D7A5D8F2DE8806711BC657ED694DB283458989EB8D","assets/Model/Fight/Result/UIResult.xml":"267C640DBE236AE626B8E34DBB9F77CE35D406F8BA88F92328F25AB489E70372","assets/Model/Play/UICardBase.xml":"57173754D26120D4AD082A09739258FAED106D5F6F71A851A92873B6040A1EFB","assets/Model/Fight/Result/SCResult.lua":"B3DD72A8CE0828CC09ACA4096F308EFA6572061E9C0597D500C8524FEB15D61E","assets/Res/UIFight/Result/fight_bg.jpg":"130A16CFAEA95C7D4614CA2F540ED7A3732E3F47EF3F6097B579775F679FCFBD","assets/Res/UIFight/Result/halo.png":"01C98BF54C3447F09EBB593739701F1813F22B0E26AB600663B17D97734A449A","assets/Res/UIFight/Result/lose.png":"44563A806DF639CDABC359FFDE50D7A4C02250BD98E7DCF950FEE3489201102F","assets/Res/UIFight/Result/victory.png":"FA3C29B60C7FE7F0D283E0CEAEA4B1A9C08F993A752F517E0755829545B92FA6","assets/Res/UIFight/Result/textback-nor.png":"2067DDBE9E717EC4A2CA1414E325FF2EB68CE2E261A2D29960F093A01E121854","assets/Res/UIFight/Result/textback-dis.png":"244150B60F1702C9CB66C919E97AF320624E7C7280B254DB73DA7590272EEFC9","assets/Res/UIFight/Result/star-dis.png":"39D53AEEB48E5C61244EB49F39F84F8F7C7C46E072766B98BD8EF3A691C311C1","assets/Res/UIFight/Result/star-nor.png":"B8E3C82A6219795B33A376A95C78D3834AE9D33CF1E1146A640B6E428EAAC847","assets/Res/UIFight/Result/text-jianjixiaohao.png":"4096DF38EEBE50D96AB9EC1F2F316561FD6ADB8F83B391183C8F603728145A89","assets/Res/UIFight/Result/text-huodedaoju.png":"A536CB1C773615ED9772AF35E3290F43968F5BA5B4489C88F72D974D87073C61","assets/Res/UIProgress/blood-k.png":"C5AAE7A293B9D3A6BC7C246330CAE551EC33D6D565D6CD3B900B002AB27C36DD","assets/Res/UIProgress/blood-progress.png":"97A4144DA5B7BDD8DD4AC0F409BBA638C94B6347247102FDBE0D8D73085A9478","assets/Res/UIPlay/110x110card.png":"6D6159AE61155AA029035714C3AE2C6AFF5DFF22D7F81AAE3D671789F31678D3","assets/Res/UIPlay/btn-1-nor.png":"B5828854E93DF7B5EEEB1C59889311C164F72B296FF3DF0B298F50E9AF831873","assets/Res/UIPlay/btn-1-sel.png":"A86F54FBD3CE9A3B4FE1DA6B14B4601286888706D777744EB3D835B2A6C4F1E9","assets/Res/UIFont/victory.fnt":"03CAFA9F89215C1772ACB72C3A3B397EC7CE70A6F9C1EFD42B77C9DFBD39C8DB","assets/Res/UIFont/victory.png":"E84DE54D53BA359E22F3F696F659DF44A216F5B872D0CC36BA4DDF6930298F5F","assets/Res/UIFont/lose.fnt":"724C57DB893CAB8B12FC16E84732D3B1721BE8BD9ADB46A8C63EEEB97D42FE1D","assets/Res/UIFont/lose.png":"66A9B7EF0ECF6496BE06D245FE48A98AF7799FE1CFC86A33307D9E4D1B0F3F3C"},"assets":{"legacy_res/UIFight/Result/fight_bg.jpg":{"source":"assets/Res/UIFight/Result/fight_bg.jpg","sha256":"130A16CFAEA95C7D4614CA2F540ED7A3732E3F47EF3F6097B579775F679FCFBD"},"legacy_res/UIFight/Result/halo.png":{"source":"assets/Res/UIFight/Result/halo.png","sha256":"01C98BF54C3447F09EBB593739701F1813F22B0E26AB600663B17D97734A449A"},"legacy_res/UIFight/Result/lose.png":{"source":"assets/Res/UIFight/Result/lose.png","sha256":"44563A806DF639CDABC359FFDE50D7A4C02250BD98E7DCF950FEE3489201102F"},"legacy_res/UIFight/Result/victory.png":{"source":"assets/Res/UIFight/Result/victory.png","sha256":"FA3C29B60C7FE7F0D283E0CEAEA4B1A9C08F993A752F517E0755829545B92FA6"},"legacy_res/UIFight/Result/textback-nor.png":{"source":"assets/Res/UIFight/Result/textback-nor.png","sha256":"2067DDBE9E717EC4A2CA1414E325FF2EB68CE2E261A2D29960F093A01E121854"},"legacy_res/UIFight/Result/textback-dis.png":{"source":"assets/Res/UIFight/Result/textback-dis.png","sha256":"244150B60F1702C9CB66C919E97AF320624E7C7280B254DB73DA7590272EEFC9"},"legacy_res/UIFight/Result/star-dis.png":{"source":"assets/Res/UIFight/Result/star-dis.png","sha256":"39D53AEEB48E5C61244EB49F39F84F8F7C7C46E072766B98BD8EF3A691C311C1"},"legacy_res/UIFight/Result/star-nor.png":{"source":"assets/Res/UIFight/Result/star-nor.png","sha256":"B8E3C82A6219795B33A376A95C78D3834AE9D33CF1E1146A640B6E428EAAC847"},"legacy_res/UIFight/Result/text-jianjixiaohao.png":{"source":"assets/Res/UIFight/Result/text-jianjixiaohao.png","sha256":"4096DF38EEBE50D96AB9EC1F2F316561FD6ADB8F83B391183C8F603728145A89"},"legacy_res/UIFight/Result/text-huodedaoju.png":{"source":"assets/Res/UIFight/Result/text-huodedaoju.png","sha256":"A536CB1C773615ED9772AF35E3290F43968F5BA5B4489C88F72D974D87073C61"},"legacy_res/UIProgress/blood-k.png":{"source":"assets/Res/UIProgress/blood-k.png","sha256":"C5AAE7A293B9D3A6BC7C246330CAE551EC33D6D565D6CD3B900B002AB27C36DD"},"legacy_res/UIProgress/blood-progress.png":{"source":"assets/Res/UIProgress/blood-progress.png","sha256":"97A4144DA5B7BDD8DD4AC0F409BBA638C94B6347247102FDBE0D8D73085A9478"},"legacy_res/UIFont/victory.png":{"source":"assets/Res/UIFont/victory.png","sha256":"E84DE54D53BA359E22F3F696F659DF44A216F5B872D0CC36BA4DDF6930298F5F"},"legacy_res/UIFont/lose.png":{"source":"assets/Res/UIFont/lose.png","sha256":"66A9B7EF0ECF6496BE06D245FE48A98AF7799FE1CFC86A33307D9E4D1B0F3F3C"}},"reused":{"legacy_res/UIPlay/110x110card.png":{"source":"assets/Res/UIPlay/110x110card.png","sha256":"6D6159AE61155AA029035714C3AE2C6AFF5DFF22D7F81AAE3D671789F31678D3"},"legacy_res/UIPlay/btn-1-nor.png":{"source":"assets/Res/UIPlay/btn-1-nor.png","sha256":"B5828854E93DF7B5EEEB1C59889311C164F72B296FF3DF0B298F50E9AF831873"},"legacy_res/UIPlay/btn-1-sel.png":{"source":"assets/Res/UIPlay/btn-1-sel.png","sha256":"A86F54FBD3CE9A3B4FE1DA6B14B4601286888706D777744EB3D835B2A6C4F1E9"}},"fonts":{"victory":{"line_height":70,"chars":{"32":[0,0,0,0,0,0,10],"21033":[2,2,62,66,0,2,64],"25112":[2,70,64,70,0,0,64],"26007":[68,70,58,68,2,1,64],"32988":[2,142,62,66,0,2,64]}},"lose":{"line_height":70,"chars":{"32":[0,0,0,0,0,0,10],"22833":[2,2,62,66,1,1,64],"25112":[2,70,64,70,0,0,64],"26007":[68,70,58,68,3,1,64],"36133":[2,142,64,68,0,1,64]}}},"missing_panels":["Res/UIPlay/tmpTop.png","Res/UIPlay/tmpMiddle.png","Res/UIPlay/tmpBottom.png"]}

# T7D3A: separate explicit fixture entry; keep historical Result contract intact.
var _reward_cells_d3a: Array[Control]=[]
var _reward_rows_d3a: Array=[]
var _reward_panel_d3a: Control
var _reward_exp_bar_d3a: TextureProgressBar
var _reward_exp_label_d3a: Label
var _reward_money_label_d3a: Label
var _reward_target_d3a: float=0.0
var _reward_clock_d3a: float=0.0
var _reward_step_d3a: int=0
var _reward_drop_age_d3a: float=0.0
func project_reward_rows_d3a(items: Array) -> Dictionary:
    var out: Array=[]
    for i in range(mini(items.size(),8)):
        if _catalog_t8i!=null and not reward_row_valid_t8i(items[i]): return {}
        var item: Dictionary=items[i];var cfg: Dictionary=reward_lookup_t8i(item.get("m_item_id",0),item.get("m_type",-1))
        if cfg.is_empty(): return {}
        var typ: int=int(item.get("m_type",-1))
        if typ!=int(cfg["type"]): return {}
        var qty: int=1 if typ in [0,1] else int(item.get("m_item_inst_id",-1))
        if qty<0 or qty>999999: return {}
        out.append({"id":int(item["m_item_id"]),"text":"x"+str(qty),"icon":cfg["icon"],"color":cfg["color"]})
    return {"rows":out,"overflow":maxi(0,items.size()-8)}
func reward_quantity_d3a(p: Control,txt: String) -> void:
    var tex: Texture2D=_texture("Res/UIFont/zhujiemiantili20haowei_0.png");var spec: Dictionary=REWARD_D3A["font"];var x: float=0.0
    for i in range(txt.length()):
        var g: Array=spec["chars"][str(txt.unicode_at(i))];var a:=AtlasTexture.new();a.atlas=tex;a.region=Rect2(float(g[0]),float(g[1]),float(g[2]),float(g[3]))
        var n:=TextureRect.new();n.texture=a;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.size=Vector2(float(g[2]),float(g[3]));n.position=Vector2(x+float(g[4]),float(g[5]));p.add_child(n);x+=float(g[6])
    p.size=Vector2(x,float(spec["line_height"]));p.position=Vector2(103,106)-p.size;p.set_meta("text",txt)
func reward_label_d3a(p: Control,id: String,txt: String,x: float,y: float,color: String) -> Label:
    var n: Label=_label(p,id,txt,Vector2(x+130,y),25,color);n.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;return n
func open_result_rewards_d3a(ctx: Dictionary,rc: Dictionary) -> bool:
    if _catalog_t8i!=null: return false # projection only; native binding held
    if OS.get_environment("JN_O13_T7D3A_EXPLICIT_TEST")!="1" or is_instance_valid(_result_panel_d3) or not _drop_ready_d2: return false
    if ctx.get("fight_child_type","")!="FB" or int(ctx.get("sceneid",0))!=1 or int(ctx.get("fightidx",-1))!=0 or rc.get("guide_pending",true) or rc.get("levelup",true) or int(rc.get("level",0))!=10: return false
    var exp_after: float=float(rc.get("exp_after",-1));var initial: float=float(rc.get("initial_percentage",-1))
    if not is_finite(exp_after) or not is_finite(initial) or exp_after<0 or exp_after>=float(REWARD_D3A["next_exp"]) or initial!=0.0: return false
    var data: Dictionary=project_result_d3(_drop_report_d2,_kind)
    if data.is_empty() or not data["m_attacker_win"] or int(data["m_exp"])<=0 or int(data["m_money"])<=0 or int(data["m_gold"])!=0 or int(data["m_reputation"])!=0 or int(_drop_report_d2["m_result"].get("m_level_up",0))!=0: return false
    var proj: Dictionary=project_reward_rows_d3a(data["m_drop_items"]["m_normaldrops"])
    if proj.is_empty() or proj["rows"].is_empty(): return false
    for k in REWARD_D3A["assets"].keys()+REWARD_D3A["reused"].keys():
        if _texture("Res/"+str(k).trim_prefix("legacy_res/"))==null: return false
    if not open_result_d3(ctx): return false
    _reward_rows_d3a=proj["rows"].duplicate(true);_reward_panel_d3a=_group(_result_panel_d3,"ResultRewards",size);_reward_panel_d3a.z_index=10
    _reward_panel_d3a.set_meta("scene_name",REWARD_D3A["scene"]["scene_name"]);_reward_panel_d3a.set_meta("fight_name",REWARD_D3A["scene"]["fight_name"]);_reward_panel_d3a.set_meta("overflow",proj["overflow"])
    # Result XML top layer: top anchor at center + 23.4375% -75 (Cocos Y-up).
    var h: float=size.y;var w: float=size.x;var eh: float=h*0.1375;var ey: float=h*0.265625+75+eh*0.5
    render_exp_money_t8k(_reward_panel_d3a,int(rc["level"]),floorf(exp_after*100.0/float(REWARD_D3A["next_exp"])),ey,eh)
    # Scene name children have visible=false in XML; bind without forcing visibility.
    var scene_name: Label=_label(_reward_panel_d3a,"idFBName",REWARD_D3A["scene"]["scene_name"],Vector2(w/2,ey-eh*0.08-28),25,"ffd15f");scene_name.hide()
    var fight_name: Label=_label(_reward_panel_d3a,"idFightName",REWARD_D3A["scene"]["fight_name"],Vector2(w/2+7,ey-eh*0.08),25,"fffbf0");fight_name.hide()
    var menu: Control=_group(_reward_panel_d3a,"idItemMenu",Vector2(w,h*0.24375));menu.position=Vector2(0,h*0.656)
    for i in range(_reward_rows_d3a.size()):
        var row: Dictionary=_reward_rows_d3a[i];var center:=Vector2(w/2-230+115*(i%5),menu.size.y*(0.37 if i<5 else 0.80));var cell: Control=_group(menu,"idItem"+str(i+1),Vector2(110,110));cell.position=center-Vector2(55,55);cell.pivot_offset=Vector2(55,55)
        _sprite(cell,"idBack","Res/UIPlay/110x110card.png",Vector2(55,55));_sprite(cell,"idGround","Res/UIPlay/bj-"+str(row["color"])+".png",Vector2(55,55));_sprite(cell,"idHeadImage",row["icon"],Vector2(55,55));_sprite(cell,"idColor","Res/UIIcon/iconKuang/prop-"+str(row["color"])+".png",Vector2(55,55));reward_quantity_d3a(_group(cell,"idItemQuantity"),row["text"]);cell.hide();_reward_cells_d3a.append(cell)
    _result_pending_d3=false;return true
func tick_rewards_d3a(dt: float,frame: bool) -> bool:
    if not is_instance_valid(_reward_panel_d3a) or not is_finite(dt) or dt<0: return false
    _reward_clock_d3a+=dt;_reward_exp_bar_d3a.value=lerpf(0.0,_reward_target_d3a,clampf(_reward_clock_d3a/0.3,0,1))
    # Explicit coroutine-yield notification, not a replacement for native scheduler.
    if frame and _reward_step_d3a<17:
        _reward_step_d3a+=1
        var ex: int=int(_result_data_d3["m_exp"]);var money: int=int(_result_data_d3["m_money"])
        _reward_exp_label_d3a.text=str(ex if _reward_step_d3a==17 else int(floorf(float(ex)/16.0))*_reward_step_d3a)
        _reward_money_label_d3a.text=str(money if _reward_step_d3a==17 else int(floorf(float(money)/16.0))*_reward_step_d3a)
        return true
    if _reward_step_d3a<17: return true
    _reward_drop_age_d3a+=dt
    for i in range(_reward_cells_d3a.size()):
        var cell: Control=_reward_cells_d3a[i];cell.visible=_reward_drop_age_d3a>=0.3;var t: float=clampf((_reward_drop_age_d3a-0.3)/(0.1*(i+1)),0,1);cell.scale=Vector2.ONE*lerpf(3.6,0.9,t);cell.modulate.a=t
    return true
func reward_report_d3a() -> Dictionary:
    var out: Array=[]
    for i in range(_reward_cells_d3a.size()):
        var c: Control=_reward_cells_d3a[i];var qty: Control=c.get_node("idItemQuantity") as Control;var icon: TextureRect=c.get_node("idHeadImage") as TextureRect
        out.append({"text":qty.get_meta("text"),"icon":icon.get_meta("source_path"),"center":[c.position.x+55,c.position.y+55],"scale":c.scale.x,"visible":c.visible,"id":_reward_rows_d3a[i]["id"]})
    return {"ready":is_instance_valid(_reward_panel_d3a),"count":out.size(),"rows":out,"exp":_reward_exp_label_d3a.text,"money":_reward_money_label_d3a.text,"percent":_reward_exp_bar_d3a.value,"scene_name":_reward_panel_d3a.get_meta("scene_name"),"fight_name":_reward_panel_d3a.get_meta("fight_name"),"overflow":_reward_panel_d3a.get_meta("overflow"),"settlement_authorized":false}

const REWARD_D3A={"source":{"assets/Model/Fight/Result/UIResult.lua":"1354882D2A57D5F7030056D7A5D8F2DE8806711BC657ED694DB283458989EB8D","assets/Model/Fight/Result/UIResult.xml":"267C640DBE236AE626B8E34DBB9F77CE35D406F8BA88F92328F25AB489E70372","assets/Model/Play/UISimpleItemBase.lua":"AF5F98C20EDD81E3F14CF7E5145EF223F772142AE749EDBD2C22905E2B395E94","assets/Model/Play/UISimpleItemBase.xml":"F83108054DD62A3F5125ECAFC3A08D70DE8A04616BA31DB73B631AA9689523CC","assets/Model/GPlayHelper.lua":"453A3F512F3287097ACBE0B4A908ED7C6DC3A264CFB83A2CB2DFD2EAD33A0E24","assets/Model/Play/Guide/SCGuide.lua":"A6F9CED206C600E0332E2E3EF360976A59DD6FC48EE8674EF52AAFD18369A6B0","assets/Model/Config/Cards/p5596404.lua":"16F8109DF05A597DBB3B18535A6C4C1924785070E6C6CD2999760799CC007751","assets/Model/Config/Fabaos/p7847531.lua":"BF1E52A5E464AAE8735196C3438D0089C2030429784AD3B92AC321957013E294","assets/Model/Config/Items/p75.lua":"28290193064736E19983BE5A67C22F721038A67022A7277EDC1D0ACFB8464918","assets/Model/Config/NormalScenes/p0.lua":"7AF44EC7176A737CB3C270320330A062376A37F9B08010516B152AC482DE9221","assets/Model/Config/Levels.lua":"97A2916FA36BE20A01360BF6366CC0DAD81E27E17872F79C6C7ADDBE27416260","assets/Model/Config/LevelUpRewards.lua":"31307DAE51E22404B25E823E1923C5B6C506954D61D98EC44D151F3343058C41","assets/Res/UIFont/zhujiemiantili20haowei.fnt":"1551836258EDAACEFF051ED3A6B23260EB819D005F182BD3538B24843554BDE9","assets/Res/UIFont/zhujiemiantili20haowei_0.png":"083C1763EB1B19E4F3C0D86A6DBBDE8E72CFD6E1EA5E127A2E18547133EEFAB6","assets/Res/UIPlay/exp.png":"C5F18D294331BCDDBA85C8D0882749D792567AF1D82858E879CCEFA2AD8BD7C1","assets/Res/UIPlay/exp-k.png":"CE1E67C7374304BCB89DAB9727FCBA62F79B899B9184625B0810774E45E5176D","assets/Res/UIPlay/exp-progress.png":"ED1FEF97C9349BD06234B9C2CFA1F9B4033B7A26D2ABDF29D0E5A95AB43DE755","assets/Res/UIPlay/prop-money.png":"C0B70922E21F4AE41A18B73881F5222BC0CC51AC643691EB060ED03D7FF3F323","assets/Res/UIPlay/line2.png":"25976B5359F097A9620DF5E7855E1400783B5115211CDF1CDA68258888B763FD"},"items":{"151102912":{"name":"定远号+9","type":0,"color":"orange","icon":"Res/Cards/head/151102002.png"},"251121001":{"name":"哈乞开斯炮","type":1,"color":"orange","icon":"Res/Fabaos/MiniFabaos/251121001.png"},"6076":{"name":"纯净核心","type":2,"color":"purple","icon":"Res/Items/MiniItems/6076.png"}},"scene":{"sceneid":1,"fightidx":0,"scene_name":"零二章 提督的作用","fight_name":"世界的变化"},"level":10,"next_exp":128,"font":{"chars":{"37":[0,0,20,29,-1,-1,18],"46":[63,60,7,29,-1,-1,5],"47":[17,60,13,29,-1,-1,11],"48":[60,0,14,29,-1,-1,12],"49":[77,0,14,29,-1,-1,12],"50":[94,0,14,29,-1,-1,12],"51":[0,30,14,29,-1,-1,12],"52":[42,0,15,29,-1,-1,13],"53":[17,30,14,29,-1,-1,12],"54":[34,30,14,29,-1,-1,12],"55":[51,30,14,29,-1,-1,12],"56":[68,30,14,29,-1,-1,12],"57":[85,30,14,29,-1,-1,12],"73":[111,0,8,29,-1,-1,6],"76":[33,60,12,29,-1,-1,10],"80":[102,30,14,29,-1,-1,12],"86":[23,0,16,29,-1,-1,14],"118":[0,60,14,29,-1,-1,12],"120":[48,60,12,29,-1,-1,10]},"line_height":27},"assets":{"legacy_res/UIPlay/exp.png":"C5F18D294331BCDDBA85C8D0882749D792567AF1D82858E879CCEFA2AD8BD7C1","legacy_res/UIFont/zhujiemiantili20haowei_0.png":"083C1763EB1B19E4F3C0D86A6DBBDE8E72CFD6E1EA5E127A2E18547133EEFAB6"},"reused":{"legacy_res/Cards/head/151102002.png":"6CC207FC8BAD09F316359A2A16AB7DA3AED64DD74F0EBFEE11835D39F24C7948","legacy_res/Fabaos/MiniFabaos/251121001.png":"F20EF995DF9D1F07438E3F6223950BAC9ACE9E34CA34DB5B6628851266DC4083","legacy_res/Items/MiniItems/6076.png":"3F5998361897B853946069EC579492549231C438FA4D18DF4013899E98BBA6BD","legacy_res/UIIcon/iconKuang/prop-orange.png":"EDB866E7AFE78E761B13A233C43CA78751D4444182875A99769D6F8F2B8EDD26","legacy_res/UIIcon/iconKuang/prop-purple.png":"2BA9F33E32F241492B5E63E8A095E8BF47C9E8AD816E4A639FCAE54F49043E27","legacy_res/UIPlay/110x110card.png":"6D6159AE61155AA029035714C3AE2C6AFF5DFF22D7F81AAE3D671789F31678D3","legacy_res/UIPlay/bj-orange.png":"D393A589909E94F302911A36E65841DD9639CC6249B38501973BF9BFD51A0D9C","legacy_res/UIPlay/bj-purple.png":"E2FD4C2BBF723D7A9B16F4BBEE88E68E5C55CCC8AA7E66B3410973CE5F406262","legacy_res/UIPlay/exp-k.png":"CE1E67C7374304BCB89DAB9727FCBA62F79B899B9184625B0810774E45E5176D","legacy_res/UIPlay/exp-progress.png":"ED1FEF97C9349BD06234B9C2CFA1F9B4033B7A26D2ABDF29D0E5A95AB43DE755","legacy_res/UIPlay/line2.png":"25976B5359F097A9620DF5E7855E1400783B5115211CDF1CDA68258888B763FD","legacy_res/UIPlay/prop-money.png":"C0B70922E21F4AE41A18B73881F5222BC0CC51AC643691EB060ED03D7FF3F323"}}

# T7D3B: explicit PVE Result fixture. No settlement or popup/network side effects.
var _pve_opening_d3b: bool=false
var _pve_panel_d3b: Control
var _pve_cells_d3b: Array[Control]=[]
var _pve_rows_d3b: Array=[]
var _pve_queue_d3b: Array=[]
var _pve_age_d3b: float=0.0
var _pve_drop_started_d3b: bool=false
func project_pve_d3b(report: Dictionary) -> Dictionary:
    var r: Dictionary=report.get("m_result",{})
    if int(r.get("m_type",0)) not in [7,8]: return {}
    for k in ["m_hurt","m_total_hurt","m_rank","m_money","m_gold"]:
        if not r.has(k) or not (r[k] is int or r[k] is float): return {}
        var v: float=float(r[k])
        if not is_finite(v) or v<0 or v!=floorf(v): return {}
    var data: Dictionary=project_result_d3(report,"PVE")
    if data.is_empty(): return {}
    var items: Dictionary=data["m_drop_items"]
    var rows: Dictionary=project_reward_rows_d3a(items["m_normaldrops"])
    if rows.is_empty(): return {}
    var queue: Array=[]
    if not items["m_extradrops"].is_empty(): queue.append({"entry":"ShowBattleKill","items":items["m_extradrops"].duplicate(true)})
    if not items["m_boxes"].is_empty(): queue.append({"entry":"ShowBattleEnemyWin","items":items["m_boxes"].duplicate(true)})
    return {"data":data,"rows":rows["rows"],"overflow":rows["overflow"],"queue":queue}
func open_result_pve_d3b(ctx: Dictionary) -> bool:
    if _catalog_t8i!=null: return false # projection only; native binding held
    if OS.get_environment("JN_O13_T7D3B_EXPLICIT_TEST")!="1" or _kind!="PVE" or is_instance_valid(_result_panel_d3) or not _drop_ready_d2: return false
    # Only retained-card-menu branch, explicit known test town, no Guide or real reward context.
    if ctx.get("fight_child_type","")!="WORLD_BOSS" or ctx.get("town_name","")!="测试阵营据点" or ctx.get("guide_pending",true): return false
    var proj: Dictionary=project_pve_d3b(_drop_report_d2)
    if proj.is_empty(): return false
    # This pass does not open other currency/reputation/level-up branches.
    for k in ["m_money","m_gold","m_exp","m_reputation"]:
        if int(proj["data"][k])!=0: return false
    if not proj["data"]["m_drop_items"]["m_sociatydrops"].is_empty(): return false
    for k in PVE_D3B["assets"].keys()+REWARD_D3A["assets"].keys()+REWARD_D3A["reused"].keys():
        if _texture("Res/"+str(k).trim_prefix("legacy_res/"))==null: return false
    var core: Dictionary=ctx.duplicate(true);core["pve_explicit_d3b"]=true
    _pve_opening_d3b=true
    var opened: bool=open_result_d3(core)
    _pve_opening_d3b=false
    if not opened: return false
    _pve_panel_d3b=_group(_result_panel_d3,"ResultPVE",size);_pve_panel_d3b.z_index=10
    _pve_rows_d3b=proj["rows"].duplicate(true);_pve_queue_d3b=proj["queue"].duplicate(true)
    # XML's top block and node-relative positions (Cocos y-up -> Godot y-down).
    var eh: float=size.y*0.1375
    var notify: Control=_group(_pve_panel_d3b,"idLoseNotify",Vector2(size.x,eh));notify.position=Vector2(0,size.y*0.265625+75.0);notify.hide()
    var town: Control=_group(notify,"idTextPVE",Vector2(size.x,eh));town.position=Vector2(0,-eh*0.5)
    var title_y: float=eh*0.5-eh*0.08-14.0
    _label(town,"idCellName",str(ctx["town_name"])+"之战",Vector2(size.x/2.0+7,title_y),25,"FFD15F")
    var stats: Control=_group(notify,"idPVENode",Vector2(size.x,eh));stats.position=Vector2(0,-eh*0.5)
    var entries: Array=[["idPVEHurt","本次伤害：","idPVEHurtVal","m_hurt",28.0],["idPVETotalHurt","总伤害：","idPVETotalHurtVal","m_total_hurt",0.0],["idPVESort","当前排名：","idPVESortVal","m_rank",-28.0]]
    for entry in entries:
        var y: float=-eh*0.08-float(entry[4])
        reward_label_d3a(stats,str(entry[0]),str(entry[1]),213,y,"FFD15F")
        reward_label_d3a(stats,str(entry[2]),str(int(proj["data"][entry[3]])),313,y,"FFFBF0")
    return render_pve_cells_t8j(int(proj["overflow"]))
func render_pve_cells_t8j(overflow: int) -> bool:
    # Preserve the already accepted portrait/HP geometry and original 8-cell menu.
    var menu: Control=_group(_pve_panel_d3b,"idItemMenu",Vector2(size.x,size.y*0.24375));menu.position=Vector2(0,size.y*0.656)
    for i in range(_pve_rows_d3b.size()):
        var row: Dictionary=_pve_rows_d3b[i];var center:=Vector2(size.x/2-230+115*(i%5),menu.size.y*(0.37 if i<5 else 0.80))
        var cell: Control=_group(menu,"idItem"+str(i+1),Vector2(110,110));cell.position=center-Vector2(55,55);cell.pivot_offset=Vector2(55,55)
        _sprite(cell,"idBack","Res/UIPlay/110x110card.png",Vector2(55,55));_sprite(cell,"idGround","Res/UIPlay/bj-"+str(row["color"])+".png",Vector2(55,55));_sprite(cell,"idHeadImage",row["icon"],Vector2(55,55));_sprite(cell,"idColor","Res/UIIcon/iconKuang/prop-"+str(row["color"])+".png",Vector2(55,55));reward_quantity_d3a(_group(cell,"idItemQuantity"),row["text"]);cell.hide();_pve_cells_d3b.append(cell)
    _result_pending_d3=false
    _pve_panel_d3b.set_meta("overflow",overflow)
    return true
func begin_pve_drop_d3b() -> bool:
    # Explicit acknowledgment of GetPrize/LevelUp stage; do not synthesize native coroutine scheduling.
    if not is_instance_valid(_pve_panel_d3b) or _pve_drop_started_d3b or _result_age_d3<0.35: return false
    _pve_drop_started_d3b=true
    return true
func tick_pve_d3b(dt: float) -> bool:
    if not is_instance_valid(_pve_panel_d3b) or not is_finite(dt) or dt<0: return false
    if not tick_result_d3(dt): return false
    if not _pve_drop_started_d3b: return true
    _pve_age_d3b+=dt
    var empty_label: Label=_result_panel_d3.get_node_or_null("idNoPrize") as Label
    if empty_label!=null:
        empty_label.show();empty_label.modulate.a=clampf(_pve_age_d3b/0.1,0,1)
    for i in range(_pve_cells_d3b.size()):
        var cell: Control=_pve_cells_d3b[i];cell.visible=_pve_age_d3b>=0.2
        var t: float=clampf((_pve_age_d3b-0.2)/(0.1*(i+1)),0,1);cell.scale=Vector2.ONE*lerpf(3.6,0.9,t);cell.modulate.a=t
    return true
func pve_report_d3b() -> Dictionary:
    if not is_instance_valid(_pve_panel_d3b): return {"ready":false}
    var rows: Array=[]
    for i in range(_pve_cells_d3b.size()):
        var n: Control=_pve_cells_d3b[i];var q: Control=n.get_node("idItemQuantity") as Control;var icon: TextureRect=n.get_node("idHeadImage") as TextureRect
        rows.append({"id":_pve_rows_d3b[i]["id"],"text":q.get_meta("text"),"visible":n.visible,"scale":n.scale.x,"center":[n.position.x+55,n.position.y+55],"icon":icon.get_meta("source_path")})
    var top: Control=_result_panel_d3.get_node("ResultHeader") as Control
    var off: int=0
    for i in range(3):
        if (top.get_node("idStar"+str(i+1)+"Dis") as TextureRect).visible: off+=1
    var empty_label: Label=_result_panel_d3.get_node_or_null("idNoPrize") as Label
    return {"no_prize_visible":empty_label!=null and empty_label.visible,"ready":true,"title":_result_title_d3.get_meta("text"),"halo":_result_halo_d3.visible,"off_stars":off,"stars":result_report_d3()["stars"],"back":(top.get_node("idResultBack") as TextureRect).get_meta("source_path"),"hurt":(_pve_panel_d3b.get_node("idLoseNotify/idPVENode/idPVEHurtVal") as Label).text,"total":(_pve_panel_d3b.get_node("idLoseNotify/idPVENode/idPVETotalHurtVal") as Label).text,"rank":(_pve_panel_d3b.get_node("idLoseNotify/idPVENode/idPVESortVal") as Label).text,"town":(_pve_panel_d3b.get_node("idLoseNotify/idTextPVE/idCellName") as Label).text,"rows":rows,"popup_queue":_pve_queue_d3b.duplicate(true),"notify_visible":(_pve_panel_d3b.get_node("idLoseNotify") as Control).visible,"drop_started":_pve_drop_started_d3b,"popup_dispatched":false,"textback_other_pending":true,"settlement_authorized":false}

const PVE_D3B={"source":{"assets/Model/Fight/Result/UIResult.lua":"1354882D2A57D5F7030056D7A5D8F2DE8806711BC657ED694DB283458989EB8D","assets/Model/Fight/Result/UIResult.xml":"267C640DBE236AE626B8E34DBB9F77CE35D406F8BA88F92328F25AB489E70372","assets/Model/Fight/SCFight.lua":"C24B395CE6260BABB408D0DA6A7E41B68FF95B86777BBE99374DE22C8F19CA37","assets/Model/Fight/FightDataParser.lua":"E0EAC518123A367764DF7633B3CE2CBFFA14791CA07DC42D87459E3302E03F3B","assets/Res/UIFont/drawn.fnt":"F2DB1EF1980563D41D2E50C95DC8C0162494BFB9FD40D0C562B0AB37BD133BDA","assets/Res/UIFont/drawn.png":"CDF85C60B3899534D9CDFC53BB2CA082DD317C6DD1D9747C33CEB667B6894AEA","assets/Res/UIFight/Result/drawn.png":"0254BA2FC91C00634E2BCD16A706F84CFE5338E89FF7C4987095D228904C19BC"},"assets":{"legacy_res/UIFont/drawn.png":"CDF85C60B3899534D9CDFC53BB2CA082DD317C6DD1D9747C33CEB667B6894AEA","legacy_res/UIFight/Result/drawn.png":"0254BA2FC91C00634E2BCD16A706F84CFE5338E89FF7C4987095D228904C19BC"},"font":{"chars":{"32":[0,0,0,0,0,0,10],"25112":[2,2,64,68,0,1,64],"26007":[68,2,56,66,4,2,64],"31639":[2,72,62,70,1,0,64],"32467":[2,144,64,68,0,1,64]},"line_height":70},"pending":["Res/UIFight/Result/textback-other.png","ShowBattleKill","ShowBattleEnemyWin"],"scope":"explicit PVE 7/8, no currency, retained card menu, test town"}

# T7D3C: source-locked BattleKill preview. BattleEnemyWin remains gated.
var _kill_panel_d3c: Control
var _kill_dispatched_d3c: bool=false
var _kill_closed_d3c: bool=false
var _kill_rows_d3c: Array=[]
func project_kill_d3c(items: Array) -> Dictionary:
    var rows: Array=[]
    var xs: Array=[142,247,353,458]
    match items.size():
        1: xs=[300]
        2: xs=[200,400]
        3: xs=[150,300,450]
    for i in range(mini(items.size(),4)):
        if not items[i] is Dictionary: return {}
        if _catalog_t8i!=null and not reward_row_valid_t8i(items[i]): return {}
        var item: Dictionary=items[i]
        var cfg: Dictionary=reward_lookup_t8i(item.get("m_item_id",0),item.get("m_type",-1))
        if cfg.is_empty() or int(item.get("m_type",-1))!=int(cfg["type"]): return {}
        var q: int=int(item.get("m_item_inst_id",1)) if int(item["m_type"])==2 else 1
        if q<1 or q>999999: return {}
        rows.append({"id":int(item["m_item_id"]),"name":cfg["name"],"icon":cfg["icon"],"color":cfg["color"],"quantity":"x"+str(q) if q>1 else "","x":xs[i]})
    return {"rows":rows,"overflow":maxi(0,items.size()-4),"total":items.size()}
# Load only this source-verified PNG directly, without the broken import remap.
func kill_atlas_d3c() -> Texture2D:
    var path: String="res://legacy_res/UIFont/30haohan_0.png"
    if not FileAccess.file_exists(path): return null
    var bytes: PackedByteArray=FileAccess.get_file_as_bytes(path)
    if bytes.is_empty(): return null
    var image:=Image.new()
    if image.load_png_from_buffer(bytes)!=OK or image.is_empty(): return null
    if image.get_size()!=Vector2i(580,580): return null
    return ImageTexture.create_from_image(image)
func kill_font_d3c(p: Control,txt: String,anchor: Vector2,bottom: bool,tex: Texture2D) -> void:
    var x: float=0.0
    for i in range(txt.length()):
        var g: Array=KILL_FONT_D3C[str(txt.unicode_at(i))]
        var a:=AtlasTexture.new();a.atlas=tex;a.region=Rect2(float(g[0]),float(g[1]),float(g[2]),float(g[3]))
        var n:=TextureRect.new();n.texture=a;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.size=Vector2(float(g[2]),float(g[3]));n.position=Vector2(x+float(g[4]),float(g[5]));p.add_child(n);x+=float(g[6])
    p.size=Vector2(x,30);p.position=anchor-Vector2(x*0.5,30.0 if bottom else 15.0);p.set_meta("text",txt)
func open_kill_d3c() -> bool:
    if _catalog_t8i!=null: return false # projection only; native binding held
    if OS.get_environment("JN_O13_T7D3C_EXPLICIT_TEST")!="1" or _kill_dispatched_d3c or not is_instance_valid(_pve_panel_d3b) or not _pve_drop_started_d3b: return false
    # Native DropItem waits 0.2 then #items*0.1+0.2 for nonempty normal drops.
    var normal: Array=_result_data_d3["m_drop_items"]["m_normaldrops"]
    if _pve_age_d3b+0.00001 < (0.4+normal.size()*0.1 if not normal.is_empty() else 0.0): return false
    if _pve_queue_d3b.is_empty() or _pve_queue_d3b[0]["entry"]!="ShowBattleKill": return false
    var projection: Dictionary=project_kill_d3c(_pve_queue_d3b[0]["items"])
    if projection.is_empty() or projection["rows"].is_empty(): return false
    return render_kill_t8j(projection)
func render_kill_t8j(projection: Dictionary) -> bool:
    if _kill_dispatched_d3c or not is_instance_valid(_result_panel_d3): return false
    if _catalog_t8i!=null and not paid_scope_t8j(): return false
    for path in ["Res/UIPlay/screencover.png","Res/UIPlay/k-scale3.png","Res/UIPlay/biaotidikuang.png","Res/UIPlay/btn-1-nor.png","Res/UIPlay/btn-1-sel.png"]:
        if _texture(path)==null: return false
    for r in projection["rows"]:
        for path in [r["icon"],"Res/UIPlay/bj-"+str(r["color"])+".png","Res/UIIcon/iconKuang/prop-"+str(r["color"])+".png"]:
            if _texture(path)==null: return false
    var kill_atlas: Texture2D=kill_atlas_d3c()
    if kill_atlas==null: return false
    _kill_rows_d3c=projection["rows"].duplicate(true)
    _kill_panel_d3c=_group(_result_panel_d3,"BattleKill",size);_kill_panel_d3c.z_index=254;_kill_panel_d3c.mouse_filter=Control.MOUSE_FILTER_STOP
    _kill_panel_d3c.set_meta("overflow",projection["overflow"])
    var shade: TextureRect=_sprite(_kill_panel_d3c,"ScreenCover","Res/UIPlay/screencover.png",size*0.5)
    shade.position=Vector2.ZERO;shade.size=size
    var panel: Control=_group(_kill_panel_d3c,"Panel",Vector2(568,350));panel.position=(size-panel.size)*0.5
    _sprite(panel,"PanelArt","Res/UIPlay/k-scale3.png",panel.size*0.5)
    var bar: TextureRect=_sprite(panel,"TitleBack","Res/UIPlay/biaotidikuang.png",Vector2(284,10))
    bar.position=Vector2(284-bar.size.x*0.5,10-bar.size.y)
    kill_font_d3c(_group(panel,"idTitle"),"最后一击",Vector2(284,-3),true,kill_atlas)
    var menu: Control=_group(panel,"Menu",panel.size);menu.position=Vector2(-568*0.03,350*0.02)
    for i in range(4):
        var cell: Control=_group(menu,"idPrize"+str(i+1),Vector2(110,110))
        if i>=_kill_rows_d3c.size(): cell.hide();continue
        var r: Dictionary=_kill_rows_d3c[i]
        cell.position=Vector2(float(r["x"]),350*0.41)-Vector2(55,55)
        _sprite(cell,"idBack","Res/UIPlay/110x110card.png",Vector2(55,55))
        _sprite(cell,"idGround","Res/UIPlay/bj-"+str(r["color"])+".png",Vector2(55,55))
        _sprite(cell,"idHeadImage",r["icon"],Vector2(55,55))
        _sprite(cell,"idColor","Res/UIIcon/iconKuang/prop-"+str(r["color"])+".png",Vector2(55,55))
        if paid_scope_t8j():
            var meta: Dictionary=_paid_view_t8j["display_metadata"][str(int(r["id"]))]
            if not str(meta["mark"]).is_empty():
                # Original centered anchor (-2,+1 Cocos y-up).
                _sprite(cell,"idRecipe",str(meta["mark"]),Vector2(53,54))
        _label(cell,"idName",r["name"],Vector2(55,125),24,"FECD93")
        var q: Control=_group(cell,"idQuantity")
        if not str(r["quantity"]).is_empty(): reward_quantity_d3a(q,r["quantity"])
        q.set_meta("text",r["quantity"]);q.hide()
    var share: Control=_group(panel,"idShare");share.hide()
    var confirm:=TextureButton.new();confirm.name="idGetPrize";confirm.texture_normal=_texture("Res/UIPlay/btn-1-nor.png");confirm.texture_pressed=_texture("Res/UIPlay/btn-1-sel.png");confirm.ignore_texture_size=true;confirm.stretch_mode=TextureButton.STRETCH_SCALE;confirm.size=Vector2(174,68);confirm.position=Vector2(284,315)-confirm.size*0.5;panel.add_child(confirm)
    kill_font_d3c(_group(confirm,"ButtonText"),"确 定",confirm.size*0.5,false,kill_atlas)
    confirm.pressed.connect(close_kill_d3c)
    _kill_dispatched_d3c=true
    return true
func close_kill_d3c() -> void:
    if not is_instance_valid(_kill_panel_d3c) or _kill_closed_d3c: return
    _kill_closed_d3c=true;_kill_panel_d3c.hide();_kill_panel_d3c.queue_free()
    if paid_scope_t8j():
        var back: BaseButton=_result_panel_d3.get_node("idBack") as BaseButton
        back.disabled=false
func kill_report_d3c() -> Dictionary:
    return {"dispatched":_kill_dispatched_d3c,"closed":_kill_closed_d3c,"rows":_kill_rows_d3c.duplicate(true),"queue":_pve_queue_d3b.duplicate(true),"box_pending":_pve_queue_d3b.any(func(q): return q["entry"]=="ShowBattleEnemyWin"),"settlement_authorized":false}

const KILL_FONT_D3C={"32":[560,330,17,32,-1,-1,15],"19968":[490,0,32,32,-1,-1,30],"20987":[490,66,32,32,-1,-1,30],"21518":[35,165,32,32,-1,-1,30],"23450":[350,198,32,32,-1,-1,30],"26368":[455,297,32,32,-1,-1,30],"30830":[105,396,32,32,-1,-1,30],"20851":[210,66,32,32,-1,-1,30],"38381":[105,0,32,32,-1,-1,30]}

# T7D3C1: source-derived data-only BattleEnemyWin preview. No UI or actual grants.
# Captured dependency gaps are deliberately NOT bypassed, even for the default cover.
var _box_logic_d3c1: Dictionary={}
const BOX_BLOCKERS_D3C1: Array=["Res/UIPlay/Active/prize-di.png","Res/Animation/buycard.plist","Res/Animation/buycard2.plist"]
func box_int_d3c1(v: Variant) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and absf(float(v))<=4294967295.0
func project_box_d3c1(items: Array) -> Dictionary:
    if items.is_empty() or items.size()>3: return {"ok":false,"reason":"VISIBLE_SLOT_SCOPE"}
    var hit: int=-1
    var rows: Array=[]
    var blockers: Array=BOX_BLOCKERS_D3C1.duplicate()
    for i in range(items.size()):
        if not items[i] is Dictionary: return {"ok":false,"reason":"ITEM_FORMAT"}
        var item: Dictionary=items[i]
        var id: Variant=item.get("m_item_id")
        var typ: Variant=item.get("m_type")
        if not box_int_d3c1(id) or not box_int_d3c1(typ): return {"ok":false,"reason":"ITEM_FORMAT"}
        var cfg: Dictionary=reward_lookup_t8i(id,typ)
        if cfg.is_empty() or int(typ)!=int(cfg["type"]): return {"ok":false,"reason":"ITEM_CONFIG"}
        var h: Variant=item.get("m_hit",0)
        if not box_int_d3c1(h) or int(h) not in [0,1]: return {"ok":false,"reason":"HIT_FORMAT"}
        if int(h)==1:
            if hit!=-1: return {"ok":false,"reason":"MULTIPLE_HITS"}
            hit=i
        var q: Variant=item.get("m_item_inst_id",1) if int(typ)==2 else 1
        if not box_int_d3c1(q) or int(q)<1: return {"ok":false,"reason":"QUANTITY"}
        var b: Variant=item.get("m_box_type")
        if b!=null and not box_int_d3c1(b): return {"ok":false,"reason":"COVER_FORMAT"}
        var cover: String="Res/UIPlay/Active/cardback.png" if b==null or int(b)<0 else "Res/UIPlay/Active/cardback-"+str(int(b))+".png"
        if cover!="Res/UIPlay/Active/cardback.png" and not blockers.has(cover): blockers.append(cover)
        rows.append({"item":item.duplicate(true),"quantity":int(q),"cover_path":cover})
    if hit==-1: return {"ok":false,"reason":"NO_HIT"}
    return {"ok":true,"rows":rows,"hit_index":hit,"visual_blockers":blockers,"visual_ready":false,"settlement_authorized":false}
func open_box_logic_d3c1() -> bool:
    if _catalog_t8i!=null: return false # projection only; native binding held
    if OS.get_environment("JN_O13_T7D3C1_EXPLICIT_TEST")!="1" or not _box_logic_d3c1.is_empty() or not is_instance_valid(_pve_panel_d3b) or not _pve_drop_started_d3b: return false
    var normal: Array=_result_data_d3["m_drop_items"]["m_normaldrops"]
    if _pve_age_d3b+0.00001 < (0.4+normal.size()*0.1 if not normal.is_empty() else 0.0): return false
    var box: Array=[]
    for q in _pve_queue_d3b:
        if q["entry"]=="ShowBattleKill" and not _kill_dispatched_d3c: return false
        if q["entry"]=="ShowBattleEnemyWin": box=q["items"]
    var proj: Dictionary=project_box_d3c1(box)
    if not proj["ok"]: return false
    _box_logic_d3c1={"state":2,"phase":"READY","selected":0,"elapsed":0.0,"locked":false,"confirm_enabled":false,"closed":false,"rows":proj["rows"],"hit_index":proj["hit_index"],"visual_ready":false,"visual_blockers":proj["visual_blockers"],"settlement_authorized":false}
    return true
func open_box_visual_d3c1() -> bool:
    # Actual sprite dependencies and cross-model presentation are not certified.
    return false
func choose_box_logic_d3c1(idx: int) -> bool:
    if _box_logic_d3c1.is_empty() or _box_logic_d3c1["phase"]!="READY": return false
    var rows: Array=_box_logic_d3c1["rows"]
    if idx<1 or idx>rows.size(): return false
    var hit: int=int(_box_logic_d3c1["hit_index"])
    var tmp: Dictionary=rows[idx-1];rows[idx-1]=rows[hit];rows[hit]=tmp
    _box_logic_d3c1["selected"]=idx;_box_logic_d3c1["hit_index"]=idx-1
    _box_logic_d3c1["phase"]="FLIP_SELECTED";_box_logic_d3c1["locked"]=true
    return true
func tick_box_logic_d3c1(dt: float) -> bool:
    if _box_logic_d3c1.is_empty() or int(_box_logic_d3c1["selected"])==0 or int(_box_logic_d3c1["state"])!=2 or not is_finite(dt) or dt<0: return false
    var t: float=minf(1.5,float(_box_logic_d3c1["elapsed"])+dt)
    _box_logic_d3c1["elapsed"]=t
    # Original sequential yields 0.3, 0.7, 0.2, 0.3; not native animation completion.
    if t+0.000001>=1.5:
        _box_logic_d3c1["state"]=3;_box_logic_d3c1["phase"]="REVEALED";_box_logic_d3c1["locked"]=false;_box_logic_d3c1["confirm_enabled"]=true
    elif t+0.000001>=1.2: _box_logic_d3c1["phase"]="FLIP_OTHERS"
    elif t+0.000001>=1.0: _box_logic_d3c1["phase"]="SECOND_EFFECT"
    elif t+0.000001>=0.3: _box_logic_d3c1["phase"]="FIRST_EFFECT"
    return true
func box_logic_report_d3c1() -> Dictionary:
    if _box_logic_d3c1.is_empty(): return {"ready":false,"visual_ready":false,"settlement_authorized":false}
    var out: Dictionary=_box_logic_d3c1.duplicate(true)
    out["ready"]=true
    for i in range(out["rows"].size()):
        var selected: bool=i+1==int(out["selected"])
        var revealed: bool=int(out["state"])==3 or (selected and float(out["elapsed"])+0.000001>=0.3)
        out["rows"][i]["covered"]=not revealed;out["rows"][i]["name_visible"]=revealed
        out["rows"][i]["taken"]=selected and float(out["elapsed"])+0.000001>=1.2
    out["queue"]=_pve_queue_d3b.duplicate(true)
    return out
func close_box_logic_d3c1() -> bool:
    if _box_logic_d3c1.is_empty() or not _box_logic_d3c1["confirm_enabled"] or _box_logic_d3c1["closed"]: return false
    _box_logic_d3c1["closed"]=true;_box_logic_d3c1["confirm_enabled"]=false
    return true

# T8I: optional source-catalog projection; legacy D3A/D3C paths remain unchanged by default.
const CatalogT8I=preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
var _catalog_t8i: RefCounted
func bind_reward_catalog_t8i() -> bool:
    if _catalog_t8i!=null or is_instance_valid(_result_panel_d3) or OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return false
    var c: RefCounted=CatalogT8I.new()
    if not c.call("load_catalog_i"): return false
    _catalog_t8i=c
    return true
func reward_lookup_t8i(id: Variant,typ: Variant) -> Dictionary:
    if _catalog_t8i==null:
        return REWARD_D3A["items"].get(str(int(id)),{})
    if OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return {}
    var cfg: Dictionary=_catalog_t8i.call("lookup_i",id)
    # Currency cells also require the original embedded amount label; not opened here.
    if cfg.is_empty() or not _catalog_t8i.call("integer_i",typ) or int(typ)!=int(cfg["type"]) or int(typ)>2: return {}
    return cfg
func reward_row_valid_t8i(item: Variant) -> bool:
    if not item is Dictionary or not _catalog_t8i.call("integer_i",item.get("m_type")) or not _catalog_t8i.call("integer_i",item.get("m_item_id")): return false
    if int(item["m_type"])==2:
        var q: Variant=item.get("m_item_inst_id")
        return _catalog_t8i.call("integer_i",q) and int(q)>=1 and int(q)<=999999
    return int(item["m_type"]) in [0,1]

# T8J: private persisted-receipt display ONLY. No trusted report, leader/HP, box choices or write APIs.
var _paid_view_t8j: Dictionary={}
var _paid_gold_t8j: Label
var _paid_steps_t8j: int=0
func paid_scope_t8j() -> bool:
    if _paid_view_t8j.get("combined_k5",false) and (OS.get_environment("JN_O13_T8K5_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8K4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8K4_WRITE")!="0"): return false
    return not _paid_view_t8j.is_empty() and OS.get_environment("JN_O13_T8J_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8H_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func open_paid_result_t8j(key: String) -> bool:
    if not _paid_view_t8j.is_empty() or is_instance_valid(_result_panel_d3) or not is_inside_tree() or OS.get_environment("JN_O13_T8J_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return false
    # Runtime load avoids Page -> Bridge -> Page cyclic preloads. Never accept caller-supplied rewards.
    var joint: bool=OS.get_environment("JN_O13_T8K5_EXPLICIT_TEST")=="1"
    var bridge_path: String="res://scripts/original_brain/original_battle_combined_result_bridge_stage93d7k5.gd" if joint else "res://scripts/original_brain/original_battle_result_catalog_bridge_stage93d7i.gd"
    var bridge_script: Script=load(bridge_path)
    if bridge_script==null: return false
    var bridge: RefCounted=bridge_script.new()
    var view: Dictionary=bridge.call("read_k5" if joint else "read_i",key)
    if not view.get("ok",false) or int(view.get("generation",0))!=288 or not view.get("skip_settling",false) or not view.get("skip_popup_grants",false) or view.get("settlement_authorized",true) or view.get("published",true) or not view.get("event_intents",[1]).is_empty(): return false
    if not bind_reward_catalog_t8i(): return false
    if joint:
        var drops: Dictionary=view["report_result"]["m_drop_items"]
        view["normal"]=project_reward_rows_d3a(drops["m_normaldrops"])
        view["last_hit"]=project_kill_d3c(drops["m_extradrops"])
        if view["normal"].is_empty() or view["last_hit"].is_empty(): return false
        for asset in RESULT_D3["assets"].keys()+RESULT_D3["reused"].keys():
            if _texture("Res/"+str(asset).trim_prefix("legacy_res/"))==null: return false
    for path in ["Res/UIFight/Result/fight_bg.jpg","Res/UIFight/Result/halo.png","Res/UIFight/Result/drawn.png","Res/UIFont/drawn.png","Res/UIFight/Result/star-dis.png","Res/UIFight/Result/star-nor.png","Res/UIFight/Result/text-huodedaoju.png","Res/UIPlay/btn-1-nor.png","Res/UIPlay/btn-1-sel.png","Res/UIPlay/exp-k.png","Res/UIPlay/exp-progress.png","Res/UIPlay/exp.png","Res/UIPlay/prop-money.png","Res/UIPlay/gold.png","Res/UIFont/zhujiemiantili20haowei_0.png"]:
        if _texture(path)==null: return false
    for path in view["required_textures"]+["Res/UIPlay/screencover.png","Res/UIPlay/k-scale3.png","Res/UIPlay/biaotidikuang.png"]:
        if _texture(path)==null: return false
    if kill_atlas_d3c()==null: return false
    _paid_view_t8j=view.duplicate(true)
    if not paid_scope_t8j(): return false
    _kind="PVE"
    # Unbound report fields stay absent. Neutral result heading only, no invented battle stats.
    var a: Dictionary=view["account_view"]
    var data: Dictionary={"m_attacker_win":false,"m_star":0,"m_cardsXueLiang":[],"m_exp":a["exp_reward"],"m_money":a["money_reward"],"m_gold":a["gold_reward"],"m_drop_items":{"m_normaldrops":view["normal"]["rows"]}}
    if joint: data=view["report_result"].duplicate(true)
    if not render_result_shell_t8j(data,str(view.get("leader","")),true): return false
    var back: BaseButton=_result_panel_d3.get_node("idBack") as BaseButton;back.disabled=true
    _pve_panel_d3b=_group(_result_panel_d3,"ResultPVE",size);_pve_panel_d3b.z_index=10
    _pve_rows_d3b=view["normal"]["rows"].duplicate(true)
    # Same original GetPrize geometry as D3A; use actual level/exp, not the fixture LV10.
    var h: float=size.y;var eh: float=h*0.1375;var ey: float=h*0.265625+75+eh*0.5
    render_exp_money_t8k(_pve_panel_d3b,int(a["level"]),float(a["percentage"]),ey,eh)
    # VIS-RESULT-001: source idGoldLB x=-100 clips its label and icon. Explicit visual correction, not original parity.
    # Preserve original experience visibility; keep every reward in the same original renderer.
    if int(a["exp_reward"])==0:
        for name_s in ["idExpLB","ExpIcon","idExp","idExpProgress","ExpSlot","idLevelLabel","idLevelCur"]:
            (_pve_panel_d3b.get_node(name_s) as CanvasItem).hide()
    var layout: Dictionary=paid_currency_geometry_k6(ey,eh,int(a["exp_reward"])>0,int(a["money_reward"])>0,int(a["gold_reward"])>0)
    var money_x: float=layout["money_x"];var my: float=layout["money_y"]
    for name_s in ["idMoneyLB","MoneyIcon","idMoney"]:
        var node: Control=_pve_panel_d3b.get_node(name_s) as Control
        node.position+=Vector2(money_x-213.0,my-(ey+eh*0.258+22.0))
        node.visible=int(a["money_reward"])>0
    var gx: float=layout["gold_x"];var gy: float=layout["gold_y"]
    # VIS-RESULT-001A: reuse the existing resource row as the currency style master.
    # Preserve the original diamond artwork, fit it in the same icon box without distortion.
    # The missing k-prop background is deliberately not synthesized or displayed.
    var gold_lb: Label=reward_label_d3a(_pve_panel_d3b,"idGoldLB","钻石:",gx,gy,"ffd15f")
    var money_icon: TextureRect=_pve_panel_d3b.get_node("MoneyIcon") as TextureRect
    var gold_icon: TextureRect=_sprite(_pve_panel_d3b,"GoldIcon","Res/UIPlay/gold.png",Vector2(gx+80.0,gy))
    gold_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    gold_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    gold_icon.size=money_icon.size
    gold_icon.position=money_icon.position+Vector2(gx-money_x,gy-my)
    _paid_gold_t8j=reward_label_d3a(_pve_panel_d3b,"idGold","0",gx+100.0,gy,"fffbf0")
    # VIS-RESULT-001A hotfix: explicitly share the effective resource-row theme.
    # Identical helper arguments alone do not guarantee identical Font resource identity.
    var money_lb: Label=_pve_panel_d3b.get_node("idMoneyLB") as Label
    var money_value: Label=_pve_panel_d3b.get_node("idMoney") as Label
    for pair in [[money_lb,gold_lb],[money_value,_paid_gold_t8j]]:
        var style_source: Label=pair[0] as Label
        var style_target: Label=pair[1] as Label
        style_target.add_theme_font_override("font",style_source.get_theme_font("font"))
        style_target.add_theme_font_size_override("font_size",style_source.get_theme_font_size("font_size"))
        style_target.add_theme_color_override("font_color",style_source.get_theme_color("font_color"))
        style_target.horizontal_alignment=style_source.horizontal_alignment
        style_target.vertical_alignment=style_source.vertical_alignment
    gold_lb.visible=int(a["gold_reward"])>0;gold_icon.visible=gold_lb.visible;_paid_gold_t8j.visible=gold_lb.visible
    if not render_pve_cells_t8j(int(view["normal"]["overflow"])): return false
    return true

# VIS-RESULT-001 layout policy, restricted to the already-admitted paid display path.
# The native PVC and legacy PVE result geometry is untouched.
func paid_currency_geometry_k6(ey: float,eh: float,has_exp: bool,has_money: bool,has_gold: bool) -> Dictionary:
    var money_x: float=213.0;var money_y: float=ey+eh*0.258+22.0
    var gold_x: float=213.0;var gold_y: float=ey+22.5+50.0*(int(has_exp)+int(has_money))
    if has_money and has_gold:
        if has_exp:
            money_x=60.0;gold_x=335.0;gold_y=money_y
        else:
            var h: float=eh/0.1375
            var damage_top: float=h*(0.5-0.009375)+h*0.165625*0.031
            gold_y=minf(ey+72.5,damage_top-26.0);money_y=gold_y-50.0
    return {"money_x":money_x,"money_y":money_y,"gold_x":gold_x,"gold_y":gold_y}

func tick_paid_result_t8j(dt: float,frame: bool) -> bool:
    if not paid_scope_t8j() or not is_instance_valid(_pve_panel_d3b) or not is_finite(dt) or dt<0: return false
    _reward_clock_d3a+=dt
    _reward_exp_bar_d3a.value=lerpf(0.0,_reward_target_d3a,clampf(_reward_clock_d3a/0.3,0,1))
    if _paid_steps_t8j<17:
        if not tick_result_d3(dt): return false
        if frame:
            _paid_steps_t8j+=1
            var a: Dictionary=_paid_view_t8j["account_view"]
            for pair in [[_reward_exp_label_d3a,"exp_reward"],[_reward_money_label_d3a,"money_reward"],[_paid_gold_t8j,"gold_reward"]]:
                var v: int=int(a[pair[1]]);var amount_label: Label=pair[0] as Label;amount_label.text=str(v if _paid_steps_t8j==17 else floori(float(v)/16.0)*_paid_steps_t8j)
        return true
    if not _pve_drop_started_d3b:
        if not begin_pve_drop_d3b(): return tick_result_d3(dt)
    return tick_pve_d3b(dt)
func open_paid_kill_t8j() -> bool:
    if not paid_scope_t8j() or not _pve_drop_started_d3b or _pve_age_d3b+0.00001<0.5: return false
    # Exactly one paid last-hit row, no GainItem and no raw popup grant handler.
    return render_kill_t8j(_paid_view_t8j["last_hit"])
func paid_result_report_t8j() -> Dictionary:
    if not paid_scope_t8j() or not is_instance_valid(_pve_panel_d3b): return {"ready":false}
    var rows: Array=[]
    for i in range(_pve_cells_d3b.size()):
        var cell: Control=_pve_cells_d3b[i];rows.append({"id":_pve_rows_d3b[i]["id"],"visible":cell.visible,"text":cell.get_node("idItemQuantity").get_meta("text"),"scale":cell.scale.x})
    return {"ready":true,"generation":_paid_view_t8j["generation"],"token":_paid_view_t8j["token"],"receipt_sha256":_paid_view_t8j["receipt_sha256"],"account":_paid_view_t8j["account_view"].duplicate(true),"level":(_pve_panel_d3b.get_node("idLevelCur") as Label).text,"exp":_reward_exp_label_d3a.text,"money":_reward_money_label_d3a.text,"gold":_paid_gold_t8j.text,"percent":_reward_exp_bar_d3a.value,"normal":rows,"kill":kill_report_d3c(),"box_hit_only":_paid_view_t8j["box_hit_only"].duplicate(true),"box_visual_ready":false,"gold_back_available":_pve_panel_d3b.has_node("GoldBack"),"trusted_report_bound":false,"settlement_authorized":false,"event_intents":[],"close_enabled":not (_result_panel_d3.get_node("idBack") as BaseButton).disabled}

# Shared original D3A/J reward geometry. Account source is selected by the existing entry.
func render_exp_money_t8k(panel: Control,level: int,percentage: float,ey: float,eh: float) -> void:
    var ep: Vector2=Vector2(355,ey-eh*0.235+20)
    _sprite(panel,"ExpSlot","Res/UIPlay/exp-k.png",ep)
    _reward_exp_bar_d3a=TextureProgressBar.new();_reward_exp_bar_d3a.name="idExpProgress";_reward_exp_bar_d3a.texture_progress=_texture("Res/UIPlay/exp-progress.png");_reward_exp_bar_d3a.fill_mode=TextureProgressBar.FILL_LEFT_TO_RIGHT;_reward_exp_bar_d3a.max_value=100;_reward_exp_bar_d3a.step=0;_reward_exp_bar_d3a.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(_reward_exp_bar_d3a);_reward_exp_bar_d3a.size=_reward_exp_bar_d3a.texture_progress.get_size();_reward_exp_bar_d3a.position=ep-_reward_exp_bar_d3a.size*0.5
    _reward_target_d3a=percentage
    _label(panel,"idLevelLabel","lv",Vector2(ep.x-89-45,ep.y),25,"ffd15f")
    var lv: Label=_label(panel,"idLevelCur",str(level),Vector2(ep.x-89-10-130,ep.y),25,"fffbf0");lv.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    reward_label_d3a(panel,"idExpLB","经验:",213,ey+22.5,"ffd15f")
    _sprite(panel,"ExpIcon","Res/UIPlay/exp.png",Vector2(293,ey+22.5));_reward_exp_label_d3a=reward_label_d3a(panel,"idExp","0",313,ey+22.5,"fffbf0")
    var my: float=ey+eh*0.258+22
    reward_label_d3a(panel,"idMoneyLB","资源:",213,my,"ffd15f");_sprite(panel,"MoneyIcon","Res/UIPlay/prop-money.png",Vector2(293,my));_reward_money_label_d3a=reward_label_d3a(panel,"idMoney","0",313,my,"fffbf0")

func combined_result_report_k5() -> Dictionary:
    if not paid_scope_t8j() or not _paid_view_t8j.get("combined_k5",false): return {"ready":false}
    var v: Dictionary=paid_result_report_t8j()
    v["report"]=result_report_d3()
    v["leader"]=_result_panel_d3.get_node("ResultHeader/PortraitClip/idCartoon").get_meta("source_path")
    v["hp"]=_paid_view_t8j["hp"].duplicate(true)
    v["raw_sha256"]=_paid_view_t8j["raw_sha256"]
    v["exp_visible"]=_reward_exp_bar_d3a.visible
    return v


# E2I: explicit report preview dispatch only. No default/production admission.
const JammingVariantQ2=preload("res://scripts/original_brain/original_battle_jamming_variant_clock_stage93d7l7e2q2.gd")
const JammingVariantQ3=preload("res://scripts/original_brain/original_battle_jamming_variant_visual_stage93d7l7e2q3.gd")
var _variant_art_receipts_q3: Array=[]
var _variant_clock_q2: RefCounted
var _variant_receipts_q2: Array=[]
var _variant_enabled_q2: bool=false
const JammingClockI=preload("res://scripts/original_brain/original_battle_jamming_handoff_stage93d7l7e2g.gd")
const SpecialClockP=preload("res://scripts/original_brain/original_battle_special_clock_stage93d7l7e2p.gd")
const SpecialClockL=preload("res://scripts/original_brain/original_battle_special_clock_stage93d7l7d2.gd")
var _auto_special_l: RefCounted
var _auto_special_enabled_l: bool=false
var _auto_special_receipts_l: Array=[]
var _auto_special_mark_start_l: int=0
var _auto_i: bool=false
var _auto_done_i: bool=false
var _auto_fault_i: String=""
var _auto_art_i: Dictionary={}
var _auto_comp_i: Dictionary={}
var _auto_docs_i: Dictionary={}
var _auto_root_i: RefCounted
var _auto_tails_i: Array[RefCounted]=[]
var _auto_multi_j: bool=false
var _auto_peak_j: int=0
var _auto_ticket_i: int=-1
var _auto_normal_i: float=0.0
var _auto_wait_i: float=0.0
var _auto_accum_i: float=0.0
var _auto_steps_i: int=0
var _auto_off_i: int=0
var _auto_checkpoints_i: Array=[]
var _auto_receipts_i: Array=[]
var _auto_overlap_i: Array=[]
var _auto_released_i: int=0
func scope_i() -> bool:
    return OS.get_environment("JN_O13_T8L7E2I_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O13_T8K4_WRITE")=="0" and get_meta("result_entry_route_k7","")=="REPORT_PREVIEW" and get_parent()!=null and (get_parent().get("_a5_ui_account")==null or (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BATTLE_DEMO")=="1")) and not is_queued_for_deletion() and (not _auto_multi_j or OS.get_environment("JN_O13_T8L7E2J_EXPLICIT_TEST")=="1")
func start_dispatch_i(art: Dictionary, composition: Dictionary, docs: Dictionary) -> bool:
    if not scope_i() or _auto_i or _auto_done_i or not _auto_fault_i.is_empty() or _clock_on or _phase_b!="NEW" or not _order_ready_f1 or not _buff_ready_g or not _hp_ready_d or art.is_empty() or composition.is_empty() or docs.is_empty():return false
    for flag in ["B","C","D","F","G"]:
        if OS.get_environment("JN_O13_T8L7E2"+flag+"_EXPLICIT_TEST")!="1":return false
    _shield_enabled_r1=OS.get_environment("JN_O13_T8L7E2R1_EXPLICIT_TEST")=="1"
    if _shield_enabled_r1 and not _status_ready_e:return false
    _shield_visual_r2=OS.get_environment("JN_O13_T8L7E2R2A_EXPLICIT_TEST")=="1"
    if _shield_visual_r2 and (not _shield_enabled_r1 or not _cast_ready_e2 or not _overlay_ready_a or not _banner_ready_c1c):return false
    _variant_enabled_q2=OS.get_environment("JN_O13_T8L7E2Q2_EXPLICIT_TEST")=="1"
    _auto_special_enabled_l=OS.get_environment("JN_O13_T8L7E2L_EXPLICIT_TEST")=="1"
    if _auto_special_enabled_l and (OS.get_environment("JN_O13_T8L7D2_EXPLICIT_TEST")!="1" or not _art_ready_f2):return false
    _inhale_visual_o=OS.get_environment("JN_O13_T8L7E2O_EXPLICIT_TEST")=="1"
    if _inhale_visual_o and (not _particle_ready_e3 or OS.get_environment("JN_O13_T8L7E2N_EXPLICIT_TEST")!="1"):return false
    _normal_visual_o1=OS.get_environment("JN_O13_T8L7E2O1_EXPLICIT_TEST")=="1"
    if _normal_visual_o1 and (not _normal_ready_c or _normal_released_c):return false
    if OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")=="1" and (not _equipment_visual_o2 or not _normal_visual_o1):return false
    _missile_visual_o3=OS.get_environment("JN_O13_T8L7E2O3_EXPLICIT_TEST")=="1"
    if _missile_visual_o3 and (not _equipment_visual_o2 or not _normal_visual_o1):return false
    if snapshot()["settlement_authorized"] or not preview_intro():return false
    _auto_art_i=art.duplicate(true);_auto_comp_i=composition.duplicate(true);_auto_docs_i=docs.duplicate(true)
    _auto_multi_j=OS.get_environment("JN_O13_T8L7E2J_EXPLICIT_TEST")=="1"
    _auto_off_i=_runtime()["events"].size();_auto_i=true;set_process(true);return true
const MethodBridgeD19=preload("res://scripts/original_brain/original_animation_method_bridge_stage93d7l7e2d18.gd")
var _method_bridge_d19: Node
var _method_receipts_d19: Array=[]
func clear_method_d19() -> void:
    if is_instance_valid(_method_bridge_d19):
        _method_bridge_d19.call("close")
        _method_bridge_d19.queue_free()
    _method_bridge_d19=null
func dispatch_report_d19() -> Dictionary:
    return {"live":is_instance_valid(_method_bridge_d19),"receipts":_method_receipts_d19.duplicate(true),"settlement_authorized":false}
# D23C: LV1 CLOCK source-method RECEIPT only. CLOCK/O3 remains the sole damage owner.
const LV1ClockWitnessD23C=preload("res://scripts/original_brain/original_animation_lv1_clock_witness_stage93d7l7e2d23c.gd")
var _lv1_witness_d23c: Node
var _lv1_pending_d23c: bool=false
var _lv1_wait_d23c: int=0
var _lv1_receipts_d23c: Array=[]
func clear_lv1_d23c() -> void:
    if is_instance_valid(_lv1_witness_d23c):
        _lv1_witness_d23c.call("close")
        _lv1_witness_d23c.queue_free()
    _lv1_witness_d23c=null
    _lv1_pending_d23c=false;_lv1_wait_d23c=0
func dispatch_report_d23c() -> Dictionary:
    return {"live":is_instance_valid(_lv1_witness_d23c),"pending":_lv1_pending_d23c,"receipts":_lv1_receipts_d23c.duplicate(true),"clock_owner":"O3","duplicate_damage_consumers":0,"settlement_authorized":false}
# D24D: type-3 CLOCK/O2 source callback receipt barrier; O2 is sole damage owner.
const Type3ClockWitnessD24D=preload("res://scripts/original_brain/original_animation_type3_clock_witness_stage93d7l7e2d24d.gd")
var _type3_witness_d24d: Node
var _type3_pending_d24d: bool=false
var _type3_wait_d24d: int=0
var _type3_receipts_d24d: Array=[]
func clear_type3_d24d() -> void:
    if is_instance_valid(_type3_witness_d24d):
        _type3_witness_d24d.call("close")
        _type3_witness_d24d.queue_free()
    _type3_witness_d24d=null
    _type3_pending_d24d=false;_type3_wait_d24d=0
func dispatch_report_d24d() -> Dictionary:
    return {"live":is_instance_valid(_type3_witness_d24d),"pending":_type3_pending_d24d,"receipts":_type3_receipts_d24d.duplicate(true),"clock_owner":"O2","duplicate_damage_consumers":0,"settlement_authorized":false}
func begin_type3_d24d(s: Dictionary,ticket: int,typ: int,a: Dictionary) -> bool:
    if typ!=3 or OS.get_environment("JN_D24D_EXPLICIT")!="1" or is_instance_valid(_type3_witness_d24d) or _type3_pending_d24d:return false
    if s.get("mode","")!="CLOCK" or int(a.get("route",{}).get("variant",-1)) not in [1,2,3,4,5,6]:return false
    if not _equipment_visual_o2 or not allowed_damage_m(typ,a) or bool(s.get("settlement_authorized",true)):return false
    _type3_witness_d24d=Type3ClockWitnessD24D.new()
    add_child(_type3_witness_d24d)
    if not bool(_type3_witness_d24d.call("begin",self,ticket)):
        clear_type3_d24d();return false
    return true
func consume_type3_d24d() -> int:
    # -1 fail closed, 0 wait for original METHOD-track receipt, +1 accepted.
    if OS.get_environment("JN_D24D_EXPLICIT")!="1" or not is_instance_valid(_type3_witness_d24d):return -1
    var r: Dictionary=_type3_witness_d24d.call("report")
    if bool(r.get("fault",true)):return -1
    if not bool(r.get("done",false)):
        _type3_wait_d24d+=1
        if _type3_wait_d24d>90:return -1
        return 0
    if not bool(r.get("ok",false)) or not bool(r.get("animation_finished_signal",false)) or int(r.get("method_callbacks",0))!=2 or bool(r.get("clock_consumer",true)) or str(r.get("clock_owner",""))!="O2":return -1
    var tr: Array=r.get("trace",[])
    if tr.size()!=2 or str(tr[0].get("name",""))!="hurt" or str(tr[1].get("name",""))!="kill" or int(tr[0].get("source_index",-1))!=0 or int(tr[1].get("source_index",-1))!=1:return -1
    _type3_receipts_d24d.append(r)
    clear_type3_d24d()
    return 1
# D25D: type-3 CLOCK/O2 source callback receipt barrier; O2 is sole damage owner.
const NormalClockWitnessD25D=preload("res://scripts/original_brain/original_animation_normal_clock_witness_stage93d7l7e2d25d.gd")
var _normal_witness_d25d: Node
var _normal_pending_d25d: bool=false
var _normal_wait_d25d: int=0
var _normal_receipts_d25d: Array=[]
func clear_normal_d25d() -> void:
    if is_instance_valid(_normal_witness_d25d):
        _normal_witness_d25d.call("close")
        _normal_witness_d25d.queue_free()
    _normal_witness_d25d=null
    _normal_pending_d25d=false;_normal_wait_d25d=0
func dispatch_report_d25d() -> Dictionary:
    return {"live":is_instance_valid(_normal_witness_d25d),"pending":_normal_pending_d25d,"receipts":_normal_receipts_d25d.duplicate(true),"clock_owner":"CLOCK","duplicate_damage_consumers":0,"settlement_authorized":false}
func begin_normal_d25d(s: Dictionary,ticket: int,typ: int,a: Dictionary) -> bool:
    if typ!=2 or OS.get_environment("JN_D25D_EXPLICIT")!="1" or is_instance_valid(_normal_witness_d25d) or _normal_pending_d25d:return false
    if s.get("mode","")!="CLOCK" or int(a.get("route",{}).get("variant",-1)) not in [1,2,3,4]:return false
    if not _normal_visual_o1 or bool(s.get("settlement_authorized",true)):return false
    _normal_witness_d25d=NormalClockWitnessD25D.new()
    add_child(_normal_witness_d25d)
    if not bool(_normal_witness_d25d.call("begin",self,ticket)):
        clear_normal_d25d();return false
    return true
func consume_normal_d25d() -> int:
    # -1 fail closed, 0 wait for original METHOD-track receipt, +1 accepted.
    if OS.get_environment("JN_D25D_EXPLICIT")!="1" or not is_instance_valid(_normal_witness_d25d):return -1
    var r: Dictionary=_normal_witness_d25d.call("report")
    if bool(r.get("fault",true)):return -1
    if not bool(r.get("done",false)):
        _normal_wait_d25d+=1
        if _normal_wait_d25d>90:return -1
        return 0
    if not bool(r.get("ok",false)) or not bool(r.get("animation_finished_signal",false)) or int(r.get("method_callbacks",0))!=2 or bool(r.get("clock_consumer",true)) or str(r.get("clock_owner",""))!="CLOCK":return -1
    var tr: Array=r.get("trace",[])
    if tr.size()!=2 or str(tr[0].get("name",""))!="hurt" or str(tr[1].get("name",""))!="kill" or int(tr[0].get("source_index",-1))!=0 or int(tr[1].get("source_index",-1))!=1:return -1
    _normal_receipts_d25d.append(r)
    clear_normal_d25d()
    return 1
func begin_lv1_d23c(s: Dictionary,ticket: int,typ: int,a: Dictionary) -> bool:
    if typ!=10 or OS.get_environment("JN_D23C_EXPLICIT")!="1" or is_instance_valid(_lv1_witness_d23c) or _lv1_pending_d23c:return false
    if s.get("mode","")!="CLOCK" or int(a.get("route",{}).get("variant",-1)) not in [1,2]:return false
    if str(a.get("route",{}).get("cast",""))!="Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1":return false
    if not _missile_visual_o3 or not allowed_damage_m(typ,a) or bool(s.get("settlement_authorized",true)):return false
    _lv1_witness_d23c=LV1ClockWitnessD23C.new()
    add_child(_lv1_witness_d23c)
    if not bool(_lv1_witness_d23c.call("begin",self,ticket)):
        clear_lv1_d23c();return false
    return true
func consume_lv1_d23c() -> int:
    # -1: fault; 0: wait, no further CLOCK progress; +1: source callback receipt accepted.
    if OS.get_environment("JN_D23C_EXPLICIT")!="1" or not is_instance_valid(_lv1_witness_d23c):return -1
    var r: Dictionary=_lv1_witness_d23c.call("report")
    if bool(r.get("fault",true)):return -1
    if not bool(r.get("done",false)):
        _lv1_wait_d23c+=1
        if _lv1_wait_d23c>90:return -1
        return 0
    if not bool(r.get("ok",false)) or not bool(r.get("animation_finished_signal",false)) or int(r.get("method_callbacks",0))!=2 or bool(r.get("clock_consumer",true)):return -1
    var events: Array=r.get("trace",[])
    if events.size()!=2 or str(events[0].get("name",""))!="hurt" or str(events[1].get("name",""))!="kill" or int(events[0].get("source_index",-1))!=0 or int(events[1].get("source_index",-1))!=1:return -1
    _lv1_receipts_d23c.append(r)
    clear_lv1_d23c()
    return 1
func clear_dispatch_i() -> void:
    clear_normal_d25d()
    clear_type3_d24d()
    clear_lv1_d23c()
    clear_method_d19()
    if _shield_visual_r2:clear_shield_cast_r2()
    if _variant_clock_q2!=null:
        _variant_clock_q2.call("fail_local");_variant_clock_q2=null
    if _normal_visual_o1:clear_normal_o1()
    if _inhale_visual_o:clear_inhale_o()
    if _auto_special_l!=null:
        _auto_special_l.call("fail_local");_auto_special_l=null
        clear_art_f2()
    if _auto_root_i!=null:_auto_root_i.call("fail_local");_auto_root_i=null
    for tail in _auto_tails_i:tail.call("fail_local")
    _auto_tails_i.clear()
func block_dispatch_i(reason: String) -> void:
    _auto_fault_i=reason;_auto_i=false;clear_dispatch_i();set_process(false)
func _exit_tree() -> void:
    clear_dispatch_i()
    super._exit_tree()
func _process(delta: float) -> void:
    if not _auto_i:
        if not _auto_done_i and _auto_fault_i.is_empty():super._process(delta)
        return
    if not scope_i() or not is_finite(delta) or delta<0.0:
        block_dispatch_i("SCOPE_OR_DELTA");return
    # Same 1/60s delta cap as existing _process. Fixed quantum avoids 153F float drift.
    var spd_m: float = clampf(float(get_meta("s7_speed_mult", 1.0)), 1.0, 3.0)
    _auto_accum_i+=minf(delta,1.0/60.0)*30.0*spd_m
    var q_lim: int = 0
    while _auto_accum_i+0.000000001>=0.5 and q_lim < 4 and _auto_i:
        _auto_accum_i=maxf(0.0,_auto_accum_i-0.5)
        _auto_steps_i+=1; q_lim += 1
        if not dispatch_quantum_i(): block_dispatch_i("DISPATCH_QUANTUM"); break
func checkpoint_i() -> void:
    var hp: Dictionary={}
    for row in _runtime()["fighter"]["fighters"]:hp[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    var damage: Array=[];var death: Array=[];var marks: int=0;var finishes: int=0
    var events: Array=_runtime()["events"]
    for ev in events.slice(_auto_off_i):
        match ev["kind"]:
            "hp":damage.append({"pos":ev["pos"],"delta":ev["value"],"critical":ev["critical"]})
            "death":death.append(ev["pos"])
            "buff_visual":
                if ev["value"]=="chenmo":marks+=1
            "finish_gear":finishes+=1
    _auto_checkpoints_i.append({"hp":hp,"delta":damage,"death":death,"visual_marks":marks,"gear_finishes":finishes})
    _auto_off_i=events.size()
func dispatch_quantum_i() -> bool:
    if _shield_visual_r2 and OS.get_environment("JN_O13_T8L7E2R2A_EXPLICIT_TEST")!="1":return false
    if _shield_enabled_r1:
        if OS.get_environment("JN_O13_T8L7E2R1_EXPLICIT_TEST")!="1" or not tick_status_e(1.0/60.0):return false
    if _variant_enabled_q2 and OS.get_environment("JN_O13_T8L7E2Q2_EXPLICIT_TEST")!="1":return false
    if _missile_visual_o3 and OS.get_environment("JN_O13_T8L7E2O3_EXPLICIT_TEST")!="1":return false
    if is_instance_valid(_lv1_witness_d23c) and OS.get_environment("JN_D23C_EXPLICIT")!="1":return false
    if _equipment_visual_o2 and OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")!="1":return false
    if is_instance_valid(_type3_witness_d24d) and OS.get_environment("JN_D24D_EXPLICIT")!="1":return false
    if is_instance_valid(_normal_witness_d25d) and OS.get_environment("JN_D25D_EXPLICIT")!="1":return false
    if _normal_pending_d25d:
        var normal_status_d25d: int=consume_normal_d25d()
        if normal_status_d25d<0:return false
        return true
    if _type3_pending_d24d:
        var type3_status_d24d: int=consume_type3_d24d()
        if type3_status_d24d<0:return false
        return true
    if _normal_visual_o1 and OS.get_environment("JN_O13_T8L7E2O1_EXPLICIT_TEST")!="1":return false
    if _lv1_pending_d23c:
        var lv1_status_d23c: int=consume_lv1_d23c()
        if lv1_status_d23c<0:return false
        return true
    if _inhale_visual_o:
        if OS.get_environment("JN_O13_T8L7E2O_EXPLICIT_TEST")!="1":return false
        if not _inhale_e3.is_empty() and not _inhale_e3["active"] and not _emitters_e3.is_empty():
            if not tick_particle_e3(1.0/60.0):return false
    # Each detached tail advances independently, in insertion order.
    var finished: Array[RefCounted]=[]
    for tail in _auto_tails_i:
        if not tail.call("advance_tail",0.5):return false
        if tail.call("handoff_report_g")["released"]:
            _auto_receipts_i.append(tail.call("handoff_report_g"));_auto_released_i+=1;finished.append(tail)
    for tail in finished:_auto_tails_i.erase(tail)
    if _variant_clock_q2!=null:
        if not _variant_clock_q2.call("advance_frames",0.5):return false
        var receipt_q2: Dictionary=_variant_clock_q2.call("report_local")
        if receipt_q2["done"]:
            if _variant_clock_q2 is JammingVariantQ3:
                var visual_q3: Dictionary=_variant_clock_q2.call("visual_report_q3")
                if not visual_q3["released"]:return true
                _variant_art_receipts_q3.append(visual_q3)
            _variant_receipts_q2.append({"gear":_variant_clock_q2.get("gear_q2"),"variant":_variant_clock_q2.get("variant_q2"),"clock":receipt_q2})
            _variant_clock_q2=null;checkpoint_i()
        return true
    if _auto_root_i!=null:
        if not _auto_root_i.call("report_local")["done"]:
            return _auto_root_i.call("advance_frames",0.5)
        if not _auto_root_i.call("advance_tail",0.5):return false
        if float(_auto_root_i.call("visual_report")["frame"])==153.0:
            if (not _auto_multi_j and not _auto_tails_i.is_empty()) or not _auto_root_i.call("detach_g"):return false
            if _auto_multi_j:
                var c: RefCounted=_auto_root_i.get("comp")
                var mount: Control=c.get("mount") as Control
                if not is_instance_valid(mount):return false
                var key: String="JammingTailJ_"+str(_auto_ticket_i)
                if has_node(key):return false
                mount.name=key
            checkpoint_i();_auto_tails_i.append(_auto_root_i);_auto_root_i=null
            _auto_peak_j=maxi(_auto_peak_j,_auto_tails_i.size())
        return true
    if is_instance_valid(_method_bridge_d19):
        if OS.get_environment("JN_D19_EXPLICIT")!="1" or OS.get_environment("JN_D18_EXPLICIT")!="1":return false
        var receipt_d19: Dictionary=_method_bridge_d19.call("report")
        if receipt_d19["fault"]:return false
        if receipt_d19["done"]:
            if not receipt_d19["ok"] or int(receipt_d19["method_callbacks"])!=2 or receipt_d19["trace"].size()!=3:return false
            _method_receipts_d19.append(receipt_d19);clear_method_d19();checkpoint_i()
        return true
    if _auto_special_l!=null:
        if not _auto_special_enabled_l or OS.get_environment("JN_O13_T8L7E2L_EXPLICIT_TEST")!="1":return false
        if not _auto_special_l.call("advance_frames",0.5):return false
        var special_report: Dictionary=_auto_special_l.call("report_local")
        if special_report["done"]:
            var marks: Array=[]
            for e in order_report_f1()["history"].slice(_auto_special_mark_start_l):
                if e["kind"]=="effect" and e["value"] in ["pojia","dingshen"]:
                    var mark: Dictionary={"pos":int(e["pos"]),"kind":e["value"]}
                    if not marks.has(mark):marks.append(mark)
            _auto_special_receipts_l.append({"clock":special_report,"marks":marks,"art_active":art_report_f2()["active"]})
            if OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")=="1" and _normal_visual_o1:
                for row in _normal_audio_rows_o1:stop_normal_player_o1(row["player"])
            _auto_special_l=null;checkpoint_i()
        return true
    var s: Dictionary=snapshot();var phase: String=s["phase"]
    if not tick_float_d(1.0/60.0):return false
    if phase=="PLAYBACK_COMPLETE":
        if _auto_tails_i.is_empty() and (not _inhale_visual_o or _emitters_e3.is_empty()):
            _auto_done_i=true;_auto_i=false;set_process(false)
        return true
    if phase=="TAIL":
        _auto_wait_i+=1.0/60.0
        if _auto_wait_i+0.000000001>=1.2:return preview_tail(1.2)
        return true
    if phase in ["ROUND_READY","ACTION_READY"]:
        if _inhale_visual_o and not _emitters_e3.is_empty():return true
        return step_order_f1()
    if phase!="ACTIVE":return false
    var a: Dictionary=s["clock"]["active"];var ticket: int=int(s["ticket"])
    var typ: int=int(s["clock"]["runtime"]["active"]["action"]["m_action_type"])
    if ticket!=_auto_ticket_i:
        _auto_ticket_i=ticket;_auto_normal_i=0.0
        if not _auto_tails_i.is_empty():_auto_overlap_i.append(ticket)
    if typ==71 and s["mode"]=="OBSERVED":
        if OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1" and not admit_jam_s2b3c3a(s,ticket):return false
        if _variant_enabled_q2 and int(a["route"]["variant"]) in [2,3,4]:
            if OS.get_environment("JN_O13_T8L7E2Q3_EXPLICIT_TEST")=="1" and int(a["route"]["variant"]) in [3,4]:
                _variant_clock_q2=JammingVariantQ3.new()
            else:
                _variant_clock_q2=JammingVariantQ2.new()
            return _variant_clock_q2.call("begin_local",self,ticket)
        if not _auto_multi_j and not _auto_tails_i.is_empty():return false
        _auto_root_i=JammingClockI.new()
        return _auto_root_i.call("configure_visual",_auto_art_i,_auto_comp_i) and _auto_root_i.call("begin_local",self,ticket)
    if typ in [10,11] and s["mode"]=="OBSERVED":
        if OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")=="1" and not admit_special_s2b3c2(s,ticket):return false
        if not _auto_special_enabled_l or OS.get_environment("JN_O13_T8L7E2L_EXPLICIT_TEST")!="1":return false
        var special_variant: int=int(a["route"]["variant"])
        if OS.get_environment("JN_D19_EXPLICIT")=="1" and typ==10 and special_variant==3 and str(a["route"]["cast"])=="Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV2":
            if OS.get_environment("JN_D18_EXPLICIT")!="1" or OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")!="1" or s["settlement_authorized"]:return false
            var source_d19: Dictionary=JSON.parse_string("{\"cast\":\"Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV2\",\"fps\":30,\"duration_frames\":165,\"duration_seconds\":5.5,\"handler\":\"TriggerEventHandler\",\"groups\":[{\"source_t\":0.8,\"seconds\":4.4,\"events\":[{\"name\":\"pojia\",\"source_t\":0.8,\"source_index\":0},{\"name\":\"hurt\",\"source_t\":0.8,\"source_index\":1}]},{\"source_t\":0.99,\"seconds\":5.444999999999999,\"events\":[{\"name\":\"kill\",\"source_t\":0.99,\"source_index\":2}]}],\"source_frames\":3,\"method_callbacks\":2,\"same_frame_order_preserved\":true,\"cocos_runtime_certified\":false}")
            _method_bridge_d19=MethodBridgeD19.new();add_child(_method_bridge_d19)
            return _method_bridge_d19.call("begin",self,ticket,str(a["route"]["cast"]),source_d19)
        if special_variant==4:
            _auto_special_l=SpecialClockL.new()
        elif OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")=="1" and SpecialClockP.ROUTES_P.has(str(typ)+"/"+str(special_variant)):
            _auto_special_l=SpecialClockP.new()
        else:return false
        _auto_special_mark_start_l=order_report_f1()["history"].size()
        return _auto_special_l.call("begin_local",self,ticket)
    if typ==7 and OS.get_environment("JN_O13_T8L7E2R3_EXPLICIT_TEST")=="1":
        return advance_curse_r3(s,ticket)
    if typ in [8,9] and _shield_enabled_r1:
        return advance_shield_r1(s,ticket,typ)
    # E2M: exact source CLOCK damage routes, explicitly enabled; no new consumer.
    if s["mode"]!="CLOCK" or not a["policy"].is_empty():return false
    if typ==5:
        if not allowed_inhale_n(typ,a):return false
    elif typ!=2 and not allowed_damage_m(typ,a):return false
    var doc: Dictionary=_auto_docs_i.get(str(a["route"]["cast"]),{})
    if doc.is_empty():return false
    var fps: float=float(doc.get("fps",0));var duration: float=float(doc.get("root",{}).get("duration",0))
    if fps<=0.0 or duration<=0.0:return false
    if typ==2 and _normal_visual_o1 and OS.get_environment("JN_D25D_EXPLICIT")=="1" and int(a["route"]["variant"]) in [1,2,3,4] and is_zero_approx(_auto_normal_i):
        if not is_equal_approx(fps,30.0) or not begin_normal_d25d(s,ticket,typ,a):return false
    if typ==3 and _equipment_visual_o2 and OS.get_environment("JN_D24D_EXPLICIT")=="1" and int(a["route"]["variant"]) in [1,2,3,4,5,6] and is_zero_approx(_auto_normal_i):
        if not is_equal_approx(fps,30.0) or not begin_type3_d24d(s,ticket,typ,a):return false
    if typ==10 and _missile_visual_o3 and OS.get_environment("JN_D23C_EXPLICIT")=="1" and int(a["route"]["variant"]) in [1,2] and is_zero_approx(_auto_normal_i):
        if not is_equal_approx(fps,30.0) or not is_equal_approx(duration,125.0) or not begin_lv1_d23c(s,ticket,typ,a):return false
    _auto_normal_i+=1.0/60.0
    var seconds: float=duration/fps
    var ended: bool=_auto_normal_i+0.000000001>=seconds
    if typ==5 and _auto_normal_i<=1.0/60.0:
        _inhale_receipts_n.append({"ticket":ticket,"key":"5/1","cast":a["route"]["cast"],"duration":duration,"fps":fps})
    if typ!=2 and typ!=5 and _auto_normal_i<=1.0/60.0:
        _damage_receipts_m.append({"ticket":ticket,"key":str(typ)+"/"+str(int(a["route"]["variant"])),"cast":a["route"]["cast"],"duration":duration,"fps":fps})
    var progress: float=1.0 if ended else _auto_normal_i/seconds
    if typ==2 and _normal_visual_o1:
        if not sample_normal_o1(s,ticket,progress,duration,fps):return false
    if typ==3 and _equipment_visual_o2:
        if not sample_equipment_o2(s,ticket,progress,duration,fps):return false
    if typ==10 and _missile_visual_o3:
        if not sample_missile_o3(s,ticket,progress,duration,fps):return false
    if typ==5 and _inhale_visual_o:
        if not advance_inhale_o(ticket,progress,a["targets"].size()):return false
    elif not preview_advance(ticket,progress):return false
    sync_order_f1()
    if ended:
        if typ==5 and _inhale_visual_o:
            if not finish_inhale_e3(ticket):return false
        elif not preview_finish(ticket):return false
        if (typ==2 and _normal_visual_o1) or (typ==3 and _equipment_visual_o2) or (typ==10 and _missile_visual_o3):
            if _normal_active_c.is_empty() or int(_normal_active_c["ticket"])!=ticket:return false
            detach_c()
            for key in _slots:
                _slots[key]["hidden"]=not (_cells[key] as Control).visible
        sync_order_f1();checkpoint_i()
        if typ==10 and is_instance_valid(_lv1_witness_d23c):
            _lv1_pending_d23c=true
        if typ==3 and is_instance_valid(_type3_witness_d24d):
            _type3_pending_d24d=true
        if typ==2 and is_instance_valid(_normal_witness_d25d):
            _normal_pending_d25d=true
    return true
func dispatch_report_i() -> Dictionary:
    return {"running":_auto_i,"done":_auto_done_i,"fault":_auto_fault_i,"steps":_auto_steps_i,"checkpoints":_auto_checkpoints_i.duplicate(true),"receipts":_auto_receipts_i.duplicate(true),"overlap":_auto_overlap_i.duplicate(),"released":_auto_released_i,"root_live":_auto_root_i!=null,"tail_live":not _auto_tails_i.is_empty(),"settlement_authorized":false,"default_player_admitted":false}

# E2J: explicit multi-tail preview; production and settlement remain fenced.
func dispatch_report_j() -> Dictionary:
    var ids: Array=[];var mounts: Array=[]
    for tail in _auto_tails_i:
        ids.append(int(tail.get("ticket")))
        var c: RefCounted=tail.get("comp")
        if c!=null and is_instance_valid(c.get("mount")):mounts.append(str(c.get("mount").name))
    return {"enabled":_auto_multi_j,"peak":_auto_peak_j,"tickets":ids,"mounts":mounts,"count":_auto_tails_i.size(),"root_live":_auto_root_i!=null}
func cancel_dispatch_j() -> bool:
    if not _auto_multi_j or not _auto_i or not scope_i():return false
    block_dispatch_i("CANCELLED_J");return true

# E2L: explicit local D2 routes only; no native or default admission.
func dispatch_report_l() -> Dictionary:
    return {"enabled":_auto_special_enabled_l,"live":_auto_special_l!=null,"clock":_auto_special_l.call("report_local") if _auto_special_l!=null else {},"receipts":_auto_special_receipts_l.duplicate(true),"default_player_admitted":false,"settlement_authorized":false}

# E2M: local logical clock only. No receiver callbacks or default admission.
const DAMAGE_ROUTES_M: Dictionary={"3/1":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1","3/2":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1","3/3":"Model/Fight/Skill/SkillAttack/Plane/TLFeiji_LV1","3/4":"Model/Fight/Skill/SkillAttack/Plane/TLFeiji_ZS","3/5":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_LV2","3/6":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_ZS","10/1":"Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1","10/2":"Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1"}
var _damage_receipts_m: Array=[]
func allowed_damage_m(typ: int,a: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T8L7E2M_EXPLICIT_TEST")!="1" or not scope_i():return false
    var r: Dictionary=a["route"]
    var key: String=str(typ)+"/"+str(int(r["variant"]))
    if not DAMAGE_ROUTES_M.has(key) or DAMAGE_ROUTES_M[key]!=r["cast"] or not r["root_clock_supported"] or not a["policy"].is_empty():return false
    if r["events"].size()!=2 or r["events"][0]["name"]!="hurt" or r["events"][1]["name"]!="kill":return false
    return true
func dispatch_report_m() -> Dictionary:
    return {"receipts":_damage_receipts_m.duplicate(true),"default_player_admitted":false,"settlement_authorized":false,"native_motion_certified":false}

# E2N: logical absorb callback only. Existing recruit consumer owns both queues.
var _inhale_receipts_n: Array=[]
func allowed_inhale_n(typ: int,a: Dictionary) -> bool:
    if typ!=5 or OS.get_environment("JN_O13_T8L7E2N_EXPLICIT_TEST")!="1" or not scope_i():return false
    var r: Dictionary=a["route"]
    if int(r["variant"])!=1 or r["cast"]!="Model/Fight/Skill/TLInhaleFaBao" or r["receiver"]!="Model/Fight/Skill/TLInhaleFaBaoReceiver" or not r["root_clock_supported"] or not a["policy"].is_empty():return false
    if r["events"].size()!=1 or r["events"][0]["name"]!="recruit" or not is_equal_approx(float(r["events"][0]["t"]),0.8):return false
    var doc: Dictionary=_auto_docs_i.get(str(r["cast"]),{})
    return float(doc.get("fps",0))==24.0 and float(doc.get("root",{}).get("duration",0))==28.0
func dispatch_report_n() -> Dictionary:
    return {"receipts":_inhale_receipts_n.duplicate(true),"settlement_authorized":false,"default_player_admitted":false,"native_particle_certified":false}

# E2O: reuse E3's local particle/gear adapter. The adapter is the sole CLOCK consumer.
var _inhale_visual_o: bool=false
func advance_inhale_o(ticket: int,p: float,count: int) -> bool:
    if not _inhale_visual_o or count<=0:return false
    if _inhale_e3.is_empty() or not _inhale_e3["active"]:
        if not begin_inhale_e3(ticket):return false
    if not advance_inhale_e3(ticket,p):return false
    # Local Enter at first quantum crossing 2F. Native receiver timing is not certified.
    if p*28.0>=2.0 and _inhale_e3["entered"].is_empty():
        for i in range(1,count+1):
            if not inhale_enter_e3(ticket,i,INHALE_PATH_E3,"idEffect","EffectStatusChanged"):return false
    return true
func clear_inhale_o() -> void:
    if not _inhale_e3.is_empty() and _inhale_e3["active"] and is_instance_valid(_cells.get(_inhale_e3["caster"])):
        gear_track_e3(1.0)
    for key in _emitters_e3:
        var n: Node2D=_emitters_e3[key]["root"]
        if is_instance_valid(n):n.hide();n.queue_free()
    _emitters_e3.clear();_inhale_e3.clear()
func dispatch_report_o() -> Dictionary:
    return {"enabled":_inhale_visual_o,"particle":particle_report_e3(),"native_particle_certified":false,"default_player_admitted":false,"settlement_authorized":false}

# E2O1: normal presentation only; existing preview_advance/finish are sole consumers.
var _normal_visual_o1: bool=false
var _normal_audio_owner_o1: Node
var _normal_audio_rows_o1: Array[Dictionary]=[]
func configure_normal_o1() -> bool:
    if not scope_i() or OS.get_environment("JN_O13_T8L7E2O1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or not _prepared or _normal_ready_c or _clock_on or _phase_b!="NEW" or not _slots.is_empty():return false
    var images: Dictionary={}
    for id in NORMAL_C["atlas"]:
        var a: Dictionary=NORMAL_C["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        _normal_frames_c[id]=ImageTexture.create_from_image(img2)
    for k in NORMAL_C["assets"]:
        if str(k).ends_with(".mp3"):
            var p: String=str(NORMAL_C["assets"][k]["source"]).trim_prefix("assets/Res/");var audio:=load(RES+p) as AudioStream
            if audio==null: return false
            _normal_sounds_c["Res/"+p]=audio
    # T7C resources only: do not call configure_motion_b or start the old clock.
    for key in _bars:
        var cell: Control=_cells[key]
        if not cell.has_meta("standPos") or not cell.has_meta("faceUpScale"):return false
        _slots[key]={"start":0.0,"end":0.0,"name":"","base_scale":cell.scale.x,"hp":int(_row_b(key)["data"]["m_hp"]),"hurt_age":-1.0,"dead_age":-1.0,"launched":true,"hidden":not cell.visible}
    _normal_layer_c=_group(self,"T7CNormalEffects");_normal_layer_c.z_index=1200
    _normal_low_c=_group(self,"T7CNormalLow");move_child(_normal_low_c,_players.get_index())
    _normal_audio_owner_o1=Node.new();_normal_audio_owner_o1.name="NormalAudioOwnerO1H";add_child(_normal_audio_owner_o1)
    _normal_ready_c=true;return true
func sample_normal_o1(s: Dictionary,ticket: int,p: float,duration: float,fps: float) -> bool:
    if not _normal_visual_o1 or not _normal_ready_c or _normal_released_c or fps!=30.0:return false
    var route: Dictionary=s["clock"]["active"]["route"]
    var variant: String=str(int(route["variant"]))
    if not NORMAL_C["routes"].has(variant) or route["cast"]!="Model/Fight/Skill/SkillAttack/Normal/TLNormal_"+variant or duration!=float(NORMAL_C["routes"][variant]["duration"]):return false
    if _normal_active_c.is_empty():
        for key in _slots:_slots[key]["hidden"]=not (_cells[key] as Control).visible
        if not attach_c(s):return false
    if int(_normal_active_c["ticket"])!=ticket:return false
    apply_normal_c(p*duration)
    return true
func clear_normal_o1() -> void:
    if not _normal_active_c.is_empty():detach_c()
    if is_instance_valid(_normal_layer_c):stop_audio_tree_c(_normal_layer_c)
    if is_instance_valid(_normal_low_c):stop_audio_tree_c(_normal_low_c)
    if is_instance_valid(_normal_audio_owner_o1):stop_audio_tree_c(_normal_audio_owner_o1)
func normal_report_o1() -> Dictionary:
    var report: Dictionary=normal_report_c()
    var mounts: int=0
    if is_instance_valid(_normal_layer_c):
        for node in _normal_layer_c.get_children():
            if node is Control and not node.is_queued_for_deletion():mounts+=1
    if is_instance_valid(_normal_low_c):
        for node in _normal_low_c.get_children():
            if node is Control and not node.is_queued_for_deletion():mounts+=1
    return {"enabled":_normal_visual_o1,"ready":report["ready"],"frames":report["frames"],"sounds":report["sounds"],"sound_requests":report["sound_requests"],"active":report["active"],"history":report["history"],"mounts":mounts,"poses":report["motion"]["poses"],"legacy_clock":_clock_on,"settlement_authorized":false,"default_player_admitted":false}

# O1H: audio ownership stays on the page, not on short-lived visual mounts.
# Keep actual playback and request timing. No finished -> self.queue_free connection.
func sound_c(parent: Node,key: String) -> void:
    if not _normal_visual_o1:
        super.sound_c(parent,key);return
    if _normal_released_c or not is_instance_valid(_normal_audio_owner_o1):return
    var player:=AudioStreamPlayer.new()
    player.stream=_normal_sounds_c[key]
    _normal_audio_owner_o1.add_child(player)
    _normal_audio_rows_o1.append({"player":player,"owner":parent.get_instance_id()})
    player.play();_normal_sound_requests_c+=1
func stop_normal_player_o1(player: AudioStreamPlayer) -> void:
    if not is_instance_valid(player):return
    player.stop();player.stream=null
func detach_c() -> void:
    if _equipment_visual_o2 and _normal_active_c.has("equipment"):
        for row in _normal_audio_rows_o1:stop_normal_player_o1(row["player"])
    if _normal_visual_o1:
        for layer in _normal_active_c.get("layers",[]):
            var mount: Control=layer["parent"]
            for row in _normal_audio_rows_o1:
                var owner: Object=instance_from_id(int(row["owner"]))
                if is_instance_valid(owner) and owner is Node and (owner==mount or mount.is_ancestor_of(owner as Node)):
                    stop_normal_player_o1(row["player"])
    super.detach_c()
func prepare_normal_close_o1() -> Dictionary:
    # Explicit close, while page and audio owners are still in the tree.
    set_process(false)
    clear_normal_o1()
    for row in _normal_audio_rows_o1:
        stop_normal_player_o1(row["player"])
    release_normal_c()
    release_fight_audio_b1()
    _normal_frames_c.clear()
    var result: Dictionary=audio_release_view_c(self)
    result["managed"]= _normal_audio_rows_o1.size()
    result["frames"]= _normal_frames_c.size()
    result["sounds"]= _normal_sounds_c.size()
    _normal_audio_rows_o1.clear()
    return result

# E2O2: exact type-3 routes, resource-only initialization, no second clock.
var _equipment_visual_o2: bool=false
func init_equipment_o2() -> bool:
    var images: Dictionary={}
    for id in EQ["atlas"]:
        var a: Dictionary=EQ["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        _normal_frames_c[id]=ImageTexture.create_from_image(img2)
    for k in EQ["assets"]:
        if str(k).ends_with(".mp3"):
            var path: String=str(EQ["assets"][k]["source"]).trim_prefix("assets/Res/");var audio:=load(RES+path) as AudioStream
            if audio==null: return false
            _normal_sounds_c["Res/"+path]=audio
    _equipment_ready=true;return true

func init_equipment_overlay_o2() -> bool:
    var img:=Image.new()
    if img.load(ProjectSettings.globalize_path(RES+"Animation/Shengguang_wuqi_bg.png"))!=OK: return false
    if img.get_width()!=804 or img.get_height()!=83: return false
    _banner_tex_a=ImageTexture.create_from_image(img.get_region(Rect2i(2,2,800,79)))
    _portrait_tex_a=_texture(PORTRAIT_PATH_A)
    var audio:=load(RES+"Sounds/Skill/jianpaoxvli.mp3") as AudioStream
    if _portrait_tex_a==null or audio==null: return false
    _normal_sounds_c["Res/Sounds/Skill/jianpaoxvli.mp3"]=audio
    _overlay_ready_a=true;return true

func init_advanced_gun_o2() -> bool:
    var images: Dictionary={}
    for id in ADV_GUN_B["atlas"]:
        var a: Dictionary=ADV_GUN_B["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        _normal_frames_c[id]=ImageTexture.create_from_image(img2)
    for k in ADV_GUN_B["assets"]:
        if str(k).ends_with(".mp3"):
            var path: String=str(ADV_GUN_B["assets"][k]["source"]).trim_prefix("assets/Res/");var audio:=load(RES+path) as AudioStream
            if audio==null: return false
            _normal_sounds_c["Res/"+path]=audio
    _advanced_ready_b=true;return true

func init_advanced_banner_o2() -> bool:
    var images: Dictionary={}
    for id in BANNER_C1C["atlas"]:
        var a: Dictionary=BANNER_C1C["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        _banner_frames_c1c[id]=ImageTexture.create_from_image(img2)
    _banner_ready_c1c=_banner_frames_c1c.size()==BANNER_C1C["atlas"].size();return _banner_ready_c1c

func init_aircraft_o2() -> bool:
    var images: Dictionary={}
    for id in AIR_D["atlas"]:
        var a: Dictionary=AIR_D["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        _normal_frames_c[id]=ImageTexture.create_from_image(img2)
    for k in AIR_D["assets"]:
        if str(k).ends_with(".mp3"):
            var path: String=str(AIR_D["assets"][k]["source"]).trim_prefix("assets/Res/");var audio:=load(RES+path) as AudioStream
            if audio==null: return false
            _normal_sounds_c["Res/"+path]=audio
    _aircraft_ready_d=true;return true

func configure_equipment_o2() -> bool:
    if OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")!="1" or not configure_normal_o1():return false
    if not (init_equipment_o2() and init_equipment_overlay_o2() and init_advanced_gun_o2() and init_advanced_banner_o2() and init_aircraft_o2()):return false
    _equipment_visual_o2=true;return true
func sample_equipment_o2(s: Dictionary,ticket: int,p: float,duration: float,fps: float) -> bool:
    if not _equipment_visual_o2 or not _normal_visual_o1 or not _normal_ready_c or _normal_released_c or fps!=30.0:return false
    var route: Dictionary=s["clock"]["active"]["route"]
    var variant: int=int(route["variant"]);var source: String=str(route["cast"]).get_file()
    var d: Dictionary={}
    if variant in [1,2] and source=="TLJianpao_D1":d=EQ["routes"][source]
    elif variant in [3,4] and AIR_D["routes"].has(source):d=AIR_D["routes"][source]
    elif variant in [5,6] and ADV_GUN_B["routes"].has(source):d=ADV_GUN_B["routes"][source]
    if d.is_empty() or d["path"]!=route["cast"] or float(d["duration"])!=duration or (variant>=3 and int(d["variant"])!=variant):return false
    if _normal_active_c.is_empty():
        if (OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1") and not admit_attack_s2b3b(s,ticket):return false
        for key in _slots:_slots[key]["hidden"]=not (_cells[key] as Control).visible
        if not attach_c(s):return false
    if int(_normal_active_c["ticket"])!=ticket or _normal_active_c.get("equipment","")!=source:return false
    apply_normal_c(p*duration)
    return true
func equipment_visual_report_o2() -> Dictionary:
    var r: Dictionary=normal_report_o1();var a: Dictionary=r["active"]
    var banner: bool=false;var portrait: bool=false;var gear: int=0;var weapon: String=""
    if not _overlay_a.is_empty():
        banner=(_overlay_a["label"] as Label).is_visible_in_tree();portrait=(_overlay_a["portrait"] as Control).is_visible_in_tree()
        gear=int(_overlay_a["gear"]);weapon=str(_overlay_a["name"])
    if not _banner_c1c.is_empty():
        banner=(_banner_c1c["root"] as Control).is_visible_in_tree();gear=int(_banner_c1c["gear"]);weapon=str(_banner_c1c["name"])
    if not _advanced_portrait_b.is_empty():portrait=(_advanced_portrait_b["root"] as Control).is_visible_in_tree()
    r["equipment"]=_normal_active_c.get("equipment","");r["equipment_history"]=_equipment_history.duplicate(true)
    r["banner_visible"]=banner;r["portrait_visible"]=portrait;r["gear"]=gear;r["weapon"]=weapon
    r["ready_o2"]=_equipment_visual_o2 and _equipment_ready and _overlay_ready_a and _advanced_ready_b and _banner_ready_c1c and _aircraft_ready_d
    r["overlay_clear"]=_overlay_a.is_empty() and _advanced_portrait_b.is_empty() and _banner_c1c.is_empty() and _banner_nodes_c1c.is_empty() and _banner_clipped_c1c.is_empty()
    return r
func prepare_equipment_close_o2() -> Dictionary:
    var r: Dictionary=prepare_normal_close_o1()
    _banner_frames_c1c.clear();_banner_shaders_c1c.clear();_portrait_tex_a=null;_banner_tex_a=null
    r["banner_frames"]=_banner_frames_c1c.size();r["banner_shaders"]=_banner_shaders_c1c.size()
    return r

# E2O3: exact 10/1 and 10/2 CLOCK routes. Reuse EQ, no new event consumer.
var _missile_visual_o3: bool=false
func sample_missile_o3(s: Dictionary,ticket: int,p: float,duration: float,fps: float) -> bool:
    if not _missile_visual_o3 or not _equipment_visual_o2 or not _normal_visual_o1 or not _normal_ready_c or _normal_released_c or fps!=30.0:return false
    var a: Dictionary=s["clock"]["active"];var route: Dictionary=a["route"]
    var d: Dictionary=EQ["routes"]["TLDaodan_LV1"]
    if s["mode"]!="CLOCK" or not a["policy"].is_empty() or int(route["variant"]) not in [1,2] or d["path"]!=route["cast"] or float(d["duration"])!=duration:return false
    if _normal_active_c.is_empty():
        if OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1" and not admit_attack_s2b3b(s,ticket):return false
        for key in _slots:_slots[key]["hidden"]=not (_cells[key] as Control).visible
        if not attach_c(s):return false
    if int(_normal_active_c["ticket"])!=ticket or _normal_active_c.get("equipment","")!="TLDaodan_LV1":return false
    apply_normal_c(p*duration)
    return true

func dispatch_report_q2() -> Dictionary:
    return {"enabled":_variant_enabled_q2,"live":_variant_clock_q2!=null,"receipts":_variant_receipts_q2.duplicate(true),"visual_composition_certified":false,"settlement_authorized":false,"default_player_admitted":false}

func dispatch_report_q3() -> Dictionary:
    var live: Dictionary={}
    if _variant_clock_q2 is JammingVariantQ3:live=_variant_clock_q2.call("visual_report_q3")
    return {"live":live,"receipts":_variant_art_receipts_q3.duplicate(true),"native_certified":false,"settlement_authorized":false}

# Q4CH: expand only the source-checked mixed preview portrait identity.
# All other cards and all non-preview calls retain the inherited admission gate.
func bind_skill_portrait_l7a(cfg: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1":
        if not (attack_gate_s2b3b() or missile_gate_s2b3c1()) or not scope_i() or not _gear_dynamic_s2b3a or not _equipment_visual_o2:return false
        var ss: Dictionary=snapshot()
        if ss["phase"]!="ACTIVE" or ss["mode"]!="CLOCK" or ss["settlement_authorized"]:return false
        var act: Dictionary=ss["clock"]["runtime"]["active"]["action"]
        var caster: String=str(int(act["m_fighter_pos"]))
        var rr: Dictionary=_portrait_rows_s2b2.get(caster,{})
        var row_c: Dictionary=_row_b(caster)
        var typ_s: int=int(act["m_action_type"])
        if not (typ_s==3 or (typ_s==10 and missile_gate_s2b3c1() and _missile_visual_o3)) or rr.is_empty() or rr["card"]!=str(int(row_c["data"]["m_card_id"])):return false
        if cfg!=_visuals["Cards"].get(rr["card"],{}):return false
        var path_s: String=str(rr["skill"])
        if path_s!="Res/Cards/Alats/"+str(cfg["c_icon"])+"_0.png":return false
        var tex_s: Texture2D=_texture(path_s)
        if tex_s==null:return false
        _portrait_tex_a=tex_s;_portrait_path_l7a=path_s
        _attack_portraits_s2b3b[str(int(ss["ticket"]))]={"card":rr["card"],"path":path_s}
        return true
    if str(cfg.get("c_icon",""))!="152202002" or OS.get_environment("JN_O13_T8L7E2Q4CH_EXPLICIT_TEST")!="1":
        return super.bind_skill_portrait_l7a(cfg)
    if not scope_i() or not _variant_enabled_q2 or not _equipment_visual_o2 or not _normal_visual_o1 or int(cfg.get("c_profession",0))!=2:return false
    var s: Dictionary=snapshot()
    if s["phase"]!="ACTIVE" or s["mode"]!="CLOCK" or s["settlement_authorized"]:return false
    var a: Dictionary=s["clock"]["runtime"]["active"]["action"]
    var route: Dictionary=s["clock"]["active"]["route"]
    var typ: int=int(a["m_action_type"])
    var key: String=str(int(a["m_fighter_pos"]))
    var allowed: bool=(typ==10 and int(route["variant"])==1 and route["cast"]==DAMAGE_ROUTES_M["10/1"]) or (typ==3 and int(route["variant"])==3 and route["cast"]==DAMAGE_ROUTES_M["3/3"])
    if not allowed or key!="0":return false
    var row: Dictionary=_row_b(key)
    if int(row.get("data",{}).get("m_card_id",0))!=152202002:return false
    var path: String="Res/Cards/Alats/152202002_0.png"
    var tex: Texture2D=_texture(path)
    if tex==null:return false
    _portrait_tex_a=tex;_portrait_path_l7a=path
    print("93D7L7E2Q4CH_PORTRAIT_BIND ticket=",s["ticket"]," card=152202002 path=",path)
    return true

# R1: explicit local root-end callback test, not native Receiver timing.
# The original status consumer and Tag200 renderer remain sole owners.
const SHIELD_ROUTES_R1: Dictionary={"8/1":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1_Receiver","shield":1,"duration":135,"fps":30,"gear":222211001,"node":"idEffect","handler":"EffectStatusChanged"},"8/2":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1_Receiver","shield":1,"duration":135,"fps":30,"gear":242211001,"node":"idEffect","handler":"EffectStatusChanged"},"8/3":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_2","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_2_Receiver","shield":2,"duration":135,"fps":30,"gear":222241001,"node":"idEffect","handler":"EffectStatusChanged"},"8/4":{"cast":"Model/Fight/Skill/SkillAttack/Only/TLHudun","receiver":"Model/Fight/Skill/SkillAttack/Only/TLHudun_Receiver","shield":3,"duration":120,"fps":30,"gear":242241001,"node":"idEffect","handler":"EffectStatusChanged"},"9/1":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1_Receiver","shield":1,"duration":135,"fps":30,"gear":222211001,"node":"idEffect","handler":"EffectStatusChanged"},"9/2":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_1_Receiver","shield":1,"duration":135,"fps":30,"gear":242211001,"node":"idEffect","handler":"EffectStatusChanged"},"9/3":{"cast":"Model/Fight/Skill/SkillAttack/Shield/TLShield_2","receiver":"Model/Fight/Skill/SkillAttack/Shield/TLShield_2_Receiver","shield":2,"duration":135,"fps":30,"gear":222241001,"node":"idEffect","handler":"EffectStatusChanged"},"9/4":{"cast":"Model/Fight/Skill/SkillAttack/Only/TLHudun","receiver":"Model/Fight/Skill/SkillAttack/Only/TLHudun_Receiver","shield":3,"duration":120,"fps":30,"gear":242241001,"node":"idEffect","handler":"EffectStatusChanged"}}
var _shield_enabled_r1: bool=false
var _shield_receipts_r1: Array=[]
func advance_shield_r1(s: Dictionary,ticket: int,typ: int) -> bool:
    if not scope_i() or not _shield_enabled_r1 or s["mode"]!="CLOCK" or not _status_ready_e:return false
    var a: Dictionary=s["clock"]["active"]
    var key: String=str(typ)+"/"+str(int(a["route"]["variant"]))
    if not SHIELD_ROUTES_R1.has(key):return false
    var r: Dictionary=SHIELD_ROUTES_R1[key];var policy: Dictionary=a["policy"]
    if _gear_dynamic_s2b3a:
        var gear: int=int(a.get("gear_id",0))
        var caster: String=str(int(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"]))
        var row: Dictionary=_row_b(caster);var idx: int=int(row.get("index",0))
        var queue: Array=row.get("data",{}).get("m_fabaos",[])
        if idx<1 or idx>queue.size() or int(queue[idx-1].get("m_fabao_id",0))!=gear:return false
        if not gear_route_s2b3a(gear,key,_gear_config_s2b3a,_visuals.get("Fabaos",{})):return false
        r=r.duplicate(true);r["gear"]=gear
        var proof: Dictionary={"gear":gear,"route":key,"caster":int(caster),"index":idx}
        if _gear_receipts_s2b3a.has(str(ticket)) and _gear_receipts_s2b3a[str(ticket)]!=proof:return false
        _gear_receipts_s2b3a[str(ticket)]=proof
    if a["route"]["cast"]!=r["cast"] or a["route"]["receiver"]!=r["receiver"] or int(a.get("gear_id",0))!=int(r["gear"]) or not a["events"].is_empty() or policy.get("kind")!="SSDisableAttack" or int(policy.get("shield",0))!=int(r["shield"]) or policy.get("node")!=r["node"] or policy.get("handler")!=r["handler"]:return false
    if OS.get_environment("JN_O13_T8L7E2R2B_EXPLICIT_TEST")=="1":
        return advance_shield_multi_r2b(s,ticket,key,r)
    # This bounded preview covers zero-recruit effects only. Do not synthesize healing.
    var effects: Array=s["clock"]["runtime"]["active"]["action"]["m_action_data"].get("m_effects",[])
    if effects.size()!=1 or a["targets"].size()!=1 or int(effects[0].get("m_type",-1))!=14 or int(effects[0].get("m_hp_recruit",-1))!=0 or int(a["targets"][0])!=0:return false
    if not a["received"].is_empty():return false
    _auto_normal_i+=1.0/60.0
    var seconds: float=float(r["duration"])/float(r["fps"])
    var ended: bool=_auto_normal_i+0.000000001>=seconds
    var progress: float=1.0 if ended else _auto_normal_i/seconds
    if _shield_visual_r2:
        if _cast_e2.is_empty():
            if not begin_cast_e2(ticket):return false
        if not advance_cast_e2(ticket,progress):return false
    elif not status_advance_e(ticket,progress):return false
    if not ended:return true
    # Explicit local boundary inherited from T7C1E1's manual root-end preview.
    var before: Dictionary=status_report_e()
    var target: String=str(int(a["targets"][0]))
    if not before["shields"].is_empty() or not before["driver"]["clock"]["runtime"]["stacks"][target]["stacks"]["SSDisableAttack"].is_empty():return false
    if not status_enter_e(ticket,1,r["receiver"],r["node"],r["handler"]):return false
    var after_enter: Dictionary=status_report_e()
    if not after_enter["shields"].is_empty() or not after_enter["driver"]["clock"]["runtime"]["stacks"][target]["stacks"]["SSDisableAttack"].is_empty():return false
    if not status_leave_e(ticket,1,r["receiver"],r["node"],r["handler"]):return false
    var after: Dictionary=status_report_e();var row: Dictionary=after["shields"].get(target,{})
    if int(row.get("tag",0))!=200 or int(row.get("type",0))!=int(r["shield"]):return false
    if status_leave_e(ticket,1,r["receiver"],r["node"],r["handler"]):return false
    _shield_receipts_r1.append({"ticket":ticket,"key":key,"gear":int(r["gear"]),"frame":int(r["duration"]),"target":int(target),"type":int(row["type"]),"tag":int(row["tag"]),"source":row["source"],"notice":after["history"].back(),"stack":after["driver"]["clock"]["runtime"]["stacks"][target]["stacks"]["SSDisableAttack"],"native_receiver_end_certified":false})
    if _shield_visual_r2:
        if not finish_shield_cast_r2(ticket):return false
    elif not preview_finish(ticket):return false
    sync_order_f1();checkpoint_i();return true
func dispatch_report_r1() -> Dictionary:
    return {"receipts":_shield_receipts_r1.duplicate(true),"native_receiver_end_certified":false,"settlement_authorized":false}

# R2A: reuse T7C1E2/E4 presentation without creating a second clock.
var _shield_visual_r2: bool=false
var _shield_visual_receipts_r2: Array=[]
func finish_shield_cast_r2(ticket: int) -> bool:
    if _cast_e2.is_empty() or _shield_overlay_e4.is_empty():return false
    var x: Dictionary=_shield_overlay_e4.duplicate(false)
    var cell: Control=_cells[x["caster"]]
    # finish_cast_e2 is the only finish consumer on this branch.
    if not finish_cast_e2(ticket):return false
    for row in _normal_audio_rows_o1:stop_normal_player_o1(row["player"])
    var restored: bool=cell.position.is_equal_approx(x["position"]) and cell.scale.is_equal_approx(x["scale"]) and is_equal_approx(cell.rotation,float(x["rotation"]))
    _shield_visual_receipts_r2.append({"ticket":ticket,"type":int(x["type"]),"gear":int(x["gear"]),"restored":restored,"released":_cast_e2.is_empty() and _shield_overlay_e4.is_empty() and _receive_e2.is_empty()})
    return restored
func clear_shield_cast_r2() -> void:
    for l in _cast_e2.get("layers",[]):
        var n: Control=l["root"]
        if is_instance_valid(n):stop_audio_tree_c(n);n.hide();n.queue_free()
    _cast_e2.clear()
    for k in _receive_e2.keys():remove_status_e(_receive_e2,k)
    clear_shield_overlay_e4()
    for row in _normal_audio_rows_o1:stop_normal_player_o1(row["player"])
func shield_visual_receipts_r2() -> Array:
    return _shield_visual_receipts_r2.duplicate(true)
func prepare_shield_close_r2() -> Dictionary:
    clear_shield_cast_r2()
    var r: Dictionary=prepare_equipment_close_o2()
    if OS.get_environment("JN_O13_T8L7E2R2B_EXPLICIT_TEST")=="1":
        for k in _shield_e.keys():remove_status_e(_shield_e,k)
        for k in _break_e.keys():remove_status_e(_break_e,k)
    _cast_textures_e2.clear();_status_textures_e.clear()
    r["cast_frames"]=_cast_textures_e2.size();r["status_frames"]=_status_textures_e.size()
    return r

# R2B: bounded local receiver sampling; root-end Leave unchanged. Distinct result rows only.
var _shield_multi_receipts_r2b: Array=[]
func advance_shield_multi_r2b(s: Dictionary,ticket: int,key: String,r: Dictionary) -> bool:
    if not _shield_visual_r2:return false
    var a: Dictionary=s["clock"]["active"]
    var targets: Array=a["targets"]
    var effects: Array=s["clock"]["runtime"]["active"]["action"]["m_action_data"].get("m_effects",[])
    if targets.size()!=2 or effects.size()!=2 or int(targets[0])!=0 or int(targets[1])!=1 or not a["received"].is_empty():return false
    for i in range(2):
        if int(effects[i].get("m_type",-1))!=14 or int(effects[i].get("m_hp_recruit",-1))!=0 or int(effects[i].get("m_defender_pos",-1))!=int(targets[i]):return false
    if _cast_e2.is_empty():
        if not begin_cast_e2(ticket):return false
    _auto_normal_i+=1.0/60.0
    var frame_no: float=minf(_auto_normal_i*float(r["fps"]),float(r["duration"]))
    var ended: bool=frame_no+0.000000001>=float(r["duration"])
    if ended:frame_no=float(r["duration"])
    if not advance_cast_e2(ticket,frame_no/float(r["duration"])):return false
    var route: Dictionary=_cast_e2["route"]
    var start: float=float(route["receiver_start"])
    var length: float=float(CAST_E2["trees"][route["receive"]]["duration"])
    if frame_no+0.000000001>=start:
        for i in range(1,3):
            if not _enters_e.has([ticket,i]):
                if not status_enter_e(ticket,i,r["receiver"],r["node"],r["handler"]):return false
            if not receiver_art_e2(ticket,i,clampf(frame_no-start,0.0,length)):return false
    if not ended:return true
    for i in range(1,3):
        var target: String=str(int(targets[i-1]))
        var before: Dictionary=status_report_e()
        var old_row: Dictionary=before["shields"].get(target,{})
        var old_stack: Array=before["driver"]["clock"]["runtime"]["stacks"][target]["stacks"]["SSDisableAttack"].duplicate(true)
        if not status_leave_e(ticket,i,r["receiver"],r["node"],r["handler"]):return false
        var after: Dictionary=status_report_e()
        var row: Dictionary=after["shields"].get(target,{})
        var stack: Array=after["driver"]["clock"]["runtime"]["stacks"][target]["stacks"]["SSDisableAttack"]
        var want: Array=old_stack.duplicate(true);want.append(int(r["gear"]))
        if int(row.get("tag",0))!=200 or int(row.get("type",0))!=int(r["shield"]) or stack!=want or (not old_row.is_empty() and row["instance"]==old_row["instance"]):return false
        if status_leave_e(ticket,i,r["receiver"],r["node"],r["handler"]):return false
        _shield_multi_receipts_r2b.append({"ticket":ticket,"key":key,"index":i,"target":int(target),"type":int(row["type"]),"gear":int(r["gear"]),"frame":int(r["duration"]),"tag":int(row["tag"]),"stack":stack.duplicate(true),"replaced":not old_row.is_empty(),"native_receiver_end_certified":false})
    if not finish_shield_cast_r2(ticket):return false
    sync_order_f1();checkpoint_i();return true
func shield_multi_receipts_r2b() -> Array:
    return _shield_multi_receipts_r2b.duplicate(true)

# R2BH: allow the second source-verified test portrait only in the bounded multi-shield preview.
# The inherited pristine-card identity gate and all write fences remain in force.
func _local_portrait_e1h3(card_id: String,cfg: Dictionary,state: int,pos: int) -> bool:
    if _portrait_dynamic_s2b2:
        return _portrait_rows_s2b2.get(str(pos),{}).get("card","")==card_id and int(_portrait_rows_s2b2[str(pos)]["state"])==state
    if super._local_portrait_e1h3(card_id,cfg,state,pos):return true
    if pos!=1 or card_id!="152202002":return false
    if OS.get_environment("JN_O13_T8L7E2R2B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2R2A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2R1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2I_EXPLICIT_TEST")!="1":return false
    if not super._local_portrait_e1h3(card_id,cfg,state,0):return false
    print("93D7L7E2R2BH_PORTRAIT_ADMIT identity=",card_id," pos=",pos," state=",state)
    return true

# R3 explicit synthetic report only. Root clock and receiver callbacks use F1.
# The local window end is not a certified Cocos Receiver Leave timestamp.
const CURSE_ROUTES_R3: Dictionary={"7/1":{"cast":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoFang","receiver":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoFangReceiver","duration":24,"fps":24,"end":30,"gear":222211001,"count":1,"node":"ROOT","handler":"EffectStatusChanged","synthetic_carrier":true},"7/2":{"cast":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoPing","receiver":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoPingReceiver","duration":34,"fps":24,"end":36,"gear":242211001,"count":1,"node":"ROOT","handler":"EffectStatusChanged","synthetic_carrier":true},"7/3":{"cast":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoQunJingZhou","receiver":"Model/Fight/Skill/DisableUseFaBao/TLDisableUseFaBaoQunJingZhouReceiver","duration":40,"fps":24,"end":40,"gear":222241001,"count":2,"node":"ROOT","handler":"EffectStatusChanged","synthetic_carrier":true}}
var _curse_receipts_r3: Array=[]
func advance_curse_r3(s: Dictionary,ticket: int) -> bool:
    if not scope_i() or s["mode"]!="CLOCK" or not _order_ready_f1:return false
    var a: Dictionary=s["clock"]["active"];var key: String="7/"+str(int(a["route"]["variant"]))
    if not CURSE_ROUTES_R3.has(key):return false
    var r: Dictionary=CURSE_ROUTES_R3[key];var policy: Dictionary=a["policy"]
    if a["route"]["cast"]!=r["cast"] or a["route"]["receiver"]!=r["receiver"] or int(a.get("gear_id",0))!=int(r["gear"]) or policy.get("kind")!="SSDisableUseFaBao" or int(policy.get("shield",-1))!=0 or policy.get("node")!=r["node"] or policy.get("handler")!=r["handler"]:return false
    if a["events"].size()!=1 or a["events"][0]["name"]!="jinzhou" or not is_equal_approx(float(a["events"][0]["t"]),0.95):return false
    var effects: Array=s["clock"]["runtime"]["active"]["action"]["m_action_data"].get("m_effects",[])
    if effects.size()!=int(r["count"]) or a["targets"].size()!=effects.size() or not a["received"].is_empty():return false
    for e in effects:
        if int(e.get("m_type",-1))!=13 or int(e.get("m_defender_pos",-1))!=6:return false
    var st: Array=s["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]
    if not st.is_empty():return false
    _auto_normal_i+=1.0/60.0
    var frame: float=_auto_normal_i*24.0
    var root_end: bool=frame+0.000000001>=float(r["duration"])
    var progress: float=1.0 if root_end else frame/float(r["duration"])
    if not advance_curse_f1(ticket,progress):return false
    if frame+0.000000001<float(r["end"]):return true
    for i in range(1,effects.size()+1):
        if not enter_order_f1(ticket,i,r["receiver"],r["node"],r["handler"]):return false
        var before: Array=snapshot()["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]
        if before.size()!=i-1:return false
        if not leave_order_f1(ticket,i,r["receiver"],r["node"],r["handler"]):return false
        var now: Dictionary=snapshot();var after: Array=now["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]
        if after.size()!=i or int(after.back())!=int(r["gear"]) or leave_order_f1(ticket,i,r["receiver"],r["node"],r["handler"]):return false
        _curse_receipts_r3.append({"ticket":ticket,"key":key,"frame":int(r["end"]),"notice":now["clock"]["notices"].back(),"stack":after.duplicate(true),"native_receiver_end_certified":false,"synthetic_carrier":true})
    if not finish_order_f1(ticket):return false
    checkpoint_i();return true
func curse_receipts_r3() -> Array:
    return _curse_receipts_r3.duplicate(true)

# S2B2: only explicit detached report preview. No new event consumer.
const PORTRAIT_CATALOG_S2B2="res://legacy_ui/original_brain/s2b2_portrait_catalog.json"
const PORTRAIT_SHA_S2B2="7A121D35DB24091E44AA3B2A2685B7244DD505F09C1DF6CAE84C0FBE884ECB0F"
var _portrait_dynamic_s2b2: bool=false
var _portrait_rows_s2b2: Dictionary={}
var _portrait_assets_s2b2: Dictionary={}
func portrait_gate_s2b2() -> bool:
    return OS.get_environment("JN_O13_T8L7E2S2B2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2I_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T7D3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O13_T8K4_WRITE")=="0"
func portrait_integer_s2b2(v: Variant) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floor(float(v))
func portrait_asset_s2b2(path: String) -> bool:
    var key: String="legacy_res/"+path.trim_prefix("Res/")
    return _portrait_assets_s2b2.has(key) and FileAccess.get_sha256("res://"+key).to_upper()==str(_portrait_assets_s2b2[key]) and ResourceLoader.exists("res://"+key)
func configure(report: Dictionary,config: Dictionary,visuals: Dictionary,fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T8L7E2S3B3B_EXPLICIT_TEST")=="1" and not mixed_gate_s3b3b():return false
    if OS.get_environment("JN_O13_T8L7E2S3B3A_EXPLICIT_TEST")=="1" and not mixed_gate_s3b3a():return false
    if OS.get_environment("JN_O13_T8L7E2S3B2_EXPLICIT_TEST")=="1" and not mixed_gate_s3b2():return false
    if OS.get_environment("JN_O13_T8L7E2S3B1_EXPLICIT_TEST")=="1" and not mixed_gate_s3b1():return false
    if OS.get_environment("JN_O13_T8L7E2S2B2_EXPLICIT_TEST")!="1":
        if OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1":return false
        return super.configure(report,config,visuals,fight_type)
    if OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" and not attack_gate_s2b3b():return false
    if OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1" and not missile_gate_s2b3c1():return false
    if OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")=="1" and not special_gate_s2b3c2():return false
    if OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1" and not jam_gate_s2b3c3a():return false
    if not portrait_gate_s2b2() or _prepared or fight_type!="PVC" or FileAccess.get_sha256(PORTRAIT_CATALOG_S2B2).to_upper()!=PORTRAIT_SHA_S2B2:return false
    var catalog: Variant=JSON.parse_string(FileAccess.get_file_as_string(PORTRAIT_CATALOG_S2B2))
    if not catalog is Dictionary:return false
    _portrait_assets_s2b2=catalog["assets"]
    var rows: Dictionary={}
    if not report.get("m_fighters") is Array or not visuals.get("Cards") is Dictionary or not config.get("Cards") is Dictionary:return false
    for f in report["m_fighters"]:
        if not f is Dictionary:return false
        for field in ["m_type","m_card_id","m_pos","m_poState"]:
            if not portrait_integer_s2b2(f.get(field)):return false
        var pos: int=int(f["m_pos"]);var state: int=int(f["m_poState"]);var id: String=str(int(f["m_card_id"]))
        if int(f["m_type"])!=1 or pos<0 or pos>11 or state<1 or state>3 or rows.has(str(pos)) or not catalog["cards"].has(id):return false
        var expected: Dictionary=catalog["cards"][id];var cfg: Dictionary=visuals["Cards"].get(id,{})
        for field in ["att_type","c_profession","c_icon","name","color","race"]:
            if not cfg.has(field) or cfg[field]!=expected[field]:return false
        if not portrait_integer_s2b2(config["Cards"].get(id)) or int(config["Cards"][id])!=int(expected["att_type"]):return false
        var icon: String=str(expected["c_icon"]);var path: String="Res/Cards/fight/"+icon+"_"+str(state-1)+".png"
        if not portrait_asset_s2b2(path):return false
        rows[str(pos)]={"card":id,"state":state,"fight":path,"skill":"Res/Cards/Alats/"+icon+"_0.png"}
    if rows.is_empty():return false
    _portrait_rows_s2b2=rows;_portrait_dynamic_s2b2=true
    if OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")=="1" or OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1":
        if not (gear_gate_s2b3a() or attack_gate_s2b3b() or missile_gate_s2b3c1() or special_gate_s2b3c2() or jam_gate_s2b3c3a()) or FileAccess.get_sha256(GEAR_CATALOG_S2B3A).to_upper()!=GEAR_SHA_S2B3A or not config.get("Fabaos") is Dictionary or not visuals.get("Fabaos") is Dictionary:return false
        var g: Variant=JSON.parse_string(FileAccess.get_file_as_string(GEAR_CATALOG_S2B3A))
        if not g is Dictionary or not g.get("gears") is Dictionary or not g.get("assets") is Dictionary:return false
        _gear_catalog_s2b3a=g;_gear_config_s2b3a=config["Fabaos"].duplicate(true);_gear_dynamic_s2b3a=true
    if not super.configure(report,config,visuals,fight_type):return false
    return true
func _texture(path: String) -> Texture2D:
    if _portrait_dynamic_s2b2 and (path.begins_with("Res/Cards/fight/") or path.begins_with("Res/Cards/Alats/")):
        if not portrait_gate_s2b2() or not portrait_asset_s2b2(path):return null
    return super._texture(path)
func dynamic_portrait_receipt_s2b2() -> Dictionary:
    return _portrait_rows_s2b2.duplicate(true) if _portrait_dynamic_s2b2 else {}

# S2B3A: catalog-driven gear validation, enabled only for explicit shield preview.
const GEAR_CATALOG_S2B3A="res://legacy_ui/original_brain/s2b3a_gear_catalog.json"
const GEAR_SHA_S2B3A="EFC81BFF2E8794B6DABF13D17CDA7D7A71981045C956BC31ACC0903205A5E4F5"
var _gear_dynamic_s2b3a: bool=false
var _gear_catalog_s2b3a: Dictionary={}
var _gear_config_s2b3a: Dictionary={}
var _gear_receipts_s2b3a: Dictionary={}
func gear_gate_s2b3a() -> bool:
    return portrait_gate_s2b2() and OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2R1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2R2A_EXPLICIT_TEST")=="1"
func gear_route_s2b3a(gear: int,key: String,config: Dictionary,view: Dictionary) -> bool:
    if not _gear_dynamic_s2b3a:return false
    var family: String=""
    if gear_gate_s2b3a() and SHIELD_ROUTES_R1.has(key):family="shield"
    elif (attack_gate_s2b3b() or missile_gate_s2b3c1()) and key.begins_with("3/") and DAMAGE_ROUTES_M.has(key):family="attack"
    elif missile_gate_s2b3c1() and key in ["10/1","10/2"]:family="break"
    elif special_gate_s2b3c2() and key in ["10/3","10/4"]:family="break"
    elif special_gate_s2b3c2() and key in ["11/1","11/2","11/3","11/4"]:family="stun"
    elif jam_gate_s2b3c3a() and key in ["71/2","71/3","71/4"]:family="silence"
    elif jam1_gate_s2b3c3b() and key=="71/1":family="silence"
    if family.is_empty():return false
    var id: String=str(gear)
    var expected: Dictionary=_gear_catalog_s2b3a.get("gears",{}).get(id,{})
    if expected.is_empty() or expected["skill"]!=family or not expected["routes"].has(key) or not portrait_integer_s2b2(config.get(id)) or int(config[id])!=int(expected["att_type"]):return false
    var visual: Dictionary=view.get(id,{})
    for f in ["att_type","c_icon","skill","name","color"]:
        if not visual.has(f) or visual[f]!=expected[f]:return false
    var asset: String="legacy_res/Fabaos/MiniFabaos/"+str(expected["c_icon"])+".png"
    var hashes: Dictionary=_gear_catalog_s2b3a["assets"]
    return hashes.has(asset) and FileAccess.get_sha256("res://"+asset).to_upper()==str(hashes[asset]) and ResourceLoader.exists("res://"+asset)
func dynamic_gear_receipt_s2b3a() -> Dictionary:
    return _gear_receipts_s2b3a.duplicate(true)

# S2B3B: only type-3 attack, no second consumer; gear queue is read before attachment.
var _attack_receipts_s2b3b: Dictionary={}
var _attack_portraits_s2b3b: Dictionary={}
func attack_gate_s2b3b() -> bool:
    return portrait_gate_s2b2() and OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2M_EXPLICIT_TEST")=="1"
func admit_attack_s2b3b(s: Dictionary,ticket: int) -> bool:
    if not (attack_gate_s2b3b() or missile_gate_s2b3c1()) or not scope_i() or s["mode"]!="CLOCK" or s["settlement_authorized"]:return false
    var a: Dictionary=s["clock"]["runtime"]["active"]["action"]
    var route: Dictionary=s["clock"]["active"]["route"]
    var typ: int=int(a["m_action_type"])
    var key: String=str(typ)+"/"+str(int(route["variant"]))
    if not (typ==3 or (typ==10 and missile_gate_s2b3c1() and _missile_visual_o3)) or not DAMAGE_ROUTES_M.has(key) or DAMAGE_ROUTES_M[key]!=route["cast"]:return false
    var caster: String=str(int(a["m_fighter_pos"]))
    var row: Dictionary=_row_b(caster);var idx: int=int(row.get("index",0))
    var queue: Array=row.get("data",{}).get("m_fabaos",[])
    if idx<1 or idx>queue.size():return false
    var gear: int=int(queue[idx-1].get("m_fabao_id",0))
    if not gear_route_s2b3a(gear,key,_gear_config_s2b3a,_visuals.get("Fabaos",{})):return false
    var proof: Dictionary={"gear":gear,"route":key,"caster":int(caster),"index":idx}
    if _attack_receipts_s2b3b.has(str(ticket)):return false
    _attack_receipts_s2b3b[str(ticket)]=proof
    return true
func attack_receipt_s2b3b() -> Dictionary:
    return {"gear":_attack_receipts_s2b3b.duplicate(true),"portraits":_attack_portraits_s2b3b.duplicate(true)}

# S2B3C1: explicit CLOCK missile plus attack, no observed receiver routes.
func missile_gate_s2b3c1() -> bool:
    return portrait_gate_s2b2() and OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")!="1" and (OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")!="1" or mixed_gate_s3b1() or mixed_gate_s3b2() or mixed_gate_s3b3a() or mixed_gate_s3b3b()) and OS.get_environment("JN_O13_T8L7E2O3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2M_EXPLICIT_TEST")=="1"

# S2B3C2: observed special routes, reuse F2 art and L/P clocks unchanged.
var _special_gear_s2b3c2: Dictionary={}
func special_gate_s2b3c2() -> bool:
    return portrait_gate_s2b2() and OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")=="1" and ( (OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")!="1") or mixed_gate_s3b2() or mixed_gate_s3b3a() or mixed_gate_s3b3b()) and OS.get_environment("JN_O13_T8L7E2L_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7D2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")=="1"
func admit_special_s2b3c2(s: Dictionary,ticket: int) -> bool:
    if not special_gate_s2b3c2() or not scope_i() or s["mode"]!="OBSERVED" or s["settlement_authorized"] or not _gear_dynamic_s2b3a:return false
    var a: Dictionary=s["clock"]["runtime"]["active"]["action"]
    var route: Dictionary=s["clock"]["active"]["route"]
    var key: String=str(int(a["m_action_type"]))+"/"+str(int(route["variant"]))
    if key not in ["10/3","10/4","11/1","11/2","11/3","11/4"] or not ART_F2["routes"].has(key) or ART_F2["routes"][key]["route"]["cast"]!=route["cast"]:return false
    var caster: String=str(int(a["m_fighter_pos"]));var row: Dictionary=_row_b(caster);var idx: int=int(row.get("index",0))
    var queue: Array=row.get("data",{}).get("m_fabaos",[])
    if idx<1 or idx>queue.size() or _special_gear_s2b3c2.has(str(ticket)):return false
    var gear: int=int(queue[idx-1].get("m_fabao_id",0))
    if not gear_route_s2b3a(gear,key,_gear_config_s2b3a,_visuals.get("Fabaos",{})):return false
    _special_gear_s2b3c2[str(ticket)]={"gear":gear,"route":key,"caster":int(caster),"index":idx}
    return true
func special_gear_receipt_s2b3c2() -> Dictionary:
    return _special_gear_s2b3c2.duplicate(true)

# S2B3C3A: dynamic variant 2-4 only. Variant 1 legacy composition remains gated.
var _jam_gear_s2b3c3a: Dictionary={}
func jam_gate_s2b3c3a() -> bool:
    return portrait_gate_s2b2() and OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2Q2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2Q3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2Q4A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2Q4B_EXPLICIT_TEST")=="1" and ((OS.get_environment("JN_O13_T8L7E2S2B3A_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2S2B3B_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST")!="1" and OS.get_environment("JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST")!="1") or mixed_gate_s3b3a() or mixed_gate_s3b3b())
func admit_jam_s2b3c3a(s: Dictionary,ticket: int) -> bool:
    if not jam_gate_s2b3c3a() or not scope_i() or s["mode"]!="OBSERVED" or s["settlement_authorized"] or not _gear_dynamic_s2b3a:return false
    var a: Dictionary=s["clock"]["runtime"]["active"]["action"]
    var route: Dictionary=s["clock"]["active"]["route"]
    var variant: String=str(int(route["variant"]))
    if int(a["m_action_type"])!=71:return false
    if variant=="1":
        if not jam1_gate_s2b3c3b() or not str(route["cast"]).ends_with("/TLJamming_1"):return false
    elif not JammingVariantQ2.ROUTES_Q2.has(variant) or JammingVariantQ2.ROUTES_Q2[variant]["cast"]!=route["cast"]:return false
    var key: String="71/"+variant
    var caster: String=str(int(a["m_fighter_pos"]));var row: Dictionary=_row_b(caster);var idx: int=int(row.get("index",0))
    var queue: Array=row.get("data",{}).get("m_fabaos",[])
    if idx<1 or idx>queue.size() or _jam_gear_s2b3c3a.has(str(ticket)):return false
    var gear: int=int(queue[idx-1].get("m_fabao_id",0))
    if not gear_route_s2b3a(gear,key,_gear_config_s2b3a,_visuals.get("Fabaos",{})):return false
    _jam_gear_s2b3c3a[str(ticket)]={"gear":gear,"route":key,"caster":int(caster),"index":idx}
    return true
func jam_gear_authorized_s2b3c3a(ticket: int,gear: int,variant: String) -> bool:
    var proof: Dictionary=_jam_gear_s2b3c3a.get(str(ticket),{})
    return jam_gate_s2b3c3a() and scope_i() and not proof.is_empty() and int(proof["gear"])==gear and proof["route"]=="71/"+variant and gear_route_s2b3a(gear,"71/"+variant,_gear_config_s2b3a,_visuals.get("Fabaos",{}))
func jam_gear_receipt_s2b3c3a() -> Dictionary:
    return _jam_gear_s2b3c3a.duplicate(true)

# S2B3C3B: variant-1 uses the existing detached-tail clock; no new consumer.
func jam1_gate_s2b3c3b() -> bool:
    return jam_gate_s2b3c3a() and OS.get_environment("JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2J_EXPLICIT_TEST")=="1"
func jam1_gear_authorized_s2b3c3b(ticket: int,gear: int) -> bool:
    return jam1_gate_s2b3c3b() and jam_gear_authorized_s2b3c3a(ticket,gear,"1")

# S4C1: declarative profile predicates. Keep existing identity, write and route fences.
const S4C1_MIXED_COMMON = {"required": ["JN_O13_T8L7E2S2B3C1_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2R2B_EXPLICIT_TEST","JN_O13_T8L7E2S2B3B_EXPLICIT_TEST"]}
const S4C1_MIXED_ADVANCED = {"required": ["JN_O13_T8L7D2_EXPLICIT_TEST","JN_O13_T8L7E2L_EXPLICIT_TEST","JN_O13_T8L7E2M_EXPLICIT_TEST","JN_O13_T8L7E2O1_EXPLICIT_TEST","JN_O13_T8L7E2O2_EXPLICIT_TEST","JN_O13_T8L7E2O3_EXPLICIT_TEST","JN_O13_T8L7E2P_EXPLICIT_TEST","JN_O13_T8L7E2R1_EXPLICIT_TEST","JN_O13_T8L7E2R2A_EXPLICIT_TEST","JN_O13_T8L7E2S2B2_EXPLICIT_TEST","JN_O13_T8L7E2S2B3A_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2N_EXPLICIT_TEST","JN_O13_T8L7E2O_EXPLICIT_TEST","JN_O13_T8L7E2R3_EXPLICIT_TEST","JN_O13_T8L7E2S3B1_EXPLICIT_TEST"]}
const S4C1_MIXED_PROFILES = {"S3B1": {"required": ["JN_O13_T8L7E2S3B1_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2S2B3C2_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST"]},"S3B2": {"required": ["JN_O13_T8L7E2S3B2_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2J_EXPLICIT_TEST","JN_O13_T8L7E2Q2_EXPLICIT_TEST","JN_O13_T8L7E2Q3_EXPLICIT_TEST","JN_O13_T8L7E2Q4A_EXPLICIT_TEST","JN_O13_T8L7E2Q4B_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST"]},"S3B3A": {"required": ["JN_O13_T8L7E2Q1_EXPLICIT_TEST","JN_O13_T8L7E2Q2_EXPLICIT_TEST","JN_O13_T8L7E2Q3_EXPLICIT_TEST","JN_O13_T8L7E2Q4A_EXPLICIT_TEST","JN_O13_T8L7E2Q4B_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST","JN_O13_T8L7E2S3B3A_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2J_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST","JN_O13_T8L7E2S3B2_EXPLICIT_TEST"]},"S3B3B": {"required": ["JN_O13_T8L7E2J_EXPLICIT_TEST","JN_O13_T8L7E2Q1_EXPLICIT_TEST","JN_O13_T8L7E2Q2_EXPLICIT_TEST","JN_O13_T8L7E2Q3_EXPLICIT_TEST","JN_O13_T8L7E2Q4A_EXPLICIT_TEST","JN_O13_T8L7E2Q4B_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST","JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST","JN_O13_T8L7E2S3B3B_EXPLICIT_TEST"],"forbidden": ["JN_O13_T8L7E2S3B2_EXPLICIT_TEST","JN_O13_T8L7E2S3B3A_EXPLICIT_TEST"]}}
static func _s4c1_flags_match(rule: Dictionary) -> bool:
    for k in rule["required"]:
        if OS.get_environment(str(k))!="1":return false
    for k in rule["forbidden"]:
        if OS.get_environment(str(k))=="1":return false
    return true
static func mixed_profile_match_s4c1(profile: String) -> bool:
    if not S4C1_MIXED_PROFILES.has(profile):return false
    if not _s4c1_flags_match(S4C1_MIXED_COMMON):return false
    if profile!="S3B1" and not _s4c1_flags_match(S4C1_MIXED_ADVANCED):return false
    return _s4c1_flags_match(S4C1_MIXED_PROFILES[profile])

# S3B1: only explicitly detached shield + CLOCK attack/missile profile.
func mixed_gate_s3b1() -> bool:
    return portrait_gate_s2b2() and gear_gate_s2b3a() and mixed_profile_match_s4c1("S3B1")

# S3B2: explicit shield + CLOCK + observed special profile, never player admission.
func mixed_gate_s3b2() -> bool:
    return portrait_gate_s2b2() and mixed_profile_match_s4c1("S3B2")

# S3B3A: explicit variant 2-4 mixed profile, no player/settlement or detached chaff admission.
func mixed_gate_s3b3a() -> bool:
    return portrait_gate_s2b2() and mixed_profile_match_s4c1("S3B3A")

# S3B3B: explicit mixed detached chaff profile; original composition geometry is held.
func mixed_gate_s3b3b() -> bool:
    return portrait_gate_s2b2() and mixed_profile_match_s4c1("S3B3B")
