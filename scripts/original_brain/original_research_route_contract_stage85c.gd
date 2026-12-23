extends RefCounted
# A11O5C: read-only source routing. No inventory ownership, scene opening or session sender.
const CATALOG_PATH="res://legacy_ui/original_brain/a10o_catalog/Fabaos.json"
const RECIPE_PATH="res://legacy_ui/original_brain/A11J_RESEARCH_SOURCE.json"
var catalog: Dictionary={}
var recipes: Dictionary={}
func load_source() -> bool:
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
    var r: Variant=JSON.parse_string(FileAccess.get_file_as_string(RECIPE_PATH))
    if not c is Dictionary or not r is Dictionary: return false
    if c.size()!=2106 or not r.get("rows",{}) is Dictionary or r["rows"].size()!=852: return false
    catalog=c; recipes=r["rows"]; return true
func links(source_id: int) -> Array:
    var result: Array=[]
    var cfg: Dictionary=catalog.get(str(source_id),{})
    var rx:=RegEx.new()
    if rx.compile("【(.*?)】(.*?)【(.*?)】")!=OK: return result
    for hit in rx.search_all(str(cfg.get("c_get",""))):
        var token: String=hit.get_string(1)
        result.append({"token":token,"label":hit.get_string(2)})
    return result
func family(target: int) -> Array[int]:
    var result: Array[int]=[]
    var cfg: Dictionary=catalog.get(str(target),{})
    if cfg.is_empty() or not recipes.has(str(target)): return result
    var digits: String=str(target)
    if digits.length()!=9: return result
    var caps: Array[int]=[0,2,3,4,5]
    if str(cfg.get("element_type","")) in ["xb","yb","tb"]: caps=[0,0,10,10,10]
    var quality: int=int(digits.substr(1,1)); var gz: int=int(digits.substr(6,1)); var cursor: int=target
    if quality<2 or quality>5: return result
    result.append(cursor)
    for q in range(quality,1,-1):
        for j in range(gz,0,-1):
            cursor-=100
            if not recipes.has(str(cursor)) or not catalog.has(str(cursor)): return []
            result.append(cursor)
        cursor-=10000000
        var lower: int=int(str(cursor).substr(1,1))
        if lower<1 or lower>5: return []
        gz=caps[lower-1]; cursor+=100*gz
    return result
func _reject(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"transaction_authorized":false}
func _session(target: int,idx: int) -> Dictionary:
    var chain: Array[int]=family(target)
    if idx<1 or idx>chain.size(): return _reject("INVALID_ROUTE")
    var row: Dictionary=recipes[str(chain[idx-1])]
    return {"ok":true,"target_id":target,"current_id":chain[idx-1],"index":idx,"chain":chain,"visible_ids":chain.slice(0,idx),"scroll_x":maxi(0,137*(idx-1)-413),"recipe":row.duplicate(true),"transaction_authorized":false}
func open_from_link(source_id: int,ordinal: int) -> Dictionary:
    var entries: Array=links(source_id)
    if ordinal<0 or ordinal>=entries.size(): return _reject("UNKNOWN_LINK")
    var token: String=entries[ordinal]["token"]
    if not token.begins_with("CREATE_"): return _reject("OTHER_DESTINATION_NOT_QUALIFIED")
    var target: String=token.substr(7)
    if not target.is_valid_int() or str(int(target))!=target: return _reject("INVALID_TARGET")
    # A link is a source declaration, not an authorization to obtain an item.
    return _session(int(target),1)
func open_from_list(target: int) -> Dictionary:
    var row: Dictionary=recipes.get(str(target),{})
    if int(row.get("show",0))!=1: return _reject("NOT_LISTED")
    return _session(target,1)
func inspect_recipe(target: int) -> Dictionary:
    # Offline/config-only inspection for all mapped recipes, NOT a player entry.
    return _session(target,1)
func _valid(session: Dictionary) -> bool:
    if not session.get("ok",false): return false
    return session==_session(int(session.get("target_id",0)),int(session.get("index",0)))
func select_visible(session: Dictionary,idx: int) -> Dictionary:
    if not _valid(session) or idx<1 or idx>int(session["index"]): return _reject("NOT_VISIBLE")
    return _session(int(session["target_id"]),idx)
func material_tap(session: Dictionary,position: int,owned: int,verified: bool) -> Dictionary:
    if not _valid(session): return _reject("INVALID_ROUTE")
    var materials: Array=session["recipe"]["materials"]
    if position<1 or position>materials.size(): return _reject("EMPTY_SLOT")
    var m: Dictionary=materials[position-1]
    var mid: int=int(m["item_id"])
    match int(m["type"]):
        1:
            if not verified or owned<0: return _reject("UNKNOWN_STOCK")
            if owned<int(m["num"]):
                var idx: int=session["chain"].find(mid)+1
                if idx<=0: return _reject("NO_CHAIN_TARGET")
                return {"ok":true,"action":"DESCEND_RECIPE","session":_session(int(session["target_id"]),idx),"transaction_authorized":false}
            return {"ok":true,"action":"SELECT_EQUIPMENT_MATERIAL","item_id":mid,"transaction_authorized":false}
        2:
            return {"ok":true,"action":"ITEM_DETAIL","item_id":mid,"transaction_authorized":false}
        0:
            if not verified or owned<0: return _reject("UNKNOWN_STOCK")
            return {"ok":true,"action":"CARD_DETAIL" if owned==0 else "SELECT_CARD_MATERIAL","item_id":mid,"transaction_authorized":false}
    return _reject("UNKNOWN_MATERIAL_TYPE")
func next_index_preview(session: Dictionary,owned_before_gain: int,verified: bool) -> Dictionary:
    if not _valid(session) or not verified or owned_before_gain<0: return _reject("UNKNOWN_STOCK_OR_ROUTE")
    var idx: int=int(session["index"]); var next_idx: int=idx
    if idx>1:
        var prior: Dictionary=recipes[str(session["chain"][idx-2])]
        for m in prior["materials"]:
            if int(m["item_id"])==int(session["current_id"]) and owned_before_gain+1>=int(m["num"]): next_idx=idx-1
    return {"ok":true,"next_index":next_idx,"transaction_authorized":false}
