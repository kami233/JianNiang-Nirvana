extends "res://scripts/original_brain/original_expedition_refresh_reward_stage39.gd"
# A9Z: explicit decoded reward staging, NOT the real inventory owner.
# A9Y shares the currency/item ledger and queued expedition reward batches.
const Z_BUFF=preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
var _z_config: Dictionary={}
var _z_assets: Dictionary={}
var _z_seen: Dictionary={}
var _z_trace: Array=[]
var _z_card_cap: int=0
var _z_fabao_cap: int=0
var _z_book: bool=false
var _z_buff: RefCounted=Z_BUFF.new()

func open_reward_fixture(_r: RefCounted,_o: RefCounted,_m: int,_g: int,_a: Dictionary,_y: int,_i: Dictionary,_n: String) -> bool:
    return false

func open_asset_fixture(record: RefCounted,owner: RefCounted,money: int,gold: int,activity: Dictionary,yzb: int,items: Dictionary,next_types: String,energy: int,reputation: int,card_cap: int,fabao_cap: int,book: bool) -> bool:
    if _active or not _uint(energy,255) or not _uint(reputation) or card_cap<0 or fabao_cap<0: return false
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9Z_GENERIC_REWARD_ASSET_SOURCE_CONTRACT.json"))
    if not (c is Dictionary) or c.get("stage")!="A9Z" or c.get("source_sha",{}).size()!=114: return false
    if not super.open_reward_fixture(record,owner,money,gold,activity,yzb,items,next_types): return false
    _z_config=c
    _z_assets={"cards":{},"fabaos":{},"chips":{},"recipes":[],"energy":energy,"reputation":reputation}
    _z_seen.clear()
    _z_trace.clear()
    _z_card_cap=card_cap
    _z_fabao_cap=fabao_cap
    _z_book=book
    return true

func _z_safe() -> bool:
    return _guild_tx_safe() and not _z_config.is_empty() and _guild_pending.is_empty() and _y_pending.is_empty() and _x_pending.is_empty() and not _x_failed

func _z_owner_has(kind: int,inst: int) -> bool:
    # Read-only: lookup_fabao would supplement host/slot on shared equipped rows.
    for card in _owner.get("_cards"):
        if kind==0 and int(card.get("m_card_inst_id",-1))==inst: return true
        if kind==1:
            for slot in card["m_slots"]:
                if int(slot["m_fabao"].get("m_fabao_inst_id",-1))==inst: return true
    if kind==1:
        for fb in _owner.get("_bag"):
            if int(fb.get("m_fabao_inst_id",-1))==inst: return true
    return false

func _z_book_intent(t: Array,kind: String,id: int) -> void:
    var idx: int=int(_z_config["book_index"][kind].get(str(id),0))
    if _z_book and idx>0: t.append(["SetBookStateIntent",kind,idx,1])

func _z_item(id: int,qty: int,chip: bool) -> Dictionary:
    var cfg: Dictionary=_z_config["items"][str(id)]
    var d: Dictionary={"m_item_id":id,"m_quantity":qty,"name":cfg["name"],"desc":cfg["c_desc"],"icon":cfg["c_icon"],"color":cfg["color"],"c_item_type":int(cfg["c_item_type"])}
    if chip:
        var fallback: Dictionary={"target_item_id":1,"substitute_item_id":1,"min_require":1,"money":1,"quantity":1}
        d.merge(_z_config["chips"].get(str(id),fallback),true)
    return d

