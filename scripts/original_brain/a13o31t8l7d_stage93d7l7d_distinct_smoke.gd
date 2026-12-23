extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_battle_stun_break_projection_stage93d7l7d.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const POLICY="LOCAL_STUN_BREAK_PROJECTION_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L7D_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L7D_CHECK_PASS "+tag);return true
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
    OS.set_environment("JN_O13_T8L7D_EXPLICIT_TEST","0")
    if not ck(p.call("project_d","STUN_MIXED",POLICY).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7D_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8K4_WRITE","1")
    if not ck(p.call("project_d","STUN_MIXED",POLICY).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8K4_WRITE","0")
    if not ck(p.call("project_d","STUN_MIXED","ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","POLICY_FENCE"):return
    if not ck(p.call("project_d","UNKNOWN",POLICY).get("reason")=="CASE_NOT_ADMITTED","UNKNOWN_CASE"):return
    var rows: Variant=p.call("cases_d")
    if not ck(rows is Array and rows.size()==13,"PINNED_CASES"):return
    var expected: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7D_EXPECTED")))
    var source: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7D_LUA")))
    var consumers: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7D_CONSUMERS")))
    var results: Dictionary={};var normalized: Dictionary={};var actual_consumers: Dictionary={};var casts: int=0;var marks: int=0;var triggers: int=0;var held: bool=true;var no_reward: bool=true
    for row in rows:
        var n: String=row["name"];var v: Dictionary=p.call("project_d",n,POLICY)
        if not eq(v,expected[n]):print("93D7L7D_DETAIL ",n," actual=",JSON.stringify(v)," expected=",JSON.stringify(expected[n]))
        if not ck(eq(v,expected[n]),"CASE_"+n):return
        results[n]=v
        for k in ["combat_authorized","settlement_authorized","published","trusted_report_bound","playback_certified","account_equipped"]:
            if v[k]:held=false
        if not v["ok"]:
            if v["wire"]!="":held=false
            continue
        if not v["status_policy_held"]:held=false
        var decoded: Dictionary=v["decoded"];var report: Dictionary=Norm.normalize(decoded["report"])
        normalized[n]={"decoded":decoded,"normalized":report};casts+=int(v["cast_count"])
        var hp: Dictionary={};var valid: bool=true;var action_index: int=0;var cs: Array=[];var consumed: Array=[]
        for f in report["m_fighters"]:hp[str(int(f["m_pos"]))]=int(f["m_hp"])
        for r in range(report["m_rounds"].size()):
            for a in report["m_rounds"][r]:
                var typ: int=int(a["m_action_type"])
                if typ==0:continue
                var actor: int=int(a["m_fighter_pos"]);var e: Dictionary=v["actions"][action_index];action_index+=1
                if hp[str(actor)]<=0 or int(e["actor"])!=actor or int(e["round"])!=r+1 or typ!=(int(v["action_type"]) if e["skill"] else 2):valid=false
                var o: Dictionary={"hurt":[],"kill":[],"marks":[]};var index: int=0;var seen: Dictionary={}
                for t in a["m_action_data"].get("m_triggers",[]):
                    if int(t["m_type"])!=1 or int(t["m_trigger_hurt"])!=0 or int(t["m_critical"])!=0:valid=false
                    consumed.append({"round":r+1,"actor":actor,"trigger_hurt":0});triggers+=1
                for x in a["m_action_data"]["m_effects"]:
                    var et: int=int(x["m_type"]);var target: int=int(x["m_defender_pos"]);var k: String=str(target)
                    if et==12:
                        if typ!=11 or not seen.has(target) or hp[k]<=0:valid=false
                        o["marks"].append({"pos":target,"kind":"dingshen"});marks+=1;continue
                    var ee: Dictionary=e["effects"][index];index+=1;var hurt: int=int(x["m_hp_hurt"])
                    if seen.has(target) or int(ee["target"])!=target or int(ee["hp_before"])!=hp[k] or int(ee["applied_damage"])!=hurt or hurt<=0 or hurt>hp[k]:valid=false
                    seen[target]=true;hp[k]=int(hp[k])-hurt
                    if int(ee["hp_after"])!=hp[k] or bool(ee["critical"])!=bool(x["m_critical"]) or et!=(4 if e["skill"] else 1)+int(hp[k]==0):valid=false
                    o["hurt"].append({"pos":target,"hurt":hurt,"critical":int(x["m_critical"])})
                    if hp[k]==0:o["kill"].append(target)
                    if int(x.get("m_pojia",0))==1:
                        if typ!=10 or hp[k]<=0:valid=false
                        o["marks"].append({"pos":target,"kind":"pojia"});marks+=1
                if index!=e["effects"].size():valid=false
                if e["skill"]:cs.append(o)
        if not ck(valid and action_index==v["actions"].size() and eq(hp,v["final_hp"]) and eq(consumed,v["trigger_consumptions"]),"HP_PROTOCOL_"+n):return
        actual_consumers[n]=cs
        if decoded.get("has_drop_event",false) or not eq(decoded["report"]["m_drops"],[{"m_type":3}]):no_reward=false
        var result: Dictionary=decoded["report"]["m_result"]
        for key in ["m_exp","m_money","m_star","m_gold","m_exploit"]:
            if int(result.get(key,0))!=0:no_reward=false
    if not ck(eq(normalized,source),"LUA_NORMALIZATION_PARITY"):return
    if not ck(eq(actual_consumers,consumers),"LUA_CONSUMER_PARITY"):return
    if not ck(casts==10 and normalized.size()==6,"CAST_COUNTS"):return
    if not ck(marks==7 and triggers==2,"MARK_AND_TRIGGER_COUNTS"):return
    if not ck(eq(results["STUN_MIXED"]["final_hp"],results["STUN_NO_MARK"]["final_hp"]) and results["STUN_NO_MARK"]["trigger_consumptions"].is_empty(),"MARKS_NOT_DAMAGE_POLICY"):return
    if not ck(eq(results["STUN_LOSS"]["decoded"]["report"]["m_fighters_hp"],[{"fPos":0,"fHP":0}]),"DECIMAL_ZERO_HP"):return
    if not ck(no_reward,"NO_REWARD"):return
    if not ck(held,"AUTHORITY_FENCE"):return
    if not ck(eq(p.call("project_d","STUN_MIXED",POLICY),results["STUN_MIXED"]),"DETERMINISTIC"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7D_WITNESS"),FileAccess.WRITE)
    if f==null:push_error("93D7L7D_CHECK_FAIL WITNESS_OPEN");quit(2);return
    f.store_string(JSON.stringify({"results":results,"lua_parity":normalized,"consumers":actual_consumers}));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7D_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7D_PASS checks="+str(checks));quit(0)
