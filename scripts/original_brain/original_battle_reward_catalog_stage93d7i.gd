extends RefCounted
# Presentation lookup only. Cards/Fabaos read the existing protected A10O catalogs.
const ROOT_I="res://legacy_ui/original_brain/"
var cards_i: Dictionary={}
var equips_i: Dictionary={}
var items_i: Dictionary={}
var levels_i: Dictionary={}
var loaded_i: bool=false
func integer_i(v: Variant) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and absf(float(v))<=9007199254740991.0
func json_i(path: String) -> Dictionary:
    var d: Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT_I+path))
    return d if d is Dictionary else {}
func load_catalog_i() -> bool:
    if loaded_i or OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return false
    cards_i=json_i("a10o_catalog/Cards.json");equips_i=json_i("a10o_catalog/Fabaos.json");items_i=json_i("t8i_reward_catalog/Items.json");levels_i=json_i("t8i_reward_catalog/LevelExp.json")
    loaded_i=cards_i.size()==2461 and equips_i.size()==2106 and items_i.size()==569 and levels_i.size()==199
    return loaded_i
func type_i(id: int) -> int:
    if id<=0: return -1
    if id>=1400000000: return 7
    if id>=1300000000: return 6
    if id>=1200000000: return 3
    if id>=1100000000: return 4
    if id>=1000000000: return 5
    if id>=100000000 and id<200000000: return 0
    if id>=200000000 and id<300000000: return 1
    if id>=100000 or id<10000: return 2
    return -1
func lookup_i(raw: Variant) -> Dictionary:
    if not loaded_i or not integer_i(raw): return {}
    var id: int=int(raw);var typ: int=type_i(id);var key: String=str(id)
    if typ<0: return {}
    var source: Dictionary=cards_i if typ==0 else equips_i if typ==1 else items_i
    if not source.has(key): return {}
    var cfg: Dictionary=source[key]
    var name_s: String=str(cfg["name"]);var color: String=str(cfg["color"]);var icon: String="";var mark: String="";var bg: String="";var mark_anchor: String="";var offset: Array=[];var icon_scale: float=1.0;var subtype: int=-1;var embedded: String=""
    match typ:
        0: icon="Res/Cards/head/"+str(cfg["c_icon"])+".png"
        1: icon="Res/Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png"
        2:
            subtype=int(cfg["c_item_type"])
            var stem: String="Res/Items/MiniItems/"
            if subtype in [14,16]: stem="Res/Fabaos/MiniFabaos/"
            elif subtype in [4,7]: stem="Res/Cards/head/"
            icon=stem+str(cfg["c_icon"])+".png"
            match subtype:
                14: mark="Res/UIPlay/item-recipe.png"
                16:
                    mark="Res/UIPlay/item-scroll.png";bg="Res/UIPlay/item-scroll-back.png";icon_scale=0.7
                4: mark="Res/UIPlay/item-soul.png"
                1: mark="Res/UIPlay/item-jing.png"
                2: mark="Res/UIPlay/item-liang.png"
                7: mark=icon
            if not mark.is_empty():
                mark_anchor="RIGHT_TOP" if subtype in [14,1,2] else "CENTER"
                offset=[-6.5,-8.5] if mark_anchor=="RIGHT_TOP" else [-2,1]
        3,4,5,6,7:
            var base: int=int({3:1200000000,4:1100000000,5:1000000000,6:1300000000,7:1400000000}[typ]);var num: int=id-base
            color="purple"
            icon="Res/UIPlay/big-"+str({3:"money",4:"gold",5:"energy",6:"fame",7:"gxb"}[typ])+".png"
            if typ==3:
                embedded=str(floori(float(num)/10000.0))+"万" if num>=10000 else str(num)
                name_s=embedded+"资源"
            elif typ==4: embedded=str(num);name_s=embedded+"钻石"
            elif typ==5: name_s=str(num)+"燃料"
            elif typ==6: name_s=str(num)+"声望"
            else: name_s="" # Original GetItemName returns empty for type 7.
    return {"id":id,"type":typ,"name":name_s,"color":color,"icon":icon,"subtype":subtype,"mark":mark,"mark_bg":bg,"mark_anchor":mark_anchor,"mark_offset":offset,"icon_scale":icon_scale,"embedded_amount":embedded}
func account_i(v: Dictionary) -> Dictionary:
    if not loaded_i or not v.get("ok",false) or v.get("scope")!="T8H_PERSISTED_PRIVATE_RECEIPT_ONLY" or v.get("generation")!=288 or not v.get("skip_settling",false) or not v.get("skip_popup_grants",false) or v.get("settlement_authorized",true): return {}
    var s: Dictionary=v["account"];var p: Dictionary=s["packet_context"];var res: Dictionary=s["resources"];var r: Dictionary=v["reward_amounts"]
    var lv: int=int(p["m_level"]);var exp: int=int(p["m_exp"])
    if lv<1 or lv>200 or exp<0: return {}
    var threshold: int=int(levels_i.get(str(lv+1),10000000000000))
    if threshold<=0 or exp>=threshold: return {}
    return {"level":lv,"exp":exp,"next_exp":threshold,"percentage":floori(float(exp)*100.0/float(threshold)),"exp_reward":int(r["AddExp"]),"money_reward":int(r["AddMoney"]),"gold_reward":int(r["AddGold"]),"exploit_reward":int(r["AddExploit"]),"money":int(res["m_money"]),"gold":int(res["m_gold"]),"exploit":int(p["m_exploit"]),"energy":int(p["m_energy"]),"pve_points":int(p["m_camp_war_pve_points"]),"pve_restore":int(p["m_camp_war_pve_restore_seconds_left"]),"exp_visible":int(r["AddExp"])>0,"money_visible":int(r["AddMoney"])>0,"gold_visible":int(r["AddGold"])>0,"reputation_visible":false,"exploit_label_certified":false}
