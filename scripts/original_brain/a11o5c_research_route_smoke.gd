extends SceneTree
const ResearchRouteScript=preload("res://scripts/original_brain/original_research_route_contract_stage85c.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5C_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5C_CHECK_PASS "+tag); return true
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var p: RefCounted=ResearchRouteScript.new()
    if not check(p.load_source(),"SOURCE_LOAD"): return
    var visible: int=0; var hidden: int=0; var assistants: int=0; var count: int=0; var mats: int=0; var max_chain: int=0; var equip_mats: int=0
    for key in p.recipes:
        var id: int=int(key); var s: Dictionary=p.inspect_recipe(id); var row: Dictionary=p.recipes[key]
        if not s.get("ok",false) or s.get("transaction_authorized",true) or s["visible_ids"]!=[id] or int(s["recipe"]["target_id"])!=id:
            check(false,"RECIPE_"+key); return
        count+=1; max_chain=maxi(max_chain,s["chain"].size())
        if int(row["show"])==1:
            visible+=1
            if not p.open_from_list(id).get("ok",false): check(false,"LIST_"+key); return
        else:
            hidden+=1
            if p.open_from_list(id).get("ok",false): check(false,"HIDDEN_LIST_"+key); return
        if str(row["config"]["element_type"]) in ["xb","yb","tb"]: assistants+=1
        for m in row["materials"]:
            mats+=1
            if int(m["type"])==1:
                equip_mats+=1
                var step: Dictionary=p.material_tap(s,int(m["position"]),0,true)
                if step.get("action","")!="DESCEND_RECIPE" or int(step["session"]["current_id"])!=int(m["item_id"]): check(false,"DESCEND_"+key); return
            elif int(m["type"])==2 and p.material_tap(s,int(m["position"]),0,false).get("action","")!="ITEM_DETAIL": check(false,"ITEM_"+key); return
    if not check(count==852 and visible==48 and hidden==804 and assistants==180,"ALL_RECIPE_ROUTES_AND_LIST_FENCE"): return
    if not check(mats==1788 and max_chain==30 and equip_mats>0,"ALL_MATERIAL_EDGES_AND_CHAIN_MAX"): return
    var create_count: int=0; var targets: Dictionary={}; var mismatches: int=0; var hidden_targets: Dictionary={}; var plunder: int=0; var plain: int=0; var fb: int=0
    for key in p.catalog:
        var id: int=int(key); var entries: Array=p.links(id)
        for i in range(entries.size()):
            var token: String=entries[i]["token"]
            var route: Dictionary=p.open_from_link(id,i)
            if token.begins_with("CREATE_"):
                if not route.get("ok",false): check(false,"CREATE_"+key); return
                create_count+=1; var dest: int=int(route["target_id"]); targets[dest]=true
                if id!=dest: mismatches+=1
                if int(route["recipe"]["show"])==0: hidden_targets[dest]=true
            else:
                if route.get("ok",false): check(false,"OTHER_"+key); return
                if token=="PLUNDER": plunder+=1
                elif token.begins_with("FB_"): fb+=1
                elif token.is_empty(): plain+=1
    if not check(create_count==678 and targets.size()==672 and hidden_targets.size()==624 and mismatches==6,"ALL_CREATE_LINKS_EXACT_TARGET"): return
    if not check(plunder==180 and plain==1248 and fb==145,"OTHER_LINKS_NOT_DISPATCHED"): return
    var s: Dictionary=p.open_from_link(251111401,0)
    if not check(s.get("ok",false) and s["chain"]==[251111401,251111301,251111201,251111101,251111001,241111301,241111201,241111101,241111001,231111201,231111101,231111001,221111101,221111001] and s["visible_ids"]==[251111401],"ORANGE_FAMILY_AND_INITIAL_ONE_CELL"): return
    if not check(not p.select_visible(s,2).get("ok",false) and not p.material_tap(s,1,0,false).get("ok",false),"UNREVEALED_AND_UNKNOWN_FENCES"): return
    var tap: Dictionary=p.material_tap(s,1,0,true); var down: Dictionary=tap.get("session",{})
    if not check(down.get("index")==2 and down.get("visible_ids")==[251111401,251111301] and p.material_tap(s,1,2,true).get("action")=="SELECT_EQUIPMENT_MATERIAL","MISSING_VS_ENOUGH_MATERIAL"): return
    if not check(p.next_index_preview(down,0,true).get("next_index")==2 and p.next_index_preview(down,1,true).get("next_index")==1 and p.select_visible(down,1)==s,"NEXT_INDEX_AND_TRUNCATED_PREFIX"): return
    var forged: Dictionary=down.duplicate(true); forged["transaction_authorized"]=true
    if not check(not p.material_tap(forged,1,0,true).get("ok",false) and not p.open_from_list(-1).get("ok",false) and not p.open_from_link(221111001,99).get("ok",false),"FORGED_AND_UNKNOWN_FENCE"): return
    var assistant: Dictionary=p.inspect_recipe(257100901)
    if not check(assistant.get("ok",false) and assistant["chain"].size()==30 and not p.open_from_link(237100001,0).get("ok",false) and p.open_from_link(227000001,0).get("target_id")==226552001,"ASSISTANT_MAP_NOT_ACQUISITION"): return
    print("A11O5C_RESEARCH_ROUTE_SMOKE_PASS checks=11 recipes=852 master_blocked=14")
    quit(0)
