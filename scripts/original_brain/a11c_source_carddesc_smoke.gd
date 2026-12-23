extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11C_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11C_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func blank(y: int,m: int) -> Dictionary:
    return {"year":y,"month":m,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}
func claim(port: RefCounted,s: Dictionary,day: int) -> Dictionary:
    s=s.duplicate(true)
    s["signed_in"]=false
    var row: Dictionary=port.call("_source_row",int(s["month"]),int(s["step"])+1)
    if row.is_empty(): return {}
    var cid: int=int(row["item_id"])
    var typ: int=int(row["runtime_type"])
    var qty: int=int(row["local_quantity"])
    var n: Dictionary=s.duplicate(true)
    n["step"]=int(n["step"])+1
    n["signed_in"]=true
    n["last_claim_day"]=day
    if typ==3: n["money"]=int(n["money"])+qty
    elif typ==4: n["gold"]=int(n["gold"])+qty
    else: n["items"][str(cid)]=int(n["items"].get(str(cid),0))+qty
    var p: Dictionary=port.call("prepare",s,n,cid,typ,qty,day)
    return p.get("state",{}) if p.get("ok",false) else {}
func profile(level: int) -> Dictionary:
    return {"m_name":"A11C验收","m_level":level,"m_exp":32,"m_money":12345,"m_gold":678,"m_energy":100,"m_total_gold_charged":5000,"m_num_card_slots":144,"m_icon":0}

func tap(page: Control,iid: int) -> void:
    var cell: Node=page.find_child("CardInstance_"+str(iid),true,false)
    if is_instance_valid(cell): cell.find_child("idSprite",true,false).pressed.emit()

const IdentityPath = "res://legacy_ui/original_brain/A11C_CARDDESC_SOURCE_IDENTITY.json"

func bound(view: Control,fx_idx: int,key: String,expected: String) -> bool:
    var fx: Array=view.get("_fx_nodes")
    if fx.size()!=2: return false
    var node: Node=fx[fx_idx].call("_original_node",key)
    var lbl: Label=node.find_child("A7J_LuaBound_"+key,false,false) as Label if is_instance_valid(node) else null
    return is_instance_valid(lbl) and lbl.text==expected and view.get("info_source_bindings").get(key,{}).get("bound",false)

func capture(name_value: String) -> bool:
    var dir: String=OS.get_environment("JN_A11C_CAPTURE_DIR")
    if dir.is_empty(): return true
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(name_value+".png"))!=OK: return false
    print("A11C_SCREENSHOT_CAPTURED "+name_value)
    return true