func _z_plan(rows: Array,reason: String) -> Dictionary:
    # Safety fence: validate and compute the entire batch on a private copy.
    # Source pairs() loop itself is NOT atomic; this is not claimed as Lua behavior.
    if rows.size()>65535 or reason in ["Level3RollCard","ResBuyItemTen"]: return {}
    var s: Dictionary=_z_assets.duplicate(true)
    var items: Dictionary=_y_items.duplicate(true)
    var ledger: Dictionary=_guild_ledger.duplicate(true)
    var t: Array=[]
    if reason!="Decompose": t.append(["PlaySoundIntent","SOUND_CHOUKA"])
    for raw in rows:
        if not (raw is Dictionary): return {}
        var r: Dictionary=raw
        if r.has("m_hit") and r["m_hit"]!=null:
            if not _uint(r["m_hit"]): return {}
            if int(r["m_hit"])==0:
                t.append(["MissedDropSkipped"])
                continue
        if not _uint(r.get("m_type"),3) or not _uint(r.get("m_item_id")): return {}
        var kind: int=int(r["m_type"])
        var id: int=int(r["m_item_id"])
        var key: String=str(id)
        var instance: Variant=r.get("m_item_inst_id")
        var level: Variant=r.get("m_level",r.get("m_item_level",1))
        if level==null: level=r.get("m_item_level",1)
        if level==null: level=1
        if kind==0 or kind==1:
            if not _uint(instance) or int(instance)==0 or not _uint(level,255) or int(level)==0: return {}
            var inst: int=int(instance)
            var lv: int=int(level)
            var bucket: String="cards" if kind==0 else "fabaos"
            if not _z_config[bucket].has(key) or s[bucket].has(inst) or _z_owner_has(kind,inst): return {}
            var d: Dictionary=_z_config[bucket][key].duplicate(true)
            if kind==0:
                # GainItem forwards m_NowHp into CreateCardInfo's m_exp argument,
                # m_NowDamagedState into m_slots. Numeric slots would break FillInfo.
                if r.get("m_NowDamagedState")!=null: return {}
                var exp_value: Variant=r.get("m_NowHp",0)
                if exp_value==null: exp_value=0
                if not _uint(exp_value): return {}
                var hp: Dictionary=_z_buff.call("preview_source_card_hp",id,inst,lv,[],{},null)
                if not hp.get("ok",false): return {}
                d.merge({"m_card_id":id,"m_card_inst_id":inst,"m_level":lv,"m_bt_level":0,"m_exp":int(exp_value),"m_slots":[],"m_nowHp":0,"m_nowDamagedState":0,"att_original":d["att"],"hp_original":d["hp"],"def_original":d["def"]},true)
                for k in ["att","hp","def"]: d[k]=float(d[k])+lv*float(d[k+"_grow"])
                # SCCard.FillInfo: k.mp_original = localinfo.mp.
                # Missing Lua fields are nil (assignment removes the key), not zero.
                var mp_value: Variant=d.get("mp")
                if mp_value!=null:
                    d["mp_original"]=mp_value
                else:
                    d.erase("mp_original")
                d.erase("mp") # FillInfo sets mp_original only
                if int(_owner.call("status")["cards"])+s[bucket].size()>=_z_card_cap: t.append(["CapacityWarningIntent","card"])
                s[bucket][inst]=d
                _z_book_intent(t,"card",id)
                t.append(["Event_CardList_ChangedIntent",inst,d.has("m_NowHp")])
                d["m_NowHp"]=int(hp["source_reward_m_NowHp_preview"])
                t.append(["InitializeRewardHp",inst,d["m_NowHp"]])
            else:
                d.merge({"m_fabao_id":id,"m_fabao_inst_id":inst,"m_level":lv,"m_exp":0,"m_quality_level":0,"m_enchant_exp":0,"m_enchant_level":1 if str(d["element_type"]) in _z_config["special_elements"] else 0,"m_host":-1,"power_original":d["power"]},true)
                d["power"]=int(floor(float(d["power"])+lv*float(d["power_grow"])))
                for n in [1,2,3]:
                    var p: String="enchant_prop_id"+str(n)
                    if d.has(p):
                        d["m_"+p]=int(d[p])
                        d.erase(p)
                if int(_owner.call("status")["bag"])+s[bucket].size()>=_z_fabao_cap: t.append(["CapacityWarningIntent","fabao"])
                s[bucket][inst]=d
                _z_book_intent(t,"fabao",id)
                t.append(["Event_FabaoList_ChangedIntent",inst])
        elif kind==2:
            if id>=1000000000:
                var qty: Variant=r.get("m_quantity")
                if qty==null: qty=instance
                if qty==null: qty=1
                if not _uint(qty): return {}
                var currency: String="energy"
                if id>=1300000000: currency="reputation"
                elif id>=1200000000: currency="money"
                elif id>=1100000000: currency="gold"
                var unit: int=id-int(_z_config["currency_bases"][currency])
                # Integer safety fence: bound product and sum to signed 64-bit safe domain.
                if unit>0 and float(unit)*float(qty)>9007199254740991.0: return {}
                var delta: int=unit*int(qty)
                var target: Dictionary=ledger if currency in ["gold","money"] else s
                if float(target[currency])+float(delta)>9007199254740991.0: return {}
                # GainItem passes reason (even empty string is Lua-truthy) as AddEnergy bLimited.
                if currency=="energy" and int(target[currency])>=100 and delta>0: continue
                if delta!=0 or currency=="reputation":
                    target[currency]+=delta
                    if currency=="energy": target[currency]=mini(255,int(target[currency]))
                    t.append(["Event_"+currency.capitalize()+"_ChangedIntent",delta])
                    if currency=="gold": t.append(["GoldGainMessageIntent",delta,reason])
            else:
                if not _z_config["items"].has(key): return {}
                if instance!=null and not _uint(instance): return {}
                var qty: int=int(instance) if instance!=null else 1
                var typ: int=int(_z_config["items"][key]["c_item_type"])
                if typ!=4 and qty==0: qty=1
                if typ in [4,17]:
                    if s["chips"].has(id): s["chips"][id]["m_quantity"]+=qty
                    else: s["chips"][id]=_z_item(id,qty,typ==4)
                    t.append(["Event_ChipList_ChangedIntent",id,qty])
                    if reason=="ZhaoXianBang": t.append(["ChipGainMessageIntent",id,qty])
                else:
                    if typ in [15,11,7]: t.append(["Event_GainUseItem_ChangedIntent",id,int(items.get(id,0))])
                    if id==int(_z_config["crystal_item"]): t.append(["Event_ItemShouShenLing_ChangedIntent",id,int(items.get(id,0))])
                    items[id]=int(items.get(id,0))+qty
                    t.append(["Event_ItemList_ChangedIntent",id,qty])
        else:
            if not _z_config["recipes"].has(key): return {}
            t.append(["RecipeGainMessageIntent",id,int(_z_config["recipes"][key]["target_item_id"])])
            if not s["recipes"].has(id):
                s["recipes"].append(id)
                t.append(["Event_RecipeList_ChangedIntent",id])
    return {"assets":s,"items":items,"ledger":ledger,"trace":t}

