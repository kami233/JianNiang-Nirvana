extends "res://scripts/original_brain/original_wearing_candidates_stage82a.gd"
# Source SCFormMain/SCFabaoEquip.OpenFabaoCreateList: not FabaoTabs.
# No live stock, no server send, no invented assistant recipes.
const RecipePort=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
const RecipeView=preload("res://scripts/original_brain/original_formal_research_detail_stage76b.gd")
var _recipes: RefCounted=RecipePort.new()
var _research_list: VBoxContainer
var _research_scroll: ScrollContainer
var _research_panel: Control
var _research_count: Label
var _research_rows: Array=[]
var _nav_snapshot: Array=[]

func configure(owner: Control,slot: int) -> bool:
    host=owner; target_slot=slot
    var r: Dictionary=host.call("_wearing_card")
    if r.is_empty() or not bool(host.get("_wearing_known")) or slot<0 or slot>=r["slots"].size() or host.call("wearing_route_preview",slot)!="RESEARCH_LIST": return false
    target_iid=int(r["iid"]); kind=str(r["slots"][slot]["type"])
    if not (kind in FILTER_TYPES or kind in ASSISTANTS) or not _recipes.call("load_source"): return false
    name="NativePage_WearingResearch_A11O3A"; size=host.size; mouse_filter=Control.MOUSE_FILTER_STOP; z_index=2000
    pic(self,"idBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,size.y),Vector2(0,1))
    var h: float=size.y-316.0
    _research_panel=node(self,"UIFabaoList",Vector2(0,233),Vector2(640,h))
    var mid:=NinePatchRect.new(); mid.name="idMidSprite"; mid.texture=host.call("_tex","UIPlay/beijing-mid.png") as Texture2D; mid.size=_research_panel.size; mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    _research_panel.add_child(mid)
    pic(_research_panel,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-59),Vector2(0.5,0))
    pic(_research_panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    lab(_research_panel,"idMainTitle","研 制",Vector2(325,-27),30,"FFFFFF",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    btn(_research_panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),Callable(self,"close_page"))
    var assistant: bool=kind in ASSISTANTS
    # idFabaoEquip is NOT in m_showItems. XML defaults, not wearing -65/-190 override.
    var bar: Control=node(_research_panel,"idFilterNode",Vector2(24,70-43),Vector2(590,43)); bar.clip_contents=true
    var title_view: Control=node(bar,"idTitleView2" if assistant else "idTitleView",Vector2(-5 if assistant else (-95 if kind=="dd" else 0),0),Vector2(580 if assistant else 665,43))
    var names: Array=["所有","攻击","抗性","耐久"] if assistant else FILTER_NAMES
    var prefix: String="UICellBack/" if assistant else "UIPlay/EquipList/"
    var step: float=145.0 if assistant else 95.0
    # Independent getIndexByType does not map xb/yb/tb; highlights All.
    var selected: int=0 if assistant else FILTER_TYPES.find(kind)+1
    for i in range(names.size()):
        var cell: Control=node(title_view,"FabaoClass_"+str(i),Vector2(i*step,0),Vector2(step,43))
        pic(cell,"idImage",prefix+("btn_fabaoleibie_sel.png" if i==selected else "btn_fabaoleibie_dis.png"),Vector2(step*0.5,21.5))
        lab(cell,"idFuncName",names[i],Vector2(step*0.5,21.5),24,"FFEABD" if i==selected else "AFAFAF")
    bar.set_meta("source_touch_enabled",false); bar.set_meta("source_arrows_visible",false)
    _research_scroll=ScrollContainer.new(); _research_scroll.name="idView"; _research_scroll.position=Vector2(0,78); _research_scroll.size=Vector2(640,h-108); _research_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; _research_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; _research_scroll.clip_contents=true; _research_panel.add_child(_research_scroll)
    _research_list=VBoxContainer.new(); _research_list.name="idChildView2" if assistant else "idChildView"; _research_list.add_theme_constant_override("separation",0); _research_list.custom_minimum_size=Vector2(640,0); _research_scroll.add_child(_research_list)
    var count_bg: TextureRect=pic(_research_panel,"idCountSprite","UIPlay/CardList/count.png",Vector2(255,h+2),Vector2(0,1))
    _research_count=lab(count_bg,"idTotalNum","",count_bg.size*0.5,20,"cfa657")
    node(_research_panel,"idBottom",Vector2(0,h-15),Vector2(640,120)).hide()
    _refresh_research_rows()
    _enter_nav_scope()
    return true

func source_research_weight(cfg: Dictionary,st: int) -> float:
    var w: float=float({"orange":2000,"purple":1500,"blue":1000,"green":500,"white":100}.get(cfg.get("color"),0))
    if st==3: w+=1500.0
    # CreateFabaoInfo(itemid,1) is a config at level 1 with no host.
    if str(cfg.get("skill",""))==kind: w+=10000.0
    return w+0.01+float(int(cfg.get("id",0)))*0.000001

func _refresh_research_rows() -> void:
    for old in _research_list.get_children(): _research_list.remove_child(old); old.queue_free()
    var nothing: Node=_research_panel.get_node_or_null("idNothing")
    if nothing!=null: _research_panel.remove_child(nothing); nothing.queue_free()
    cells.clear(); _research_rows.clear()
    var data: Dictionary=_recipes.get("data")
    for key in data.get("rows",{}):
        var rec: Dictionary=data["rows"][key]
        var cfg: Dictionary=rec["config"]
        if int(rec["show"])!=1 or str(cfg["element_type"])!=kind: continue
        var fid: int=int(key); var st: int=_recipes.call("state",fid,_route_counts,_route_stock_known)
        _research_rows.append({"id":fid,"state":st,"weight":source_research_weight(cfg,st)})
    _research_rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else int(a["id"])<int(b["id"]))
    var ids: Array=[]
    for rec in _research_rows:
        var fid: int=int(rec["id"]); var st: int=int(rec["state"])
        var row:=Control.new(); row.name="Recipe_"+str(fid); row.custom_minimum_size=Vector2(640,128); row.mouse_filter=Control.MOUSE_FILTER_IGNORE; _research_list.add_child(row)
        render_row(row,{"m_fabao_id":fid,"m_fabao_inst_id":0,"m_level":1,"m_host":0,"m_enchant_level":0},false,true)
        row.set_meta("config_id",fid); row.set_meta("research_state",st)
        var message: String=str({3:"可研制",2:"材料不足",0:"没有图纸",4:"缺少图纸",-2:"未核验"}.get(st,"有BUG"))
        lab(row,"idCreateNotEnough",message,Vector2(525,85),25,"FFD15F" if st==3 else ("D9D9D9" if st==-2 else "FF000C"))
        if st==4: (row.get_node("idBack") as TextureRect).texture=host.call("_tex","UICellBack/cellBack_Style1_dis.png") as Texture2D
        var hit:=Button.new(); hit.name="idRecipeTap"; hit.flat=true; hit.size=Vector2(640,128); hit.focus_mode=Control.FOCUS_NONE; hit.disabled=st not in [2,3]; row.add_child(hit); hit.pressed.connect(Callable(self,"open_recipe").bind(fid))
        cells[fid]=row; ids.append(fid)
    if ids.is_empty(): lab(_research_panel,"idNothing","当前没有可进行此操作的装备",Vector2(320,_research_panel.size.y*0.5),30,"FF0000")
    _research_count.text=str(ids.size()); _research_scroll.scroll_vertical=0
    _report={"mode":"SOURCE_SLOT_RESEARCH","card":target_iid,"slot":target_slot,"kind":kind,"ids":ids,"stock_known":_route_stock_known,"filter_bottom":70.0,"view_height":_research_scroll.size.y,"filter_locked":true,"bottom_visible":false,"gameplay_authorized":false}
    print("A11O3A_RESEARCH_REPORT "+JSON.stringify(_report))

