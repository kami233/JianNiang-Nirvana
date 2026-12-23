extends "res://scripts/original_brain/original_battle_skill_expansion_stage93d7l7b.gd"
# Pinned synthetic trial: target selection and RNG are local policies, not original server rules.
const RoundC=preload("res://scripts/original_brain/original_battle_round_trial_stage93d7l3.gd")
const MULTI_POLICY="LOCAL_MULTI_TARGET_TRIAL_V1"
const MULTI_SHA="894d4ae34999128d768418a2f9ca2a13978085b432d7055df1c9bf9362a4a68a"
func scope_c() -> bool:
    return OS.get_environment("JN_O13_T8L7C_EXPLICIT_TEST")=="1" and scope_l7()
func cases_c() -> Variant:
    if not scope_c():return null
    return Calc.new().pinned_l2("JN_O13_T8L7C_CASES",MULTI_SHA)
func project_c(name_s: String,policy: String) -> Dictionary:
    if not scope_c():return deny_l7("READ_SCOPE")
    if policy!=MULTI_POLICY:return deny_l7("POLICY_NOT_APPROVED")
    var rows: Variant=cases_c();var src: Variant=source_l7()
    if not rows is Array or not src is Dictionary:return deny_l7("PINNED_INPUT")
    var c: Dictionary={}
    for row in rows:
        if row["name"]==name_s:c=row;break
    if c.is_empty():return deny_l7("CASE_NOT_ADMITTED")
    if c["scope"]!="SYNTHETIC_CONFIG_ONLY":return deny_l7("OWNERSHIP_SCOPE")
    var calc: RefCounted=Calc.new();var sched: RefCounted=RoundC.new();var trial: RefCounted=Trial.new()
    if not calc.call("whole_l2",c["target_cap"],2,3):return deny_l7("TARGET_CAP")
    var gid: int=int(c["gear_id"]);var gear: Dictionary=src["gears"].get(str(gid),{})
    if gear.is_empty() or gear["skill"]!="attack":return deny_l7("GEAR_NOT_ADMITTED")
    var mp: Dictionary={};var caster: int=int(c["caster"]);var base: Dictionary=c["base"]
    if not sched.call("simulate_l3",base,"LOCAL_ROUND_TRIAL_V1").get("ok",false):return deny_l7("BASE_INVALID")
    for v in c["cards"]:
        var p: int=int(v["pos"]);var cid: int=int(v["card_id"])
        if mp.has(p) or not src["cards"].has(str(cid)):return deny_l7("CARD_IDENTITY")
        mp[p]=cid
    var fs: Dictionary={}
    for f in base["fighters"]:
        var p: int=int(f["pos"])
        if not mp.has(p) or int(f["hp"])<=0:return deny_l7("CARD_IDENTITY")
        fs[p]=f.duplicate(true)
    if mp.size()!=fs.size() or not fs.has(caster):return deny_l7("CARD_IDENTITY")
    var card: Dictionary=src["cards"][str(mp[caster])]
    if not str(int(card["c_profession"])) in str(gear["c_suitfor"]).split(","):return deny_l7("PROFESSION_MISMATCH")
    if not calc.call("whole_l2",c["power_bp"],1,30000):return deny_l7("POWER_RANGE")
    var state: int=int(base["seed"]);var actions: Array=[];var queue: Array=[];var outcome: String="ROUND_LIMIT";var round_count: int=0;var multi: bool=false
    for r in range(1,int(base["max_rounds"])+1):
        round_count=r
        for i in range(12):
            var actor: int=(i>>1)+(i%2)*6
            if not fs.has(actor) or int(fs[actor]["hp"])==0:continue
            var targets: Array=sched.call("alive_l3",fs,1 if actor<6 else 0)
            if targets.is_empty():break
            var skill: bool=actor==caster
            var cap: int=int(c["target_cap"]) if skill else 1
            var effects: Array=[]
            for j in range(mini(cap,targets.size())):
                var t: int=int(targets[j]);var hp: int=int(fs[t]["hp"])
                state=int(sched.call("next_rng_l3",state));var hit: bool=state%10000<int(base["hit_bp"])
                state=int(sched.call("next_rng_l3",state));var crit: bool=hit and state%10000<int(base["crit_bp"])
                var d: Dictionary=calc.call("attack_l2",{"att":fs[actor]["att"],"def":fs[t]["def"],"hp":hp,"hit":hit,"critical":crit},"LOCAL_BASIC_ATTACK_TRIAL_V1")
                if not d.get("ok",false):return deny_l7("ATTACK_REJECTED")
                var raw: int=int(d["raw_damage"]);var effective: int=int(trial.call("scale_bp",raw,int(c["power_bp"]) if skill else 10000));var applied: int=mini(hp,effective)
                if applied<=0:return deny_l7("ZERO_DAMAGE_HELD")
                fs[t]["hp"]=hp-applied
                effects.append({"target":t,"hp_before":hp,"hp_after":hp-applied,"raw_damage":raw,"modified_damage":effective,"applied_damage":applied,"critical":crit})
            actions.append({"round":r,"actor":actor,"skill":skill,"effects":effects})
            if skill:
                queue.append({"m_type":15,"m_fabao_id":gid,"m_round":r-1})
                if effects.size()>1:multi=true
            if sched.call("alive_l3",fs,0).is_empty() or sched.call("alive_l3",fs,1).is_empty():break
        if sched.call("alive_l3",fs,0).is_empty() or sched.call("alive_l3",fs,1).is_empty():
            outcome="ENEMY_WIN" if sched.call("alive_l3",fs,0).is_empty() else "ALLY_WIN"
            break
    if outcome=="ROUND_LIMIT":return deny_l7("ROUND_LIMIT_HELD")
    if not multi:return deny_l7("MULTI_TARGET_REQUIRED")
    var codec: RefCounted=Codec.new();var rounds: Array=[];var idx: int=0
    for r in range(round_count):rounds.append([])
    rounds[0].append("0#0#0");rounds[0].append(announce_l7(codec,caster,queue[0]))
    for a in actions:
        var skill: bool=a["skill"];var rr: Array=rounds[int(a["round"])-1];var eff: PackedStringArray=[]
        for e in a["effects"]:
            var typ: int=(4 if skill else 1)+int(int(e["hp_after"])==0)
            var vals: Array=[typ,e["target"],e["applied_damage"],int(e["critical"])]
            if skill:vals.append(0)
            eff.append(str(codec.call("rec_l5",vals)))
        rr.append(("3" if skill else "2")+"#"+str(codec.call("b62",a["actor"]))+"#3@"+"&".join(eff))
        if skill:
            idx+=1
            if idx<queue.size():rr.append(announce_l7(codec,caster,queue[idx]))
    var fr: PackedStringArray=[];var rw: PackedStringArray=[];var hw: PackedStringArray=[];var final_hp: Dictionary={}
    var fighters: Array=base["fighters"].duplicate(true)
    fighters.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a["pos"])<int(b["pos"]))
    for f in fighters:
        var p: int=int(f["pos"])
        fr.append(str(codec.call("rec_l5",[1,p,mp[p],0,f["max_hp"],f["max_hp"],f["hp"],1])))
        final_hp[str(p)]=int(fs[p]["hp"])
        if p<6:hw.append(str(p)+","+str(int(fs[p]["hp"])))
    for rr in rounds:rw.append("|".join(PackedStringArray(rr)))
    var wire: String=".".join(PackedStringArray([";".join(fr),";".join(rw),"1,0,0,0,0" if outcome=="ALLY_WIN" else "2","3","4#"+";".join(hw)]))
    var decoded: Dictionary=Parser.parse_report(wire)
    if decoded.is_empty():return deny_l7("PARSER_REJECTED")
    var normalized: Dictionary=Norm.normalize(decoded["report"]);var observed: Dictionary={}
    if normalized.is_empty():return deny_l7("NORMALIZE_REJECTED")
    for f in normalized["m_fighters"]:
        if f.has("m_fabaos"):observed[str(int(f["m_pos"]))]=f["m_fabaos"]
    if observed!={str(caster):queue}:return deny_l7("QUEUE_PARITY")
    var out: Dictionary=fence_l7()
    out.merge({"ok":true,"policy":MULTI_POLICY,"wire":wire,"decoded":decoded,"queue":observed,"final_hp":final_hp,"actions":actions,"rounds":round_count,"outcome":outcome,"rng_final":state,"cast_count":queue.size()})
    return out
