extends RefCounted
# Explicit pinned synthetic gear identity. Original configuration is not ownership or server damage evidence.
const Trial=preload("res://scripts/original_brain/original_battle_skill_status_trial_stage93d7l4.gd")
const Calc=preload("res://scripts/original_brain/original_battle_calculation_boundary_stage93d7l2.gd")
const Codec=preload("res://scripts/original_brain/original_battle_report_projection_stage93d7l5.gd")
const Parser=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const POLICY="LOCAL_SKILL_IDENTITY_TRIAL_V1"
const CASE_SHA="adedc7231d644254dc3a93e48322c3f654bca193fc28fbda050c714b5010212a"
const SOURCE_SHA="24652ba5fd4f7e1fb57172dc2741f9891d3bda79f74d7319bdeec2e62a376ea8"
func scope_l7() -> bool:
    return OS.get_environment("JN_O13_T8L7_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8K4_WRITE")=="0" and Codec.new().scope_l5()
func fence_l7() -> Dictionary:
    return {"combat_authorized":false,"settlement_authorized":false,"published":false,"trusted_report_bound":false,"playback_certified":false,"account_equipped":false}
func deny_l7(reason: String) -> Dictionary:
    var result: Dictionary=fence_l7()
    result.merge({"ok":false,"reason":reason,"wire":""})
    return result
func cases_l7() -> Variant:
    if not scope_l7():return null
    return Calc.new().pinned_l2("JN_O13_T8L7_CASES",CASE_SHA)
func source_l7() -> Variant:
    if not scope_l7():return null
    return Calc.new().pinned_l2("JN_O13_T8L7_SOURCE",SOURCE_SHA)
func announce_l7(codec: RefCounted,p: int,row: Dictionary) -> String:
    return "1#"+str(codec.call("b62",p))+"#3@"+str(codec.call("rec_l5",[15,row["m_fabao_id"],row["m_round"]]))