func _valid_context() -> bool:
    return not _closed and is_instance_valid(host) and bool(host.get("_wearing_known")) and int(host.call("_wearing_card").get("iid",-1))==target_iid and host.call("wearing_route_preview",target_slot)=="RESEARCH_LIST"

func bind_research_stock_fixture(money: int,counts: Dictionary) -> bool:
    if not _valid_context() or is_instance_valid(_route_child): return false
    # All 48 shown recipes use type-2 items; an explicitly complete fixture is required.
    var ok: bool=bind_internal_stock_fixture(money,counts)
    _refresh_research_rows()
    return ok

func open_recipe(fid: int) -> bool:
    if not _valid_context() or is_instance_valid(_route_child): return false
    last_route={"ok":false,"config_id":fid,"card":target_iid,"slot":target_slot,"gameplay_authorized":false}
    if not cells.has(fid): return _route_reject("NOT_VISIBLE_RECIPE")
    if not _route_stock_known: return _route_reject("MATERIAL_STOCK_UNKNOWN")
    var row: Dictionary=_recipes.call("preview",fid,_route_counts,true)
    if int(row.get("state",0)) not in [2,3]: return _route_reject("SOURCE_DETAIL_STATE_BLOCKED")
    var v: Control=RecipeView.new(); add_child(v)
    if not bool(v.call("configure",row,_route_money)):
        remove_child(v); v.queue_free(); return _route_reject("SOURCE_VIEW_BLOCKED")
    _route_child=v; v.connect("close_requested",Callable(self,"close_internal_route"))
    if _gdba_ready() and _gdbb_research_allowed(row):
        v.call("enable_o8f_make",true)
        v.connect("o8f_make_intent",Callable(self,"_gdba_upgrade_intent").bind(v))
    _research_panel.hide()
    last_route["ok"]=true; last_route["reason"]="SOURCE_CHILD_READONLY"
    return true

