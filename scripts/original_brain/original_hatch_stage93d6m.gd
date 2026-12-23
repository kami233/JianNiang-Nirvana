extends Control
# Source: UIPeiYang.xml/Lua, UIFuHuaSelect.xml/Lua and UISimpleItemBase.
# Historical private account only. No local receipt generator or real transport.
signal close_requested
signal request_issued(intent: Dictionary)
const ROOTS={148101001:648101001,148101002:648101002,148201001:648201001,148201002:648201002,148301001:648301001,148301002:648301002}
const CORE_NAMES={648101001:"灼热核心",648101002:"疾风核心",648201001:"白银核心",648201002:"紫电核心",648301001:"闪光核心",648301002:"绀碧核心"}
const MONSTERS={148101001:"大厉害阿撒托",148101002:"大厉害诺登斯",148201001:"大厉害索托斯",148201002:"大厉害克苏鲁",148301001:"大厉害尼古拉",148301002:"大厉害奈亚拉"}
const UI="UIPlay/"
const PY="UIPlay/PeiYang/"
# D6N cultivation is a sibling tab on the same page, not a new account.
const MaterialPicker93 = preload("res://scripts/original_brain/original_cultivation_material_picker_stage93d6o.gd")
const PhaseBubble93 = preload("res://scripts/original_brain/original_cultivation_phase_bubble_stage93d6s.gd")
var phase_bubble93: Control
var result93: Control
var result_error93: String=""
var result_witness93: Dictionary={}
var result_fade93: Tween
var result_spin93: Tween
var q2_confirm93: Control
var q2_confirmation93: Dictionary={}
var material_iid93: int=0
var material_gen93: int=-1
var material_token93: String=""
var material_picker93: Control
var cultivation93: bool=false
var card_iid93: int=0
var class93: int=1
var cultivation_report93: Dictionary={}
var owner93: RefCounted
var now93: int=0
var selected93: int=0
var pending93: Dictionary={}
var projection93: Dictionary={}
var missing93: Array[String]=[]
var body93: Control
var selector93: Control
var font93: Font
var bm93: Font
func bind_hatch(account: RefCounted,server_now: int) -> bool:
    if account==null or OS.get_environment("JN_O13_STAGE93D6M_EXPLICIT_TEST")!="1" or server_now<=0: return false
    var h: Dictionary=account.call("account_view")
    if h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14 or int(h.get("generation",0))<160 or int(h.get("generation",0))>=256: return false
    owner93=account;now93=server_now;name="UIPeiYang";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    font93=load("res://legacy_res/UIFont/fzzy.ttf") as Font
    bm93=load("res://legacy_res/UIFont/a11g2/30haohan.fnt") as Font
    if font93==null or bm93==null: return false
    rebuild93();return missing93.is_empty() and projection93.get("phase") in ["IDLE","INCUBATING","READY"]
func tex93(rel: String) -> Texture2D:
    var p: String="res://legacy_res/"+rel
    if not ResourceLoader.exists(p):
        missing93.append(rel);return null
    return load(p) as Texture2D
