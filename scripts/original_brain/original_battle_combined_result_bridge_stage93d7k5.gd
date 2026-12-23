extends RefCounted
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const Catalog=preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
func scope_k5() -> bool:
    return OS.get_environment("JN_O13_T8K5_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8K4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8K4_WRITE")=="0" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func read_k5(key: String) -> Dictionary:
    if not scope_k5(): return {"ok":false,"reason":"K5_SCOPE"}
    var store: RefCounted=Store.new()
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not store.call("attach",path) or not store.call("t8k4_scope"): return {"ok":false,"reason":"K5_ATTACH"}
    var f: Dictionary=store.call("t8k4_fixture")
    if f.is_empty() or key!=f["receipt"]["transaction_key"] or key==f["historical_key"]: return {"ok":false,"reason":"K5_IDENTITY"}
    var h: Dictionary=store.call("load_latest")
    if not h.get("ok",false) or h.get("generation")!=288 or h.get("token")==f["historical_v288_token"] or h.get("master_blocked")!=14 or h.get("real_player_bound",true) or h.get("orphans")!=0 or not store.call("_same",h.get("state"),f["expected"]): return {"ok":false,"reason":"K5_HEAD"}
    var tx: Dictionary=h["transactions"].get(key,{})
    var op: Dictionary={"kind":"STAGE93D7K4_PRIVATE_COMBINED_V1","tx_id":key,"base_generation":287,"base_token":f["base_token"],"request":f["request"],"raw_report":f["raw_report"],"receipt":f["receipt"],"event_policy":f["event_policy"]}
    if tx.is_empty() or tx.get("generation")!=288 or tx.get("token")!=h["token"] or not store.call("_same",tx.get("ops"),[op]) or h["transactions"].has(f["historical_key"]) or store.call("_owns"): return {"ok":false,"reason":"K5_TRANSACTION"}
    # load_latest already performed the registered K4 semantic replay, including the typed binding digest.
    var binding: Dictionary=store.call("t8k4_typed_binding",f)
    var rc: Dictionary=tx["ops"][0]["receipt"]
    var data: Dictionary=binding["result"].duplicate(true)
    var cat: RefCounted=Catalog.new()
    if not cat.call("load_catalog_i"): return {"ok":false,"reason":"K5_CATALOG"}
    var cards: Dictionary={}
    for c in h["state"]["cards"]: cards[int(c["m_card_inst_id"])]=c
    var paths: Array=[]
    var leader: String=""
    var hp: Array=[]
    for row in rc["reward_receipt"]["hp_rows"]:
        var card: Dictionary=cards.get(int(row["instance_id"]),{})
        if card.is_empty() or int(card["m_card_id"])!=int(row["card_id"]) or int(card["m_NowHp"])!=int(row["m_resultHP"]) or int(card["m_NowMaxHp"])!=int(row["m_hp_max"]): return {"ok":false,"reason":"K5_HP"}
        var cfg: Dictionary=cat.call("lookup_i",row["card_id"])
        if cfg.is_empty() or int(cfg["type"])!=0: return {"ok":false,"reason":"K5_CARD"}
        var icon: String=cfg["icon"]
        paths.append(icon)
        hp.append({"instance_id":int(row["instance_id"]),"pos":int(row["pos"]),"card_id":int(row["card_id"]),"hp":int(card["m_NowHp"]),"max_hp":int(card["m_NowMaxHp"]),"damage":int(card["m_NowDamagedState"]),"icon":icon})
        if int(row["instance_id"])==int(rc["leader_instance"]):
            var damage: int=int(card["m_NowDamagedState"])
            var suffix: int=1 if damage==2 else (2 if damage==3 else 0)
            leader="Res/Cards/Alats/"+icon.get_file().get_basename()+"_"+str(suffix)+".png"
    if hp.size()!=data["m_cardsXueLiang"].size(): return {"ok":false,"reason":"K5_HP_COUNT"}
    for i in range(hp.size()):
        var row: Dictionary=data["m_cardsXueLiang"][i]
        if int(row["m_card_id"])!=hp[i]["card_id"] or int(row["m_resultHP"])!=hp[i]["hp"] or int(row["m_hp_max"])!=hp[i]["max_hp"]: return {"ok":false,"reason":"K5_HP_PROJECTION"}
    if hp.size()!=2 or leader.is_empty() or leader!=rc["leader_postbattle_path"] or not rc["leader_postbattle_fixture_bound"]: return {"ok":false,"reason":"K5_LEADER"}
    if data["m_fightType"]!="PVE" or not data["m_attacker_win"] or data["m_star"]!=0 or not data["m_drop_items"]["m_boxes"].is_empty() or not rc["reward_receipt"]["box"].is_empty(): return {"ok":false,"reason":"K5_MODE"}
    paths.append(leader)
    # Same display contract as the protected T8I bridge. Keep metadata keyed by item ID.
    var metadata: Dictionary={}
    for rows in [data["m_drop_items"]["m_normaldrops"],data["m_drop_items"]["m_extradrops"]]:
        for item in rows:
            var cfg: Dictionary=cat.call("lookup_i",item["m_item_id"])
            if cfg.is_empty() or int(cfg["type"])!=int(item["m_type"]): return {"ok":false,"reason":"K5_ITEM"}
            metadata[str(int(item["m_item_id"]))]=cfg.duplicate(true)
            for asset in [cfg["icon"],cfg["mark"],cfg["mark_bg"],"Res/UIPlay/bj-"+str(cfg["color"])+".png","Res/UIIcon/iconKuang/prop-"+str(cfg["color"])+".png"]:
                if not str(asset).is_empty() and not paths.has(asset): paths.append(asset)
    # Reuse I's account projection contract, adapting the already validated K4 transaction to its input schema.
    var account: Dictionary=cat.call("account_i",{"ok":true,"scope":"T8H_PERSISTED_PRIVATE_RECEIPT_ONLY","generation":288,"skip_settling":true,"skip_popup_grants":true,"settlement_authorized":false,"account":h["state"],"reward_amounts":{"AddExp":data["m_exp"],"AddMoney":data["m_money"],"AddGold":data["m_gold"],"AddExploit":data["m_exploit"]}})
    if account.is_empty(): return {"ok":false,"reason":"K5_ACCOUNT"}
    return {"ok":true,"generation":288,"token":h["token"],"receipt_sha256":rc["receipt_sha256"],"combined_k5":true,"report_result":data,"leader":leader,"hp":hp,"raw_sha256":rc["reward_receipt"]["raw_sha256"],"account_view":account,"box_hit_only":{},"required_textures":paths,"display_metadata":metadata,"skip_settling":true,"skip_popup_grants":true,"published":false,"settlement_authorized":false,"box_visual_ready":false,"event_intents":[]}
