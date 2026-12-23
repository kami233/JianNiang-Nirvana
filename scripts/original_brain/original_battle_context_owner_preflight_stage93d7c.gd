extends RefCounted
# Detached candidate only. No attach/acquire/commit, no event publication.
const T8CStore = preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const T8CShared = preload("res://scripts/original_brain/original_canonical_shared_resource_stage89c.gd")
const PHASES = ["BEGIN","SETTLING","LAST_HIT","BOX_REVEAL_COMPLETE"]
const FIELDS = ["m_energy","m_level","m_exp","m_prestige","m_exploit","m_reputation","m_search_times","m_camp_war_pve_points","m_camp_war_pvp_points","m_camp_war_pve_restore_seconds_left","m_camp_war_pvp_restore_seconds_left","m_ongoing_copy_map_id","m_ongoing_fight_idx","m_level2_ongoing_copy_map_id","m_level2_ongoing_fight_idx"]
const CAPS = ["m_num_card_slots","m_num_fabao_slots"]
const STAR_FIELDS = ["m_copy_map_stars","m_level2_copy_map_stars","m_copy_map_rewards_taken_flags","m_level2_copy_map_rewards_taken_flags","m_country_fight_map_stars"]
func deny_c(reason: String, source_fields: Dictionary={}, events: Array=[]) -> Dictionary:
    return {"ok":false,"reason":reason,"source_fields":source_fields,"events":events,"published":false,"settlement_authorized":false}
func scope_c(state: Dictionary,store: RefCounted) -> bool:
    return OS.get_environment("JN_O13_T8C_EXPLICIT_TEST")=="1" and state.get("scope")=="O9D_EXPLICIT_TEST_ONLY" and state.get("packet_context",{}).get("m_MyId")==123 and store.call("valid_state",state)
func fields_c(state: Dictionary,keys: Array) -> Dictionary:
    var out: Dictionary={}
    for key in keys: out[key]=state["capacity"][key] if key in CAPS else state["packet_context"][key]
    return out.duplicate(true)
func energy_c(ctx: Dictionary,n: int,limited: bool,events: Array) -> void:
    if n==0 or (limited and int(ctx["m_energy"])>=100 and n>0) or (int(ctx["m_energy"])<=0 and n<0): return
    ctx["m_energy"]=mini(255,int(ctx["m_energy"])+n)
    events.append("Event_Energy_Changed")
func finish_c(next: Dictionary,keys: Array,events: Array,store: RefCounted) -> Dictionary:
    var out: Dictionary=fields_c(next,keys)
    if not store.call("valid_state",next): return deny_c("PACKET_OR_STATE_RANGE",out,events)
    return {"ok":true,"state":next,"source_fields":out,"events":events,"published":false,"settlement_authorized":false,"complete_settlement":false}
