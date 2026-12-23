extends RefCounted

# A8N SOURCE-BOUND SCBaseInfo API STAGE 2.
# This is an isolated, opt-in adapter around the SAME A8M packet reference.
# No instance in main.gd; no GM file; no player data created or persisted.
# Not a complete Lua SCBaseInfo implementation. Cross-module side effects
# (AddGold, AddLevel, AddExp, etc.) are intentionally not implemented.
const Gate = preload("res://scripts/original_brain/original_packet_gate.gd")
const Truth = preload("res://scripts/headinfo_original_truth.gd")
const CONTRACT_PATH = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"

var _record: RefCounted = null
var _gate: RefCounted = Gate.new()
var _truth: RefCounted = Truth.new()
var _primitive_types: Dictionary = {}
var _initialized: bool = false
var last_error: String = "NOT_CONFIGURED"

func configure() -> bool:
    _initialized = false
    _record = null
    if not FileAccess.file_exists(CONTRACT_PATH):
        last_error = "SOURCE_CONTRACT_MISSING"
        return false
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null:
        last_error = "SOURCE_CONTRACT_UNREADABLE"
        return false
    var v: Variant = JSON.parse_string(f.get_as_text())
    if typeof(v) != TYPE_DICTIONARY:
        last_error = "SOURCE_CONTRACT_BAD_JSON"
        return false
    var protocol: Variant = (v as Dictionary).get("protocol", {})
    if typeof(protocol) != TYPE_DICTIONARY:
        last_error = "SOURCE_CONTRACT_BAD_PROTOCOL"
        return false
    var primitive: Variant = (protocol as Dictionary).get("root_primitive_types", {})
    if typeof(primitive) != TYPE_DICTIONARY or primitive.size() != 85:
        last_error = "SOURCE_CONTRACT_BAD_PRIMITIVE_TYPES"
        return false
    if not bool(_gate.call("is_ready")) or not bool(_truth.call("configure")):
        last_error = "A8M_OR_A8K_SOURCE_DEPENDENCY_MISSING"
        return false
    _primitive_types = primitive
    _initialized = true
    last_error = "UNBOUND"
    return true

func attach_verified_record(existing_record: RefCounted) -> bool:
    # A8M record is supplied from OUTSIDE. This API never calls bind_packet_reference.
    _record = null
    if not _initialized:
        last_error = "NOT_CONFIGURED"
        return false
    if existing_record == null or not existing_record.has_method("is_packet_bound") or not existing_record.has_method("dispatch_event"):
        last_error = "NOT_AN_A8M_RECORD"
        return false
    if not bool(existing_record.call("is_packet_bound")):
        last_error = "NO_PACKET_BOUND"
        return false
    var p: Variant = existing_record.get("m_info")
    if typeof(p) != TYPE_DICTIONARY:
        last_error = "PACKET_NOT_DICTIONARY"
        return false
    var audit: Dictionary = _gate.call("audit_packet", p)
    if not bool(audit.get("complete", false)):
        last_error = "INCOMPLETE_PACKET_112_FIELDS"
        return false
    # All 85 primitive root fields must match their ORIGINAL protocol types.
    # 27 nested containers are deliberately opaque at this stage (no fabricated schema).
    for field in _primitive_types.keys():
        var dtype: String = str(_primitive_types[field])
        var value: Variant = p[field]
        if dtype == "EMGNDT_STRING":
            if typeof(value) != TYPE_STRING:
                last_error = "TYPE_MISMATCH_" + str(field)
                return false
        elif dtype == "EMGNDT_BOOL":
            if typeof(value) != TYPE_BOOL:
                last_error = "TYPE_MISMATCH_" + str(field)
                return false
        elif dtype in ["EMGNDT_UCHAR", "EMGNDT_USHORT", "EMGNDT_UINT"]:
            # The original wire types are unsigned. Never silently coerce strings.
            if typeof(value) != TYPE_INT or int(value) < 0:
                last_error = "TYPE_MISMATCH_" + str(field)
                return false
            if dtype == "EMGNDT_UCHAR" and int(value) > 255:
                last_error = "TYPE_RANGE_" + str(field)
                return false
            if dtype == "EMGNDT_USHORT" and int(value) > 65535:
                last_error = "TYPE_RANGE_" + str(field)
                return false
            if dtype == "EMGNDT_UINT" and int(value) > 4294967295:
                last_error = "TYPE_RANGE_" + str(field)
                return false
        else:
            last_error = "UNSUPPORTED_WIRE_TYPE_" + dtype
            return false
    _record = existing_record
    last_error = "VERIFIED_PACKET_REFERENCE"
    return true

func detach() -> void:
    _record = null
    last_error = "UNBOUND"

func is_attached() -> bool:
    return _record != null and bool(_record.call("is_packet_bound"))

func _read(field: String) -> Variant:
    if not is_attached():
        last_error = "UNBOUND_NO_VALUE"
        return null
    var d: Dictionary = _record.get("m_info")
    if not d.has(field):
        last_error = "FIELD_MISSING_" + field
        return null
    last_error = "OK"
    return d[field]

