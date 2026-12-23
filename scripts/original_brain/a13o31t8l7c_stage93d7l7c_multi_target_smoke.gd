extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_battle_multi_target_projection_stage93d7l7c.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const POLICY="LOCAL_MULTI_TARGET_TRIAL_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L7C_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L7C_CHECK_PASS "+tag);return true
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
    OS.set_environment("JN_O13_T8L7C_EXPLICIT_TEST","0")
    if not ck(p.call("project_c","AIR_MIXED",POLICY).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7C_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8K4_WRITE","1")
    if not ck(p.call("project_c","AIR_MIXED",POLICY).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8K4_WRITE","0")
    if not ck(p.call("project_c","AIR_MIXED","ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","POLICY_FENCE"):return
    if not ck(p.call("project_c","UNKNOWN",POLICY).get("reason")=="CASE_NOT_ADMITTED","UNKNOWN_CASE"):return
    var rows: Variant=p.call("cases_c")
    if not ck(rows is Array and rows.size()==11,"PINNED_CASES"):return
    var expected: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7C_EXPECTED")))
    var source: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7C_LUA")))
    var results: Dictionary={};var normalized: Dictionary={};var casts: int=0;var held: bool=true;var no_reward: bool=true
    for row in rows:
        var n: String=row["name"];var v: Dictionary=p.call("project_c",n,POLICY)
        if not eq(v,expected[n]):print("93D7L7C_DETAIL ",n," actual=",JSON.stringify(v)," expected=",JSON.stringify(expected[n]))
        if not ck(eq(v,expected[n]),"CASE_"+n):return
        results[n]=v
        for k in ["combat_authorized","settlement_authorized","published","trusted_report_bound","playback_certified","account_equipped"]:
            if v[k]:held=false
        if v["ok"]:
            casts+=int(v["cast_count"])
            var report: Dictionary=v["decoded"]["report"]
            normalized[n]={"decoded":v["decoded"],"normalized":Norm.normalize(report)}
            if not eq(report["m_drops"],[{"m_type":3}]) or v["decoded"]["has_drop_event"]:no_reward=false
            for k in report["m_result"]:
                if k!="m_type" and int(report["m_result"][k])!=0:no_reward=false
            var hp: Dictionary={}
            for f in report["m_fighters"]:hp[str(int(f["m_pos"]))]=int(f["m_hp"])
            var replay_ok: bool=true
            for a in v["actions"]:
                var actor: String=str(int(a["actor"]));var seen: Dictionary={}
                if int(hp[actor])<=0:replay_ok=false
                for e in a["effects"]:
                    var t: String=str(int(e["target"]))
                    if seen.has(t) or int(hp[t])!=int(e["hp_before"]) or int(e["applied_damage"])<=0 or int(e["applied_damage"])>int(hp[t]):replay_ok=false
                    seen[t]=true;hp[t]=int(hp[t])-int(e["applied_damage"])
                    if int(hp[t])!=int(e["hp_after"]):replay_ok=false
            if not ck(replay_ok and eq(hp,v["final_hp"]),"HP_REPLAY_"+n):return
        elif v["wire"]!="":held=false
    if not ck(eq(normalized,source),"LUA_NORMALIZATION_PARITY"):return
    if not ck(casts==8 and normalized.size()==5,"QUEUE_COUNTS"):return
    var mixed: Array=results["AIR_MIXED"]["actions"];var first: Array=mixed[0]["effects"]
    if not ck(first.size()==3 and first[0]["applied_damage"]==60 and first[1]["applied_damage"]==45 and first[2]["applied_damage"]==12,"INDEPENDENT_DAMAGE"):return
    if not ck(first[0]["hp_after"]==0 and first[1]["hp_after"]==45 and first[2]["hp_after"]==0,"MIXED_DEATH"):return
    if not ck(mixed.size()==3 and mixed[1]["actor"]==8 and mixed[2]["effects"].size()==1 and mixed[2]["effects"][0]["target"]==8,"DEAD_SKIP_RETARGET"):return
    var critical: Array=results["AIR_CRITICAL"]["actions"][0]["effects"]
    if not ck(not critical[0]["critical"] and critical[1]["critical"],"PER_TARGET_CRITICAL"):return
    if not ck(eq(results["GUN_ZS_LOSS"]["decoded"]["report"]["m_fighters_hp"],[{"fPos":0,"fHP":0}]),"DECIMAL_ZERO_HP"):return
    if not ck(no_reward,"NO_REWARD"):return
    if not ck(held,"AUTHORITY_FENCE"):return
    if not ck(eq(p.call("project_c","AIR_MIXED",POLICY),results["AIR_MIXED"]),"DETERMINISTIC"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7C_WITNESS"),FileAccess.WRITE)
    if f==null:push_error("93D7L7C_CHECK_FAIL WITNESS_OPEN");quit(2);return
    f.store_string(JSON.stringify({"results":results,"lua_parity":normalized}));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7C_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7C_PASS checks="+str(checks));quit(0)
