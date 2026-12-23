extends RefCounted

const T6A_FIELDS = {
 "FIGHTER": {
  "1": [
   "m_type",
   "m_pos",
   "m_card_id",
   "m_boss",
   "m_init_hp_max",
   "m_hp_max",
   "m_hp",
   "m_poState"
  ]
 },
 "RESULT": {
  "1": [
   "m_type",
   "m_exp",
   "m_level_up",
   "m_money",
   "m_star"
  ],
  "2": [
   "m_type"
  ],
  "3": [
   "m_type",
   "m_reputation"
  ],
  "4": [
   "m_type",
   "m_reputation"
  ],
  "5": [
   "m_type",
   "m_exploit",
   "m_box_type"
  ],
  "6": [
   "m_type",
   "m_exploit"
  ],
  "7": [
   "m_type",
   "m_hurt",
   "m_total_hurt",
   "m_rank",
   "m_money",
   "m_gold"
  ],
  "8": [
   "m_type",
   "m_hurt",
   "m_total_hurt",
   "m_rank",
   "m_money",
   "m_gold"
  ],
  "9": [
   "m_type",
   "m_exploit"
  ],
  "10": [
   "m_type",
   "m_exploit"
  ],
  "11": [
   "m_type",
   "m_gold",
   "m_money",
   "m_yuanzhengbi"
  ],
  "12": [
   "m_type"
  ]
 },
 "DROP": {
  "1": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_item_inst_id"
  ],
  "2": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_quantity"
  ],
  "3": [
   "m_type"
  ],
  "4": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_item_inst_id"
  ],
  "5": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_quantity"
  ],
  "6": [
   "m_type",
   "m_hit",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_item_inst_id"
  ],
  "7": [
   "m_type",
   "m_hit",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_quantity"
  ],
  "8": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_item_inst_id"
  ],
  "9": [
   "m_type",
   "m_item_type",
   "m_item_id",
   "m_item_level",
   "m_quantity"
  ]
 },
 "TRIGGER": {
  "1": [
   "m_type",
   "m_trigger_hurt",
   "m_critical"
  ],
  "2": [
   "m_type",
   "m_trigger_hurt",
   "m_critical",
   "m_drop_item_id"
  ]
 },
 "EFFECT": {
  "1": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical"
  ],
  "2": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical"
  ],
  "3": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical",
   "m_drop_item_id"
  ],
  "4": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical",
   "m_pojia"
  ],
  "5": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical",
   "m_pojia"
  ],
  "6": [
   "m_type",
   "m_defender_pos",
   "m_hp_hurt",
   "m_critical",
   "m_drop_item_id",
   "m_pojia"
  ],
  "7": [
   "m_type",
   "m_defender_pos",
   "m_hp_max_hurt",
   "m_critical"
  ],
  "8": [
   "m_type",
   "m_defender_pos",
   "m_hp_max_hurt",
   "m_critical"
  ],
  "9": [
   "m_type",
   "m_defender_pos",
   "m_hp_max_hurt",
   "m_critical",
   "m_drop_item_id"
  ],
  "10": [
   "m_type",
   "m_defender_pos"
  ],
  "11": [
   "m_type",
   "m_hp_cure",
   "m_critical"
  ],
  "12": [
   "m_type",
   "m_defender_pos"
  ],
  "13": [
   "m_type",
   "m_defender_pos"
  ],
  "14": [
   "m_type",
   "m_defender_pos",
   "m_hp_recruit",
   "m_critical"
  ],
  "15": [
   "m_type",
   "m_fabao_id",
   "m_round"
  ],
  "16": [
   "m_type",
   "m_defender_pos"
  ]
 }
}
const T6A_DIGITS = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
const T6A_SAFE_MAX = 9007199254740991

# Strict accepted subset: ASCII wire tokens, optional leading minus, exact decimal controls.
# Unlike the original Lua gmatch, malformed data is rejected rather than silently repaired.
static func decode_num(wire: String, base: int = 62) -> Variant:
    if wire.is_empty(): return null
    var neg: bool = wire.begins_with("-")
    var start: int = 1 if neg else 0
    if start == wire.length(): return null
    var total: int = 0
    for idx in range(start, wire.length()):
        var digit: int = T6A_DIGITS.find(wire.substr(idx,1))
        if digit < 0 or digit >= base: return null
        total = total * base + digit
        if total > T6A_SAFE_MAX: return null
    return -total if neg else total

static func record(group: String, wire: String) -> Variant:
    var fields: PackedStringArray = wire.split(",",false)
    if fields.is_empty(): return null
    var code: Variant = decode_num(fields[0])
    if code == null: return null
    var shape: Array = T6A_FIELDS[group].get(str(code),[])
    # Source allows omitted trailing fields (e.g. m_pojia in old guide reports).
    if shape.is_empty() or fields.size() > shape.size(): return null
    var row: Dictionary = {}
    for idx in range(fields.size()):
        var val: Variant = decode_num(fields[idx])
        if val == null: return null
        row[shape[idx]] = val
    return row

static func records(group: String, wire: String, sep: String) -> Variant:
    var out: Array = []
    for item in wire.split(sep,false):
        var row: Variant = record(group,item)
        if row == null: return null
        out.append(row)
    return out

