extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_battle_recruit_silence_projection_stage93d7l7e.gd")
const Parser=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const Consumer=preload("res://scripts/original_brain/original_skill_consumer_stage93d6t6c.gd")
const POL="LOCAL_RECRUIT_SILENCE_TRIAL_V1"
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L7E_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L7E_CHECK_PASS "+tag);return true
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
func hp_at(s: Dictionary) -> Dictionary:
    var out: Dictionary={}
    for row in s["fighter"]["fighters"]:out[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    return out
func _run() -> void:
    var p: RefCounted=Adapter.new()
    OS.set_environment("JN_O13_T8L7E_EXPLICIT_TEST","0")
    if not ck(p.call("project_e","SHIELD_HEAL",POL).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7E_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8K4_WRITE","1")
    if not ck(p.call("project_e","SHIELD_HEAL",POL).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8K4_WRITE","0")
    if not ck(p.call("project_e","SHIELD_HEAL","ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","POLICY_FENCE"):return
    if not ck(p.call("project_e","MISSING",POL).get("reason")=="CASE_NOT_ADMITTED","UNKNOWN_CASE"):return
    var rows: Variant=p.call("cases_e")
    # Verify real Godot JSON types and deny non-numeric or non-integral route codes.
    var route_codes: Array=JSON.parse_string("[8,9,71]")
    var bad_codes: Array=JSON.parse_string("[8.5,\"8\",true,null]")
    var route_ok: bool=p.call("contains_code_e",route_codes,8) and p.call("contains_code_e",route_codes,9) and p.call("contains_code_e",route_codes,71) and not p.call("contains_code_e",route_codes,7) and not p.call("contains_code_e",bad_codes,8) and p.call("contains_code_e",[8],8)
    if not ck(rows is Array and rows.size()==12 and route_ok,"PINNED_CASES"):return
    var expected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E_EXPECTED")))
    var lua: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E_LUA")))
    var results: Dictionary={};var witnesses: Dictionary={};var actions: int=0;var held: bool=true
    for c in rows:
        var n: String=c["name"];var v: Dictionary=p.call("project_e",n,POL)
        if not eq(v,expected[n]):print("93D7L7E_DETAIL ",n," actual=",JSON.stringify(v)," expected=",JSON.stringify(expected[n]))
        if not ck(eq(v,expected[n]),"CASE_"+n):return
        results[n]=v
        for k in ["combat_authorized","settlement_authorized","published","trusted_report_bound","playback_certified","account_equipped"]:
            if v[k]:held=false
        if not v["ok"]:continue
        held=held and v["absorption_held"] and v["curse_held"] and v["status_policy_held"]
        var decoded: Dictionary=Parser.parse_report(v["wire"]);var report: Dictionary=Norm.normalize(decoded["report"])
        if not ck(eq(decoded,lua[n]["decoded"]) and eq(report,lua[n]["normalized"]),"LUA_"+n):return
        var consumer: RefCounted=Consumer.new()
        if not ck(consumer.call("prepare",decoded["report"]) and eq(hp_at(consumer.call("snapshot")),{"0":c["ally_hp"],"6":c["enemy_hp"]}),"PREPARE_"+n):return
        var valid: bool=true;var index: int=0;var checkpoints: Array=[];var special: Dictionary={"hp":[],"kill":[],"marks":[]}
        for r in range(report["m_rounds"].size()):
            for i in range(report["m_rounds"][r].size()):
                var a: Dictionary=report["m_rounds"][r][i];var e: Dictionary=v["steps"][index];index+=1
                var typ: int=int(a["m_action_type"]);var actor: int=int(a["m_fighter_pos"])
                if typ!=int(e["type"]) or actor!=int(e["actor"]) or r+1!=int(e["round"]):valid=false
                var prev: Dictionary=consumer.call("snapshot");var offset: int=prev["events"].size()
                if not consumer.call("begin_action",r,i):valid=false;break
                var serial: int=int(consumer.call("snapshot")["serial"])
                if typ in [8,9]:
                    if not consumer.call("event","hurt",serial) or not eq(hp_at(consumer.call("snapshot")),hp_at(prev)):valid=false
                    if not consumer.call("event","recruit",serial):valid=false
                elif typ==71:
                    if not consumer.call("event","chenmo",serial) or not consumer.call("event","hurt",serial):valid=false
                elif not consumer.call("event","hurt",serial):valid=false
                if not consumer.call("event","kill",serial) or not consumer.call("finish_action",serial):valid=false
                var s: Dictionary=consumer.call("snapshot");var hp: Dictionary=hp_at(s)
                if not eq(hp,e["hp"]) or not s["active"].is_empty():valid=false
                var delta_events: Array=[];var deaths: Array=[];var marks: int=0;var gear_finishes: int=0
                for ev in s["events"].slice(offset):
                    match ev["kind"]:
                        "hp":delta_events.append({"pos":ev["pos"],"delta":ev["value"],"critical":ev["critical"]})
                        "death":deaths.append(ev["pos"])
                        "buff_visual":
                            if ev["value"]=="chenmo" and int(ev["pos"])==int(e["target"]):marks+=1
                            else:valid=false
                        "finish_gear":gear_finishes+=1
                var death_expected: Array=[e["target"]] if int(e["hp"][str(int(e["target"]))])==0 else []
                if not eq(delta_events,[{"pos":e["target"],"delta":e["delta"],"critical":int(e["critical"])}]) or not eq(deaths,death_expected) or marks!=(2 if e["mark"] else 0) or gear_finishes!=(0 if typ==2 else 1):valid=false
                if typ!=2:
                    special={"hp":delta_events,"kill":deaths,"marks":[{"pos":e["target"],"kind":"chenmo"}] if marks==2 else []}
                checkpoints.append({"hp":hp,"delta":delta_events,"death":deaths,"visual_marks":marks,"gear_finishes":gear_finishes})
                if not valid:break
            if not valid:break
        if not ck(valid and index==v["steps"].size() and eq(hp_at(consumer.call("snapshot")),v["final_hp"]),"CONSUMER_"+n):return
        if not ck(eq(special,lua[n]["consumer"]),"SPECIAL_"+n):return
        var end: Dictionary=consumer.call("snapshot");var drained: bool=true
        for f in end["fighter"]["fighters"]:
            if f.has("index"):drained=false
        if not ck(drained and not decoded["has_drop_event"] and eq(decoded["report"]["m_drops"],[{"m_type":3}]) and end["active"].is_empty(),"END_"+n):return
        witnesses[n]=checkpoints;actions+=index
    if not ck(actions==22 and witnesses.size()==6,"ACTION_COUNT"):return
    if not ck(eq(results["SILENCE_MARK"]["final_hp"],results["SILENCE_CONTROL"]["final_hp"]),"STATUS_POLICY_HELD"):return
    if not ck(held,"AUTHORITY_FENCE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E_WITNESS"),FileAccess.WRITE)
    if f==null:push_error("93D7L7E_CHECK_FAIL WITNESS_OPEN");quit(2);return
    f.store_string(JSON.stringify({"results":results,"checkpoints":witnesses}));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7E_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7E_PASS checks="+str(checks));quit(0)
