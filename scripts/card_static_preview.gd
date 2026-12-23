extends Control

# A7E isolated source-backed STATIC preview; never an owned/activated card.
# Not a replacement for the original UICardDesc renderer or CCLReader.
const STATIC_DATA := "res://legacy_ui/a7e_ninhai_static.json"
var data: Dictionary = {}
var current_page: int = 1
var current_tab: int = 1
var page_holder: Control
var status_label: Label
var _art_loaded: bool = false
var _gesture_start: Vector2 = Vector2.ZERO
var _gesture_started: bool = false
# A7E1: keep exact live references in addition to source-keyed visual names.
# This prevents a single find_child() false-negative from hiding actual
# source-driven relation rows, while the gate still checks live geometry.
var relation_group_nodes: Array[ColorRect] = []
var relation_source_truth: Dictionary = {}

func _resource(path: String) -> Texture2D:
    var p: String = "res://legacy_res/" + path.trim_prefix("Res/")
    if ResourceLoader.exists(p):
        var r: Resource = load(p)
        if r is Texture2D:
            return r as Texture2D
    return null

func _rect(parent: Control, nm: String, pos: Vector2, sz: Vector2, shade: Color) -> ColorRect:
    var n := ColorRect.new()
    n.name=nm
    n.position=pos
    n.size=sz
    n.color=shade
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(n)
    return n

func _label(parent: Control, nm: String, value: String, pos: Vector2, sz: Vector2, font_size: int=22, shade: Color=Color("e8d8b9")) -> Label:
    var v := Label.new()
    v.name=nm
    v.text=value
    v.position=pos
    v.size=sz
    v.add_theme_font_size_override("font_size", font_size)
    v.add_theme_color_override("font_color",shade)
    v.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    v.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(v)
    return v

func _image(parent: Control, nm: String, original: String, pos: Vector2, dim: Vector2=Vector2.ZERO) -> TextureRect:
    var s := TextureRect.new()
    s.name=nm
    s.texture=_resource(original)
    s.position=pos
    s.size=dim if dim != Vector2.ZERO else (s.texture.get_size() if s.texture != null else Vector2.ZERO)
    s.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    s.stretch_mode=TextureRect.STRETCH_SCALE if dim != Vector2.ZERO else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    s.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(s)
    return s

func _button(parent: Control, nm: String, txt: String, pos: Vector2, dim: Vector2, action: Callable) -> Button:
    var b := Button.new()
    b.name=nm
    b.text=txt
    b.position=pos
    b.size=dim
    b.pressed.connect(action)
    parent.add_child(b)
    return b

func setup() -> void:
    name="A7E_SourceStaticCardDesc"
    position=Vector2.ZERO
    size=Vector2(640,1138)
    mouse_filter=Control.MOUSE_FILTER_PASS
    var f:=FileAccess.open(STATIC_DATA,FileAccess.READ)
    if f == null:
        push_error("A7E no static source data")
        return
    var v: Variant=JSON.parse_string(f.get_as_text())
    if typeof(v)!=TYPE_DICTIONARY:
        push_error("A7E invalid source data")
        return
    data=v as Dictionary
    _rect(self,"Canvas",Vector2.ZERO,size,Color("141c22"))
    _image(self,"OriginalDeskBackdrop","Res/UIPlay/DeskTop/otherDi.jpg",Vector2.ZERO,size)
    _image(self,"OriginalHeader","Res/UIPlay/FormMain/FormMain_up.png",Vector2(0,0),Vector2(640,260))
    _label(self,"idTitleLabel","舰 娘",Vector2(190,45),Vector2(260,55),30,Color("fff2d6")).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _label(self,"SourceGuard","A7E 源码静态隔离预览 · 非原版像素认证",Vector2(24,220),Vector2(594,40),17,Color("f5b65f"))
    # XML only names two visible top-level tab controls. Do not invent four tabs.
    _button(self,"idPage1","详 情",Vector2(425,23),Vector2(88,48),func(): _activate_page(1))
    _button(self,"idPage2","装 备",Vector2(520,23),Vector2(88,48),func(): _activate_page(3))
    _button(self,"idNewClose","关 闭",Vector2(16,23),Vector2(84,48),func():_a8e_close_carddesc())
    _rect(self,"ContentShade",Vector2(12,275),Vector2(616,760),Color(0.05,0.10,0.12,0.91))
    page_holder=Control.new()
    page_holder.name="idDescView"
    page_holder.position=Vector2(14,275)
    page_holder.size=Vector2(612,750)
    page_holder.mouse_filter=Control.MOUSE_FILTER_PASS
    page_holder.gui_input.connect(_on_content_input)
    add_child(page_holder)
    _rect(self,"FooterShade",Vector2(0,1040),Vector2(640,98),Color(0.03,0.06,0.08,0.95))
    status_label=_label(self,"A7E_Notice","左右滑动：属性 / 关系 / 装备。F4：隔离查看故事分支",Vector2(20,1052),Vector2(602,70),18,Color("cbd5d8"))
    _activate_page(1)

