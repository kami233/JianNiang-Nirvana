extends RefCounted
# Explicit experimental skill/status policy, not a server implementation.
const Round=preload("res://scripts/original_brain/original_battle_round_trial_stage93d7l3.gd")
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const POLICY="LOCAL_SKILL_STATUS_TRIAL_V1"
const NORMAL="SSDisableAttack"
const SKILL="SSDisableUseFaBao"
const CASE_SHA="a918555012b54f40a6cde1a320a2d5ead00b8545e6584e5a206fe4e2a274c06c"
func scope_l4() -> bool:
    return OS.get_environment("JN_O13_T8L4_EXPLICIT_TEST")=="1" and Round.new().scope_l3()
func deny_l4(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"combat_authorized":false,"settlement_authorized":false,"published":false,"enemy_authorized":false}
func cases_l4() -> Variant:
    if not scope_l4():return null
    return Calc.new().pinned_l2("JN_O13_T8L4_CASES",CASE_SHA)
func scale_bp(n: int,bp: int) -> int:
    # Maximum intermediate < 2^53; quotient is < 2^36, hence floor is exact here.
    return floori(float(n*bp)/10000.0)
func simulate_l4(s: Dictionary,policy: String) -> Dictionary:
    if not scope_l4():return deny_l4("READ_SCOPE")
    if policy!=POLICY:return deny_l4("POLICY_NOT_APPROVED")
    if s.size()!=4 or not s.has_all(["base","skills","modifiers","initial_status"]) or not s["base"] is Dictionary:return deny_l4("SCENARIO_FIELDS")
    var scheduler: RefCounted=Round.new()
    var c: RefCounted=Calc.new()
    var base: Dictionary=s["base"]
    # Reuse the existing validated scenario contract, including all numeric fences.
    var validated: Dictionary=scheduler.call("simulate_l3",base,"LOCAL_ROUND_TRIAL_V1")
    if not validated.get("ok",false):return deny_l4("BASE_"+str(validated.get("reason","INVALID")))
    var fs: Dictionary={};var stacks: Dictionary={};var skills: Dictionary={};var mods: Dictionary={}
    for f in base["fighters"]:
        var p: int=int(f["pos"])
        fs[p]={"pos":p,"att":int(f["att"]),"def":int(f["def"]),"hp":int(f["hp"]),"max_hp":int(f["max_hp"])}
        stacks[p]={"SSDisableAttack":[],"SSDisableUseFaBao":[]}
    for key in ["skills","modifiers","initial_status"]:
        if not s[key] is Array or s[key].size()>(48 if key=="initial_status" else 12):return deny_l4("CHANNEL_COUNT")
    for row in s["skills"]:
        if not row is Dictionary or row.size()!=3 or not row.has_all(["pos","power_bp","inflict"]):return deny_l4("SKILL_FIELDS")
        if not c.call("whole_l2",row["pos"],0,11) or not fs.has(int(row["pos"])) or skills.has(int(row["pos"])):return deny_l4("SKILL_POSITION")
        if not c.call("whole_l2",row["power_bp"],0,30000) or not row["inflict"] is String or not row["inflict"] in ["",NORMAL,SKILL]:return deny_l4("SKILL_POLICY")
        skills[int(row["pos"])]=row.duplicate(true)
    for row in s["modifiers"]:
        if not row is Dictionary or row.size()!=3 or not row.has_all(["pos","out_bp","reduce_bp"]):return deny_l4("MODIFIER_FIELDS")
        if not c.call("whole_l2",row["pos"],0,11) or not fs.has(int(row["pos"])) or mods.has(int(row["pos"])):return deny_l4("MODIFIER_POSITION")
        if not c.call("whole_l2",row["out_bp"],0,10000) or not c.call("whole_l2",row["reduce_bp"],0,10000):return deny_l4("MODIFIER_RATE")
        mods[int(row["pos"])]=row.duplicate(true)
    var serial: int=0
    for row in s["initial_status"]:
        if not row is Dictionary or row.size()!=3 or not row.has_all(["pos","kind","id"]):return deny_l4("STATUS_FIELDS")
        if not c.call("whole_l2",row["pos"],0,11) or not fs.has(int(row["pos"])):return deny_l4("STATUS_POSITION")
        serial+=1
        if not row["kind"] is String or not row["kind"] in [NORMAL,SKILL] or not c.call("whole_l2",row["id"],serial,serial):return deny_l4("STATUS_POLICY")
        stacks[int(row["pos"])][row["kind"]].append(serial)
    var state: int=int(base["seed"]);var events: Array=[];var rounds: int=0;var outcome: String="ROUND_LIMIT"
    for r in range(1,int(base["max_rounds"])+1):
        rounds=r
        for i in range(12):
            var p: int=(i>>1)+(i%2)*6
            if not fs.has(p) or int(fs[p]["hp"])==0:continue
            var targets: Array=scheduler.call("alive_l3",fs,0 if p>=6 else 1)
            if targets.is_empty():break
            var t: int=int(targets[0]);var skill: Dictionary=skills.get(p,{})
            var action: String="NORMAL" if skill.is_empty() else "SKILL"
            var kind: String=NORMAL if skill.is_empty() else SKILL
            var stack: Array=stacks[p][kind]
            # Local policy: consume one most recent matching status, skip action and RNG.
            if not stack.is_empty():
                var consumed: int=int(stack.pop_back())
                events.append({"round":r,"actor":p,"target":t,"action":action,"blocked":true,"status_kind":kind,"consumed":consumed})
                continue
            state=int(scheduler.call("next_rng_l3",state));var hit_roll: int=state%10000
            state=int(scheduler.call("next_rng_l3",state));var critical_roll: int=state%10000
            var hit: bool=hit_roll<int(base["hit_bp"]);var critical: bool=hit and critical_roll<int(base["crit_bp"])
            var hp: int=int(fs[t]["hp"])
            var dmg: Dictionary=c.call("attack_l2",{"att":fs[p]["att"],"def":fs[t]["def"],"hp":hp,"hit":hit,"critical":critical},"LOCAL_BASIC_ATTACK_TRIAL_V1")
            if not dmg.get("ok",false):return deny_l4("ATTACK_REJECTED")
            var raw: int=int(dmg["raw_damage"])
            var power: int=int(skill.get("power_bp",10000))
            var am: Dictionary=mods.get(p,{});var bm: Dictionary=mods.get(t,{})
            var out_bp: int=int(am.get("out_bp",0));var reduce_bp: int=int(bm.get("reduce_bp",0))
            var effective: int=scale_bp(scale_bp(scale_bp(raw,power),10000+out_bp),10000-reduce_bp)
            var applied: int=mini(hp,effective);fs[t]["hp"]=hp-applied
            var inflict: String="";var added: int=0
            if not skill.is_empty() and skill["inflict"]!="" and applied>0 and int(fs[t]["hp"])>0:
                serial+=1;added=serial;inflict=skill["inflict"];stacks[t][inflict].append(added)
            events.append({"round":r,"actor":p,"target":t,"action":action,"blocked":false,"hit_roll":hit_roll,"critical_roll":critical_roll,"hit":hit,"critical":critical,"raw_damage":raw,"power_bp":power,"out_bp":out_bp,"reduce_bp":reduce_bp,"modified_damage":effective,"applied_damage":applied,"hp_before":hp,"hp_after":fs[t]["hp"],"inflict":inflict,"added":added})
            if scheduler.call("alive_l3",fs,0).is_empty() or scheduler.call("alive_l3",fs,1).is_empty():break
        if scheduler.call("alive_l3",fs,0).is_empty() or scheduler.call("alive_l3",fs,1).is_empty():
            outcome="ENEMY_WIN" if scheduler.call("alive_l3",fs,0).is_empty() else "ALLY_WIN"
            break
    var fighters: Array=[];var status_rows: Array=[]
    for p in range(12):
        if fs.has(p):
            fighters.append(fs[p]);status_rows.append({"pos":p,"normal":stacks[p][NORMAL],"skill":stacks[p][SKILL]})
    return {"ok":true,"policy":POLICY,"original_server_formula":false,"combat_authorized":false,"settlement_authorized":false,"published":false,"enemy_authorized":false,"rounds":rounds,"outcome":outcome,"rng_final":state,"events":events,"fighters":fighters,"status":status_rows}
