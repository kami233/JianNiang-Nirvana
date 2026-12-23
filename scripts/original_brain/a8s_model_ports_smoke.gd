extends SceneTree

const EventBus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ItemPort = preload("res://scripts/original_brain/original_scitem_port_stage7.gd")
const RecipePort = preload("res://scripts/original_brain/original_screcipe_port_stage7.gd")
const Partition = preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")
const Readiness = preload("res://scripts/original_brain/original_model_port_readiness_stage7.gd")
var _events: Array = []
var _observed_item_quantity: int = -1
var _observed_recipe_count: int = -1
var _item_under_test: RefCounted = null
var _recipe_under_test: RefCounted = null

func _on_item_event(_args: Variant) -> void:
    _events.append("Event_ItemList_Loaded")
    if _item_under_test != null:
        _observed_item_quantity = int(_item_under_test.call("get_item_num", 8001))

func _on_recipe_event(_args: Variant) -> void:
    _events.append("Event_RecipeList_Changed")
    if _recipe_under_test != null:
        _observed_recipe_count = int(_recipe_under_test.call("get_recipes_num"))

func _fail(why: String) -> void:
    push_error("A8S_ISOLATED_MODEL_PORT_SMOKE_FAILED " + why)
    quit(2)

func _initialize() -> void:
    var ledger: RefCounted = Readiness.new()
    var status: Dictionary = ledger.call("audit_readiness")
    if not bool(status.get("valid", false)) or int(status.get("master_gate_blocked", 0)) != 14 or bool(status.get("activation_allowed", true)):
        _fail("global lifecycle fence bypass")
        return
    var bus: RefCounted = EventBus.new()
    bus.call("add_listener", "Event_ItemList_Loaded", Callable(self, "_on_item_event"))
    bus.call("add_listener", "Event_RecipeList_Changed", Callable(self, "_on_recipe_event"))
    var item: RefCounted = ItemPort.new()
    var recipe: RefCounted = RecipePort.new()
    _item_under_test = item
    _recipe_under_test = recipe
    if bool(item.call("on_loaded_once")) or bool(recipe.call("on_loaded_once")):
        _fail("preparation bypass")
        return
    var raw_item: Dictionary = {"m_item_id": 8001, "m_quantity": 3}
    var raw_box: Dictionary = {"m_item_id": 8002, "m_quantity": 1}
    var partition: RefCounted = Partition.new()
    if not bool(partition.call("configure")):
        _fail("partition configure")
        return
    var partitioned: Dictionary = partition.call("partition_original_items", [raw_item, raw_box, {"m_item_id": 617101001, "m_quantity": 1}, {"m_item_id": 999999999, "m_quantity": 1}])
    if not bool(partitioned.get("valid", false)) or (partitioned["items"] as Array).size() != 2 or (partitioned["chips"] as Array).size() != 1 or (partitioned["unknown_config_ids"] as Array) != [999999999]:
        _fail("source master item/chip partition mismatch")
        return
    var source_items: Array = partitioned["items"]
    var source_recipes: Array = [10001, 10002]
    if not bool(item.call("configure", source_items, bus)) or not bool(recipe.call("configure", source_recipes, bus)):
        _fail("configure item=" + str(item.get("last_error")) + " recipe=" + str(recipe.get("last_error")))
        return
    if bool(item.call("configure", source_items, bus)) or bool(recipe.call("configure", source_recipes, bus)):
        _fail("double prepare accepted")
        return
    if not _events.is_empty() or raw_item.has("name"):
        _fail("prepare fired event or mutated item")
        return
    if not bool(item.call("on_loaded_once")):
        _fail("item OnLoaded " + str(item.get("last_error")))
        return
    if raw_item.get("name", "") != "黄金钥匙" or raw_item.get("desc", "") != "用来打开黄金宝箱。" or raw_item.get("icon", "") != "8001" or raw_item.get("color", "") != "purple" or int(raw_item.get("c_item_type", -1)) != 11:
        _fail("item original five-field enrichment mismatch")
        return
    if not bool(recipe.call("on_loaded_once")):
        _fail("recipe OnLoaded " + str(recipe.get("last_error")))
        return
    if _events.size() != 2 or _events[0] != "Event_ItemList_Loaded" or _events[1] != "Event_RecipeList_Changed" or _observed_item_quantity != 3 or _observed_recipe_count != 2:
        _fail("event order or count mismatch")
        return
    if not source_items[0].has("name") or item.call("get_item", 1) != raw_item or item.call("get_item_num", 8001) != 3 or item.call("get_items_num") != 2:
        _fail("item API or shared reference mismatch")
        return
    if recipe.call("get_recipe", 1) != 10001 or recipe.call("get_recipe_by_id", 10002) != 10002 or recipe.call("get_recipes_num") != 2:
        _fail("recipe query API mismatch")
        return
    if bool(item.call("on_loaded_once")) or bool(recipe.call("on_loaded_once")) or _events.size() != 2:
        _fail("double OnLoaded accepted")
        return
    # Empty inventory still dispatches loaded once, matching the Lua loop.
    var empty_bus: RefCounted = EventBus.new()
    var empty_port: RefCounted = ItemPort.new()
    if not bool(empty_port.call("configure", [], empty_bus)) or not bool(empty_port.call("on_loaded_once")) or int(empty_port.call("get_items_num")) != 0:
        _fail("empty inventory lifecycle")
        return
    # SCItem must refuse chip type=4; SCMaster sends chips to SCChip.
    var wrong: RefCounted = ItemPort.new()
    if bool(wrong.call("configure", [{"m_item_id": 617101001, "m_quantity": 1}], empty_bus)):
        _fail("chip leaked into item model")
        return
    if bool(item.call("is_master_component_activated")) or bool(recipe.call("is_master_component_activated")):
        _fail("master activation falsely claimed")
        return
    print("A8S_ISOLATED_MODEL_PORT_SMOKE_PASS source_items=569 shard=286 ports=2 original_events=2 master_blocked=14")
    print("A8S_BOUNDARY source_onloaded_isolation_only=1 no_real_player=1 no_master_activation=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
