extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_fabao_enchant_transaction_stage33.gd")
const Gate=preload("res://scripts/original_brain/original_fabao_enchant_transaction_gate_stage33.gd")
var port: RefCounted=Port.new()
var passed: int=0
func _initialize() -> void:
    call_deferred("_run")
func _ok(value: bool,label: String) -> bool:
    if value:
        passed+=1
        print("A9S_CHECK_PASS "+label)
        return true
    push_error("A9S_ENCHANT_TRANSACTION_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("transaction_snapshot")))
    quit(1)
    return false
func _gear(fid: int,level: int) -> Dictionary:
    return {"m_fabao_id":221111001,"m_fabao_inst_id":fid,"m_level":1,"m_enchant_level":level,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}
func _snap() -> Dictionary:
    return port.call("transaction_snapshot")
func _ledger() -> Dictionary:
    return _snap()["ledger"]
func _trace() -> Array:
    return _snap()["trace"]
func _has_after(start: int,needle: Array) -> bool:
    return _trace().slice(start).has(needle)
func _run() -> void:
    var record: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var gate: RefCounted=Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var cards: Array=[{"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":_gear(701,0)}],"m_NowHp":400,"m_NowDamagedState":2}]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[_gear(702,1),_gear(703,6)],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(bool(port.call("open_transaction",record,owner,500,100,{"7011":3,"7012":2,"7013":1,"7014":1},{"consumed":7})),"TRANSACTION_OPEN"): return
    var gear: Dictionary=owner.call("lookup_fabao",701)
    var bag: Dictionary=owner.call("lookup_fabao",702)
    var card: Dictionary=owner.call("card_alias",901)
    if not _ok((port.call("preview_exp",0,0,19) as Dictionary)=={"level":0,"exp":19} and (port.call("preview_exp",0,0,20) as Dictionary)=={"level":1,"exp":0} and (port.call("preview_exp",0,0,160) as Dictionary)=={"level":3,"exp":0} and (port.call("preview_exp",5,769,10) as Dictionary)=={"level":6,"exp":9},"SOURCE_EXP_BOUNDARIES"): return
    var before: Dictionary=_snap()
    if not _ok((port.call("begin_develop",701,{}) as Dictionary).is_empty() and (port.call("begin_develop",701,{"7011":4}) as Dictionary).is_empty() and (port.call("begin_develop",701,{"7014":1}) as Dictionary).is_empty() and (port.call("begin_develop",703,{"7011":1}) as Dictionary).is_empty() and _snap()==before,"EMPTY_SHORTAGE_MAX_BLOCKED"): return
    var request: Dictionary=port.call("begin_develop",701,{"7011":2})
    if not _ok(request.get("m_from_card")==true and request.get("m_card_inst_id")==901 and request.get("m_fabao_inst_id")==701 and request["m_materials"].size()==4 and not request.has("m_cost") and not request.has("m_old_enchant_level"),"EQUIPPED_WIRE_FIELDS"): return
    if not _ok((port.call("begin_develop",702,{"7011":1}) as Dictionary).is_empty() and gear["m_enchant_level"]==0 and _ledger()==before["ledger"],"DUPLICATE_SESSION_NO_PREMUTATION"): return
    if not _ok(bool(port.call("reply_develop",2)) and _ledger()==before["ledger"] and gear["m_enchant_level"]==0,"DEVELOP_NG_NO_MUTATION"): return
    port.call("begin_develop",701,{"7011":2})
    var start: int=_trace().size()
    if not _ok(not bool(port.call("reply_develop",9003530,7,0)) and _ledger()==before["ledger"],"BAD_REPLY_BLOCKED"): return
    if not _ok(bool(port.call("reply_develop",9003530,1,0)) and gear["m_enchant_level"]==1 and gear["m_enchant_exp"]==0 and _ledger()["money"]==480 and _ledger()["items"]["7011"]==1 and card["m_NowHp"]==400,"DEVELOP_CALLBACK_SHARED_ALIAS"): return
    var expected: Array=[["StartCoroutine:PlayEnchant"],["UILockScreen",true],["DelItem",7011,2,"EnchantFabao"],["Event_ItemList_Changed"],["ResetPropState"],["ResetSpendItems"],["AddMoney",-20,"PlayEnchant"],["Event_Money_Changed"],["SetFabaoEnchantLevelAndExp",701,1,0],["Event_Card_Changed",901],["TLFumo",110,630],["UpdateFabaoEnchantUI"],["UILockScreen",false],["WaitForSeconds",0.8],["RemoveSession:SSEnchantFabao"]]
    if not _ok(_trace().slice(start)==expected,"DEVELOP_CAUSAL_ORDER_EQUIPPED"): return
    if not _ok((port.call("source_attributes",901) as Dictionary).get("hp")==829 and not bool(port.call("reply_develop",9003530,1,0)),"A9R_ATTRS_REUSED_REPLAY_BLOCKED"): return
    if not _ok((port.call("advance_result",0.79) as Dictionary).is_empty(),"DELAY_NOT_EARLY"): return
    var result: Dictionary=port.call("advance_result",0.01)
    if not _ok(result.get("kind")=="FabaoEnchantResult" and result.get("m_oldenchantlevel")==0 and result["m_fabaoinfo"]["m_enchant_level"]==1 and (port.call("advance_result",1.0) as Dictionary).is_empty(),"DELAY_RESULT_ONCE"): return
    request=port.call("begin_develop",702,{"7011":1})
    start=_trace().size()
    if not _ok(request.get("m_from_card")==false and request.get("m_card_inst_id")==0 and bool(port.call("reply_develop",9003530,1,10)) and bag["m_enchant_exp"]==10 and not _ledger()["items"].has("7011") and _has_after(start,["Event_FabaoList_Changed",702]) and _has_after(start,["OnFabaoListChanged:UpdateFabaoEnchantUI"]) and not _has_after(start,["Event_Card_Changed",901]),"BAG_SAME_LEVEL_DELETE_ZERO_EVENT"): return
    if not _ok((port.call("advance_result",0.8) as Dictionary).get("kind")=="broadcast","SAME_LEVEL_BROADCAST"): return
    if not _ok((port.call("begin_reset",701,22,[],true) as Dictionary).is_empty() and (port.call("begin_reset",701,23,[0,1,2],true) as Dictionary).is_empty() and (port.call("begin_reset",701,23,[0,0],true) as Dictionary).is_empty(),"RESET_LEVEL_LOCK_LIMIT"): return
    if not _ok((port.call("begin_reset",701,23,[],false) as Dictionary).is_empty() and (port.call("begin_reset",703,23,[0,1],true) as Dictionary).get("m_lock_prop_idx1")==0,"ORANGE_CONFIRM_REQUIRED_AND_MAX_LEVEL_RESET_ALLOWED"): return
    if not _ok(bool(port.call("reply_reset",2)),"CLEAR_MAX_LEVEL_RESET_NG"): return
    # Source quote = 15 (one locked); response cost may differ and is authoritative.
    request=port.call("begin_reset",701,23,[0],true)
    if not _ok(request.get("m_lock_prop_idx1")==0 and request.get("m_lock_prop_idx2")==-1 and not request.has("m_cost") and _snap()["pending"]["reset"]["quoted_cost"]==15,"RESET_WIRE_LOCAL_QUOTE"): return
    before=_snap()
    if not _ok(bool(port.call("reply_reset",2)) and _ledger()==before["ledger"] and gear["m_enchant_prop_id2"]==75,"RESET_NG_NO_MUTATION"): return
    port.call("begin_reset",701,23,[0],true)
    start=_trace().size()
    if not _ok(not bool(port.call("reply_reset",9003531,[600,999999,200],12)) and _ledger()==before["ledger"],"UNKNOWN_PROP_BLOCKED"): return
    if not _ok(bool(port.call("reply_reset",9003531,[600,65,200],12)) and _ledger()["gold"]==88 and _ledger()["activity"]["consumed"]==19 and gear["m_enchant_prop_id2"]==65 and gear["m_enchant_level"]==1 and card["m_NowHp"]==400,"RESET_RESPONSE_COST_AND_ACTIVITY"): return
    var expected_reset: Array=[["SetFabaoEnchantProps",701,[600,65,200]],["Event_FabaoList_Changed",701],["OnFabaoListChanged:UpdateFabaoEnchantUI"],["AddGold",-12,"ResetFabaoProps"],["Event_Gold_Changed"],["AddActive4Consume",12],["Event_ActiveList_Changed",4],["attachCartoon",2,"Res/Animation/xilian.plist","Xilian_",12,1,0.6/12.0,100,0],["attachCartoon",3,"Res/Animation/xilian.plist","Xilian_",12,1,0.6/12.0,100,0],["RemoveSession:SSResetFabaoProps"]]
    if not _ok(_trace().slice(start)==expected_reset and not bool(port.call("reply_reset",9003531,[600,65,200],12)),"RESET_ORDER_EVENT_ASYMMETRY_REPLAY"): return
    request=port.call("begin_reset",702,23,[1,2],true)
    if not _ok(request.get("m_lock_prop_idx1")==1 and request.get("m_lock_prop_idx2")==2 and _snap()["pending"]["reset"]["quoted_cost"]==30 and bool(port.call("reply_reset",9003531,[600,75,200],0)) and _ledger()["gold"]==88 and _ledger()["activity"]["consumed"]==19,"TWO_LOCKS_ZERO_COST_NO_GOLD_EVENT"): return
    if not _ok(bool(gate.call("audit_transaction",record,owner,port)),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    if not _ok((port.call("begin_develop",701,{"7012":1}) as Dictionary).is_empty() and (port.call("begin_reset",701,23,[],true) as Dictionary).is_empty() and not bool(port.call("reply_reset",2)),"CLOSED_FENCE"): return
    if not _ok(bool(port.call("open_transaction",record,owner,10,10,{},{})),"EXPLICIT_ABSENT_ACTIVITY_REOPEN"): return
    request=port.call("begin_reset",701,23,[],true)
    if not _ok(request.get("m_lock_prop_idx1")==-1 and request.get("m_lock_prop_idx2")==-1 and _snap()["pending"]["reset"]["quoted_cost"]==5 and bool(port.call("reply_reset",9003531,[600,75,200],5)) and _ledger()["gold"]==5 and _ledger()["activity"].is_empty() and _trace().has(["AddActive4Consume",5]) and not _trace().has(["Event_ActiveList_Changed",4]),"NO_LOCKS_ABSENT_ACTIVITY_BRANCH"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    if not _ok(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"RECORD_UNBOUND"): return
    print("A9S_ENCHANT_TRANSACTION_SMOKE_PASS checks=%d master_blocked=14" % passed)
    quit(0)
