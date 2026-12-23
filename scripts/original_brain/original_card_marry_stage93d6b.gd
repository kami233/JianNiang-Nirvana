extends "res://scripts/original_brain/original_growth_label_source_stage93.gd"
signal request_issued(intent: Dictionary)
signal marriage_closed(published: bool)
var _owner93: RefCounted
var _iid93: int=0
var _generation93: int=0
var _token93: String=""
var _spec93: Dictionary={}
var _packet93: Dictionary={}
var _intent93: Dictionary={}
var _published93: bool=false
var _panel93: Control
var _yes93: TextureButton
var _cancel93: TextureButton
var _back93: TextureButton
const MARRY_ITEM_NAMES93={"520000001":"祝福的玫瑰","520000002":"朴素的银戒","530000001":"幸福的玫瑰","530000002":"华丽的钻戒"}
func bind_marry(owner: RefCounted,iid: int) -> bool:
    if owner==null or OS.get_environment("JN_O13_STAGE93D6B_EXPLICIT_TEST")!="1": return false
    var head: Dictionary=owner.call("account_view")
    if head.get("real_player_bound",true) or int(head.get("master_blocked",0))!=14: return false
    var spec: Dictionary=owner.call("growth93_d4_spec",iid)
    if spec.get("kind") not in ["engagement","wedding"] or int(spec.get("material_cfg",-1))!=0 or int(spec.get("money",-1))!=0 or spec.get("items",{}).size()!=2: return false
    for key in spec["items"]:
        if not MARRY_ITEM_NAMES93.has(str(key)): return false
    _owner93=owner;_iid93=iid;_generation93=int(head["generation"]);_token93=str(head["token"]);_spec93=spec.duplicate(true)
    _packet93={"m_forms":[],"m_main_card_inst_id":iid,"m_make_item":{"m_card_inst_id":[iid],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":int(spec["recipe_id"])}}
    name="UICardMarry";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    _render_marry93(head["state"]);return _missing.is_empty()
func _container93(parent: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new();n.name=id;n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(n);return n
func _marry_button93(id: String,t: String,center: Vector2,action: Callable) -> TextureButton:
    var b: TextureButton=_button(_panel93,id,"UIPlay/btn-1-nor.png",center,Vector2(172,64),action)
    b.pivot_offset=b.size*0.5;b.scale=Vector2(0.8,0.8)
    b.texture_pressed=_tex("UIPlay/btn-1-sel.png");b.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _label(b,"idText",t,Vector2.ZERO,b.size,30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true);return b
func _render_marry93(state: Dictionary) -> void:
    var cover:=TextureRect.new();cover.name="ScreenCover";cover.texture=_tex("UIPlay/screencover.png");cover.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;cover.stretch_mode=TextureRect.STRETCH_SCALE;cover.size=size;cover.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(cover)
    _panel93=_container93(self,"MarriagePanel",Vector2(70,369),Vector2(500,400))
    var bg: TextureRect=_sprite(_panel93,"idMarryBg","UIPlay/Marry/bg.png",Vector2.ZERO,0.93);bg.position=Vector2(250-bg.size.x*0.5,393-bg.size.y)
    var wedding: bool=_spec93["kind"]=="wedding"
    _label(_panel93,"idName_jiehun" if wedding else "idName_dinghun","结 婚" if wedding else "订 婚",Vector2(150,-25),Vector2(200,40),25,"FFFFFF","UIFont/25haohan.fnt",true)
    _sprite(_panel93,"idJieHunTitle" if wedding else "idDingHunTitle","UIPlay/Marry/"+("jiehun_title.png" if wedding else "dinghun_title.png"),Vector2(250,95),0.93)
    var keys: Array=_spec93["items"].keys();keys.sort()
    for i in range(2):
        var k: String=str(keys[i]);var have: int=int(state["resources"]["items"].get(k,0));var need: int=int(_spec93["items"][k])
        var cell: Control=_container93(_panel93,"idItem"+str(i+1),Vector2(102+i*185,145),Vector2(110,110));cell.pivot_offset=Vector2(55,55);cell.scale=Vector2(0.8,0.8)
        cell.set_meta("item_id",int(k));cell.set_meta("owned",have);cell.set_meta("required",need)
        _sprite(cell,"idBack","UIPlay/110x110card.png",Vector2(55,55));_sprite(cell,"idGround","UIPlay/bj-purple.png",Vector2(55,55));_sprite(cell,"idHeadImage","Items/MiniItems/"+k+".png",Vector2(55,55));_sprite(cell,"idColor","UIIcon/iconKuang/equie-purple.png",Vector2(55,55))
        var num: Label=_label(cell,"idNum",str(have)+"/",Vector2(0,105),Vector2(100,40),24,"FFFFFF","",true)
        var second: Label=_label(cell,"idSecondNum",str(need),Vector2.ZERO,Vector2(1,40),24,"FFFFFF","",true)
        var font: Font=num.get_theme_font("font");var width: float=font.get_string_size(num.text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x;var width2: float=font.get_string_size(second.text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
        num.size=Vector2(width,40);num.position=Vector2(50-width*0.5,105);second.size=Vector2(width2,40);second.position=Vector2(50+width*0.5,105)
    _yes93=_marry_button93("idYes","确 定",Vector2(150,348),_submit_marry93)
    _cancel93=_marry_button93("idCancel","取 消",Vector2(350,348),_close_marry93)
    _back93=_button(_panel93,"idBack","UIPlay/Marry/close_hover.png",Vector2(460,5),Vector2(87,87),_close_marry93);_back93.texture_pressed=_tex("UIPlay/Marry/close.png");_back93.texture_disabled=_back93.texture_pressed
    _yes93.disabled=_owner93.call("growth93_d4_quote",_packet93,_generation93,_token93).is_empty()
func _submit_marry93() -> void:
    if not _intent93.is_empty() or _published93: return
    var intent: Dictionary=_owner93.call("growth93_d4_issue",_packet93,_generation93,_token93)
    if intent.is_empty(): return
    _intent93=intent;_yes93.disabled=true;_cancel93.disabled=true;_back93.disabled=true;request_issued.emit(intent.duplicate(true))
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O13_STAGE93D6B_HOLD_TEST")!="1" and not _intent93.is_empty():
        var mr: Dictionary=accept_marry93(str(_intent93["ticket"]),1164,122,1,null)
        if not mr.get("published",false):
            _intent93.clear();_yes93.disabled=false;_cancel93.disabled=false;_back93.disabled=false
func _close_marry93() -> void:
    if _intent93.is_empty(): marriage_closed.emit(false)
func accept_marry93(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _intent93.is_empty() or _intent93.get("ticket")!=ticket or request_code!=1164 or dest!=122: return {"ok":false,"reason":"93D6B_CORRELATION"}
    var r: Dictionary=_owner93.call("growth93_d4_accept",ticket,request_code,dest,response_code,body)
    if r.get("published",false):
        _published93=true;_intent93.clear();marriage_closed.emit(true)
    elif r.get("reason")=="93D4_REMOTE_NG":
        _intent93.clear();_yes93.disabled=false;_cancel93.disabled=false;_back93.disabled=false
    return r
func marriage_report93() -> Dictionary:
    return {"iid":_iid93,"spec":_spec93.duplicate(true),"intent":_intent93.duplicate(true),"published":_published93,"missing":_missing.duplicate(),"generation":_generation93}
