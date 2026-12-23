extends "res://scripts/original_brain/original_battle_skill_report_identity_stage93d7l7.gd"
# Synthetic, single first-turn cast; shield absorption, native callback timing and curse are intentionally held.
const POLICY_E="LOCAL_RECRUIT_SILENCE_TRIAL_V1"
const CASE_E_SHA="837b9dfdfd9d38004af3ae3ea5456ae7549989b5c63d5b0ca3ec99b96eff142c"
const ID_E_SHA="f693421ca3528cf94fddc6a0981f84933289d37227a75e636ca5d39ac44a8bd9"
func scope_e() -> bool:
    return OS.get_environment("JN_O13_T8L7E_EXPLICIT_TEST")=="1" and scope_l7()
func cases_e() -> Variant:
    if not scope_e():return null
    return Calc.new().pinned_l2("JN_O13_T8L7E_CASES",CASE_E_SHA)
# JSON numeric values are floats in Godot; Array membership may compare types strictly.
# Exact numeric equality only: do not admit strings, booleans or fractional codes.
func contains_code_e(codes: Array,code: int) -> bool:
    for value in codes:
        if (value is int or value is float) and float(value)==float(code):return true
    return false
func project_e(name_s: String,policy: String) -> Dictionary:
    if not scope_e():return deny_l7("READ_SCOPE")
    if policy!=POLICY_E:return deny_l7("POLICY_NOT_APPROVED")
    var rows: Variant=cases_e();var ids: Variant=Calc.new().pinned_l2("JN_O13_T8L7E_IDENTITY",ID_E_SHA)
    if not rows is Array or not ids is Dictionary:return deny_l7("PINNED_INPUT")
    var c: Dictionary={}
    for row in rows:
        if row["name"]==name_s:c=row;break
    if c.is_empty():return deny_l7("CASE_NOT_ADMITTED")
    if c["scope"]!="SYNTHETIC_CONFIG_ONLY":return deny_l7("OWNERSHIP_SCOPE")
    var gid: int=int(c["gear_id"]);var gear: Dictionary=ids["gears"].get(str(gid),{})
    if gear.is_empty():return deny_l7("GEAR_NOT_ADMITTED")
    var cid: int=int(c["card_id"])
    if not contains_code_e(gear["suit"],int(ids["cards"].get(str(cid),-1))):return deny_l7("PROFESSION_MISMATCH")
    var typ: int=int(c["action"])
    if not contains_code_e(gear["actions"],typ):return deny_l7("ROUTE_MISMATCH")
    var hp: Dictionary={0:int(c["ally_hp"]),6:int(c["enemy_hp"])};var mx: Dictionary={0:int(c["ally_max"]),6:int(c["enemy_hp"])}
    var att: Dictionary={0:int(c["att"]),6:int(c["enemy_att"])};var defense: Dictionary={0:int(c["def"]),6:int(c["enemy_def"])}
    if typ in [8,9] and (int(c["heal"])<=0 or hp[0]>=mx[0]):return deny_l7("NO_POSITIVE_RECRUIT")
    var codec: RefCounted=Codec.new();var calc: RefCounted=Calc.new();var trial: RefCounted=Trial.new();var steps: Array=[];var rw: PackedStringArray=[];var round_count: int=0
    for r in range(1,11):
        round_count=r
        var rr: PackedStringArray=[]
        if r==1:
            rr.append("0#0#0");rr.append(announce_l7(codec,0,{"m_fabao_id":gid,"m_round":0}))
        for p in [0,6]:
            if hp[0]==0 or hp[6]==0:break
            var kind: int=typ if r==1 and p==0 else 2
            var target: int=6 if p==0 else 0
            var crit: bool=bool(c["critical"]) if kind!=2 else false
            var mark: bool=false;var delta: int=0;var eff: String=""
            if kind in [8,9]:
                target=0
                var h: Dictionary=calc.call("hp_l2",{"hp":hp[0],"max_hp":mx[0],"original_max":mx[0],"delta_hp":int(c["heal"]),"delta_max":0})
                if not h.get("ok",false):return deny_l7("HP_REJECTED")
                delta=int(h["hp"])-int(hp[0]);eff=str(codec.call("rec_l5",[14,0,delta,int(crit)]))
            else:
                var d: Dictionary=calc.call("attack_l2",{"att":att[p],"def":defense[target],"hp":hp[target],"hit":true,"critical":crit},"LOCAL_BASIC_ATTACK_TRIAL_V1")
                if not d.get("ok",false):return deny_l7("ATTACK_REJECTED")
                delta=-mini(int(hp[target]),int(trial.call("scale_bp",int(d["raw_damage"]),15000 if kind==71 else 10000)))
                var killed: bool=int(hp[target])+delta==0
                if kind==71:
                    mark=bool(c["mark"]) and not killed
                    eff=str(codec.call("rec_l5",[5 if killed else 4,target,-delta,int(crit),0]))
                    if mark:eff+="&"+str(codec.call("rec_l5",[10,target]))
                else:eff=str(codec.call("rec_l5",[2 if killed else 1,target,-delta,int(crit)]))
            hp[target]=int(hp[target])+delta
            rr.append(str(kind)+"#"+str(codec.call("b62",p))+"#3@"+eff)
            steps.append({"round":r,"actor":p,"type":kind,"target":target,"delta":delta,"critical":crit,"mark":mark,"hp":{"0":hp[0],"6":hp[6]}})
        rw.append("|".join(rr))
        if hp[0]==0 or hp[6]==0:break
    if hp[0]>0 and hp[6]>0:return deny_l7("ROUND_LIMIT_HELD")
    var fr: PackedStringArray=[str(codec.call("rec_l5",[1,0,cid,0,mx[0],mx[0],int(c["ally_hp"]),1])),str(codec.call("rec_l5",[1,6,int(c["enemy_card_id"]),0,mx[6],mx[6],int(c["enemy_hp"]),1]))]
    var wire: String=".".join(PackedStringArray([";".join(fr),";".join(rw),"1,0,0,0,0" if hp[0]>0 else "2","3","4#0,"+str(hp[0])]))
    if Parser.parse_report(wire).is_empty():return deny_l7("PARSER_REJECTED")
    var out: Dictionary=fence_l7()
    out.merge({"ok":true,"policy":POLICY_E,"wire":wire,"steps":steps,"final_hp":{"0":hp[0],"6":hp[6]},"outcome":"ALLY_WIN" if hp[0]>0 else "ENEMY_WIN","rounds":round_count,"absorption_held":true,"curse_held":true,"status_policy_held":true})
    return out