func group93(parent: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var c:=Control.new();c.name=id;c.position=xy;c.size=wh;c.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(c);return c
func sprite93(parent: Control,id: String,rel: String,center: Vector2) -> TextureRect:
    var n:=TextureRect.new();n.name=id;n.texture=tex93(rel);n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null: n.size=n.texture.get_size();n.position=center-n.size*0.5
    parent.add_child(n);return n
func label93(parent: Control,id: String,text_value: String,xy: Vector2,wh: Vector2,fs: int,color_value: String,centered: bool=false,bitmap: bool=false) -> Label:
    var n:=Label.new();n.name=id;n.text=text_value;n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",bm93 if bitmap else font93);n.add_theme_font_size_override("font_size",fs);n.add_theme_color_override("font_color",Color(color_value))
    n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT;n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    parent.add_child(n);return n
func button93(parent: Control,id: String,normal: String,active: String,disabled_rel: String,center: Vector2,wh: Vector2,action: Callable) -> TextureButton:
    var b:=TextureButton.new();b.name=id;b.texture_normal=tex93(normal);b.texture_pressed=tex93(active);b.texture_disabled=tex93(disabled_rel);b.ignore_texture_size=true;b.stretch_mode=TextureButton.STRETCH_SCALE;b.position=center-wh*0.5;b.size=wh
    b.pressed.connect(action);parent.add_child(b);return b
func solid_button93(parent: Control,id: String,t: String,center: Vector2,action: Callable) -> TextureButton:
    var b:=button93(parent,id,UI+"btn-1-nor.png",UI+"btn-1-sel.png",UI+"btn-1-dis.png",center,Vector2(174,68),action)
    label93(b,"idText",t,Vector2.ZERO,b.size,30,"FFFFFF",true,true);return b
func hit93(parent: Control,id: String,center: Vector2,wh: Vector2,action: Callable) -> TextureButton:
    var b:=button93(parent,id,UI+"1px.png",UI+"1px.png",UI+"1px.png",center,wh,action);b.focus_mode=Control.FOCUS_NONE;return b
func retire93(c: Control) -> void:
    if is_instance_valid(c):
        c.hide();remove_child(c);c.queue_free()
func head93() -> Dictionary: return owner93.call("account_view")
func quote93(code: int,packet: Dictionary) -> Dictionary:
    var h: Dictionary=head93();var g: int=int(h["generation"]);var token: String=str(h["token"])
    if code==2001: return owner93.call("hatch93_e_quote",packet,g,token)
    if code==2002: return owner93.call("hatch93_g_quote",packet,now93,g,token)
    if code==2003: return owner93.call("hatch93_f_quote",packet,now93,g,token)
    if code in [2004,1164] and cultivation93 and cultivation_enabled93(): return owner93.call("magic93_j_quote",code,packet,g,token)
    return {}
func submit93(code: int,packet: Dictionary,confirmed: bool=false) -> void:
    if is_instance_valid(result93): return
    if is_instance_valid(material_picker93) or is_instance_valid(q2_confirm93): return
    if code==1164:
        var c: Dictionary=c93_card(card_iid93);var spec: Dictionary=C93_RECIPES.get(str(int(c.get("m_card_id",0))),{})
        if c.is_empty() or packet!=c93_packet(c,spec): return
    if not pending93.is_empty() or quote93(code,packet).is_empty(): return
    if code==1164 and not packet["m_forms"].is_empty() and not confirmed:
        q2_show93(packet);return
    var h: Dictionary=head93();var g: int=int(h["generation"]);var token: String=str(h["token"]);var intent: Dictionary={}
    if code==2001: intent=owner93.call("hatch93_e_issue",packet,g,token)
    elif code==2002: intent=owner93.call("hatch93_g_issue",packet,now93,g,token)
    elif code==2003: intent=owner93.call("hatch93_f_issue",packet,now93,g,token)
    elif code in [2004,1164] and cultivation93 and cultivation_enabled93(): intent=owner93.call("magic93_j_issue",code,packet,g,token,confirmed)
    if intent.is_empty(): return
    pending93=intent.duplicate(true);close_selector93();rebuild93();request_issued.emit(pending93.duplicate(true))
func accept_hatch93(ticket: String,code: int,dest: int,response_code: int,result: Variant) -> Dictionary:
    if pending93.is_empty() or ticket!=pending93.get("ticket") or code!=int(pending93.get("request_code",0)) or dest!=122: return {"ok":false,"reason":"93D6M_CORRELATION"}
    var old_result_card: Dictionary={}
    var result_packet: Dictionary={}
    if code==1164 and OS.get_environment("JN_O13_STAGE93D6R_EXPLICIT_TEST")=="1":
        result_packet=pending93.get("packet",{}).duplicate(true)
        old_result_card=c93_card(int(result_packet.get("m_main_card_inst_id",0))).duplicate(true)
    var r: Dictionary={}
    if code==2001: r=owner93.call("hatch93_e_accept",ticket,code,dest,response_code,result)
    elif code==2002: r=owner93.call("hatch93_g_accept",ticket,code,dest,response_code,result)
    elif code==2003: r=owner93.call("hatch93_f_accept",ticket,code,dest,response_code,result)
    elif code in [2004,1164] and cultivation93 and cultivation_enabled93(): r=owner93.call("magic93_j_accept",ticket,code,dest,response_code,result)
    if r.get("published",false) or str(r.get("reason","")).ends_with("REMOTE_NG") or str(r.get("reason","")).begins_with("93D6Q2_TERMINAL_"):
        pending93.clear();selected93=0;c93_clear_material();rebuild93()
        if r.get("published",false) and code==1164 and not old_result_card.is_empty() and OS.get_environment("JN_O13_STAGE93D6S_EXPLICIT_TEST")=="1":
            s93_phase_response(old_result_card,result_packet)
        if r.get("published",false) and code==1164 and not old_result_card.is_empty() and int(old_result_card["m_card_inst_id"])!=1:
            r93_show(old_result_card,result_packet)
    return r
func set_test_time93(t: int) -> bool:
    if t<now93 or not pending93.is_empty() or OS.get_environment("JN_O13_STAGE93D6M_EXPLICIT_TEST")!="1": return false
    now93=t;rebuild93();return true
func change93(delta: int) -> void:
    if not pending93.is_empty() or projection93.get("phase")!="INCUBATING" or int(projection93.get("used",0))!=0: return
    selected93=clampi(selected93+delta,0,mini(6,int(projection93.get("stock",0))));rebuild93()
func noop93() -> void: return
func close93() -> void:
    if is_instance_valid(result93): return
    if is_instance_valid(q2_confirm93): q2_cancel93();return
    if pending93.is_empty() and not is_instance_valid(material_picker93): close_requested.emit()
func close_selector93() -> void:
    retire93(selector93);selector93=null
    retire93(material_picker93);material_picker93=null
func frame93(parent: Control,id: String,icon: String,center: Vector2) -> void:
    sprite93(parent,id+"Back",UI+"110x110card.png",center)
    sprite93(parent,id+"Ground",UI+"bj-purple.png",center)
    sprite93(parent,id+"Icon",icon,center)
    sprite93(parent,id+"Color","UIIcon/iconKuang/prop-purple.png",center)
func select93(target: int) -> void:
    submit93(2001,{"m_target_item_id":target,"m_soul_quantity":3})
func selector_quantity93(row: Control,have: int,need: int) -> void:
    # UIFuHuaSelectCell: Right(-200,40), Right(-80,40), anchors 0/1/0.
    var caption:=label93(row,"idQuantityCaption","数量:",Vector2(440,8),Vector2(120,32),25,"FFFDF5")
    var owned:=label93(row,"idHasNum",str(have),Vector2(440,8),Vector2(120,32),25,"FFD15F" if have>=need else "FF3636")
    owned.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    owned.size=Vector2(maxf(1.0,owned.get_combined_minimum_size().x),32)
    owned.position=Vector2(560-owned.size.x,24-owned.size.y*0.5)
    var needed:=label93(row,"idNeedNum","/"+str(need),Vector2(560,8),Vector2(80,32),25,"FFD15F")
    caption.position.y=24-caption.size.y*0.5
    needed.position.y=24-needed.size.y*0.5
func selector_open93() -> void:
    if not pending93.is_empty() or projection93.get("phase")!="IDLE" or is_instance_valid(selector93): return
    selector93=group93(self,"UIFuHuaSelect",Vector2.ZERO,size);selector93.z_index=150;selector93.mouse_filter=Control.MOUSE_FILTER_STOP
    var dim:=ColorRect.new();dim.color=Color(0,0,0,0.5);dim.size=size;dim.mouse_filter=Control.MOUSE_FILTER_STOP;selector93.add_child(dim)
    var panel:=group93(selector93,"SelectorPanel",Vector2(0,147),Vector2(640,908));panel.mouse_filter=Control.MOUSE_FILTER_STOP
    var bg:=NinePatchRect.new();bg.name="idMidSprite";bg.texture=tex93(UI+"beijing-mid.png");bg.size=panel.size;bg.patch_margin_left=41;bg.patch_margin_right=41;bg.patch_margin_top=36;bg.patch_margin_bottom=36;bg.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(bg)
    sprite93(panel,"idTitleSprite",UI+"beijing-title.png",Vector2(320,-30));sprite93(panel,"Header","UIDec/zs_diaojia.png",Vector2(320,12))
    label93(panel,"idMainTitle","选择孵化对象",Vector2(125,-55),Vector2(400,55),30,"FFFFFF",true,true)
    button93(panel,"idBackSelf",UI+"btn-back.png",UI+"btn-back.png",UI+"btn-back.png",Vector2(55,-30),Vector2(65,72),close_selector93)
    var stock: Dictionary=head93()["state"]["resources"]["items"];var row_index: int=0
    for key in ROOTS:
        var core: int=ROOTS[key];var have: int=int(stock.get(str(core),0))
        if have<=0: continue
        var row:=group93(panel,"Core_"+str(core),Vector2(0,20+row_index*128),Vector2(640,128));row_index+=1
        sprite93(row,"idBack","UICellBack/cellBack_Style2_nor.png",Vector2(320,64));frame93(row,"idSprite","Items/MiniItems/"+str(core)+".png",Vector2(92,63))
        label93(row,"idName",CORE_NAMES[core],Vector2(155,8),Vector2(300,32),25,"FFFDF5")
        var desc:=label93(row,"idDesc","远征舰队带来的不明物品，有舰队在绝海救赎中也发现过。",Vector2(155,36),Vector2(320,72),20,"FFFDF5");desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
        selector_quantity93(row,have,3)
        var target: int=int(key);var click:=hit93(row,"idCoreSelect",Vector2(320,64),row.size,select93.bind(target));click.disabled=have<3 or quote93(2001,{"m_target_item_id":target,"m_soul_quantity":3}).is_empty()
func rebuild93() -> void:
    retire93(body93);missing93.clear();body93=group93(self,"OriginalLayer",Vector2.ZERO,size)
    if cultivation93:
        rebuild_cultivation93();return
    var h: Dictionary=head93();var state: Dictionary=h["state"];var hatch: Dictionary=state["packet_context"]["m_hatch_info"];var target: int=int(hatch["m_target_item_id"]);var used: int=int(hatch["m_quantity"]);var start: int=int(hatch["m_begin_time"]);var stock: int=int(state["resources"]["items"].get("6073",0))
    var phase: String="UNSUPPORTED";var rem: int=0
    if (target==0 and used==0 and start==0) or (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and not ROOTS.has(target)): phase="IDLE";target=0;used=0;start=0
    elif ROOTS.has(target) and start>0 and now93>=start and used>=0 and used<=6:
        rem=maxi(0,start+3600-now93);phase="READY" if rem==0 else "INCUBATING"
    if phase=="IDLE": selected93=0
    elif used>0: selected93=used
    else: selected93=clampi(selected93,0,mini(6,stock))
    projection93={"phase":phase,"remaining":rem,"used":used,"stock":stock,"selected":selected93,"percent":selected93*5,"generation":int(h["generation"])}
    sprite93(body93,"WaterBackground",PY+"peiyang_bj.png",Vector2(320,434))
    if phase in ["INCUBATING","READY"]: sprite93(body93,"idRoleImg","Items/MiniItems/i_"+str(ROOTS[target])+".png",Vector2(320,569))
    sprite93(body93,"Glass",PY+"peiyang_bl.png",Vector2(320,434))
    if phase=="IDLE":
        sprite93(body93,"SelectPrompt",PY+"peiyang_djfhdx.png",Vector2(320,414));var pick:=hit93(body93,"idSelectFuHuaBtn",Vector2(320,414),Vector2(410,419),selector_open93);pick.disabled=not pending93.is_empty()
    sprite93(body93,"Frame",PY+"peiyang_di.png",Vector2(320,569))
    # Transparent source hitbox must remain above the foreground frame.
    if phase=="IDLE":
        var pick_node: Control=body93.get_node("idSelectFuHuaBtn");body93.move_child(pick_node,-1)
    if phase in ["INCUBATING","READY"]:
        label93(body93,"idFHName",MONSTERS[target],Vector2(100,84),Vector2(440,42),25,"FAF8ED",true)
        var tip:=sprite93(body93,"idShuoMingSprite",UI+"FormMain/jiban_BG.png",Vector2(320,671))
        var msg:=label93(body93,"idShuoMingSM","特别温馨的提示:\n孵化中使用变异道具【漆黑碎片】将有一定几率直接孵化出海魔姬，使用道具数量越多，变异的几率越大。",Vector2(50,tip.position.y+21),Vector2(540,80),20,"FFFDF5");msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
        # Original Lua uses %M:%S; retain positive-time 3600 => 00:00.
        if phase=="READY": label93(body93,"idFH","孵化成功",Vector2(270,731),Vector2(220,36),25,"FFFDF5")
        else:
            label93(body93,"idFHTime","%02d:%02d" % [floori(rem/60.0)%60,rem%60],Vector2(145,731),Vector2(117,36),25,"5FFF5A")
            label93(body93,"idFH","后孵化成功",Vector2(270,731),Vector2(225,36),25,"FFFDF5")
        frame93(body93,"idBianYiItem","Items/MiniItems/6073.png",Vector2(120,829));label93(body93,"idBianYiItemNum",str(stock),Vector2(137,844),Vector2(50,38),24,"FFFFFF")
        label93(body93,"idDJName","漆黑碎片",Vector2(190,785),Vector2(260,36),25,"FFFDF5",true)
        sprite93(body93,"MutationCounter",UI+"Market/buycount-num.png",Vector2(320,841));label93(body93,"idBianYiItemUseNum",str(selected93),Vector2(274,819),Vector2(92,44),30,"FFFDF5",true)
        var can_change: bool=phase=="INCUBATING" and used==0 and pending93.is_empty()
        var plus:=button93(body93,"idJiaBtn",UI+"Market/buycount_btn_jia_nor.png",UI+"Market/buycount_btn_jia_sel.png",UI+"Market/buycount_btn_jia_hui.png",Vector2(400,841),Vector2(47,47),change93.bind(1));plus.disabled=not can_change or selected93>=mini(6,stock)
        var minus:=button93(body93,"idJianBtn",UI+"Market/buycount_btn_jian_nor.png",UI+"Market/buycount_btn_jian_sel.png",UI+"Market/buycount_btn_jian_hui.png",Vector2(240,841),Vector2(47,47),change93.bind(-1));minus.disabled=not can_change or selected93<=0
        if used==0: label93(body93,"idBianYiGaiLv","变异概率:"+str(selected93*5)+"%",Vector2(450,823),Vector2(185,36),20,"5FFF5A")
        if phase=="READY":
            var claim_packet: Dictionary={"m_target_item_id":target};var claim:=solid_button93(body93,"idGet","领 取",Vector2(320,937),submit93.bind(2003,claim_packet));claim.disabled=not pending93.is_empty() or quote93(2003,claim_packet).is_empty()
        elif used==0:
            var use_packet: Dictionary={"m_item_id":6073,"m_quantity":selected93};var use_button:=solid_button93(body93,"idUse","使 用",Vector2(320,937),submit93.bind(2002,use_packet));use_button.disabled=not pending93.is_empty() or quote93(2002,use_packet).is_empty()
    var left:=sprite93(body93,"idLeftUpSpr",UI+"FormMain/FormMain_chilun.png",Vector2(45.5,55.5));left.flip_h=true;left.z_index=111
    var right:=sprite93(body93,"RightGear",UI+"FormMain/FormMain_chilun.png",Vector2(575.5,55.5));right.z_index=111
    sprite93(body93,"idSelectUp",UI+"FormMain/FormMain_up.png",Vector2(320,15.5))
    var back:=button93(body93,"idNewClose",UI+"btn-back.png",UI+"btn-back.png",UI+"btn-back.png",Vector2(40,40),Vector2(65,72),close93);back.z_index=112;back.disabled=not pending93.is_empty()
    var tab1:=button93(body93,"idPage1",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_sel.png",Vector2(240,74),Vector2(116,155),noop93);tab1.z_index=111;sprite93(tab1,"idPutongTxt",PY+"py_fh.png",Vector2(58.5,46))
    var tab2:=button93(body93,"idPage2",UI+"Lib/kuang_nor.png",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_nor.png",Vector2(400,74),Vector2(116,155),switch_cultivation93.bind(true));tab2.z_index=111;tab2.disabled=not cultivation_enabled93();sprite93(tab2,"idPutongTxt",PY+"py_py.png",Vector2(58.5,46))
func hatch_report93() -> Dictionary:
    return {"projection":projection93.duplicate(true),"pending":pending93.duplicate(true),"missing":missing93.duplicate()}

const C93_CARDS={"155102003":{"name":"列克星敦号","c_icon":"155102003","color":"orange","level_max":60,"hp":3707,"hp_grow":185,"att":1868,"att_grow":89,"def":924,"def_grow":57},"148101002":{"name":"大厉害诺登斯","c_icon":"148101002","color":"purple","level_max":5,"hp":900,"hp_grow":90,"att":900,"att_grow":180,"def":90,"def_grow":16},"148101101":{"name":"大厉害阿撒托+1","c_icon":"148101001","color":"purple","level_max":10,"hp":7425,"hp_grow":348,"att":1980,"att_grow":20,"def":99,"def_grow":7},"158203102":{"name":"魔改-NEO·莫恩号+1","c_icon":"158203002","color":"orange","level_max":50,"hp":25830,"hp_grow":1292,"att":8610,"att_grow":222,"def":1084,"def_grow":35},"158603108":{"name":"魔改-欧根亲王号+1","c_icon":"158603008","color":"orange","level_max":50,"hp":4308,"hp_grow":432,"att":3877,"att_grow":778,"def":475,"def_grow":119},"158503601":{"name":"魔改-广乙号+6","c_icon":"158503001","color":"orange","level_max":60,"hp":13631,"hp_grow":1368,"att":13631,"att_grow":2733,"def":1368,"def_grow":250},"158503101":{"name":"魔改-广乙号+1","c_icon":"158503001","color":"orange","level_max":50,"hp":4308,"hp_grow":432,"att":4308,"att_grow":864,"def":432,"def_grow":79},"158403002":{"name":"魔改-雪风号","c_icon":"158403002","color":"orange","level_max":45,"hp":7175,"hp_grow":360,"att":3590,"att_grow":1077,"def":545,"def_grow":144},"158201003":{"name":"海魔姬贝希摩斯","c_icon":"158201003","color":"orange","level_max":25,"hp":12130,"hp_grow":569,"att":3953,"att_grow":40,"def":180,"def_grow":14},"158303201":{"name":"魔改-伊401号+2","c_icon":"158303001","color":"orange","level_max":55,"hp":12917,"hp_grow":656,"att":10332,"att_grow":1037,"def":1301,"def_grow":208},"156502008":{"name":"欧根亲王号","c_icon":"156502008","color":"orange","level_max":60,"hp":4494,"hp_grow":204,"att":2264,"att_grow":110,"def":1121,"def_grow":85},"158301101":{"name":"海魔姬许德拉+1","c_icon":"158301001","color":"orange","level_max":30,"hp":14826,"hp_grow":695,"att":3953,"att_grow":40,"def":198,"def_grow":15},"158201203":{"name":"海魔姬贝希摩斯+2","c_icon":"158201003","color":"orange","level_max":35,"hp":14678,"hp_grow":689,"att":4783,"att_grow":48,"def":218,"def_grow":17},"148301201":{"name":"大厉害尼古拉+2","c_icon":"148301001","color":"purple","level_max":15,"hp":6534,"hp_grow":327,"att":2178,"att_grow":56,"def":274,"def_grow":8},"158503501":{"name":"魔改-广乙号+5","c_icon":"158503001","color":"orange","level_max":60,"hp":10485,"hp_grow":1052,"att":10485,"att_grow":2102,"def":1052,"def_grow":192},"158101302":{"name":"海魔姬戈耳贡+3","c_icon":"158101002","color":"orange","level_max":40,"hp":2393,"hp_grow":240,"att":2393,"att_grow":480,"def":240,"def_grow":44},"158403503":{"name":"魔改-岛风号+5","c_icon":"158403003","color":"orange","level_max":60,"hp":20952,"hp_grow":1052,"att":9437,"att_grow":2829,"def":1752,"def_grow":635},"148101302":{"name":"大厉害诺登斯+3","c_icon":"148101002","color":"purple","level_max":20,"hp":1198,"hp_grow":120,"att":1198,"att_grow":240,"def":120,"def_grow":22},"158301001":{"name":"海魔姬许德拉","c_icon":"158301001","color":"orange","level_max":25,"hp":13478,"hp_grow":632,"att":3594,"att_grow":36,"def":180,"def_grow":14},"158503405":{"name":"魔改-平海号+4","c_icon":"158503005","color":"orange","level_max":60,"hp":7259,"hp_grow":728,"att":8872,"att_grow":1779,"def":809,"def_grow":148},"158103503":{"name":"魔改-提康德罗加号+5","c_icon":"158103003","color":"orange","level_max":60,"hp":78585,"hp_grow":3689,"att":20952,"att_grow":209,"def":1052,"def_grow":85},"156502005":{"name":"平海号","c_icon":"156502005","color":"orange","level_max":60,"hp":570,"hp_grow":27,"att":288,"att_grow":13,"def":142,"def_grow":8},"158103103":{"name":"魔改-提康德罗加号+1","c_icon":"158103003","color":"orange","level_max":50,"hp":32292,"hp_grow":1516,"att":8610,"att_grow":86,"def":432,"def_grow":35},"158401302":{"name":"海魔姬岛风号+3","c_icon":"158401002","color":"orange","level_max":40,"hp":4783,"hp_grow":240,"att":2154,"att_grow":646,"def":399,"def_grow":144},"154402001":{"name":"Z1号","c_icon":"154402001","color":"orange","level_max":60,"hp":1597,"hp_grow":61,"att":537,"att_grow":25,"def":265,"def_grow":16},"148101301":{"name":"大厉害阿撒托+3","c_icon":"148101001","color":"purple","level_max":20,"hp":8985,"hp_grow":421,"att":2396,"att_grow":24,"def":120,"def_grow":9},"148301001":{"name":"大厉害尼古拉","c_icon":"148301001","color":"purple","level_max":5,"hp":5400,"hp_grow":270,"att":1800,"att_grow":46,"def":226,"def_grow":6},"158403402":{"name":"魔改-雪风号+4","c_icon":"158403002","color":"orange","level_max":60,"hp":16117,"hp_grow":809,"att":8065,"att_grow":2418,"def":1225,"def_grow":325},"158403602":{"name":"魔改-雪风号+6","c_icon":"158403002","color":"orange","level_max":60,"hp":27238,"hp_grow":1368,"att":13631,"att_grow":4086,"def":2071,"def_grow":550},"158603008":{"name":"魔改-欧根亲王号","c_icon":"158603008","color":"orange","level_max":45,"hp":3590,"hp_grow":360,"att":3231,"att_grow":648,"def":396,"def_grow":99},"158201302":{"name":"海魔姬斯库拉+3","c_icon":"158201002","color":"orange","level_max":40,"hp":5980,"hp_grow":304,"att":4783,"att_grow":480,"def":602,"def_grow":96},"158503201":{"name":"魔改-广乙号+2","c_icon":"158503001","color":"orange","level_max":55,"hp":5170,"hp_grow":518,"att":5170,"att_grow":1037,"def":518,"def_grow":95},"148301302":{"name":"大厉害奈亚拉+3","c_icon":"148301002","color":"purple","level_max":20,"hp":2995,"hp_grow":152,"att":2396,"att_grow":240,"def":301,"def_grow":48},"158301301":{"name":"海魔姬许德拉+3","c_icon":"158301001","color":"orange","level_max":40,"hp":17940,"hp_grow":842,"att":4783,"att_grow":48,"def":240,"def_grow":19},"148301002":{"name":"大厉害奈亚拉","c_icon":"148301002","color":"purple","level_max":5,"hp":2250,"hp_grow":114,"att":1800,"att_grow":180,"def":226,"def_grow":36},"158602208":{"name":"海魔姬欧根亲王号+2","c_icon":"158602008","color":"orange","level_max":35,"hp":2175,"hp_grow":218,"att":1958,"att_grow":392,"def":240,"def_grow":60},"155101002":{"name":"提康德罗加号","c_icon":"155101002","color":"orange","level_max":60,"hp":543,"hp_grow":26,"att":274,"att_grow":12,"def":135,"def_grow":8},"158303401":{"name":"魔改-伊401号+4","c_icon":"158303001","color":"orange","level_max":60,"hp":20150,"hp_grow":1023,"att":16117,"att_grow":1617,"def":2029,"def_grow":325},"148301101":{"name":"大厉害尼古拉+1","c_icon":"148301001","color":"purple","level_max":10,"hp":5940,"hp_grow":297,"att":1980,"att_grow":51,"def":249,"def_grow":7},"158101301":{"name":"海魔姬塞壬+3","c_icon":"158101001","color":"orange","level_max":40,"hp":4783,"hp_grow":240,"att":2393,"att_grow":718,"def":363,"def_grow":96},"158101201":{"name":"海魔姬塞壬+2","c_icon":"158101001","color":"orange","level_max":35,"hp":4348,"hp_grow":218,"att":2175,"att_grow":653,"def":330,"def_grow":87},"158403003":{"name":"魔改-岛风号","c_icon":"158403003","color":"orange","level_max":45,"hp":7175,"hp_grow":360,"att":3231,"att_grow":969,"def":600,"def_grow":216},"158403501":{"name":"魔改-Z1号+5","c_icon":"158403001","color":"orange","level_max":60,"hp":18857,"hp_grow":947,"att":11534,"att_grow":3457,"def":1593,"def_grow":423},"158101101":{"name":"海魔姬塞壬+1","c_icon":"158101001","color":"orange","level_max":30,"hp":3953,"hp_grow":198,"att":1977,"att_grow":594,"def":300,"def_grow":79},"153301002":{"name":"伊401号","c_icon":"153301002","color":"orange","level_max":60,"hp":1014,"hp_grow":49,"att":511,"att_grow":24,"def":252,"def_grow":15},"158101002":{"name":"海魔姬戈耳贡","c_icon":"158101002","color":"orange","level_max":25,"hp":1797,"hp_grow":180,"att":1797,"att_grow":360,"def":180,"def_grow":33},"158103002":{"name":"魔改-列克星敦号","c_icon":"158103002","color":"orange","level_max":45,"hp":26910,"hp_grow":1263,"att":7175,"att_grow":72,"def":360,"def_grow":29},"148101001":{"name":"大厉害阿撒托","c_icon":"148101001","color":"purple","level_max":5,"hp":6750,"hp_grow":316,"att":1800,"att_grow":18,"def":90,"def_grow":6},"148101201":{"name":"大厉害阿撒托+2","c_icon":"148101001","color":"purple","level_max":15,"hp":8168,"hp_grow":383,"att":2178,"att_grow":22,"def":109,"def_grow":8},"148101102":{"name":"大厉害诺登斯+1","c_icon":"148101002","color":"purple","level_max":10,"hp":990,"hp_grow":99,"att":990,"att_grow":198,"def":99,"def_grow":18},"158101203":{"name":"海魔姬利维坦+2","c_icon":"158101003","color":"orange","level_max":35,"hp":1958,"hp_grow":196,"att":2393,"att_grow":480,"def":218,"def_grow":40},"148201302":{"name":"大厉害克苏鲁+3","c_icon":"148201002","color":"purple","level_max":20,"hp":2156,"hp_grow":108,"att":1318,"att_grow":396,"def":182,"def_grow":48},"158403202":{"name":"魔改-雪风号+2","c_icon":"158403002","color":"orange","level_max":55,"hp":10332,"hp_grow":518,"att":5170,"att_grow":1550,"def":785,"def_grow":208},"158303101":{"name":"魔改-伊401号+1","c_icon":"158303001","color":"orange","level_max":50,"hp":10764,"hp_grow":547,"att":8610,"att_grow":864,"def":1084,"def_grow":173},"158103102":{"name":"魔改-列克星敦号+1","c_icon":"158103002","color":"orange","level_max":50,"hp":32292,"hp_grow":1516,"att":8610,"att_grow":86,"def":432,"def_grow":35},"158503205":{"name":"魔改-平海号+2","c_icon":"158503005","color":"orange","level_max":55,"hp":4653,"hp_grow":466,"att":5687,"att_grow":1141,"def":518,"def_grow":95},"158403102":{"name":"魔改-雪风号+1","c_icon":"158403002","color":"orange","level_max":50,"hp":8610,"hp_grow":432,"att":4308,"att_grow":1292,"def":654,"def_grow":173},"158403203":{"name":"魔改-岛风号+2","c_icon":"158403003","color":"orange","level_max":55,"hp":10332,"hp_grow":518,"att":4653,"att_grow":1395,"def":864,"def_grow":312},"148201201":{"name":"大厉害索托斯+2","c_icon":"148201001","color":"purple","level_max":15,"hp":2178,"hp_grow":109,"att":1089,"att_grow":327,"def":165,"def_grow":44},"158303601":{"name":"魔改-伊401号+6","c_icon":"158303001","color":"orange","level_max":60,"hp":34054,"hp_grow":1729,"att":27238,"att_grow":2733,"def":3429,"def_grow":550},"158301302":{"name":"海魔姬克拉肯+3","c_icon":"158301002","color":"orange","level_max":40,"hp":4305,"hp_grow":216,"att":2632,"att_grow":790,"def":363,"def_grow":96},"158103603":{"name":"魔改-提康德罗加号+6","c_icon":"158103003","color":"orange","level_max":60,"hp":102161,"hp_grow":4796,"att":27238,"att_grow":272,"def":1368,"def_grow":111},"158203002":{"name":"魔改-NEO·莫恩号","c_icon":"158203002","color":"orange","level_max":45,"hp":21525,"hp_grow":1077,"att":7175,"att_grow":185,"def":903,"def_grow":29},"158201002":{"name":"海魔姬斯库拉","c_icon":"158201002","color":"orange","level_max":25,"hp":4493,"hp_grow":228,"att":3594,"att_grow":360,"def":452,"def_grow":72},"158201103":{"name":"海魔姬贝希摩斯+1","c_icon":"158201003","color":"orange","level_max":30,"hp":13343,"hp_grow":626,"att":4348,"att_grow":44,"def":198,"def_grow":15},"148201101":{"name":"大厉害索托斯+1","c_icon":"148201001","color":"purple","level_max":10,"hp":1980,"hp_grow":99,"att":990,"att_grow":297,"def":150,"def_grow":40},"158203202":{"name":"魔改-NEO·莫恩号+2","c_icon":"158203002","color":"orange","level_max":55,"hp":30996,"hp_grow":1550,"att":10332,"att_grow":266,"def":1301,"def_grow":42},"154402003":{"name":"岛风号","c_icon":"154402003","color":"orange","level_max":60,"hp":1065,"hp_grow":51,"att":537,"att_grow":25,"def":265,"def_grow":16},"148201002":{"name":"大厉害克苏鲁","c_icon":"148201002","color":"purple","level_max":5,"hp":1620,"hp_grow":81,"att":990,"att_grow":297,"def":136,"def_grow":36},"158103602":{"name":"魔改-列克星敦号+6","c_icon":"158103002","color":"orange","level_max":60,"hp":102161,"hp_grow":4796,"att":27238,"att_grow":272,"def":1368,"def_grow":111},"158403601":{"name":"魔改-Z1号+6","c_icon":"158403001","color":"orange","level_max":60,"hp":24514,"hp_grow":1231,"att":14994,"att_grow":4495,"def":2071,"def_grow":550},"158503301":{"name":"魔改-广乙号+3","c_icon":"158503001","color":"orange","level_max":60,"hp":6204,"hp_grow":622,"att":6204,"att_grow":1244,"def":622,"def_grow":114},"158201202":{"name":"海魔姬斯库拉+2","c_icon":"158201002","color":"orange","level_max":35,"hp":5436,"hp_grow":276,"att":4348,"att_grow":436,"def":547,"def_grow":87},"158603508":{"name":"魔改-欧根亲王号+5","c_icon":"158603008","color":"orange","level_max":60,"hp":10485,"hp_grow":1052,"att":9437,"att_grow":1892,"def":1157,"def_grow":288},"154401001":{"name":"雪风号","c_icon":"154401001","color":"orange","level_max":60,"hp":2086,"hp_grow":100,"att":1053,"att_grow":50,"def":523,"def_grow":32},"158503505":{"name":"魔改-平海号+5","c_icon":"158503005","color":"orange","level_max":60,"hp":9437,"hp_grow":947,"att":11534,"att_grow":2312,"def":1052,"def_grow":192},"158403302":{"name":"魔改-雪风号+3","c_icon":"158403002","color":"orange","level_max":60,"hp":12398,"hp_grow":622,"att":6204,"att_grow":1860,"def":942,"def_grow":250},"158203602":{"name":"魔改-NEO·莫恩号+6","c_icon":"158203002","color":"orange","level_max":60,"hp":81718,"hp_grow":4086,"att":27238,"att_grow":702,"def":3429,"def_grow":111},"158103203":{"name":"魔改-提康德罗加号+2","c_icon":"158103003","color":"orange","level_max":55,"hp":38750,"hp_grow":1819,"att":10332,"att_grow":103,"def":518,"def_grow":42},"158103403":{"name":"魔改-提康德罗加号+4","c_icon":"158103003","color":"orange","level_max":60,"hp":60450,"hp_grow":2838,"att":16117,"att_grow":161,"def":809,"def_grow":65},"158203302":{"name":"魔改-NEO·莫恩号+3","c_icon":"158203002","color":"orange","level_max":60,"hp":37195,"hp_grow":1860,"att":12398,"att_grow":319,"def":1561,"def_grow":50},"158101303":{"name":"海魔姬利维坦+3","c_icon":"158101003","color":"orange","level_max":40,"hp":2154,"hp_grow":216,"att":2632,"att_grow":528,"def":240,"def_grow":44},"158602008":{"name":"海魔姬欧根亲王号","c_icon":"158602008","color":"orange","level_max":25,"hp":1797,"hp_grow":180,"att":1617,"att_grow":324,"def":198,"def_grow":50},"158301202":{"name":"海魔姬克拉肯+2","c_icon":"158301002","color":"orange","level_max":35,"hp":3913,"hp_grow":196,"att":2393,"att_grow":718,"def":330,"def_grow":87},"158403502":{"name":"魔改-雪风号+5","c_icon":"158403002","color":"orange","level_max":60,"hp":20952,"hp_grow":1052,"att":10485,"att_grow":3143,"def":1593,"def_grow":423},"148201202":{"name":"大厉害克苏鲁+2","c_icon":"148201002","color":"purple","level_max":15,"hp":1960,"hp_grow":98,"att":1198,"att_grow":360,"def":165,"def_grow":44},"158403201":{"name":"魔改-Z1号+2","c_icon":"158403001","color":"orange","level_max":55,"hp":9299,"hp_grow":466,"att":5687,"att_grow":1705,"def":785,"def_grow":208},"148201301":{"name":"大厉害索托斯+3","c_icon":"148201001","color":"purple","level_max":20,"hp":2396,"hp_grow":120,"att":1198,"att_grow":360,"def":182,"def_grow":48},"158201301":{"name":"海魔姬赛特斯+3","c_icon":"158201001","color":"orange","level_max":40,"hp":14350,"hp_grow":718,"att":4783,"att_grow":123,"def":602,"def_grow":19},"152202002":{"name":"NEO·莫恩号","c_icon":"152202002","color":"orange","level_max":60,"hp":1611,"hp_grow":81,"att":265,"att_grow":16,"def":537,"def_grow":25},"148201001":{"name":"大厉害索托斯","c_icon":"148201001","color":"purple","level_max":5,"hp":1800,"hp_grow":90,"att":900,"att_grow":270,"def":136,"def_grow":36},"158301102":{"name":"海魔姬克拉肯+1","c_icon":"158301002","color":"orange","level_max":30,"hp":3558,"hp_grow":178,"att":2175,"att_grow":653,"def":300,"def_grow":79},"158503005":{"name":"魔改-平海号","c_icon":"158503005","color":"orange","level_max":45,"hp":3231,"hp_grow":324,"att":3949,"att_grow":792,"def":360,"def_grow":66},"158103502":{"name":"魔改-列克星敦号+5","c_icon":"158103002","color":"orange","level_max":60,"hp":78585,"hp_grow":3689,"att":20952,"att_grow":209,"def":1052,"def_grow":85},"158203502":{"name":"魔改-NEO·莫恩号+5","c_icon":"158203002","color":"orange","level_max":60,"hp":62860,"hp_grow":3143,"att":20952,"att_grow":540,"def":2638,"def_grow":85},"158201201":{"name":"海魔姬赛特斯+2","c_icon":"158201001","color":"orange","level_max":35,"hp":13045,"hp_grow":653,"att":4348,"att_grow":112,"def":547,"def_grow":17},"158303001":{"name":"魔改-伊401号","c_icon":"158303001","color":"orange","level_max":45,"hp":8970,"hp_grow":456,"att":7175,"att_grow":720,"def":903,"def_grow":144},"148101202":{"name":"大厉害诺登斯+2","c_icon":"148101002","color":"purple","level_max":15,"hp":1089,"hp_grow":109,"att":1089,"att_grow":218,"def":109,"def_grow":20},"158101202":{"name":"海魔姬戈耳贡+2","c_icon":"158101002","color":"orange","level_max":35,"hp":2175,"hp_grow":218,"att":2175,"att_grow":436,"def":218,"def_grow":40},"158201102":{"name":"海魔姬斯库拉+1","c_icon":"158201002","color":"orange","level_max":30,"hp":4942,"hp_grow":251,"att":3953,"att_grow":396,"def":497,"def_grow":79},"148301301":{"name":"大厉害尼古拉+3","c_icon":"148301001","color":"purple","level_max":20,"hp":7187,"hp_grow":360,"att":2396,"att_grow":62,"def":301,"def_grow":9},"158101003":{"name":"海魔姬利维坦","c_icon":"158101003","color":"orange","level_max":25,"hp":1617,"hp_grow":162,"att":1977,"att_grow":396,"def":180,"def_grow":33},"158503105":{"name":"魔改-平海号+1","c_icon":"158503005","color":"orange","level_max":50,"hp":3877,"hp_grow":389,"att":4739,"att_grow":950,"def":432,"def_grow":79},"148201102":{"name":"大厉害克苏鲁+1","c_icon":"148201002","color":"purple","level_max":10,"hp":1782,"hp_grow":89,"att":1089,"att_grow":327,"def":150,"def_grow":40},"158303301":{"name":"魔改-伊401号+3","c_icon":"158303001","color":"orange","level_max":60,"hp":15500,"hp_grow":787,"att":12398,"att_grow":1244,"def":1561,"def_grow":250},"158503305":{"name":"魔改-平海号+3","c_icon":"158503005","color":"orange","level_max":60,"hp":5584,"hp_grow":560,"att":6824,"att_grow":1368,"def":622,"def_grow":114},"158103402":{"name":"魔改-列克星敦号+4","c_icon":"158103002","color":"orange","level_max":60,"hp":60450,"hp_grow":2838,"att":16117,"att_grow":161,"def":809,"def_grow":65},"158603308":{"name":"魔改-欧根亲王号+3","c_icon":"158603008","color":"orange","level_max":60,"hp":6204,"hp_grow":622,"att":5584,"att_grow":1120,"def":684,"def_grow":171},"158403603":{"name":"魔改-岛风号+6","c_icon":"158403003","color":"orange","level_max":60,"hp":27238,"hp_grow":1368,"att":12268,"att_grow":3677,"def":2278,"def_grow":825},"158201101":{"name":"海魔姬赛特斯+1","c_icon":"158201001","color":"orange","level_max":30,"hp":11859,"hp_grow":594,"att":3953,"att_grow":102,"def":497,"def_grow":15},"158403403":{"name":"魔改-岛风号+4","c_icon":"158403003","color":"orange","level_max":60,"hp":16117,"hp_grow":809,"att":7259,"att_grow":2176,"def":1348,"def_grow":488},"158101102":{"name":"海魔姬戈耳贡+1","c_icon":"158101002","color":"orange","level_max":30,"hp":1977,"hp_grow":198,"att":1977,"att_grow":396,"def":198,"def_grow":36},"158103202":{"name":"魔改-列克星敦号+2","c_icon":"158103002","color":"orange","level_max":55,"hp":38750,"hp_grow":1819,"att":10332,"att_grow":103,"def":518,"def_grow":42},"158403303":{"name":"魔改-岛风号+3","c_icon":"158403003","color":"orange","level_max":60,"hp":12398,"hp_grow":622,"att":5584,"att_grow":1674,"def":1036,"def_grow":375},"158603608":{"name":"魔改-欧根亲王号+6","c_icon":"158603008","color":"orange","level_max":60,"hp":13631,"hp_grow":1368,"att":12268,"att_grow":2460,"def":1505,"def_grow":375},"158201303":{"name":"海魔姬贝希摩斯+3","c_icon":"158201003","color":"orange","level_max":40,"hp":16146,"hp_grow":758,"att":5261,"att_grow":53,"def":240,"def_grow":19},"158103003":{"name":"魔改-提康德罗加号","c_icon":"158103003","color":"orange","level_max":45,"hp":26910,"hp_grow":1263,"att":7175,"att_grow":72,"def":360,"def_grow":29},"158401002":{"name":"海魔姬岛风号","c_icon":"158401002","color":"orange","level_max":25,"hp":3594,"hp_grow":180,"att":1617,"att_grow":486,"def":300,"def_grow":108},"158103302":{"name":"魔改-列克星敦号+3","c_icon":"158103002","color":"orange","level_max":60,"hp":46500,"hp_grow":2183,"att":12398,"att_grow":124,"def":622,"def_grow":50},"158201001":{"name":"海魔姬赛特斯","c_icon":"158201001","color":"orange","level_max":25,"hp":10781,"hp_grow":540,"att":3594,"att_grow":93,"def":452,"def_grow":14},"158603208":{"name":"魔改-欧根亲王号+2","c_icon":"158603008","color":"orange","level_max":55,"hp":5170,"hp_grow":518,"att":4653,"att_grow":933,"def":570,"def_grow":143},"158403103":{"name":"魔改-岛风号+1","c_icon":"158403003","color":"orange","level_max":50,"hp":8610,"hp_grow":432,"att":3877,"att_grow":1163,"def":719,"def_grow":260},"158403401":{"name":"魔改-Z1号+4","c_icon":"158403001","color":"orange","level_max":60,"hp":14505,"hp_grow":728,"att":8872,"att_grow":2660,"def":1225,"def_grow":325},"158603408":{"name":"魔改-欧根亲王号+4","c_icon":"158603008","color":"orange","level_max":60,"hp":8065,"hp_grow":809,"att":7259,"att_grow":1455,"def":890,"def_grow":222},"158503401":{"name":"魔改-广乙号+4","c_icon":"158503001","color":"orange","level_max":60,"hp":8065,"hp_grow":809,"att":8065,"att_grow":1617,"def":809,"def_grow":148},"148301202":{"name":"大厉害奈亚拉+2","c_icon":"148301002","color":"purple","level_max":15,"hp":2723,"hp_grow":138,"att":2178,"att_grow":218,"def":274,"def_grow":44},"158602108":{"name":"海魔姬欧根亲王号+1","c_icon":"158602008","color":"orange","level_max":30,"hp":1977,"hp_grow":198,"att":1779,"att_grow":356,"def":218,"def_grow":54},"148301102":{"name":"大厉害奈亚拉+1","c_icon":"148301002","color":"purple","level_max":10,"hp":2475,"hp_grow":125,"att":1980,"att_grow":198,"def":249,"def_grow":40},"158103303":{"name":"魔改-提康德罗加号+3","c_icon":"158103003","color":"orange","level_max":60,"hp":46500,"hp_grow":2183,"att":12398,"att_grow":124,"def":622,"def_grow":50},"158503605":{"name":"魔改-平海号+6","c_icon":"158503005","color":"orange","level_max":60,"hp":12268,"hp_grow":1231,"att":14994,"att_grow":3006,"def":1368,"def_grow":250},"158101001":{"name":"海魔姬塞壬","c_icon":"158101001","color":"orange","level_max":25,"hp":3594,"hp_grow":180,"att":1797,"att_grow":540,"def":273,"def_grow":72},"158401102":{"name":"海魔姬岛风号+1","c_icon":"158401002","color":"orange","level_max":30,"hp":3953,"hp_grow":198,"att":1779,"att_grow":535,"def":330,"def_grow":119},"158301201":{"name":"海魔姬许德拉+2","c_icon":"158301001","color":"orange","level_max":35,"hp":16309,"hp_grow":765,"att":4348,"att_grow":44,"def":218,"def_grow":17},"158101103":{"name":"海魔姬利维坦+1","c_icon":"158101003","color":"orange","level_max":30,"hp":1779,"hp_grow":178,"att":2175,"att_grow":436,"def":198,"def_grow":36},"158301002":{"name":"海魔姬克拉肯","c_icon":"158301002","color":"orange","level_max":25,"hp":3235,"hp_grow":162,"att":1977,"att_grow":594,"def":273,"def_grow":72},"156502006":{"name":"广乙号","c_icon":"156502006","color":"orange","level_max":60,"hp":570,"hp_grow":27,"att":288,"att_grow":13,"def":142,"def_grow":8},"158403001":{"name":"魔改-Z1号","c_icon":"158403001","color":"orange","level_max":45,"hp":6458,"hp_grow":324,"att":3949,"att_grow":1185,"def":545,"def_grow":144},"158403301":{"name":"魔改-Z1号+3","c_icon":"158403001","color":"orange","level_max":60,"hp":11158,"hp_grow":560,"att":6824,"att_grow":2046,"def":942,"def_grow":250},"158403101":{"name":"魔改-Z1号+1","c_icon":"158403001","color":"orange","level_max":50,"hp":7749,"hp_grow":389,"att":4739,"att_grow":1421,"def":654,"def_grow":173},"158303501":{"name":"魔改-伊401号+5","c_icon":"158303001","color":"orange","level_max":60,"hp":26195,"hp_grow":1330,"att":20952,"att_grow":2102,"def":2638,"def_grow":423},"158503001":{"name":"魔改-广乙号","c_icon":"158503001","color":"orange","level_max":45,"hp":3590,"hp_grow":360,"att":3590,"att_grow":720,"def":360,"def_grow":66},"158401202":{"name":"海魔姬岛风号+2","c_icon":"158401002","color":"orange","level_max":35,"hp":4348,"hp_grow":218,"att":1958,"att_grow":588,"def":363,"def_grow":131},"158602308":{"name":"海魔姬欧根亲王号+3","c_icon":"158602008","color":"orange","level_max":40,"hp":2393,"hp_grow":240,"att":2154,"att_grow":432,"def":264,"def_grow":66},"158203402":{"name":"魔改-NEO·莫恩号+4","c_icon":"158203002","color":"orange","level_max":60,"hp":48354,"hp_grow":2418,"att":16117,"att_grow":415,"def":2029,"def_grow":65}}
const C93_RECIPES={"148101001":{"recipe_id":11985,"main_level":5,"cap":5,"target":148101101,"material_cfg":148101001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101101":{"recipe_id":11986,"main_level":10,"cap":10,"target":148101201,"material_cfg":148101001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101201":{"recipe_id":11987,"main_level":15,"cap":15,"target":148101301,"material_cfg":148101001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101301":{"recipe_id":11988,"main_level":20,"cap":20,"target":158301001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158301001":{"recipe_id":11989,"main_level":25,"cap":25,"target":158301101,"material_cfg":158301001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301101":{"recipe_id":11990,"main_level":30,"cap":30,"target":158301201,"material_cfg":158301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301201":{"recipe_id":11991,"main_level":35,"cap":35,"target":158301301,"material_cfg":158301001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301301":{"recipe_id":11992,"main_level":40,"cap":40,"target":158103002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158103002":{"recipe_id":11993,"main_level":45,"cap":45,"target":158103102,"material_cfg":158103002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103102":{"recipe_id":11994,"main_level":50,"cap":50,"target":158103202,"material_cfg":158103002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103202":{"recipe_id":11995,"main_level":55,"cap":55,"target":158103302,"material_cfg":158103002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103302":{"recipe_id":11996,"main_level":60,"cap":60,"target":158103402,"material_cfg":158103002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103402":{"recipe_id":11997,"main_level":60,"cap":60,"target":158103502,"material_cfg":158103002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103502":{"recipe_id":11998,"main_level":60,"cap":60,"target":158103602,"material_cfg":158103002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103602":{"recipe_id":11999,"main_level":60,"cap":60,"target":155102003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"148101002":{"recipe_id":12030,"main_level":5,"cap":5,"target":148101102,"material_cfg":148101002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101102":{"recipe_id":12031,"main_level":10,"cap":10,"target":148101202,"material_cfg":148101002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101202":{"recipe_id":12032,"main_level":15,"cap":15,"target":148101302,"material_cfg":148101002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101302":{"recipe_id":12033,"main_level":20,"cap":20,"target":158101002,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158101002":{"recipe_id":12034,"main_level":25,"cap":25,"target":158101102,"material_cfg":158101002,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101102":{"recipe_id":12035,"main_level":30,"cap":30,"target":158101202,"material_cfg":158101002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101202":{"recipe_id":12036,"main_level":35,"cap":35,"target":158101302,"material_cfg":158101002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101302":{"recipe_id":12037,"main_level":40,"cap":40,"target":158503001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158503001":{"recipe_id":12038,"main_level":45,"cap":45,"target":158503101,"material_cfg":158503001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503101":{"recipe_id":12039,"main_level":50,"cap":50,"target":158503201,"material_cfg":158503001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503201":{"recipe_id":12040,"main_level":55,"cap":55,"target":158503301,"material_cfg":158503001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503301":{"recipe_id":12041,"main_level":60,"cap":60,"target":158503401,"material_cfg":158503001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503401":{"recipe_id":12042,"main_level":60,"cap":60,"target":158503501,"material_cfg":158503001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503501":{"recipe_id":12043,"main_level":60,"cap":60,"target":158503601,"material_cfg":158503001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503601":{"recipe_id":12044,"main_level":60,"cap":60,"target":156502006,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"148201001":{"recipe_id":12000,"main_level":5,"cap":5,"target":148201101,"material_cfg":148201001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201101":{"recipe_id":12001,"main_level":10,"cap":10,"target":148201201,"material_cfg":148201001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201201":{"recipe_id":12002,"main_level":15,"cap":15,"target":148201301,"material_cfg":148201001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201301":{"recipe_id":12003,"main_level":20,"cap":20,"target":158101001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158101001":{"recipe_id":12004,"main_level":25,"cap":25,"target":158101101,"material_cfg":158101001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101101":{"recipe_id":12005,"main_level":30,"cap":30,"target":158101201,"material_cfg":158101001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101201":{"recipe_id":12006,"main_level":35,"cap":35,"target":158101301,"material_cfg":158101001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101301":{"recipe_id":12007,"main_level":40,"cap":40,"target":158403002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158403002":{"recipe_id":12008,"main_level":45,"cap":45,"target":158403102,"material_cfg":158403002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403102":{"recipe_id":12009,"main_level":50,"cap":50,"target":158403202,"material_cfg":158403002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403202":{"recipe_id":12010,"main_level":55,"cap":55,"target":158403302,"material_cfg":158403002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403302":{"recipe_id":12011,"main_level":60,"cap":60,"target":158403402,"material_cfg":158403002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403402":{"recipe_id":12012,"main_level":60,"cap":60,"target":158403502,"material_cfg":158403002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403502":{"recipe_id":12013,"main_level":60,"cap":60,"target":158403602,"material_cfg":158403002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403602":{"recipe_id":12014,"main_level":60,"cap":60,"target":154401001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"148201002":{"recipe_id":12045,"main_level":5,"cap":5,"target":148201102,"material_cfg":148201002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201102":{"recipe_id":12046,"main_level":10,"cap":10,"target":148201202,"material_cfg":148201002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201202":{"recipe_id":12047,"main_level":15,"cap":15,"target":148201302,"material_cfg":148201002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201302":{"recipe_id":12048,"main_level":20,"cap":20,"target":158301002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}},"158301002":{"recipe_id":12049,"main_level":25,"cap":25,"target":158301102,"material_cfg":158301002,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301102":{"recipe_id":12050,"main_level":30,"cap":30,"target":158301202,"material_cfg":158301002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301202":{"recipe_id":12051,"main_level":35,"cap":35,"target":158301302,"material_cfg":158301002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301302":{"recipe_id":12052,"main_level":40,"cap":40,"target":158403001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6075":5}},"158403001":{"recipe_id":12053,"main_level":45,"cap":45,"target":158403101,"material_cfg":158403001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403101":{"recipe_id":12054,"main_level":50,"cap":50,"target":158403201,"material_cfg":158403001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403201":{"recipe_id":12055,"main_level":55,"cap":55,"target":158403301,"material_cfg":158403001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403301":{"recipe_id":12056,"main_level":60,"cap":60,"target":158403401,"material_cfg":158403001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403401":{"recipe_id":12057,"main_level":60,"cap":60,"target":158403501,"material_cfg":158403001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403501":{"recipe_id":12058,"main_level":60,"cap":60,"target":158403601,"material_cfg":158403001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403601":{"recipe_id":12059,"main_level":60,"cap":60,"target":154402001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"148301001":{"recipe_id":12015,"main_level":5,"cap":5,"target":148301101,"material_cfg":148301001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301101":{"recipe_id":12016,"main_level":10,"cap":10,"target":148301201,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301201":{"recipe_id":12017,"main_level":15,"cap":15,"target":148301301,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301301":{"recipe_id":12018,"main_level":20,"cap":20,"target":158201001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158201001":{"recipe_id":12019,"main_level":25,"cap":25,"target":158201101,"material_cfg":158201001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201101":{"recipe_id":12020,"main_level":30,"cap":30,"target":158201201,"material_cfg":158201001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201201":{"recipe_id":12021,"main_level":35,"cap":35,"target":158201301,"material_cfg":158201001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201301":{"recipe_id":12022,"main_level":40,"cap":40,"target":158203002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158203002":{"recipe_id":12023,"main_level":45,"cap":45,"target":158203102,"material_cfg":158203002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203102":{"recipe_id":12024,"main_level":50,"cap":50,"target":158203202,"material_cfg":158203002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203202":{"recipe_id":12025,"main_level":55,"cap":55,"target":158203302,"material_cfg":158203002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203302":{"recipe_id":12026,"main_level":60,"cap":60,"target":158203402,"material_cfg":158203002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203402":{"recipe_id":12027,"main_level":60,"cap":60,"target":158203502,"material_cfg":158203002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203502":{"recipe_id":12028,"main_level":60,"cap":60,"target":158203602,"material_cfg":158203002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203602":{"recipe_id":12029,"main_level":60,"cap":60,"target":152202002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"148301002":{"recipe_id":12060,"main_level":5,"cap":5,"target":148301102,"material_cfg":148301002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301102":{"recipe_id":12061,"main_level":10,"cap":10,"target":148301202,"material_cfg":148301002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301202":{"recipe_id":12062,"main_level":15,"cap":15,"target":148301302,"material_cfg":148301002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301302":{"recipe_id":12063,"main_level":20,"cap":20,"target":158201002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}},"158201002":{"recipe_id":12064,"main_level":25,"cap":25,"target":158201102,"material_cfg":158201002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201102":{"recipe_id":12065,"main_level":30,"cap":30,"target":158201202,"material_cfg":158201002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201202":{"recipe_id":12066,"main_level":35,"cap":35,"target":158201302,"material_cfg":158201002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201302":{"recipe_id":12067,"main_level":40,"cap":40,"target":158303001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6075":5}},"158303001":{"recipe_id":12068,"main_level":45,"cap":45,"target":158303101,"material_cfg":158303001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303101":{"recipe_id":12069,"main_level":50,"cap":50,"target":158303201,"material_cfg":158303001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303201":{"recipe_id":12070,"main_level":55,"cap":55,"target":158303301,"material_cfg":158303001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303301":{"recipe_id":12071,"main_level":60,"cap":60,"target":158303401,"material_cfg":158303001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303401":{"recipe_id":12072,"main_level":60,"cap":60,"target":158303501,"material_cfg":158303001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303501":{"recipe_id":12073,"main_level":60,"cap":60,"target":158303601,"material_cfg":158303001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303601":{"recipe_id":12074,"main_level":60,"cap":60,"target":153301002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"158101003":{"recipe_id":12075,"main_level":25,"cap":25,"target":158101103,"material_cfg":158101003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101103":{"recipe_id":12076,"main_level":30,"cap":30,"target":158101203,"material_cfg":158101003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101203":{"recipe_id":12077,"main_level":35,"cap":35,"target":158101303,"material_cfg":158101003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101303":{"recipe_id":12078,"main_level":40,"cap":40,"target":158503005,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158503005":{"recipe_id":12079,"main_level":45,"cap":45,"target":158503105,"material_cfg":158503005,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503105":{"recipe_id":12080,"main_level":50,"cap":50,"target":158503205,"material_cfg":158503005,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503205":{"recipe_id":12081,"main_level":55,"cap":55,"target":158503305,"material_cfg":158503005,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503305":{"recipe_id":12082,"main_level":60,"cap":60,"target":158503405,"material_cfg":158503005,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503405":{"recipe_id":12083,"main_level":60,"cap":60,"target":158503505,"material_cfg":158503005,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503505":{"recipe_id":12084,"main_level":60,"cap":60,"target":158503605,"material_cfg":158503005,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503605":{"recipe_id":12085,"main_level":60,"cap":60,"target":156502005,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"158201003":{"recipe_id":12086,"main_level":25,"cap":25,"target":158201103,"material_cfg":158201003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201103":{"recipe_id":12087,"main_level":30,"cap":30,"target":158201203,"material_cfg":158201003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201203":{"recipe_id":12088,"main_level":35,"cap":35,"target":158201303,"material_cfg":158201003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201303":{"recipe_id":12089,"main_level":40,"cap":40,"target":158103003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158103003":{"recipe_id":12090,"main_level":45,"cap":45,"target":158103103,"material_cfg":158103003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103103":{"recipe_id":12091,"main_level":50,"cap":50,"target":158103203,"material_cfg":158103003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103203":{"recipe_id":12092,"main_level":55,"cap":55,"target":158103303,"material_cfg":158103003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103303":{"recipe_id":12093,"main_level":60,"cap":60,"target":158103403,"material_cfg":158103003,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103403":{"recipe_id":12094,"main_level":60,"cap":60,"target":158103503,"material_cfg":158103003,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103503":{"recipe_id":12095,"main_level":60,"cap":60,"target":158103603,"material_cfg":158103003,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103603":{"recipe_id":12096,"main_level":60,"cap":60,"target":155101002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"158401002":{"recipe_id":12097,"main_level":25,"cap":25,"target":158401102,"material_cfg":158401002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401102":{"recipe_id":12098,"main_level":30,"cap":30,"target":158401202,"material_cfg":158401002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401202":{"recipe_id":12099,"main_level":35,"cap":35,"target":158401302,"material_cfg":158401002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401302":{"recipe_id":12100,"main_level":40,"cap":40,"target":158403003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158403003":{"recipe_id":12101,"main_level":45,"cap":45,"target":158403103,"material_cfg":158403003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403103":{"recipe_id":12102,"main_level":50,"cap":50,"target":158403203,"material_cfg":158403003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403203":{"recipe_id":12103,"main_level":55,"cap":55,"target":158403303,"material_cfg":158403003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403303":{"recipe_id":12104,"main_level":60,"cap":60,"target":158403403,"material_cfg":158403003,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403403":{"recipe_id":12105,"main_level":60,"cap":60,"target":158403503,"material_cfg":158403003,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403503":{"recipe_id":12106,"main_level":60,"cap":60,"target":158403603,"material_cfg":158403003,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403603":{"recipe_id":12107,"main_level":60,"cap":60,"target":154402003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"158602008":{"recipe_id":12108,"main_level":25,"cap":25,"target":158602108,"material_cfg":158602008,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602108":{"recipe_id":12109,"main_level":30,"cap":30,"target":158602208,"material_cfg":158602008,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602208":{"recipe_id":12110,"main_level":35,"cap":35,"target":158602308,"material_cfg":158602008,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602308":{"recipe_id":12111,"main_level":40,"cap":40,"target":158603008,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158603008":{"recipe_id":12112,"main_level":45,"cap":45,"target":158603108,"material_cfg":158603008,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603108":{"recipe_id":12113,"main_level":50,"cap":50,"target":158603208,"material_cfg":158603008,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603208":{"recipe_id":12114,"main_level":55,"cap":55,"target":158603308,"material_cfg":158603008,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603308":{"recipe_id":12115,"main_level":60,"cap":60,"target":158603408,"material_cfg":158603008,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603408":{"recipe_id":12116,"main_level":60,"cap":60,"target":158603508,"material_cfg":158603008,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603508":{"recipe_id":12117,"main_level":60,"cap":60,"target":158603608,"material_cfg":158603008,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603608":{"recipe_id":12118,"main_level":60,"cap":60,"target":156502008,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}}}
const C93_ITEMS={"502000004":{"name":"救生圈","c_icon":"502000004","color":"purple"},"502000001":{"name":"缆绳","c_icon":"502000001","color":"purple"},"502000003":{"name":"舵","c_icon":"502000003","color":"purple"},"502000002":{"name":"铁锚","c_icon":"502000002","color":"purple"},"6074":{"name":"混沌核心","c_icon":"6074","color":"purple"},"6075":{"name":"染血核心","c_icon":"6075","color":"purple"},"6076":{"name":"纯净核心","c_icon":"6076","color":"purple"},"7015":{"name":"青团","c_icon":"7015","color":"green"},"7016":{"name":"桂花糕","c_icon":"7016","color":"blue"},"7018":{"name":"豪华冰淇淋","c_icon":"7018","color":"orange"},"7017":{"name":"焦糖布丁","c_icon":"7017","color":"purple"}}

func cultivation_enabled93() -> bool:
    if owner93==null or OS.get_environment("JN_O13_STAGE93D6N_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6J_EXPLICIT_TEST")!="1": return false
    var h: Dictionary=head93()
    return not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h.get("generation",0))>=196 and int(h.get("generation",0))<256
func switch_cultivation93(value: bool) -> void:
    if is_instance_valid(result93): return
    if is_instance_valid(q2_confirm93) or not pending93.is_empty() or is_instance_valid(material_picker93) or (value and not cultivation_enabled93()): return
    close_selector93();c93_clear_material();cultivation93=value;card_iid93=0;class93=1;cultivation_report93.clear();rebuild93()
func c93_card(iid: int) -> Dictionary:
    for c in head93()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func c93_kind(cfg: int) -> int:
    if floori(float(cfg)/1000000.0)==148: return 2
    if floori(float(cfg)/1000000.0)==158: return 4 if floori(float(cfg%10000)/1000.0)==3 else 3
    return 0
func c93_meta(c: Dictionary) -> Dictionary: return C93_CARDS.get(str(int(c.get("m_card_id",0))),{})
func c93_stat(cfg: Dictionary,key: String,lv: int) -> int: return int(cfg[key])+lv*int(cfg[key+"_grow"])
func c93_frame(parent: Control,id: String,icon: String,center: Vector2,color: String) -> Control:
    var layer:=group93(parent,id,center-Vector2(55,55),Vector2(110,110))
    sprite93(layer,"idBack",UI+"110x110card.png",Vector2(55,55))
    sprite93(layer,"idGround",UI+"bj-"+color+".png",Vector2(55,55))
    sprite93(layer,"idHeadImage",icon,Vector2(55,55))
    sprite93(layer,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    return layer
func c93_materials(c: Dictionary,spec: Dictionary) -> Array:
    var arr: Array=[]
    if int(spec.get("material_cfg",0))==0: return arr
    for candidate in head93()["state"]["cards"]:
        if int(candidate["m_card_id"])==int(spec["material_cfg"]) and int(candidate["m_card_inst_id"])!=int(c["m_card_inst_id"]) and int(candidate["m_level"])>=1: arr.append(candidate)
    # Source GetItemsByIdAndLevel sorts descending by level. Equal levels
    # retain roster order for display only; no inferred default consumption.
    for i in range(1,arr.size()):
        var j: int=i
        while j>0 and int(arr[j]["m_level"])>int(arr[j-1]["m_level"]):
            var swap: Dictionary=arr[j];arr[j]=arr[j-1];arr[j-1]=swap;j-=1
    return arr
func c93_clear_material() -> void:
    material_iid93=0;material_gen93=-1;material_token93=""
func c93_material_fresh() -> bool:
    var h: Dictionary=head93()
    return int(h["generation"])==material_gen93 and str(h["token"])==material_token93
func c93_material_rows(c: Dictionary,spec: Dictionary) -> Array:
    var rows: Array=[]
    var catalog: RefCounted=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
    var state: Dictionary=head93()["state"]
    for raw in c93_materials(c,spec):
        var iid: int=int(raw["m_card_inst_id"])
        var cfg: Dictionary=catalog.call("config","Cards",int(raw["m_card_id"]))
        var attr: Dictionary=owner93.call("ui_attributes",iid)
        if cfg.is_empty() or not attr.get("ok",false): return []
        var form_id: int=-1
        for f in state["forms"]:
            for sl in f["m_slots"]:
                if int(sl["m_card_inst_id"])==iid: form_id=int(f["m_form_idx"])
        rows.append({"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"config":cfg,"attributes":attr,"m_NowHp":raw["m_NowHp"],"m_protected":raw["m_protected"],"form_id":form_id})
    return rows
func c93_material_open() -> void:
    if is_instance_valid(result93): return
    if not cultivation93 or not cultivation_enabled93() or not pending93.is_empty() or is_instance_valid(selector93) or is_instance_valid(material_picker93): return
    var c: Dictionary=c93_card(card_iid93);var cfg: Dictionary=c93_meta(c)
    if c.is_empty() or cfg.is_empty() or int(c["m_level"])<int(cfg["level_max"]): return
    var spec: Dictionary=C93_RECIPES.get(str(int(c["m_card_id"])),{})
    var rows: Array=c93_material_rows(c,spec)
    if rows.is_empty(): return
    var h: Dictionary=head93();var g: int=int(h["generation"]);var token: String=str(h["token"]);var iid: int=card_iid93
    material_picker93=MaterialPicker93.new();add_child(material_picker93)
    material_picker93.connect("material_cancelled",c93_material_cancel)
    material_picker93.connect("material_selected",c93_material_choose.bind(iid,g,token))
    var initial: int=material_iid93 if c93_material_fresh() else 0
    if not material_picker93.call("bind_material_rows",rows,initial): c93_material_cancel()
func c93_material_cancel() -> void:
    retire93(material_picker93);material_picker93=null
func c93_material_choose(iid: int,main_iid: int,generation: int,token: String) -> void:
    var h: Dictionary=head93()
    if not cultivation93 or not cultivation_enabled93() or not pending93.is_empty() or not is_instance_valid(material_picker93) or main_iid!=card_iid93 or int(h["generation"])!=generation or str(h["token"])!=token:
        c93_material_cancel();return
    var c: Dictionary=c93_card(main_iid);var spec: Dictionary=C93_RECIPES.get(str(int(c.get("m_card_id",0))),{})
    for candidate in c93_materials(c,spec):
        if int(candidate["m_card_inst_id"])==iid:
            material_iid93=iid;material_gen93=generation;material_token93=token
            c93_material_cancel();rebuild93();return
    c93_material_cancel()
func c93_packet(c: Dictionary,spec: Dictionary) -> Dictionary:
    if spec.is_empty(): return {}
    var ids: Array=[]
    if int(spec["material_cfg"])!=0:
        var choices: Array=c93_materials(c,spec)
        # Source defaults to highest level. Equal highest levels require an explicit choice until tie ordering is certified.
        var selected: int=0
        if int(c["m_card_inst_id"])==card_iid93 and material_iid93!=0:
            if not c93_material_fresh(): return {}
            selected=material_iid93
        elif choices.size()==1 or (choices.size()>1 and int(choices[0]["m_level"])>int(choices[1]["m_level"])): selected=int(choices[0]["m_card_inst_id"])
        else: return {}
        var found: bool=false
        for candidate in choices:
            if int(candidate["m_card_inst_id"])==selected: found=true;break
        if not found: return {}
        ids.append(selected)
    ids.append(int(c["m_card_inst_id"]))
    var forms: Array=[]
    if ids.size()==2 and owner93.has_method("magic93_q2_enabled") and owner93.call("magic93_q2_enabled"):
        for f in head93()["state"]["forms"]:
            for slot in f["m_slots"]:
                if int(slot["m_card_inst_id"])==int(ids[0]):
                    forms.append(f.duplicate(true));break
    return {"m_forms":forms,"m_main_card_inst_id":int(c["m_card_inst_id"]),"m_make_item":{"m_card_inst_id":ids,"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":int(spec["recipe_id"])}}
func c93_rank(c: Dictionary) -> float:
    var cfg: Dictionary=c93_meta(c);var lv: int=int(c["m_level"]);var group: int=2
    if lv>=int(cfg["level_max"]):
        var packet: Dictionary=c93_packet(c,C93_RECIPES.get(str(int(c["m_card_id"])),{}))
        group=3 if not packet.is_empty() and not quote93(1164,packet).is_empty() else 1
    var color_rank: int=int({"orange":200,"purple":150,"blue":100,"green":50,"white":5}.get(cfg["color"],0))
    var used: bool=bool(c["m_protected"])
    for f in head93()["state"]["forms"]:
        for slot in f["m_slots"]:
            if int(slot["m_card_inst_id"])==int(c["m_card_inst_id"]): used=true
    return group*10000.0+color_rank+float(c["m_card_id"])*0.000001+lv*0.001+(500 if used else 0)
func c93_select(iid: int) -> void:
    if is_instance_valid(result93): return
    var c: Dictionary=c93_card(iid)
    if c.is_empty() or not C93_RECIPES.has(str(int(c["m_card_id"]))): return
    c93_clear_material();card_iid93=iid;close_selector93();rebuild93()
func c93_filter(k: int) -> void:
    class93=k;close_selector93();cultivation_selector93()
# UIPeiYangSelectCell: progress sprite exp_card_bg (185x4), underlay
# exp_card_con (187x6, z=-1). idHp is a child, LeftBottom(3,15),
# anchor(0,0.5), not a 4-pixel-high label at the progress origin.
func c93_selector_hp(row: Control,current_hp: int,max_hp: int) -> void:
    var hp_icon:=sprite93(row,"idHpImg",UI+"card_hp.png",Vector2(166,71))
    if hp_icon.texture!=null:
        hp_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        hp_icon.size=hp_icon.texture.get_size()*0.85
        hp_icon.position=Vector2(166,88)-Vector2(hp_icon.size.x*0.5,hp_icon.size.y)
    var red: Texture2D=tex93("UIProgress/exp_card_bg.png")
    if red==null: return
    var extent: Vector2=red.get_size()
    var timer:=group93(row,"idXueLiangProgress",Vector2(277,79)-extent*0.5,extent)
    sprite93(timer,"HpUnderlay","UIProgress/exp_card_con.png",extent*0.5)
    var hp: int=mini(current_hp,max_hp)
    var fill:=TextureProgressBar.new();fill.name="HpFill";fill.texture_progress=red;fill.size=extent;fill.position=Vector2.ZERO;fill.min_value=0;fill.max_value=maxi(max_hp,1);fill.value=hp;fill.fill_mode=TextureProgressBar.FILL_LEFT_TO_RIGHT;fill.mouse_filter=Control.MOUSE_FILTER_IGNORE;timer.add_child(fill)
    var lab:=label93(timer,"idHp",str(hp)+"/"+str(max_hp),Vector2.ZERO,Vector2.ZERO,20,"F0FFFC")
    var natural: Vector2=lab.get_combined_minimum_size()
    lab.size=natural
    lab.position=Vector2(3,extent.y-15-natural.y*0.5)
func cultivation_selector93() -> void:
    if is_instance_valid(result93): return
    if not cultivation93 or not cultivation_enabled93() or not pending93.is_empty() or is_instance_valid(selector93) or is_instance_valid(material_picker93): return
    selector93=group93(self,"UIPeiYangSelect",Vector2.ZERO,size);selector93.z_index=150;selector93.mouse_filter=Control.MOUSE_FILTER_STOP
    var dim:=ColorRect.new();dim.color=Color(0,0,0,0.5);dim.size=size;dim.mouse_filter=Control.MOUSE_FILTER_STOP;selector93.add_child(dim)
    var panel:=group93(selector93,"SelectorPanel",Vector2(0,147),Vector2(640,908));panel.mouse_filter=Control.MOUSE_FILTER_STOP
    var bg:=NinePatchRect.new();bg.texture=tex93(UI+"beijing-mid.png");bg.size=panel.size;bg.patch_margin_left=41;bg.patch_margin_right=41;bg.patch_margin_top=36;bg.patch_margin_bottom=36;bg.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(bg)
    sprite93(panel,"idTitleSprite",UI+"beijing-title.png",Vector2(320,-30));sprite93(panel,"Header","UIDec/zs_diaojia.png",Vector2(320,12))
    label93(panel,"idMainTitle","选择培养对象",Vector2(125,-55),Vector2(400,55),30,"FFFFFF",true,true)
    button93(panel,"idBackSelf",UI+"btn-back.png",UI+"btn-back.png",UI+"btn-back.png",Vector2(55,-30),Vector2(65,72),close_selector93)
    var tab_names: Array=["所 有","海 怪","海魔姬","魔改舰娘"]
    for k in range(1,5):
        var file: String="UICellBack/btn_fabaoleibie_"+("sel" if k==class93 else "nor")+".png"
        var b:=button93(panel,"idClassPage"+str(k),file,"UICellBack/btn_fabaoleibie_sel.png",file,Vector2(100+147*(k-1),50),tex93(file).get_size(),c93_filter.bind(k))
        label93(b,"idText",tab_names[k-1],Vector2.ZERO,b.size,25,"FED05E",true)
    var rr: Dictionary=owner93.call("roster_read");var candidates: Array=[]
    if rr.get("ok",false):
        for c in rr["rows"]:
            var cfg: int=int(c["m_card_id"]);var kind: int=c93_kind(cfg)
            if C93_RECIPES.has(str(cfg)) and kind>0 and (class93==1 or class93==kind): candidates.append(c)
    candidates.sort_custom(func(a: Dictionary,b: Dictionary)->bool: return c93_rank(a)>c93_rank(b))
    var scroll:=ScrollContainer.new();scroll.name="idItemView";scroll.position=Vector2(0,80);scroll.size=Vector2(640,798);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;panel.add_child(scroll)
    var content:=Control.new();content.custom_minimum_size=Vector2(640,128*candidates.size());content.mouse_filter=Control.MOUSE_FILTER_IGNORE;scroll.add_child(content)
    if candidates.is_empty(): label93(panel,"idNothing","没有可培养对象",Vector2(0,400),Vector2(640,50),30,"FF0000",true)
    var index: int=0
    for c in candidates:
        var iid: int=int(c["m_card_inst_id"]);var cfg: Dictionary=c93_meta(c);var lv: int=int(c["m_level"])
        var row:=group93(content,"CultCard_"+str(iid),Vector2(0,128*index),Vector2(640,128));index+=1
        sprite93(row,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64));c93_frame(row,"idSprite","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(92,63),str(cfg["color"]))
        label93(row,"idName",str(cfg["name"]),Vector2(158,8),Vector2(380,30),25,"FE8A01")
        label93(row,"idLevel",str(lv),Vector2(40,88),Vector2(40,30),20,"FFFFFF",true)
        var attrs: Dictionary=owner93.call("ui_attributes",iid)
        if attrs.get("ok",false):
            c93_selector_hp(row,int(c["m_NowHp"]),int(attrs["hp"]))
            sprite93(row,"idAttImg",UI+"prop-att.png",Vector2(166,104));sprite93(row,"idDefImg",UI+"card_def.png",Vector2(283,104))
            label93(row,"idAtt",str(int(attrs["att"])),Vector2(186,91),Vector2(95,28),20,"F0FFFC");label93(row,"idDef",str(int(attrs["def"])),Vector2(303,91),Vector2(120,28),20,"F0FFFC")
        hit93(row,"idCultSelect",Vector2(320,64),row.size,c93_select.bind(iid))
func c93_header() -> void:
    var left:=sprite93(body93,"idLeftUpSpr",UI+"FormMain/FormMain_chilun.png",Vector2(45.5,55.5));left.flip_h=true;left.z_index=111
    var right:=sprite93(body93,"RightGear",UI+"FormMain/FormMain_chilun.png",Vector2(575.5,55.5));right.z_index=111
    sprite93(body93,"idSelectUp",UI+"FormMain/FormMain_up.png",Vector2(320,15.5))
    var back:=button93(body93,"idNewClose",UI+"btn-back.png",UI+"btn-back.png",UI+"btn-back.png",Vector2(40,40),Vector2(65,72),close93);back.z_index=112;back.disabled=not pending93.is_empty()
    var a:=button93(body93,"idPage1",UI+"Lib/kuang_nor.png",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_nor.png",Vector2(240,74),Vector2(116,155),switch_cultivation93.bind(false));a.z_index=111;a.disabled=not pending93.is_empty();sprite93(a,"idPutongTxt",PY+"py_fh.png",Vector2(58.5,46))
    var b:=button93(body93,"idPage2",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_sel.png",UI+"Lib/kuang_sel.png",Vector2(400,74),Vector2(116,155),noop93);b.z_index=111;sprite93(b,"idPutongTxt",PY+"py_py.png",Vector2(58.5,46))
func rebuild_cultivation93() -> void:
    var c: Dictionary=c93_card(card_iid93);var cfg: Dictionary=c93_meta(c)
    var selected: bool=not c.is_empty() and not cfg.is_empty() and C93_RECIPES.has(str(int(c.get("m_card_id",0))))
    cultivation_report93={"selected":card_iid93 if selected else 0,"phase":"SELECT","generation":int(head93()["generation"])}
    sprite93(body93,"WaterBackground",PY+"peiyang_bj.png",Vector2(320,434))
    if selected: sprite93(body93,"idRoleImg","Cards/Alats/"+str(cfg["c_icon"])+"_0.png",Vector2(320,569))
    sprite93(body93,"Glass",PY+"peiyang_bl.png",Vector2(320,434))
    if selected:
        var lv: int=int(c["m_level"]);var exp: int=int(c["m_exp"]);var cap: int=int(cfg["level_max"]);var full: bool=lv>=cap
        var stats:=sprite93(body93,"idSXDi",PY+"peiyang_sxdi.png",Vector2(264,642))
        var keys: Array=["hp","att","def"];var names: Array=["生命:","攻击:","防御:"];var ids: Array=["idShengMingNum","idAttNum","idDefNum"];var icons: Array=["card_hp.png","prop-att.png","card_def.png"]
        var spec: Dictionary=C93_RECIPES[str(int(c["m_card_id"]))];var target: Dictionary=C93_CARDS[str(int(spec["target"]))];var values: Dictionary={}
        for i in range(3):
            var img:=sprite93(stats,"StatIcon"+str(i),UI+str(icons[i]),Vector2(45,35+35*i))
            var base: int=c93_stat(cfg,keys[i],lv);values[keys[i]]=base
            label93(stats,"StatCaption"+str(i),names[i],Vector2(img.position.x+40,19+35*i),Vector2(60,32),25,"00FCFF")
            label93(stats,ids[i],str(base),Vector2(img.position.x+100,19+35*i),Vector2(80,32),25,"00FCFF")
            if full:
                var inc: int=c93_stat(target,keys[i],lv)-base
                label93(stats,ids[i]+"Add","+"+str(inc) if inc>0 else "",Vector2(img.position.x+180,19+35*i),Vector2(140,32),25,"50FF58")
        var hg:=sprite93(stats,"idHGSprite",PY+"peiyang_hg.png",Vector2(45,140));label93(stats,"HGCaption","好感:",Vector2(hg.position.x+31,124),Vector2(60,32),25,"00FCFF")
        var center:=Vector2(hg.position.x+230,145);var bar:=sprite93(stats,"HGBack",PY+"peiyang_hgddi.png",center)
        var progress:=TextureProgressBar.new();progress.name="idExpProgress";progress.texture_progress=tex93(PY+"peiyang_hgdt.png");progress.position=bar.position;progress.size=bar.size;progress.max_value=10;progress.value=exp;progress.mouse_filter=Control.MOUSE_FILTER_IGNORE;stats.add_child(progress)
        label93(stats,"idLevelNum","LV"+str(lv),bar.position+Vector2(10,-7),Vector2(100,24),20,"00FCFF")
        var exp_label:=label93(stats,"idExpNum","" if full else str(exp)+"/10",bar.position+Vector2(183,-7),Vector2(100,24),20,"00FCFF");exp_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
        cultivation_report93.merge({"phase":"MATERIAL" if full else "FEED","config":int(c["m_card_id"]),"level":lv,"cap":cap,"exp":exp,"stats":values},true)
    sprite93(body93,"Frame",PY+"peiyang_di.png",Vector2(320,569))
    if not selected:
        # Static original atlas frame 08 at the source TLpyAdd anchor.
        # The remaining animation keyframes are intentionally not certified here.
        var prompt:=TextureRect.new();prompt.name="idTxCeng4";var atlas:=AtlasTexture.new();atlas.atlas=tex93("Animation/Peiyang_A_tianjia_A.png");atlas.region=Rect2(2,221,255,46);prompt.texture=atlas;prompt.size=Vector2(255,46);prompt.position=Vector2(320.5,507)-prompt.size*0.5;prompt.mouse_filter=Control.MOUSE_FILTER_IGNORE;body93.add_child(prompt)
        hit93(body93,"idSelectPeiYangBtn",Vector2(320,414),Vector2(410,419),cultivation_selector93)
    else:
        label93(body93,"idFHName",str(cfg["name"]),Vector2(100,84),Vector2(440,42),25,"FAF8ED",true)
        c93_bottom(c,cfg)
    c93_header()
func c93_bottom(c: Dictionary,cfg: Dictionary) -> void:
    var stock: Dictionary=head93()["state"]["resources"]["items"]
    var x_positions: Array=[88.0,204.25,320.5,436.75,553.0]
    if int(c["m_level"])<int(cfg["level_max"]):
        var foods:=group93(body93,"idHaoganDuButtons",Vector2.ZERO,size)
        var buttons:=group93(body93,"idHaoGanDuBuButtonsLayer",Vector2.ZERO,size)
        sprite93(foods,"idHGItem5",UI+"110x110card.png",Vector2(x_positions[4],822))
        for i in range(4):
            var key: int=7015+i;var data: Dictionary=C93_ITEMS[str(key)];var center:=Vector2(x_positions[i],822);var quantity: int=int(stock.get(str(key),0));var frame:=c93_frame(foods,"idHGItem"+str(i+1),"Items/MiniItems/"+str(data["c_icon"])+".png",center,str(data["color"]))
            if quantity==0:
                var shader:=Shader.new();shader.code="shader_type canvas_item; void fragment(){ vec4 p=texture(TEXTURE,UV); float y=dot(p.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(y),p.a); }"
                for node in frame.get_children():
                    if node.name in ["idGround","idHeadImage","idColor"]:
                        var mat:=ShaderMaterial.new();mat.shader=shader;node.material=mat
            var qty:=label93(frame,"idGaiZaoLevel",str(quantity),Vector2(35,77),Vector2(70,28),20,"FFFFFF");qty.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
            var heart:=sprite93(foods,"idHGItem"+str(i+1)+"Sprite",UI+"Marry/heart_over.png",center+Vector2(-30,60))
            label93(foods,"idHGItem"+str(i+1)+"Lab","+"+str([1,2,5,10][i]),heart.position+Vector2(20,-7),Vector2(70,30),20,"FAF8ED")
            var packet: Dictionary={"m_card_inst_id":int(c["m_card_inst_id"]),"mitem_id":key}
            var click:=hit93(buttons,"idHaoGanDuBuButtonsLayer"+str(i+1),center,Vector2(110,110),submit93.bind(2004,packet));click.disabled=not pending93.is_empty() or quote93(2004,packet).is_empty()
    else:
        var spec: Dictionary=C93_RECIPES[str(int(c["m_card_id"]))];var mat_layer:=group93(body93,"idMaterials",Vector2.ZERO,size);var index: int=0
        if int(spec["material_cfg"])!=0:
            var card_cfg: Dictionary=C93_CARDS[str(int(spec["material_cfg"]))];var available: Array=c93_materials(c,spec)
            c93_frame(mat_layer,"idItem1","Cards/head/"+str(card_cfg["c_icon"])+".png",Vector2(x_positions[0],822),str(card_cfg["color"]))
            label93(mat_layer,"idMatQty1",str(available.size())+"/1",Vector2(x_positions[0]-55,876),Vector2(110,32),24,"FFFFFF",true)
            var mat_btn:=hit93(mat_layer,"idMaterialCardTap",Vector2(x_positions[0],822),Vector2(110,110),c93_material_open)
            mat_btn.disabled=available.is_empty() or not pending93.is_empty()
            cultivation_report93["material_candidates"]=available.size();cultivation_report93["selected_material"]=material_iid93 if c93_material_fresh() else 0
            index+=1
        var item_keys: Array=spec["items"].keys();item_keys.sort()
        for key in item_keys:
            var item: Dictionary=C93_ITEMS[key];var center:=Vector2(x_positions[index],822);c93_frame(mat_layer,"idItem"+str(index+1),"Items/MiniItems/"+str(item["c_icon"])+".png",center,str(item["color"]))
            label93(mat_layer,"idMatQty"+str(index+1),str(int(stock.get(key,0)))+"/"+str(int(spec["items"][key])),center+Vector2(-55,54),Vector2(110,32),24,"FFFFFF",true);index+=1
        for empty_idx in range(index,5):
            sprite93(mat_layer,"idItem"+str(empty_idx+1),UI+"110x110card.png",Vector2(x_positions[empty_idx],822))
        var caption:=label93(body93,"idXHZYLab","消耗资源：",Vector2(190,731),Vector2(160,36),25,"FFD874")
        sprite93(body93,"CostMoneyIcon",UI+"prop-money.png",Vector2(caption.position.x+caption.size.x*0.5+85,749))
        label93(body93,"idCostMoney",str(int(spec["money"])),Vector2(370,731),Vector2(180,36),25,"FFFFFF" if int(head93()["state"]["resources"]["m_money"])>=int(spec["money"]) else "FF0000")
        var packet: Dictionary=c93_packet(c,spec);var title: String="进 化" if c93_kind(int(c["m_card_id"]))!=c93_kind(int(spec["target"])) else "培 养"
        var click:=solid_button93(body93,"idPeiYang",title,Vector2(320,937),submit93.bind(1164,packet));click.disabled=not pending93.is_empty() or packet.is_empty() or quote93(1164,packet).is_empty()
        cultivation_report93["recipe_id"]=int(spec["recipe_id"]);cultivation_report93["material_slots"]=index;cultivation_report93["packet"]=packet
func cultivation_view93() -> Dictionary:
    return {"material_picker":material_picker93.call("report") if is_instance_valid(material_picker93) else {},"projection":cultivation_report93.duplicate(true),"missing":missing93.duplicate(),"pending":pending93.duplicate(true),"active":cultivation93}

# UIComfirm.xml + UIComfirm.Show(str,nil) mode: one centered OK and close.
# No simulated server call. Revalidate the exact head and packet on confirmation.
func q2_nine93(parent: Control,id: String,rel: String,xy: Vector2,wh: Vector2) -> NinePatchRect:
    var n:=NinePatchRect.new();n.name=id;n.texture=tex93(rel);n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var m: Vector2=n.texture.get_size()/3.0
        n.patch_margin_left=int(m.x);n.patch_margin_right=int(m.x);n.patch_margin_top=int(m.y);n.patch_margin_bottom=int(m.y)
    parent.add_child(n);return n
func q2_show93(packet: Dictionary) -> void:
    if is_instance_valid(q2_confirm93) or not owner93.call("magic93_q2_enabled"): return
    var h: Dictionary=head93();q2_confirmation93={"packet":packet.duplicate(true),"generation":h["generation"],"token":h["token"]}
    q2_confirm93=group93(self,"UIComfirm",Vector2.ZERO,size);q2_confirm93.mouse_filter=Control.MOUSE_FILTER_STOP;q2_confirm93.z_index=301
    q2_nine93(q2_confirm93,"ScreenCover",UI+"screencover.png",Vector2.ZERO,size)
    var panel:=group93(q2_confirm93,"Panel",(size-Vector2(537,400))*0.5,Vector2(537,400));panel.mouse_filter=Control.MOUSE_FILTER_STOP
    q2_nine93(panel,"Background",UI+"kb-scale.png",Vector2.ZERO,panel.size)
    var title:=sprite93(panel,"idBottomBack",UI+"biaotidikuang.png",Vector2(268.5,16));title.position.y=16-title.size.y
    label93(title,"idTitleLab","提 示",Vector2.ZERO,title.size,30,"FFFFFF",true,true)
    var decor:=sprite93(panel,"BottomDecor",UI+"kb-scale_zs.png",Vector2(268.5,393));decor.position.y=393-decor.size.y
    var message: String="材料中的舰娘已在编队中,确定突破吗？"
    var msg:=label93(panel,"idRichContent",message,Vector2(108.5,90),Vector2(330,200),25,"fffbf0")
    if font93.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x>=450.0:
        msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;msg.vertical_alignment=VERTICAL_ALIGNMENT_TOP;msg.add_theme_constant_override("line_spacing",15)
    else:
        msg.position=Vector2(8,135);msg.size=Vector2(537,70);msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    solid_button93(panel,"idOk","确 定",Vector2(268.5,366),q2_accept93)
    button93(panel,"idCloseBtn",UI+"btn-closedlg.png",UI+"btn-closedlg.png",UI+"btn-closedlg.png",Vector2(488.5,10),Vector2(75,77),q2_cancel93)
func q2_cancel93() -> void:
    retire93(q2_confirm93);q2_confirm93=null;q2_confirmation93.clear()
func q2_accept93() -> void:
    var q: Dictionary=q2_confirmation93.duplicate(true);q2_cancel93()
    if q.is_empty(): return
    var h: Dictionary=head93()
    if h["generation"]!=q["generation"] or h["token"]!=q["token"]: return
    submit93(1164,q["packet"],true)

# 93D6R: UICardUpgradeResult.xml + UIPropItem.xml; private source-result page.
# The only input is an already published 1164 response and the old card snapshot.
# No receipt synthesis, mutation or second account. Local share/guide/voice are not enabled.
func r93_color(_cfg: Dictionary) -> String:
    # Same orange used by the existing cultivation selector. Exact native named color table remains evidence debt.
    return "FE8A01"
func r93_portrait(parent: Control,id: String,cfg: Dictionary,card_id: int,center: Vector2) -> void:
    var layer:=group93(parent,id,center-Vector2(55,55),Vector2(110,110))
    var c: String=str(cfg["color"])
    sprite93(layer,"idBack",UI+"110x110card.png",Vector2(55,55))
    sprite93(layer,"idGround",UI+"bj-"+c+".png",Vector2(55,55))
    sprite93(layer,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    sprite93(layer,"idColor","UIIcon/iconKuang/equie-"+c+".png",Vector2(55,55))
    var sign: int=int(card_id/10)%10
    if sign in [1,2]:
        var mark:=sprite93(layer,"idDingHun" if sign==1 else "idJieHun",UI+"Marry/"+("flower_small.png" if sign==1 else "ring_small.png"),Vector2.ZERO)
        mark.scale=Vector2(0.9,0.9);mark.position=Vector2(-5,-8)
func r93_row(parent: Control,id: String,key: String,icon: String,y: float,old_value: int,new_value: int) -> Control:
    var row:=group93(parent,id,Vector2(89,y),Vector2(360,0))
    if not icon.is_empty(): sprite93(row,"idType",UI+icon,Vector2(30,0))
    label93(row,"idValue",str(old_value),Vector2(30,-18),Vector2(120,36),24,"FFFBF0",true)
    var arrow:=sprite93(row,"Arrow",UI+"CardUpgrade/arrow-result.png",Vector2(180,0))
    arrow.pivot_offset=arrow.size*0.5;arrow.scale=Vector2(0.7,0.7)
    label93(row,"idNewValue",str(new_value),Vector2(210,-18),Vector2(120,36),24,"66FE6A",true)
    row.modulate.a=0.0
    if key=="weiwang": row.hide()
    return row
func r93_show(old_card: Dictionary,packet: Dictionary) -> void:
    result_error93="";result_witness93.clear()
    if is_instance_valid(result93): return
    var iid: int=int(packet.get("m_main_card_inst_id",0));var new_card: Dictionary=c93_card(iid)
    var old_cfg: Dictionary=c93_meta(old_card);var new_cfg: Dictionary=c93_meta(new_card)
    var spec: Dictionary=C93_RECIPES.get(str(int(old_card.get("m_card_id",0))),{})
    if iid!=int(old_card.get("m_card_inst_id",0)) or new_card.is_empty() or old_cfg.is_empty() or new_cfg.is_empty() or int(spec.get("target",0))!=int(new_card["m_card_id"]):
        result_error93="RESULT_RECEIPT_DATA";return
    var lv: int=int(old_card["m_level"])
    var old_values: Dictionary={};var new_values: Dictionary={}
    for key in ["hp","att","def"]:
        old_values[key]=c93_stat(old_cfg,key,lv);new_values[key]=c93_stat(new_cfg,key,lv)
    var catalog: RefCounted=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
    var old_data: Dictionary=catalog.call("config","Cards",int(old_card["m_card_id"]));var new_data: Dictionary=catalog.call("config","Cards",int(new_card["m_card_id"]))
    result_witness93={"iid":iid,"old_id":int(old_card["m_card_id"]),"new_id":int(new_card["m_card_id"]),"old_name":old_cfg["name"],"new_name":new_cfg["name"],"old":old_values,"new":new_values,"level":lv,"generation":int(head93()["generation"]),"source_layer":11,"fade_seconds":0.4,"starts":[0.0,0.6,1.2,1.8]}
    result93=group93(self,"UICardUpgradeResult",Vector2.ZERO,size);result93.mouse_filter=Control.MOUSE_FILTER_STOP;result93.z_index=301
    q2_nine93(result93,"ScreenCover",UI+"screencover.png",Vector2.ZERO,size)
    var panel:=group93(result93,"Panel",(size-Vector2(537,400))*0.5,Vector2(537,400));panel.mouse_filter=Control.MOUSE_FILTER_STOP
    q2_nine93(panel,"Background",UI+"kb-scale.png",Vector2.ZERO,panel.size)
    var decor:=sprite93(panel,"BottomDecor",UI+"kb-scale_zs.png",Vector2(268.5,393));decor.position.y=393-decor.size.y
    sprite93(panel,"TitleBack",UI+"title-bk.png",Vector2(268.5,34))
    var halo:=sprite93(panel,"idEffect",UI+"CardUpgrade/halo.png",Vector2(268.5,-20));halo.pivot_offset=halo.size*0.5;halo.z_index=3
    var title:=sprite93(panel,"idTitleSprite",UI+"CardUpgrade/text-peiyangchenggong.png",Vector2(268.5,0));title.z_index=4
    r93_portrait(panel,"idCard",old_cfg,int(old_card["m_card_id"]),Vector2(164,95))
    r93_portrait(panel,"idNewCard",new_cfg,int(new_card["m_card_id"]),Vector2(374,95))
    sprite93(panel,"CardArrow",UI+"CardUpgrade/arrow-result.png",Vector2(274,95))
    label93(panel,"idName",str(old_cfg["name"]),Vector2(49,148),Vector2(230,34),20,r93_color(old_cfg),true)
    label93(panel,"idNewName",str(new_cfg["name"]),Vector2(259,148),Vector2(230,34),20,r93_color(new_cfg),true)
    var hp:=r93_row(panel,"idHp","hp","card_hp.png",200,old_values["hp"],new_values["hp"])
    var att:=r93_row(panel,"idAtt","att","prop-att.png",250,old_values["att"],new_values["att"])
    var defense:=r93_row(panel,"idDef","def","card_def.png",300,old_values["def"],new_values["def"])
    var wei:=r93_row(panel,"idWei","weiwang","",315,int(old_data.get("prestige",0)),int(new_data.get("prestige",0)))
    solid_button93(panel,"idGetPrize","确 定",Vector2(268.5,365),r93_close)
    var share:=solid_button93(panel,"idShare","分 享",Vector2(268.5,365),noop93);share.hide()
    result_fade93=create_tween().set_parallel(true)
    for i in range(4):
        var row: Control=[hp,att,defense,wei][i]
        result_fade93.tween_property(row,"modulate:a",1.0,0.4).set_delay(0.6*i)
    result_spin93=create_tween();result_spin93.tween_property(halo,"rotation_degrees",200000.0,1000.0)
func r93_close() -> void:
    if not is_instance_valid(result93): return
    if result_fade93!=null and result_fade93.is_valid(): result_fade93.kill()
    if result_spin93!=null and result_spin93.is_valid(): result_spin93.kill()
    retire93(result93);result93=null

# Stage93D6S: display-only, after a published response, not during replay.
func s93_phase_response(old_card: Dictionary,packet: Dictionary) -> void:
    var iid: int=int(packet.get("m_main_card_inst_id",0))
    var new_card: Dictionary=c93_card(iid)
    var old_id: int=int(old_card.get("m_card_id",0))
    var spec: Dictionary=C93_RECIPES.get(str(old_id),{})
    if iid!=int(old_card.get("m_card_inst_id",0)) or new_card.is_empty() or int(spec.get("target",0))!=int(new_card.get("m_card_id",0)): return
    var new_id: int=int(new_card["m_card_id"])
    if PhaseBubble93.phase_key(old_id,new_id).is_empty(): return
    if not is_instance_valid(phase_bubble93):
        phase_bubble93=PhaseBubble93.new();phase_bubble93.name="idTXCeng2_Phase";phase_bubble93.size=size;add_child(phase_bubble93)
    phase_bubble93.call("play_transition",old_id,new_id,font93)
