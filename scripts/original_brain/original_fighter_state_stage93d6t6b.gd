extends RefCounted
# Source SCFighter data methods only. No UI, effects, ledger or player ownership.
const SAFE_MAX: int = 9007199254740991
var _data: Dictionary = {}
var _before_hp: int = 0
var _index: int = 0 # Lua nil is represented internally by 0, not emitted in snapshots.
var _ready: bool = false

static func safe_int(v: Variant) -> bool:
    if v is int: return v >= -SAFE_MAX and v <= SAFE_MAX
    if v is float: return is_finite(v) and absf(v) <= float(SAFE_MAX) and v == floor(v)
    return false

func configure(data: Dictionary) -> bool:
    if _ready: return false
    for key in ["m_pos", "m_card_id", "m_hp", "m_hp_max"]:
        if not safe_int(data.get(key)): return false
    if int(data["m_pos"]) < 0 or int(data["m_pos"]) > 11 or int(data["m_hp_max"]) < 0: return false
    var queue: Variant = data.get("m_fabaos", [])
    if not queue is Array: return false
    for gear in queue:
        if not gear is Dictionary or not safe_int(gear.get("m_fabao_id")) or not safe_int(gear.get("m_round")): return false
    _data = data.duplicate(true)
    _data["m_hp_max_orig"] = int(_data["m_hp_max"])
    _before_hp = int(_data["m_hp"])
    _index = 1 if not queue.is_empty() else 0
    _ready = true
    return true

func change_hp(delta: int) -> bool:
    if not _ready or not safe_int(delta): return false
    _before_hp = int(_data["m_hp"])
    _data["m_hp"] = clampi(_before_hp + delta, 0, int(_data["m_hp_max"]))
    return true

func change_max_hp(delta: int) -> bool:
    if not _ready or not safe_int(delta): return false
    _data["m_hp_max"] = clampi(int(_data["m_hp_max"]) + delta, 0, int(_data["m_hp_max_orig"]))
    # SCFighter.ChangeMaxHp calls ChangeHp(0) only if current HP exceeds new max.
    if int(_data["m_hp"]) > int(_data["m_hp_max"]): return change_hp(0)
    return true

func finish_fabao_action() -> bool:
    if not _ready: return false
    if _index > 0:
        _index = _index + 1 if _index < _data["m_fabaos"].size() else 0
    return true

func current_fabao_id() -> Variant:
    if not _ready or _index == 0: return null
    return int(_data["m_fabaos"][_index - 1]["m_fabao_id"])

func left_round(round_number: int) -> Variant:
    if not _ready or _index == 0 or not safe_int(round_number): return null
    # Original does not clamp negative countdowns or sort the queue.
    return int(_data["m_fabaos"][_index - 1]["m_round"]) + 1 - round_number

func snapshot() -> Dictionary:
    if not _ready: return {}
    var out: Dictionary = {"data": _data.duplicate(true), "beforeHP": _before_hp}
    if _index > 0: out["index"] = _index
    return out
