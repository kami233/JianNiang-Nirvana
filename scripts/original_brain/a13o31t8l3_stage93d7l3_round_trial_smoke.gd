extends SceneTree
const Trial=preload("res://scripts/original_brain/original_battle_round_trial_stage93d7l3.gd")
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const POLICY="LOCAL_ROUND_TRIAL_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L3_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L3_CHECK_PASS "+tag);return true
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
func run_trial(t: RefCounted,s: Dictionary) -> Dictionary:
    return t.call("simulate_l3",s,POLICY)
func _run() -> void:
    var t: RefCounted=Trial.new()
    OS.set_environment("JN_O13_T8L3_EXPLICIT_TEST","0")
    if not ck(run_trial(t,{}).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L3_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(run_trial(t,{}).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    OS.set_environment("JN_O13_T8L2_EXPLICIT_TEST","0")
    if not ck(run_trial(t,{}).get("reason")=="READ_SCOPE","L2_SCOPE_FENCE"):return
    OS.set_environment("JN_O13_T8L2_EXPLICIT_TEST","1")
    var rows: Variant=t.call("cases_l3")
    if not ck(rows is Array and rows.size()==12,"PINNED_CASES"):return
    var results: Dictionary={}
    for row in rows:
        var s: Dictionary=row["input"]
        var snapshot: Dictionary=s.duplicate(true)
        var r: Dictionary=run_trial(t,s)
        if not eq(r,row["expected"]):print("93D7L3_DETAIL "+str(row["name"])+" got="+JSON.stringify(r)+" expected="+JSON.stringify(row["expected"]))
        if not ck(eq(r,row["expected"]) and eq(s,snapshot),"CASE_"+str(row["name"])):return
        results[row["name"]]=r
    var base: Dictionary=rows[8]["input"]
    if not ck(eq(run_trial(t,base),results["SEEDED_MIX"]),"REPEAT_SEED"):return
    var reordered: Dictionary=base.duplicate(true)
    reordered["fighters"].reverse()
    if not ck(eq(run_trial(t,reordered),results["SEEDED_MIX"]),"INPUT_ORDER_INDEPENDENT"):return
    if not ck(not eq(results["SEEDED_MIX"]["events"],results["SEED_VARIANT"]["events"]),"SEED_VARIATION"):return
    var c: RefCounted=Calc.new()
    var a: Dictionary=c.call("inputs_l2")
    var actual: Dictionary=rows[11]["input"]
    var expected_players: Array=[]
    if not ck(a.get("ok",false),"L2_PINNED_ATTRIBUTES"):return
    for m in a["attributes"]["main_slots"]:
        if m!=null:expected_players.append({"pos":m["pos"],"att":m["attributes"]["att"],"def":m["attributes"]["def"],"hp":m["stored_hp"],"max_hp":m["stored_max_hp"]})
    if not ck(expected_players.size()==2 and eq(actual["fighters"].slice(0,2),expected_players) and a["attributes"]["support_slots"][0]["instance_id"]==935 and a["attributes"]["reserve_gear"].size()==3,"ACTUAL_PLAYER_INPUT_ONLY"):return
    if not ck(t.call("simulate_l3",base,"ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","SERVER_POLICY_FENCE"):return
    var b: Dictionary=base.duplicate(true);b["trusted"]=true
    if not ck(run_trial(t,b).get("reason")=="SCENARIO_FIELDS","SCENARIO_FIELDS_FENCE"):return
    b=base.duplicate(true);b["seed"]=0
    if not ck(run_trial(t,b).get("reason")=="SEED_RANGE","ZERO_SEED_FENCE"):return
    b=base.duplicate(true);b["seed"]=2147483647
    if not ck(run_trial(t,b).get("reason")=="SEED_RANGE","MAX_SEED_FENCE"):return
    b=base.duplicate(true);b["max_rounds"]=101
    if not ck(run_trial(t,b).get("reason")=="ROUND_RANGE","ROUND_LIMIT_FENCE"):return
    b=base.duplicate(true);b["hit_bp"]=10001
    if not ck(run_trial(t,b).get("reason")=="RATE_RANGE","RATE_FENCE"):return
    b=base.duplicate(true);b["crit_bp"]=0.5
    if not ck(run_trial(t,b).get("reason")=="RATE_RANGE","FRACTION_RATE_FENCE"):return
    b=base.duplicate(true);b["fighters"]=[]
    if not ck(run_trial(t,b).get("reason")=="FIGHTER_COUNT","EMPTY_FIGHTER_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["extra"]=1
    if not ck(run_trial(t,b).get("reason")=="FIGHTER_FIELDS","FIGHTER_FIELDS_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["pos"]=12
    if not ck(run_trial(t,b).get("reason")=="POSITION_RANGE","POSITION_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["pos"]=6
    if not ck(run_trial(t,b).get("reason")=="DUPLICATE_POSITION","DUPLICATE_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["att"]=-1
    if not ck(run_trial(t,b).get("reason")=="STAT_RANGE","STAT_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["hp"]=101
    if not ck(run_trial(t,b).get("reason")=="HP_RANGE","HP_FENCE"):return
    b=base.duplicate(true);b["fighters"][0]["hp"]=0;b["fighters"][2]["hp"]=0
    if not ck(run_trial(t,b).get("reason")=="EMPTY_LIVING_SIDE","DEAD_SIDE_FENCE"):return
    b=base.duplicate(true);b["fighters"]=[];b["max_rounds"]=100;b["hit_bp"]=0
    for i in range(12):b["fighters"].append({"pos":i,"att":1,"def":1,"hp":1,"max_hp":1})
    var bound: Dictionary=run_trial(t,b)
    if not ck(bound.get("ok",false) and bound["events"].size()==1200 and bound["rounds"]==100 and bound["outcome"]=="ROUND_LIMIT","BOUNDED_ACTION_COUNT"):return
    var path: String=OS.get_environment("JN_O13_T8L3_CASES")
    OS.set_environment("JN_O13_T8L3_CASES",path+".missing")
    if not ck(t.call("cases_l3")==null,"MISSING_CASE_FENCE"):return
    OS.set_environment("JN_O13_T8L3_CASES",path)
    var dst: String=OS.get_environment("JN_O13_T8L3_WITNESS")
    var out: FileAccess=FileAccess.open(dst,FileAccess.WRITE)
    if not ck(out!=null,"WITNESS_OPEN"):return
    out.store_string(JSON.stringify(results,"",true,true));out.close()
    if not ck(FileAccess.file_exists(dst),"WITNESS_WRITTEN"):return
    print("93D7L3_PASS checks="+str(checks));quit(0)
