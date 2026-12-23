extends "res://scripts/original_brain/original_reward_live_index_stage42.gd"
# A10B handoff still uses one exact A9O graph/index. Subclass specializes FillInfo only.
const C_INDEX=preload("res://scripts/original_brain/original_multi_fabao_index_stage43.gd")
const C_EVENTS=["Event_CardList_Changed","Event_FabaoList_Changed","Event_Card_Changed","Event_Form_Changed"]
var _c_tokens: Dictionary={}
var _c_bus: RefCounted

func attach_reward_index() -> bool:
    if not _a10_safe() or _b_index!=null or _b_failed: return false
    var view: RefCounted=C_INDEX.new()
    if not view.call("attach_quarantine",_record,_owner): return false
    _b_index=view
    _c_bus=_owner.get("_bus")
    return true

func observe_asset_event(event_name: String, callback: Callable, priority: int=0) -> int:
    if not _a10_safe() or _c_bus==null or _b_index==null or not _b_index.call("_state_ok") or not C_EVENTS.has(event_name) or not callback.is_valid(): return -1
    var token: int=_c_bus.call("add_listener",event_name,callback,priority)
    if token>0: _c_tokens[token]=event_name
    return token

func stop_asset_observation(token: int) -> bool:
    if _c_bus==null or not _c_tokens.has(token): return false
    _c_bus.call("remove_listener",_c_tokens[token],token)
    _c_tokens.erase(token)
    return true

func listener_scope_count() -> int:
    return _c_tokens.size()

func close_fixture() -> void:
    # Own tokens only. Do not remove listeners registered by other owners.
    for token in _c_tokens.keys(): stop_asset_observation(int(token))
    _c_bus=null
    super.close_fixture()
