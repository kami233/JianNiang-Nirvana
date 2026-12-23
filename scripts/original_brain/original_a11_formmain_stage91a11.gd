extends "res://scripts/original_brain/original_a10d_formmain_stage91a10d.gd"
func bind_a11_account(account: RefCounted) -> bool:
    if OS.get_environment("JN_O11A11_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a11_formation_account_stage91a11.gd"): return false
    _account=account;return _refresh_account(-1)
func _refresh_account(selected: int) -> bool:
    if not super._refresh_account(selected): return false
    var btn: BaseButton=_panel.find_child("idListBtn",true,false) as BaseButton
    if is_instance_valid(btn): btn.disabled=false
    return true
func _open_queue() -> void:
    if OS.get_environment("JN_O11A11_EXPLICIT_TEST")!="1" or not _can_equip() or _queue_busy or is_instance_valid(_queue) or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal): return
    _gesture_cleanup();_queue_form_id=0
    var q: Control=preload("res://scripts/original_brain/original_a11_selectform_stage91a11.gd").new()
    var iid: int=int(_cards[_selected]["iid"]) if _selected>=0 else -1
    var anchor: Control=_node(_panel,"idSelectSpr",Vector2(0,204.5),Vector2(640,647));anchor.z_index=112;anchor.add_child(q)
    if not q.call("bind_account",_account,iid):
        _panel.remove_child(anchor);anchor.queue_free();return
    _queue=q;q.position=Vector2(640,50)
    var up: Control=_node(_panel,"idSelectUp",Vector2(0,34),Vector2(640,260));up.z_index=1
    _image(up,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var title: TextureRect=_image(up,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
    _label(title,"idTitleLabel","队 列",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    (_panel.get_node("idListBtn") as Control).hide();q.connect("form_changed",_queue_header);_queue_header(_queue_form_id)
    _queue_busy=true;queue_opened.emit(q)
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",-640.0,0.2);t.tween_property(_cover,"position:x",-640.0,0.2);t.tween_property(q,"position:x",0.0,0.2)
    await t.finished
    _queue_busy=false;q.call("set_input_ready",true)
func _queue_header(form_id: int) -> void:
    super._queue_header(form_id)
    var unknown: BaseButton=_panel.get_node_or_null("idDef") as BaseButton
    if unknown!=null: unknown.disabled=true # no defense snapshot: do not invent an empty one
func _back_or_close() -> void:
    if _queue_busy: return
    if not is_instance_valid(_queue): super._back_or_close();return
    _queue_busy=true
    var q: Control=_queue; q.call("set_input_ready",false)
    var info: Dictionary=q.call("report")
    var selected: int=int(info["selected"])
    if selected<=0 and _selected>=0: selected=int(_cards[_selected]["iid"])
    for id in ["idAttack","idDef","idSelectUp"]:
        var n: Node=_panel.get_node_or_null(id)
        if n!=null: _panel.remove_child(n);n.queue_free()
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",0.0,0.2);t.tween_property(_cover,"position:x",0.0,0.2);t.tween_property(q,"position:x",640.0,0.2)
    await t.finished
    queue_closed.emit(q)
    var anchor: Node=q.get_parent();_panel.remove_child(anchor);anchor.queue_free();_queue=null
    (_panel.get_node("idListBtn") as Control).show();_queue_busy=false;_queue_form_id=0
    if not _refresh_account(selected): _bound={};_wearing_known=false;push_error("A11_FORMMAIN_REFRESH_FAILED")
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A11_FORMMAIN_QUEUE_TEST";return r
