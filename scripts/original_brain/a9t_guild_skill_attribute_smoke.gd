extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_guild_skill_attribute_stage34.gd")
const Gate = preload("res://scripts/original_brain/original_guild_skill_gate_stage34.gd")
const CODE = 9009016
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(value: bool, label: String) -> bool:
    if value:
        passed += 1
        print("A9T_CHECK_PASS "+label)
        return true
    push_error("A9T_GUILD_SKILL_ATTRIBUTE_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("guild_snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _row(id: int, lvl: int, exp: int) -> Dictionary:
    return {"m_Id":id,"m_Level":lvl,"m_Exp":exp}
func _notify(rows: Array) -> bool:
    return bool(port.call("decoded_skill_notify",CODE,rows))
func _skills() -> Dictionary:
    return port.call("skill_additions")
func _progress(id: int) -> Dictionary:
    return port.call("skill_progress",id)
func _attrs(inst: int, skip: bool = false) -> Dictionary:
    return port.call("source_attributes",inst,skip)
func _snap() -> Dictionary:
    return port.call("guild_snapshot")
func _run() -> void:
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var gate: RefCounted = Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var gear: Dictionary = {"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}
    var cards: Array = [{"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":gear}],"m_NowHp":400,"m_NowDamagedState":2},{"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":3}]
    var forms: Array = [{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(not bool(port.call("open_enchant_fixture",record,owner,0,0,[])) and not _notify([]),"CLOSED_AND_OLD_ENTRY_BLOCKED"): return
    if not _ok(bool(port.call("open_guild_fixture",record,owner,0,0)),"SOURCE_SKILL_TABLE_INIT"): return
    if not _ok(_skills()=={"ok":true,"hp":0,"att":0,"def":0} and _progress(1)["level"]==1 and _progress(2)["level"]==1 and _snap()["skills"].size()==2,"NONEMPTY_INITIAL_CONFIG_ZERO_EXP"): return
    var original: Dictionary = _attrs(901)
    if not _ok(bool(original.get("ok",false)) and original["hp"]==829 and original["att"]==553 and original["def"]==306,"A9R_ZERO_SKILL_EQUIVALENCE"): return
    var init: Dictionary = _snap()
    if not _ok(not bool(port.call("open_guild_fixture",record,owner,0,0)) and _snap()==init,"REOPEN_BLOCKED_NO_RESET"): return
    # Every source level, both skills, boundary around attribute divisor,
    # exact-full and above-full values. Actual cumulative EXP not clamped.
    var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9T_GUILD_SKILL_SOURCE_CONTRACT.json"))
    var cases: int = 0
    for id in [1,2]:
        var skill: Dictionary = cfg["skills"][str(id)]
        var divisor: int = int(skill["ExpToOneAttribute"])
        for lvl in range(1,11):
            var target: int = int(skill["levels"][str(lvl)]["NextLevelNeedExp"])
            var prior: int = 0 if lvl==1 else int(skill["levels"][str(lvl-1)]["NextLevelNeedExp"])
            for exp in [0,divisor-1,divisor,divisor+1,target-1,target,target+1]:
                if not _notify([_row(id,lvl,exp)]):
                    _ok(false,"NOTIFY_CASE"); return
                var p: Dictionary = _progress(id)
                var expected: int = int(floor(float(exp)/float(divisor)))
                var k: String = "att" if id==1 else "def"
                if p["level"]!=lvl or p["cumulative_exp"]!=exp or p["gift"]!=expected or _skills()[k]!=expected or p["now_exp"]!=exp-prior or p["big_exp"]!=target-prior or p["exact_full"]!=(exp==target):
                    _ok(false,"LEVEL_CASE_%d_%d_%d"%[id,lvl,exp]); return
                cases += 1
    if not _ok(cases==140,"ALL_20_CONFIG_LEVELS_140_CASES"): return
    if not _ok(_notify([_row(1,2,6000),_row(2,2,7500)]) and _skills()["att"]==600 and _skills()["def"]==500 and _progress(1)["now_exp"]==1000 and _progress(1)["big_exp"]==5000,"CUMULATIVE_VS_PROGRESS_DELTA"): return
    if not _ok(_notify([_row(1,1,1000)]) and _skills()["att"]==100 and _skills()["def"]==500 and _snap()["skills"]["1"]["levels"]["2"]["nowexp"]==6000,"PARTIAL_NOTIFY_RETAINS_OTHER_AND_OLD_LEVEL"): return
    if not _ok(_notify([_row(1,1,990),_row(99,0,123),_row(1,1,1000),_row(2,1,750)]) and _skills()=={"ok":true,"hp":0,"att":100,"def":50} and _snap()["wire"].size()==4 and _snap()["skills"].size()==2,"ORDERED_DUPLICATE_LAST_WINS_UNKNOWN_ID_IGNORED"): return
    var trace: Array = _snap()["trace"]
    if not _ok(trace.slice(trace.size()-6)==[["Assign:m_sociatySkill",4],["UpdateSkill",1,1,990],["UpdateSkill",1,1,1000],["UpdateSkill",2,1,750],["Event_SociatySkillList_Changed"],["SCGuildSkill:UpTableView",2]],"ASSIGN_MERGE_EVENT_PROJECTION_ORDER"): return
    if not _ok(_notify([]) and _snap()["wire"].is_empty() and _skills()["att"]==100 and _skills()["def"]==50,"EMPTY_NOTIFY_NOT_RESET"): return
    var before: Dictionary = _snap()
    if not _ok(not _notify([_row(1,1,42),_row(2,11,8)]) and _snap()==before,"INVALID_KNOWN_LEVEL_ATOMIC_FENCE"): return
    if not _ok(not _notify([{"m_Id":1,"m_Level":1,"m_Exp":-1}]) and not _notify([{"m_Id":1,"m_Level":1,"m_Exp":1.5}]) and not _notify([{"m_Id":1,"m_Level":1}]) and not bool(port.call("decoded_skill_notify",CODE+1,[])) and _snap()==before,"INVALID_UINT_OR_CODE_NO_MUTATION"): return
    var current: Dictionary = _attrs(901)
    var direct: Dictionary = _attrs(901,true)
    var sub: Dictionary = _attrs(902)
    if not _ok(bool(sub.get("ok",false)) and sub["att"]==2267 and sub["def"]==1140 and sub["hp"]==4289 and sub["support"]["att"]==0.0,"SUPPORT_SHIP_DIRECT_GUILD_NO_RECURSION"): return
    if not _ok(bool(direct.get("ok",false)) and direct["att"]==436 and direct["def"]==193 and direct["hp"]==829,"DIRECT_ADDITIVE_AFTER_ENCHANT"): return
    if not _ok(bool(current.get("ok",false)) and current["att"]==663 and current["def"]==364 and current["hp"]==829 and is_equal_approx(float(current["support"]["att"]),226.7) and is_equal_approx(float(current["support"]["def"]),171.0),"MAIN_DOUBLE_LAYER_SUPPORT_GUILD"): return
    var c: Dictionary = owner.call("card_alias",901)
    if not _ok(c["m_NowHp"]==400 and c["m_NowDamagedState"]==2 and _attrs(902)["hp"]==4289,"NO_CURRENT_HP_OR_STATE_WRITE"): return
    var view: Dictionary = port.call("form_display_projection",901,0)
    if not _ok(view=={"hp":829,"att":563,"def":314,"att_add":"+100","def_add":"+50"} and (port.call("form_display_projection",901,1) as Dictionary).is_empty(),"FORMMAIN_SPLITS_DIRECT_GUILD_ONLY"): return
    if not _ok(_notify([_row(1,1,5000),_row(2,1,0)]) and port.call("skill_effect_projection",false)=={"steps":[true],"enabled":true,"early_return":1},"EXACT_FULL_FIRST_SKILL_EARLY_RETURN"): return
    if not _ok(_notify([_row(1,1,5001),_row(2,1,5000)]) and port.call("skill_effect_projection",false)=={"steps":[false,true],"enabled":true,"early_return":2},"ABOVE_FULL_NOT_EQUAL_SECOND_FULL"): return
    if not _ok(_notify([_row(1,1,0),_row(2,1,0)]) and port.call("skill_effect_projection",null)=={"steps":[false,true,false,true],"enabled":true,"early_return":0} and port.call("skill_effect_projection",false)=={"steps":[false,false],"enabled":false,"early_return":0},"UNSET_OPTION_EFFECT_PROJECTION_ONLY"): return
    if not _ok((port.call("form_display_projection",901,0) as Dictionary)["att_add"]=="" and (port.call("form_display_projection",901,0) as Dictionary)["def_add"]=="","ZERO_DIRECT_GUILD_LABELS_EMPTY"): return
    if not _ok(_notify([_row(1,1,1000),_row(2,1,750)]) and bool(port.call("apply_decoded_maintenance_reply",9004160,[{"m_slot":0,"m_card_inst_id":901,"m_remain_second":8,"m_Hp_Init_":400}],[])),"NONEMPTY_GUILD_EQUIPPED_REPAIR_ADMITTED"): return
    var repair: Dictionary = port.call("snapshot")
    if not _ok(c["m_NowHp"]==517 and repair["maintain"][0]["m_cardMaxXueLiang"]==829 and repair["view"][901]["max_hp"]==680,"REPAIR_HP_INVARIANT_WITH_GUILD"): return
    port.call("manual_tick",false,false,{})
    if not _ok(c["m_NowHp"]==556,"A9Q_REPAIR_TICK_REUSED"): return
    if not _ok(bool(gate.call("audit_guild",record,owner,port)),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    if not _ok(not _notify([]) and not bool(_attrs(901).get("ok",false)) and not bool(_skills().get("ok",false)) and _snap()["skills"].is_empty(),"CLOSE_CLEARS_GUILD_FENCE"): return
    if not _ok(bool(port.call("open_guild_fixture",record,owner,0,0)) and _skills()=={"ok":true,"hp":0,"att":0,"def":0} and _progress(1)["level"]==1,"REOPEN_DEEP_COPY_FRESH_CONFIG"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    if not _ok(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"RECORD_UNBOUND"): return
    print("A9T_GUILD_SKILL_ATTRIBUTE_SMOKE_PASS checks=%d skill_cases=%d master_blocked=14" % [passed,cases])
    print("A9T_BOUNDARY DECODED_GUILD_SKILL_FIXTURE_ONLY no_real_guild no_real_notify no_real_listener no_real_UI no_real_options no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