func context_c(state: Dictionary,op: String,args: Array,config: Dictionary) -> Dictionary:
    var store: RefCounted=T8CStore.new()
    if not scope_c(state,store): return deny_c("SCOPE_OR_STATE")
    var next: Dictionary=state.duplicate(true)
    var ctx: Dictionary=next["packet_context"]
    var events: Array=[]
    if op=="SceneEnergy":
        if args.size()!=3 or not args[0] is String or not store.call("_integer",args[1],0,32767) or not store.call("_integer",args[2],1,256): return deny_c("SCENE_ARGUMENT")
        var rows: Array=config.get("scenes",{}).get(args[0],{}).get(str(int(args[1])),[])
        if int(args[2])>rows.size(): return deny_c("SCENE_CONFIG")
        var amount: Variant=rows[int(args[2])-1].get("energy")
        if not store.call("_integer",amount,0,255): return deny_c("ENERGY_CONFIG")
        energy_c(ctx,-int(amount),false,events)
    elif op in ["StepFBProcess","StepFBExProcess"]:
        if args.size()!=2 or not store.call("_integer",args[0],0,65535) or not store.call("_integer",args[1],0,255): return deny_c("PROGRESS_ARGUMENT")
        var adv: bool=op=="StepFBExProcess"
        var scene: int=int(args[0]);var idx: int=int(args[1]);var rows: Array=config.get("scenes",{}).get("NormalScenes",{}).get(str(scene),[])
        if rows.is_empty() or idx>=rows.size() or (adv and scene<200) or (not adv and scene>=200): return deny_c("PROGRESS_CONFIG")
        var sk: String="m_level2_ongoing_copy_map_id" if adv else "m_ongoing_copy_map_id"
        var ik: String="m_level2_ongoing_fight_idx" if adv else "m_ongoing_fight_idx"
        if int(ctx[sk])==scene and int(ctx[ik])==idx:
            if idx+1>=rows.size(): ctx[sk]=scene+1;ctx[ik]=0
            else: ctx[ik]=idx+1
            events.append("Event_FBExProcess_Changed" if adv else "Event_FBProcess_Changed")
    else:
        if args.is_empty() or not store.call("_integer",args[0],-4294967295,4294967295): return deny_c("DELTA_ARGUMENT")
        if (op=="AddEnergy" and (args.size()>2 or (args.size()==2 and not args[1] is bool))) or (op!="AddEnergy" and args.size()!=1): return deny_c("ARGUMENT_COUNT")
        var n: int=int(args[0])
        match op:
            "AddEnergy": energy_c(ctx,n,args[1] if args.size()==2 else false,events)
            "AddExploit":
                if n!=0: ctx["m_exploit"]=int(ctx["m_exploit"])+n;events.append("Event_Gold_Changed")
            "AddReputation":
                ctx["m_reputation"]=int(ctx["m_reputation"])+n;events.append("Event_Reputation_Changed")
            "AddCampWarPVEPoints","AddCampWarPVPPoints":
                var pve: bool=op=="AddCampWarPVEPoints"
                var key: String="m_camp_war_pve_points" if pve else "m_camp_war_pvp_points"
                var timer: String="m_camp_war_pve_restore_seconds_left" if pve else "m_camp_war_pvp_restore_seconds_left"
                if not (int(ctx[key])>=10 and n>0):
                    ctx[key]=int(ctx[key])+n
                    if n==-1 and int(ctx[key])==(4 if pve else 9): ctx[timer]=1800
                    events.append("Event_PVEPoints_Changed" if pve else "Event_PVPPoints_Changed")
            "AddExp":
                if n<0: return deny_c("EXP_SCOPE")
                var levels: Dictionary=config.get("levels",{})
                ctx["m_exp"]=int(ctx["m_exp"])+n
                var loops: int=0
                while levels.has(str(int(ctx["m_level"])+1)):
                    var row: Dictionary=levels[str(int(ctx["m_level"])+1)]
                    var need: int=int(row["exp_require"])
                    if need<=0: return deny_c("EXP_CONFIG")
                    if int(ctx["m_exp"])<need: break
                    loops+=1
                    if loops>200: return deny_c("EXP_LOOP")
                    ctx["m_exp"]=int(ctx["m_exp"])-need;ctx["m_level"]=int(ctx["m_level"])+1
                    energy_c(ctx,int(row["energy_add"]),false,events)
                    if int(row["prestige_add"])!=0:
                        ctx["m_prestige"]=int(ctx["m_prestige"])+int(row["prestige_add"]);events.append("Event_Prestige_Changed")
                    # Existing Stage89C preserves original capacity anomaly.
                    for domain in ["cards","bag"]:
                        var cap: Dictionary=T8CShared.new().call("capacity_source_preview",next["capacity"],domain,int(row["card_slots_add" if domain=="cards" else "fabao_slots_add"]))
                        if not cap.get("ok",false): return deny_c("CAPACITY_PREVIEW")
                        next["capacity"]=cap["state"]
                    if int(ctx["m_search_times"])<30:
                        ctx["m_search_times"]=mini(30,int(ctx["m_search_times"])+10);events.append("Event_SearchTimes_Changed")
                    events.append("Event_Level_Changed")
                events.append("Event_Exp_Changed")
            _: return deny_c("OWNER_HELD")
    return finish_c(next,FIELDS+CAPS,events,store)
