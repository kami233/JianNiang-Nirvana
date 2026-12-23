extends RefCounted

# R0.10A8M : Model.Base.EventDispatcher.lua exact-algorithm port.
# Source: assets/Model/Base/EventDispatcher.lua
# Token identity here is an integer rather than the Lua listener table itself.
# Semantics retained: per-event circular list, stable priority order,
# same-event reentrancy rejection, removing current cursor rewinds to prev.

var _events: Dictionary = {}
var _next_token: int = 1

func _get_or_create_event(event_name: String) -> Dictionary:
    if _events.has(event_name):
        return _events[event_name]
    var sentinel: Dictionary = {"prev": 0, "next": 0, "priority": 0}
    var nodes: Dictionary = {0: sentinel}
    var event: Dictionary = {"nodes": nodes, "cursor": 0, "dispatching": false}
    _events[event_name] = event
    return event

func add_listener(event_name: String, callback: Callable, priority: int = 0) -> int:
    if not callback.is_valid():
        push_error("OriginalEventDispatcher: invalid listener callback")
        return -1
    var ev: Dictionary = _get_or_create_event(event_name)
    var nodes: Dictionary = ev["nodes"]
    var cursor: int = int((nodes[0] as Dictionary)["next"])
    # Original Lua: walk while existing priority <= new priority.
    while cursor != 0:
        var entry: Dictionary = nodes[cursor]
        if int(entry["priority"]) > priority:
            break
        cursor = int(entry["next"])
    var next_node: Dictionary = nodes[cursor]
    var prev_token: int = int(next_node["prev"])
    var tok: int = _next_token
    _next_token += 1
    nodes[tok] = {"prev": prev_token, "next": cursor, "priority": priority, "callback": callback}
    var prev_node: Dictionary = nodes[prev_token]
    prev_node["next"] = tok
    nodes[prev_token] = prev_node
    next_node["prev"] = tok
    nodes[cursor] = next_node
    return tok

func remove_listener(event_name: String, token: int) -> void:
    # A wrong token or event name is a no-op, exactly like the original loop.
    if not _events.has(event_name):
        return
    var ev: Dictionary = _events[event_name]
    var nodes: Dictionary = ev["nodes"]
    if token == 0 or not nodes.has(token):
        return
    var target: Dictionary = nodes[token]
    var prev_token: int = int(target["prev"])
    var next_token: int = int(target["next"])
    if bool(ev["dispatching"]) and int(ev["cursor"]) == token:
        ev["cursor"] = prev_token
    var prev_node: Dictionary = nodes[prev_token]
    var next_node: Dictionary = nodes[next_token]
    prev_node["next"] = next_token
    next_node["prev"] = prev_token
    nodes[prev_token] = prev_node
    nodes[next_token] = next_node
    nodes.erase(token)

func dispatch_event(event_name: String, args: Variant = null) -> bool:
    if not _events.has(event_name):
        return true
    var ev: Dictionary = _events[event_name]
    if bool(ev["dispatching"]):
        # Lua uses assert(false) here. The rejected dispatch does not proceed.
        push_error("cant fire same event at same time -- eventname= " + event_name)
        return false
    var nodes: Dictionary = ev["nodes"]
    ev["dispatching"] = true
    ev["cursor"] = int((nodes[0] as Dictionary)["next"])
    while int(ev["cursor"]) != 0:
        var current_id: int = int(ev["cursor"])
        var current: Dictionary = nodes[current_id]
        var callback: Callable = current["callback"]
        callback.call(args)
        # If the callback deleted its own listener, RemoveListener rewound
        # the iterator to its predecessor before we advance to next.
        var after_id: int = int(ev["cursor"])
        var after: Dictionary = nodes[after_id]
        ev["cursor"] = int(after["next"])
    ev["cursor"] = 0
    ev["dispatching"] = false
    return true

func listener_count(event_name: String) -> int:
    if not _events.has(event_name):
        return 0
    var ev: Dictionary = _events[event_name]
    var nodes: Dictionary = ev["nodes"]
    return nodes.size() - 1
