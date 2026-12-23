extends SceneTree
const InstanceResearchScript=preload("res://scripts/original_brain/original_high_research_instances_stage85da.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5DA_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5DA_CHECK_PASS "+tag); return true
func press(p: Node,id: String) -> bool:
    if p==null: return false
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O5DA_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func row(iid: int,cid: int,lv: int,owner: int) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cid,"m_level":lv,"m_host":owner,"m_enchant_level":2,"host_name":"宁海" if owner>0 else "","host_color":"blue"}
func pick(v: Control,iid: int) -> bool:
    var selector: Control=v.get("child_detail") as Control
    return press(selector.find_child("MaterialInstance_"+str(iid),true,false),"idSelectMaterial") if selector!=null else false
func _initialize() -> void:
    create_timer(100.0).timeout.connect(func(): push_error("A11O5DA_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func _run() -> void:
    var host:=Control.new(); host.size=Vector2(640,1138); root.add_child(host)
    var rows: Array=[row(99003,251111301,80,-1),row(99001,251111301,99,-1),row(99002,251111301,99,88001)]
    var snapshot: Array=rows.duplicate(true)
    var v: Control=InstanceResearchScript.new(); host.add_child(v)
    if not check(not v.configure_instance_preview(251111401,rows,{},false,40000,99),"UNKNOWN_INSTANCE_FENCE"): return
    if not check(not v.configure_instance_preview(251111401,[rows[0],rows[0]],{},true,40000,99),"DUPLICATE_INSTANCE_FENCE"): return
    if not check(v.configure_instance_preview(251111401,rows,{},true,40000,99),"INSTANCE_ENTRY"): return
    await process_frame
    var candidates: Array=v._candidate_rows(251111301)
    if not check(candidates.size()==3 and candidates[0]["instance_id"]==99001 and candidates[1]["instance_id"]==99002 and candidates[2]["instance_id"]==99003,"SOURCE_LEVEL_ORDER"): return
    if not press(v,"idMaterialTap"): check(false,"OPEN_SELECTOR"); return
    await process_frame
    var selector: Control=v.get("child_detail") as Control
    if not check(is_instance_valid(selector) and selector.required==2 and selector.find_child("idMainTitle",true,false).text=="选择研制材料","MULTI_SELECTOR"): return
    if not press(selector,"idOk"): check(false,"EMPTY_CONFIRM"); return
    if not check(selector.last_message=="你选择的材料数量不对" and v.child_detail==selector,"EXACT_COUNT_FENCE"): return
    if not pick(v,99001) or not pick(v,99003) or not pick(v,99002): check(false,"SELECT_CLICKS"); return
    if not check(selector.selected==[99001,99003] and selector.last_message=="你选择了太多个材料" and selector.find_child("idMaterialNeedNum",true,false).text=="2","OVERSELECT_AND_SOURCE_COUNTER"): return
    if not await capture("HighResearch_select_multi"): check(false,"CAPTURE_MULTI"); return
    if not press(selector,"idOk"): check(false,"SAVE_SELECTION"); return
    await process_frame
    if not check(v.selected_slots.get(1,[])==[99001,99003] and v.find_child("idLvNotEnough",true,false).visible,"EXPLICIT_LOW_LEVEL_WARNING"): return
    if not press(v,"idFabaoCreate"): check(false,"CREATE_LOW"); return
    if not check(v.request_preview.get("gate")=="材料装备等级不足" and not v._has_child_detail(),"LOW_LEVEL_NO_REQUEST"): return
    if not press(v,"idMaterialTap"): check(false,"REOPEN"); return
    selector=v.child_detail
    if not check(selector.selected==[99001,99003],"SELECTION_PERSISTS"): return
    if not pick(v,99003) or not pick(v,99002) or not press(selector,"idOk"): check(false,"RESELECT"); return
    await process_frame
    if not press(v,"idFabaoCreate"): check(false,"CREATE_USED"); return
    var modal: Control=v.confirm_modal
    if not check(is_instance_valid(modal) and modal.find_child("idContent",true,false).text=="材料中的装备已经被装备,\n你确定研制吗？" and not v.find_child("idLvNotEnough",true,false).visible,"EQUIPPED_CONFIRM"): return
    if not await capture("HighResearch_equipped_confirm"): check(false,"CAPTURE_CONFIRM"); return
    if not press(modal,"idExtern"): check(false,"CANCEL"); return
    await process_frame
    if not check(v.request_preview.get("gate")=="CANCELLED" and v.selected_slots[1]==[99001,99002],"CANCEL_NO_WRITE"): return
    if not press(v,"idFabaoCreate") or not press(v.confirm_modal,"idOk"): check(false,"ACCEPT"); return
    await process_frame
    var request: Dictionary=v.request_preview
    if not check(request.get("gate")=="CONFIRMED_PREVIEW" and request["protocol"]==1059 and request["wire"]=={"m_recipe_id":1251111401,"m_card_inst_id":[],"m_fabao_inst_id":[99001,99002],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0} and not request["sent"] and not request["transaction_authorized"],"EXACT_WIRE_NO_SEND"): return
    v.free()
    v=InstanceResearchScript.new(); host.add_child(v)
    var one: Array=[row(99004,221111101,20,-1)]
    var items: Dictionary={"431111001":1,"431000001":5,"431000002":5,"431000003":5}
    if not v.configure_instance_preview(231111001,one,items,true,10000,99): check(false,"SINGLE_ENTRY"); return
    await process_frame
    if not press(v,"idMaterialTap"): check(false,"SINGLE_OPEN"); return
    if not await capture("HighResearch_select_single"): check(false,"CAPTURE_SINGLE"); return
    if not pick(v,99004): check(false,"SINGLE_PICK"); return
    await process_frame
    if not check(not v._has_child_detail() and v.selected_slots[1]==[99004],"SINGLE_AUTO_RETURN"): return
    if not press(v,"idFabaoCreate"): check(false,"SINGLE_CREATE"); return
    if not check(v.request_preview.get("gate")=="READY_PREVIEW" and v.request_preview["items"].size()==4 and v.request_preview["wire"]["m_fabao_inst_id"]==[99004] and rows==snapshot and not v.report()["gameplay_authorized"],"MIXED_PREVIEW_NO_MUTATION"): return
    host.free(); print("A11O5DA_MATERIAL_SELECTION_SMOKE_PASS checks=15 master_blocked=14"); quit(0)