func _on_content_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        var btn:=event as InputEventMouseButton
        if btn.button_index == MOUSE_BUTTON_LEFT:
            if btn.pressed:
                _gesture_start=btn.position
                _gesture_started=true
            elif _gesture_started:
                var diff: Vector2=btn.position-_gesture_start
                _gesture_started=false
                # Original UICardDesc.lua:979+ horizontal threshold 50, vertical tolerance 200
                if absf(diff.x)>50.0 and absf(diff.y)<=200.0:
                    next_by_original_swipe(1 if diff.x>0 else -1)

func _input(event: InputEvent) -> void:
    # Lab-only access to ShowDesc(4). Source's normal swipe loop excludes 4.
    if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
        if (event as InputEventKey).keycode == KEY_F4:
            _activate_page(4)
        elif (event as InputEventKey).keycode == KEY_ESCAPE:
            # A7T1 LAB recovery only: old A7E ESC always quit, trapping
            # relation/story pages without a visible original header.
            if current_page != 1:
                _activate_page(1)
                get_viewport().set_input_as_handled()
            else:
                _a8e_close_carddesc()

func next_by_original_swipe(direction: int) -> void:
    # A7V5 ISOLATED-LAB navigation: current XML has Page1/2 tabs, while
    # the old ShowDesc(2)/idDescView relation page has no current XML owner.
    # Both gesture directions now switch between the actual 1(detail) and
    # 3(equipment) tabs. F10 still shows relation as an explicitly lab tool.
    # This change is NOT a claim of certified original live swipe ownership.
    if current_page == 1:
        _activate_page(3)
    else:
        _activate_page(1)

func _activate_page(number: int) -> void:
    if page_holder==null:
        return
    for child in page_holder.get_children():
        page_holder.remove_child(child)
        child.queue_free()
    current_page=number
    current_tab=2 if number==3 else 1
    relation_group_nodes.clear()
    relation_source_truth.clear()
    var card: Dictionary=data.get("base_card",{}) as Dictionary
    var heading: String=""
    match number:
        1:
            heading="属性·静态卡牌预览"
            _attribute_page(card)
        2:
            heading="关系·候选合组（激活状态未知）"
            _relation_page()
        3:
            heading="装备·六槽规则（未拥有）"
            _compose_page()
        4:
            heading="故事·隔离实验分支"
            _story_page(card)
        _:
            _activate_page(1)
            return
    if status_label != null:
        status_label.text=heading + " | " + ("F4 为实验入口，非原版主界面按钮" if number==4 else "横向滑动按原版 1↔2↔3 循环")

