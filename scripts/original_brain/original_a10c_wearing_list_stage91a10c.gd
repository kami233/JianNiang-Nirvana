extends "res://scripts/original_brain/original_wearing_candidates_stage82a.gd"
# Same original candidate layout, with explicit scoped write eligibility only.
func render_row(row: Control,e: Dictionary,current: bool,research: bool=false) -> void:
    super.render_row(row,e,current,research)
    for id in ["idItemPutUpBtn","idDetailTap","idLianGong","idFuMo","idLianHua"]:
        var b: BaseButton=row.find_child(id,true,false) as BaseButton
        if is_instance_valid(b):
            b.disabled=id!="idItemPutUpBtn" or not host.call("candidate_allowed",target_slot,int(e["m_fabao_inst_id"]),kind)
            if b.disabled and id=="idItemPutUpBtn" and b is TextureButton:
                b.texture_disabled=host.call("_tex","UIPlay/btn-3-dis.png") as Texture2D
func open_internal_route(_action: String,_iid: int) -> bool: return false
func choose(iid: int) -> void:
    if host.call("candidate_allowed",target_slot,iid,kind): super.choose(iid)
