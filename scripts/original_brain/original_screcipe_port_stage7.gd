extends RefCounted

# A8S isolated port of SCRecipe.OnLoaded and simple query methods.
# AddRecipe remains unported because original code shows Brocast popup.
var _recipes: Array = []
var _bus: RefCounted = null
var _prepared: bool = false
var _loaded: bool = false
var last_error: String = "UNCONFIGURED"

func configure(recipe_ids: Array, bus: RefCounted) -> bool:
    if _prepared:
        last_error = "ALREADY_PREPARED"
        return false
    if bus == null or not bus.has_method("dispatch_event"):
        last_error = "DISPATCHER_MISSING"
        return false
    for entry in recipe_ids:
        if typeof(entry) != TYPE_INT:
            last_error = "RECIPE_ID_NOT_INT"
            return false
    _recipes = recipe_ids # Original m_recipe_set.m_recipe_ids; shared reference.
    _bus = bus
    _prepared = true
    last_error = "PREPARED_NOT_LOADED"
    return true

func on_loaded_once() -> bool:
    if not _prepared:
        last_error = "NOT_PREPARED"
        return false
    if _loaded:
        last_error = "REPEATED_ONLOADED_BLOCKED_BY_HOST"
        return false
    # Exact SCRecipe.OnLoaded side effect; no recipes are created or removed.
    # Set loaded before the event; original listeners can query the model during callback.
    _loaded = true
    if not bool(_bus.call("dispatch_event", "Event_RecipeList_Changed")):
        _loaded = false
        last_error = "EVENT_DISPATCH_FAILED"
        return false
    last_error = "SOURCE_ONLOADED_COMPLETE_IN_ISOLATION"
    return true

func is_loaded() -> bool:
    return _loaded

func get_recipes_num() -> int:
    return _recipes.size() if _loaded else 0

func get_recipe_infos() -> Array:
    return _recipes if _loaded else []

func get_recipe(pos: int) -> Variant:
    # Original Lua positions are 1-based.
    if not _loaded or pos < 1 or pos > _recipes.size():
        return null
    return _recipes[pos - 1]

func get_recipe_by_id(recipe_id: int) -> Variant:
    if not _loaded:
        return null
    for val in _recipes:
        if val == recipe_id:
            return val
    return null

func is_master_component_activated() -> bool:
    return false