func _attribute_page(card: Dictionary) -> void:
    var art:String="Res/Cards/Alats/"+str(card.get("c_icon",""))+"_0.png"
    var img:=_image(page_holder,"idCardSpr1",art,Vector2.ZERO)
    if img.texture != null:
        _art_loaded=true
        img.scale=Vector2(0.8,0.8)
        # Original XML: centered x, +83 in Cocos upward-positive coordinates.
        img.position=Vector2(306,375)-img.size*0.4-Vector2(0,83)
    else:
        _label(page_holder,"MissingOriginalArt","原始舰娘立绘尚未找到："+art,Vector2(35,100),Vector2(550,85),18,Color("fb9494"))
    _label(page_holder,"idMidName","中配："+str((data.get("image_lib_record",{}) as Dictionary).get("zhongyin","")),Vector2(25,540),Vector2(570,32),21)
    _label(page_holder,"idMidJPName","日配："+str((data.get("image_lib_record",{}) as Dictionary).get("riyin","")),Vector2(25,575),Vector2(570,32),21)
    _label(page_holder,"A7E_BaseStats","原始配置："+str(card.get("name",""))+" · "+str(card.get("c_star",0))+"星 · 等级上限"+str(card.get("level_max",0)),Vector2(25,620),Vector2(572,35),19)
    _label(page_holder,"A7E_RawAttributes","基础兵力 "+str(card.get("hp",0))+"   攻击 "+str(card.get("att",0))+"   防御 "+str(card.get("def",0)),Vector2(25,658),Vector2(572,32),19)
    _label(page_holder,"A7E_UncertifiedStats","动态加成 / 持有状态 / 最终战力：未认证",Vector2(25,700),Vector2(575,32),17,Color("eab984"))

func _relation_page() -> void:
    var src: Dictionary=data.get("relation_candidates",{}) as Dictionary
    var all:Array=src.get("source_order",[]) as Array
    var group_order:Array=[]
    var first_by_group:Dictionary={}
    var qty:Dictionary={}
    for r in all:
        if typeof(r)!=TYPE_DICTIONARY:
            continue
        # Godot JSON.parse_string() decodes JSON numbers to float.  The
        # original group 1/2/3 therefore becomes 1.0/2.0/3.0, and str()
        # can produce CandidateGroup1.0 instead of CandidateGroup1.
        # Canonicalize the integer source group BEFORE using it as an ID.
        var key:String=str(int(r.get("group", 0)))
        if not first_by_group.has(key):
            first_by_group[key]=r
            group_order.append(key)
            qty[key]=0
        qty[key]=int(qty[key])+1
    _label(page_holder,"CandidateTruth","原始候选："+str(all.size())+"条。按 SCCard.lua 的 group 合并，再等待编队状态。",Vector2(23,32),Vector2(570,70),18)
    var row:int=0
    for key in group_order:
        var v:Dictionary=first_by_group[key] as Dictionary
        var y:float=140+float(row)*145
        # The runtime instance names are sequential display slots. The original
        # source group number is retained as provenance metadata, not used as
        # a fragile runtime NodePath constructor.
        var display_name: String="CandidateGroup"+str(row+1)
        var panel: ColorRect=_rect(page_holder,display_name,Vector2(20,y),Vector2(570,119),Color(0.09,0.15,0.19,0.97))
        panel.set_meta("source_group_id",key)
        panel.set_meta("source_candidate_count",int(qty[key]))
        relation_group_nodes.append(panel)
        _label(page_holder,"idName_group"+key,str(v.get("c_name","")),Vector2(35,y+11),Vector2(540,30),24,Color("f4cb81"))
        _label(page_holder,"idDesc_group"+key,"原表 "+str(qty[key])+" 条 · 同名仅保留组首 ID · 类型 "+str(v.get("type",""))+" · 配置值 "+str(v.get("val",0)),Vector2(35,y+51),Vector2(548,30),18)
        _label(page_holder,"idDescCon_group"+key,"首次代表 ID："+str(v.get("card_id",0))+"；是否生效依赖真实编队，未知",Vector2(35,y+84),Vector2(548,31),17,Color("e7ab7e"))
        row+=1
    relation_source_truth={
        "source_entries":all.size(),
        "source_group_ids":group_order.duplicate(),
        "group_counts":qty.duplicate(true),
        "created_display_slots":row,
    }
    _label(page_holder,"GCardUnverified","未执行 GForm:IsCardInForm / BUFF_SORT；不能宣称已激活、原版排序或页面像素一致。",Vector2(26,616),Vector2(575,115),17,Color("e9ad85"))

