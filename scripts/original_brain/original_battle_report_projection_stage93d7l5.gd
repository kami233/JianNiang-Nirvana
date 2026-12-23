extends RefCounted
# Diagnostic-only projection; never a server report or settlement authority.
const Trial=preload("res://scripts/original_brain/original_battle_skill_status_trial_stage93d7l4.gd")
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const Parser=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const DIGITS="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
const IDS=[151102912,134401003,134401005,128201001]
const POLICY="LOCAL_REPORT_PROJECTION_V1"
const CASE_SHA="3b39c2359fa08b53a01855d7aa8cf5b15dcf0f7689138e5d065457a3d21b8f1c"
func scope_l5() -> bool:
    return OS.get_environment("JN_O13_T8L5_EXPLICIT_TEST")=="1" and Trial.new().scope_l4()
func deny_l5(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"combat_authorized":false,"settlement_authorized":false,"published":false,"trusted_report_bound":false,"playback_certified":false}
func cases_l5() -> Variant:
    if not scope_l5():return null
    return Calc.new().pinned_l2("JN_O13_T8L5_CASES",CASE_SHA)
func b62(n: int) -> String:
    if n<0 or n>9007199254740991:return ""
    var s: String=""
    while n>0:
        s=DIGITS.substr(n%62,1)+s
        @warning_ignore("integer_division")
        n=n/62
    return "0" if s.is_empty() else s
func rec_l5(values: Array) -> String:
    var out: PackedStringArray=[]
    for v in values:out.append(b62(int(v)))
    return ",".join(out)
func project_l5(s: Dictionary,full: bool,policy: String) -> Dictionary:
    if not scope_l5():return deny_l5("READ_SCOPE")
    if policy!=POLICY:return deny_l5("POLICY_NOT_APPROVED")
    var trial: Dictionary=Trial.new().simulate_l4(s,"LOCAL_SKILL_STATUS_TRIAL_V1")
    if not trial.get("ok",false):return deny_l5("TRIAL_"+str(trial.get("reason","INVALID")))
    var fragments: Array=[]
    var unsupported: bool=false
    for e in trial["events"]:
        var f: Dictionary={"round":e["round"],"actor":e["actor"],"target":e["target"],"action":e["action"],"blocked":e["blocked"]}
        if e["blocked"]:
            f.merge({"effect":"","status_effect":"","hold":"TRIGGER_IDENTITY_HELD"})
        else:
            var typ: int=(1 if e["action"]=="NORMAL" else 4)+int(e["hp_after"]==0)
            var vals: Array=[typ,e["target"],e["applied_damage"],int(e["critical"])]
            if typ>=4:vals.append(0)
            var status: String=""
            if e["inflict"]!="":status=rec_l5([12 if e["inflict"]=="SSDisableAttack" else 13,e["target"]])
            f.merge({"effect":rec_l5(vals),"status_effect":status,"hold":"SKILL_IDENTITY_HELD" if e["action"]=="SKILL" else ("ZERO_DAMAGE_SEMANTICS_HELD" if e["applied_damage"]==0 else "")})
        if f["hold"]!="" or f["status_effect"]!="":unsupported=true
        fragments.append(f)
    var out: Dictionary={"ok":true,"policy":POLICY,"combat_authorized":false,"settlement_authorized":false,"published":false,"trusted_report_bound":false,"playback_certified":false,"fragments":fragments,"wire":"","decoded":{},"hold":"FRAGMENT_ONLY"}
    if not full:return out
    if unsupported:out["hold"]="UNSUPPORTED_EFFECT";return out
    if not trial["outcome"] in ["ALLY_WIN","ENEMY_WIN"]:out["hold"]="ROUND_LIMIT_POLICY_HELD";return out
    var fighters: Array=s["base"]["fighters"].duplicate(true)
    fighters.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a["pos"])<int(b["pos"]))
    if fighters.size()>IDS.size():out["hold"]="DISPLAY_IDENTITY_HELD";return out
    var fighter_rows: PackedStringArray=[]
    for i in range(fighters.size()):
        var f: Dictionary=fighters[i]
        if int(f["hp"])<=0:out["hold"]="DISPLAY_IDENTITY_HELD";return out
        fighter_rows.append(rec_l5([1,f["pos"],IDS[i],0,f["max_hp"],f["max_hp"],f["hp"],1]))
    var rounds: Array=[]
    for i in range(int(trial["rounds"])):rounds.append([])
    rounds[0].append("0#0#0")
    for f in fragments:rounds[int(f["round"])-1].append("2#"+b62(int(f["actor"]))+"#3@"+str(f["effect"]))
    var round_rows: PackedStringArray=[]
    for r in rounds:round_rows.append("|".join(PackedStringArray(r)))
    var hp_rows: PackedStringArray=[]
    for f in trial["fighters"]:
        if int(f["pos"])<6:hp_rows.append(str(int(f["pos"]))+","+str(int(f["hp"])))
    var wire: String=".".join(PackedStringArray([";".join(fighter_rows),";".join(round_rows),"1,0,0,0,0" if trial["outcome"]=="ALLY_WIN" else "2","3","4#"+";".join(hp_rows)]))
    var decoded: Dictionary=Parser.parse_report(wire)
    if decoded.is_empty():return deny_l5("PARSER_REJECTED")
    out.merge({"wire":wire,"decoded":decoded,"hold":"SYNTHETIC_PREVIEW_ONLY"},true)
    return out
