extends "res://scripts/original_brain/original_formal_selectform_stage81d.gd"
var _account: RefCounted
var _generation: int=0
var _token: String=""
var _ready_input: bool=false
var _source: int=-1
var _start: Vector2
var _moved: bool=false
var _ghost: Control
var _hidden: Control
var _placeholder: Control
var _receipt: Dictionary={}
func setup(_f: Dictionary,_lv: int,_fid: int,_b: bool,_s: int=-1,_st: bool=false,_count: int=-1) -> bool: return false
func bind_account(account: RefCounted,selected: int) -> bool:
    if OS.get_environment("JN_O11A11_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a11_formation_account_stage91a11.gd"): return false
    _account=account;_selected=selected;_form=0;_form_count=8;_battle=false;_standalone=false
    name="idPage_1";size=Vector2(640,647);mouse_filter=Control.MOUSE_FILTER_STOP
    _host=self;_body=_node(self,"UISelectForm",Vector2.ZERO,Vector2(640,647));_host_missing=_missing.duplicate()
    return _refresh()
func _refresh() -> bool:
    var v: Dictionary=_account.call("account_view")
    if v.is_empty() or int(v["generation"])<42: return false
    var state: Dictionary=v["state"];var forms: Dictionary={}
    for f in state["forms"]:
        var fid: int=int(f["m_form_idx"]);var rows: Array=[null,null,null,null,null,null]
        if fid not in [0,8] or forms.has(fid): return false
        for sl in f["m_slots"]:
            var pos: int=int(sl["m_pos"]);var iid: int=int(sl["m_card_inst_id"]);var raw: Dictionary={}
            for c in state["cards"]:
                if int(c["m_card_inst_id"])==iid: raw=c
            if raw.is_empty() or pos<0 or pos>=6 or rows[pos]!=null or (fid==0 and pos==1): return false
            rows[pos]={"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"damage":int(raw["m_NowDamagedState"])}
        forms[fid]=rows
    if forms.size()!=2: return false
    _forms=forms;_level=int(state["packet_context"]["m_level"]);_generation=int(v["generation"]);_token=str(v["token"]);_rebuild_queue();return _missing.is_empty()
func set_input_ready(ready: bool) -> void:
    if not ready: _cleanup()
    _ready_input=ready
func change_form(form_id: int) -> void:
    if not _ready_input or form_id not in [0,8] or form_id==_form: return
    _cleanup();_form=form_id;_selected=-1;_rebuild_queue();form_changed.emit(_form)
func _select_iid(iid: int) -> void:
    if not _ready_input or iid<=0 or is_support(): return
    super._select_iid(iid)
func _ask_equip() -> void: return
func _cell(pos: int) -> Control:
    return _body.get_node_or_null("xxx/idForm"+str(pos+1)) as Control if is_instance_valid(_body) and pos>=0 and pos<6 else null
func _hit(point: Vector2) -> int:
    for i in range(6):
        var c: Control=_cell(i)
        if is_instance_valid(c) and c.is_visible_in_tree() and Rect2(Vector2.ZERO,c.size).has_point(c.get_global_transform_with_canvas().affine_inverse()*point): return i
    return -1
func _cleanup() -> void:
    if is_instance_valid(_hidden): _hidden.show()
    if is_instance_valid(_ghost):
        remove_child(_ghost);_ghost.queue_free()
    if is_instance_valid(_placeholder):
        remove_child(_placeholder);_placeholder.queue_free()
    _placeholder=null;_hidden=null;_ghost=null;_source=-1;_moved=false
func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or (what==NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()): _cleanup()
func _input(event: InputEvent) -> void:
    if not _ready_input or not is_visible_in_tree() or is_support(): return
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            var pos: int=_hit(event.position)
            if pos<0: return
            _cleanup();_source=pos;_start=get_global_transform_with_canvas().affine_inverse()*event.position
            get_viewport().set_input_as_handled()
        elif _source>=0:
            var src: int=_source;var dst: int=_hit(event.position);var moved: bool=_moved;var row: Variant=_rows()[src]
            _cleanup();get_viewport().set_input_as_handled()
            if not moved:
                if src==dst and row is Dictionary: _select_iid(int(row["instance_id"]))
                return
            if not row is Dictionary or dst<0 or not _account.call("preview_form",src,dst,_generation,_token).get("ok",false): return
            _receipt=_account.call("confirm_form",src,dst,_generation,_token)
            if _receipt.get("ok",false) and _receipt.get("published",false):
                if not _refresh(): _ready_input=false;push_error("A11_QUEUE_REFRESH_FAILED")
    elif event is InputEventMouseMotion and _source>=0:
        var local: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position;var delta: Vector2=local-_start
        get_viewport().set_input_as_handled()
        if not _moved and absf(delta.x)<10.0 and absf(delta.y)<10.0: return
        _moved=true
        if not _rows()[_source] is Dictionary: return
        if not is_instance_valid(_ghost):
            var c: Control=_cell(_source)
            _ghost=Control.new();_ghost.name="idFormTemp";_ghost.size=c.size;_ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE;_ghost.z_index=500;add_child(_ghost)
            for child in c.get_children():
                if (child is TextureRect or child is Label) and child.name!="idLeader":
                    var copy_node: Control=child.duplicate(0) as Control;copy_node.mouse_filter=Control.MOUSE_FILTER_IGNORE;_ghost.add_child(copy_node)
            _hidden=c
            _placeholder=_node(self,"A11SourceBlank",get_global_transform_with_canvas().affine_inverse()*c.get_global_transform_with_canvas().origin,c.size)
            _placeholder.z_index=112
            _image(_placeholder,"idBack","UIPlay/card_backg.png",Vector2(65,100),Vector2(0.5,0.5),0.47)
            _image(_placeholder,"idColor","UIQuality/color_null.png",Vector2(65,100),Vector2(0.5,0.5),0.47)
            if _source==0: _image(_placeholder,"idLeader","UIIcon/icon_leader.png",Vector2(-12.5,-9.5),Vector2.ZERO).z_index=129
            c.hide()
        var original: Vector2=get_global_transform_with_canvas().affine_inverse()*_hidden.get_global_transform_with_canvas().origin
        _ghost.position=original+delta
func _rebuild_queue() -> void:
    super._rebuild_queue()
    var board: Node=_body.get_node_or_null("xxx")
    if board==null: return
    var rows: Array=_rows()
    for i in range(rows.size()):
        var slot: Control=board.get_node("idForm"+str(i+1)) as Control
        var row: Variant=rows[i]
        if not row is Dictionary: continue
        slot.set_meta("instance_id",int(row["instance_id"])) # hidden row remains represented in source position
        var pic: TextureRect=slot.get_node_or_null("idHeadImg") as TextureRect
        if pic==null: continue
        var atlas: AtlasTexture=pic.texture as AtlasTexture
        var cfg: Dictionary=_catalog.call("config","Cards",int(row["card_id"]))
        var damage: int=int(row["damage"])
        var suffix: int=damage-1 if damage>=2 else 0
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_"+str(suffix)+".png")
        if tex!=null and atlas!=null:
            var replacement:=AtlasTexture.new();replacement.atlas=tex;replacement.region=atlas.region;pic.texture=replacement
    for i in range(6):
        var tap: BaseButton=board.get_node("idForm"+str(i+1)).get_node_or_null("idTap") as BaseButton
        if tap!=null and (is_support()): tap.disabled=true
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A11_PARTIAL_PAIR_REORDER";r["token"]=_token;r["generation"]=_generation;r["global_form_count_known"]=false;r["slot_iids"]=[]
    for row in _rows(): r["slot_iids"].append(int(row["instance_id"]) if row is Dictionary else 0)
    r["receipt"]={"ok":_receipt.get("ok",false),"published":_receipt.get("published",false),"event_intents":_receipt.get("event_intents",[])}
    return r
