extends RefCounted
# Explicit TLSkillAction event consumption only. No automatic event schedule.
const Fighter = preload("res://scripts/original_brain/original_fighter_state_stage93d6t6b.gd")
const ACTION_MAP = {1:"SARangeAttack",2:"SARangeAttack",3:"SAFaBaoAttack",4:"SARangeInhaleFighter",5:"SAInhaleFaBao",6:"SADisableAttack",7:"SADisableUseFaBao",8:"SARangeRecruit",9:"SARangeRecruit",10:"SABreak",11:"SAStun",71:"SANewDisableUseFaBao"}
const STATUS_ATTACK = "SSDisableAttack"
const STATUS_FABAO = "SSDisableUseFaBao"
static func route(t: int) -> String:
    return str(ACTION_MAP.get(t,"")) if t >= 2 else ""
static func status_type(t: int) -> String:
    return STATUS_ATTACK if t==2 else STATUS_FABAO
static func op(kind: String, pos: int, value: Variant=null, critical: Variant=null) -> Dictionary:
    var d: Dictionary={"kind":kind,"pos":pos}
    if value!=null: d["value"]=value
    if critical!=null: d["critical"]=critical
    return d
static func valid_pos(v: Variant) -> bool:
    return Fighter.safe_int(v) and int(v)>=0 and int(v)<=11
static func by_pos(ops: Array,effects: Array,kind: String,pos: int) -> void:
    # SkillAction.TriggerSpecialEffectByPos scans every matching result, not unique targets.
    for e in effects:
        if int(e["m_defender_pos"])==pos:
            ops.append(op("effect",pos,kind))
            if kind in ["dingshen","chenmo"]: ops.append(op("buff_visual",pos,kind))
static func plan(action: Dictionary,event: String,status_ids: Array=[]) -> Dictionary:
    if not Fighter.safe_int(action.get("m_action_type")) or not valid_pos(action.get("m_fighter_pos")): return {}
    var t: int=int(action["m_action_type"])
    if route(t).is_empty(): return {}
    var caster: int=int(action["m_fighter_pos"])
    var raw: Variant=action.get("m_action_data")
    if not raw is Dictionary: return {}
    var d: Dictionary=raw
    var ops: Array=[]
    if event=="begin":
        if not Fighter.safe_int(d.get("m_type")): return {}
        var triggers: Variant=d.get("m_triggers",[])
        if not triggers is Array: return {}
        for sid in status_ids:
            if not Fighter.safe_int(sid): return {}
        var drop: Variant=null
        for r in triggers:
            if not r is Dictionary or not Fighter.safe_int(r.get("m_type")) or not Fighter.safe_int(r.get("m_trigger_hurt")): return {}
            if r.get("m_critical")!=null and not Fighter.safe_int(r["m_critical"]): return {}
            if int(r["m_type"])==2: drop=r.get("m_drop_item_id")
        if drop!=null and not Fighter.safe_int(drop): return {}
        var killed: bool=int(d["m_type"])==1
        if not triggers.is_empty():
            if not status_ids.is_empty(): ops.append(op("status_trigger",caster,status_ids.back()))
            for r in triggers:
                if int(r["m_trigger_hurt"])>0: ops.append(op("hp",caster,-int(r["m_trigger_hurt"]),r.get("m_critical")))
            if killed: ops.append(op("death",caster,drop))
            ops.append(op("status_pop",caster,triggers.size()))
        return {"ops":ops,"killed":killed,"trigger_num":triggers.size()}
    if event=="end":
        var po: Variant=action.get("m_po_data",[])
        if not po is Array: return {}
        for r in po:
            if not r is Dictionary or not valid_pos(r.get("fPos")) or not Fighter.safe_int(r.get("fState")): return {}
            ops.append(op("po_request",int(r["fPos"]),r["fState"]))
        if t!=2: ops.append(op("finish_gear",caster))
        return {"ops":ops}
    var effects: Variant=d.get("m_effects")
    if not effects is Array: return {}
    for r in effects:
        if not r is Dictionary or not valid_pos(r.get("m_defender_pos")) or not Fighter.safe_int(r.get("m_type")): return {}
    match event:
        "cast":
            if t not in [2,3,4,8,9,10,11,71]: return {}
        "hurt":
            if t in [8,9]: return {"ops":[]} # original do return end
            if t not in [2,3,4,10,11,71]: return {}
            for r in effects:
                if t in [10,11,71] and int(r["m_type"]) not in [4,5,6]: continue
                var k: String="m_hp_max_hurt" if t==4 else "m_hp_hurt"
                if not Fighter.safe_int(r.get(k)): return {}
                if r.get("m_critical")!=null and not Fighter.safe_int(r["m_critical"]): return {}
                var pos: int=int(r["m_defender_pos"])
                ops.append(op("max_hp" if t==4 else "hp",pos,-int(r[k]),r.get("m_critical")))
                if t!=4: ops.append(op("pojia_flash",pos))
        "kill":
            if t not in [2,3,4,8,9,10,11,71]: return {}
            var types: Array=[2,3] if t==2 else [8,9] if t==4 else [5,6]
            for r in effects:
                if int(r["m_type"]) in types:
                    if r.get("m_drop_item_id")!=null and not Fighter.safe_int(r["m_drop_item_id"]): return {}
                    ops.append(op("death",int(r["m_defender_pos"]),r.get("m_drop_item_id")))
        "recruit":
            if t==5:
                for r in effects:
                    var pos: int=int(r["m_defender_pos"])
                    if int(r["m_type"])==10:
                        ops.append(op("finish_gear",pos));ops.append(op("effect",pos,"shoubaochengong"))
                    else: ops.append(op("effect",pos,"shoubaoshibai"))
                if not Fighter.safe_int(d.get("m_hp_cure")): return {}
                if d.get("m_critical")!=null and not Fighter.safe_int(d["m_critical"]): return {}
                ops.append(op("hp",caster,d["m_hp_cure"],d.get("m_critical")))
            elif t in [8,9]:
                for r in effects:
                    if not Fighter.safe_int(r.get("m_hp_recruit")): return {}
                    if r.get("m_critical")!=null and not Fighter.safe_int(r["m_critical"]): return {}
                    ops.append(op("hp",int(r["m_defender_pos"]),r["m_hp_recruit"],r.get("m_critical")))
            else: return {}
        "dingshen":
            if t not in [2,11]: return {}
            # Lua source also checks undeclared global c; captured normal environment has nil.
            for r in effects:
                if int(r["m_type"])==12:
                    if t==2:
                        for e in effects: ops.append(op("effect",int(e["m_defender_pos"]),"dingshen"))
                    else: by_pos(ops,effects,"dingshen",int(r["m_defender_pos"]))
        "chenmo":
            if t!=71: return {}
            # Lua undeclared a is nil in the isolated source oracle.
            for r in effects:
                if int(r["m_type"])==10: by_pos(ops,effects,"chenmo",int(r["m_defender_pos"]))
        "pojia":
            if t!=10: return {}
            for r in effects:
                if r.get("m_pojia")==1: by_pos(ops,effects,"pojia",int(r["m_defender_pos"]))
        _:
            if event.is_empty(): return {}
            for r in effects: ops.append(op("effect",int(r["m_defender_pos"]),event))
    return {"ops":ops}
