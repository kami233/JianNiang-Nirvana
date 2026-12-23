extends RefCounted
# SCFight.FormatRoundActionData and data portion of InitFighters.
# Prepare owns a private copy of the decoded report; never changes the decoder output.
const FighterState = preload("res://scripts/original_brain/original_fighter_state_stage93d6t6b.gd")
var _normalized: Dictionary = {}
var _fighters: Dictionary = {}
var _order: Array = []
var _result_positions: Array = []

static func normalize(report: Dictionary) -> Dictionary:
    if not report.get("m_fighters") is Array or not report.get("m_rounds") is Array: return {}
    var t: Dictionary = report.duplicate(true)
    var queues: Dictionary = {}
    for round_data in t["m_rounds"]:
        if not round_data is Array: return {}
        var j: int = 0
        while j < round_data.size():
            var a: Variant = round_data[j]
            if not a is Dictionary or not FighterState.safe_int(a.get("m_action_type")) or not FighterState.safe_int(a.get("m_fighter_pos")): return {}
            var d: Variant = a.get("m_action_data", {})
            if not d is Dictionary: return {}
            if d.has("m_effects"):
                var effects: Variant = d["m_effects"]
                if not effects is Array: return {}
                for i in range(effects.size()-1,-1,-1):
                    var effect: Variant = effects[i]
                    if not effect is Dictionary or not FighterState.safe_int(effect.get("m_type")): return {}
                    match int(effect["m_type"]):
                        11:
                            # Assigning nil in Lua removes the key, not a zero default.
                            for k in ["m_hp_cure", "m_critical"]:
                                if effect.has(k): d[k] = effect[k]
                                else: d.erase(k)
                            effects.remove_at(i)
                        15:
                            var pos: int = int(a["m_fighter_pos"])
                            if not queues.has(pos): queues[pos] = []
                            # Previous retained action in THIS round only; replace, do not merge.
                            if j > 0 and a.has("m_po_data"): round_data[j-1]["m_po_data"] = a["m_po_data"]
                            queues[pos].append(effect)
                            effects.remove_at(i)
            if int(a["m_action_type"]) == 1: round_data.remove_at(j)
            else: j += 1
    for fighter in t["m_fighters"]:
        if not fighter is Dictionary or not FighterState.safe_int(fighter.get("m_pos")): return {}
        var pos: int = int(fighter["m_pos"])
        if queues.has(pos): fighter["m_fabaos"] = queues[pos]
    return t

func prepare(report: Dictionary) -> bool:
    # Failed preparations never publish partial Fighter state or discard the prior session.
    var normalized: Dictionary = normalize(report)
    if normalized.is_empty() or normalized["m_fighters"].is_empty(): return false
    var hp_rows: Variant = normalized.get("m_fighters_hp", [])
    if not hp_rows is Array: return false
    for h in hp_rows:
        if not h is Dictionary or not FighterState.safe_int(h.get("fPos")) or not FighterState.safe_int(h.get("fHP")): return false
    var new_fighters: Dictionary = {}
    var new_order: Array = []
    var new_results: Array = []
    for fighter in normalized["m_fighters"]:
        var data: Dictionary = fighter.duplicate(true)
        var pos: int = int(data["m_pos"])
        # Source logs duplicate positions; this private data adapter refuses the ambiguous input.
        if pos < 0 or pos > 11 or new_fighters.has(pos): return false
        if pos < 6 and normalized.has("m_fighters_hp"):
            for h in hp_rows:
                if int(h["fPos"]) == pos: data["m_resultHP"] = int(h["fHP"])
            new_results.append(pos)
        var runtime: RefCounted = FighterState.new()
        if not runtime.call("configure", data): return false
        new_fighters[pos] = runtime
        new_order.append(pos)
    _normalized = normalized
    _fighters = new_fighters
    _order = new_order
    _result_positions = new_results
    return true

func normalized_report() -> Dictionary: return _normalized.duplicate(true)
func fighter_at(pos: int) -> Variant: return _fighters.get(pos)
func snapshot() -> Dictionary:
    var rows: Array = []
    for pos in _order: rows.append(_fighters[pos].call("snapshot"))
    return {"fighters":rows,"result_positions":_result_positions.duplicate()}
func clear() -> void:
    _fighters.clear()
    _order.clear()
    _result_positions.clear()
    _normalized.clear()
