extends RefCounted

# Source-bound pre-activation data holder, not a replacement for all SCBaseInfo.
# Original source: SCBaseInfo.OnActivate sets _G.GBaseInfo before m_info exists.
# SCMaster.OnGetMyPlayer assigns ss.m_packetMyPlayerInfo directly to m_info.
# It calls GBaseInfo:SetIcon(icon_tmp) BEFORE SCBaseInfo:OnLoaded().
# This class keeps those phases separate, and never manufactures a player.

const EventBusScript = preload("res://scripts/original_brain/original_event_dispatcher.gd")
var m_info: Variant = null
var _dispatcher: RefCounted = EventBusScript.new()

func is_packet_bound() -> bool:
    return typeof(m_info) == TYPE_DICTIONARY

func bind_packet_reference(original_packet: Dictionary) -> void:
    # Godot Dictionary is a shared reference; no per-page duplicate data map.
    # The packet validator is a separate audit gate, NOT an invented Lua Setter.
    m_info = original_packet

func set_icon_before_onloaded(item_id: Variant) -> bool:
    if not is_packet_bound():
        return false
    var ref: Dictionary = m_info
    ref["m_icon"] = item_id
    return true

func dispatch_base_info_changed_only() -> bool:
    # Mirrors the first line of SCBaseInfo.OnLoaded, not SDK/pay/TDCCAccount.
    # Do NOT call this an implementation of the whole OnLoaded function.
    if not is_packet_bound():
        return false
    return _dispatcher.call("dispatch_event", "Event_BaseInfo_Changed")

func add_listener(event_name: String, callback: Callable, priority: int = 0) -> int:
    return int(_dispatcher.call("add_listener", event_name, callback, priority))

func remove_listener(event_name: String, token: int) -> void:
    _dispatcher.call("remove_listener", event_name, token)

func dispatch_event(event_name: String, args: Variant = null) -> bool:
    return bool(_dispatcher.call("dispatch_event", event_name, args))
