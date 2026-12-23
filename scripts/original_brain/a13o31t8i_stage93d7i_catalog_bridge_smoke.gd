extends SceneTree
const CatalogI=preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const BridgeI=preload("res://scripts/original_brain/original_battle_result_catalog_bridge_stage93d7i.gd")
const PageI=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd")
var count: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3))
    call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7I_CHECK_FAIL "+tag);quit(2);return false
    count+=1;print("93D7I_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not same(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func _run() -> void:
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8I_INPUT")))
    if not ck(data is Dictionary and data["rows"].size()==5135,"INPUT"):return
    var bridge: RefCounted=BridgeI.new();var cat: RefCounted=CatalogI.new()
    OS.set_environment("JN_O13_T8I_EXPLICIT_TEST","0")
    if not ck(not cat.call("load_catalog_i") and bridge.call("read_i",data["key"]).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8I_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(not cat.call("load_catalog_i") and bridge.call("read_i",data["key"]).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    if not ck(cat.call("load_catalog_i"),"REUSE_CATALOGS"):return
    var counts: Dictionary={0:0,1:0,2:0,3:0,4:0,5:0,6:0,7:0}
    for key in data["rows"]:
        var expected: Dictionary=data["rows"][key];var actual: Dictionary=cat.call("lookup_i",int(key))
        if not same(actual,expected):
            print("93D7I_DIFF "+key+" GOT="+JSON.stringify(actual)+" EXPECTED="+JSON.stringify(expected));push_error("93D7I_CHECK_FAIL CATALOG_ROW");quit(2);return
        counts[int(expected["type"])]+=1
    if not ck(counts[0]==2461 and counts[1]==2106 and counts[2]==548 and counts[3]+counts[4]+counts[5]+counts[6]+counts[7]==20,"FULL_SOURCE_METADATA"):return
    if not ck(cat.call("lookup_i",147101001)["type"]==0 and cat.call("lookup_i",147101001)["name"]=="高速补给舰","SOURCE_ID_ROUTE"):return
    if not ck(cat.call("lookup_i",9999).is_empty() and cat.call("lookup_i",10000).is_empty() and cat.call("lookup_i",8001.5).is_empty() and cat.call("lookup_i","8001").is_empty(),"UNKNOWN_ID_FENCE"):return
    var page: Control=PageI.new()
    var legacy_empty: bool=page.call("project_reward_rows_d3a",data["normal"]).is_empty() and page.call("project_kill_d3c",data["last_hit"]).is_empty()
    if not legacy_empty or not page.call("bind_reward_catalog_t8i"):
        page.free();ck(false,"LEGACY_DEFAULT_AND_OPT_IN");return
    if not ck(true,"LEGACY_DEFAULT_AND_OPT_IN"):return
    var malformed: Array=[{"m_item_id":8001,"m_type":1,"m_item_inst_id":4},{"m_item_id":8001,"m_type":2,"m_item_inst_id":4.5},{"m_item_id":1200000001,"m_type":3,"m_item_inst_id":1}]
    var rejected: bool=true
    for row in malformed:
        rejected=rejected and page.call("project_reward_rows_d3a",[row]).is_empty() and page.call("project_kill_d3c",[row]).is_empty()
    var held: bool=not page.call("open_result_d3",{}) and not page.call("open_result_pve_d3b",{}) and not page.call("open_result_rewards_d3a",{},{}) and not page.call("open_kill_d3c") and not page.call("open_box_logic_d3c1")
    page.free()
    if not ck(rejected,"TYPE_QUANTITY_CURRENCY_FENCE"):return
    if not ck(held,"NATIVE_BINDING_HELD"):return
    if not ck(bridge.call("read_i","WRONG").get("reason")=="IDENTITY","IDENTITY_FENCE"):return
    var view: Dictionary=bridge.call("read_i",data["key"])
    if not view.get("ok",false):print("93D7I_VIEW_FAILURE "+JSON.stringify(view))
    if not ck(view.get("ok",false) and view.get("generation")==288 and view.get("token")==data["token"] and view.get("receipt_sha256")==data["receipt_sha256"],"V288_RECEIPT"):return
    if not ck(same(view["normal"],{"rows":[{"id":8001,"text":"x4","icon":"Res/Items/MiniItems/8001.png","color":"purple"}],"overflow":0}),"GOLD_KEY_ROW"):return
    if not ck(same(view["last_hit"],{"rows":[{"id":655101001,"name":"[航]辽宁号核心","icon":"Res/Cards/head/155101001.png","color":"orange","quantity":"x2","x":300}],"overflow":0,"total":1}),"LIAONING_CORE_ROW"):return
    if not ck(view["box_hit_only"]["ok"] and view["box_hit_only"]["hit_index"]==0 and view["box_hit_only"]["rows"].size()==1 and view["box_hit_only"]["rows"][0]["quantity"]==3,"PAID_BOX_ONLY"):return
    if not ck(same(view["display_metadata"],data["paid"]) and view["display_metadata"]["655101001"]["mark"]=="Res/UIPlay/item-soul.png","ORIGINAL_MARK_METADATA"):return
    if not ck(view["required_textures"].has("Res/UIPlay/item-soul.png") and view["required_textures"].has("Res/Items/MiniItems/8001.png"),"PAID_TEXTURES_LOAD"):return
    if not ck(same(view["account_view"],data["account"]),"ACCOUNT_LEVEL_EXP_BALANCE"):return
    if not ck(view["blockers"].size()==6 and not view["live_page_binding_allowed"] and not view["box_visual_ready"],"REMAINING_FENCES"):return
    if not ck(view["skip_settling"] and view["skip_popup_grants"] and not view["published"] and not view["settlement_authorized"] and view["event_intents"].is_empty(),"NO_SECOND_GRANT"):return
    var detached: Dictionary=view.duplicate(true);detached["account_view"]["money"]=0
    if not ck(not same(detached,view) and same(view,bridge.call("read_i",data["key"])),"REOPEN_DETACHED"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8I_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS"):return
    f.store_string(JSON.stringify(view));f.close();print("93D7I_PASS checks="+str(count));quit(0)
