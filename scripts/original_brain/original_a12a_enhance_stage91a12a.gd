extends "res://scripts/original_brain/original_formal_enhance_detail_stage78.gd"
# Receipt presentation only; the authoritative state changes once, before playback.
var _account: RefCounted
var _row: Dictionary={}
var _generation: int=0
var _token: String=""
var pending: Dictionary={}
var _ticket_serial: int=0
var committed: bool=false
var playing: bool=false
var displayed_steps: Array=[]
var receipt: Dictionary={}
var _a12b_effect: Node2D
func bind_enhance(account: RefCounted,row: Dictionary) -> bool:
    if OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1" or _account!=null or account==null: return false
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or int(v.get("master_blocked",0))!=14: return false
    _generation=int(v["generation"]);_token=str(v["token"]);_account=account;_row=row.duplicate(true)
    var q: Dictionary=_account.call("enhance_offer",int(row["instance_id"]),_generation,_token)
    if not q.get("allowed",false) or int(q["level"])!=int(row["fabao"]["m_level"]) or int(q["power"])!=int(row["fabao"]["power"]): return false
    if not configure(row,int(v["state"]["packet_context"]["m_level"]),int(q["money"])): return false
    if OS.get_environment("JN_O11A12B_EXPLICIT_TEST")=="1":
        _a12b_effect=preload("res://scripts/original_brain/original_a12b_enhance_effect_stage91a12b.gd").new()
        get_node("UIFabaoEnhanceBody").add_child(_a12b_effect)
        if not _a12b_effect.call("build"): return false
    return true
func effect_report() -> Dictionary:
    return _a12b_effect.call("report") if is_instance_valid(_a12b_effect) else {}
func _buttons(show_buttons: bool) -> void:
    for id in ["idAutoEnhance","idEnhance"]:
        var b: BaseButton=find_child(id,true,false) as BaseButton
        if b!=null: b.visible=show_buttons;b.disabled=not show_buttons
func _request(auto: bool) -> void:
    if _account==null or not is_inside_tree() or not is_visible_in_tree() or playing or not pending.is_empty(): return
    var q: Dictionary=_account.call("enhance_offer",int(_row["instance_id"]),_generation,_token)
    if not q.get("allowed",false): return
    var req: Dictionary=port.call("request",projection,auto)
    if req.is_empty() or int(req.get("m_cost",-1))!=int(q["cost"]): return
    var packet: Dictionary={}
    for key in ["m_from_card","m_card_inst_id","m_fabao_inst_id","m_IsAuto"]: packet[key]=req[key]
    _ticket_serial+=1
    pending={"ticket":"A12A_"+str(get_instance_id())+"_"+str(_generation)+"_"+str(_ticket_serial),"generation":_generation,"token":_token,"packet":packet,"code":1058,"dest":122}
    last_request=req.duplicate(true);last_intent="WAITING_TEST_RECEIPT"
    _buttons(false)
    o8c_request_intent.emit({"code":1058,"dest":122,"packet":packet.duplicate(true),"gameplay_authorized":false,"sent":false})
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O11A12A_HOLD_TEST")!="1":
        accept_test(pending["ticket"],1058,122,9002005,{"m_cost_money":int(q["cost"]),"m_level_add":[1]})
func pending_test() -> Dictionary: return pending.duplicate(true)
func accept_test(ticket: String,code: int,dest: int,response: int,ack: Dictionary) -> bool:
    if OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1" or not is_inside_tree() or is_queued_for_deletion() or not is_visible_in_tree() or pending.is_empty() or playing or pending["ticket"]!=ticket or code!=1058 or dest!=122: return false
    if response==2 and ack.is_empty():
        pending={};_buttons(true);return false
    if response!=9002005: return false
    var r: Dictionary=_account.call("confirm_enhancement",pending["packet"],ack,_generation,_token)
    if not r.get("ok",false):
        if OS.get_environment("JN_MAINLINE_R4_GM")=="1":
            pending={};_buttons(true)
        return false
    receipt=r.duplicate(true);pending={};committed=true;playing=true;displayed_steps=[]
    var v: Dictionary=_account.call("account_view")
    _generation=int(v["generation"]);_token=str(v["token"])
    _play_steps(ack["m_level_add"].duplicate(),int(v["state"]["resources"]["m_money"]))
    return true
func _label_text(n: String,t: String) -> void:
    var l: Label=get_node_or_null("UIFabaoEnhanceBody/idContent/"+n) as Label
    if l!=null:
        l.text=t
        l.size=l.get_combined_minimum_size()
        if n=="idHeadImage/idLevel": l.position=Vector2(18,96)-l.size*0.5
func _play_steps(deltas: Array,money: int) -> void:
    # Original SC coroutine delays: 0.5 before effect, 0.6 before each display level update.
    # A12B admits original effect artwork only in its explicit test scope; audio remains pending.
    for d in deltas:
        await get_tree().create_timer(0.5).timeout
        if not is_inside_tree() or is_queued_for_deletion(): return
        if is_instance_valid(_a12b_effect): _a12b_effect.call("begin_effect",int(d),int(floor(float(d)*float(_row["config"]["power_grow"]))))
        await get_tree().create_timer(0.6).timeout
        if not is_inside_tree() or is_queued_for_deletion(): return
        if is_instance_valid(_a12b_effect): _a12b_effect.call("end_effect")
        _row["fabao"]["m_level"]=int(_row["fabao"]["m_level"])+int(d)
        _row["fabao"]["power"]=int(floor(float(_row["config"]["power"])+float(_row["fabao"]["m_level"])*float(_row["config"]["power_grow"])))
        projection=port.call("project",_row,int(projection["player_level"]),money)
        fb=_row["fabao"].duplicate(true)
        _label_text("idHeadImage/idLevel",str(projection["level"]))
        _label_text("idPower/idOldValue",str(projection["power"]))
        _label_text("idPower/idNewValue",str(projection["next_power"]))
        _label_text("idPower/idAddValue","+"+str(projection["power_delta"]) if int(projection["power_delta"])!=0 else "")
        _label_text("idMoney/idNeedMoney",str(projection["cost"]))
        displayed_steps.append(int(projection["level"]))
    playing=false
    _buttons(true)
