extends RefCounted
# Independent experimental scheduler. No Store, transport, report admission or persistence.
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const POLICY="LOCAL_ROUND_TRIAL_V1"
const CASE_SHA="8f3d79cb647442fcf45d916730a2878765a353cff0a41105fed92e61af38c721"
const RNG_MOD: int=2147483647
func scope_l3() -> bool:
    var c: RefCounted=Calc.new()
    return OS.get_environment("JN_O13_T8L3_EXPLICIT_TEST")=="1" and c.call("scope_l2")
func deny_l3(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"combat_authorized":false,"settlement_authorized":false,"published":false,"enemy_authorized":false}
func cases_l3() -> Variant:
    if not scope_l3():return null
    var c: RefCounted=Calc.new()
    return c.call("pinned_l2","JN_O13_T8L3_CASES",CASE_SHA)
func alive_l3(fs: Dictionary,side: int) -> Array[int]:
    var out: Array[int]=[]
    for p in range(side*6,side*6+6):
        if fs.has(p) and int(fs[p]["hp"])>0:out.append(p)
    return out
func next_rng_l3(state: int) -> int:
    return (state*48271)%RNG_MOD
func simulate_l3(s: Dictionary,policy: String) -> Dictionary:
    if not scope_l3():return deny_l3("READ_SCOPE")
    if policy!=POLICY:return deny_l3("POLICY_NOT_APPROVED")
    var c: RefCounted=Calc.new()
    if s.size()!=5 or not s.has_all(["fighters","seed","max_rounds","hit_bp","crit_bp"]):return deny_l3("SCENARIO_FIELDS")
    if not c.call("whole_l2",s["seed"],1,RNG_MOD-1):return deny_l3("SEED_RANGE")
    if not c.call("whole_l2",s["max_rounds"],1,100):return deny_l3("ROUND_RANGE")
    for k in ["hit_bp","crit_bp"]:
        if not c.call("whole_l2",s[k],0,10000):return deny_l3("RATE_RANGE")
    if not s["fighters"] is Array or s["fighters"].size()<2 or s["fighters"].size()>12:return deny_l3("FIGHTER_COUNT")
    var fs: Dictionary={}
    for v in s["fighters"]:
        if not v is Dictionary or v.size()!=5 or not v.has_all(["pos","att","def","hp","max_hp"]):return deny_l3("FIGHTER_FIELDS")
        if not c.call("whole_l2",v["pos"],0,11):return deny_l3("POSITION_RANGE")
        var p: int=int(v["pos"])
        if fs.has(p):return deny_l3("DUPLICATE_POSITION")
        for k in ["att","def","hp","max_hp"]:
            if not c.call("whole_l2",v[k],0,4294967295):return deny_l3("STAT_RANGE")
        if v["max_hp"]==0 or v["hp"]>v["max_hp"]:return deny_l3("HP_RANGE")
        fs[p]={"pos":p,"att":int(v["att"]),"def":int(v["def"]),"hp":int(v["hp"]),"max_hp":int(v["max_hp"])}
    if alive_l3(fs,0).is_empty() or alive_l3(fs,1).is_empty():return deny_l3("EMPTY_LIVING_SIDE")
    var state: int=int(s["seed"])
    var events: Array=[]
    var rounds: int=0
    var outcome: String="ROUND_LIMIT"
    for r in range(1,int(s["max_rounds"])+1):
        rounds=r
        for i in range(12):
            # Local only: 0,6,1,7,...5,11. Dead/empty slots consume no draws.
            var p: int=(i>>1)+(i%2)*6
            if not fs.has(p) or int(fs[p]["hp"])==0:continue
            var targets: Array[int]=alive_l3(fs,0 if p>=6 else 1)
            if targets.is_empty():break
            var t: int=targets[0]
            var a: Dictionary=fs[p]
            var b: Dictionary=fs[t]
            state=next_rng_l3(state)
            var hit_roll: int=state%10000
            state=next_rng_l3(state)
            var critical_roll: int=state%10000
            var hit: bool=hit_roll<int(s["hit_bp"])
            var critical: bool=hit and critical_roll<int(s["crit_bp"])
            var hp_before: int=int(b["hp"])
            var damage: Dictionary=c.call("attack_l2",{"att":a["att"],"def":b["def"],"hp":hp_before,"hit":hit,"critical":critical},"LOCAL_BASIC_ATTACK_TRIAL_V1")
            if not damage.get("ok",false):return deny_l3("L2_ATTACK_REJECTED")
            b["hp"]=damage["hp_after"]
            events.append({"round":r,"actor":p,"target":t,"hit_roll":hit_roll,"critical_roll":critical_roll,"hit":hit,"critical":critical,"raw_damage":damage["raw_damage"],"applied_damage":damage["applied_damage"],"hp_before":hp_before,"hp_after":b["hp"]})
            if alive_l3(fs,0).is_empty() or alive_l3(fs,1).is_empty():break
        if alive_l3(fs,0).is_empty() or alive_l3(fs,1).is_empty():
            outcome="ENEMY_WIN" if alive_l3(fs,0).is_empty() else "ALLY_WIN"
            break
    var fighters: Array=[]
    for p in range(12):
        if fs.has(p):fighters.append(fs[p])
    return {"ok":true,"policy":POLICY,"original_server_formula":false,"combat_authorized":false,"settlement_authorized":false,"published":false,"enemy_authorized":false,"hp_policy":"EXPLICIT_TRIAL_HP_ONLY","rounds":rounds,"outcome":outcome,"rng_final":state,"events":events,"fighters":fighters}
