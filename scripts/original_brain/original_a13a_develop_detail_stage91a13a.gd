extends "res://scripts/original_brain/original_formal_develop_detail_stage77a.gd"
var _account: RefCounted
var _generation: int=0
var _token: String=""
var _serial: int=0
var pending: Dictionary={}
var committed: bool=false
var receipt: Dictionary={}
func bind_develop(account: RefCounted,row: Dictionary) -> bool:
    if account==null or not account.call("develop_ui_enabled"): return false
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or int(v["state"]["packet_context"]["m_level"])<16 or v.get("real_player_bound",true): return false
    _account=account;_generation=int(v["generation"]);_token=str(v["token"])
    var r: Dictionary=v["state"]["resources"];var counts: Dictionary={}
    for i in range(7011,7015): counts[str(i)]=int(r["items"].get(str(i),0))
    return configure(row,counts,int(r["m_money"]),int(r["m_gold"]),int(v["state"]["packet_context"]["m_level"]))
func _modal_open() -> bool:
    return not pending.is_empty() or super._modal_open()
func _enchant() -> void:
    if _account==null or not is_visible_in_tree() or _modal_open() or player_level<16: return
    var mats: Array=[]
    for i in range(7011,7015): mats.append({"m_item_id":i,"m_quantity":int(selected.get(str(i),0))})
    var q: Dictionary=_account.call("develop_ui_offer",int(fb["m_fabao_inst_id"]),mats,_generation,_token)
    if q.is_empty():
        last_intent="DEVELOP_OFFER_DENIED";return
    if int(q["cost"])!=int(projection["resource_cost"]): return
    var host_id: int=int(q["host"])
    var body: Dictionary={"m_from_card":host_id>0,"m_card_inst_id":host_id,"m_fabao_inst_id":int(fb["m_fabao_inst_id"]),"m_materials":mats}
    _serial+=1;pending={"ticket":"A13A_"+str(get_instance_id())+"_"+str(_serial),"packet":body,"generation":_generation,"token":_token}
    last_intent="WAITING_TEST_RECEIPT"
    o8c_request_intent.emit({"code":1450,"dest":122,"packet":body.duplicate(true),"gameplay_authorized":false,"sent":false})
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O11A13A_HOLD_TEST")!="1":
        accept_test(pending["ticket"],1450,122,9003530,{"m_final_level":int(q["level"]),"m_final_exp":int(q["exp"])})
func pending_test() -> Dictionary: return pending.duplicate(true)
func accept_test(ticket: String,code: int,dest: int,response: int,ack: Dictionary) -> bool:
    if pending.get("kind","")=="RESET": return _accept_reset_test(ticket,code,dest,response,ack)
    if OS.get_environment("JN_O11A13A_EXPLICIT_TEST")!="1" or not is_inside_tree() or is_queued_for_deletion() or not is_visible_in_tree() or pending.is_empty() or pending["ticket"]!=ticket or code!=1450 or dest!=122: return false
    if response==2 and ack.is_empty():
        pending={};last_intent="DEVELOP_FAILED_NO_WRITE";return false
    if response!=9003530: return false
    var old_fb: Dictionary=fb.duplicate(true)
    var result: Dictionary=_account.call("confirm_development",pending["packet"],ack,_generation,_token)
    if not result.get("ok",false):
        if OS.get_environment("JN_MAINLINE_R4_GM")=="1":
            pending={};last_intent="DEVELOP_COMMIT_FAILED"
        return false
    pending={};receipt=result.duplicate(true);committed=true
    var v: Dictionary=_account.call("account_view");_generation=int(v["generation"]);_token=str(v["token"])
    var loc: Dictionary=_account.get("_store").call("_a10b_location",v["state"],int(fb["m_fabao_inst_id"]))
    fb["m_enchant_level"]=loc["gear"]["m_enchant_level"];fb["m_enchant_exp"]=loc["gear"]["m_enchant_exp"];money=int(v["state"]["resources"]["m_money"]);gold=int(v["state"]["resources"]["m_gold"])
    for i in range(7011,7015): owned[str(i)]=int(v["state"]["resources"]["items"].get(str(i),0))
    selected.clear()
    if int(old_fb["m_enchant_level"])==0 and int(fb["m_enchant_level"])>0: locked.clear()
    for i in range(1,7):
        var star: CanvasItem=find_child("idKaiFaLevel"+str(i),true,false) as CanvasItem
        if star!=null: star.visible=i<=int(fb["m_enchant_level"])
    if not _update(): push_error("A13A_UPDATE_FAILED")
    _result_pending=true
    _play_result(old_fb,int(fb["m_enchant_level"]))
    return true