# Original m_hideBottomMenu stays false for this list. Keep the existing primary
# bottom nav visible above this full-canvas adapter; never reveal hidden shortcuts.
func _enter_nav_scope() -> void:
    var shell: Node=host
    while shell!=null and not shell.has_method("_a11o1bb_shell_role"): shell=shell.get_parent()
    if shell==null: return
    for item in shell.get_children():
        if not item is CanvasItem: continue
        var n: CanvasItem=item as CanvasItem
        if shell.call("_a11o1bb_shell_role",n)!="primary": continue
        var old: int=n.z_index; var raised: int=mini(4096,old+3000)
        _nav_snapshot.append({"node":n,"z":old,"raised":raised}); n.z_index=raised
    print("A11O3A_NAV_SCOPE primary="+str(_nav_snapshot.size()))

func _restore_nav_scope() -> void:
    for rec in _nav_snapshot:
        var n: CanvasItem=rec["node"] as CanvasItem
        # Outer shell may already have restored its own snapshot. Do not overwrite it.
        if is_instance_valid(n) and n.z_index==int(rec["raised"]): n.z_index=int(rec["z"])
    _nav_snapshot.clear()

func close_page() -> void:
    if _closed: return
    if is_instance_valid(_route_child): close_internal_route(); return
    _restore_nav_scope()
    super.close_page()

func _exit_tree() -> void:
    _restore_nav_scope()

const GDBB_VISIBLE={1221111001:221111001,1221112001:221112001,1221121001:221121001,1221122001:221122001,1221131001:221131001,1221132001:221132001,1221141001:221141001,1221142001:221142001,1221161001:221161001,1221162001:221162001,1222211001:222211001,1222212001:222212001,1222241001:222241001,1222242001:222242001,1222251001:222251001,1222252001:222252001,1223311001:223311001,1223312001:223312001,1223331001:223331001,1223332001:223332001,1223341001:223341001,1223342001:223342001,1223351001:223351001,1223352001:223352001,1223361001:223361001,1223362001:223362001,1224411001:224411001,1224412001:224412001,1224441001:224441001,1224442001:224442001,1224461001:224461001,1224462001:224462001,1225141001:225141001,1225142001:225142001,1225151001:225151001,1225152001:225152001,1225161001:225161001,1225161002:225161002,1225162001:225162001,1225162002:225162002,1226511001:226511001,1226512001:226512001,1226541001:226541001,1226542001:226542001,1226551001:226551001,1226552001:226552001,1226561002:226561002,1226562002:226562002}
func _gdbb_research_allowed(row: Dictionary) -> bool:
    var rid: int=int(row.get("recipe_id",0))
    var target: int=int(row.get("target_id",0))
    if GDBB_VISIBLE.get(rid,0)!=target or target<=0 or int(row.get("show",0))!=1 or str(row.get("config",{}).get("element_type",""))!=kind or kind not in FILTER_TYPES: return false
    var spec: Dictionary=GDBAReplay.MAKE_RECIPES.get(rid,{})
    return not spec.is_empty() and int(spec["target"])==target and not spec["upgrade"] and int(spec["material_count"])==0 and int(spec["money"])==int(row.get("money",-1))
func _gdba_operation(child: Control) -> Dictionary:
    if _gdba_dispatch.get("code")!=1059 or not _gdba_ready() or not _valid_context() or not is_instance_valid(child) or child!=_route_child or child.get_parent()!=self or child.get_script()!=RecipeView or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return {}
    if not child.get("_o8f_enabled") or not child.get("_o8f_dispatching") or child.call("_has_child_detail"): return {}
    var state: Dictionary=host.get("_o7c_state")
    var row: Dictionary=child.get("bound")
    var target: int=int(row.get("target_id",0))
    if not cells.has(target) or not _gdbb_research_allowed(row) or row!=_recipes.call("preview",target,state["counts"],true) or int(row.get("state",0))!=3 or int(state["money"])<int(row["money"]): return {}
    return {"code":1059,"packet":{"m_recipe_id":int(row["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}}