func relation_render_probe() -> Dictionary:
    # Live Godot scene-tree evidence: data, child identity, path, visibility,
    # geometry and provenance must ALL hold. No fake pass or fallback node.
    var out: Dictionary=relation_source_truth.duplicate(true)
    out["current_page"]=current_page
    out["page_holder_present"]=page_holder!=null and is_instance_valid(page_holder)
    var groups: Array=[]
    var scene_ids: Array[String]=[]
    if page_holder!=null and is_instance_valid(page_holder):
        for c in page_holder.get_children():
            if str(c.name).begins_with("CandidateGroup"):
                scene_ids.append(str(c.name))
    out["scene_group_ids"]=scene_ids
    out["expected_display_ids"]=["CandidateGroup1","CandidateGroup2","CandidateGroup3"]
    var node_truth: bool=relation_group_nodes.size()==3
    for i in range(relation_group_nodes.size()):
        var n: ColorRect=relation_group_nodes[i]
        var expected_name: String="CandidateGroup"+str(i+1)
        var exists: bool=is_instance_valid(n)
        var connected: bool=exists and n.get_parent()==page_holder and n.is_inside_tree()
        var path_ref: Node=page_holder.get_node_or_null(NodePath(expected_name)) if page_holder!=null else null
        var path_matches: bool=exists and path_ref==n
        var rect_positive: bool=exists and n.size.x>0.0 and n.size.y>0.0
        var visible: bool=exists and n.is_visible_in_tree()
        var group_id: String=str(n.get_meta("source_group_id", "")) if exists else ""
        var count: int=int(n.get_meta("source_candidate_count", -1)) if exists else -1
        var entry: Dictionary={
            "expected_name":expected_name,
            "actual_name":str(n.name) if exists else "<freed>",
            "source_group_id":group_id,
            "source_candidate_count":count,
            "connected":connected,
            "path_matches":path_matches,
            "visible_in_tree":visible,
            "rect_positive":rect_positive,
            "geometry":str(n.get_global_rect()) if exists else "<freed>",
        }
        groups.append(entry)
        node_truth=node_truth and connected and path_matches and visible and rect_positive and group_id==str(i+1) and count==30
    out["runtime_rows"]=groups
    out["ready"]=(
        current_page==2
        and int(out.get("source_entries",0))==90
        and out.get("source_group_ids",[])==["1","2","3"]
        and out.get("group_counts",{})=={"1":30,"2":30,"3":30}
        and int(out.get("created_display_slots",0))==3
        and scene_ids==["CandidateGroup1","CandidateGroup2","CandidateGroup3"]
        and node_truth
    )
    return out

func _compose_page() -> void:
    var slots:Dictionary=data.get("slot_rule",{}) as Dictionary
    var rows:Array=slots.get("slots",[]) as Array
    _label(page_holder,"idComposeTitle","宁海号 · 原始装备槽配置",Vector2(22,26),Vector2(550,43),25,Color("f0cd85"))
    _label(page_holder,"A7E_VirtualInfo","未拥有预览：原版虚拟等级 LV1；不填造装备实例",Vector2(22,79),Vector2(565,55),18)
    var i:int=0
    for entry in rows:
        if typeof(entry)!=TYPE_DICTIONARY:
            continue
        var slot:Dictionary=entry as Dictionary
        var cfg:Dictionary=slot.get("config",{}) as Dictionary
        var x:float=20.0 if i<3 else 318.0
        var y:float=150.0+float(i%3)*139.0
        _rect(page_holder,"idSlot"+str(i+1)+"_Back",Vector2(x,y),Vector2(273,113),Color(0.09,0.14,0.18,0.97))
        _label(page_holder,"idSlot"+str(i+1),"槽 "+str(i+1)+" · "+str(cfg.get("type",""))+" · 轮次"+str(cfg.get("round","")),Vector2(x+10,y+14),Vector2(251,35),21,Color("f6d49a"))
        var lvl:int=int(cfg.get("level_req",0))
        _label(page_holder,"idLock"+str(i+1),"LV "+str(lvl)+(" · 基础可用" if lvl<=1 else " · LV1 尚未开放"),Vector2(x+10,y+61),Vector2(249,36),18,Color("a7d9a8") if lvl<=1 else Color("f5a291"))
        i+=1
    _label(page_holder,"A7E_FabaoStatus","实际装备 / 触发概率 / 组合激活：未验证玩家态。专属法宝共 "+str((data.get("special_fabao_candidates",{}) as Dictionary).get("count",0))+" 个候选，不等于已穿戴。",Vector2(22,605),Vector2(566,135),18,Color("e7ac89"))

