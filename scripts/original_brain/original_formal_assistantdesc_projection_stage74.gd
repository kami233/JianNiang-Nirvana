extends RefCounted
const CatalogScript=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ORACLE="res://legacy_ui/original_brain/A11H_ASSISTANT_ORACLE.json"
static var _oracle: Dictionary={}
func _data() -> Dictionary:
    if _oracle.is_empty():
        var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ORACLE))
        if raw is Dictionary and raw.get("rows",{}).size()==186:
            _oracle=raw
    return _oracle
func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14}
func project_config(id: int) -> Dictionary:
    var cfg: Dictionary=CatalogScript.new().call("config","Fabaos",id)
    if cfg.is_empty() or not (cfg.get("element_type","") in ["xb","yb","tb"]):
        return _fail("NOT_ASSISTANT_CONFIG")
    var row: Dictionary=_data().get("rows",{}).get(str(id),{}).duplicate(true)
    if row.is_empty(): return _fail("SOURCE_CAPTURE_UNAVAILABLE")
    return {"ok":true,"mode":"CONFIG_PREVIEW","fabao_id":id,"instance_id":0,"config":cfg,"info":row,"level_visible":false,"enchant_visible":false,"gameplay_authorized":false,"master_blocked":14}