func _play_result(old_fb: Dictionary,final_level: int) -> void:
    # Source 0.8 second result delay. TLFumo and same-level toast still unadmitted.
    await get_tree().create_timer(0.8).timeout
    if not is_inside_tree() or is_queued_for_deletion(): return
    _result_pending=false
    if final_level==int(old_fb["m_enchant_level"]):
        last_intent="DEVELOP_SUCCESS_SAME_LEVEL";return
    var d: Control=DevelopResult.new()
    if not d.call("configure",_result_config,old_fb,final_level):
        d.free();push_error("A13A_RESULT_CONFIG_FAILED");return
    add_child(d);_result_modal=d;d.call("start_reveal")
    d.connect("close_requested",func():
        if is_instance_valid(_result_modal):
            _result_modal.hide();_result_modal.queue_free()
        _result_modal=null;last_intent="DEVELOP_RESULT_CLOSED")
    last_intent="DEVELOP_RESULT_VISIBLE"

# Reuse original Stage77A reset plan/locks/confirmation and its native controls.
func _o8c_emit_reset(plan: Dictionary) -> void:
    if _account==null or not _account.has_method("reset_ui_enabled") or not _account.call("reset_ui_enabled"):
        super._o8c_emit_reset(plan);return
    if not is_visible_in_tree() or _modal_open() or not plan.get("ok",false): return
    var confirmed: bool=bool(plan.get("orange_confirmation",false))
    var q: Dictionary=_account.call("reset_offer",int(fb["m_fabao_inst_id"]),locked,confirmed,_generation,_token)
    var store: RefCounted=_account.get("_store") as RefCounted
    if q.is_empty() or not store.call("_same",q["packet"],plan["packet"]) or int(q["quote"])!=int(plan["quoted_gold"]) or bool(q["orange"])!=confirmed:
        last_intent="RESET_OFFER_DENIED";return
    _serial+=1
    pending={"kind":"RESET","ticket":"A14B2A_"+str(get_instance_id())+"_"+str(_serial),"packet":q["packet"].duplicate(true),"generation":_generation,"token":_token,"orange_confirmed":confirmed,"quoted_cost":int(q["quote"])}
    last_intent="WAITING_RESET_TEST_RECEIPT"
    # Existing source signal; no real network transport.
    super._o8c_emit_reset(plan)
func _accept_reset_test(ticket: String,code: int,dest: int,response: int,ack: Dictionary) -> bool:
    if _account==null or not _account.call("reset_ui_enabled") or not is_inside_tree() or is_queued_for_deletion() or not is_visible_in_tree() or pending.get("ticket")!=ticket or code!=1451 or dest!=122: return false
    if response==2 and ack.is_empty():
        pending={};last_intent="RESET_FAILED_NO_WRITE";return false
    if response!=9003531: return false
    var result: Dictionary=_account.call("confirm_reset_ui",pending["packet"],ack,pending["orange_confirmed"],pending["quoted_cost"],pending["generation"],pending["token"])
    if not result.get("ok",false) or not result.get("published",false): return false
    pending={};receipt=result.duplicate(true);committed=true
    var v: Dictionary=_account.call("account_view");_generation=int(v["generation"]);_token=str(v["token"])
    var loc: Dictionary=_account.get("_store").call("_a10b_location",v["state"],int(fb["m_fabao_inst_id"]))
    if loc.is_empty(): push_error("A14B2A_RESET_LOCATION_FAILED");return false
    for i in range(1,4):
        var key: String="m_enchant_prop_id"+str(i)
        fb[key]=loc["gear"][key]
    gold=int(v["state"]["resources"]["m_gold"]);money=int(v["state"]["resources"]["m_money"])
    _reset_preview={}
    # Source preserves selected locks and material selection on property reset.
    if not _update(): push_error("A14B2A_RESET_REFRESH_FAILED");return false
    last_intent="RESET_SUCCESS_PRIVATE"
    return true
