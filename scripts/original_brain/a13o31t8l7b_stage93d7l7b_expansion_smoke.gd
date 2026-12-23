extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_battle_skill_expansion_stage93d7l7b.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const POLICY="LOCAL_SKILL_IDENTITY_TRIAL_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L7B_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L7B_CHECK_PASS "+tag);return true
func eq(a: Variant,b: Variant) -> bool:
    if (a is int or a is float) and (b is int or b is float):return a==b
    if typeof(a)!=typeof(b):return false
    if a is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not eq(a[k],b[k]):return false
        return true
    if a is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not eq(a[i],b[i]):return false
        return true
    return a==b
func _run() -> void:
    var p: RefCounted=Adapter.new()
    OS.set_environment("JN_O13_T8L7B_EXPLICIT_TEST","0")
    if not ck(p.call("project_l7","GUN_LV2",POLICY).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7B_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8K4_WRITE","1")
    if not ck(p.call("project_l7","GUN_LV2",POLICY).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8K4_WRITE","0")
    var rows: Variant=p.call("cases_l7")
    if not ck(rows is Array and rows.size()==12,"PINNED_CASES"):return
    var src: Variant=p.call("source_l7")
    if not ck(src is Dictionary and src["gears"].size()==3,"PINNED_IDENTITY_SOURCE"):return
    if not ck(src["account"]["main_and_support_gear_empty"] and eq(src["account"]["main_instances"],[902,904]) and eq(src["account"]["reserve_gear_ids"],[231111101,231111001,247300001]),"ACCOUNT_GEAR_HELD"):return
    if not ck(p.call("project_l7","GUN_LV2","ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","POLICY_FENCE"):return
    if not ck(p.call("project_l7","NOT_A_CASE",POLICY).get("reason")=="CASE_NOT_ADMITTED","UNKNOWN_CASE"):return
    var results: Dictionary={};var normalized: Dictionary={};var held: bool=true;var casts: int=0;var no_reward: bool=true
    for row in rows:
        var v: Dictionary=p.call("project_l7",str(row["name"]),POLICY)
        if not eq(v,row["expected"]):print("93D7L7B_DETAIL ",row["name"]," actual=",JSON.stringify(v)," expected=",JSON.stringify(row["expected"]))
        if not ck(eq(v,row["expected"]),"CASE_"+str(row["name"])):return
        results[row["name"]]=v
        for k in ["combat_authorized","settlement_authorized","published","trusted_report_bound","playback_certified","account_equipped"]:
            if v[k]:held=false
        if v["ok"]:
            casts+=int(v["cast_count"])
            var report: Dictionary=v["decoded"]["report"]
            normalized[row["name"]]={"decoded":v["decoded"],"normalized":Norm.normalize(report)}
            if not eq(report["m_drops"],[{"m_type":3}]) or v["decoded"]["has_drop_event"]:no_reward=false
            for k in report["m_result"]:
                if k!="m_type" and int(report["m_result"][k])!=0:no_reward=false
        elif v["wire"]!="":held=false
    var source: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7B_LUA")))
    if not ck(eq(normalized,source),"LUA_NORMALIZATION_PARITY"):return
    if not ck(casts==5 and normalized.size()==4,"QUEUE_COUNTS"):return
    if not ck(eq(results["GUN_ZS_REPEAT"]["queue"]["2"],[{"m_type":15,"m_fabao_id":251161001,"m_round":0},{"m_type":15,"m_fabao_id":251161001,"m_round":1}]),"MULTI_ROUND_ANNOUNCE"):return
    if not ck(eq(results["GUN_ZS_LOSS"]["decoded"]["report"]["m_fighters_hp"],[{"fPos":0,"fHP":0}]),"DECIMAL_ZERO_HP"):return
    if not ck(int(src["gears"]["255152001"]["att_type"])==4 and int(src["gears"]["221142001"]["att_type"])==5 and int(src["gears"]["251161001"]["att_type"])==6,"ADVANCED_VARIANTS"):return
    if not ck(results["TORPEDO_HELD"]["reason"]=="GEAR_NOT_ADMITTED" and results["MISSILE_HELD"]["reason"]=="GEAR_NOT_ADMITTED","DISTINCT_ACTION_HELD"):return
    if not ck(no_reward,"NO_REWARD"):return
    if not ck(held,"AUTHORITY_FENCE"):return
    if not ck(eq(p.call("project_l7","GUN_ZS_REPEAT",POLICY),results["GUN_ZS_REPEAT"]),"DETERMINISTIC"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7B_WITNESS"),FileAccess.WRITE)
    if f==null:push_error("93D7L7B_CHECK_FAIL WITNESS_OPEN");quit(2);return
    f.store_string(JSON.stringify({"results":results,"lua_parity":normalized}));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7B_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7B_PASS checks="+str(checks));quit(0)