func project_l7(name_s: String,policy: String) -> Dictionary:
    if not scope_l7():return deny_l7("READ_SCOPE")
    if policy!=POLICY:return deny_l7("POLICY_NOT_APPROVED")
    var rows: Variant=cases_l7();var src: Variant=source_l7()
    if not rows is Array or not src is Dictionary:return deny_l7("PINNED_INPUT")
    var row: Dictionary={}
    for item in rows:
        if item["name"]==name_s:row=item;break
    if row.is_empty():return deny_l7("CASE_NOT_ADMITTED")
    var s: Dictionary=row["input"]
    var t: Dictionary=Trial.new().simulate_l4(s,"LOCAL_SKILL_STATUS_TRIAL_V1")
    if not t.get("ok",false):return deny_l7("TRIAL_REJECTED")
    var card_map: Dictionary={};var skill_positions: Dictionary={};var bind: Dictionary={}
    for card in row["cards"]:card_map[int(card["pos"])]=int(card["card_id"])
    for sk in s["skills"]:skill_positions[int(sk["pos"])]=true
    for b in row["bindings"]:
        var p: int=int(b["pos"]);var gid: String=str(int(b["gear_id"]))
        if b["scope"]!="SYNTHETIC_CONFIG_ONLY":return deny_l7("OWNERSHIP_SCOPE")
        if not skill_positions.has(p) or card_map.get(p,-1)!=int(b["card_id"]) or bind.has(p):return deny_l7("BINDING_OWNER")
        if not src["gears"].has(gid):return deny_l7("GEAR_NOT_ADMITTED")
        var gear: Dictionary=src["gears"][gid];var card: Dictionary=src["cards"][str(int(card_map[p]))]
        if not str(int(card["c_profession"])) in str(gear["c_suitfor"]).split(","):return deny_l7("PROFESSION_MISMATCH")
        bind[p]=int(b["gear_id"])
    if bind.size()!=skill_positions.size():return deny_l7("MISSING_BINDING")
    if not s["initial_status"].is_empty():return deny_l7("STATUS_IDENTITY_HELD")
    for sk in s["skills"]:
        if sk["inflict"]!="":return deny_l7("STATUS_IDENTITY_HELD")
    for e in t["events"]:
        if e["blocked"] or int(e.get("applied_damage",0))<=0:return deny_l7("ZERO_OR_TRIGGER_HELD")
    if not t["outcome"] in ["ALLY_WIN","ENEMY_WIN"]:return deny_l7("ROUND_LIMIT_HELD")
    var queues: Dictionary={};var index: Dictionary={}
    for p in bind:queues[p]=[];index[p]=0
    for e in t["events"]:
        if e["action"]=="SKILL":
            var p: int=int(e["actor"])
            queues[p].append({"m_type":15,"m_fabao_id":bind[p],"m_round":int(e["round"])-1})
    for p in queues:
        if queues[p].is_empty():return deny_l7("UNUSED_BINDING")
    var codec: RefCounted=Codec.new();var rounds: Array=[]
    for i in range(int(t["rounds"])):rounds.append([])
    rounds[0].append("0#0#0")
    var order: Array=queues.keys();order.sort()
    for p in order:rounds[0].append(announce_l7(codec,int(p),queues[p][0]))
    for e in t["events"]:
        var p: int=int(e["actor"]);var skill: bool=e["action"]=="SKILL"
        var typ: int=(4 if skill else 1)+int(int(e["hp_after"])==0)
        var vals: Array=[typ,e["target"],e["applied_damage"],int(e["critical"])]
        if skill:vals.append(0)
        var rr: Array=rounds[int(e["round"])-1]
        rr.append(("3" if skill else "2")+"#"+str(codec.call("b62",p))+"#3@"+str(codec.call("rec_l5",vals)))
        if skill:
            index[p]=int(index[p])+1
            if int(index[p])<queues[p].size():rr.append(announce_l7(codec,p,queues[p][index[p]]))
    var fighters: Array=s["base"]["fighters"].duplicate(true)
    fighters.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a["pos"])<int(b["pos"]))
    var fr: PackedStringArray=[];var rw: PackedStringArray=[];var hw: PackedStringArray=[];var final_hp: Dictionary={}
    for f in fighters:fr.append(str(codec.call("rec_l5",[1,f["pos"],card_map[int(f["pos"])],0,f["max_hp"],f["max_hp"],f["hp"],1])))
    for r in rounds:rw.append("|".join(PackedStringArray(r)))
    for f in t["fighters"]:
        var p: String=str(int(f["pos"]));final_hp[p]=int(f["hp"])
        if int(f["pos"])<6:hw.append(p+","+str(int(f["hp"])))
    var wire: String=".".join(PackedStringArray([";".join(fr),";".join(rw),"1,0,0,0,0" if t["outcome"]=="ALLY_WIN" else "2","3","4#"+";".join(hw)]))
    var decoded: Dictionary=Parser.parse_report(wire)
    if decoded.is_empty():return deny_l7("PARSER_REJECTED")
    var normalized: Dictionary=Norm.normalize(decoded["report"])
    if normalized.is_empty():return deny_l7("NORMALIZE_REJECTED")
    var observed: Dictionary={};var cast_count: int=0
    for f in normalized["m_fighters"]:
        if f.has("m_fabaos"):
            var pos: int=int(f["m_pos"])
            if not queues.has(pos) or f["m_fabaos"]!=queues[pos]:return deny_l7("QUEUE_PARITY")
            observed[str(pos)]=f["m_fabaos"];cast_count+=f["m_fabaos"].size()
    if observed.size()!=queues.size():return deny_l7("QUEUE_PARITY")
    var out: Dictionary=fence_l7()
    out.merge({"ok":true,"policy":POLICY,"wire":wire,"decoded":decoded,"queue":observed,"final_hp":final_hp,"trace":t,"cast_count":cast_count})
    return out
