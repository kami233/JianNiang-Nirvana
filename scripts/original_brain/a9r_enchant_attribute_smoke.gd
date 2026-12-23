extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_fabao_enchant_attribute_stage32.gd")
const Gate = preload("res://scripts/original_brain/original_fabao_enchant_gate_stage32.gd")
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(value: bool, label: String) -> bool:
    if value:
        passed+=1
        print("A9R_CHECK_PASS "+label)
        return true
    push_error("A9R_ENCHANT_ATTRIBUTE_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _gear(fid: int, lvl: int, a: int, b: int, c: int) -> Dictionary:
    return {"m_fabao_id":221111001,"m_fabao_inst_id":fid,"m_level":1,"m_enchant_level":lvl,"m_enchant_prop_id1":a,"m_enchant_prop_id2":b,"m_enchant_prop_id3":c}
func _attrs(inst: int, skip: bool = false) -> Dictionary:
    return port.call("source_attributes",inst,skip)
func _agg(inst: int) -> Dictionary:
    return port.call("aggregate_equipped",inst)
func _row(inst: int, remain: int, hp: int) -> Dictionary:
    return {"m_slot":0,"m_card_inst_id":inst,"m_remain_second":remain,"m_Hp_Init_":hp}
func _run() -> void:
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var gate: RefCounted = Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var cards: Array = [
        {"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":_gear(701,0,600,75,200)}],"m_NowHp":400,"m_NowDamagedState":2},
        {"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":3},
        {"m_card_id":151102013,"m_card_inst_id":903,"m_level":1,"m_slots":[{"m_slot_idx":0,"m_fabao":_gear(702,6,600,75,700)},{"m_slot_idx":2,"m_fabao":_gear(703,6,600,75,65)}],"m_NowHp":2000,"m_NowDamagedState":2}]
    var forms: Array = [{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[_gear(704,6,629,75,55)],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(not bool(port.call("open_enchant_fixture",record,owner,0,0,[{}])),"UNKNOWN_GUILD_BLOCKED"): return
    if not _ok(bool(port.call("open_enchant_fixture",record,owner,0,0,[])),"EXPLICIT_EMPTY_GUILD"): return
    var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"))
    var all_count: int = 0
    for key in c["props"].keys():
        var prop: Dictionary = c["props"][key]
        for level in range(7):
            var value: float = float(prop["val"])*(1.0 if level == 0 else float(c["levels"][str(level)]["factor"]))
            var expected_color: String = "gray" if level == 0 else str(prop["color"])
            for pct_mode in [false,true]:
                var v: Dictionary = port.call("prop_value",int(key),level,pct_mode)
                var expected: float = value if float(prop["val"])>=1.0 else value*100.0
                if not bool(v.get("ok",false)) or v["kind"] != prop["type"] or v["color"] != expected_color or not is_equal_approx(float(v["value"]),expected):
                    _ok(false,"TABLE_"+key+"_"+str(level)); return
                all_count+=1
    if not _ok(all_count==3850,"ALL_275_PROPS_7_LEVELS_2_HELPERS"): return
    if not _ok(port.call("prop_value",0,99,true)=={"ok":true,"kind":"","value":0.0,"color":"while"} and not bool((port.call("prop_value",999999,1,true) as Dictionary).get("ok",false)) and not bool((port.call("prop_value",75,7,true) as Dictionary).get("ok",false)),"ZERO_AND_UNKNOWN_IDS"): return
    var card: Dictionary = owner.call("card_alias",901)
    var gear: Dictionary = owner.call("lookup_fabao",701)
    var zero: Dictionary = _attrs(901)
    if not _ok(bool(zero.get("ok",false)) and zero["hp"]==680 and zero["gear_branch"] and zero["enchant"]["flat"]["hp"]==0.0 and zero["enchant"]["pct"]["hp"]==0.0,"GRAY_EXCLUDED_EQUIPPED_BRANCH_RETAINED"): return
    if not _ok(zero["att"]==502 and zero["def"]==306 and _attrs(901,true)["att"]==286 and _attrs(901,true)["def"]==143 and _attrs(902)["att"]==2167 and _attrs(902)["def"]==1090,"SUPPORT_ONLY_MAIN_10_15_0"): return
    gear["m_enchant_level"]=1
    var active: Dictionary = _attrs(901)
    if not _ok(bool(active.get("ok",false)) and active["hp"]==829 and active["att"]==553 and active["def"]==306 and is_equal_approx(float(active["enchant"]["flat"]["hp"]),102.9) and is_equal_approx(float(active["enchant"]["pct"]["hp"]),0.0378) and card["m_NowHp"]==400,"LEVEL_ONE_SOURCE_ATTRIBUTES_NO_HP_WRITE"): return
    var multiple: Dictionary = _agg(903)
    if not _ok(bool(multiple.get("ok",false)) and is_equal_approx(float(multiple["flat"]["hp"]),254.8) and is_equal_approx(float(multiple["pct"]["hp"]),0.0936) and is_equal_approx(float(multiple["flat"]["def"]),39.0) and is_equal_approx(float(multiple["pct"]["def"]),0.0468) and (multiple["rows"] as Array).size()==6,"MULTI_GEAR_SUM_BAG_EXCLUDED"): return
    gear["m_enchant_prop_id3"]=151
    if not _ok(_attrs(901)["att"]==502 and is_equal_approx(float(_agg(901)["flat"]["att"]),0.0),"OTHER_COMBAT_TYPES_NOT_CORE_STATS"): return
    gear["m_enchant_prop_id3"]=200
    gear["m_enchant_prop_id2"]=999999
    var start: Dictionary = port.call("snapshot")
    if not _ok(not bool(_attrs(901).get("ok",false)) and not bool(port.call("apply_decoded_maintenance_reply",9004160,[_row(901,8,400)],[])) and card["m_NowHp"]==400 and port.call("snapshot")==start,"UNKNOWN_PROP_BLOCKS_REPAIR_BEFORE_HP_WRITE"): return
    gear["m_enchant_prop_id2"]=75
    gear.erase("m_enchant_level")
    if not _ok(not bool(_agg(901).get("ok",false)),"MISSING_LEVEL_NOT_ZERO"): return
    gear["m_enchant_level"]=1
    var duration: int = int(port.call("source_normal_time",1,"purple",400,829))
    if not _ok(duration==11 and bool(port.call("apply_decoded_maintenance_reply",9004160,[_row(901,8,400)],[])),"EQUIPPED_REPAIR_ADMITTED"): return
    var snap: Dictionary = port.call("snapshot")
    if not _ok(card["m_NowHp"]==517 and snap["maintain"][0]["m_cardMaxXueLiang"]==829 and snap["view"][901]["max_hp"]==680,"REPAIR_829_VIEW_680_DISTINCT"): return
    port.call("manual_tick",false,false,{})
    if not _ok(card["m_NowHp"]==556,"EQUIPPED_REPAIR_TICK"): return
    for i in range(7): port.call("manual_tick",false,false,{})
    snap=port.call("snapshot")
    if not _ok(card["m_NowHp"]==829 and snap["maintain"][0]["m_remain_second"]==0 and snap["maintain"][0]["m_card_inst_id"]==901,"FULL_HP_SLOT_RETAINED"): return
    if not _ok(bool(gate.call("audit_enchant",record,owner,port)),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    if not _ok(not bool(_attrs(901).get("ok",false)) and not bool((port.call("prop_value",75,1,true) as Dictionary).get("ok",false)),"CLOSED_FENCE"): return
    owner.call("close_isolated")
    if not _ok(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"RECORD_UNBOUND"): return
    print("A9R_ENCHANT_ATTRIBUTE_SMOKE_PASS checks=%d prop_cases=%d equipped_repair=PASS master_blocked=14" % [passed,all_count])
    print("A9R_BOUNDARY SOURCE_ENCHANT_FIXTURE_ONLY no_real_enchant no_real_repair no_real_timer no_real_network no_real_UI no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
