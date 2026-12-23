extends "res://scripts/signin_a6d_dialogs.gd"
# Reuse the frozen, formal A6G7 ItemDesc renderer. Only research-specific
# binding and UIItemBase source differences are implemented here.
const ITEM_ADAPTER=preload("res://scripts/original_brain/original_formal_itemdesc_readonly_stage53.gd")
const RESEARCH_SOURCE="res://legacy_ui/original_brain/A11J2_RESEARCH_DETAIL_SOURCE.json"
const RESEARCH_BODY="res://legacy_res/UIFont/fzzy.ttf"
const RESEARCH_TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
var item_config: Dictionary={}
var metadata_view: Dictionary={}
var route_request: Dictionary={}
func _label(parent: Control,nm: String,value: String,pos: Vector2,bounds: Vector2,pt: int,clr: Color=Color.WHITE,fnt: String="") -> Label:
    var path: String=RESEARCH_BODY if fnt.is_empty() else (RESEARCH_TITLE if fnt==FONT_30 else fnt)
    if not ResourceLoader.exists(path) and not resources_missing.has(path): resources_missing.append(path)
    return super._label(parent,nm,value,pos,bounds,pt,clr,path)
func _icon(parent: Control,nm: String,path: String,at: Vector2,anchor: Vector2=Vector2(0.5,0.5),factor: float=1.0) -> TextureRect:
    var n: TextureRect=_sprite(parent,nm,"Res/"+path,Vector2.ZERO)
    n.size*=factor
    n.position=at-n.size*anchor
    return n
func _base_card(parent: Control,nm: String,_detail: Dictionary,_qty: int,pos: Vector2) -> Control:
    # UIItemBase.xml + UIItemBase.lua, not SignIn reward xN thumbnail.
    var card:=Control.new(); card.name=nm; card.position=pos; card.size=Vector2(110,110); card.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(card)
    var color: String=str(item_config["color"])
    var scroll: bool=int(item_config["item_type"])==16
    _icon(card,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    _icon(card,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    if scroll: _icon(card,"idRecipeBg","UIPlay/item-scroll-back.png",Vector2(6.5,101.5),Vector2(0,1))
    _icon(card,"idHeadImage",("Fabaos/MiniFabaos/" if scroll else "Items/MiniItems/")+str(item_config["icon"])+".png",Vector2(55,55),Vector2(0.5,0.5),0.7 if scroll else 1.0)
    var sel: TextureRect=_icon(card,"idSelect","UIPlay/110x110cover.png",Vector2(55,55)); sel.hide()
    _icon(card,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    if scroll: _icon(card,"idRecipe","UIPlay/item-scroll.png",Vector2(53,54))
    else: _icon(card,"idRecipe","UIPlay/item-liang.png",Vector2(103.5,8.5),Vector2(1,0))
    _label(card,"idNum","",Vector2(0,115),Vector2(110,28),24)
    return card
func configure_research_item(host_page: Control,iid: int) -> bool:
    if host_page==null or iid<=0 or not route.is_empty(): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(RESEARCH_SOURCE))
    if not raw is Dictionary: return false
    item_config=raw.get("materials",{}).get(str(iid),{})
    if item_config.is_empty() or int(item_config.get("item_type",-1)) not in [2,16]: return false
    # The original ItemDesc m_count defaults to zero; both count labels hidden.
    # No SignIn ledger, no real inventory, no fake quantity derived from fixture.
    metadata_view=ITEM_ADAPTER.new().call("resolve_item",iid,null)
    if not metadata_view.get("metadata_ok",false) or metadata_view.get("name")!=item_config.get("name") or metadata_view.get("ledger_status")!="UNAVAILABLE": return false
    source_item_id=iid; source_quantity=0
    _scene(host_page,"ItemDesc")
    _show_item_desc({"config_name":metadata_view["name"]},{"c_desc":" "+str(metadata_view["desc"]),"c_get":metadata_view["c_get"]},0)
    set_meta("a11j3_metadata",metadata_view.duplicate(true))
    set_meta("gameplay_authorized",false)
    return resources_missing.is_empty()
func _a6f_path_go(link: String,display_name: String) -> void:
    # No route beyond this page is certified for research yet; record original
    # link unchanged and close, as LinkOnTouch calls RemoveSelf after linkfunc.
    route_request={"target":link,"display":display_name,"action":"BLOCKED_DESTINATION_NOT_QUALIFIED","from_item_id":source_item_id,"gameplay_authorized":false}
    if is_instance_valid(host): host.set_meta("a11j3_last_path_request",route_request.duplicate(true))
    _close()