func _run() -> void:
    var contract: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(IdentityPath))
    var records: Dictionary=contract["records"]
    var langs: Dictionary=contract["languages"]
    if not check(records.size()==12 and langs.size()==24 and contract["buff_text"].size()==43 and langs["UI_CARDDESC_10"]=="血量  ","SOURCE_CONTRACT"): return
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,1)
    for month in range(1,13):
        if month>1: s=port.call("preserve_on_rollover",blank(2026,month),s)
        for day in range(1,4):
            s=claim(port,s,day)
            if s.is_empty(): break
        if s.is_empty(): break
    if not check(not s.is_empty(),"TWELVE_MONTH_SOURCE_RECEIPTS"): return
    var owner: RefCounted=Assets.new()
    var a: int=owner.call("local_card_id",2026,11,3)
    var claims: Dictionary=port.call("_journal",s)["claims"]
    var patch: Dictionary=CardState.new().call("prepare",s,claims,"level-a",a,"LEVEL_EXP",{"level":5,"exp":123})
    if not check(patch.get("ok",false),"LEVEL_FIXTURE"): return
    s=patch["state"]
    var snap: Dictionary={"ok":true,"exists":true,"state":s}
    var frozen: Dictionary=snap.duplicate(true)
    if not check(owner.call("load_receipt_snapshot",snap).get("cards")==12,"OWNER_LOAD"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idJianJi")
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_CardTabs_A10X","FORMAL_ENTRY"): return
    page.call("bind_snapshot",snap)
    tap(page,a)
    if not check(page.get("_owned_detail")==null,"NORMAL_ROUTE_BLOCKED"): return
    page.call("bind_source_detail_fixture",snap,profile(5))
    tap(page,a)
    if not check(page.get("_owned_detail")==null and page.get("_last_route").get("reason")=="FIXTURE_SOURCE_GATE_BLOCKED","SOURCE_LEVEL_FIVE_BLOCKED"): return
    page.call("bind_source_detail_fixture",snap,profile(6))
    var visited: Dictionary={}
    var all_good: bool=true
    var all_return: bool=true
    var all_fences: bool=true
    var all_portraits: bool=true
    var all_text: bool=true
    var all_story: bool=true
    var all_assets: bool=true
    var all_talent: bool=true
    var all_cv: bool=true
    for iid in owner.call("card_ids"):
        var d: Dictionary=owner.call("owned_detail",iid)
        var cid: String=str(int(d["card_id"]))
        var rec: Dictionary=records[cid]
        tap(page,int(iid))
        await process_frame
        var view: Control=page.get("_owned_detail")
        if not is_instance_valid(view) or not view.has_method("identity_report"):
            push_error("A11C_CHECK_FAIL OPEN_CARD "+cid)
            quit(2)
            return
        visited[cid]=true
        for frame in range(6): await process_frame
        var vrec: Dictionary=view.call("identity_report")
        all_good=all_good and vrec==rec and view.get_meta("a11b_instance_id")==iid and page.get("_last_route").get("reason")=="SOURCE_DETAIL_FIXTURE_ONLY"
        var art: Control=view.get("card_root_node")
        var pic: TextureRect=art.get_node_or_null("OriginalTexture") as TextureRect if is_instance_valid(art) else null
        all_portraits=all_portraits and view.get("native_art_loaded") and is_instance_valid(pic) and pic.texture!=null and pic.texture.resource_path=="res://legacy_res/"+str(rec["portrait"]).trim_prefix("Res/")
        var img: Dictionary=rec["image_lib_record"]
        all_text=all_text and bound(view,0,"idTujian_zi_A_01",rec["name"]) and bound(view,0,"idTujian_zi_A_02",img["class"]) and bound(view,0,"idTujian_zi_A_03",rec["profession_text"]) and bound(view,0,"idTujian_zi_A_04",img["countries"])
        var attrs: Dictionary=d["attributes"]
        all_text=all_text and bound(view,1,"idLV","Lv."+str(int(d["level"]))) and bound(view,1,"idTujian_zi_A_07",langs["UI_CARDDESC_10"]+str(int(attrs["hp"]))) and bound(view,1,"idTujian_zi_A_08",langs["UI_CARDDESC_11"]+str(int(attrs["att"]))) and bound(view,1,"idTujian_zi_A_09",langs["UI_CARDDESC_12"]+str(int(attrs["def"])))
        all_story=all_story and bound(view,1,"idTujian_zi_A_22",rec["card_story"]["c_from"]) and bound(view,1,"idTujian_zi_A_23",rec["card_story"]["c_story"])
        var asset_info: Dictionary=view.get("info_asset_bindings")
        all_assets=all_assets and asset_info.get("idTujian_pinzhi_A",{}).get("bound",false) and asset_info.get("idTujian_pinzhi_A",{}).get("asset")==rec["quality"]
        if not str(rec["signature"]).is_empty(): all_assets=all_assets and asset_info.get("idTujian_qianming",{}).get("bound",false) and asset_info.get("idTujian_qianming",{}).get("asset")==rec["signature"]
        else: all_assets=all_assets and not asset_info.has("idTujian_qianming")
        var talent: Dictionary=rec["talent"]
        var rule: Dictionary=d["desc"]["slotList"]
        all_talent=all_talent and bound(view,1,"idTujian_zi_A_06",contract["buff_text"][talent["type"]]+str(int(floor(float(talent["val"])*100.0)))+"%") and bound(view,1,"idTujian_zi_A_05",contract["buff_text"][rule["type"]]+str(int(floor(float(rule["val"])*100.0)))+"%(0/"+str(d["slots"].size())+")")
        all_cv=all_cv and view.get_meta("a11c_cv").get("zh")==langs["UI_CARDDESC_19"]+img["zhongyin"] and view.get_meta("a11c_cv").get("jp")==langs["UI_CARDDESC_20"]+img["riyin"]
        var tab: Button=view.get("native_nodes")["idPage2"].get_node("NativeButtonInput") as Button
        view.call("next_by_original_swipe",1)
        all_fences=all_fences and tab.disabled and view.get("current_page")==1 and view.get("_a8c_binding")==null and not view.has_meta("a10n_card_preview") and not view.get("info_source_bindings").has("idTujian_zi_A_24")
        print("A11C_CARD_SOURCE "+JSON.stringify({"card_id":cid,"name":rec["name"],"profession":rec["profession_text"],"portrait":rec["portrait"],"unresolved":view.get("info_unresolved")}))
        if not OS.get_environment("JN_A11C_CAPTURE_DIR").is_empty() and cid in ["151101005","153301001","156502004","156501001"]:
            await create_timer(2.0).timeout
            if not capture("Owned_"+cid):
                push_error("A11C_CHECK_FAIL CAPTURE "+cid); quit(2); return
            if cid=="151101005":
                var scroll: ScrollContainer=view.get("detail_scroll")
                scroll.scroll_vertical=int(scroll.get_v_scroll_bar().max_value)
                await process_frame
                await process_frame
                if not capture("Owned_"+cid+"_story_scroll"):
                    push_error("A11C_CHECK_FAIL STORY_CAPTURE"); quit(2); return
        var close_input: Button=view.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
        close_input.pressed.emit()
        await process_frame
        all_return=all_return and page.get("_owned_detail")==null and page.get_node("UICardTabs").visible
    if not check(visited.size()==12 and all_good,"TWELVE_FORMAL_INSTANCE_ROUTES"): return
    if not check(all_portraits,"TWELVE_ACTUAL_PORTRAITS"): return
    if not check(all_text,"SOURCE_IDENTITY_AND_INSTANCE_TEXT"): return
    if not check(all_story,"SOURCE_STORY_BOTH_FIELDS"): return
    if not check(all_assets,"QUALITY_AND_SIGNATURE_BINDINGS"): return
    if not check(all_talent,"SOURCE_TALENT_AND_EMPTY_COMPOSE"): return
    if not check(all_cv,"SOURCE_CV_TEXT_PROJECTION"): return
    if not check(all_fences,"NO_LEGACY_GM_OR_RELATION_OR_EQUIPMENT_TAB"): return
    if not check(all_return,"RETURN_TO_SAME_LIST_ALL_TWELVE"): return
    var state_projection: Dictionary=port.call("card_state_projection",s)
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",s,state_projection,"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(gain.get("ok",false),"GEAR_RESPONSE_FIXTURE"): return
    var equipped: Dictionary=gear.call("prepare",gain["state"],state_projection,"equip0","EQUIP",{"card":a,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(equipped.get("ok",false),"GEAR_EQUIP_FIXTURE"): return
    var gear_snap: Dictionary={"ok":true,"exists":true,"state":equipped["state"]}
    owner.call("load_receipt_snapshot",gear_snap)
    var gd: Dictionary=owner.call("owned_detail",a)
    page.call("bind_source_detail_fixture",gear_snap,profile(6))
    tap(page,a)
    await process_frame
    var gear_view: Control=page.get("_owned_detail")
    if not check(is_instance_valid(gear_view) and gd.get("equipped_count")==1 and bound(gear_view,1,"idTujian_zi_A_07",langs["UI_CARDDESC_10"]+str(int(gd["attributes"]["hp"]))) and bound(gear_view,1,"idTujian_zi_A_05","破甲专精+5%(1/6)"),"EQUIPPED_DETAIL_COMPOSE_AND_ATTRIBUTES"): return
    for frame in range(6): await process_frame
    if not check(gear_view.get("native_nodes")["idPage2"].get_node("NativeButtonInput").disabled,"EQUIPMENT_PAGE_STILL_BLOCKED"): return
    page.call("refresh_real")
    if not check(page.get("_fixture_profile").is_empty() and not page.get("_source_detail_fixture") and page.get("_owned_detail")==null and snap==frozen and page.call("report").get("master_blocked")==14,"REAL_REFRESH_CLEARS_FIXTURE"): return
    owner.call("close")
    page.find_child("idClose",true,false).pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11C_SOURCE_CARDDESC_SMOKE_PASS checks=%d configs=12 master_blocked=14"%checks)
    quit(0)