static func action_data(wire: String, ctx: Dictionary) -> Variant:
    var pieces: PackedStringArray = wire.split("@",false)
    if pieces.is_empty(): return null
    var kind: Variant = decode_num(pieces[0])
    if kind == null or kind not in [0,1,2,3]: return null
    var out: Dictionary = {"m_type":kind}
    if pieces.size() > (3 if kind == 2 else (2 if kind in [1,3] else 1)): return null
    if pieces.size() >= 2 and kind in [1,2]:
        var triggers: Variant = records("TRIGGER",pieces[1],"&")
        if triggers == null: return null
        out["m_triggers"] = triggers
        for row in triggers:
            if row.m_type == 2: ctx["has_drop_event"] = true
    if (kind == 3 and pieces.size() >= 2) or (kind == 2 and pieces.size() >= 3):
        var effects: Variant = records("EFFECT",pieces[1 if kind == 3 else 2],"&")
        if effects == null: return null
        out["m_effects"] = effects
        for row in effects:
            if row.m_type in [3,6,9]: ctx["has_drop_event"] = true
    return out

static func damage_rows(wire: String, ctx: Dictionary, fighters: Array) -> Variant:
    var out: Array = []
    for part in wire.split("@",false):
        var pair: PackedStringArray = part.split(",",false)
        if pair.size() != 2: return null
        var pos: Variant = decode_num(pair[0])
        var state: Variant = decode_num(pair[1])
        if pos == null or state == null: return null
        out.append({"fPos":pos,"fState":state})
        for fighter in fighters:
            if pos < 6 and fighter.get("m_pos") == pos:
                ctx["damage_events"].append({"card_id":fighter["m_card_id"],"state":state})
    return out

static func parse_action(wire: String, ctx: Dictionary, fighters: Array) -> Variant:
    var parts: PackedStringArray = wire.split("#",false)
    if parts.size() < 3 or parts.size() > 4: return null
    var kind: Variant = decode_num(parts[0],10)
    var pos: Variant = decode_num(parts[1])
    var data: Variant = action_data(parts[2],ctx)
    if kind == null or pos == null or data == null: return null
    var out: Dictionary = {"m_action_type":kind,"m_fighter_pos":pos,"m_action_data":data}
    if parts.size() == 4:
        var po: Variant = damage_rows(parts[3],ctx,fighters)
        if po == null: return null
        out["m_po_data"] = po
    return out

static func parse_report(wire: String) -> Dictionary:
    if wire.is_empty() or wire.length() > 1000000: return {}
    for idx in range(wire.length()):
        if (T6A_DIGITS + ".;|#@&,-").find(wire.substr(idx,1)) < 0: return {}
    var parts: PackedStringArray = wire.split(".",false)
    if parts.size() < 4 or parts.size() > 8: return {}
    var fighters: Variant = records("FIGHTER",parts[0],";")
    if fighters == null or fighters.is_empty(): return {}
    for fighter in fighters:
        if not fighter.has("m_card_id") or not fighter.has("m_pos"): return {}
    var ctx: Dictionary = {"damage_events":[],"has_drop_event":false}
    var rounds: Array = []
    var first: bool = true
    for round_wire in parts[1].split(";",false):
        var actions: Array = []
        for action_wire in round_wire.split("|",false):
            if first:
                var header: PackedStringArray = action_wire.split("#",false)
                if header.size() != 3 or header[0] != "0": return {}
                var p: Variant = decode_num(header[1],10)
                var q: Variant = decode_num(header[2],10)
                if p == null or q == null: return {}
                ctx["player_form"] = p
                ctx["enemy_form"] = q
                first = false
            else:
                var act: Variant = parse_action(action_wire,ctx,fighters)
                if act == null: return {}
                actions.append(act)
        rounds.append(actions)
    if first: return {}
    var outcome: Variant = record("RESULT",parts[2])
    var drops: Variant = records("DROP",parts[3],";")
    if outcome == null or drops == null: return {}
    var report: Dictionary = {"m_fighters":fighters,"m_rounds":rounds,"m_result":outcome,"m_drops":drops}
    if parts.size() >= 5:
        var hp_parts: PackedStringArray = parts[4].replace("#",";").split(";",false)
        # Original ParseFightersHP skips the first matched token without checking its value.
        # Historical reports end with .3; a marker alone means a present, empty HP list.
        if hp_parts.is_empty(): return {}
        var final_hp: Array = []
        for idx in range(1,hp_parts.size()):
            var pair: PackedStringArray = hp_parts[idx].split(",",false)
            if pair.size() != 2: return {}
            var pos: Variant = decode_num(pair[0],10)
            var hp: Variant = decode_num(pair[1],10)
            if pos == null or hp == null: return {}
            final_hp.append({"fPos":pos,"fHP":hp})
        report["m_fighters_hp"] = final_hp
    if parts.size() >= 6: report["controlPic"] = parts[5]
    if parts.size() >= 7: report["sociatyHit"] = parts[6]
    if parts.size() >= 8: report["isLastOne"] = parts[7]
    ctx["report"] = report
    return ctx
