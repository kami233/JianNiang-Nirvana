extends Node

# A8V: isolated, source-ordered SCBaseInfo.OnActivate/OnDeactivate lifecycle.
# This is NOT a production SCBaseInfo, network receiver, or complete UpdateTimer.
# It intentionally does not compensate for the original Lua's missing
# SCBase.OnDeactivate call or missing m_handlerEvent1 assignment.
const Stage9Readiness = preload("res://scripts/original_brain/original_scbaseinfo_stage9_readiness.gd")

var last_error: String = "NOT_CONFIGURED"
var _state: String = "NEW"
var _record: RefCounted = null
var _db_login: Variant = null
var _source_global_proxy: Variant = null
var _receiver_start: Callable
var _master_remove: Callable
var _receiver_token: Variant = null
var _receiver_subscription_open: bool = false
var _heartbeat: Timer = null
var _ticks: int = 0
var _blocked_mutating_ticks: int = 0
var _blocked_reset_notifications: int = 0
var _trace: Array[String] = []

func _deny(reason: String) -> bool:
    last_error = reason
    return false

func _callable_ready(cb: Callable) -> bool:
    return cb.is_valid()

func configure_isolated(record: RefCounted, db_login: Variant, receiver_start: Callable, master_remove: Callable) -> bool:
    if _state != "NEW":
        return _deny("ALREADY_CONFIGURED")
    var readiness: Dictionary = Stage9Readiness.new().call("audit_readiness")
    if not bool(readiness.get("valid", false)) or bool(readiness.get("activation_allowed", true)) or int(readiness.get("master_gate_blocked", 0)) != 14:
        return _deny("MASTER_LOCK_NOT_VERIFIED")
    if record == null or not record.has_method("is_packet_bound"):
        return _deny("A8M_PACKET_RECORD_REQUIRED")
    if typeof(db_login) != TYPE_DICTIONARY:
        return _deny("SOURCE_DBLOGIN_INSTANCE_REQUIRED")
    if not _callable_ready(receiver_start) or not _callable_ready(master_remove):
        return _deny("SOURCE_RECEIVE_AND_REMOVE_ADAPTERS_REQUIRED")
    # OnActivate in original Lua precedes the SSGetMyPlayer response; m_info
    # MUST be allowed to remain null. No player data is constructed here.
    _record = record
    _db_login = db_login
    _receiver_start = receiver_start
    _master_remove = master_remove
    _state = "CONFIGURED_ISOLATED"
    last_error = "CONFIGURED_NO_PRODUCTION_ADAPTERS"
    return true

func activate_isolated() -> bool:
    if _state != "CONFIGURED_ISOLATED":
        return _deny("ACTIVATE_ALREADY_RUN_OR_NOT_CONFIGURED")
    if not is_inside_tree():
        return _deny("NODE_NOT_IN_SCENETREE")
    # Source step 1: ReceiveEnterResetPointNotify() -> StartReceive(...,Main).
    # The injected callback registers an isolated fake, not a network socket.
    _receiver_token = _receiver_start.call("NTEnterResetPointNotify", "Main", 9002014, Callable(self, "_blocked_reset_notify"))
    if _receiver_token == null:
        return _deny("ISOLATED_RECEIVE_REGISTRATION_FAILED")
    _receiver_subscription_open = true
    _trace.append("ReceiveEnterResetPointNotify")
    # Source step 2: _G.GBaseInfo=self. We retain ONLY a local proxy, not _G.
    _source_global_proxy = self
    _trace.append("_G.GBaseInfo=self [ISOLATED_PROXY_ONLY]")
    # Source step 3: m_data=Model.DBLogin.s_instance.
    _trace.append("m_data=Model.DBLogin.s_instance [ISOLATED_REFERENCE_ONLY]")
    # Source step 4: scheduler:scheduleScriptFunc(UpdateTimer,1,false).
    # The Timer heartbeat is real Godot scheduling, but its mutating callback
    # is purposely blocked pending exact implementation of all UpdateTimer branches.
    _heartbeat = Timer.new()
    _heartbeat.name = "A8V_Isolated_OneSecond_Heartbeat"
    _heartbeat.wait_time = 1.0
    _heartbeat.one_shot = false
    _heartbeat.timeout.connect(_on_one_second_heartbeat)
    add_child(_heartbeat)
    _heartbeat.start()
    _trace.append("scheduleScriptFunc(UpdateTimer,1,false) [HEARTBEAT_ONLY]")
    _state = "ACTIVE_ISOLATED"
    last_error = "ORIGINAL_TIMER_MUTATION_AND_RESET_CALLBACK_STILL_BLOCKED"
    return true

func _on_one_second_heartbeat() -> void:
    _ticks += 1
    if _record != null and bool(_record.call("is_packet_bound")):
        _blocked_mutating_ticks += 1
        # The original's full UpdateTimer implementation performs many
        # mutations/cross-module calls. Never mutate a partial packet here.

func _blocked_reset_notify(_packet: Variant = null) -> void:
    _blocked_reset_notifications += 1
    # Original OnEnterResetPointNotify calls GForm twice, DailyReset, then
    # dispatches Event_ResetPoint_Enter. None of these are safe yet.

func deactivate_source_literal() -> bool:
    if _state != "ACTIVE_ISOLATED":
        return _deny("DEACTIVATE_REQUIRES_ACTIVE")
    # Original OnDeactivate source passes m_handlerEvent1, which has no
    # assignment within SCBaseInfo.lua. Represent its absence as null.
    _master_remove.call("Event_ResetPoint_Enter", null)
    _trace.append("GMaster:RemoveListener(Event_ResetPoint_Enter,m_handlerEvent1=null)")
    # Original unschedules m_timerEntry. Does NOT call SCBase.OnDeactivate.
    if _heartbeat == null:
        return _deny("TIMER_OWNER_MISSING")
    _heartbeat.stop()
    _heartbeat.queue_free()
    _heartbeat = null
    _trace.append("scheduler:unscheduleScriptEntry(m_timerEntry)")
    _state = "DEACTIVATED_SOURCE_LITERAL_RECEIVE_UNRESOLVED"
    last_error = "SCBASE_STOP_ALL_RECEIVES_NOT_CALLED_BY_ORIGINAL_OVERRIDE"
    return true

func trace() -> Array:
    return _trace.duplicate()

func status() -> Dictionary:
    return {
        "state": _state,
        "last_error": last_error,
        "timer_running": _heartbeat != null and not _heartbeat.is_stopped(),
        "one_second_tick_count": _ticks,
        "blocked_timer_mutating_ticks": _blocked_mutating_ticks,
        "blocked_reset_notify_count": _blocked_reset_notifications,
        "receiver_registered": _receiver_subscription_open,
        "receive_unsubscribe_source_unresolved": _receiver_subscription_open,
        "global_reference_preserved_like_source": _source_global_proxy == self,
        "db_login_reference_available": _db_login != null,
        "master_activated": false,
        "original_daily_reset_activated": false,
        "original_UpdateTimer_mutation_activated": false,
        "stage10_isolated_only": true,
        "trace": _trace.duplicate(),
    }

func is_master_component_activated() -> bool:
    return false
