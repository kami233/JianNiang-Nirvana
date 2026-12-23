extends SceneTree
const Project=preload("res://scripts/original_brain/original_battle_report_projection_stage93d7l5.gd")
const Parser=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const POLICY="LOCAL_REPORT_PROJECTION_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L5_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L5_CHECK_PASS "+tag);return true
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
    var p: RefCounted=Project.new()
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","0")
    if not ck(p.call("project_l5",{},true,POLICY).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(p.call("project_l5",{},true,POLICY).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    var rows: Variant=p.call("cases_l5")
    if not ck(rows is Array and rows.size()==20,"PINNED_CASES"):return
    var results: Dictionary={};var fragment_ok: bool=true;var held: bool=true;var full_count: int=0
    for row in rows:
        var s: Dictionary=row["input"];var original: Dictionary=s.duplicate(true)
        var v: Dictionary=p.call("project_l5",s,row["full"],POLICY)
        if not eq(v,row["expected"]):print("93D7L5_DETAIL "+str(row["name"])+" got="+JSON.stringify(v)+" expected="+JSON.stringify(row["expected"]))
        if not ck(eq(v,row["expected"]) and eq(s,original),"CASE_"+str(row["name"])):return
        results[row["name"]]=v
        for f in v["fragments"]:
            for k in ["effect","status_effect"]:
                if f[k]!="" and Parser.record("EFFECT",f[k])==null:fragment_ok=false
        if v["wire"]!="":full_count+=1
        if v["combat_authorized"] or v["settlement_authorized"] or v["published"] or v["trusted_report_bound"] or v["playback_certified"]:held=false
    if not ck(fragment_ok,"EFFECT_SCHEMA"):return
    if not ck(full_count==3 and results["WIRE_ALLY_WIN"]["decoded"]["report"]["m_result"]=={"m_type":1,"m_exp":0,"m_level_up":0,"m_money":0,"m_star":0},"NO_REWARDS_WIN"):return
    if not ck(results["WIRE_ENEMY_WIN"]["decoded"]["report"]["m_fighters_hp"]==[{"fPos":2,"fHP":0}],"DECIMAL_FINAL_HP_ZERO"):return
    if not ck(results["WIRE_MULTI_ROUND"]["decoded"]["report"]["m_rounds"].size()==3,"MULTI_ROUND_BOUNDARY"):return
    if not ck(results["INFLICT_NORMAL"]["fragments"][0]["status_effect"]=="c,6" and results["INFLICT_SKILL"]["fragments"][0]["status_effect"]=="d,6","STATUS_CHANNEL_CODES"):return
    if not ck(results["MAX_DAMAGE"]["fragments"][0]["effect"]==p.call("rec_l5",[5,6,4294967295,1,0]),"CAPPED_DAMAGE"):return
    if not ck(held,"AUTHORITY_FENCE"):return
    if not ck(p.call("project_l5",rows[0]["input"],true,"ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","POLICY_FENCE"):return
    if not ck(p.call("project_l5",{},true,POLICY).get("reason")=="TRIAL_SCENARIO_FIELDS","INVALID_INPUT_FENCE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L5_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS_OPEN"):return
    f.store_string(JSON.stringify(results));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L5_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L5_PASS checks="+str(checks));quit(0)
