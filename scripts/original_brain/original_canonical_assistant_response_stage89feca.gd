extends "res://scripts/original_brain/original_canonical_formation_response_stage89fec.gd"
# Explicit synthetic assistant scope. Original UI remains the intent authority.
const AssistantPage=preload("res://scripts/original_brain/original_formal_assistant_list_stage75.gd")
const AssistantSale=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd")
const FECA_RECIPE=1237300101
func open_session(host: Node,path: String) -> bool:
    if OS.get_environment("JN_O9FECA_EXPLICIT_ASSISTANT")!="1": return false
    return super.open_session(host,path)
func _assistant_page(page: Node) -> bool:
    return is_instance_valid(page) and is_instance_valid(_account) and page.get_parent()==_account.get_parent() and page==_account.get_parent().get("native_page_layer") and page.get_script()==AssistantPage and page.is_inside_tree() and not page.is_queued_for_deletion()
func issue_route(route: String,page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    # Shared 1065 wire has no page discriminator. Distinguish source route at issue,
    # retain its transaction namespace in the durable ticket; never mix domains.
    if route=="_o8gdb_begin_assistant_sale":
        if code!=1065 or not tx.begins_with("o8gdb:") or not _assistant_page(page): return _denied("FECA_SALE_OWNER")
        return issue(page,handle,tx,code,dest,packet,generation,token)
    if route=="_o8gdaa_begin_from_assistant":
        if code!=1059 or packet.get("m_recipe_id")!=FECA_RECIPE or not tx.begins_with("o8gdaa:") or not _assistant_page(page): return _denied("FECA_RECIPE_OWNER")
    elif tx.begins_with("o8gdb:") or tx.begins_with("o8gdaa:") or _assistant_page(page):
        return _denied("FECA_WRONG_PAGE_DOMAIN")
    return super.issue_route(route,page,handle,tx,code,dest,packet,generation,token)
func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if code==1059 and packet.get("m_recipe_id")==FECA_RECIPE:
        if not tx.begins_with("o8gdaa:") or not _assistant_page(page) or not _active() or _busy or not _pending.is_empty(): return _denied("FECA_RECIPE_SCOPE")
        var view: Dictionary=snapshot(page,handle)
        var helper: RefCounted=Store.new()
        if not view.get("ok",false) or view.get("generation")!=generation or view.get("token")!=token or not helper.call("_shape",packet,_fields_for(code)): return _denied("FECA_RECIPE_CAS")
        var doc: Dictionary={"version":1,"scope":ExtraReplay.RESOURCE_SCOPE,"snapshot":helper.call("_wire_snapshot",view["state"]),"responses":[]}
        var projection: Dictionary=ExtraReplay.new().call("replay",doc)
        var probe: Dictionary={"seq":1,"tx_id":tx,"request_code":1059,"dest":122,"response_code":9002006,"packet":packet.duplicate(true)}
        if not projection.get("ok",false) or not ExtraGate.new().call("_probe",{"document":doc,"projection":projection},probe): return _denied("FECA_RECIPE_PREFLIGHT")
    if code==1065 and tx.begins_with("o8gdb:") and not _assistant_page(page): return _denied("FECA_SALE_OWNER")
    return super.issue(page,handle,tx,code,dest,packet,generation,token)
func _probe_extra(view: Dictionary,tx: String,code: int,packet: Dictionary) -> Dictionary:
    if code!=1065 or not tx.begins_with("o8gdb:"): return super._probe_extra(view,tx,code,packet)
    var helper: RefCounted=Store.new()
    if not view.get("ok",false) or not view.get("state") is Dictionary or not helper.call("_shape",packet,_fields_for(code)) or not packet["m_fabao_inst_ids"] is Array: return {}
    var ids: Array=[]
    for iid in packet["m_fabao_inst_ids"]:
        if not helper.call("_integer",iid,1,2147483647) or ids.has(int(iid)): return {}
        ids.append(int(iid))
    if ids.is_empty(): return {}
    var doc: Dictionary={"version":1,"scope":ExtraReplay.RESOURCE_SCOPE,"snapshot":helper.call("_wire_snapshot",view["state"]),"responses":[]}
    var projection: Dictionary=ExtraReplay.new().call("replay",doc)
    if not projection.get("ok",false): return {}
    var rows: Array=[]
    for row in projection["rows"]:
        var item: Dictionary=row.duplicate(true)
        item["instance_id"]=int(item["fabao"]["m_fabao_inst_id"])
        rows.append(item)
    var sale: RefCounted=AssistantSale.new()
    if not sale.call("load_source") or not sale.call("quote",rows,ids,true).get("ok",false): return {}
    var op: Dictionary={"seq":1,"tx_id":tx,"request_code":1065,"dest":122,"response_code":1,"packet":packet.duplicate(true)}
    # Pure derived owner check, no legacy publication. Inherited response path
    # calls this same method and denies any non-null success body.
    if not helper.call("_derive",view["state"],[{"kind":Store.KIND,"wire":op}]).get("ok",false): return {}
    return op
