extends SceneTree
const Trial=preload("res://scripts/original_brain/original_battle_skill_status_trial_stage93d7l4.gd")
const Round=preload("res://scripts/original_brain/original_battle_round_trial_stage93d7l3.gd")
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const POLICY="LOCAL_SKILL_STATUS_TRIAL_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L4_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L4_CHECK_PASS "+tag);return true
# JSON numbers are floats in the parsed fixtures; compare numeric values, not numeric storage types.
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
func trial(t: RefCounted,s: Dictionary) -> Dictionary:
    return t.call("simulate_l4",s,POLICY)
func neutral(a: Dictionary,b: Dictionary) -> bool:
    for k in ["rounds","outcome","rng_final","fighters"]:
        if not eq(a[k],b[k]):return false
    if a["events"].size()!=b["events"].size():return false
    for i in range(b["events"].size()):
        var e: Dictionary=a["events"][i]
        if e["blocked"] or e["action"]!="NORMAL":return false
        for k in b["events"][i]:
            if not eq(e[k],b["events"][i][k]):return false
    return true
func _run() -> void:
    var t: RefCounted=Trial.new()
    OS.set_environment("JN_O13_T8L4_EXPLICIT_TEST","0")
    if not ck(trial(t,{}).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L4_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(trial(t,{}).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    OS.set_environment("JN_O13_T8L3_EXPLICIT_TEST","0")
    if not ck(trial(t,{}).get("reason")=="READ_SCOPE","L3_SCOPE_FENCE"):return
    OS.set_environment("JN_O13_T8L3_EXPLICIT_TEST","1")
    var rows: Variant=t.call("cases_l4")
    if not ck(rows is Array and rows.size()==13,"PINNED_CASES"):return
    var results: Dictionary={}
    for row in rows:
        var s: Dictionary=row["input"]
        var snapshot: Dictionary=s.duplicate(true)
        var r: Dictionary=trial(t,s)
        if not eq(r,row["expected"]):print("93D7L4_DETAIL "+str(row["name"])+" got="+JSON.stringify(r)+" expected="+JSON.stringify(row["expected"]))
        if not ck(eq(r,row["expected"]) and eq(s,snapshot),"CASE_"+str(row["name"])):return
        results[row["name"]]=r
    var r3: RefCounted=Round.new()
    var base: Dictionary=rows[0]["input"]
    if not ck(neutral(results["NEUTRAL_L3"],r3.call("simulate_l3",base["base"],"LOCAL_ROUND_TRIAL_V1")),"NEUTRAL_L3_PARITY"):return
    if not ck(neutral(results["ACTUAL_UNMODIFIED"],r3.call("simulate_l3",rows[12]["input"]["base"],"LOCAL_ROUND_TRIAL_V1")),"ACTUAL_L3_PARITY"):return
    var c: RefCounted=Calc.new()
    var a: Dictionary=c.call("inputs_l2")
    if not ck(a.get("ok",false),"PINNED_REAL_CHANNELS"):return
    var ms: Array=a["attributes"]["main_slots"]
    var ss: Array=a["attributes"]["support_slots"]
    if not ck(ms[0]["instance_id"]==902 and ms[0]["gear_source"].is_empty() and ms[0]["modifier_source"]["talents"][0]["type"]=="fabao_hurt+" and absf(float(ms[0]["modifier_source"]["talents"][0]["val"])-0.719)<0.000001,"UNEQUIPPED_TALENT_HELD"):return
    if not ck(ms[2]["instance_id"]==904 and ms[2]["modifier_source"]["talents"][0]["type"]=="break" and ss[0]["instance_id"]==935 and a["attributes"]["reserve_gear"].size()==3,"BREAK_SUPPORT_RESERVE_HELD"):return
    if not ck(eq(trial(t,rows[5]["input"]),results["DISTINCT_CHANNELS"]),"DETERMINISTIC"):return
    if not ck(t.call("simulate_l4",base,"ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","SERVER_POLICY_FENCE"):return
    var b: Dictionary=base.duplicate(true);b["trusted"]=true
    if not ck(trial(t,b).get("reason")=="SCENARIO_FIELDS","TRUST_FENCE"):return
    b=base.duplicate(true);b["base"]["seed"]=0
    if not ck(trial(t,b).get("reason")=="BASE_SEED_RANGE","BASE_VALIDATION"):return
    b=base.duplicate(true);b["skills"]=[{"pos":0,"power_bp":10000,"inflict":"SSDisableAttack","gear_id":1}]
    if not ck(trial(t,b).get("reason")=="SKILL_FIELDS","FAKE_GEAR_FENCE"):return
    b=base.duplicate(true);b["skills"]=[{"pos":0,"power_bp":30001,"inflict":""}]
    if not ck(trial(t,b).get("reason")=="SKILL_POLICY","SKILL_POWER_FENCE"):return
    b=base.duplicate(true);b["skills"]=[{"pos":0,"power_bp":10000,"inflict":"SHIELD"}]
    if not ck(trial(t,b).get("reason")=="SKILL_POLICY","UNKNOWN_STATUS_FENCE"):return
    b=rows[1]["input"].duplicate(true);b["skills"].append(b["skills"][0].duplicate(true))
    if not ck(trial(t,b).get("reason")=="SKILL_POSITION","DUPLICATE_SKILL_FENCE"):return
    b=base.duplicate(true);b["modifiers"]=[{"pos":0,"out_bp":10001,"reduce_bp":0}]
    if not ck(trial(t,b).get("reason")=="MODIFIER_RATE","MODIFIER_RATE_FENCE"):return
    b=base.duplicate(true);b["modifiers"]=[{"pos":0,"out_bp":0,"reduce_bp":0.5}]
    if not ck(trial(t,b).get("reason")=="MODIFIER_RATE","FRACTION_FENCE"):return
    b=base.duplicate(true);b["initial_status"]=[{"pos":0,"kind":"SSDisableAttack","id":2}]
    if not ck(trial(t,b).get("reason")=="STATUS_POLICY","STATUS_ID_FENCE"):return
    b=base.duplicate(true);b["initial_status"]=[{"pos":11,"kind":"SSDisableAttack","id":1}]
    if not ck(trial(t,b).get("reason")=="STATUS_POSITION","ABSENT_STATUS_OWNER_FENCE"):return
    b=base.duplicate(true);b["initial_status"]=[]
    for i in range(49):b["initial_status"].append({"pos":0,"kind":"SSDisableAttack","id":i+1})
    if not ck(trial(t,b).get("reason")=="CHANNEL_COUNT","STACK_BOUND"):return
    b=base.duplicate(true);b["base"]["fighters"]=[];b["base"]["max_rounds"]=100;b["base"]["hit_bp"]=0
    for i in range(12):b["base"]["fighters"].append({"pos":i,"att":1,"def":1,"hp":1,"max_hp":1})
    var bound: Dictionary=trial(t,b)
    if not ck(bound.get("ok",false) and bound["events"].size()==1200 and bound["outcome"]=="ROUND_LIMIT","BOUNDED_ACTIONS"):return
    var path: String=OS.get_environment("JN_O13_T8L4_CASES")
    OS.set_environment("JN_O13_T8L4_CASES",path+".missing")
    if not ck(t.call("cases_l4")==null,"MISSING_CASE_FENCE"):return
    OS.set_environment("JN_O13_T8L4_CASES",path)
    var dst: String=OS.get_environment("JN_O13_T8L4_WITNESS")
    var out: FileAccess=FileAccess.open(dst,FileAccess.WRITE)
    if not ck(out!=null,"WITNESS_OPEN"):return
    out.store_string(JSON.stringify(results,"",true,true));out.close()
    if not ck(FileAccess.file_exists(dst),"WITNESS_WRITTEN"):return
    print("93D7L4_PASS checks="+str(checks));quit(0)
