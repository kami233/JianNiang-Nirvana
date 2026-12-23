extends RefCounted

# Source: Model/Option/OptionManager.lua LoadOption: System, Game, Version,
# SDK, User. This is an EXPLICIT SNAPSHOT REHEARSAL, not an execution of
# user's UserOption.lua, SDK option, file IO, or production OptionManager.
const Token: String = "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY"
var _loaded: bool = false
var _options: Dictionary = {}
var _provenance: Dictionary = {}
var last_error: String = "NOT_LOADED"

func load_layers(system: Dictionary, game: Dictionary, version: Dictionary, sdk: Dictionary, user: Dictionary, token: String) -> bool:
    if _loaded:
        last_error = "ALREADY_LOADED"
        return false
    if token != Token:
        last_error = "ISOLATED_TOKEN_REQUIRED"
        return false
    if not version.has("ANTI_ADDICTION") or typeof(version["ANTI_ADDICTION"]) != TYPE_BOOL or bool(version["ANTI_ADDICTION"]) != false:
        last_error = "SOURCE_VERSION_ANTI_ADDICTION_DEFAULT_DRIFT"
        return false
    for layer in [
        ["SystemOption", system], ["GameOption", game], ["VersionOption", version],
        ["SdkOption", sdk], ["UserOption", user],
    ]:
        var name: String = String(layer[0])
        var fields: Dictionary = layer[1]
        for k in fields.keys():
            _options[k] = fields[k]
            _provenance[k] = name
    if typeof(_options.get("ANTI_ADDICTION", null)) != TYPE_BOOL:
        last_error = "EFFECTIVE_ANTI_ADDICTION_MUST_BE_BOOL_FOR_SAFE_TICK"
        _options.clear()
        _provenance.clear()
        return false
    _loaded = true
    last_error = "SNAPSHOT_ONLY_NO_USER_LUA_EXECUTED"
    return true

func get_effective(key: String) -> Variant:
    return _options.get(key, null) if _loaded else null

func source_of(key: String) -> String:
    return String(_provenance.get(key, "MISSING")) if _loaded else "NOT_LOADED"

func snapshot() -> Dictionary:
    return {"ready": _loaded, "options": _options.duplicate(),
        "provenance": _provenance.duplicate(), "production": false,
        "user_lua_executed": false, "sdk_option_loaded_from_appdelegate": false,
        "last_error": last_error}
