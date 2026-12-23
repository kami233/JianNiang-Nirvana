extends "res://scripts/original_brain/original_a11_selectform_stage91a11.gd"
signal member_requested(slot: int)
func bind_account(account: RefCounted,selected: int) -> bool:
    if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a11b_member_ui_account_stage91a11b.gd"): return false
    _account=account;_selected=selected;_form=0;_form_count=8;_battle=false;_standalone=false
    name="idPage_1";size=Vector2(640,647);mouse_filter=Control.MOUSE_FILTER_STOP
    _host=self;_body=_node(self,"UISelectForm",Vector2.ZERO,Vector2(640,647));_host_missing=_missing.duplicate()
    return _refresh()
func _open_members(slot: int) -> void:
    if not _ready_input or (is_support() and not _support_edit()) or (_account.call("b4d_ui_read_scope") and not _account.call("b4d_ui_scope")): return
    if slot>=0: _selected=-1
    member_requested.emit(slot)
func _select_iid(iid: int) -> void:
    if iid<=0:
        _open_members(-1)
    else: super._select_iid(iid)
func _input(event: InputEvent) -> void:
    if _ready_input and is_visible_in_tree() and not is_support() and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and _source>=0 and not _moved:
        var src: int=_source
        if _hit(event.position)==src and not _rows()[src] is Dictionary:
            _cleanup();get_viewport().set_input_as_handled();_open_members(src);return
    super._input(event)
func _rebuild_queue() -> void:
    super._rebuild_queue()
    var b: BaseButton=_body.get_node_or_null("idBtnChange") as BaseButton
    if b!=null:
        for conn in b.pressed.get_connections(): b.pressed.disconnect(conn["callable"])
        b.disabled=(is_support() and not _support_edit()) or (_account.call("b4d_ui_read_scope") and not _account.call("b4d_ui_scope"));b.pressed.connect(func(): _open_members(-1))
    if not is_support() and _account!=null and OS.get_environment("JN_MAINLINE_R4_GM")=="1":
        var cap_node: Label=_body.get_node_or_null("idMainCapBG/idCap") as Label
        if cap_node!=null:
            var pwr_reader: RefCounted=preload("res://scripts/original_brain/original_formmain_relation_power_stage93d6t5b.gd").new()
            var v_now: Dictionary=_account.call("account_view")
            var tot_pwr: int=0
            for row in _rows():
                if row is Dictionary:
                    var pr: Dictionary=pwr_reader.call("read",_account,int(v_now.get("generation",0)),str(v_now.get("token","")),int(row["instance_id"]))
                    if pr.get("ok",false): tot_pwr+=int(pr.get("power",0))
            cap_node.text=str(tot_pwr)
    if is_support() and _account.call("support93_ui_read_scope"):
        var total_att: float=0.0;var total_def: float=0.0
        for row in _rows():
            if not row is Dictionary: continue
            var a: Dictionary=_account.call("ui_attributes",int(row["instance_id"]))
            if not a.get("ok",false): return
            total_att+=float(a["att"]);total_def+=float(a["def"])
        (_body.get_node("idFirAddPanel/idAttAdd") as Label).text="+"+str(int(floor(total_att*0.1)))
        (_body.get_node("idFirAddPanel/idDefAdd") as Label).text="+"+str(int(floor(total_def*0.15)))
        # Support combat-power delta is not yet certified. Do not invent a value.
        var cap: Label=_body.get_node("idFriCapBG/idCap") as Label
        cap.name="idFriCapAdd"
        if _support_edit():
            for i in range(6):
                var cell: Control=_cell(i)
                var tap: BaseButton=cell.get_node("idTap") as BaseButton
                tap.disabled=not (i<clampi(int(floor(float(_level)/10.0))-2,0,6) if _account.call("b4d_ui_scope") else i==0)
                for conn in tap.pressed.get_connections(): tap.pressed.disconnect(conn["callable"])
                tap.pressed.connect(_open_members.bind(i))
func refresh_members() -> bool:
    return _refresh()
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A11B_MEMBER_QUEUE";return r

func _support_edit() -> bool:
    if is_support() and _account!=null and _account.call("b4d_ui_scope"): return _level>=30
    if not is_support() or _account==null or not _account.call("support93_ui_scope"): return false
    var v: Dictionary=_account.call("account_view")
    return (int(v.get("generation",0)) in [204,205] or _account.call("t5b4a_support_entry")) and int(v["state"]["packet_context"]["m_level"])>=30
