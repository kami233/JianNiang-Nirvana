extends "res://scripts/original_brain/original_a10c_wearing_list_stage91a10c.gd"
# Only the existing occupied-slot enhancement action. Other routes unchanged.
var _previous_visibility: Array[CanvasItem]=[]
func _current_row(iid: int) -> Dictionary:
    if _closed or not is_instance_valid(host) or not host.call("_can_equip"): return {}
    var c: Dictionary=host.call("_wearing_card")
    if int(c.get("iid",-1))!=target_iid or int(c.get("gear",{}).get(target_slot,{}).get("instance_id",0))!=iid: return {}
    for e in host.get("_wearing_rows"):
        if int(e["m_fabao_inst_id"])==iid and int(e["m_host"])==target_iid and int(e["m_slot"])==target_slot: return _route_row(e)
    return {}
func render_row(row: Control,e: Dictionary,current: bool,research: bool=false) -> void:
    super.render_row(row,e,current,research)
    var b: BaseButton=row.find_child("idLianGong",true,false) as BaseButton
    if current and b!=null:
        var q: Dictionary=host.get("_account").call("enhance_offer",int(e["m_fabao_inst_id"]),int(host.get("_bound")["generation"]),str(host.get("_bound")["token"]))
        b.disabled=not q.get("allowed",false)
func open_internal_route(action: String,iid: int) -> bool:
    if action!="ENHANCE" or is_instance_valid(_route_child) or OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1": return false
    var row: Dictionary=_current_row(iid)
    if row.is_empty(): return false
    var view: Control=preload("res://scripts/original_brain/original_a12a_enhance_stage91a12a.gd").new()
    add_child(view);view.z_index=10
    if not view.call("bind_enhance",host.get("_account"),row):
        remove_child(view);view.queue_free();return false
    _route_child=view
    for child in get_children():
        if child!=view and child is CanvasItem and child.visible:
            _previous_visibility.append(child);child.hide()
    view.connect("close_requested",close_internal_route)
    return true
func close_internal_route() -> void:
    if not is_instance_valid(_route_child): return
    var committed: bool=_route_child.get("committed")
    var child: Control=_route_child;_route_child=null
    child.hide();remove_child(child);child.queue_free()
    if committed:
        if not host.call("refresh_after_enhance",self): push_error("A12A_FORM_REFRESH_FAILED")
        return
    for n in _previous_visibility:
        if is_instance_valid(n): n.show()
    _previous_visibility.clear()
