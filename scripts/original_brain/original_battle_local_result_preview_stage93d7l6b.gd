extends RefCounted
# Explicit detached preview only. Do not use the paid path or mutate the report/runtime.
# Original UIResult uses GForm/GCard after settling; this preview has no such authority.
const ASSETS=["Res/UIFight/Result/fight_bg.jpg","Res/UIFight/Result/halo.png","Res/UIFight/Result/lose.png","Res/UIFight/Result/victory.png","Res/UIFight/Result/textback-nor.png","Res/UIFight/Result/textback-dis.png","Res/UIFight/Result/star-dis.png","Res/UIFight/Result/star-nor.png","Res/UIFight/Result/text-jianjixiaohao.png","Res/UIFight/Result/text-huodedaoju.png","Res/UIProgress/blood-k.png","Res/UIProgress/blood-progress.png","Res/UIPlay/110x110card.png","Res/UIPlay/btn-1-nor.png","Res/UIPlay/btn-1-sel.png","Res/UIFont/victory.png","Res/UIFont/lose.png"]
func scope_l6b(page: Control) -> bool:
    if OS.get_environment("JN_O13_T8L6B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or OS.get_environment("JN_O13_T8K4_WRITE")!="0" or not OS.get_environment("JN_O9D_CUTPOINT").is_empty():return false
    if not is_instance_valid(page) or not page.is_inside_tree() or page.is_queued_for_deletion() or page.name!="UIFight" or page.get_meta("result_entry_route_k7","")!="REPORT_PREVIEW" or page.has_meta("t8j_receipt_only"):return false
    var owner: Node=page.get_parent()
    if not owner.has_method("_result_entry_available_k7") or owner.get("_a5_ui_account")!=null or owner.get("_fight_result_owner_k7")!=page or owner.get("native_page_layer")!=page:return false
    return page.get("_kind")=="PVC" and page.get("_catalog_t8i")==null and page.get("_paid_view_t8j").is_empty() and not is_instance_valid(page.get("_result_panel_d3")) and not page.get("_drop_ready_d2") and page.get("_drop_active_d2").is_empty() and page.get("_phase_b")=="COMPLETE" and not page.get("_clock_on") and not page.is_processing()
func prepare_l6b(page: Control) -> Dictionary:
    if not scope_l6b(page):return {}
    var snap: Dictionary=page.call("snapshot")
    if snap.get("phase","")!="PLAYBACK_COMPLETE" or snap.get("settlement_authorized",true):return {}
    var report: Dictionary=page.get("_drop_report_d2")
    var r: Dictionary=report.get("m_result",{})
    if int(r.get("m_type",0)) not in [1,2] or report.get("m_drops",[])!=[{"m_type":3}]:return {}
    for k in r:
        if k not in ["m_type","m_money","m_exp","m_gold","m_star","m_level_up"] or (k!="m_type" and r[k]!=0):return {}
    var hp: Dictionary={};var fighters: Dictionary={};var ally: Array=[]
    for f in report.get("m_fighters",[]):
        var pos: int=int(f["m_pos"])
        if pos<0 or pos>=12 or fighters.has(str(pos)) or int(f["m_type"])!=1 or int(f["m_hp_max"])<=0 or int(f["m_hp"])<=0 or int(f["m_hp"])>int(f["m_hp_max"]):return {}
        fighters[str(pos)]=f;hp[str(pos)]=int(f["m_hp"])
        if pos<6:ally.append(pos)
    # Only the present one-ally fixture scope is admitted; no invented formation leadership.
    if ally.size()!=1 or fighters.size()!=2:return {}
    var action_count: int=0
    for rd in report.get("m_rounds",[]):
        for a in rd:
            var caster: String=str(int(a["m_fighter_pos"]));var d: Dictionary=a["m_action_data"]
            if int(a["m_action_type"])!=2 or not fighters.has(caster) or hp[caster]<=0 or d.get("m_effects",[]).size()!=1 or not d.get("m_triggers",[]).is_empty():return {}
            var e: Dictionary=d["m_effects"][0];var target: String=str(int(e["m_defender_pos"]));var damage: int=int(e["m_hp_hurt"])
            if not fighters.has(target) or (int(caster)<6)==(int(target)<6) or damage<=0 or damage>hp[target]:return {}
            hp[target]-=damage
            if int(e["m_type"])!=(2 if hp[target]==0 else 1):return {}
            action_count+=1
    var pos_key: String=str(ally[0]);var enemy_alive: bool=false
    for k in hp:
        if int(k)>=6 and hp[k]>0:enemy_alive=true
    var win: bool=int(r["m_type"])==1
    if action_count==0 or (win and (enemy_alive or hp[pos_key]<=0)) or (not win and (not enemy_alive or hp[pos_key]!=0)):return {}
    var runtime: Dictionary=page.call("_runtime");var actual: Dictionary={}
    for row in runtime["fighter"]["fighters"]:
        var f: Dictionary=row["data"];var key: String=str(int(f["m_pos"]))
        if not fighters.has(key) or actual.has(key) or int(f["m_card_id"])!=int(fighters[key]["m_card_id"]) or int(f["m_hp_max"])!=int(fighters[key]["m_hp_max"]):return {}
        actual[key]=int(f["m_hp"])
    if actual!=hp or report.get("m_fighters_hp",[]).size()!=1:return {}
    var end_hp: Dictionary=report["m_fighters_hp"][0]
    if int(end_hp["fPos"])!=ally[0] or int(end_hp["fHP"])!=hp[pos_key]:return {}
    var data: Dictionary=page.call("project_result_d3",report,"PVC")
    if data.is_empty() or data["m_attacker_win"]!=win or data["m_cardsXueLiang"].size()!=1 or int(data["m_cardsXueLiang"][0].get("m_resultHP",-1))!=hp[pos_key]:return {}
    for bucket in data["m_drop_items"]:
        if not data["m_drop_items"][bucket].is_empty():return {}
    var leader: Dictionary=fighters[pos_key];var state: int=int(leader["m_poState"])
    var visuals: Dictionary=page.get("_visuals");var cfg: Dictionary=visuals["Cards"].get(str(int(leader["m_card_id"])),{})
    if cfg.is_empty() or state not in [1,2,3]:return {}
    var icon: String=str(cfg["c_icon"]);var portrait: String="Res/Cards/Alats/"+icon+"_"+str(state-1)+".png"
    var paths: Array=ASSETS.duplicate();paths.append(portrait);paths.append("Res/Cards/head/"+icon+".png")
    for path in paths:
        if not ResourceLoader.exists("res://legacy_res/"+str(path).trim_prefix("Res/")) or page.call("_texture",path)==null:return {}
    if page.call("kill_atlas_d3c")==null:return {}
    return {"data":data,"portrait":portrait,"leader_pos":ally[0],"leader_card_id":int(leader["m_card_id"]),"portrait_state":state,"portrait_source":"INITIAL_REPORT_STATE_ONLY","final_hp":hp,"settlement_authorized":false}
func open_l6b(page: Control) -> Dictionary:
    var p: Dictionary=prepare_l6b(page)
    if p.is_empty():return {}
    if not page.call("render_result_shell_t8j",p["data"],p["portrait"],false):return {}
    return p
