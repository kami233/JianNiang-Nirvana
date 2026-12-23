extends SceneTree
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
var checks: int=0
func _initialize() -> void:call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L2_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L2_CHECK_PASS "+tag);return true
func _run() -> void:
    var c: RefCounted=Calc.new()
    OS.set_environment("JN_O13_T8L2_EXPLICIT_TEST","0")
    if not ck(c.call("attack_l2",{},"LOCAL_BASIC_ATTACK_TRIAL_V1").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L2_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T5B4C_WRITE","1")
    if not ck(not c.call("inputs_l2").get("ok",false),"WRITE_FENCE"):return
    OS.set_environment("JN_O13_T5B4C_WRITE","0")
    var data: Dictionary=c.call("inputs_l2")
    if not ck(data.get("ok",false),"PINNED_INPUTS"):return
    var a: Dictionary=data["attributes"]
    var m: Array=a["main_slots"]
    if not ck(a["generation"]==286 and m[0]["instance_id"]==902 and m[1]==null and m[2]["instance_id"]==904,"ACTUAL_SPARSE_INPUT"):return
    if not ck(m[0]["attributes"]["att"]==79134 and m[2]["attributes"]["att"]==2151 and a["support_slots"][0]["instance_id"]==935,"ACTUAL_ATTRIBUTE_SOURCE"):return
    if not ck(m[0]["attributes"]["hp"]==153455 and m[0]["stored_max_hp"]==4000 and a["damage_formula_status"]=="SERVER_FORMULA_UNAVAILABLE","HP_POLICY_HELD"):return
    var src: Dictionary=data["source"]
    for i in range(src["hp"].size()):
        var v: Dictionary=src["hp"][i];var r: Dictionary=c.call("hp_l2",v)
        if not ck(r.get("ok",false) and r["hp"]==v["expected"]["hp"] and r["max_hp"]==v["expected"]["max_hp"],"SOURCE_HP_"+str(i)):return
    for i in range(src["race"].size()):
        var v: Dictionary=src["race"][i]
        if not ck(c.call("race_l2",v["a"],v["b"])==v["expected"],"SOURCE_RACE_"+str(i)):return
    for v in data["local"]:
        var r: Dictionary=c.call("attack_l2",v,"LOCAL_BASIC_ATTACK_TRIAL_V1")
        if not ck(r.get("ok",false) and r["raw_damage"]==v["expected"]["raw_damage"] and r["applied_damage"]==v["expected"]["applied_damage"] and r["hp_after"]==v["expected"]["hp_after"] and not r["original_server_formula"] and not r["combat_authorized"] and not r["settlement_authorized"] and not r["published"],"LOCAL_"+str(v["name"])):return
    if not ck(c.call("attack_l2",data["local"][0],"ORIGINAL_SERVER").get("reason")=="POLICY_NOT_APPROVED","NO_SERVER_IMPERSONATION"):return
    var bad: Dictionary=data["local"][0].duplicate(true);bad["att"]=-1
    if not ck(c.call("attack_l2",bad,"LOCAL_BASIC_ATTACK_TRIAL_V1").get("reason")=="ATTACK_INPUT","NEGATIVE_FENCE"):return
    bad=data["local"][0].duplicate(true);bad["att"]=1.5
    if not ck(c.call("attack_l2",bad,"LOCAL_BASIC_ATTACK_TRIAL_V1").get("reason")=="ATTACK_INPUT","FRACTION_FENCE"):return
    bad=data["local"][0].duplicate(true);bad["hit"]=false;bad["critical"]=true
    if not ck(c.call("attack_l2",bad,"LOCAL_BASIC_ATTACK_TRIAL_V1").get("reason")=="OUTCOME_CONFLICT","OUTCOME_FENCE"):return
    bad=src["hp"][0].duplicate(true);bad["hp"]=101
    if not ck(c.call("hp_l2",bad).get("reason")=="HP_ORDER","HP_ORDER_FENCE"):return
    if not ck(a["support_slots"][0]["attributes"]["att"]==18500 and a["reserve_gear"].size()==3,"SUPPORT_AND_RESERVE_HELD"):return
    var path: String=OS.get_environment("JN_O13_T8L2_ATTR")
    OS.set_environment("JN_O13_T8L2_ATTR",path+".missing")
    if not ck(not c.call("inputs_l2").get("ok",false),"MISSING_FIXTURE_FENCE"):return
    OS.set_environment("JN_O13_T8L2_ATTR",path)
    print("93D7L2_PASS checks="+str(checks));quit(0)