func scene_c(state: Dictionary,kind: String,scene: int,idx: int,n: int,config: Dictionary) -> Dictionary:
    var store: RefCounted=T8CStore.new()
    if not scope_c(state,store): return deny_c("SCOPE_OR_STATE")
    if scene<0 or scene>32767 or idx<0 or idx>255: return deny_c("SCENE_RANGE")
    var next: Dictionary=state.duplicate(true);var ctx: Dictionary=next["packet_context"]
    var tables: Dictionary=config.get("scenes",{});var cfg: String=""
    for key in ["NormalScenes","countryScene","ActivityScenes","RestrictScene","MaintainScene"]:
        if tables.get(key,{}).has(str(scene)): cfg=key;break
    if cfg.is_empty(): return deny_c("SCENE_CONFIG")
    var special: bool=scene in [10001,10002,20001]
    var wire: int=idx-1 if special else idx
    if wire<0 or wire>=tables[cfg][str(scene)].size(): return deny_c("SCENE_INDEX")
    if kind=="star":
        if n<0 or n>3: return deny_c("STAR_RANGE")
        if cfg=="NormalScenes":
            var start: int=200 if scene>=200 else 0;var index: int=idx
            for x in range(start,scene): index+=tables[cfg][str(x)].size()
            var arr: Array=ctx["m_level2_copy_map_stars" if start==200 else "m_copy_map_stars"]
            var byte_idx: int=index>>2;var shift: int=(index%4)*2
            while arr.size()<=byte_idx: arr.append(0)
            var old: int=(int(arr[byte_idx])>>shift)&3
            arr[byte_idx]=(int(arr[byte_idx])&~(3<<shift))|(maxi(old,n)<<shift)
        elif cfg=="countryScene":
            var rows: Array=ctx["m_country_fight_map_stars"]["m_country_map_stars"];var row: Dictionary={};var seen: Dictionary={}
            for r in rows:
                var id: int=int(r["m_scene_id"])
                if seen.has(id): return deny_c("DUPLICATE_COUNTRY_ROW")
                seen[id]=true
                if id==scene: row=r
            if row.is_empty(): row={"m_scene_id":scene,"m_country_one_map_stars":[]};rows.append(row)
            var arr: Array=row["m_country_one_map_stars"]
            while arr.size()<=idx: arr.append(0)
            arr[idx]=maxi(int(arr[idx]),n)
        else: return deny_c("STAR_PACKET_OWNER_HELD",fields_c(next,STAR_FIELDS),["Event_FightStar_Changed"])
        return finish_c(next,STAR_FIELDS,["Event_FightStar_Changed"],store)
    if kind=="counter":
        if n!=1: return deny_c("COUNTER_DELTA_SCOPE")
        var rows: Array=ctx["m_fight_counter_set"]["m_fight_counters"];var row: Dictionary={};var seen: Dictionary={}
        for r in rows:
            var key: String=str(int(r["m_scene_id"]))+":"+str(int(r["m_fight_idx"]))
            if seen.has(key): return deny_c("DUPLICATE_COUNTER_ROW")
            seen[key]=true
            if int(r["m_scene_id"])==scene and int(r["m_fight_idx"])==wire: row=r
        if row.is_empty(): row={"m_scene_id":scene,"m_fight_idx":wire,"m_fight_times":0,"m_reset_times":0};rows.append(row)
        row["m_fight_times"]=int(row["m_fight_times"])+n
        return finish_c(next,["m_fight_counter_set"],["Event_FightCounter_Changed"],store)
    return deny_c("SCENE_OWNER_HELD")
func instances_c(state: Dictionary,rows: Array) -> Dictionary:
    var store: RefCounted=T8CStore.new()
    if not scope_c(state,store) or rows.size()>128: return deny_c("SCOPE_OR_STATE")
    var reserved: Dictionary={};var used: Dictionary={"cards":state["cards"].size(),"bag":state["bag"].size()};var reports: Array=[];var last_phase: int=-1
    for raw in rows:
        if not raw is Dictionary or not raw.get("row") is Dictionary or not raw.get("phase") in PHASES: return deny_c("ROW_SHAPE")
        var phase: int=PHASES.find(raw["phase"])
        if phase<last_phase: return deny_c("PHASE_ORDER")
        last_phase=phase
        var row: Dictionary=raw["row"]
        var candidate: Dictionary=store.call("acquisition_plan",state,row)
        var reason: String=str(candidate.get("reason","UNKNOWN"))
        if candidate.get("ok",false):
            var typ: int=int(row["m_type"]);var key: String=str(typ)+":"+str(int(row["m_item_id"] if typ==3 else row["m_item_inst_id"]))
            if reserved.has(key): reason="DUPLICATE_BATCH_INSTANCE" if typ!=3 else "DUPLICATE_BATCH_RECIPE"
            elif typ in [0,1]:
                reserved[key]=true
                var domain: String="cards" if typ==0 else "bag";var cap: String="m_num_card_slots" if typ==0 else "m_num_fabao_slots"
                if int(used[domain])>=int(state["capacity"][cap]): reason="LOCAL_BATCH_CAPACITY"
                else: used[domain]=int(used[domain])+1
            elif typ==3: reserved[key]=true
        reports.append({"phase":raw["phase"],"row":row.duplicate(true),"candidate":candidate,"reason":reason,"publish_allowed":false})
    return {"ok":true,"rows":reports,"reserved":reserved.size(),"projected_counts":used,"published":false,"settlement_authorized":false,"complete_settlement":false}