func _z_commit(rows: Array,reason: String,batch_key: String) -> bool:
    if not _z_safe() or batch_key.is_empty() or _z_seen.has(batch_key): return false
    var plan: Dictionary=_z_plan(rows,reason)
    if plan.is_empty(): return false
    _z_assets=plan["assets"]
    _y_items=plan["items"]
    _guild_ledger=plan["ledger"]
    _z_trace.append_array(plan["trace"])
    _z_seen[batch_key]=true
    return true

func project_next_ordinary_batch() -> bool:
    return false # A9Z uses one consumer for all supported routes.

func project_decoded_batch(rows: Array,reason: String,batch_id: String) -> bool:
    if not _y_batches.is_empty() or batch_id.is_empty(): return false
    return _z_commit(rows,reason,"direct:"+batch_id)

func project_next_generic_batch() -> bool:
    if _y_batches.is_empty(): return false
    var batch: Dictionary=_y_batches[0]
    if not _z_commit(batch["rows"],str(batch["reason"]),"expedition:"+str(batch["token"])): return false
    _y_batches.pop_front()
    return true

func asset_snapshot() -> Dictionary:
    return {"reward":reward_snapshot(),"assets":_z_assets.duplicate(true),"trace":_z_trace.duplicate(true),"applied_batch_count":_z_seen.size(),"master_blocked":14,"real_owner_handoff":false,"real_inventory":false,"real_rewards":false}

func close_fixture() -> void:
    _z_config.clear()
    _z_assets.clear()
    _z_seen.clear()
    _z_trace.clear()
    super.close_fixture()