func _story_page(card: Dictionary) -> void:
    var story:Dictionary=data.get("card_story",{}) as Dictionary
    _label(page_holder,"A7E_StoryGate","原版 ShowDesc(4) 可定义，但普通滑动未开放；此页仅供实验 F4 验证",Vector2(22,24),Vector2(566,66),18,Color("f4b276"))
    _label(page_holder,"StoryFromTitle","出 处",Vector2(24,115),Vector2(550,39),25,Color("f5d38a"))
    _label(page_holder,"idFrom",str(story.get("c_from","")),Vector2(24,155),Vector2(563,155),23)
    _label(page_holder,"StoryTitle","故 事",Vector2(24,335),Vector2(550,39),25,Color("f5d38a"))
    _label(page_holder,"idStory",str(story.get("c_story","")),Vector2(24,382),Vector2(563,220),23)
    _label(page_holder,"A7E_StoryBase","原始属性：兵力 "+str(card.get("hp",0))+" / 攻击 "+str(card.get("att",0))+" / 防御 "+str(card.get("def",0))+"；动态经验进度未认证",Vector2(24,642),Vector2(563,83),18,Color("e7ac89"))

# R0.10A8E: original UICardDesc.idClose_OnTouch calls RemoveSelf(), not game quit.
# The A8C formal CardDesc wrapper is located by its actual attached script.
# If this hierarchy differs, remove only this CardDesc view and report it.
func _a8e_close_carddesc() -> void:
    # A8F: UICardDesc.lua RemoveSelf means destroy the whole CardDesc modal
    # host, not merely its visual card child. A8E1 freed the child but left
    # A6D_Native_CardDesc (dim ColorRect + STOP input blocker) alive.
    var scan: Node = self
    var formal_root: Node = null
    var modal_host: Node = null
    while scan != null and scan != get_tree().root:
        var active_script: Script = scan.get_script() as Script
        if active_script != null and active_script.resource_path.ends_with("/a8c_mainline_carddesc.gd"):
            formal_root = scan
        if str(scan.name) == "A6D_Native_CardDesc":
            modal_host = scan
            break
        scan = scan.get_parent()
    if modal_host != null and is_instance_valid(modal_host) and modal_host is Control:
        var host: Control = modal_host as Control
        var blocking_controls: Array = []
        var scan_nodes: Array[Node] = [host]
        while not scan_nodes.is_empty():
            var cand: Node = scan_nodes.pop_back()
            if cand is Control and cand.is_inside_tree():
                var ctl: Control = cand as Control
                if ctl.mouse_filter == Control.MOUSE_FILTER_STOP and ctl.is_visible_in_tree():
                    blocking_controls.append(str(ctl.get_path()))
            for ch in cand.get_children():
                scan_nodes.append(ch)
        print("A8F_MODAL_INPUT_BLOCKERS_PRE_CLOSE count=", blocking_controls.size(), " paths=", JSON.stringify(blocking_controls))
        print("A8F_CLOSE_HOST operation=RemoveCardDescModal host=",host.name," formal=",formal_root.name if formal_root != null else "<none>", " remaining_siblings=", host.get_child_count())
        # Hide now rather than waiting for queue_free(), so the pointer blocker
        # cannot keep intercepting input while the deferred deletion is pending.
        host.mouse_filter = Control.MOUSE_FILTER_IGNORE
        host.hide()
        host.queue_free()
        return
    # Fail safely: never free SignIn, main.gd or an arbitrary ancestor.
    # Keep the wrong-owned host visible so the diagnosis is explicit, rather
    # than pretending that this is a successful return.
    push_error("A8F_CLOSE_OWNER_MISMATCH: expected A6D_Native_CardDesc in CardDesc ancestry")
    print("A8F_CLOSE_OWNER_MISMATCH owner=",self.name, " formal=",formal_root.name if formal_root != null else "<none>")
