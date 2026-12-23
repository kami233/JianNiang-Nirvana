extends RefCounted
# Pure proposal only. Never a permission grant or a ledger writer.
# Source: SCForm.FillCards / UploadForm, SCSelectForm.m_enableHandler.
# Limit to ordinary attack/support pair; unknown guide position and sparse
# support consumers remain fail-closed. No transaction generation or test IID.
func integer(v: Variant, lo: int, hi: int) -> bool:
    return (v is int or v is float) and float(v)>=float(lo) and float(v)<=float(hi) and float(v)==floor(float(v))
func family(cid: int) -> int:
    return cid-(cid%1000-cid%10)
func capacity(level: int, form_id: int) -> int:
    if level<1: return 0
    if form_id==0: return 3 if level<9 else (4 if level<15 else 5)
    if form_id==8: return clampi(int(floor(float(level)/10.0))-2,0,6)
    return 0
func raw_slots(form_id: int, old: Array, selected: Array) -> Array:
    # JSON numbers arrive as floats; Lua uses numeric equality for IDs.
    # Normalize once before membership checks. propose() already validates IDs.
    var selected_ids: Array[int]=[]
    for value in selected:
        selected_ids.append(int(value))
    var by_pos: Dictionary={}
    for sl in old:
        var iid: int=int(sl["m_card_inst_id"])
        if iid in selected_ids: by_pos[int(sl["m_pos"])]=iid
    for iid in selected_ids:
        if iid in by_pos.values(): continue
        for pos in range(6):
            if not by_pos.has(pos):
                by_pos[pos]=iid
                break
    var slots: Array=[]
    for pos in range(6):
        if by_pos.has(pos): slots.append({"m_pos":pos,"m_card_inst_id":by_pos[pos]})
    # Original UploadForm iterates slots (not positional dictionary), and changes
    # its second entry to the first mismatch of the original position list.
    if form_id==0 and by_pos.has(1) and slots.size()>=2 and slots.size()<6:
        for j in range(6):
            if j>=slots.size() or int(slots[j]["m_pos"])!=j:
                slots[1]["m_pos"]=j
                break
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BRANCH9_LIVE")=="1":
        slots.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["m_pos"])<int(b["m_pos"]))
    return slots
func denied(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"write_authorized":false}
func propose(state: Dictionary, form_id: int, selected: Array) -> Dictionary:
    var live_gm: bool=OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BRANCH9_LIVE")=="1"
    if form_id not in [0,8]: return denied("FORM_SCOPE")
    var ctx: Variant=state.get("packet_context")
    if not ctx is Dictionary or not integer(ctx.get("m_level"),1,65535): return denied("LEVEL")
    var expedition: Variant=ctx.get("m_MyExplitionInfo")
    if not expedition is Dictionary or expedition.get("m_info")!=[]: return denied("EXPEDITION_UNCERTIFIED")
    var forms: Variant=state.get("forms")
    if not forms is Array or forms.size()!=2: return denied("PAIR_SCOPE")
    var cards: Variant=state.get("cards")
    if not cards is Array: return denied("CARDS")
    var owned: Dictionary={}
    for card in cards:
        if not card is Dictionary or not integer(card.get("m_card_inst_id"),1,4294967295) or not integer(card.get("m_card_id"),1,4294967295): return denied("CARD_SHAPE")
        var iid: int=int(card["m_card_inst_id"])
        if owned.has(iid): return denied("CARD_DUPLICATE")
        owned[iid]=family(int(card["m_card_id"]))
    var all_families: Array=[]
    var old: Array=[]
    var other_families: Array=[]
    var current: Array=[]
    for i in range(2):
        var f: Variant=forms[i]
        var fid: int=i*8
        if not f is Dictionary or not integer(f.get("m_form_idx"),fid,fid) or not f.get("m_slots") is Array: return denied("PAIR_SCOPE")
        var slots: Array=f["m_slots"]
        if (not live_gm or fid==form_id) and (slots.size()>capacity(int(ctx["m_level"]),fid) or (fid==0 and slots.is_empty())): return denied("PRE_CAPACITY")
        var last: int=-1
        for sl in slots:
            if not sl is Dictionary or not integer(sl.get("m_pos"),0,5) or not integer(sl.get("m_card_inst_id"),1,4294967295): return denied("SLOT_SHAPE")
            var pos: int=int(sl["m_pos"])
            var iid: int=int(sl["m_card_inst_id"])
            if pos<=last or (fid==0 and pos==1) or (fid==8 and pos!=last+1): return denied("PRE_LAYOUT")
            last=pos
            if not owned.has(iid) or (not live_gm and owned[iid] in all_families): return denied("PRE_FAMILY")
            all_families.append(owned[iid])
            if fid==form_id: current.append(iid)
            else: other_families.append(owned[iid])
        if fid==form_id: old=slots
    if selected.size()>capacity(int(ctx["m_level"]),form_id) or (form_id==0 and selected.is_empty()): return denied("CAPACITY")
    var wanted: Array=[]
    var families: Array=other_families.duplicate()
    var own_families: Array=[]
    for id in selected:
        if not integer(id,1,4294967295) or not owned.has(int(id)): return denied("NOT_OWNED")
        if int(id) in wanted: return denied("DUPLICATE")
        var f_id: int=owned[int(id)]
        if f_id in own_families or (f_id in families and not (live_gm and int(id) in current)): return denied("FAMILY")
        own_families.append(f_id)
        families.append(f_id)
        wanted.append(int(id))
    var unchanged: bool=wanted.size()==current.size()
    for id in wanted:
        if id not in current: unchanged=false
    if unchanged: return denied("NO_CHANGE")
    var slots: Array=raw_slots(form_id,old,wanted)
    var last: int=-1
    for sl in slots:
        var pos: int=int(sl["m_pos"])
        # Do not guess Guide:GetGuideStep or normalize noncanonical original output.
        if pos==3 and not live_gm: return denied("GUIDE_UNCERTIFIED")
        if pos<=last or (form_id==0 and pos==1) or (form_id==8 and pos!=last+1): return denied("POST_LAYOUT")
        last=pos
    if slots.size()!=wanted.size(): return denied("POST_COUNT")
    return {"ok":true,"body":{"m_form":{"m_form_idx":form_id,"m_slots":slots}},"write_authorized":false}
