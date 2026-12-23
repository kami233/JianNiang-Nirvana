extends RefCounted

# Source-bound SCBaseInfo.UpdateTimer ONLINE branch only, not full Timer.
# Original: assets/Model/Play/Master/SCBaseInfo.lua lines 186-202.
# OptionManager.GetOption("ANTI_ADDICTION") is consulted ONLY on 900s milestones
# or initially nil time; VersionOption false is an overridable DEFAULT, not truth.
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage12.gd")
const TOKEN = "A8Y_EXPLICIT_ISOLATED_ONLINE_FIXTURE_ONLY"
const INTERVAL_SECONDS: int = 900

var _record: RefCounted = null
var _option_snapshot: Dictionary = {}
var _configured: bool = false
var _ticks: int = 0
var _blocked: int = 0
var last_error: String = "NOT_CONFIGURED"

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func configure_rehearsal(record: RefCounted, explicit_option_snapshot: Dictionary, token: String) -> bool:
    if _configured:
        return _fail("ALREADY_CONFIGURED")
    if token != TOKEN:
        return _fail("ISOLATED_FIXTURE_TOKEN_REQUIRED")
    var fence: Dictionary = Readiness.new().audit_readiness()
    if not bool(fence.get("valid", false)) or bool(fence.get("activation_allowed", true)) or int(fence.get("master_gate_blocked", -1)) != 14:
        return _fail("A8R_MASTER_LOCK_MISSING")
    if record == null or not record.has_method("is_packet_bound") or not bool(record.call("is_packet_bound")):
        return _fail("A8M_BOUND_RECORD_REQUIRED")
    if not explicit_option_snapshot.has("ANTI_ADDICTION"):
        return _fail("EXPLICIT_OPTION_MANAGER_SNAPSHOT_REQUIRED")
    var raw_option: Variant = explicit_option_snapshot["ANTI_ADDICTION"]
    if raw_option != null and typeof(raw_option) != TYPE_BOOL:
        return _fail("ANTI_ADDICTION_OPTION_MUST_BE_BOOLEAN_OR_NIL")
    _record = record
    _option_snapshot = explicit_option_snapshot.duplicate(true)
    _configured = true
    last_error = "CONFIGURED_SOURCE_ONLY"
    return true

func _get_info() -> Dictionary:
    return _record.get("m_info")

func _source_anti_addiction_status(info: Dictionary) -> Dictionary:
    # Original GetAntAddiction: m_antAddiction or 2; in Lua numeric 0 is truthy.
    var raw: Variant = info.get("m_antAddiction", null)
    if raw == null:
        return {"valid": true, "status": 2}
    if typeof(raw) != TYPE_INT or int(raw) < 0:
        return {"valid": false, "reason": "INVALID_ANT_ADDICTION_STATUS"}
    return {"valid": true, "status": int(raw)}

func inspect_next_tick() -> Dictionary:
    # Read-only preflight; NO state or event changes.
    if not _configured or _record == null or not bool(_record.call("is_packet_bound")):
        return {"safe": false, "reason": "UNCONFIGURED_OR_UNBOUND"}
    var info: Dictionary = _get_info()
    var now: Variant = info.get("m_onlineTime", null)
    var from_nil: bool = now == null
    if not from_nil and (typeof(now) != TYPE_INT or int(now) < 0):
        return {"safe": false, "reason": "INVALID_ONLINE_TIME"}
    var next_value: int = 0 if from_nil else int(now) + 1
    var calls_option: bool = from_nil or next_value % INTERVAL_SECONDS == 0
    if not calls_option:
        return {"safe": true, "next": next_value, "option_called": false,
            "action": "ONLINE_INCREMENT_ONLY", "external_effect": "NONE"}
    var flag: Variant = _option_snapshot["ANTI_ADDICTION"]
    if flag == null or flag == false:
        return {"safe": true, "next": next_value, "option_called": true,
            "action": "ONLINE_SET_ZERO" if from_nil else "ONLINE_INCREMENT_MILESTONE",
            "external_effect": "NONE_OPTION_DISABLED"}
    var status: Dictionary = _source_anti_addiction_status(info)
    if not bool(status.get("valid", false)):
        return {"safe": false, "reason": status.get("reason", "INVALID_STATUS")}
    if int(status["status"]) < 2:
        return {"safe": false, "next": next_value, "option_called": true,
            "reason": "REQUIRES_REAL_UICHAT_ADD_MESSAGE" if from_nil else "REQUIRES_REAL_SHOW_ANTI_ADDICTION",
            "external_effect": "CHAT_NOTICE" if from_nil else "ANTI_ADDICTION_UI",
            "source_status": int(status["status"]), "needs_real_adapter": true}
    return {"safe": true, "next": next_value, "option_called": true,
        "action": "ONLINE_SET_ZERO" if from_nil else "ONLINE_INCREMENT_MILESTONE",
        "external_effect": "NONE_STATUS_ADULT", "source_status": int(status["status"])}

func tick_online_rehearsal() -> bool:
    var plan: Dictionary = inspect_next_tick()
    if not bool(plan.get("safe", false)):
        _blocked += 1
        return _fail(String(plan.get("reason", "UNSAFE_TICK")))
    # Source writes once; no async real UI callbacks can cause partial writes.
    var info: Dictionary = _get_info()
    info["m_onlineTime"] = int(plan["next"])
    _ticks += 1
    last_error = "ISOLATED_ONLINE_STEP_OK_NOT_A8V_CONNECTED"
    return true

func status() -> Dictionary:
    return {"configured": _configured, "ticks": _ticks, "blocked_ticks": _blocked,
        "last_error": last_error, "master_gate_blocked": 14,
        "A8V_Timer_connected": false, "full_UpdateTimer_ported": false,
        "real_OptionManager_connected": false, "real_UIChat_connected": false,
        "real_AntiAddiction_UI_connected": false, "GM_or_save_modified": false}