func _write(field: String, v: Variant, event_name: String = "") -> bool:
    if not is_attached():
        last_error = "UNBOUND_NO_MUTATION"
        return false
    var d: Dictionary = _record.get("m_info")
    if not d.has(field):
        last_error = "FIELD_MISSING_" + field
        return false
    # Original setters dispatch even when the incoming value equals the current value.
    d[field] = v
    if not event_name.is_empty():
        if not bool(_record.call("dispatch_event", event_name)):
            last_error = "EVENT_DISPATCH_REJECTED"
            return false
    last_error = "OK"
    return true

# Source-simple Getters: exactly mapped to SCBaseInfo.lua m_info fields.
func GetLevel() -> Variant: return _read("m_level")
func GetExp() -> Variant: return _read("m_exp")
func GetMasterName() -> Variant: return _read("m_name")
func GetGold() -> Variant: return _read("m_gold")
func GetMoney() -> Variant: return _read("m_money")
func GetEnergy() -> Variant: return _read("m_energy")
func GetEnergyRestoreLeft() -> Variant: return _read("m_energy_restore_seconds_left")
func GetRecharge() -> Variant: return _read("m_total_gold_charged")
func GetPrestige() -> Variant: return _read("m_prestige")
func GetRp() -> Variant: return _read("m_rp")
func GetMapId() -> Variant: return _read("m_map_id")
func GetIcon() -> Variant: return _read("m_icon")
func GetSignIn() -> Variant: return _read("m_signed_in")
func GetSignInStep() -> Variant: return _read("m_sign_in_step")
func GetSearchTimes() -> Variant: return _read("m_search_times")

# VIP is DERIVED from original accumulated charge + original Vip table.
# No 'vip_level' state field exists in this API.
func GetVipLevel() -> Variant:
    var charge: Variant = GetRecharge()
    if charge == null: return null
    return _truth.call("get_vip_level", int(charge))

# Source-exact simple Setters and their original event distinctions.
func SetMoney(n: int) -> bool: return _write("m_money", n, "Event_Money_Changed")
func SetGold(n: int) -> bool: return _write("m_gold", n, "Event_Gold_Changed")
func SetEnergy(n: int, _addnum: Variant = null) -> bool: return _write("m_energy", n, "Event_Energy_Changed")
func SetMasterName(n: String) -> bool: return _write("m_name", n, "Event_Name_Changed")
func SetRecharge(n: int) -> bool: return _write("m_total_gold_charged", n, "Event_Recharge_Changed")
func SetEnergyRestorSecondsLeft(n: int) -> bool: return _write("m_energy_restore_seconds_left", n, "Event_Energy_Changed")
func SetSignIn(n: bool) -> bool: return _write("m_signed_in", n, "Event_SignIn_Changed")
func SetIcon(n: int) -> bool: return _write("m_icon", n)  # Original: NO event.
func SetMapId(n: int) -> bool: return _write("m_map_id", n, "Event_MapId_Changed")
func SetRp(n: int) -> bool: return _write("m_rp", n, "Event_RP_Changed")
func SetSearchTimes(n: int) -> bool: return _write("m_search_times", n, "Event_SearchTimes_Changed")

func AddMoney(n: Variant) -> bool:
    # Original: if not n or n == 0 then return, no event.
    if n == null or n == 0: return false
    var old: Variant = GetMoney()
    if old == null: return false
    return _write("m_money", int(old) + int(n), "Event_Money_Changed")

func AddRecharge(n: int) -> bool:
    var old: Variant = GetRecharge()
    if old == null: return false
    return _write("m_total_gold_charged", int(old) + n, "Event_Recharge_Changed")

func AddSignInStep(n: Variant = null) -> bool:
    var old: Variant = GetSignInStep()
    if old == null: return false
    # Lua n or 1: 0 is truthy in Lua, so do NOT treat 0 as default.
    var amount: int = 1 if n == null else int(n)
    return _write("m_sign_in_step", int(old) + amount, "Event_SignIn_Changed")

func AddEnergy(n: Variant, bLimited: bool = false) -> bool:
    if n == null or n == 0: return false
    var old: Variant = GetEnergy()
    if old == null: return false
    var before: int = int(old)
    var amount: int = int(n)
    if bLimited and before >= 100 and amount > 0: return false
    if before <= 0 and amount < 0: return false
    var after: int = before + amount
    if after >= 255: after = 255
    # Original does not clamp negative results in the non-guarded path.
    return _write("m_energy", after, "Event_Energy_Changed")

func AddSearchTimes(n: Variant) -> bool:
    if n == null or n == 0: return false
    var old: Variant = GetSearchTimes()
    if old == null: return false
    var before: int = int(old)
    var amount: int = int(n)
    if before >= 30 and amount > 0: return false
    if before <= 0 and amount < 0: return false
    var after: int = before + amount
    if after >= 30: after = 30
    return _write("m_search_times", after, "Event_SearchTimes_Changed")
