extends RefCounted
const OwnerI=preload("res://scripts/original_brain/original_battle_result_owner_preflight_stage93d7h.gd")
const PageI=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd")
const CatalogI=preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
func read_i(key: String) -> Dictionary:
    if OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return {"ok":false,"reason":"READ_SCOPE"}
    var owner: RefCounted=OwnerI.new();var v: Dictionary=owner.call("read_h",key)
    if not v.get("ok",false): return {"ok":false,"reason":v.get("reason","RECEIPT")}
    var page: Control=PageI.new();var cat: RefCounted=CatalogI.new()
    if not page.call("bind_reward_catalog_t8i") or not cat.call("load_catalog_i"):
        page.free();return {"ok":false,"reason":"CATALOG"}
    var normal: Dictionary=page.call("project_reward_rows_d3a",v["normal"]);var kill: Dictionary=page.call("project_kill_d3c",v["last_hit"]);var box: Dictionary=page.call("project_box_d3c1",v["box_hit_only"])
    var metadata: Dictionary={};var paths: Array=[]
    for rows in [v["normal"],v["last_hit"],v["box_hit_only"]]:
        for item in rows:
            var cfg: Dictionary=cat.call("lookup_i",item["m_item_id"])
            if cfg.is_empty(): page.free();return {"ok":false,"reason":"ITEM"}
            metadata[str(int(item["m_item_id"]))]=cfg
            for path in [cfg["icon"],cfg["mark"],cfg["mark_bg"],"Res/UIPlay/bj-"+str(cfg["color"])+".png","Res/UIIcon/iconKuang/prop-"+str(cfg["color"])+".png"]:
                if not str(path).is_empty() and not paths.has(path): paths.append(path)
    var missing: Array=[]
    for path in paths:
        var tex_path: String="res://legacy_res/"+str(path).trim_prefix("Res/")
        if not ResourceLoader.exists(tex_path,"Texture2D") or not ResourceLoader.load(tex_path,"Texture2D") is Texture2D: missing.append(path)
    page.free()
    var account: Dictionary=cat.call("account_i",v)
    if normal.is_empty() or kill.is_empty() or not box.get("ok",false) or account.is_empty() or not missing.is_empty(): return {"ok":false,"reason":"PROJECTION_OR_ASSET","missing":missing}
    var blockers: Array=v["blockers"].duplicate();blockers.erase("NORMAL_ITEM_CATALOG_HELD");blockers.erase("LAST_HIT_ITEM_CATALOG_HELD")
    return {"ok":true,"generation":v["generation"],"token":v["token"],"receipt_sha256":v["receipt_sha256"],"normal":normal,"last_hit":kill,"box_hit_only":box,"display_metadata":metadata,"account_view":account,"required_textures":paths,"blockers":blockers,"skip_settling":true,"skip_popup_grants":true,"published":false,"settlement_authorized":false,"live_page_binding_allowed":false,"box_visual_ready":false,"event_intents":[]}
