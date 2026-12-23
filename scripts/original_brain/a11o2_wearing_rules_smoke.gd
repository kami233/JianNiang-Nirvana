extends SceneTree
const Rules=preload("res://scripts/original_brain/original_wearing_rules_stage82.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(65).timeout.connect(func(): push_error("A11O2_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O2_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O2_CHECK_PASS "+tag); return true
func item(iid: int,id: int,host: int,kind: String,color: String,lv: int=1,skill: String="attack") -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":id,"m_host":host,"element_type":kind,"color":color,"m_level":lv,"skill":skill}
func _run() -> void:
    var own: Dictionary=item(11,221111001,100,"jp","green")
    var bag: Dictionary=item(12,221111001,0,"jp","green")
    var other: Dictionary=item(13,241111001,200,"jp","purple")
    var unrelated: Dictionary=item(14,221111002,0,"fj","green")
    var entries: Array=[own,bag,other,unrelated]; var frozen: Array=entries.duplicate(true)
    var r: Dictionary={"iid":100,"level":20,"slots":[{"type":"jp","level_req":1},{"type":"jp","level_req":1},{"type":"fj","level_req":1},{"type":"xb","level_req":1},{"type":"jp","level_req":30}],"gear":{0:{"instance_id":11,"config":{"id":221111001}}}}
    var original: Dictionary=r.duplicate(true)
    if not check(Rules.initial_id(221111001)==Rules.initial_id(241111901) and Rules.initial_id(221111001)!=Rules.initial_id(221111002),"SOURCE_INITIAL_ID"): return
    var mr: Array=Rules.candidates(entries,"jp",11,true); var br: Array=Rules.candidates(entries,"jp",11,false)
    if not check(mr.size()==2 and br.size()==2 and mr[0]["m_fabao_inst_id"]==12 and br[0]["m_fabao_inst_id"]==13,"HOST_SPECIFIC_WEIGHTS"): return
    if not check(is_equal_approx(Rules.weight(other,0,false)-Rules.weight(other,0,true),49950.0) and is_equal_approx(Rules.weight(bag,"attack",true)-Rules.weight(bag,0,true),10000.0),"SOURCE_SKILL_BONUS_AND_NUMERIC_ALL"): return
    if not check(Rules.candidates(entries,0,11,true).size()==3 and Rules.candidates(entries,1,11,true).is_empty() and entries==frozen,"FILTER_EXCLUDES_CURRENT_NO_MUTATION"): return
    if not check(Rules.route(r,1,[other],true,true)=="WEARING_LIST" and Rules.route(r,1,[other],false,true)=="RESEARCH_LIST" and Rules.route(r,1,[bag],false,true)=="WEARING_LIST","BAG_VS_ALL_CARD_COUNT"): return
    if not check(Rules.route(r,3,[],true,true)=="WEARING_LIST" and Rules.route(r,3,[],false,true)=="RESEARCH_LIST" and Rules.route(r,1,[],true,false)=="INVENTORY_UNKNOWN" and Rules.route(r,4,entries,true,true)=="LOCKED_OR_UNKNOWN_SLOT","ASSISTANT_AND_UNKNOWN_ROUTE"): return
    var a: Dictionary=Rules.equip(r,0,bag)
    if not check(a["code"]==1056 and a["packet"]=={"m_card_inst_id":100,"m_fabao_inst_id":12,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0} and not a["session_started"],"BAG_REPLACEMENT_PACKET"): return
    a=Rules.equip(r,0,other)
    if not check(a["code"]==1056 and a["packet"]["m_from_card"] and a["packet"]["m_from_card_inst_id"]==200 and not a["gameplay_authorized"],"OTHER_CARD_REPLACEMENT_PACKET"): return
    if not check(Rules.equip(r,1,bag)["status"]=="无法穿戴相同装备" and Rules.equip(r,1,own)["status"]=="PREVIEW_ONLY" and Rules.equip(r,0,own)["status"]=="CURRENT_INSTANCE_EXCLUDED","DUPLICATE_FAMILY_AND_SAME_INSTANCE"): return
    a=Rules.drag(r,0,1,Vector2(10,0))
    if not check(a["code"]==1056 and a["packet"]["m_from_card_inst_id"]==100 and a["packet"]["m_slot_idx"]==1 and Rules.drag(r,0,1,Vector2(9,9))["status"]=="TAP_THRESHOLD","DRAG_THRESHOLD_AND_PACKET"): return
    if not check(Rules.drag(r,0,2,Vector2(40,0))["status"]=="RESTORE_SOURCE" and Rules.drag(r,0,4,Vector2(40,0))["status"]=="RESTORE_SOURCE" and Rules.drag(r,0,0,Vector2(40,0))["status"]=="RESTORE_SOURCE" and Rules.drag(r,0,-1,Vector2(40,0))["status"]=="RESTORE_SOURCE" and Rules.drag(r,1,0,Vector2(40,0))["status"]=="RESTORE_SOURCE","DRAG_INVALID_RESTORE"): return
    if not check(Rules.unequip(r,0)["code"]==1057 and Rules.unequip(r,1)["packet"].is_empty() and Rules.unequip_all(r,false)["status"]=="是否卸下所有装备？" and Rules.unequip_all(r,true)["code"]==1077 and r==original,"UNEQUIP_CONTRACT_NO_MUTATION"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    entry.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(page.call("wearing_route_preview",0)=="LOCKED_OR_UNKNOWN_SLOT" and page.call("wearing_candidates_preview",0,0)["rows"].is_empty(),"FORMAL_UNKNOWN_FENCE"): return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":5,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}]
    var inv: Array=[{"id":221111001,"instance_id":99001,"level":1,"host":90001,"slot":0},{"id":221111001,"instance_id":99002,"level":1,"host":0,"slot":-1}]
    var snapshot: Array=fixture.duplicate(true); var inv_before: Array=inv.duplicate(true)
    if not check(page.call("bind_fixture",fixture,5) and page.call("bind_wearing_inventory_fixture",inv) and page.call("wearing_route_preview",0)=="WEARING_LIST" and page.call("wearing_candidates_preview",0,0)["rows"].size()==1,"FORMAL_CATALOG_BOUND_CANDIDATE"): return
    a=page.call("wearing_equip_preview",0,99002,0)
    if not check(a["code"]==1056 and a["packet"]["m_card_inst_id"]==90001 and a["packet"]["m_slot_idx"]==0 and not a["gameplay_authorized"] and page.call("report")["slots"][0]["equipped"] and fixture==snapshot and inv==inv_before,"FORMAL_PREVIEW_NO_WRITE"): return
    if not check(not page.call("bind_wearing_inventory_fixture",[inv[1]]) and page.call("wearing_candidates_preview",0,0)["rows"].is_empty() and page.call("bind_wearing_inventory_fixture",inv) and page.call("bind_fixture",fixture,5) and page.call("wearing_candidates_preview",0,0)["rows"].is_empty(),"STALE_OR_INCOMPLETE_WITNESS_INVALIDATED"): return
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,5,90001,0),"INDEPENDENT_HOST_ENTRY"): return
    await process_frame; await process_frame
    var battle: Control=page.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if not check(battle!=null and not battle.call("_wearing_main_mode") and battle.call("bind_wearing_inventory_fixture",inv) and battle.call("wearing_candidates_preview",0,0)["rows"].size()==1 and battle.call("wearing_unequip_preview",0)["code"]==1057 and battle.call("wearing_unequip_all_preview",true)["code"]==1077,"INDEPENDENT_HOST_CONTRACT"): return
    (battle.get_node("UIFormBattle/idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(page.get_node_or_null("NativePage_FormBattle_A11O1B")==null and page.call("report")["selected"]==90001 and fixture==snapshot and inv==inv_before,"RETURN_NO_MUTATION"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O2_WEARING_RULES_SMOKE_PASS checks=19 master_blocked=14"); quit(0)
