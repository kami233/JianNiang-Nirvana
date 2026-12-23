extends "res://scripts/original_brain/original_a13a_develop_ui_store_stage91a13a.gd"
# Explicit test account only. Lock indexes are zero-based; -1 is logical USHORT sentinel.
const B2C_REPLAY=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const C2B_KIND="A14B2C2B_CROSS_UPGRADE_ACK_V1"
const C2B_SETUP={"kind":"A14B2C2B_TEST_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2C2B_SETUP_84"},"money_add":20000,"levels":{"707":20},"items":{"431111001":2,"431000001":10,"431000002":10,"431000003":10},"equipped":{"m_fabao_inst_id":710,"m_fabao_id":221111101,"m_level":20,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51}}
const C2B_SEED_TOKEN="cd8a2d9b786d4e7076b30af0993d6c894a5b481e931365a24c8ba157cdae5d1b"
const C2B_PROJECTION=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd")
const C2A_KIND="A14B2C2A_EQUIPPED_UPGRADE_ACK_V1"
const C2A_SETUP={"kind":"A14B2C2A_TEST_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2C2A_SETUP_82"},"level":40,"money_add":10000,"material":{"m_fabao_inst_id":708,"m_fabao_id":231111001,"m_level":40,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":152,"m_enchant_prop_id2":32,"m_enchant_prop_id3":52}}
const C2A_SEED_TOKEN="823dc3f723e725a4cf0afadb751a1222c60efdb6b0a21a619473b83cc1485aba"
const B2C_KIND="A14B2C1_BAG_UPGRADE_ACK_V1"
const B2C_SETUP={"kind":"A14B2C1_TEST_LEVELS_V1","wire":{"tx_id":"A10B_A14B2C1_SETUP_80"},"levels":{"701":20,"705":20}}
const B2C_SEED_TOKEN="3766510d366c4f2a3957440d02f576a9dd356a7f3336bc0776c5ff62dfe8e4da"
const B2B_STOCK={"kind":"A14B2B_TEST_STOCK_V1","wire":{"tx_id":"A10B_A14B2B_STOCK_73"},"materials":{"7011":24}}
const B2B_SEED_TOKEN="8f3dcf9a8d2660a5614b1d659adb791363831243434c5665820906a3c58cd8f5"
const A13B_KIND="A13B_RESET_ACK_V1"
const A13B_SETUP={"kind":"A13B_TEST_SETUP_V1","wire":{"tx_id":"A10B_A13B_SETUP_63"},"level":23,"gold_add":50}
const A13B_COST=[5,15,30]
const A13B_PROPS="res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"
func _journal_limit() -> int:
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1": return 50000
    if OS.get_environment("JN_O13_STAGE93D6J_EXPLICIT_TEST")=="1" and a14b_scope_path(_root): return 512
    return 256 if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")=="1" else super._journal_limit()
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A13B_EXPLICIT_TEST")=="1" and super.attach(path)
func a13b_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [A13B_KIND,"A13B_TEST_SETUP_V1"]
func _r10c_s7_live() -> bool:
    return OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1" and a14b_scope_path(_root)
func s7_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE7B_BATTLE_SETTLE_V1","STAGE7C_REPAIR_CARDS_V1","STAGE7C_REFILL_ENERGY_V1","STAGE7C_USE_ENERGY_ITEM_V1","STAGE7C_SPEND_GOLD_V1","STAGE7A_CLAIM_FULLSTAR_V1","STAGE7C_EATCARD_V1","STAGE7C_DAILY_RESET_V1","STAGE7C_TOGGLE_PROTECT_V1","STAGE8A_CLAIM_MAIL_V1","STAGE8B_SYNTH_CORE_V1","STAGE8B_SELL_CARDS_V1","STAGE8B_SELL_ITEMS_V1","STAGE8B_OPEN_BOX_V1","STAGE8C_RECRUIT_V1","STAGE8C_SHOP_BUY_V1","STAGE8C_CLAIM_LEVEL_TASK_V1","STAGE8C_RECRUIT_FABAO_V1","STAGE9A_REWARD_V1","STAGE9C_CAMPSHOP_BUY_V1","STAGE9D_TRADE_V1"]
func a10b_op(ops: Array) -> bool:
    return s7_op(ops) or r7_gm_op(ops) or b4c_op(ops) or t5b2_op(ops) or support93_t1_op(ops) or magic93_q3_op(ops) or magic93_q2_op(ops) or magic93_j_op(ops) or magic93_i_op(ops) or feed93_h_op(ops) or hatch93_g_op(ops) or hatch93_f_op(ops) or hatch93_e_op(ops) or growth93_d4_op(ops) or marry93_d2_op(ops) or marry93_d1_op(ops) or evolve93_c3_op(ops) or evolve93_op(ops) or growth93_op(ops) or c1h2_repair_op(ops) or d3b3_op(ops) or d3b2_op(ops) or d3b1_op(ops) or d2_op(ops) or d1_sale_op(ops) or c2b_op(ops) or c2a_op(ops) or b2c_op(ops) or b2b_stock_op(ops) or a13b_op(ops) or super.a10b_op(ops)
func a13b_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op["kind"]=="A13B_TEST_SETUP_V1": return generation==64 and tx=="A10B_A13B_SETUP_63"
    return generation>=65 and tx=="A10B_A13B_RESET_"+str(generation-1)
# Preserve the proven A3_LEDGER leaf used by the inherited persistence chain.
# The additional outer A14B_LEDGER directory is the wearing-only scope.
func _r10c_b9_live() -> bool:
    return OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BRANCH9_LIVE")=="1" and a14b_scope_path(_root)

func a14b_scope_path(path: String) -> bool:
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    var target: String=_absolute(path)
    return OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and base.is_absolute_path() and base.ends_with("/A14B_LEDGER/A3_LEDGER") and target==base.path_join("JN_A11O9D_o9e_cb_a2_account")
# New permission is additive, only after the proven V70 private head.
func a14b2a_reset_scope(generation: int) -> bool:
    return OS.get_environment("JN_O11A14B2A_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and generation>=70
func b2b_stock_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")=="A14B2B_TEST_STOCK_V1"
func a14b2b_write_scope(generation: int) -> bool:
    return generation>=73 and OS.get_environment("JN_O11A14B2B_EXPLICIT_TEST")=="1" and a14b2a_reset_scope(generation)
func b2b_receipt_route(ops: Array) -> bool:
    if ops.size()!=1 or not ops[0] is Dictionary or not ops[0].get("wire") is Dictionary: return false
    var w: Dictionary=ops[0]["wire"]
    if ops[0].get("kind")==A12_KIND: return _integer(w.get("request_code"),1058,1058) and _integer(w.get("response_code"),9002005,9002005)
    if ops[0].get("kind")==A13_KIND: return _integer(w.get("request_code"),1450,1450) and _integer(w.get("response_code"),9003530,9003530)
    return false
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if r7_gm_op(ops):
        if OS.get_environment("JN_MAINLINE_R7_STOCK_WRITE")!="1" or expected_generation!=217 or not _owns() or not r7_gm_binding(tx_id,ops[0]) or expected_token!=ops[0]["base_token"]: return deny("R7_GM_WRITE_SCOPE")
        return super.commit(tx_id,ops,expected_generation,expected_token)
    # K4 is a separate private branch of V287; historical T8F remains unchanged.
    if t8k4_op(ops) or t8k4_root():
        if not t8k4_scope() or OS.get_environment("JN_O13_T8K4_WRITE")!="1" or not t8k4_op(ops): return deny("T8K4_WRITE_SCOPE")
        if not _owns(): return deny("WRITER_LEASE_REQUIRED")
        if not t8k4_binding(tx_id,ops,expected_generation+1) or ops[0].get("base_token")!=expected_token: return deny("T8K4_COMMIT_BINDING")
        return super.commit(tx_id,ops,expected_generation,expected_token)
    # T8F is a sealed private continuation, not a release of the B4C gate.
    if t8f_op(ops) or t8f_scope():
        if not t8f_scope() or OS.get_environment("JN_O13_T8F_WRITE")!="1" or not t8f_op(ops): return deny("T8F_WRITE_SCOPE")
        if not _owns(): return deny("WRITER_LEASE_REQUIRED")
        if not t8f_binding(tx_id,ops,expected_generation+1) or str(ops[0].get("base_token",""))!=expected_token: return deny("T8F_COMMIT_BINDING")
        # Inherit stale-head, tx conflict, duplicate, lease and atomic publication.
        return super.commit(tx_id,ops,expected_generation,expected_token)
    var b4_allowed: bool=(t5b4_scope() and t5b4_binding(tx_id,ops,expected_generation+1)) or (_r10c_b9_live() and b4c_binding(tx_id,ops,expected_generation+1))
    if b4c_scope() and (not _r10c_b9_live() or b4c_op(ops)):
        if not b4c_write_scope() or not b4_allowed or not b4c_op(ops): return deny("B4C_WRITE_FENCE")
        if expected_generation==273 and expected_token!=B4C_ANCHOR: return deny("B4C_ANCHOR")
    elif t5b4a_scope():
        if expected_generation not in [271,272] or not t5b4a_anchor_ok() or (expected_generation==271 and expected_token!=T5B4A_ANCHOR): return deny("T5B4A_WRITE_FENCE")
    if t5b4_scope():
        if not b4_allowed: return deny("T5B4_EXACT_WRITE_ONLY")
        if not t5b4_anchor_ok() or (expected_generation==269 and expected_token!=T5B4_ANCHOR): return deny("T5B4_ANCHOR")
    if t5b3b_scope() and expected_generation>=211 and not growth93_d4_op(ops) and not b4_allowed: return deny("T5B3B_ONLY_GROWTH")
    if t5b2_op(ops):
        if not t5b2_binding(tx_id,ops[0],expected_generation+1): return deny("T5B2_BINDING")
        if expected_generation==205 and expected_token!=T5B2_ANCHOR: return deny("T5B2_ANCHOR")
        if expected_generation==207 and expected_token!=T5B3A_ANCHOR: return deny("T5B3A_ANCHOR")
    if support93_t1_op(ops):
        if not support93_t1_binding(tx_id,ops[0],expected_generation+1): return deny("93D6T1_BINDING")
        if expected_generation==203 and expected_token!=T1_ANCHOR: return deny("93D6T1_ANCHOR")
    if magic93_q3_op(ops):
        if not magic93_q3_binding(tx_id,ops[0],expected_generation+1): return deny("93D6Q3_SCOPE_BINDING")
        if ops[0]["kind"]=="STAGE93D6Q3_TEST_FORM_SETUP_V1" and expected_token!=str(magic93_q3_fixture()["anchor"]): return deny("93D6Q3_ANCHOR")
    if magic93_q2_op(ops):
        if not magic93_q2_scope(expected_generation) or not magic93_q2_binding(tx_id,ops[0],expected_generation+1): return deny("93D6Q2_SCOPE_BINDING")
        if expected_generation==202 and expected_token!=P93_SEED: return deny("93D6Q2_ANCHOR")
    if magic93_j_op(ops):
        if not magic93_j_scope(expected_generation) or not magic93_j_binding(tx_id,ops[0],expected_generation+1): return deny("93D6J_SCOPE_BINDING")
        if tx_id.begins_with("A10B_93D6K_") and expected_generation==316 and expected_token!=K93_SEED: return deny("93D6K_ANCHOR")
        if tx_id=="A10B_93D6J_STOCK_205" and support93_t3_scope() and expected_token!=T3_ANCHOR: return deny("93D6T3_ANCHOR")
        if tx_id=="A10B_93D6J_STOCK_202" and expected_token!=P93_SEED: return deny("93D6P_ANCHOR")
        if expected_generation==196 and expected_token!=J93_SEED: return deny("93D6J_ANCHOR")
    if magic93_i_op(ops):
        if not magic93_i_scope(expected_generation) or not magic93_i_binding(tx_id,ops[0],expected_generation+1): return deny("93D6I_SCOPE_BINDING")
        if expected_generation==170 and expected_token!=I93_SEED: return deny("93D6I_ANCHOR")
    if feed93_h_op(ops):
        if not feed93_h_scope(expected_generation) or not feed93_h_binding(tx_id,ops[0],expected_generation+1): return deny("93D6H_SCOPE_BINDING")
        if expected_generation==165 and expected_token!=H93_H_SEED: return deny("93D6H_ANCHOR")
    if hatch93_g_op(ops):
        if not hatch93_g_scope(expected_generation) or not hatch93_g_binding(tx_id,ops[0],expected_generation+1): return deny("93D6G_SCOPE_BINDING")
        if expected_generation==162 and expected_token!=H93_G_SEED: return deny("93D6G_ANCHOR")
    if hatch93_f_op(ops):
        if not hatch93_f_scope(expected_generation) or not hatch93_f_binding(tx_id,ops[0],expected_generation+1): return deny("93D6F_SCOPE_BINDING")
        if expected_generation==161 and expected_token!=H93_F_SEED: return deny("93D6F_ANCHOR")
    if hatch93_e_op(ops):
        if not hatch93_e_scope(expected_generation) or not hatch93_e_binding(tx_id,ops[0],expected_generation+1): return deny("93D6E_SCOPE_BINDING")
        if expected_generation==159 and expected_token!=G93_D4_SEED: return deny("93D6E_ANCHOR")
    if growth93_d4_op(ops):
        if not growth93_d4_scope(expected_generation) or not growth93_d4_binding(tx_id,ops[0],expected_generation+1): return deny("93D4_SCOPE_BINDING")
        if expected_generation==159 and expected_token!=G93_D4_SEED: return deny("93D4_SEED_ANCHOR")
        if t5b3b_scope() and expected_generation==211 and expected_token!=T5B3B_ANCHOR: return deny("T5B3B_ANCHOR")
        if t5b3c_scope() and expected_generation==213 and expected_token!=T5B3C_ANCHOR: return deny("T5B3C_ANCHOR")
        if t5b3d_scope() and expected_generation==251 and expected_token!=T5B3D_ANCHOR: return deny("T5B3D_ANCHOR")
    if marry93_d2_op(ops):
        if not marry93_d2_scope(expected_generation) or not marry93_d2_binding(tx_id,ops[0],expected_generation+1): return deny("93D2_SCOPE_BINDING")
        if expected_generation==139 and expected_token!=M93_D2_SEED: return deny("93D2_SEED_ANCHOR")
    if marry93_d1_op(ops):
        if not marry93_d1_scope(expected_generation) or not marry93_d1_binding(tx_id,ops[0],expected_generation+1): return deny("93D1_SCOPE_BINDING")
        if expected_generation==119 and expected_token!=M93_D1_SEED: return deny("93D1_SEED_ANCHOR")
    if evolve93_c3_op(ops):
        if not evolve93_c3_scope(expected_generation) or not evolve93_c3_binding(tx_id,ops[0],expected_generation+1): return deny("93C3_SCOPE_BINDING")
        if expected_generation==103 and expected_token!=E93_C3_SEED: return deny("93C3_SEED_ANCHOR")
    if evolve93_op(ops):
        if not evolve93_scope(expected_generation) or not evolve93_binding(tx_id,ops[0],expected_generation+1): return deny("93C1_SCOPE_BINDING")
        if ops[0]["kind"]==E93_SETUP["kind"] and (expected_generation!=101 or expected_token!=E93_SEED or not _same(ops[0],E93_SETUP)): return deny("93C1_SETUP_ANCHOR")
    if growth93_op(ops):
        if not growth93_scope(expected_generation) or not growth93_binding(tx_id,ops[0],expected_generation+1): return deny("93B1_SCOPE_BINDING")
        if ops[0]["kind"]==G93_SETUP["kind"] and (expected_generation!=99 or expected_token!=G93_SEED or not _same(ops[0],G93_SETUP)): return deny("93B1_SETUP_ANCHOR")
    if c1h2_repair_op(ops):
        if not a14b2d3b3_scope(expected_generation) or not a14b_scope_path(_root) or expected_generation!=97 or expected_token!=C1H2_SEED or tx_id!=C1H2_REPAIR["wire"]["tx_id"] or not _same(ops[0],C1H2_REPAIR): return deny("C1H2_REPAIR_BINDING")
    if d3b3_op(ops):
        if not a14b2d3b3_scope(expected_generation) or not d3b3_binding(tx_id,ops[0],expected_generation+1): return deny("D3B3_SCOPE_OR_TX")
        if ops[0].get("kind")==D3B3_SETUP["kind"] and (expected_generation!=94 or expected_token!=D3B3_SEED_TOKEN): return deny("D3B3_SETUP_ANCHOR")
    if d3b2_op(ops):
        if expected_generation>=97: return deny("C1H2_USE_VERSIONED_ASSISTANT_GAIN")
        if not a14b2d3b2_scope(expected_generation) or not d3b2_binding(tx_id,ops[0],expected_generation+1): return deny("D3B2_SCOPE_OR_TX")
        if ops[0].get("kind")==D3B2_SETUP["kind"] and (expected_generation!=92 or expected_token!=D3B2_SEED_TOKEN): return deny("D3B2_SETUP_ANCHOR")
    if d3b1_op(ops) and (not a14b2d3b1_scope(expected_generation) or not d3b1_binding(tx_id,ops[0],expected_generation+1)): return deny("D3B1_SCOPE_OR_TX")
    if d2_op(ops):
        if not a14b2d2_scope(expected_generation) or not d2_binding(tx_id,ops[0],expected_generation+1): return deny("D2_SCOPE_OR_TX")
        if ops[0].get("kind")==D2_SETUP["kind"] and (expected_generation!=89 or expected_token!=D2_SEED_TOKEN or not _same(ops[0],D2_SETUP)): return deny("D2_SETUP_BINDING")
    if d1_sale_op(ops):
        if not a14b2d1_scope(expected_generation) or not d1_sale_binding(tx_id,ops[0],expected_generation+1): return deny("D1_SCOPE_OR_TX")
    if c2b_op(ops):
        if not a14b2c2b_scope(expected_generation) or not c2b_binding(tx_id,ops[0],expected_generation+1): return deny("C2B_SCOPE_OR_TX")
        if ops[0]["kind"]==C2B_SETUP["kind"] and (expected_generation!=84 or expected_token!=C2B_SEED_TOKEN or not _same(ops[0],C2B_SETUP)): return deny("C2B_SETUP_BINDING")
    if c2a_op(ops):
        if not a14b2c2a_scope(expected_generation) or not c2a_binding(tx_id,ops[0],expected_generation+1): return deny("C2A_SCOPE_OR_TX")
        if ops[0]["kind"]==C2A_SETUP["kind"] and (expected_generation!=82 or expected_token!=C2A_SEED_TOKEN or not _same(ops[0],C2A_SETUP)): return deny("C2A_SETUP_BINDING")
    if b2c_op(ops):
        if not a14b2c_scope(expected_generation) or not b2c_binding(tx_id,ops[0],expected_generation+1): return deny("B2C_SCOPE_OR_TX")
        if ops[0]["kind"]==B2C_SETUP["kind"] and (expected_generation!=80 or expected_token!=B2C_SEED_TOKEN or not _same(ops[0],B2C_SETUP)): return deny("B2C_SETUP_BINDING")
    if b2b_stock_op(ops):
        if not a14b2b_write_scope(expected_generation) or expected_generation!=73 or expected_token!=B2B_SEED_TOKEN or tx_id!="A10B_A14B2B_STOCK_73" or not _same(ops[0],B2B_STOCK): return deny("A14B2B_STOCK_BINDING")

    if OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and not a14b_scope_path(_root): return deny("A14B_SCOPE")
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1":
        if OS.get_environment("JN_O11A14B_EXPLICIT_TEST")!="1": return deny("A14A_READ_ONLY")
        # Stage92B1 opens only the existing 1056/1077 owner port in a private
        # copy. All shape, token, capacity, source rules and replay checks stay inherited.
        if not a14b_scope_path(_root) or expected_generation<67: return deny("A14B_SCOPE")
        var reset_route: bool=ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A13B_KIND
        if reset_route and a14b2a_reset_scope(expected_generation):
            if not ops[0].get("wire") is Dictionary or not _integer(ops[0]["wire"].get("request_code"),1451,1451): return deny("A14B2A_RESET_ONLY")
        elif s7_op(ops) and _r10c_s7_live():
            pass
        elif r7_gm_op(ops) and r7_gm_scope():
            pass
        elif b4_allowed:
            pass
        elif t5b2_op(ops) and t5b2_scope():
            pass
        elif support93_t1_op(ops) and support93_t1_scope():
            pass
        elif magic93_q3_op(ops) and magic93_q3_scope(expected_generation):
            pass
        elif magic93_q2_op(ops) and magic93_q2_scope(expected_generation):
            pass
        elif magic93_j_op(ops) and magic93_j_scope(expected_generation):
            pass
        elif magic93_i_op(ops) and magic93_i_scope(expected_generation):
            pass
        elif feed93_h_op(ops) and feed93_h_scope(expected_generation):
            pass
        elif hatch93_g_op(ops) and hatch93_g_scope(expected_generation):
            pass
        elif hatch93_f_op(ops) and hatch93_f_scope(expected_generation):
            pass
        elif hatch93_e_op(ops) and hatch93_e_scope(expected_generation):
            pass
        elif growth93_d4_op(ops) and growth93_d4_scope(expected_generation):
            pass
        elif marry93_d2_op(ops) and marry93_d2_scope(expected_generation):
            pass
        elif marry93_d1_op(ops) and marry93_d1_scope(expected_generation):
            pass
        elif evolve93_c3_op(ops) and evolve93_c3_scope(expected_generation):
            pass
        elif evolve93_op(ops) and evolve93_scope(expected_generation):
            pass
        elif growth93_op(ops) and growth93_scope(expected_generation):
            pass
        elif c1h2_repair_op(ops) and a14b2d3b3_scope(expected_generation):
            pass
        elif d3b3_op(ops) and a14b2d3b3_scope(expected_generation):
            pass
        elif d3b2_op(ops) and a14b2d3b2_scope(expected_generation):
            pass
        elif d3b1_op(ops) and a14b2d3b1_scope(expected_generation):
            pass
        elif d2_op(ops) and a14b2d2_scope(expected_generation):
            pass
        elif d1_sale_op(ops) and a14b2d1_scope(expected_generation):
            pass
        elif c2b_op(ops) and a14b2c2b_scope(expected_generation):
            pass
        elif c2a_op(ops) and a14b2c2a_scope(expected_generation):
            pass
        elif b2c_op(ops) and a14b2c_scope(expected_generation):
            pass
        elif a14b2b_write_scope(expected_generation) and (b2b_receipt_route(ops) or b2b_stock_op(ops)):
            # Inherited A12/A13 binding, typed receipt, source parity and atomic commit.
            pass
        else:
            if ops.size()!=1 or not ops[0] is Dictionary or ops[0].get("kind")!="A10B_UNIFIED_EQUIP_ACK_V1" or not ops[0].get("wire") is Dictionary: return deny("A14B_WEARING_ONLY")
            var route: String=str(ops[0].get("route",""))
            if not _integer(ops[0]["wire"].get("request_code"),1,65535): return deny("A14B_WEARING_ONLY")
            var code: int=int(ops[0]["wire"]["request_code"])
            if not ((route in ["list","drag"] and code==1056) or (route=="all" and code==1077)): return deny("A14B_WEARING_ONLY")
    if a13b_op(ops):
        var h: Dictionary=load_latest()
        if not h.get("ok",false): return h
        var gen: int=int(h["transactions"][tx_id]["generation"]) if h["transactions"].has(tx_id) else expected_generation+1
        if not a13b_binding(tx_id,ops[0],gen): return deny("A13B_TX_GENERATION")
    return super.commit(tx_id,ops,expected_generation,expected_token)
# B3DH: only the inherited semantic replay may read sealed B3C stock plans.
var _t5b3dh_history_replay: bool=false
func load_latest() -> Dictionary:
    var prior_replay: bool=_t5b3dh_history_replay
    if t5b3d_scope():
        if not a14b_scope_path(_root): return deny("T5B3DH_HISTORY_PATH")
        var anchor_c: Variant=_parse(_read(_root.path_join(_file(213))))
        var anchor_d: Variant=_parse(_read(_root.path_join(_file(251))))
        if not anchor_c is Dictionary or anchor_c.get("sha256")!=T5B3C_ANCHOR or not anchor_d is Dictionary or anchor_d.get("sha256")!=T5B3D_ANCHOR: return deny("T5B3DH_HISTORY_ANCHOR")
        _t5b3dh_history_replay=true
    var h: Dictionary=super.load_latest()
    _t5b3dh_history_replay=prior_replay
    if not h.get("ok",false):
        if t5b3d_scope(): print("93D6T5B3DH_REPLAY_DENIED "+str(h.get("reason","UNKNOWN")))
        return h
    for tx in h["transactions"]:
        var row: Dictionary=h["transactions"][tx]
        if t8k4_op(row["ops"]) or (int(row["generation"])>=288 and t8k4_root()):
            if not t8k4_binding(tx,row["ops"],int(row["generation"])): return deny("T8K4_REPLAY_BINDING")
        elif (int(row["generation"])>=287 and t8f_scope()) or t8f_op(row["ops"]) or str(tx).begins_with("T8E_TEST_BATTLE_") or tx=="T8F_TEST_SETUP_286":
            if not t8f_binding(tx,row["ops"],int(row["generation"])): return deny("T8F_REPLAY_BINDING")
        if t5b4_scope() and int(row["generation"])>=270:
            if not t5b4_anchor_ok() or not t5b4_binding(tx,row["ops"],int(row["generation"])): return deny("T5B4_REPLAY_BINDING")
        if t5b2_op(row["ops"]):
            if not t5b2_binding(tx,row["ops"][0],int(row["generation"])): return deny("T5B2_REPLAY_BINDING")
            var b2_anchor: Variant=_parse(_read(_root.path_join(_file(205))))
            if not b2_anchor is Dictionary or b2_anchor.get("sha256")!=T5B2_ANCHOR: return deny("T5B2_REPLAY_ANCHOR")
            if int(row["generation"])>=208:
                var b3a_anchor: Variant=_parse(_read(_root.path_join(_file(207))))
                if not b3a_anchor is Dictionary or b3a_anchor.get("sha256")!=T5B3A_ANCHOR: return deny("T5B3A_REPLAY_ANCHOR")
        if support93_t1_op(row["ops"]):
            if not support93_t1_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6T1_REPLAY_BINDING")
            var t1_anchor: Variant=_parse(_read(_root.path_join(_file(203))))
            if not t1_anchor is Dictionary or t1_anchor.get("sha256")!=T1_ANCHOR: return deny("93D6T1_REPLAY_ANCHOR")
        if magic93_q3_op(row["ops"]):
            if not magic93_q3_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6Q3_REPLAY_BINDING")
            var fixture: Dictionary=magic93_q3_fixture()
            var anchor: Variant=_parse(_read(_root.path_join(_file(int(fixture["seed"])))))
            if not anchor is Dictionary or anchor.get("sha256")!=fixture["anchor"]: return deny("93D6Q3_REPLAY_ANCHOR")
        if magic93_q2_op(row["ops"]):
            if not magic93_q2_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6Q2_REPLAY_BINDING")
            var q2_anchor: Variant=_parse(_read(_root.path_join(_file(202))))
            if not q2_anchor is Dictionary or q2_anchor.get("sha256")!=P93_SEED: return deny("93D6Q2_REPLAY_ANCHOR")
        if magic93_j_op(row["ops"]):
            if not magic93_j_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6J_REPLAY_BINDING")
            if tx.begins_with("A10B_93D6K_") and int(row["generation"])==317:
                var magic_k_anchor: Variant=_parse(_read(_root.path_join(_file(316))))
                if not magic_k_anchor is Dictionary or magic_k_anchor.get("sha256")!=K93_SEED: return deny("93D6K_REPLAY_ANCHOR")
            if tx=="A10B_93D6J_STOCK_205" and support93_t3_scope():
                var t3_anchor: Variant=_parse(_read(_root.path_join(_file(205))))
                if not t3_anchor is Dictionary or t3_anchor.get("sha256")!=T3_ANCHOR: return deny("93D6T3_REPLAY_ANCHOR")
            if tx=="A10B_93D6J_STOCK_202":
                var p93_anchor: Variant=_parse(_read(_root.path_join(_file(202))))
                if not p93_anchor is Dictionary or p93_anchor.get("sha256")!=P93_SEED: return deny("93D6P_REPLAY_ANCHOR")
            if int(row["generation"])==197:
                var magic_j_anchor: Variant=_parse(_read(_root.path_join(_file(196))))
                if not magic_j_anchor is Dictionary or magic_j_anchor.get("sha256")!=J93_SEED: return deny("93D6J_REPLAY_ANCHOR")
        if magic93_i_op(row["ops"]):
            if not magic93_i_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6I_REPLAY_BINDING")
            if int(row["generation"])==171:
                var magic_anchor: Variant=_parse(_read(_root.path_join(_file(170))))
                if not magic_anchor is Dictionary or magic_anchor.get("sha256")!=I93_SEED: return deny("93D6I_REPLAY_ANCHOR")
        if feed93_h_op(row["ops"]):
            if not feed93_h_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6H_REPLAY_BINDING")
            if int(row["generation"])==166:
                var feed_anchor: Variant=_parse(_read(_root.path_join(_file(165))))
                if not feed_anchor is Dictionary or feed_anchor.get("sha256")!=H93_H_SEED: return deny("93D6H_REPLAY_ANCHOR")
        if hatch93_g_op(row["ops"]):
            if not hatch93_g_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6G_REPLAY_BINDING")
            if int(row["generation"])==163:
                var mutation_anchor: Variant=_parse(_read(_root.path_join(_file(162))))
                if not mutation_anchor is Dictionary or mutation_anchor.get("sha256")!=H93_G_SEED: return deny("93D6G_REPLAY_ANCHOR")
        if hatch93_f_op(row["ops"]):
            if not hatch93_f_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6F_REPLAY_BINDING")
            if int(row["generation"])==162:
                var claim_anchor: Variant=_parse(_read(_root.path_join(_file(161))))
                if not claim_anchor is Dictionary or claim_anchor.get("sha256")!=H93_F_SEED: return deny("93D6F_REPLAY_ANCHOR")
        if hatch93_e_op(row["ops"]):
            if not hatch93_e_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D6E_REPLAY_BINDING")
            if int(row["generation"])==160:
                var hatch_anchor: Variant=_parse(_read(_root.path_join(_file(159))))
                if not hatch_anchor is Dictionary or hatch_anchor.get("sha256")!=G93_D4_SEED: return deny("93D6E_REPLAY_ANCHOR")
        if growth93_d4_op(row["ops"]):
            if not growth93_d4_binding(tx,row["ops"][0],int(row["generation"]),true):
                if t5b3d_scope(): print("93D6T5B3DH_REPLAY_BINDING_DENIED "+str(row["generation"])+" "+str(tx))
                return deny("93D4_REPLAY_BINDING")
            if t5b3b_scope() and int(row["generation"]) in [212,213]:
                var b3b_anchor: Variant=_parse(_read(_root.path_join(_file(211))))
                if not b3b_anchor is Dictionary or b3b_anchor.get("sha256")!=T5B3B_ANCHOR: return deny("T5B3B_REPLAY_ANCHOR")
            if (t5b3c_scope() or t5b3d_scope()) and int(row["generation"])>=214 and int(row["generation"])<=251:
                var c_anchor: Variant=_parse(_read(_root.path_join(_file(213))))
                if not c_anchor is Dictionary or c_anchor.get("sha256")!=T5B3C_ANCHOR: return deny("T5B3C_REPLAY_ANCHOR")
            if t5b3d_scope() and int(row["generation"])>=252:
                var d_anchor: Variant=_parse(_read(_root.path_join(_file(251))))
                if not d_anchor is Dictionary or d_anchor.get("sha256")!=T5B3D_ANCHOR: return deny("T5B3D_REPLAY_ANCHOR")
            if int(row["generation"])==160:
                var anchor_d4: Variant=_parse(_read(_root.path_join(_file(159))))
                if not anchor_d4 is Dictionary or anchor_d4.get("sha256")!=G93_D4_SEED: return deny("93D4_REPLAY_ANCHOR")
        if marry93_d2_op(row["ops"]):
            if not marry93_d2_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D2_REPLAY_BINDING")
            if int(row["generation"])==140:
                var anchor_d2: Variant=_parse(_read(_root.path_join(_file(139))))
                if not anchor_d2 is Dictionary or anchor_d2.get("sha256")!=M93_D2_SEED: return deny("93D2_REPLAY_ANCHOR")
        if marry93_d1_op(row["ops"]):
            if not marry93_d1_binding(tx,row["ops"][0],int(row["generation"])): return deny("93D1_REPLAY_BINDING")
            if int(row["generation"])==120:
                var anchor_d1: Variant=_parse(_read(_root.path_join(_file(119))))
                if not anchor_d1 is Dictionary or anchor_d1.get("sha256")!=M93_D1_SEED: return deny("93D1_REPLAY_ANCHOR")
        if evolve93_c3_op(row["ops"]):
            if not evolve93_c3_binding(tx,row["ops"][0],int(row["generation"])): return deny("93C3_REPLAY_BINDING")
            if int(row["generation"])==104:
                var anchor_c3: Variant=_parse(_read(_root.path_join(_file(103))))
                if not anchor_c3 is Dictionary or anchor_c3.get("sha256")!=E93_C3_SEED: return deny("93C3_REPLAY_ANCHOR")
        if evolve93_op(row["ops"]):
            if not evolve93_binding(tx,row["ops"][0],int(row["generation"])): return deny("93C1_REPLAY_BINDING")
            if row["ops"][0]["kind"]==E93_SETUP["kind"]:
                var anchor_e93: Variant=_parse(_read(_root.path_join(_file(101))))
                if not anchor_e93 is Dictionary or anchor_e93.get("sha256")!=E93_SEED: return deny("93C1_REPLAY_ANCHOR")
        if growth93_op(row["ops"]):
            if not growth93_binding(tx,row["ops"][0],int(row["generation"])): return deny("93B1_REPLAY_BINDING")
            if row["ops"][0]["kind"]==G93_SETUP["kind"]:
                var anchor93: Variant=_parse(_read(_root.path_join(_file(99))))
                if not anchor93 is Dictionary or anchor93.get("sha256")!=G93_SEED: return deny("93B1_REPLAY_ANCHOR")
        if c1h2_repair_op(row["ops"]):
            if int(row["generation"])!=98 or tx!=C1H2_REPAIR["wire"]["tx_id"] or not _same(row["ops"][0],C1H2_REPAIR): return deny("C1H2_REPAIR_REPLAY_BINDING")
            var anchor_c1: Variant=_parse(_read(_root.path_join(_file(97))))
            if not anchor_c1 is Dictionary or anchor_c1.get("sha256")!=C1H2_SEED: return deny("C1H2_REPAIR_REPLAY_ANCHOR")
        if d3b3_op(row["ops"]):
            if not d3b3_binding(tx,row["ops"][0],int(row["generation"])): return deny("D3B3_REPLAY_BINDING")
            if row["ops"][0].get("kind")==D3B3_SETUP["kind"]:
                var anchor3: Variant=_parse(_read(_root.path_join(_file(94))))
                if not anchor3 is Dictionary or anchor3.get("sha256")!=D3B3_SEED_TOKEN: return deny("D3B3_REPLAY_ANCHOR")
        if d3b2_op(row["ops"]):
            if not d3b2_binding(tx,row["ops"][0],int(row["generation"])): return deny("D3B2_REPLAY_BINDING")
            if row["ops"][0].get("kind")==D3B2_SETUP["kind"]:
                var anchor: Variant=_parse(_read(_root.path_join(_file(92))))
                if not anchor is Dictionary or anchor.get("sha256")!=D3B2_SEED_TOKEN: return deny("D3B2_REPLAY_ANCHOR")
        if d3b1_op(row["ops"]) and not d3b1_binding(tx,row["ops"][0],int(row["generation"])): return deny("D3B1_REPLAY_BINDING")
        if d2_op(row["ops"]):
            if not d2_binding(tx,row["ops"][0],int(row["generation"])): return deny("D2_REPLAY_BINDING")
            if row["ops"][0].get("kind")==D2_SETUP["kind"]:
                var d2_anchor: Variant=_parse(_read(_root.path_join(_file(89))))
                if not d2_anchor is Dictionary or d2_anchor.get("sha256")!=D2_SEED_TOKEN: return deny("D2_SETUP_REPLAY_ANCHOR")
        if d1_sale_op(row["ops"]) and not d1_sale_binding(tx,row["ops"][0],int(row["generation"])): return deny("D1_REPLAY_BINDING")
        if c2b_op(row["ops"]):
            if not c2b_binding(tx,row["ops"][0],int(row["generation"])): return deny("C2B_REPLAY_BINDING")
            if row["ops"][0]["kind"]==C2B_SETUP["kind"]:
                var c2b_anchor: Variant=_parse(_read(_root.path_join(_file(84))))
                if not c2b_anchor is Dictionary or c2b_anchor.get("sha256")!=C2B_SEED_TOKEN: return deny("C2B_SETUP_REPLAY_ANCHOR")
        if c2a_op(row["ops"]):
            if not c2a_binding(tx,row["ops"][0],int(row["generation"])): return deny("C2A_REPLAY_BINDING")
            if row["ops"][0]["kind"]==C2A_SETUP["kind"]:
                var c2a_anchor: Variant=_parse(_read(_root.path_join(_file(82))))
                if not c2a_anchor is Dictionary or c2a_anchor.get("sha256")!=C2A_SEED_TOKEN: return deny("C2A_SETUP_REPLAY_ANCHOR")
        if b2c_op(row["ops"]):
            if not b2c_binding(tx,row["ops"][0],int(row["generation"])): return deny("B2C_REPLAY_BINDING")
            if row["ops"][0]["kind"]==B2C_SETUP["kind"]:
                var anchor: Variant=_parse(_read(_root.path_join(_file(80))))
                if not anchor is Dictionary or anchor.get("sha256")!=B2C_SEED_TOKEN: return deny("B2C_SETUP_REPLAY_ANCHOR")
        if b2b_stock_op(row["ops"]) and (tx!="A10B_A14B2B_STOCK_73" or int(row["generation"])!=74 or not _same(row["ops"][0],B2B_STOCK)): return deny("A14B2B_STOCK_REPLAY")
        if a13b_op(row["ops"]) and not a13b_binding(tx,row["ops"][0],int(row["generation"])): return deny("A13B_REPLAY_BINDING")
    return h
func reset_offer(state: Dictionary,iid: int,locks: Array,confirmed: bool) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<23 or locks.size()>2: return {}
    var loc: Dictionary=_a10b_location(state,iid)
    if loc.is_empty(): return {}
    var g: Dictionary=loc["gear"]
    var cfg: Dictionary=_a10b_catalog.call("config","Fabaos",int(g["m_fabao_id"]))
    if not cfg.get("element_type") in ["jp","fj","gr","yl","hd","dd"] or int(g["m_enchant_level"])<1: return {}
    var selected: Array=[]
    for k in locks:
        if not _integer(k,0,2) or selected.has(int(k)): return {}
        selected.append(int(k))
    selected.sort()
    var doc: Variant=JSON.parse_string(FileAccess.get_file_as_string(A13B_PROPS))
    if not doc is Dictionary or not doc.get("props") is Dictionary: return {}
    var props: Dictionary=doc["props"]
    var old: Array=[];var orange: bool=false
    # Zero raw IDs may be filled by original FillInfo; avoid ambiguous locked/raw IDs.
    # Scope: raw nonzero locks only. Unlocked zero is allowed on old equipment.
    for i in range(3):
        var pid: int=int(g["m_enchant_prop_id"+str(i+1)])
        if pid==0 and selected.has(i): return {}
        if pid!=0 and not props.has(str(pid)): return {}
        old.append(pid)
        if pid!=0 and props[str(pid)].get("color")=="orange" and not selected.has(i): orange=true
        # Fail closed on zero raw defaults if their source default is orange or unknown.
        if pid==0:
            var default_pid: int=int(cfg.get("enchant_prop_id"+str(i+1),0))
            if default_pid==0 or not props.has(str(default_pid)): return {}
            if props[str(default_pid)].get("color")=="orange": orange=true
    var cost: int=A13B_COST[selected.size()]
    if int(state["resources"]["m_gold"])<cost or (orange and not confirmed): return {}
    return {"iid":iid,"host":loc["host"],"locks":selected,"quote":cost,"orange":orange,"props":old,"packet":{"m_from_card":int(loc["host"])>0,"m_card_inst_id":loc["host"],"m_fabao_inst_id":iid,"m_lock_prop_idx1":selected[0] if selected.size()>0 else -1,"m_lock_prop_idx2":selected[1] if selected.size()>1 else -1}}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if s7_op(ops): return s7_derive(state,ops[0])
    if r7_gm_op(ops): return r7_gm_derive(state,ops[0])
    if t8k4_op(ops): return t8k4_derive(state,ops[0])
    if t8f_op(ops): return t8f_derive(state,ops[0])
    if b4c_op(ops): return b4c_derive(state,ops[0])
    if t5b2_op(ops): return t5b2_derive(state,ops[0])
    if support93_t1_op(ops): return support93_t1_derive(state,ops[0])
    if magic93_q3_op(ops): return magic93_q3_derive(state,ops[0])
    if magic93_q2_op(ops): return magic93_q2_derive(state,ops[0])
    if magic93_j_op(ops): return magic93_i_derive(state,ops[0],true)
    if magic93_i_op(ops): return magic93_i_derive(state,ops[0])
    if feed93_h_op(ops): return feed93_h_derive(state,ops[0])
    if hatch93_g_op(ops): return hatch93_g_derive(state,ops[0])
    if hatch93_f_op(ops): return hatch93_f_derive(state,ops[0])
    if hatch93_e_op(ops): return hatch93_e_derive(state,ops[0])
    if growth93_d4_op(ops): return growth93_d4_derive(state,ops[0])
    if marry93_d2_op(ops): return marry93_d2_derive(state,ops[0])
    if marry93_d1_op(ops): return marry93_d1_derive(state,ops[0])
    if evolve93_c3_op(ops): return evolve93_c3_derive(state,ops[0])
    if evolve93_op(ops): return evolve93_derive(state,ops[0])
    if growth93_op(ops): return growth93_derive(state,ops[0])
    if c1h2_repair_op(ops): return c1h2_repair_derive(state,ops[0])
    if d3b3_op(ops): return d3b3_derive(state,ops[0])
    if d3b2_op(ops): return d3b2_derive(state,ops[0])
    if d3b1_op(ops): return d3b1_sale_derive(state,ops[0])
    if d2_op(ops): return d2_derive(state,ops[0])
    if d1_sale_op(ops): return d1_sale_derive(state,ops[0])
    if c2b_op(ops): return c2b_derive(state,ops[0])
    if c2a_op(ops): return c2a_derive(state,ops[0])
    if b2c_op(ops): return b2c_derive(state,ops[0])
    # Test fixture only. All existing gameplay derives below remain byte-identical.
    if b2b_stock_op(ops):
        if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or not _same(ops[0],B2B_STOCK): return deny("A14B2B_STOCK_SCOPE")
        if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=23 or int(state["resources"]["m_money"])!=10004 or int(state["resources"]["m_gold"])!=6 or not _same(state["resources"]["items"],{"8001":14}): return deny("A14B2B_STOCK_PRESTATE")
        var seeded: Dictionary=state.duplicate(true)
        seeded["resources"]["items"]["7011"]=24
        if not valid_state(seeded): return deny("A14B2B_STOCK_STATE")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_MATERIAL_STOCK"],"published":false}
    if not a13b_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("A13B_SCOPE")
    var op: Dictionary=ops[0];var w: Variant=op.get("wire")
    if op["kind"]=="A13B_TEST_SETUP_V1":
        if not _same(op,A13B_SETUP) or int(state["packet_context"]["m_level"])!=16 or int(state["resources"]["m_gold"])!=31 or int(state["resources"]["m_money"])!=10004: return deny("A13B_SETUP")
        var seeded: Dictionary=state.duplicate(true);seeded["packet_context"]["m_level"]=23;seeded["resources"]["m_gold"]=81
        if not valid_state(seeded): return deny("A13B_SETUP_STATE")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_LEVEL_AND_GOLD_STOCK"],"published":false}
    if not _shape(op,["kind","wire","orange_confirmed","quoted_cost"]) or typeof(op["orange_confirmed"])!=TYPE_BOOL or not _shape(w,["seq","tx_id","request_code","response_code","dest","packet","result"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1451,1451) or not _integer(w.get("response_code"),9003531,9003531) or not _integer(w.get("dest"),122,122): return deny("A13B_ACK")
    var p: Variant=w.get("packet")
    if not _shape(p,["m_from_card","m_card_inst_id","m_fabao_inst_id","m_lock_prop_idx1","m_lock_prop_idx2"]) or typeof(p["m_from_card"])!=TYPE_BOOL or not _integer(p["m_card_inst_id"],0,4294967295) or not _integer(p["m_fabao_inst_id"],1,4294967295): return deny("A13B_PACKET")
    var locks: Array=[]
    for key in ["m_lock_prop_idx1","m_lock_prop_idx2"]:
        if not _integer(p[key],-1,2): return deny("A13B_LOCK_SCHEMA")
        if int(p[key])>=0: locks.append(int(p[key]))
    var offer: Dictionary=reset_offer(state,int(p["m_fabao_inst_id"]),locks,op["orange_confirmed"])
    if offer.is_empty() or not _same(offer["packet"],p) or not _integer(op["quoted_cost"],int(offer["quote"]),int(offer["quote"])): return deny("A13B_OFFER")
    var ret: Variant=_decode_typed({"m_prop_id1":"USHORT","m_prop_id2":"USHORT","m_prop_id3":"USHORT","m_cost":"UINT"},w.get("result"))
    if not ret is Dictionary or not _integer(ret["m_cost"],1,int(state["resources"]["m_gold"])): return deny("A13B_RESULT")
    var pr: RefCounted=A13Preview.new()
    if not pr.call("load_source"): return deny("A13B_CONFIG")
    var next: Dictionary=state.duplicate(true);var g: Dictionary=_a10b_location(next,int(p["m_fabao_inst_id"]))["gear"]
    for i in range(3):
        var pid: int=int(ret["m_prop_id"+str(i+1)])
        if pid==0 or (pr.call("property",pid,int(g["m_enchant_level"])) as Dictionary).is_empty() or (locks.has(i) and pid!=int(offer["props"][i])): return deny("A13B_LOCKED_OR_UNKNOWN_PROP")
        g["m_enchant_prop_id"+str(i+1)]=pid
    next["resources"]["m_gold"]=int(next["resources"]["m_gold"])-int(ret["m_cost"])
    var events: Array=["Event_FabaoList_Changed","Event_Gold_Changed"]
    # Source SCActive updates parsed activity4 consumed. Serialize only that field back into the private packet.
    var count: int=0
    for row in next["packet_context"]["m_activity_set"]["m_activities"]:
        if int(row["m_activity_id"])!=4: continue
        var parts: PackedStringArray=str(row["m_activity_data"]).split(";",true,2)
        if parts.size()!=3 or not parts[0].is_valid_int() or int(parts[0])<0: return deny("A13B_ACTIVITY_SCHEMA")
        parts[0]=str(int(parts[0])+int(ret["m_cost"]));row["m_activity_data"]=";".join(parts);count+=1
    if count!=1: return deny("A13B_ACTIVITY_SCOPE")
    events.append("Event_ActiveList_Changed")
    if not valid_state(next): return deny("A13B_POST_STATE")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false) or not _same(legacy.get("state",{}),_equipment_core(next)): return deny("A13B_LEGACY_PARITY:"+str(legacy.get("reason","STATE")))
    return {"ok":true,"state":next,"event_intents":events,"published":false}

# Ordinary same-quality, bag-primary upgrade. Old source kernel remains sole calculator.
# New permission is a commit/UI gate only; replay is independent of this switch.
func a14b2c_scope(generation: int) -> bool:
    return generation>=80 and OS.get_environment("JN_O11A14B2C1_EXPLICIT_TEST")=="1" and a14b2b_write_scope(generation)
func b2c_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [B2C_KIND,B2C_SETUP["kind"]]
func b2c_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==B2C_SETUP["kind"]: return generation==81 and tx==B2C_SETUP["wire"]["tx_id"] and _same(op,B2C_SETUP)
    return generation>=81 and tx=="A10B_A14B2C1_UPGRADE_"+str(generation-1)
func b2c_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<12: return {}
    if not _integer(packet.get("m_recipe_id"),1,2147483647) or not _integer(packet.get("m_equipFabao_SlotIdx"),200,200) or not _integer(packet.get("m_fabao_to_card_inst_id"),0,0): return {}
    var spec: Dictionary=B2C_REPLAY.MAKE_RECIPES.get(int(packet["m_recipe_id"]),{})
    if spec.is_empty() or not spec.get("upgrade",false) or int(spec.get("material_count",0))!=2 or not spec.get("items",{}).is_empty(): return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) else {}
func b2c_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("B2C_REPLAY_SCOPE")
    if op.get("kind")==B2C_SETUP["kind"]:
        if not _same(op,B2C_SETUP) or int(state["resources"]["m_money"])!=7607 or int(state["resources"]["m_gold"])!=1: return deny("B2C_SETUP_STATE")
        var next: Dictionary=state.duplicate(true)
        for iid in [701,705]:
            var loc: Dictionary=_a10b_location(next,iid)
            if loc.is_empty() or int(loc["host"])!=0 or int(loc["gear"]["m_fabao_id"])!=221111001 or int(loc["gear"]["m_level"])!=(9 if iid==701 else 4): return deny("B2C_SETUP_GEAR")
            loc["gear"]["m_level"]=20
        if not valid_state(next): return deny("B2C_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_UPGRADE_LEVELS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("B2C_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2C1_UPGRADE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002006,9002021) or int(w["response_code"]) not in [9002006,9002021] or not w.get("packet") is Dictionary: return deny("B2C_WIRE")
    var plan: Dictionary=b2c_offer(state,w["packet"])
    if plan.is_empty(): return deny("B2C_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    # Source make kernel adds two legacy-only zero fields. The OnLoaded packet
    # has neither; strip ONLY these zero fields from the newly created row.
    var gain: Dictionary=w["result"] if int(w["response_code"])==9002006 else w["result"]["m_gain_item"]
    var gain_id: int=int(gain["m_item_inst_id"])
    var found: int=0
    for gear in core["bag"]:
        if int(gear["m_fabao_inst_id"])!=gain_id: continue
        if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("B2C_GAIN_SCHEMA")
        gear.erase("m_exp");gear.erase("m_quality_level");found+=1
    if found!=1: return deny("B2C_GAIN_COUNT")
    var next: Dictionary=state.duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    # Bag-only route must leave all other fields, including cards and book, untouched.
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("B2C_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}

# Stage92B2C2A: ordinary same-quality equipped-primary 1059/9002021.
# New permission gates writes, not replay. C1 bag semantics remain unchanged.
func a14b2c2a_scope(generation: int) -> bool:
    return generation>=82 and OS.get_environment("JN_O11A14B2C2A_EXPLICIT_TEST")=="1" and a14b2c_scope(generation)
func c2a_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [C2A_KIND,C2A_SETUP["kind"]]
func c2a_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==C2A_SETUP["kind"]: return generation==83 and tx==C2A_SETUP["wire"]["tx_id"] and _same(op,C2A_SETUP)
    return generation>=83 and tx=="A10B_A14B2C2A_UPGRADE_"+str(generation-1)
func c2a_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<12: return {}
    if not _integer(packet.get("m_recipe_id"),1,2147483647) or not _integer(packet.get("m_equipFabao_SlotIdx"),0,5) or not _integer(packet.get("m_fabao_to_card_inst_id"),1,4294967295): return {}
    var spec: Dictionary=B2C_REPLAY.MAKE_RECIPES.get(int(packet["m_recipe_id"]),{})
    if spec.is_empty() or not spec.get("upgrade",false) or int(spec.get("material_count",0))!=2 or not spec.get("items",{}).is_empty(): return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) else {}
func c2a_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("C2A_REPLAY_SCOPE")
    if op.get("kind")==C2A_SETUP["kind"]:
        if not _same(op,C2A_SETUP) or int(state["resources"]["m_money"])!=2607 or int(state["resources"]["m_gold"])!=1: return deny("C2A_SETUP_STATE")
        var seeded: Dictionary=state.duplicate(true)
        var loc: Dictionary=_a10b_location(seeded,702)
        if loc.is_empty() or int(loc["host"])!=901 or int(loc["pos"])!=2 or int(loc["gear"]["m_fabao_id"])!=231111001 or int(loc["gear"]["m_level"])!=20 or int(loc["gear"]["m_enchant_level"])!=4 or not _a10b_location(seeded,708).is_empty(): return deny("C2A_SETUP_GEAR")
        if seeded["bag"].size()>=int(seeded["capacity"]["m_num_fabao_slots"]): return deny("C2A_SETUP_CAPACITY")
        loc["gear"]["m_level"]=40
        seeded["resources"]["m_money"]+=10000
        seeded["bag"].append(C2A_SETUP["material"].duplicate(true))
        if not valid_state(seeded): return deny("C2A_SETUP_POST")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_EQUIPPED_UPGRADE_CONDITIONS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("C2A_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2C2A_UPGRADE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002021,9002021) or not w.get("packet") is Dictionary: return deny("C2A_WIRE")
    var plan: Dictionary=c2a_offer(state,w["packet"])
    if plan.is_empty(): return deny("C2A_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    var gain: Dictionary=w["result"]["m_gain_item"]
    var gain_id: int=int(gain["m_item_inst_id"])
    # The original packet lacks these two legacy-only fields. Only strip on the new row.
    var loc: Dictionary=_a10b_location(core,gain_id)
    if loc.is_empty() or int(loc["host"])!=int(plan["host"]) or int(loc["pos"])!=int(plan["slot"]): return deny("C2A_GAIN_OWNER")
    var gear: Dictionary=loc["gear"]
    if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("C2A_GAIN_SCHEMA")
    gear.erase("m_exp");gear.erase("m_quality_level")
    var next: Dictionary=state.duplicate(true)
    var by_id: Dictionary={}
    for raw_card in core["cards"]:
        var iid: String=str(int(raw_card["m_card_inst_id"]))
        if by_id.has(iid): return deny("C2A_DUP_CARD")
        by_id[iid]=raw_card
    if by_id.size()!=next["cards"].size(): return deny("C2A_CARD_COUNT")
    for card in next["cards"]:
        var iid: String=str(int(card["m_card_inst_id"]))
        if not by_id.has(iid): return deny("C2A_CARD_ID")
        var updated: Dictionary=by_id[iid]
        for key in LEGACY_CARD_FIELDS:
            if key!="m_slots" and not _same(card[key],updated.get(key)): return deny("C2A_CARD_FIELD")
        card["m_slots"]=updated["m_slots"].duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("C2A_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}

# Cross-quality only; source edge is the authority, legacy kernel remains the executor.
func a14b2c2b_scope(generation: int) -> bool:
    return generation>=84 and OS.get_environment("JN_O11A14B2C2B_EXPLICIT_TEST")=="1" and a14b2c2a_scope(generation)
func c2b_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [C2B_KIND,C2B_SETUP["kind"]]
func c2b_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==C2B_SETUP["kind"]: return generation==85 and tx==C2B_SETUP["wire"]["tx_id"] and _same(op,C2B_SETUP)
    return generation>=85 and tx=="A10B_A14B2C2B_UPGRADE_"+str(generation-1)
func c2b_cross_recipe(rid: int) -> bool:
    var spec: Dictionary=B2C_REPLAY.MAKE_RECIPES.get(rid,{})
    if spec.is_empty() or spec.get("upgrade",true) or int(spec.get("material_count",0))!=1 or spec.get("items",{}).size()!=4: return false
    var source: Dictionary=_a10b_catalog.call("config","Fabaos",int(spec["material_cfg"]))
    var target: Dictionary=_a10b_catalog.call("config","Fabaos",int(spec["target"]))
    if source.is_empty() or target.is_empty() or not source.get("element_type") in ["jp","fj","gr","yl","hd","dd"] or source.get("element_type")!=target.get("element_type") or source.get("color")==target.get("color") or int(source.get("upgrade_id",0))!=int(spec["target"]): return false
    var edge: Dictionary=C2B_PROJECTION.new().call("route",int(spec["material_cfg"]))
    if edge.is_empty() or edge.get("single_equipment_view",true) or int(edge.get("recipe_id",0))!=rid or int(edge.get("target_id",0))!=int(spec["target"]) or int(edge.get("money",-1))!=int(spec["money"]): return false
    var items: Dictionary={}
    for mat in edge.get("materials",[]):
        if int(mat.get("type",0))!=2 or items.has(int(mat["item_id"])): return false
        items[int(mat["item_id"])]=int(mat["num"])
    return items==spec["items"]
func c2b_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<12: return {}
    if not _integer(packet.get("m_recipe_id"),1,2147483647) or not c2b_cross_recipe(int(packet["m_recipe_id"])): return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) else {}
func c2b_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("C2B_REPLAY_SCOPE")
    if op.get("kind")==C2B_SETUP["kind"]:
        if not _same(op,C2B_SETUP) or int(state["resources"]["m_money"])!=2607 or int(state["resources"]["m_gold"])!=1: return deny("C2B_SETUP_STATE")
        var seeded: Dictionary=state.duplicate(true)
        var loc: Dictionary=_a10b_location(seeded,707)
        if loc.is_empty() or int(loc["host"])!=0 or int(loc["gear"]["m_fabao_id"])!=221111101 or int(loc["gear"]["m_level"])!=1 or not _a10b_location(seeded,710).is_empty(): return deny("C2B_SETUP_GEAR")
        var host: Dictionary={}
        for card in seeded["cards"]:
            if int(card["m_card_inst_id"])==901: host=card
        if host.is_empty() or host["m_slots"].size()!=1 or int(host["m_slots"][0]["m_slot_idx"])!=2 or int(host["m_slots"][0]["m_fabao"]["m_fabao_inst_id"])!=709: return deny("C2B_SETUP_HOST")
        loc["gear"]["m_level"]=20
        host["m_slots"].append({"m_slot_idx":0,"m_fabao":C2B_SETUP["equipped"].duplicate(true)})
        seeded["resources"]["m_money"]+=int(C2B_SETUP["money_add"])
        for key in C2B_SETUP["items"]:
            if seeded["resources"]["items"].has(key) or seeded["resources"]["chips"].has(key): return deny("C2B_SETUP_STOCK")
            seeded["resources"]["items"][key]=C2B_SETUP["items"][key]
        if not valid_state(seeded): return deny("C2B_SETUP_POST")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_CROSS_UPGRADE_CONDITIONS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("C2B_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2C2B_UPGRADE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002006,9002021) or int(w["response_code"]) not in [9002006,9002021] or not w.get("packet") is Dictionary: return deny("C2B_WIRE")
    var plan: Dictionary=c2b_offer(state,w["packet"])
    if plan.is_empty(): return deny("C2B_OFFER")
    if int(plan["host"])>0 and int(w["response_code"])!=9002021: return deny("C2B_LONG_ACK_REQUIRED")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    var gain: Dictionary=w["result"]["m_gain_item"] if int(w["response_code"])==9002021 else w["result"]
    var gain_id: int=int(gain["m_item_inst_id"])
    # The original packet lacks these two legacy-only fields. Only strip on the new row.
    var loc: Dictionary=_a10b_location(core,gain_id)
    if loc.is_empty() or int(loc["host"])!=int(plan["host"]) or (int(plan["host"])>0 and int(loc["pos"])!=int(plan["slot"])): return deny("C2B_GAIN_OWNER")
    var gear: Dictionary=loc["gear"]
    if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("C2B_GAIN_SCHEMA")
    gear.erase("m_exp");gear.erase("m_quality_level")
    var next: Dictionary=state.duplicate(true)
    var by_id: Dictionary={}
    for raw_card in core["cards"]:
        var iid: String=str(int(raw_card["m_card_inst_id"]))
        if by_id.has(iid): return deny("C2B_DUP_CARD")
        by_id[iid]=raw_card
    if by_id.size()!=next["cards"].size(): return deny("C2B_CARD_COUNT")
    for card in next["cards"]:
        var iid: String=str(int(card["m_card_inst_id"]))
        if not by_id.has(iid): return deny("C2B_CARD_ID")
        var updated: Dictionary=by_id[iid]
        for key in LEGACY_CARD_FIELDS:
            if key!="m_slots" and not _same(card[key],updated.get(key)): return deny("C2B_CARD_FIELD")
        card["m_slots"]=updated["m_slots"].duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("C2B_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}

# Stage92B2D1 ordinary BAG sale, original 1065 empty success response.
func a14b2d1_scope(generation: int) -> bool:
    return generation>=87 and OS.get_environment("JN_O11A14B2D1_EXPLICIT_TEST")=="1" and a14b2c2b_scope(generation)
func d1_sale_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")=="A14B2D1_SALE_ACK_V1"
func d1_sale_binding(tx: String,op: Dictionary,generation: int) -> bool:
    return generation>=88 and op.get("wire") is Dictionary and op["wire"].get("tx_id")==tx and tx=="A10B_A14B2D1_SALE_"+str(generation-1)
func d1_sale_offer(state: Dictionary,packet: Dictionary,confirmed: bool) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<5: return {}
    if not _shape(packet,["m_fabao_inst_ids"]) or not packet["m_fabao_inst_ids"] is Array or packet["m_fabao_inst_ids"].is_empty() or packet["m_fabao_inst_ids"].size()>65535: return {}
    var ids: Array=[]
    for raw in packet["m_fabao_inst_ids"]:
        if not _integer(raw,1,4294967295) or ids.has(int(raw)): return {}
        ids.append(int(raw))
    var replay: Dictionary=B2C_REPLAY.new().call("replay",{"version":1,"scope":B2C_REPLAY.RESOURCE_SCOPE,"snapshot":_wire_snapshot(_equipment_core(state)),"responses":[]})
    if not replay.get("ok",false): return {}
    var rows: Array=[]
    for raw in replay["rows"]:
        var row: Dictionary=raw.duplicate(true)
        row["instance_id"]=int(row["fabao"]["m_fabao_inst_id"])
        rows.append(row)
    var sale: RefCounted=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd").new()
    if not sale.call("load_source"): return {}
    var q: Dictionary=sale.call("quote",rows,ids,false)
    if not q.get("ok",false) or q.get("high_quality",false)!=confirmed: return {}
    return q
func d1_sale_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not _shape(op,["kind","wire","confirmed"]) or not op["confirmed"] is bool or not _shape(op["wire"],["seq","tx_id","request_code","response_code","dest","packet"]): return deny("D1_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2D1_SALE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1065,1065) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("D1_WIRE")
    var q: Dictionary=d1_sale_offer(state,w["packet"],op["confirmed"])
    if q.is_empty(): return deny("D1_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var next: Dictionary=state.duplicate(true)
    next["bag"]=legacy["state"]["bag"].duplicate(true);next["resources"]=legacy["state"]["resources"].duplicate(true)
    if not valid_state(next) or not _same(_equipment_core(next),legacy["state"]): return deny("D1_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}

const D2_SETUP={"kind":"A14B2D2_TEST_RESEARCH_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2D2_SETUP_89"},"money_add":5000,"items":{"421111001":1,"421000001":5,"421000002":5,"421000003":5,"421000004":5}}
const D2_SEED_TOKEN="01e44b302911f197784a946ca6a9453cef3a75d6fcbb15b05197ad9405a2f121"
const D2_VISIBLE={1221111001:221111001,1221112001:221112001,1221121001:221121001,1221122001:221122001,1221131001:221131001,1221132001:221132001,1221141001:221141001,1221142001:221142001,1221161001:221161001,1221162001:221162001,1222211001:222211001,1222212001:222212001,1222241001:222241001,1222242001:222242001,1222251001:222251001,1222252001:222252001,1223311001:223311001,1223312001:223312001,1223331001:223331001,1223332001:223332001,1223341001:223341001,1223342001:223342001,1223351001:223351001,1223352001:223352001,1223361001:223361001,1223362001:223362001,1224411001:224411001,1224412001:224412001,1224441001:224441001,1224442001:224442001,1224461001:224461001,1224462001:224462001,1225141001:225141001,1225142001:225142001,1225151001:225151001,1225152001:225152001,1225161001:225161001,1225161002:225161002,1225162001:225162001,1225162002:225162002,1226511001:226511001,1226512001:226512001,1226541001:226541001,1226542001:226542001,1226551001:226551001,1226552001:226552001,1226561002:226561002,1226562002:226562002}
func a14b2d2_scope(generation: int) -> bool:
    return generation>=89 and OS.get_environment("JN_O11A14B2D2_EXPLICIT_TEST")=="1" and a14b2d1_scope(generation)
func d2_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["A14B2D2_RESEARCH_ACK_V1",D2_SETUP["kind"]]
func d2_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==D2_SETUP["kind"]: return generation==90 and tx==D2_SETUP["wire"]["tx_id"] and _same(op,D2_SETUP)
    return generation>=90 and tx=="A10B_A14B2D2_RESEARCH_"+str(generation-1)
func d2_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<7: return {}
    if not _integer(packet.get("m_recipe_id"),1,2147483647) or not _integer(packet.get("m_equipFabao_SlotIdx"),200,200) or not _integer(packet.get("m_fabao_to_card_inst_id"),0,0): return {}
    var rid: int=int(packet["m_recipe_id"])
    var spec: Dictionary=B2C_REPLAY.MAKE_RECIPES.get(rid,{})
    if spec.is_empty() or spec.get("upgrade",true) or int(spec.get("material_count",-1))!=0 or spec.get("items",{}).is_empty(): return {}
    if D2_VISIBLE.get(rid,0)!=int(spec["target"]): return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) else {}
func d2_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("D2_REPLAY_SCOPE")
    if op.get("kind")==D2_SETUP["kind"]:
        if not _same(op,D2_SETUP) or int(state["resources"]["m_money"])!=2682 or int(state["resources"]["m_gold"])!=1: return deny("D2_SETUP_STATE")
        var seeded: Dictionary=state.duplicate(true)
        seeded["resources"]["m_money"]+=int(D2_SETUP["money_add"])
        for key in D2_SETUP["items"]:
            if seeded["resources"]["items"].has(key) or seeded["resources"]["chips"].has(key): return deny("D2_SETUP_STOCK")
            seeded["resources"]["items"][key]=D2_SETUP["items"][key]
        if not valid_state(seeded): return deny("D2_SETUP_POST")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_RESEARCH_CONDITIONS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("D2_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2D2_RESEARCH_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002006,9002006) or not w.get("packet") is Dictionary: return deny("D2_WIRE")
    var plan: Dictionary=d2_offer(state,w["packet"])
    if plan.is_empty(): return deny("D2_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    var gain: Dictionary=w["result"]
    var found: int=0
    for gear in core["bag"]:
        if int(gear["m_fabao_inst_id"])!=int(gain["m_item_inst_id"]): continue
        if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("D2_GAIN_SCHEMA")
        gear.erase("m_exp");gear.erase("m_quality_level");found+=1
    if found!=1: return deny("D2_GAIN_COUNT")
    var next: Dictionary=state.duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("D2_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}

func a14b2d3b1_scope(generation: int) -> bool:
    return generation>=91 and OS.get_environment("JN_O11A14B2D3B1_EXPLICIT_TEST")=="1" and a14b2d2_scope(generation)
func d3b1_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")=="A14B2D3B1_ASSISTANT_SALE_ACK_V1"
func d3b1_binding(tx: String,op: Dictionary,generation: int) -> bool:
    return generation>=92 and op.get("wire") is Dictionary and op["wire"].get("tx_id")==tx and tx=="A10B_A14B2D3B1_SALE_"+str(generation-1)
func d3b1_sale_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<13: return {}
    if not _shape(packet,["m_fabao_inst_ids"]) or not packet["m_fabao_inst_ids"] is Array or packet["m_fabao_inst_ids"].is_empty() or packet["m_fabao_inst_ids"].size()>65535: return {}
    var ids: Array=[]
    for raw in packet["m_fabao_inst_ids"]:
        if not _integer(raw,1,4294967295) or ids.has(int(raw)): return {}
        ids.append(int(raw))
    var replay: Dictionary=B2C_REPLAY.new().call("replay",{"version":1,"scope":B2C_REPLAY.RESOURCE_SCOPE,"snapshot":_wire_snapshot(_equipment_core(state)),"responses":[]})
    if not replay.get("ok",false): return {}
    var rows: Array=[]
    for raw in replay["rows"]:
        var row: Dictionary=raw.duplicate(true)
        row["instance_id"]=int(row["fabao"]["m_fabao_inst_id"])
        rows.append(row)
    var sale: RefCounted=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd").new()
    if not sale.call("load_source"): return {}
    var q: Dictionary=sale.call("quote",rows,ids,true)
    if not q.get("ok",false): return {}
    return q
func d3b1_sale_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not _shape(op,["kind","wire"]) or not _shape(op["wire"],["seq","tx_id","request_code","response_code","dest","packet"]): return deny("D3B1_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2D3B1_SALE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1065,1065) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("D3B1_WIRE")
    var q: Dictionary=d3b1_sale_offer(state,w["packet"])
    if q.is_empty(): return deny("D3B1_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var next: Dictionary=state.duplicate(true)
    next["bag"]=legacy["state"]["bag"].duplicate(true);next["resources"]=legacy["state"]["resources"].duplicate(true)
    if not valid_state(next) or not _same(_equipment_core(next),legacy["state"]): return deny("D3B1_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}


const D3B2_KIND="A14B2D3B2_ASSISTANT_UPGRADE_ACK_V1"
const D3B2_SETUP={"kind":"A14B2D3B2_TEST_ASSISTANT_MATERIALS_V1","wire":{"tx_id":"A10B_A14B2D3B2_SETUP_92"},"ids":[714,715,716,717]}
const D3B2_SEED_TOKEN="a85c90fb01cfddb97043067108e4081a1c1c2d6a6151ecaa85a0c599f2d1e517"
func a14b2d3b2_scope(generation: int) -> bool:
    return generation>=92 and OS.get_environment("JN_O11A14B2D3B2_EXPLICIT_TEST")=="1" and a14b2d3b1_scope(generation)
func d3b2_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [D3B2_KIND,D3B2_SETUP["kind"]]
func d3b2_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==D3B2_SETUP["kind"]: return generation==93 and _same(op,D3B2_SETUP)
    return generation>=94 and tx=="A10B_A14B2D3B2_UPGRADE_"+str(generation-1)
func d3b2_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<12: return {}
    if not _integer(packet.get("m_recipe_id"),1237300101,1237300101) or not _integer(packet.get("m_fabao_to_card_inst_id"),0,0) or not _integer(packet.get("m_equipFabao_SlotIdx"),200,200): return {}
    if not packet.get("m_fabao_inst_id") is Array: return {}
    for iid in packet["m_fabao_inst_id"]:
        if not _integer(iid,1,2147483647): return {}
        var loc: Dictionary=_a10b_location(state,int(iid))
        if loc.is_empty() or int(loc["host"])!=0: return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) and plan.get("assistant",false) and int(plan["target"])==237300101 else {}
func d3b2_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("D3B2_REPLAY_SCOPE")
    if op.get("kind")==D3B2_SETUP["kind"]:
        if not _same(op,D3B2_SETUP) or int(state["resources"]["m_money"])!=2742 or int(state["resources"]["m_gold"])!=1: return deny("D3B2_SETUP_STATE")
        var loc: Dictionary=_a10b_location(state,704)
        if loc.is_empty() or int(loc["host"])!=0 or int(loc["gear"]["m_fabao_id"])!=237300001 or int(loc["gear"]["m_level"])!=1: return deny("D3B2_SETUP_PRIMARY")
        var seeded: Dictionary=state.duplicate(true)
        for iid in D3B2_SETUP["ids"]:
            if not _a10b_location(seeded,iid).is_empty(): return deny("D3B2_SETUP_DUPLICATE")
            var gear: Dictionary=loc["gear"].duplicate(true)
            gear["m_fabao_inst_id"]=iid
            seeded["bag"].append(gear)
        if not valid_state(seeded): return deny("D3B2_SETUP_POST")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_ASSISTANT_MATERIALS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("D3B2_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2D3B2_UPGRADE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002006,9002006) or not w.get("packet") is Dictionary: return deny("D3B2_WIRE")
    var plan: Dictionary=d3b2_offer(state,w["packet"])
    if plan.is_empty(): return deny("D3B2_OFFER")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    var gain: Dictionary=w["result"]
    var found: int=0
    for gear in core["bag"]:
        if int(gear["m_fabao_inst_id"])!=int(gain["m_item_inst_id"]): continue
        if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("D3B2_GAIN_SCHEMA")
        gear.erase("m_exp");gear.erase("m_quality_level");found+=1
    if found!=1: return deny("D3B2_GAIN_COUNT")
    var next: Dictionary=state.duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("D3B2_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}


const D3B3_KIND="A14B2D3B3_ASSISTANT_UPGRADE_ACK_V1"
const D3B3_KIND_V2="A14B2D3B3_ASSISTANT_UPGRADE_ACK_V2"
const D3B3_SETUP={"kind":"A14B2D3B3_TEST_ASSISTANT_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2D3B3_SETUP_94"},"move":718,"host":901,"slot":5,"bag":[{"m_fabao_inst_id":719,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":720,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":721,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":722,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":723,"m_fabao_id":237300901,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":609,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0}],"items":{"441000005":2}}
const D3B3_SEED_TOKEN="7e955571f23a591b433afa1bd54ddced17cb99378423e3438447919854805b48"
func a14b2d3b3_scope(generation: int) -> bool:
    return generation>=94 and OS.get_environment("JN_O11A14B2D3B3_EXPLICIT_TEST")=="1" and a14b2d3b2_scope(generation)
func d3b3_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [D3B3_KIND,D3B3_KIND_V2,D3B3_SETUP["kind"]]
func d3b3_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==D3B3_SETUP["kind"]: return generation==95 and _same(op,D3B3_SETUP)
    if tx!="A10B_A14B2D3B3_UPGRADE_"+str(generation-1): return false
    if op.get("kind")==D3B3_KIND: return generation in [96,97]
    return op.get("kind")==D3B3_KIND_V2 and generation>=99
func d3b3_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])<12: return {}
    if not _integer(packet.get("m_recipe_id"),1,2147483647) or not B2C_REPLAY.ASSISTANT_MAKE_RECIPES.has(int(packet["m_recipe_id"])) or not packet.get("m_fabao_inst_id") is Array: return {}
    # Only the primary may be worn; sacrificing equipped secondary assistants remains fenced.
    var ids: Array=packet["m_fabao_inst_id"]
    if ids.is_empty(): return {}
    for i in range(ids.size()):
        if not _integer(ids[i],1,2147483647): return {}
        var loc: Dictionary=_a10b_location(state,int(ids[i]))
        if loc.is_empty() or (i<ids.size()-1 and int(loc["host"])!=0): return {}
    var plan: Dictionary=B2C_REPLAY.new().call("_make_plan",_wire_snapshot(_equipment_core(state)),packet)
    return plan if plan.get("ok",false) and plan.get("assistant",false) else {}
func d3b3_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("D3B3_REPLAY_SCOPE")
    if op.get("kind")==D3B3_SETUP["kind"]:
        if not _same(op,D3B3_SETUP) or int(state["resources"]["m_money"])!=2742 or int(state["resources"]["m_gold"])!=1: return deny("D3B3_SETUP_STATE")
        var seeded: Dictionary=state.duplicate(true)
        var loc: Dictionary=_a10b_location(seeded,718)
        if loc.is_empty() or int(loc["host"])!=0 or int(loc["gear"]["m_fabao_id"])!=237300101: return deny("D3B3_SETUP_PRIMARY")
        var host: Dictionary={}
        for card in seeded["cards"]:
            if int(card["m_card_inst_id"])==901: host=card
        if host.is_empty() or int(host["m_level"])<13: return deny("D3B3_SETUP_HOST")
        for sl in host["m_slots"]:
            if int(sl["m_slot_idx"])==5: return deny("D3B3_SETUP_SLOT")
        var primary: Dictionary=loc["gear"].duplicate(true)
        seeded["bag"].remove_at(int(loc["idx"]))
        host["m_slots"].append({"m_slot_idx":5,"m_fabao":primary})
        for gear in D3B3_SETUP["bag"]:
            if not _a10b_location(seeded,int(gear["m_fabao_inst_id"])).is_empty(): return deny("D3B3_SETUP_DUPLICATE")
            seeded["bag"].append(gear.duplicate(true))
        if seeded["resources"]["items"].has("441000005") or seeded["resources"]["chips"].has("441000005"): return deny("D3B3_SETUP_STOCK")
        seeded["resources"]["items"]["441000005"]=2
        if not valid_state(seeded): return deny("D3B3_SETUP_POST")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_ASSISTANT_CROSS_CONDITIONS"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(op.get("wire"),["seq","tx_id","request_code","response_code","dest","packet","result"]): return deny("D3B3_WIRE")
    var w: Dictionary=op["wire"]
    if not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A14B2D3B3_UPGRADE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1059,1059) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),9002006,9002021) or int(w["response_code"]) not in [9002006,9002021] or not w.get("packet") is Dictionary: return deny("D3B3_WIRE")
    var plan: Dictionary=d3b3_offer(state,w["packet"])
    if plan.is_empty(): return deny("D3B3_OFFER")
    if int(w["response_code"])!=(9002021 if int(plan["host"])>0 else 9002006): return deny("D3B3_LONG_ACK_REQUIRED")
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false): return legacy
    var core: Dictionary=legacy["state"].duplicate(true)
    var gain: Dictionary=w["result"]["m_gain_item"] if int(w["response_code"])==9002021 else w["result"]
    var gain_id: int=int(gain["m_item_inst_id"])
    # The original packet lacks these two legacy-only fields. Only strip on the new row.
    var loc: Dictionary=_a10b_location(core,gain_id)
    if loc.is_empty() or int(loc["host"])!=int(plan["host"]) or (int(plan["host"])>0 and int(loc["pos"])!=int(plan["slot"])): return deny("D3B3_GAIN_OWNER")
    var gear: Dictionary=loc["gear"]
    if not _integer(gear.get("m_exp"),0,0) or not _integer(gear.get("m_quality_level"),0,0): return deny("D3B3_GAIN_SCHEMA")
    gear.erase("m_exp");gear.erase("m_quality_level")
    # SCMaster.GainItem (580-585): activate only the newly gained assistant.
    # V1 remains byte-compatible with the recorded history. V2 uses original gain initialization.
    if op.get("kind")==D3B3_KIND_V2:
        var gain_cfg: Dictionary=_a10b_catalog.call("config","Fabaos",int(gear["m_fabao_id"]))
        if not gain_cfg.get("element_type") in ["xb","yb","tb"] or not _integer(gear.get("m_enchant_level"),0,0): return deny("C1H2_GAIN_INIT_SOURCE")
        gear["m_enchant_level"]=1
    var next: Dictionary=state.duplicate(true)
    var by_id: Dictionary={}
    for raw_card in core["cards"]:
        var iid: String=str(int(raw_card["m_card_inst_id"]))
        if by_id.has(iid): return deny("D3B3_DUP_CARD")
        by_id[iid]=raw_card
    if by_id.size()!=next["cards"].size(): return deny("D3B3_CARD_COUNT")
    for card in next["cards"]:
        var iid: String=str(int(card["m_card_inst_id"]))
        if not by_id.has(iid): return deny("D3B3_CARD_ID")
        var updated: Dictionary=by_id[iid]
        for key in LEGACY_CARD_FIELDS:
            if key!="m_slots" and not _same(card[key],updated.get(key)): return deny("D3B3_CARD_FIELD")
        card["m_slots"]=updated["m_slots"].duplicate(true)
    next["bag"]=core["bag"].duplicate(true);next["resources"]=core["resources"].duplicate(true)
    if not _same(_equipment_core(next),core) or not valid_state(next): return deny("D3B3_FULL_PACKET_PARITY")
    return {"ok":true,"state":next,"event_intents":legacy["event_intents"].duplicate(true),"published":false}



# Single, anchored correction of the two surviving V1 gains in the private V97 journal.
# Never rewrite old records or normalize arbitrary loaded player assets.
const C1H2_SEED="527bc982e3a72bb7cb4e4613f453d57314f0230dcc07ae2ae0ebb359842fcc7b"
const C1H2_REPAIR={"kind":"A14C1H2_ASSISTANT_GAIN_INIT_CORRECTION_V1","wire":{"tx_id":"A10B_A14C1H2_GAIN_INIT_97"},"ids":[724,725]}
func c1h2_repair_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==C1H2_REPAIR["kind"]
func c1h2_repair_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _same(op,C1H2_REPAIR): return deny("C1H2_REPAIR_SCOPE")
    var next: Dictionary=state.duplicate(true)
    for spec in [[724,237300201,602,901,5],[725,247300001,610,0,-1]]:
        var loc: Dictionary=_a10b_location(next,int(spec[0]))
        if loc.is_empty() or int(loc["host"])!=int(spec[3]) or int(loc["pos"])!=int(spec[4]): return deny("C1H2_REPAIR_OWNER")
        var gear: Dictionary=loc["gear"]
        var cfg: Dictionary=_a10b_catalog.call("config","Fabaos",int(gear["m_fabao_id"]))
        if int(gear["m_fabao_id"])!=int(spec[1]) or cfg.get("element_type")!="tb" or int(cfg.get("enchant_prop_id1",0))!=int(spec[2]) or not _integer(gear.get("m_enchant_level"),0,0) or not _integer(gear.get("m_enchant_exp"),0,0) or not _integer(gear.get("m_level"),1,1) or int(gear["m_enchant_prop_id1"])!=int(spec[2]) or int(gear["m_enchant_prop_id2"])!=0 or int(gear["m_enchant_prop_id3"])!=0: return deny("C1H2_REPAIR_FIELDS")
        gear["m_enchant_level"]=1
    if not valid_state(next): return deny("C1H2_REPAIR_POST")
    return {"ok":true,"state":next,"event_intents":["Event_FabaoList_Changed","Event_Card_Changed"],"published":false}

# Stage93B1: private, source-qualified receipt slice. Keep historical replay independent of new UI scope.
const G93_SEED="2db5c48d07bf5842aebe076c54647449a932eb8484f761e21fed106386d2f1c4"
const G93_SETUP={"kind":"STAGE93B1_TEST_FODDER_V1","wire":{"tx_id":"A10B_93B1_SETUP_99"},"cards":[{"m_card_inst_id":906,"m_card_id":111101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]},{"m_card_inst_id":907,"m_card_id":121101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]}]}
const G93_KIND="STAGE93B1_EATCARD_ACK_V1"
func growth93_scope(generation: int) -> bool:
    return generation in [99,100] and OS.get_environment("JN_O13_STAGE93B1_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
func growth93_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [G93_SETUP["kind"],G93_KIND]
func growth93_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op["kind"]==G93_SETUP["kind"]: return generation==100 and tx=="A10B_93B1_SETUP_99"
    return generation==101 and tx=="A10B_93B1_EAT_100"
func growth93_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_card_inst_id","m_target_card_inst_id"]): return {}
    if not _integer(packet.get("m_card_inst_id"),905,905) or not packet.get("m_target_card_inst_id") is Array: return {}
    var ids: Array=packet["m_target_card_inst_id"]
    if ids.is_empty() or ids.size()>2: return {}
    var target: Dictionary=_a10_card(state,905)
    if target.is_empty() or int(target["m_card_id"])!=156502004 or not _integer(target.get("m_level"),1,1) or not _integer(target.get("m_exp"),0,0): return {}
    var cfg: Dictionary=_a10b_catalog.call("config","Cards",156502004)
    if cfg.is_empty() or int(cfg["level_max"])<=1 or int(state["packet_context"]["m_level"])<=1: return {}
    var seen: Array=[];var total: int=0
    for raw in ids:
        if not _integer(raw,906,907): return {}
        var iid: int=int(raw)
        if iid in seen: return {}
        seen.append(iid)
        var c: Dictionary=_a10_card(state,iid)
        if c.is_empty() or c["m_protected"] or not _integer(c["m_level"],1,1) or int(c["m_card_id"])!=(111101001 if iid==906 else 121101001): return {}
        for f in state["forms"]:
            for slot in f["m_slots"]:
                if int(slot["m_card_inst_id"])==iid: return {}
        for domain in ["m_maintain_data","m_waitmaintain_data"]:
            for repair in state["packet_context"][domain]["m_cards"]:
                if int(repair["m_card_inst_id"])==iid: return {}
        var material_cfg: Dictionary=_a10b_catalog.call("config","Cards",int(c["m_card_id"]))
        if material_cfg.is_empty() or material_cfg.get("color") not in ["white","green"] or int(material_cfg.get("exp",0))!=150: return {}
        total+=int(material_cfg["exp"])*int(c["m_level"])
    var cost: int=100*int(target["m_level"])*ids.size()
    if int(state["resources"]["m_money"])<cost: return {}
    # Exact source Levels.lua boundary for this deliberately bounded LV1 / zero-exp slice.
    # The supplied ack is a synthetic receipt, not a recovered authoritative server algorithm.
    return {"cost":cost,"gain_exp":total,"preview_level":2,"preview_exp":total-150,"high_quality":false}
func growth93_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93B1_STATE")
    var next: Dictionary=state.duplicate(true)
    if op["kind"]==G93_SETUP["kind"]:
        if not _same(op,G93_SETUP) or next["cards"].size()!=5 or int(next["resources"]["m_money"])!=2742: return deny("93B1_SETUP_STATE")
        for row in G93_SETUP["cards"]:
            if not _a10_card(next,int(row["m_card_inst_id"])).is_empty(): return deny("93B1_SETUP_DUP")
            next["cards"].append(row.duplicate(true))
        if not valid_state(next): return deny("93B1_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_CARD_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93B1_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not growth93_binding(str(w.get("tx_id","")),op,101) or not _integer(w.get("request_code"),1055,1055) or not _integer(w.get("response_code"),9002010,9002010) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("93B1_WIRE")
    var q: Dictionary=growth93_offer(state,w["packet"])
    if q.is_empty(): return deny("93B1_OFFER")
    # Exactly the audited two-card test receipt; no generalized server simulation.
    if w["packet"]["m_target_card_inst_id"].size()!=2 or not _shape(w.get("result"),["m_new_level","m_new_exp"]) or not _integer(w["result"].get("m_new_level"),2,2) or not _integer(w["result"].get("m_new_exp"),150,150): return deny("93B1_RECEIPT")
    var events: Array=[]
    # SCCard.DelCardBatch -> DelCardFabaos iterates slots backwards, returns each gear.
    for iid in w["packet"]["m_target_card_inst_id"]:
        for idx in range(next["cards"].size()-1,-1,-1):
            var c: Dictionary=next["cards"][idx]
            if int(c["m_card_inst_id"])!=int(iid): continue
            for j in range(c["m_slots"].size()-1,-1,-1):
                next["bag"].append(c["m_slots"][j]["m_fabao"].duplicate(true));events.append("Event_FabaoList_Changed")
            next["cards"].remove_at(idx);break
    events.append("Event_CardList_Changed")
    var main_card: Dictionary=_a10_card(next,905)
    main_card["m_level"]=int(w["result"]["m_new_level"]);main_card["m_exp"]=int(w["result"]["m_new_exp"])
    events.append("Event_CardList_Changed");events.append("Event_Card_Changed")
    next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(q["cost"]);events.append("Event_Money_Changed")
    if not valid_state(next): return deny("93B1_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}

# Stage93C1: exact first Ninghai evolve recipe. No old receipt semantics changed.
const E93_SEED="bd2b48d1e5fa9a088da47ce6d58ba34f7c6a70ad3c1a4d9698686ab665046d54"
const E93_SETUP={"kind":"STAGE93C1_TEST_EVOLVE_STOCK_V1","wire":{"tx_id":"A10B_93C1_SETUP_101"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004.0,"m_card_inst_id":908,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}}
const E93_PACKET={"m_forms":[],"m_make_item":{"m_recipe_id":10987,"m_card_inst_id":[908,905],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0},"m_main_card_inst_id":905}
const E93_KIND="STAGE93C1_EVOLVE_ACK_V1"
func evolve93_scope(generation: int) -> bool:
    return generation in [101,102] and OS.get_environment("JN_O13_STAGE93C1_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
func evolve93_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [E93_SETUP["kind"],E93_KIND]
func evolve93_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op["kind"]==E93_SETUP["kind"]: return generation==102 and tx=="A10B_93C1_SETUP_101" and _same(op,E93_SETUP)
    return generation==103 and tx=="A10B_93C1_EVOLVE_102"
func evolve93_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _same(packet,E93_PACKET): return {}
    var target: Dictionary=_a10_card(state,905)
    var material: Dictionary=_a10_card(state,908)
    if target.is_empty() or material.is_empty() or int(target["m_card_id"])!=156502004 or int(material["m_card_id"])!=156502004: return {}
    if int(target["m_level"])<1 or int(material["m_level"])<1 or int(target["m_NowDamagedState"])==3 or material["m_protected"]: return {}
    for f in state["forms"]:
        for slot in f["m_slots"]:
            if int(slot["m_card_inst_id"])==908: return {} # confirmed form-material branch remains closed
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for repair in state["packet_context"][domain]["m_cards"]:
            if int(repair["m_card_inst_id"]) in [905,908]: return {}
    if int(state["resources"]["m_money"])<3000: return {}
    for key in E93_SETUP["items"]:
        if int(state["resources"]["items"].get(key,0))<5: return {}
    if state["bag"].size()+material["m_slots"].size()>int(state["capacity"]["m_num_fabao_slots"]): return {}
    var cfg: Dictionary=_a10b_catalog.call("config","Cards",156502104)
    if cfg.is_empty(): return {}
    return {"recipe_id":10987,"target_id":156502104,"cost":3000,"items":E93_SETUP["items"].duplicate(true),"material":908,"main":905}
func evolve93_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93C1_STATE")
    var next: Dictionary=state.duplicate(true)
    if op["kind"]==E93_SETUP["kind"]:
        if not _same(op,E93_SETUP) or next["cards"].size()!=5 or int(next["resources"]["m_money"])!=2542 or not _a10_card(next,908).is_empty(): return deny("93C1_SETUP_STATE")
        var main_card: Dictionary=_a10_card(next,905)
        if main_card.is_empty() or int(main_card["m_card_id"])!=156502004 or int(main_card["m_level"])!=2 or int(main_card["m_exp"])!=150: return deny("93C1_SETUP_TARGET")
        for key in E93_SETUP["items"]:
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93C1_SETUP_ITEM")
            next["resources"]["items"][key]=5
        next["resources"]["m_money"]=int(next["resources"]["m_money"])+3000
        next["cards"].append(E93_SETUP["card"].duplicate(true))
        if not valid_state(next): return deny("93C1_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_EVOLVE_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93C1_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not evolve93_binding(str(w.get("tx_id","")),op,103) or not _integer(w.get("request_code"),1164,1164) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("result")!=null or not w.get("packet") is Dictionary: return deny("93C1_WIRE")
    var q: Dictionary=evolve93_offer(state,w["packet"])
    if q.is_empty(): return deny("93C1_OFFER")
    var events: Array=[]
    for idx in range(next["cards"].size()-1,-1,-1):
        var c: Dictionary=next["cards"][idx]
        if int(c["m_card_inst_id"])!=908: continue
        for j in range(c["m_slots"].size()-1,-1,-1):
            next["bag"].append(c["m_slots"][j]["m_fabao"].duplicate(true));events.append("Event_FabaoList_Changed")
        next["cards"].remove_at(idx);break
    events.append("Event_CardList_Changed")
    events.append("Event_FabaoList_Changed") # source DelFabaoBatch(empty) dispatches
    next["resources"]["m_money"]=int(next["resources"]["m_money"])-3000;events.append("Event_Money_Changed")
    var target: Dictionary=_a10_card(next,905)
    target["m_card_id"]=156502104
    events.append("Event_Card_Changed");events.append("Event_CardList_Changed")
    for key in E93_SETUP["items"]:
        var left: int=int(next["resources"]["items"][key])-5
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
        events.append("Event_ItemList_Changed")
    if not valid_state(next): return deny("93C1_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}

# Stage93C3: exact remaining ordinary Ninghai chain, test-only, no marriage admission.
const E93_C3_SEED="85021abcd642f0ab8d8249904ed80f85ec11155bdc986e219ce532288eb41674"
const E93_C3_STEPS=[{"generation":103,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_103"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":909,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_104","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[909,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10988}},"result":null}},"main":156502104,"target":156502204,"recipe_id":10988,"cost":6000,"material":909,"old":[722,363,182],"new":[834,420,211],"name":"宁海号+2","max":70},{"generation":105,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_105"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":910,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_106","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[910,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10989}},"result":null}},"main":156502204,"target":156502304,"recipe_id":10989,"cost":9000,"material":910,"old":[834,420,211],"new":[964,485,244],"name":"宁海号+3","max":75},{"generation":107,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_107"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":911,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_108","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[911,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10990}},"result":null}},"main":156502304,"target":156502404,"recipe_id":10990,"cost":12000,"material":911,"old":[964,485,244],"new":[1112,559,282],"name":"宁海号+4","max":80},{"generation":109,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_109"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":912,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_110","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[912,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10991}},"result":null}},"main":156502404,"target":156502504,"recipe_id":10991,"cost":24000,"material":912,"old":[1112,559,282],"new":[1285,644,327],"name":"宁海号+5","max":85},{"generation":111,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_111"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":913,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_112","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[913,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10992}},"result":null}},"main":156502504,"target":156502604,"recipe_id":10992,"cost":27000,"material":913,"old":[1285,644,327],"new":[1484,745,378],"name":"宁海号+6","max":90},{"generation":113,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_113"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":914,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_114","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[914,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10993}},"result":null}},"main":156502604,"target":156502704,"recipe_id":10993,"cost":30000,"material":914,"old":[1484,745,378],"new":[1715,860,437],"name":"宁海号+7","max":95},{"generation":115,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_115"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":915,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_116","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[915,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10994}},"result":null}},"main":156502704,"target":156502804,"recipe_id":10994,"cost":33000,"material":915,"old":[1715,860,437],"new":[1981,994,503],"name":"宁海号+8","max":99},{"generation":117,"setup":{"kind":"STAGE93C3_TEST_STOCK_V1","wire":{"tx_id":"A10B_93C3_SETUP_117"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":916,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93C3_EVOLVE_118","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[916,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10995}},"result":null}},"main":156502804,"target":156502904,"recipe_id":10995,"cost":36000,"material":916,"old":[1981,994,503],"new":[2288,1147,583],"name":"宁海号+9","max":99},{"cost":3000,"generation":121,"main":156502014,"material":917,"max":99,"name":"宁海号+1","new":[2965,1491,756],"old":[2568,1290,654],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[917,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10997}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_122"}},"recipe_id":10997,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":917,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":3000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_121"}},"target":156502114},{"cost":6000,"generation":123,"main":156502114,"material":918,"max":99,"name":"宁海号+2","new":[3425,1722,872],"old":[2965,1491,756],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[918,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10998}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_124"}},"recipe_id":10998,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":918,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":6000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_123"}},"target":156502214},{"cost":9000,"generation":125,"main":156502214,"material":919,"max":99,"name":"宁海号+3","new":[3956,1988,1009],"old":[3425,1722,872],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[919,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10999}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_126"}},"recipe_id":10999,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":919,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":9000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_125"}},"target":156502314},{"cost":12000,"generation":127,"main":156502314,"material":920,"max":99,"name":"宁海号+4","new":[4570,2298,1166],"old":[3956,1988,1009],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[920,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11000}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_128"}},"recipe_id":11000,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":920,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":12000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_127"}},"target":156502414},{"cost":24000,"generation":129,"main":156502414,"material":921,"max":99,"name":"宁海号+5","new":[5278,2654,1349],"old":[4570,2298,1166],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[921,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11001}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_130"}},"recipe_id":11001,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":921,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":24000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_129"}},"target":156502514},{"cost":27000,"generation":131,"main":156502514,"material":922,"max":99,"name":"宁海号+6","new":[6097,3064,1559],"old":[5278,2654,1349],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[922,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11002}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_132"}},"recipe_id":11002,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":922,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":27000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_131"}},"target":156502614},{"cost":30000,"generation":133,"main":156502614,"material":923,"max":99,"name":"宁海号+7","new":[7043,3538,1801],"old":[6097,3064,1559],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[923,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11003}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_134"}},"recipe_id":11003,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":923,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":30000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_133"}},"target":156502714},{"cost":33000,"generation":135,"main":156502714,"material":924,"max":99,"name":"宁海号+8","new":[8135,4086,2081],"old":[7043,3538,1801],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[924,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11004}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_136"}},"recipe_id":11004,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":924,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":33000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_135"}},"target":156502814},{"cost":36000,"generation":137,"main":156502814,"material":925,"max":99,"name":"宁海号+9","new":[9397,4720,2406],"old":[8135,4086,2081],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[925,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11005}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D1_EVOLVE_138"}},"recipe_id":11005,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":925,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":36000,"wire":{"tx_id":"A10B_93D1_EVOLVE_SETUP_137"}},"target":156502914},{"cost":3000,"generation":141,"main":156502024,"material":926,"max":99,"name":"宁海号+1","new":[12192,6133,3113],"old":[10557,5309,2696],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[926,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11007}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_142"}},"recipe_id":11007,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":926,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":3000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_141"}},"target":156502124},{"cost":6000,"generation":143,"main":156502124,"material":927,"max":99,"name":"宁海号+2","new":[14081,7085,3596],"old":[12192,6133,3113],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[927,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11008}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_144"}},"recipe_id":11008,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":927,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":6000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_143"}},"target":156502224},{"cost":9000,"generation":145,"main":156502224,"material":928,"max":99,"name":"宁海号+3","new":[16265,8184,4153],"old":[14081,7085,3596],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[928,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11009}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_146"}},"recipe_id":11009,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":928,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":9000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_145"}},"target":156502324},{"cost":12000,"generation":147,"main":156502324,"material":929,"max":99,"name":"宁海号+4","new":[18785,9454,4797],"old":[16265,8184,4153],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[929,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11010}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_148"}},"recipe_id":11010,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":929,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":12000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_147"}},"target":156502424},{"cost":24000,"generation":149,"main":156502424,"material":930,"max":99,"name":"宁海号+5","new":[21696,10920,5541],"old":[18785,9454,4797],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[930,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11011}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_150"}},"recipe_id":11011,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":930,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":24000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_149"}},"target":156502524},{"cost":27000,"generation":151,"main":156502524,"material":931,"max":99,"name":"宁海号+6","new":[25059,12613,6400],"old":[21696,10920,5541],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[931,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11012}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_152"}},"recipe_id":11012,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":931,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":27000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_151"}},"target":156502624},{"cost":30000,"generation":153,"main":156502624,"material":932,"max":99,"name":"宁海号+7","new":[28944,14568,7393],"old":[25059,12613,6400],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[932,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11013}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_154"}},"recipe_id":11013,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":932,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":30000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_153"}},"target":156502724},{"cost":33000,"generation":155,"main":156502724,"material":933,"max":99,"name":"宁海号+8","new":[33432,16826,8539],"old":[28944,14568,7393],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[933,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11014}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_156"}},"recipe_id":11014,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":933,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":33000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_155"}},"target":156502824},{"cost":36000,"generation":157,"main":156502824,"material":934,"max":99,"name":"宁海号+9","new":[38613,19433,9862],"old":[33432,16826,8539],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[934,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11015}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_158"}},"recipe_id":11015,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":934,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":36000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_157"}},"target":156502924}]
func evolve93_c3_scope(generation: int) -> bool:
    return ((generation>=103 and generation<=118 and OS.get_environment("JN_O13_STAGE93C3_EXPLICIT_TEST")=="1") or (generation>=121 and generation<=138 and OS.get_environment("JN_O13_STAGE93D1_EXPLICIT_TEST")=="1") or (generation>=141 and generation<=158 and OS.get_environment("JN_O13_STAGE93D2_EXPLICIT_TEST")=="1")) and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
func evolve93_c3_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93C3_TEST_STOCK_V1","STAGE93C3_EVOLVE_ACK_V1"]
func evolve93_c3_spec(generation: int) -> Dictionary:
    for step in E93_C3_STEPS:
        if int(step["generation"])+1==generation: return step.duplicate(true)
    return {}
func evolve93_c3_setup(generation: int) -> Dictionary:
    for step in E93_C3_STEPS:
        if int(step["generation"])==generation: return step["setup"].duplicate(true)
    return {}
func evolve93_c3_binding(tx: String,op: Dictionary,generation: int) -> bool:
    for step in E93_C3_STEPS:
        if int(step["generation"])+1==generation and tx==step["setup"]["wire"]["tx_id"]: return _same(op,step["setup"])
        if int(step["generation"])+2==generation and tx==step["op"]["wire"]["tx_id"]: return _same(op,step["op"])
    return false
func evolve93_c3_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return {}
    for step in E93_C3_STEPS:
        if not _same(packet,step["op"]["wire"]["packet"]): continue
        var target: Dictionary=_a10_card(state,905)
        var iid: int=int(step["material"])
        var material: Dictionary=_a10_card(state,iid)
        if target.is_empty() or material.is_empty() or int(target["m_card_id"])!=int(step["main"]) or int(material["m_card_id"])!=156502004: return {}
        if int(target["m_level"])<1 or int(material["m_level"])<1 or int(target["m_NowDamagedState"])==3 or material["m_protected"]: return {}
        for f in state["forms"]:
            for slot in f["m_slots"]:
                if int(slot["m_card_inst_id"])==iid: return {}
        for domain in ["m_maintain_data","m_waitmaintain_data"]:
            for repair in state["packet_context"][domain]["m_cards"]:
                if int(repair["m_card_inst_id"]) in [905,iid]: return {}
        if int(state["resources"]["m_money"])<int(step["cost"]): return {}
        for key in step["setup"]["items"]:
            if int(state["resources"]["items"].get(key,0))<5: return {}
        if state["bag"].size()+material["m_slots"].size()>int(state["capacity"]["m_num_fabao_slots"]): return {}
        var cfg: Dictionary=_a10b_catalog.call("config","Cards",int(step["target"]))
        if cfg.is_empty(): return {}
        return {"recipe_id":step["recipe_id"],"target_id":step["target"],"cost":step["cost"],"items":step["setup"]["items"].duplicate(true),"material":iid,"main":905}
    return {}
func evolve93_c3_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93C3_STATE")
    var next: Dictionary=state.duplicate(true)
    for step in E93_C3_STEPS:
        if _same(op,step["setup"]):
            var target: Dictionary=_a10_card(next,905)
            if target.is_empty() or int(target["m_card_id"])!=int(step["main"]) or int(target["m_level"])!=2 or int(target["m_exp"])!=150 or next["cards"].size()!=5 or int(next["resources"]["m_money"])!=2542 or not _a10_card(next,int(step["material"])).is_empty(): return deny("93C3_SETUP_STATE")
            for key in step["setup"]["items"]:
                if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93C3_SETUP_ITEM")
                next["resources"]["items"][key]=5
            next["resources"]["m_money"]=int(next["resources"]["m_money"])+int(step["cost"])
            next["cards"].append(step["setup"]["card"].duplicate(true))
            if not valid_state(next): return deny("93C3_SETUP_POST")
            return {"ok":true,"state":next,"event_intents":["TEST_ONLY_EVOLVE_STOCK"],"published":false}
        if not _same(op,step["op"]): continue
        var q: Dictionary=evolve93_c3_offer(state,op["wire"]["packet"])
        if q.is_empty(): return deny("93C3_OFFER")
        var events: Array=[]
        for idx in range(next["cards"].size()-1,-1,-1):
            var c: Dictionary=next["cards"][idx]
            if int(c["m_card_inst_id"])!=int(step["material"]): continue
            for j in range(c["m_slots"].size()-1,-1,-1):
                next["bag"].append(c["m_slots"][j]["m_fabao"].duplicate(true));events.append("Event_FabaoList_Changed")
            next["cards"].remove_at(idx);break
        events.append("Event_CardList_Changed");events.append("Event_FabaoList_Changed")
        next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(step["cost"]);events.append("Event_Money_Changed")
        var target: Dictionary=_a10_card(next,905)
        target["m_card_id"]=int(step["target"])
        events.append("Event_Card_Changed");events.append("Event_CardList_Changed")
        for key in step["setup"]["items"]:
            var left: int=int(next["resources"]["items"][key])-5
            if left==0: next["resources"]["items"].erase(key)
            else: next["resources"]["items"][key]=left
            events.append("Event_ItemList_Changed")
        if not valid_state(next): return deny("93C3_POST_STATE")
        return {"ok":true,"state":next,"event_intents":events,"published":false}
    return deny("93C3_OP")

# Stage93D1: source SCCardMarry engagement, empty material-card list, zero money.
const M93_D1_SEED="a9cfbf1db743194855ee227aeb0daf008f9f63745ee0cffbfdd4492e7c7ce8a7"
const M93_D1_SETUP={"kind":"STAGE93D1_TEST_ENGAGEMENT_STOCK_V1","wire":{"tx_id":"A10B_93D1_SETUP_119"},"items":{"520000001":1,"520000002":1}}
const M93_D1_ACK={"kind":"STAGE93D1_ENGAGEMENT_ACK_V1","wire":{"tx_id":"A10B_93D1_MARRY_120","request_code":1164,"response_code":1,"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10996}},"result":null}}
func marry93_d1_scope(generation: int) -> bool:
    return generation in [119,120] and OS.get_environment("JN_O13_STAGE93D1_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
func marry93_d1_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [M93_D1_SETUP["kind"],M93_D1_ACK["kind"]]
func marry93_d1_binding(tx: String,op: Dictionary,generation: int) -> bool:
    return (generation==120 and tx==M93_D1_SETUP["wire"]["tx_id"] and _same(op,M93_D1_SETUP)) or (generation==121 and tx==M93_D1_ACK["wire"]["tx_id"] and _same(op,M93_D1_ACK))
func marry93_d1_setup() -> Dictionary:
    return M93_D1_SETUP.duplicate(true)
func marry93_d1_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _same(packet,M93_D1_ACK["wire"]["packet"]): return {}
    var c: Dictionary=_a10_card(state,905)
    if c.is_empty() or int(c["m_card_id"])!=156502904 or int(c["m_level"])<1 or int(c["m_NowDamagedState"])==3: return {}
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for repair in state["packet_context"][domain]["m_cards"]:
            if int(repair["m_card_inst_id"])==905: return {}
    for key in M93_D1_SETUP["items"]:
        if int(state["resources"]["items"].get(key,0))<1: return {}
    if _a10b_catalog.call("config","Cards",156502014).is_empty(): return {}
    return {"recipe_id":10996,"target_id":156502014,"cost":0,"items":M93_D1_SETUP["items"].duplicate(true),"main":905}
func marry93_d1_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D1_STATE")
    var next: Dictionary=state.duplicate(true)
    var c: Dictionary=_a10_card(next,905)
    if c.is_empty() or int(c["m_card_id"])!=156502904 or int(c["m_level"])!=2 or int(c["m_exp"])!=150: return deny("93D1_CARD")
    if _same(op,M93_D1_SETUP):
        for key in M93_D1_SETUP["items"]:
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93D1_SETUP_ITEM")
            next["resources"]["items"][key]=1
        if not valid_state(next): return deny("93D1_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_ENGAGEMENT_STOCK"],"published":false}
    if not _same(op,M93_D1_ACK) or marry93_d1_offer(state,op["wire"]["packet"]).is_empty(): return deny("93D1_OFFER")
    c["m_card_id"]=156502014
    for key in M93_D1_SETUP["items"]:
        var left: int=int(next["resources"]["items"][key])-1
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
    if not valid_state(next): return deny("93D1_POST")
    # SCBaseInfo.AddMoney(0) returns without dispatching a money event.
    return {"ok":true,"state":next,"event_intents":["Event_CardList_Changed","Event_FabaoList_Changed","Event_Card_Changed","Event_CardList_Changed","Event_ItemList_Changed","Event_ItemList_Changed"],"published":false}

# Stage93D2: source SCCardMarry wedding, empty material-card list, zero money.
const M93_D2_SEED="3757aca791ec3a2f27031453c8a85d8a94a8b0922f256de9a7431b198387925f"
const M93_D2_SETUP={"items":{"530000001":1,"530000002":1},"kind":"STAGE93D2_TEST_WEDDING_STOCK_V1","wire":{"tx_id":"A10B_93D2_SETUP_139"}}
const M93_D2_ACK={"kind":"STAGE93D2_WEDDING_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11006}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_MARRY_140"}}
func marry93_d2_scope(generation: int) -> bool:
    return generation in [139,140] and OS.get_environment("JN_O13_STAGE93D2_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
func marry93_d2_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [M93_D2_SETUP["kind"],M93_D2_ACK["kind"]]
func marry93_d2_binding(tx: String,op: Dictionary,generation: int) -> bool:
    return (generation==140 and tx==M93_D2_SETUP["wire"]["tx_id"] and _same(op,M93_D2_SETUP)) or (generation==141 and tx==M93_D2_ACK["wire"]["tx_id"] and _same(op,M93_D2_ACK))
func marry93_d2_setup() -> Dictionary:
    return M93_D2_SETUP.duplicate(true)
func marry93_d2_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _same(packet,M93_D2_ACK["wire"]["packet"]): return {}
    var c: Dictionary=_a10_card(state,905)
    if c.is_empty() or int(c["m_card_id"])!=156502914 or int(c["m_level"])<1 or int(c["m_NowDamagedState"])==3: return {}
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for repair in state["packet_context"][domain]["m_cards"]:
            if int(repair["m_card_inst_id"])==905: return {}
    for key in M93_D2_SETUP["items"]:
        if int(state["resources"]["items"].get(key,0))<1: return {}
    if _a10b_catalog.call("config","Cards",156502024).is_empty(): return {}
    return {"recipe_id":11006,"target_id":156502024,"cost":0,"items":M93_D2_SETUP["items"].duplicate(true),"main":905}
func marry93_d2_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D2_STATE")
    var next: Dictionary=state.duplicate(true)
    var c: Dictionary=_a10_card(next,905)
    if c.is_empty() or int(c["m_card_id"])!=156502914 or int(c["m_level"])!=2 or int(c["m_exp"])!=150: return deny("93D2_CARD")
    if _same(op,M93_D2_SETUP):
        for key in M93_D2_SETUP["items"]:
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93D2_SETUP_ITEM")
            next["resources"]["items"][key]=1
        if not valid_state(next): return deny("93D2_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_WEDDING_STOCK"],"published":false}
    if not _same(op,M93_D2_ACK) or marry93_d2_offer(state,op["wire"]["packet"]).is_empty(): return deny("93D2_OFFER")
    c["m_card_id"]=156502024
    for key in M93_D2_SETUP["items"]:
        var left: int=int(next["resources"]["items"][key])-1
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
    if not valid_state(next): return deny("93D2_POST")
    # SCBaseInfo.AddMoney(0) returns without dispatching a money event.
    return {"ok":true,"state":next,"event_intents":["Event_CardList_Changed","Event_FabaoList_Changed","Event_Card_Changed","Event_CardList_Changed","Event_ItemList_Changed","Event_ItemList_Changed"],"published":false}

const G93_D4_SEED="cf38c959ecc5e9244f377d6361348c7cd1f62bd37ab7e61ef16271e293c178f6"
const G93_D4_INDEX="res://legacy_ui/original_brain/STAGE93D4_GROWTH_INDEX_V1.json"
const G93_D4_INDEX_HASH="660a605a07f1ab0c748599798ad00794a3c62abad177cdb29f3830aeb69031fd"
# Stage93D4: immutable original ordinary/blue recipe index. Special chains not admitted.
var _growth93_d4_index: Dictionary={}
func growth93_d4_index() -> Dictionary:
    if _growth93_d4_index.is_empty():
        if FileAccess.get_sha256(G93_D4_INDEX)!=G93_D4_INDEX_HASH: return {}
        var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(G93_D4_INDEX))
        if not raw is Dictionary or not raw.get("rows") is Dictionary or raw["rows"].size()!=1694: return {}
        _growth93_d4_index=raw
    return _growth93_d4_index
func growth93_d4_scope(generation: int) -> bool:
    if _r10c_b9_live() and generation>=218 and generation<_journal_limit(): return true
    var admitted: bool=generation>=159 and OS.get_environment("JN_O13_STAGE93D4_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and a14b2d3b3_scope(generation)
    if not admitted: return false
    if generation<256: return true
    return generation>=256 and generation<270 and t5b3d_scope()
func growth93_d4_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D4_TEST_STOCK_V1","STAGE93D4_GROWTH_ACK_V1"]
func growth93_d4_binding(tx: String,op: Dictionary,generation: int,historical: bool=false) -> bool:
    if _r10c_b9_live() and not historical and generation>=218 and op.get("kind")=="STAGE93D4_GROWTH_ACK_V1": return tx=="A10B_93D4_GROW_"+str(generation-1)
    if generation<160 or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if t5b3d_scope() and not historical and generation<252: return false
    if t5b3d_scope() and generation>=252:
        var wedding_step: Dictionary=t5b3d_step(generation-1)
        if wedding_step.is_empty(): return false
        if generation==int(wedding_step["gen"])+1: return tx==wedding_step["stock"]["wire"]["tx_id"] and _same(op,wedding_step["stock"])
        return generation==int(wedding_step["gen"])+2 and tx=="A10B_T5B3D_GROW_"+str(generation-1) and op.get("kind")=="STAGE93D4_GROWTH_ACK_V1" and _same(op["wire"].get("packet"),wedding_step["packet"])
    if (t5b3c_scope() or (historical and t5b3d_scope() and a14b_scope_path(_root))) and generation>=214 and generation<=251:
        var step: Dictionary=_t5b3dh_c_step(generation-1)
        if step.is_empty(): return false
        if generation==int(step["gen"])+1: return tx==step["stock"]["wire"]["tx_id"] and _same(op,step["stock"])
        return generation==int(step["gen"])+2 and tx=="A10B_T5B3C_GROW_"+str(generation-1) and op.get("kind")=="STAGE93D4_GROWTH_ACK_V1" and _same(op["wire"].get("packet"),step["packet"])
    if tx.begins_with("A10B_T5B3C_") or (t5b3c_scope() and generation>=214): return false
    if t5b3b_scope() and generation>=212:
        if generation==212: return tx==T5B3B_STOCK["wire"]["tx_id"] and _same(op,T5B3B_STOCK)
        return generation==213 and tx=="A10B_T5B3B_GROW_212" and op.get("kind")=="STAGE93D4_GROWTH_ACK_V1" and _same(op["wire"].get("packet"),T5B3B_PACKET)
    if tx.begins_with("A10B_T5B3B_"): return false
    if op.get("kind")=="STAGE93D4_TEST_STOCK_V1":
        var spec: Dictionary=growth93_d4_index().get("test_plans",{}).get(tx,{})
        return not spec.is_empty() and tx=="A10B_93D4_STOCK_"+str(int(op.get("main",0)))+"_"+str(generation-1) and _same(op,spec)
    return op.get("kind")=="STAGE93D4_GROWTH_ACK_V1" and tx=="A10B_93D4_GROW_"+str(generation-1)
func growth93_d4_spec(cfg: int) -> Dictionary:
    var ix: Dictionary=growth93_d4_index()
    return ix.get("rows",{}).get(str(int(ix.get("by_main",{}).get(str(cfg),0))),{}).duplicate(true)
func growth93_d4_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_forms","m_main_card_inst_id","m_make_item"]): return {}
    if not _same(packet["m_forms"],[]) or not _integer(packet["m_main_card_inst_id"],1,4294967295): return {}
    var iid: int=int(packet["m_main_card_inst_id"])
    var main_card: Dictionary=_a10_card(state,iid)
    if main_card.is_empty() or int(main_card["m_NowDamagedState"])==3: return {}
    var spec: Dictionary=growth93_d4_spec(int(main_card["m_card_id"]))
    if spec.is_empty() or int(main_card["m_level"])<int(spec["main_level"]) or int(main_card["m_level"])>int(spec["cap"]): return {}
    var mk: Variant=packet["m_make_item"]
    if not _shape(mk,["m_card_inst_id","m_equipFabao_SlotIdx","m_fabao_inst_id","m_fabao_to_card_inst_id","m_recipe_id"]): return {}
    if not _integer(mk["m_recipe_id"],int(spec["recipe_id"]),int(spec["recipe_id"])) or not _integer(mk["m_equipFabao_SlotIdx"],200,200) or not _integer(mk["m_fabao_to_card_inst_id"],0,0) or not _same(mk["m_fabao_inst_id"],[]): return {}
    var ids: Variant=mk["m_card_inst_id"]
    var material_id: int=0
    if int(spec["material_cfg"])!=0:
        if not ids is Array or ids.size()!=2 or not _integer(ids[0],1,4294967295) or not _integer(ids[1],iid,iid): return {}
        material_id=int(ids[0])
        if material_id==iid: return {}
        var material: Dictionary=_a10_card(state,material_id)
        if material.is_empty() or int(material["m_card_id"])!=int(spec["material_cfg"]) or int(material["m_level"])<int(spec["material_level"]) or material["m_protected"]: return {}
        for f in state["forms"]:
            for slot in f["m_slots"]:
                if int(slot["m_card_inst_id"])==material_id: return {}
        if state["bag"].size()+material["m_slots"].size()>int(state["capacity"]["m_num_fabao_slots"]): return {}
    elif not _same(ids,[iid]): return {}
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for repair in state["packet_context"][domain]["m_cards"]:
            if int(repair["m_card_inst_id"]) in [iid,material_id]: return {}
    if int(state["resources"]["m_money"])<int(spec["money"]): return {}
    for key in spec["items"]:
        if int(state["resources"]["items"].get(key,0))<int(spec["items"][key]): return {}
    if _a10b_catalog.call("config","Cards",int(spec["target"])).is_empty(): return {}
    spec["main_iid"]=iid;spec["material_iid"]=material_id
    return spec
func growth93_d4_setup(tx: String) -> Dictionary:
    if tx.begins_with("A10B_T5B3D_STOCK_"):
        if not t5b3d_scope(): return {}
        for wedding_step in T5B3D_STEPS:
            if tx==wedding_step["stock"]["wire"]["tx_id"]: return wedding_step["stock"].duplicate(true)
        return {}
    if tx.begins_with("A10B_T5B3C_STOCK_"):
        if not (t5b3c_scope() or _t5b3dh_history_replay): return {}
        for step in T5B3C_STEPS:
            if tx==step["stock"]["wire"]["tx_id"]: return step["stock"].duplicate(true)
        return {}
    if tx==T5B3B_STOCK["wire"]["tx_id"]:
        return T5B3B_STOCK.duplicate(true) if t5b3b_scope() else {}
    return growth93_d4_index().get("test_plans",{}).get(tx,{}).duplicate(true)
func growth93_d4_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D4_STATE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind")=="STAGE93D4_TEST_STOCK_V1":
        var tx: String=str(op.get("wire",{}).get("tx_id",""))
        var plan: Dictionary=growth93_d4_setup(tx)
        if plan.is_empty() or not _same(plan,op): return deny("93D4_STOCK_PLAN")
        var money_before: int=1742 if (tx==T5B3B_STOCK["wire"]["tx_id"] and t5b3b_scope()) or (tx.begins_with("A10B_T5B3C_STOCK_") and (t5b3c_scope() or _t5b3dh_history_replay)) or (tx.begins_with("A10B_T5B3D_STOCK_") and t5b3d_scope()) else 2542
        if next["cards"].size()+plan["cards"].size()>int(next["capacity"]["m_num_card_slots"]) or int(next["resources"]["m_money"])!=money_before: return deny("93D4_STOCK_CAP")
        for new_card in plan["cards"]:
            if not _a10_card(next,int(new_card["m_card_inst_id"])).is_empty(): return deny("93D4_STOCK_ID")
            next["cards"].append(new_card.duplicate(true))
        var target_card: Dictionary=_a10_card(next,int(plan["main"]))
        if target_card.is_empty() or int(growth93_d4_spec(int(target_card["m_card_id"])).get("recipe_id",0))!=int(plan["recipe_id"]): return deny("93D4_STOCK_TARGET")
        for key in plan["items"]:
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93D4_STOCK_ITEM")
            next["resources"]["items"][key]=int(plan["items"][key])
        next["resources"]["m_money"]=int(next["resources"]["m_money"])+int(plan["money"])
        if not valid_state(next): return deny("93D4_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_GENERIC_GROWTH_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93D4_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),1164,1164) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("result")!=null or not w.get("packet") is Dictionary: return deny("93D4_WIRE")
    var q: Dictionary=growth93_d4_offer(state,w["packet"])
    if q.is_empty(): return deny("93D4_OFFER")
    var events: Array=[]
    if int(q["material_iid"])!=0:
        for idx in range(next["cards"].size()-1,-1,-1):
            var consumed: Dictionary=next["cards"][idx]
            if int(consumed["m_card_inst_id"])!=int(q["material_iid"]): continue
            for slot_idx in range(consumed["m_slots"].size()-1,-1,-1):
                next["bag"].append(consumed["m_slots"][slot_idx]["m_fabao"].duplicate(true));events.append("Event_FabaoList_Changed")
            next["cards"].remove_at(idx);break
    events.append("Event_CardList_Changed");events.append("Event_FabaoList_Changed")
    if int(q["money"])!=0:
        next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(q["money"]);events.append("Event_Money_Changed")
    var main_card: Dictionary=_a10_card(next,int(q["main_iid"]))
    main_card["m_card_id"]=int(q["target"])
    events.append("Event_Card_Changed");events.append("Event_CardList_Changed")
    # Source order is numeric for these ordinary material lists.
    var item_keys: Array=q["items"].keys();item_keys.sort()
    for key in item_keys:
        var left: int=int(next["resources"]["items"][key])-int(q["items"][key])
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
        events.append("Event_ItemList_Changed")
    if not valid_state(next): return deny("93D4_POST")
    return {"ok":true,"state":next,"event_intents":events,"published":false}

# D6E: original 2001/9009220 receipt. No real transport or server RNG.
const H93_E_CORES={148101001:648101001,148101002:648101002,148201001:648201001,148201002:648201002,148301001:648301001,148301002:648301002}
const H93_E_EMPTY={"m_target_item_id":0,"m_quantity":0,"m_begin_time":0}
const H93_E_STOCK={"kind":"STAGE93D6E_TEST_HATCH_STOCK_V1","wire":{"tx_id":"A10B_93D6E_SETUP_159"}}
func hatch93_e_scope(generation: int) -> bool:
    return generation>=159 and generation<256 and OS.get_environment("JN_O13_STAGE93D6E_EXPLICIT_TEST")=="1" and growth93_d4_scope(generation)
func hatch93_e_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6E_TEST_HATCH_STOCK_V1","STAGE93D6E_HATCH_BEGIN_ACK_V1"]
func hatch93_e_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==H93_E_STOCK["kind"]: return generation==160 and _same(op,H93_E_STOCK)
    return generation>=161 and tx=="A10B_93D6E_BEGIN_"+str(generation-1)
func hatch93_e_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_target_item_id","m_soul_quantity"]): return {}
    if not _integer(packet["m_target_item_id"],1,4294967295) or not _integer(packet["m_soul_quantity"],3,3): return {}
    var target: int=int(packet["m_target_item_id"])
    if not H93_E_CORES.has(target) or not _same(state["packet_context"]["m_hatch_info"],H93_E_EMPTY): return {}
    var core: String=str(H93_E_CORES[target])
    if int(state["resources"]["items"].get(core,0))<3 or state["resources"]["chips"].has(core): return {}
    return {"core":core,"target":target,"quantity":3}
func hatch93_e_status(state: Dictionary,server_now: int) -> Dictionary:
    if server_now<0 or server_now>4294967295: return {}
    var hatch: Dictionary=state["packet_context"]["m_hatch_info"]
    if _same(hatch,H93_E_EMPTY): return {"phase":"IDLE","remaining":0}
    if not H93_E_CORES.has(int(hatch["m_target_item_id"])) or int(hatch["m_begin_time"])<=0: return {"phase":"UNSUPPORTED","remaining":0}
    var remaining: int=maxi(0,int(hatch["m_begin_time"])+3600-server_now)
    return {"phase":"READY" if remaining==0 else "INCUBATING","remaining":remaining}
func hatch93_e_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6E_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D6E_STATE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind")==H93_E_STOCK["kind"]:
        if not _same(op,H93_E_STOCK) or not _same(state["packet_context"]["m_hatch_info"],{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011}) or next["resources"]["items"].has("648201002") or next["resources"]["chips"].has("648201002"): return deny("93D6E_STOCK_PRESTATE")
        next["packet_context"]["m_hatch_info"]=H93_E_EMPTY.duplicate(true)
        next["resources"]["items"]["648201002"]=3
        if not valid_state(next): return deny("93D6E_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_MAGIC_HATCH_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93D6E_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),2001,2001) or not _integer(w.get("response_code"),9009220,9009220) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("93D6E_WIRE")
    var q: Dictionary=hatch93_e_offer(state,w["packet"])
    if q.is_empty(): return deny("93D6E_OFFER")
    var result: Variant=w.get("result")
    if not _shape(result,["m_target_item_id","m_quantity","m_begin_time"]) or not _integer(result.get("m_target_item_id"),int(q["target"]),int(q["target"])) or not _integer(result.get("m_quantity"),0,65535) or not _integer(result.get("m_begin_time"),1,4294967295): return deny("93D6E_ACK")
    var key: String=q["core"]
    var left: int=int(next["resources"]["items"][key])-3
    if left==0: next["resources"]["items"].erase(key)
    else: next["resources"]["items"][key]=left
    next["packet_context"]["m_hatch_info"]=result.duplicate(true)
    if not valid_state(next): return deny("93D6E_POST")
    return {"ok":true,"state":next,"event_intents":["Event_ItemList_Changed"],"published":false}

# D6F: source 2003/9002006, private receipt witness only. Book projection remains unresolved.
const H93_F_SEED="87bdf5a29e0f221489bf0387b91d85a15547ad60ff3139ebfbb08e56c3829cd4"
const H93_F_STATS={148101001:[6750,316,5],148101002:[900,90,5],148201001:[1800,90,5],148201002:[1620,81,5],148301001:[5400,270,5],148301002:[2250,114,5]}
func hatch93_f_scope(generation: int) -> bool:
    return generation>=161 and OS.get_environment("JN_O13_STAGE93D6F_EXPLICIT_TEST")=="1" and hatch93_e_scope(generation)
func hatch93_f_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")=="STAGE93D6F_HATCH_CLAIM_ACK_V1"
func hatch93_f_binding(tx: String,op: Dictionary,generation: int) -> bool:
    return generation>=162 and op.get("wire") is Dictionary and op["wire"].get("tx_id")==tx and tx=="A10B_93D6F_CLAIM_"+str(generation-1)
func hatch93_f_offer(state: Dictionary,packet: Dictionary,server_now: int) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_target_item_id"]): return {}
    if not _integer(packet["m_target_item_id"],1,4294967295): return {}
    var target: int=int(packet["m_target_item_id"])
    if not H93_F_STATS.has(target) or int(state["packet_context"]["m_hatch_info"]["m_target_item_id"])!=target: return {}
    if hatch93_e_status(state,server_now).get("phase")!="READY" or state["cards"].size()>=int(state["capacity"]["m_num_card_slots"]): return {}
    return {"target":target,"server_now":server_now}
func hatch93_f_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6F_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6E_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1": return deny("93D6F_SCOPE")
    if not _shape(op,["kind","wire"]): return deny("93D6F_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result","server_now"]) or not _integer(w.get("request_code"),2003,2003) or not _integer(w.get("response_code"),9002006,9002006) or not _integer(w.get("dest"),122,122) or not _integer(w.get("server_now"),1,4294967295) or not w.get("packet") is Dictionary: return deny("93D6F_WIRE")
    var q: Dictionary=hatch93_f_offer(state,w["packet"],int(w["server_now"]))
    if q.is_empty(): return deny("93D6F_OFFER")
    var result: Variant=w.get("result")
    var stat: Array=H93_F_STATS[int(q["target"])]
    if not _shape(result,["m_type","m_item_id","m_item_inst_id","m_level"]) or not _integer(result.get("m_type"),0,0) or not _integer(result.get("m_item_id"),int(q["target"]),int(q["target"])) or not _integer(result.get("m_item_inst_id"),1,4294967295) or not _integer(result.get("m_level"),1,int(stat[2])): return deny("93D6F_ACK")
    var iid: int=int(result["m_item_inst_id"])
    if not _a10_card(state,iid).is_empty(): return deny("93D6F_DUPLICATE_INSTANCE")
    var lv: int=int(result["m_level"])
    var hp: int=int(stat[0])+lv*int(stat[1])
    var next: Dictionary=state.duplicate(true)
    next["cards"].append({"m_card_id":int(q["target"]),"m_card_inst_id":iid,"m_level":lv,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":hp,"m_NowMaxHp":hp,"m_NowDamagedState":0,"m_slots":[]})
    next["packet_context"]["m_hatch_info"]=H93_E_EMPTY.duplicate(true)
    if not valid_state(next): return deny("93D6F_POST")
    return {"ok":true,"state":next,"event_intents":["Event_CardList_Changed"],"published":false}

# D6G: original mutation receipt, no local random roll. Private acceptance subset only.
const H93_G_SEED="cf1cf4cb16fd585e1487147827319439856032576d28d0acd2a6284aa06ef2d6"
const H93_G_STOCK={"kind":"STAGE93D6G_TEST_MUTATION_STOCK_V1","wire":{"tx_id":"A10B_93D6G_SETUP_162"}}
func hatch93_g_scope(generation: int) -> bool:
    return generation>=162 and OS.get_environment("JN_O13_STAGE93D6G_EXPLICIT_TEST")=="1" and hatch93_f_scope(generation)
func hatch93_g_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [H93_G_STOCK["kind"],"STAGE93D6G_HATCH_MUTATION_ACK_V1"]
func hatch93_g_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==H93_G_STOCK["kind"]: return generation==163 and _same(op,H93_G_STOCK)
    return generation>=165 and tx=="A10B_93D6G_MUTATE_"+str(generation-1)
func hatch93_g_offer(state: Dictionary,packet: Dictionary,server_now: int) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_item_id","m_quantity"]): return {}
    if not _integer(packet.get("m_item_id"),6073,6073) or not _integer(packet.get("m_quantity"),1,6): return {}
    var hatch: Dictionary=state["packet_context"]["m_hatch_info"]
    if int(hatch["m_quantity"])!=0 or server_now<int(hatch["m_begin_time"]) or hatch93_e_status(state,server_now).get("phase")!="INCUBATING": return {}
    var n: int=int(packet["m_quantity"])
    if int(state["resources"]["items"].get("6073",0))<n or state["resources"]["chips"].has("6073"): return {}
    return {"quantity":n,"display_percent":n*5,"target":int(hatch["m_target_item_id"]),"begin_time":int(hatch["m_begin_time"])}
func hatch93_g_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6F_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D6G_SCOPE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind")==H93_G_STOCK["kind"]:
        if not _same(op,H93_G_STOCK) or not _same(state["packet_context"]["m_hatch_info"],H93_E_EMPTY): return deny("93D6G_STOCK_PRE")
        for key in ["6073","648201002"]:
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93D6G_STOCK_PRESENT")
        next["resources"]["items"]["6073"]=6
        next["resources"]["items"]["648201002"]=3
        if not valid_state(next): return deny("93D6G_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_MAGIC_MUTATION_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93D6G_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result","server_now"]) or not _integer(w.get("request_code"),2002,2002) or not _integer(w.get("response_code"),9009220,9009220) or not _integer(w.get("dest"),122,122) or not _integer(w.get("server_now"),1,4294967295) or not w.get("packet") is Dictionary: return deny("93D6G_WIRE")
    var q: Dictionary=hatch93_g_offer(state,w["packet"],int(w["server_now"]))
    if q.is_empty(): return deny("93D6G_OFFER")
    var result: Variant=w.get("result")
    if not _shape(result,["m_target_item_id","m_quantity","m_begin_time"]) or not _integer(result.get("m_target_item_id"),int(q["target"]),int(q["target"])) or not _integer(result.get("m_quantity"),int(q["quantity"]),int(q["quantity"])) or not _integer(result.get("m_begin_time"),int(q["begin_time"]),int(q["begin_time"])): return deny("93D6G_UNVERIFIED_ACK")
    var left: int=int(next["resources"]["items"]["6073"])-int(q["quantity"])
    if left==0: next["resources"]["items"].erase("6073")
    else: next["resources"]["items"]["6073"]=left
    next["packet_context"]["m_hatch_info"]=result.duplicate(true)
    if not valid_state(next): return deny("93D6G_POST")
    return {"ok":true,"state":next,"event_intents":["Event_ItemList_Changed"],"published":false}

# D6H: private receipt application, no food-to-exp formula.
const H93_H_SEED="70b5e62523c20b6a99ecb3e9a095f4d46c7a2918d681766cddd764e1943feae4"
const H93_H_STOCK={"kind":"STAGE93D6H_TEST_FOOD_STOCK_V1","wire":{"tx_id":"A10B_93D6H_SETUP_165"}}
const H93_H_FOODS=[7015,7016,7017,7018]
func feed93_h_scope(generation: int) -> bool:
    return generation>=165 and OS.get_environment("JN_O13_STAGE93D6H_EXPLICIT_TEST")=="1" and hatch93_g_scope(generation)
func feed93_h_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [H93_H_STOCK["kind"],"STAGE93D6H_FEED_ACK_V1"]
func feed93_h_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==H93_H_STOCK["kind"]: return generation==166 and _same(op,H93_H_STOCK)
    return generation>=167 and tx=="A10B_93D6H_FEED_"+str(generation-1)
func feed93_h_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_card_inst_id","mitem_id"]): return {}
    if not _integer(packet.get("m_card_inst_id"),1,4294967295) or not _integer(packet.get("mitem_id"),7015,7018): return {}
    var c: Dictionary=_a10_card(state,int(packet["m_card_inst_id"]))
    if c.is_empty() or not H93_F_STATS.has(int(c["m_card_id"])): return {}
    var cap: int=int(H93_F_STATS[int(c["m_card_id"])][2])
    if int(c["m_level"])>=cap or not _integer(c.get("m_exp"),0,9): return {}
    var key: String=str(int(packet["mitem_id"]))
    if int(state["resources"]["items"].get(key,0))<1 or state["resources"]["chips"].has(key): return {}
    return {"iid":int(packet["m_card_inst_id"]),"key":key,"level":int(c["m_level"]),"exp":int(c["m_exp"]),"cap":cap}
func feed93_h_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6H_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D6H_SCOPE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind")==H93_H_STOCK["kind"]:
        if not _same(op,H93_H_STOCK): return deny("93D6H_STOCK")
        for food in H93_H_FOODS:
            var key: String=str(food)
            if next["resources"]["items"].has(key) or next["resources"]["chips"].has(key): return deny("93D6H_STOCK_PRESENT")
            next["resources"]["items"][key]=2
        if not valid_state(next): return deny("93D6H_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_MAGIC_FOOD_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]): return deny("93D6H_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),2004,2004) or not _integer(w.get("response_code"),9009221,9009221) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("93D6H_WIRE")
    var q: Dictionary=feed93_h_offer(state,w["packet"])
    if q.is_empty(): return deny("93D6H_OFFER")
    var result: Variant=w.get("result")
    if not _shape(result,["m_new_exp","m_new_level"]) or not _integer(result.get("m_new_level"),int(q["level"]),int(q["cap"])) or not _integer(result.get("m_new_exp"),0,9): return deny("93D6H_ACK")
    var lv: int=int(result["m_new_level"])
    var exp: int=int(result["m_new_exp"])
    if lv==int(q["level"]) and exp<=int(q["exp"]): return deny("93D6H_NONADVANCING_ACK")
    var left: int=int(next["resources"]["items"][q["key"]])-1
    if left==0: next["resources"]["items"].erase(q["key"])
    else: next["resources"]["items"][q["key"]]=left
    var card: Dictionary=_a10_card(next,int(q["iid"]))
    card["m_level"]=lv;card["m_exp"]=exp
    if not valid_state(next): return deny("93D6H_POST")
    return {"ok":true,"state":next,"event_intents":["Event_ItemList_Changed","Event_CardList_Changed","Event_Card_Changed"],"published":false}

# D6I: verified source recipes, private test stock and receipt execution only.
const I93_SEED="4747b42a41cd9816c13c71997aab4911d614dfff3c732baf23e406c505818fa9"
const I93_SPECS={"148101001":{"recipe_id":11985,"main_level":5,"cap":5,"target":148101101,"material_cfg":148101001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101101":{"recipe_id":11986,"main_level":10,"cap":10,"target":148101201,"material_cfg":148101001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101201":{"recipe_id":11987,"main_level":15,"cap":15,"target":148101301,"material_cfg":148101001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101301":{"recipe_id":11988,"main_level":20,"cap":20,"target":158301001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"148101002":{"recipe_id":12030,"main_level":5,"cap":5,"target":148101102,"material_cfg":148101002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101102":{"recipe_id":12031,"main_level":10,"cap":10,"target":148101202,"material_cfg":148101002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101202":{"recipe_id":12032,"main_level":15,"cap":15,"target":148101302,"material_cfg":148101002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101302":{"recipe_id":12033,"main_level":20,"cap":20,"target":158101002,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"148201001":{"recipe_id":12000,"main_level":5,"cap":5,"target":148201101,"material_cfg":148201001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201101":{"recipe_id":12001,"main_level":10,"cap":10,"target":148201201,"material_cfg":148201001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201201":{"recipe_id":12002,"main_level":15,"cap":15,"target":148201301,"material_cfg":148201001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201301":{"recipe_id":12003,"main_level":20,"cap":20,"target":158101001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"148201002":{"recipe_id":12045,"main_level":5,"cap":5,"target":148201102,"material_cfg":148201002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201102":{"recipe_id":12046,"main_level":10,"cap":10,"target":148201202,"material_cfg":148201002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201202":{"recipe_id":12047,"main_level":15,"cap":15,"target":148201302,"material_cfg":148201002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201302":{"recipe_id":12048,"main_level":20,"cap":20,"target":158301002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}},"148301001":{"recipe_id":12015,"main_level":5,"cap":5,"target":148301101,"material_cfg":148301001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301101":{"recipe_id":12016,"main_level":10,"cap":10,"target":148301201,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301201":{"recipe_id":12017,"main_level":15,"cap":15,"target":148301301,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301301":{"recipe_id":12018,"main_level":20,"cap":20,"target":158201001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"148301002":{"recipe_id":12060,"main_level":5,"cap":5,"target":148301102,"material_cfg":148301002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301102":{"recipe_id":12061,"main_level":10,"cap":10,"target":148301202,"material_cfg":148301002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301202":{"recipe_id":12062,"main_level":15,"cap":15,"target":148301302,"material_cfg":148301002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301302":{"recipe_id":12063,"main_level":20,"cap":20,"target":158201002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}}}
const I93_CAPS={"148101001":5,"148101101":10,"148101201":15,"148101301":20,"148101002":5,"148101102":10,"148101202":15,"148101302":20,"148201001":5,"148201101":10,"148201201":15,"148201301":20,"148201002":5,"148201102":10,"148201202":15,"148201302":20,"148301001":5,"148301101":10,"148301201":15,"148301301":20,"148301002":5,"148301102":10,"148301202":15,"148301302":20}
const I93_FOODS={"7015":1,"7016":2,"7017":5,"7018":10}
const I93_PLAN={"A10B_93D6I_STOCK_170":{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_170"},"main_cfg":148201002,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7016":1,"7018":3},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":936,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6I_STOCK_180":{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_180"},"main_cfg":148201102,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":937,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6I_STOCK_187":{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_187"},"main_cfg":148201202,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1701.0,"m_NowMaxHp":1701.0,"m_bt_level":0.0,"m_card_id":148201002.0,"m_card_inst_id":938,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6I_STOCK_194":{"kind":"STAGE93D6I_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6I_STOCK_194"},"main_cfg":148201302,"money":30000,"items":{"6074":5},"card":null}}
func magic93_i_scope(generation: int) -> bool:
    return generation>=170 and generation<256 and OS.get_environment("JN_O13_STAGE93D6I_EXPLICIT_TEST")=="1" and feed93_h_scope(generation)
func magic93_i_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6I_TEST_STOCK_V1","STAGE93D6I_EVOLVE_ACK_V1","STAGE93D6I_FEED_ACK_V1"]
func magic93_i_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if generation<171 or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")=="STAGE93D6I_TEST_STOCK_V1": return tx=="A10B_93D6I_STOCK_"+str(generation-1) and I93_PLAN.has(tx) and _same(op,I93_PLAN[tx])
    if op.get("kind")=="STAGE93D6I_EVOLVE_ACK_V1": return tx=="A10B_93D6I_EVOLVE_"+str(generation-1)
    return op.get("kind")=="STAGE93D6I_FEED_ACK_V1" and tx=="A10B_93D6I_FEED_"+str(generation-1)
func magic93_i_spec(cfg: int) -> Dictionary:
    return I93_SPECS.get(str(cfg),{}).duplicate(true)
func magic93_i_setup(tx: String) -> Dictionary:
    return I93_PLAN.get(tx,{}).duplicate(true)
func magic93_i_offer(state: Dictionary,packet: Dictionary,wide: bool=false) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_forms","m_main_card_inst_id","m_make_item"]): return {}
    if not _same(packet["m_forms"],[]) or not _integer(packet["m_main_card_inst_id"],1,4294967295): return {}
    var iid: int=int(packet["m_main_card_inst_id"])
    var main_card: Dictionary=_a10_card(state,iid)
    if main_card.is_empty() or int(main_card["m_NowDamagedState"])==3: return {}
    var spec: Dictionary=magic93_j_spec(int(main_card["m_card_id"])) if wide else magic93_i_spec(int(main_card["m_card_id"]))
    if spec.is_empty() or int(main_card["m_level"])<int(spec["main_level"]) or int(main_card["m_level"])>int(spec["cap"]): return {}
    var mk: Variant=packet["m_make_item"]
    if not _shape(mk,["m_card_inst_id","m_equipFabao_SlotIdx","m_fabao_inst_id","m_fabao_to_card_inst_id","m_recipe_id"]): return {}
    if not _integer(mk["m_recipe_id"],int(spec["recipe_id"]),int(spec["recipe_id"])) or not _integer(mk["m_equipFabao_SlotIdx"],200,200) or not _integer(mk["m_fabao_to_card_inst_id"],0,0) or not _same(mk["m_fabao_inst_id"],[]): return {}
    var ids: Variant=mk["m_card_inst_id"]
    var material_id: int=0
    if int(spec["material_cfg"])!=0:
        if not ids is Array or ids.size()!=2 or not _integer(ids[0],1,4294967295) or not _integer(ids[1],iid,iid): return {}
        material_id=int(ids[0])
        if material_id==iid: return {}
        var material: Dictionary=_a10_card(state,material_id)
        if material.is_empty() or int(material["m_card_id"])!=int(spec["material_cfg"]) or int(material["m_level"])<int(spec["material_level"]) or material["m_protected"]: return {}
        for f in state["forms"]:
            for slot in f["m_slots"]:
                if int(slot["m_card_inst_id"])==material_id: return {}
        if state["bag"].size()+material["m_slots"].size()>int(state["capacity"]["m_num_fabao_slots"]): return {}
    elif not _same(ids,[iid]): return {}
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for repair in state["packet_context"][domain]["m_cards"]:
            if int(repair["m_card_inst_id"]) in [iid,material_id]: return {}
    if int(state["resources"]["m_money"])<int(spec["money"]): return {}
    for key in spec["items"]:
        if int(state["resources"]["items"].get(key,0))<int(spec["items"][key]): return {}
    if _a10b_catalog.call("config","Cards",int(spec["target"])).is_empty(): return {}
    spec["main_iid"]=iid;spec["material_iid"]=material_id
    return spec
func magic93_i_derive(state: Dictionary,op: Dictionary,wide: bool=false) -> Dictionary:
    if OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("93D6I_STATE")
    var next: Dictionary=state.duplicate(true)
    if OS.get_environment("JN_O13_STAGE93D6J_EXPLICIT_TEST" if wide else "JN_O13_STAGE93D6I_EXPLICIT_TEST")!="1": return deny("93D6I_SCOPE")
    if op.get("kind")==("STAGE93D6J_TEST_STOCK_V1" if wide else "STAGE93D6I_TEST_STOCK_V1"):
        var plan: Dictionary=magic93_j_setup(str(op.get("wire",{}).get("tx_id",""))) if wide else magic93_i_setup(str(op.get("wire",{}).get("tx_id","")))
        if plan.is_empty() or not _same(plan,op): return deny("93D6I_STOCK_PLAN")
        var main: Dictionary=_a10_card(next,int(plan.get("main_iid",935)))
        var expected_money: int=4542 if wide and plan.get("wire",{}).get("tx_id")=="A10B_93D6J_STOCK_202" and magic93_p_enabled() else 2542
        if main.is_empty() or int(main["m_card_id"])!=int(plan["main_cfg"]) or int(next["resources"]["m_money"])!=expected_money: return deny("93D6I_STOCK_MAIN")
        if plan["card"]!=null:
            var new_card: Dictionary=plan["card"]
            if next["cards"].size()>=int(next["capacity"]["m_num_card_slots"]) or not _a10_card(next,int(new_card["m_card_inst_id"])).is_empty(): return deny("93D6I_STOCK_CAP")
            next["cards"].append(new_card.duplicate(true))
        for key in plan["items"]:
            if next["resources"]["chips"].has(key): return deny("93D6I_STOCK_ITEM")
            next["resources"]["items"][key]=int(next["resources"]["items"].get(key,0))+int(plan["items"][key])
        next["resources"]["m_money"]=int(next["resources"]["m_money"])+int(plan["money"])
        if not valid_state(next): return deny("93D6I_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_MAGIC_EVOLVE_STOCK"],"published":false}
    if op.get("kind")==("STAGE93D6J_FEED_ACK_V1" if wide else "STAGE93D6I_FEED_ACK_V1"): return magic93_i_feed_derive(state,op,wide)
    if not _shape(op,["kind","wire"]): return deny("93D6I_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),1164,1164) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("result")!=null or not w.get("packet") is Dictionary: return deny("93D6I_WIRE")
    var q: Dictionary=magic93_i_offer(state,w["packet"],wide)
    if q.is_empty(): return deny("93D6I_OFFER")
    var events: Array=[]
    if int(q["material_iid"])!=0:
        for idx in range(next["cards"].size()-1,-1,-1):
            var consumed: Dictionary=next["cards"][idx]
            if int(consumed["m_card_inst_id"])!=int(q["material_iid"]): continue
            for slot_idx in range(consumed["m_slots"].size()-1,-1,-1):
                next["bag"].append(consumed["m_slots"][slot_idx]["m_fabao"].duplicate(true));events.append("Event_FabaoList_Changed")
            next["cards"].remove_at(idx);break
    events.append("Event_CardList_Changed");events.append("Event_FabaoList_Changed")
    if int(q["money"])!=0:
        next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(q["money"]);events.append("Event_Money_Changed")
    var main_card: Dictionary=_a10_card(next,int(q["main_iid"]))
    main_card["m_card_id"]=int(q["target"])
    events.append("Event_Card_Changed");events.append("Event_CardList_Changed")
    # Source order is numeric for these ordinary material lists.
    var item_keys: Array=q["items"].keys();item_keys.sort()
    for key in item_keys:
        var left: int=int(next["resources"]["items"][key])-int(q["items"][key])
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
        events.append("Event_ItemList_Changed")
    if not valid_state(next): return deny("93D6I_POST")
    return {"ok":true,"state":next,"event_intents":events,"published":false}

func magic93_i_feed_offer(state: Dictionary,packet: Dictionary,wide: bool=false) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(packet,["m_card_inst_id","mitem_id"]): return {}
    if not _integer(packet.get("m_card_inst_id"),1,4294967295) or not _integer(packet.get("mitem_id"),7015,7018): return {}
    var card: Dictionary=_a10_card(state,int(packet["m_card_inst_id"]))
    if card.is_empty(): return {}
    var cap: int=int((J93_CAPS if wide else I93_CAPS).get(str(int(card["m_card_id"])),0))
    if cap==0 or int(card["m_level"])>=cap or not _integer(card.get("m_exp"),0,9): return {}
    var key: String=str(int(packet["mitem_id"]))
    if int(state["resources"]["items"].get(key,0))<1 or state["resources"]["chips"].has(key): return {}
    var points: int=int(card["m_exp"])+int(I93_FOODS[key])
    var lv: int=int(card["m_level"])+floori(float(points)/10.0)
    var exp: int=points%10
    # Do not guess max-level overflow. This private fixture accepts only exact non-overflow receipts.
    if lv>cap or (lv==cap and exp>0): return {}
    return {"iid":int(packet["m_card_inst_id"]),"key":key,"level":lv,"exp":exp}
func magic93_i_feed_derive(state: Dictionary,op: Dictionary,wide: bool=false) -> Dictionary:
    if not _shape(op,["kind","wire"]): return deny("93D6I_FEED_OP")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),2004,2004) or not _integer(w.get("response_code"),9009221,9009221) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("93D6I_FEED_WIRE")
    var q: Dictionary=magic93_i_feed_offer(state,w["packet"],wide)
    if q.is_empty() or not _same(w["result"],{"m_new_level":q["level"],"m_new_exp":q["exp"]}): return deny("93D6I_FEED_ACK")
    var next: Dictionary=state.duplicate(true)
    var left: int=int(next["resources"]["items"][q["key"]])-1
    if left==0: next["resources"]["items"].erase(q["key"])
    else: next["resources"]["items"][q["key"]]=left
    var card: Dictionary=_a10_card(next,int(q["iid"]))
    card["m_level"]=q["level"];card["m_exp"]=q["exp"]
    if not valid_state(next): return deny("93D6I_FEED_POST")
    return {"ok":true,"state":next,"event_intents":["Event_ItemList_Changed","Event_CardList_Changed","Event_Card_Changed"],"published":false}

# D6J: complete original special catalog, no changes to V1 replay or balance.
const J93_SEED="c83de0bd11df4b4c51f7dbed5a3749ef7435c0ad645ebcd02fdaedb5c89a77df"
const J93_SPECS={"148101001":{"recipe_id":11985,"main_level":5,"cap":5,"target":148101101,"material_cfg":148101001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101101":{"recipe_id":11986,"main_level":10,"cap":10,"target":148101201,"material_cfg":148101001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101201":{"recipe_id":11987,"main_level":15,"cap":15,"target":148101301,"material_cfg":148101001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101301":{"recipe_id":11988,"main_level":20,"cap":20,"target":158301001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158301001":{"recipe_id":11989,"main_level":25,"cap":25,"target":158301101,"material_cfg":158301001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301101":{"recipe_id":11990,"main_level":30,"cap":30,"target":158301201,"material_cfg":158301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301201":{"recipe_id":11991,"main_level":35,"cap":35,"target":158301301,"material_cfg":158301001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301301":{"recipe_id":11992,"main_level":40,"cap":40,"target":158103002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158103002":{"recipe_id":11993,"main_level":45,"cap":45,"target":158103102,"material_cfg":158103002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103102":{"recipe_id":11994,"main_level":50,"cap":50,"target":158103202,"material_cfg":158103002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103202":{"recipe_id":11995,"main_level":55,"cap":55,"target":158103302,"material_cfg":158103002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103302":{"recipe_id":11996,"main_level":60,"cap":60,"target":158103402,"material_cfg":158103002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103402":{"recipe_id":11997,"main_level":60,"cap":60,"target":158103502,"material_cfg":158103002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103502":{"recipe_id":11998,"main_level":60,"cap":60,"target":158103602,"material_cfg":158103002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103602":{"recipe_id":11999,"main_level":60,"cap":60,"target":155102003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"155102003":{"recipe_id":11132,"main_level":1,"cap":60,"target":155102103,"material_cfg":155102003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102103":{"recipe_id":11133,"main_level":1,"cap":65,"target":155102203,"material_cfg":155102003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102203":{"recipe_id":11134,"main_level":1,"cap":70,"target":155102303,"material_cfg":155102003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102303":{"recipe_id":11135,"main_level":1,"cap":75,"target":155102403,"material_cfg":155102003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102403":{"recipe_id":11136,"main_level":1,"cap":80,"target":155102503,"material_cfg":155102003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102503":{"recipe_id":11137,"main_level":1,"cap":85,"target":155102603,"material_cfg":155102003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102603":{"recipe_id":11138,"main_level":1,"cap":90,"target":155102703,"material_cfg":155102003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102703":{"recipe_id":11139,"main_level":1,"cap":95,"target":155102803,"material_cfg":155102003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102803":{"recipe_id":11140,"main_level":1,"cap":99,"target":155102903,"material_cfg":155102003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102903":{"recipe_id":11141,"main_level":1,"cap":99,"target":155102013,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"155102013":{"recipe_id":11142,"main_level":1,"cap":99,"target":155102113,"material_cfg":155102003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102113":{"recipe_id":11143,"main_level":1,"cap":99,"target":155102213,"material_cfg":155102003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102213":{"recipe_id":11144,"main_level":1,"cap":99,"target":155102313,"material_cfg":155102003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102313":{"recipe_id":11145,"main_level":1,"cap":99,"target":155102413,"material_cfg":155102003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102413":{"recipe_id":11146,"main_level":1,"cap":99,"target":155102513,"material_cfg":155102003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102513":{"recipe_id":11147,"main_level":1,"cap":99,"target":155102613,"material_cfg":155102003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102613":{"recipe_id":11148,"main_level":1,"cap":99,"target":155102713,"material_cfg":155102003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102713":{"recipe_id":11149,"main_level":1,"cap":99,"target":155102813,"material_cfg":155102003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102813":{"recipe_id":11150,"main_level":1,"cap":99,"target":155102913,"material_cfg":155102003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102913":{"recipe_id":11151,"main_level":1,"cap":99,"target":155102023,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"155102023":{"recipe_id":11152,"main_level":1,"cap":99,"target":155102123,"material_cfg":155102003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102123":{"recipe_id":11153,"main_level":1,"cap":99,"target":155102223,"material_cfg":155102003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102223":{"recipe_id":11154,"main_level":1,"cap":99,"target":155102323,"material_cfg":155102003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102323":{"recipe_id":11155,"main_level":1,"cap":99,"target":155102423,"material_cfg":155102003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102423":{"recipe_id":11156,"main_level":1,"cap":99,"target":155102523,"material_cfg":155102003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102523":{"recipe_id":11157,"main_level":1,"cap":99,"target":155102623,"material_cfg":155102003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102623":{"recipe_id":11158,"main_level":1,"cap":99,"target":155102723,"material_cfg":155102003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102723":{"recipe_id":11159,"main_level":1,"cap":99,"target":155102823,"material_cfg":155102003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155102823":{"recipe_id":11160,"main_level":1,"cap":99,"target":155102923,"material_cfg":155102003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"148101002":{"recipe_id":12030,"main_level":5,"cap":5,"target":148101102,"material_cfg":148101002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101102":{"recipe_id":12031,"main_level":10,"cap":10,"target":148101202,"material_cfg":148101002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101202":{"recipe_id":12032,"main_level":15,"cap":15,"target":148101302,"material_cfg":148101002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148101302":{"recipe_id":12033,"main_level":20,"cap":20,"target":158101002,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158101002":{"recipe_id":12034,"main_level":25,"cap":25,"target":158101102,"material_cfg":158101002,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101102":{"recipe_id":12035,"main_level":30,"cap":30,"target":158101202,"material_cfg":158101002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101202":{"recipe_id":12036,"main_level":35,"cap":35,"target":158101302,"material_cfg":158101002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101302":{"recipe_id":12037,"main_level":40,"cap":40,"target":158503001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158503001":{"recipe_id":12038,"main_level":45,"cap":45,"target":158503101,"material_cfg":158503001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503101":{"recipe_id":12039,"main_level":50,"cap":50,"target":158503201,"material_cfg":158503001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503201":{"recipe_id":12040,"main_level":55,"cap":55,"target":158503301,"material_cfg":158503001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503301":{"recipe_id":12041,"main_level":60,"cap":60,"target":158503401,"material_cfg":158503001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503401":{"recipe_id":12042,"main_level":60,"cap":60,"target":158503501,"material_cfg":158503001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503501":{"recipe_id":12043,"main_level":60,"cap":60,"target":158503601,"material_cfg":158503001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503601":{"recipe_id":12044,"main_level":60,"cap":60,"target":156502006,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"156502006":{"recipe_id":11161,"main_level":1,"cap":60,"target":156502106,"material_cfg":156502006,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502106":{"recipe_id":11162,"main_level":1,"cap":65,"target":156502206,"material_cfg":156502006,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502206":{"recipe_id":11163,"main_level":1,"cap":70,"target":156502306,"material_cfg":156502006,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502306":{"recipe_id":11164,"main_level":1,"cap":75,"target":156502406,"material_cfg":156502006,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502406":{"recipe_id":11165,"main_level":1,"cap":80,"target":156502506,"material_cfg":156502006,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502506":{"recipe_id":11166,"main_level":1,"cap":85,"target":156502606,"material_cfg":156502006,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502606":{"recipe_id":11167,"main_level":1,"cap":90,"target":156502706,"material_cfg":156502006,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502706":{"recipe_id":11168,"main_level":1,"cap":95,"target":156502806,"material_cfg":156502006,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502806":{"recipe_id":11169,"main_level":1,"cap":99,"target":156502906,"material_cfg":156502006,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502906":{"recipe_id":11170,"main_level":1,"cap":99,"target":156502016,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"156502016":{"recipe_id":11171,"main_level":1,"cap":99,"target":156502116,"material_cfg":156502006,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502116":{"recipe_id":11172,"main_level":1,"cap":99,"target":156502216,"material_cfg":156502006,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502216":{"recipe_id":11173,"main_level":1,"cap":99,"target":156502316,"material_cfg":156502006,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502316":{"recipe_id":11174,"main_level":1,"cap":99,"target":156502416,"material_cfg":156502006,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502416":{"recipe_id":11175,"main_level":1,"cap":99,"target":156502516,"material_cfg":156502006,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502516":{"recipe_id":11176,"main_level":1,"cap":99,"target":156502616,"material_cfg":156502006,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502616":{"recipe_id":11177,"main_level":1,"cap":99,"target":156502716,"material_cfg":156502006,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502716":{"recipe_id":11178,"main_level":1,"cap":99,"target":156502816,"material_cfg":156502006,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502816":{"recipe_id":11179,"main_level":1,"cap":99,"target":156502916,"material_cfg":156502006,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502916":{"recipe_id":11180,"main_level":1,"cap":99,"target":156502026,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"156502026":{"recipe_id":11181,"main_level":1,"cap":99,"target":156502126,"material_cfg":156502006,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502126":{"recipe_id":11182,"main_level":1,"cap":99,"target":156502226,"material_cfg":156502006,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502226":{"recipe_id":11183,"main_level":1,"cap":99,"target":156502326,"material_cfg":156502006,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502326":{"recipe_id":11184,"main_level":1,"cap":99,"target":156502426,"material_cfg":156502006,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502426":{"recipe_id":11185,"main_level":1,"cap":99,"target":156502526,"material_cfg":156502006,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502526":{"recipe_id":11186,"main_level":1,"cap":99,"target":156502626,"material_cfg":156502006,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502626":{"recipe_id":11187,"main_level":1,"cap":99,"target":156502726,"material_cfg":156502006,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502726":{"recipe_id":11188,"main_level":1,"cap":99,"target":156502826,"material_cfg":156502006,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502826":{"recipe_id":11189,"main_level":1,"cap":99,"target":156502926,"material_cfg":156502006,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"148201001":{"recipe_id":12000,"main_level":5,"cap":5,"target":148201101,"material_cfg":148201001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201101":{"recipe_id":12001,"main_level":10,"cap":10,"target":148201201,"material_cfg":148201001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201201":{"recipe_id":12002,"main_level":15,"cap":15,"target":148201301,"material_cfg":148201001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201301":{"recipe_id":12003,"main_level":20,"cap":20,"target":158101001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158101001":{"recipe_id":12004,"main_level":25,"cap":25,"target":158101101,"material_cfg":158101001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101101":{"recipe_id":12005,"main_level":30,"cap":30,"target":158101201,"material_cfg":158101001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101201":{"recipe_id":12006,"main_level":35,"cap":35,"target":158101301,"material_cfg":158101001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101301":{"recipe_id":12007,"main_level":40,"cap":40,"target":158403002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158403002":{"recipe_id":12008,"main_level":45,"cap":45,"target":158403102,"material_cfg":158403002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403102":{"recipe_id":12009,"main_level":50,"cap":50,"target":158403202,"material_cfg":158403002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403202":{"recipe_id":12010,"main_level":55,"cap":55,"target":158403302,"material_cfg":158403002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403302":{"recipe_id":12011,"main_level":60,"cap":60,"target":158403402,"material_cfg":158403002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403402":{"recipe_id":12012,"main_level":60,"cap":60,"target":158403502,"material_cfg":158403002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403502":{"recipe_id":12013,"main_level":60,"cap":60,"target":158403602,"material_cfg":158403002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403602":{"recipe_id":12014,"main_level":60,"cap":60,"target":154401001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"154401001":{"recipe_id":10117,"main_level":1,"cap":60,"target":154401101,"material_cfg":154401001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401101":{"recipe_id":10118,"main_level":1,"cap":65,"target":154401201,"material_cfg":154401001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401201":{"recipe_id":10119,"main_level":1,"cap":70,"target":154401301,"material_cfg":154401001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401301":{"recipe_id":10120,"main_level":1,"cap":75,"target":154401401,"material_cfg":154401001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401401":{"recipe_id":10121,"main_level":1,"cap":80,"target":154401501,"material_cfg":154401001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401501":{"recipe_id":10122,"main_level":1,"cap":85,"target":154401601,"material_cfg":154401001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401601":{"recipe_id":10123,"main_level":1,"cap":90,"target":154401701,"material_cfg":154401001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401701":{"recipe_id":10124,"main_level":1,"cap":95,"target":154401801,"material_cfg":154401001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401801":{"recipe_id":10125,"main_level":1,"cap":99,"target":154401901,"material_cfg":154401001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401901":{"recipe_id":10126,"main_level":1,"cap":99,"target":154401011,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"154401011":{"recipe_id":10127,"main_level":1,"cap":99,"target":154401111,"material_cfg":154401001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401111":{"recipe_id":10128,"main_level":1,"cap":99,"target":154401211,"material_cfg":154401001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401211":{"recipe_id":10129,"main_level":1,"cap":99,"target":154401311,"material_cfg":154401001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401311":{"recipe_id":10130,"main_level":1,"cap":99,"target":154401411,"material_cfg":154401001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401411":{"recipe_id":10131,"main_level":1,"cap":99,"target":154401511,"material_cfg":154401001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401511":{"recipe_id":10132,"main_level":1,"cap":99,"target":154401611,"material_cfg":154401001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401611":{"recipe_id":10133,"main_level":1,"cap":99,"target":154401711,"material_cfg":154401001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401711":{"recipe_id":10134,"main_level":1,"cap":99,"target":154401811,"material_cfg":154401001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401811":{"recipe_id":10135,"main_level":1,"cap":99,"target":154401911,"material_cfg":154401001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401911":{"recipe_id":10136,"main_level":1,"cap":99,"target":154401021,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"154401021":{"recipe_id":10137,"main_level":1,"cap":99,"target":154401121,"material_cfg":154401001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401121":{"recipe_id":10138,"main_level":1,"cap":99,"target":154401221,"material_cfg":154401001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401221":{"recipe_id":10139,"main_level":1,"cap":99,"target":154401321,"material_cfg":154401001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401321":{"recipe_id":10140,"main_level":1,"cap":99,"target":154401421,"material_cfg":154401001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401421":{"recipe_id":10141,"main_level":1,"cap":99,"target":154401521,"material_cfg":154401001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401521":{"recipe_id":10142,"main_level":1,"cap":99,"target":154401621,"material_cfg":154401001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401621":{"recipe_id":10143,"main_level":1,"cap":99,"target":154401721,"material_cfg":154401001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401721":{"recipe_id":10144,"main_level":1,"cap":99,"target":154401821,"material_cfg":154401001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154401821":{"recipe_id":10145,"main_level":1,"cap":99,"target":154401921,"material_cfg":154401001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"148201002":{"recipe_id":12045,"main_level":5,"cap":5,"target":148201102,"material_cfg":148201002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201102":{"recipe_id":12046,"main_level":10,"cap":10,"target":148201202,"material_cfg":148201002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201202":{"recipe_id":12047,"main_level":15,"cap":15,"target":148201302,"material_cfg":148201002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148201302":{"recipe_id":12048,"main_level":20,"cap":20,"target":158301002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}},"158301002":{"recipe_id":12049,"main_level":25,"cap":25,"target":158301102,"material_cfg":158301002,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301102":{"recipe_id":12050,"main_level":30,"cap":30,"target":158301202,"material_cfg":158301002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301202":{"recipe_id":12051,"main_level":35,"cap":35,"target":158301302,"material_cfg":158301002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158301302":{"recipe_id":12052,"main_level":40,"cap":40,"target":158403001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6075":5}},"158403001":{"recipe_id":12053,"main_level":45,"cap":45,"target":158403101,"material_cfg":158403001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403101":{"recipe_id":12054,"main_level":50,"cap":50,"target":158403201,"material_cfg":158403001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403201":{"recipe_id":12055,"main_level":55,"cap":55,"target":158403301,"material_cfg":158403001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403301":{"recipe_id":12056,"main_level":60,"cap":60,"target":158403401,"material_cfg":158403001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403401":{"recipe_id":12057,"main_level":60,"cap":60,"target":158403501,"material_cfg":158403001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403501":{"recipe_id":12058,"main_level":60,"cap":60,"target":158403601,"material_cfg":158403001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403601":{"recipe_id":12059,"main_level":60,"cap":60,"target":154402001,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"154402001":{"recipe_id":11103,"main_level":1,"cap":60,"target":154402101,"material_cfg":154402001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402101":{"recipe_id":11104,"main_level":1,"cap":65,"target":154402201,"material_cfg":154402001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402201":{"recipe_id":11105,"main_level":1,"cap":70,"target":154402301,"material_cfg":154402001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402301":{"recipe_id":11106,"main_level":1,"cap":75,"target":154402401,"material_cfg":154402001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402401":{"recipe_id":11107,"main_level":1,"cap":80,"target":154402501,"material_cfg":154402001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402501":{"recipe_id":11108,"main_level":1,"cap":85,"target":154402601,"material_cfg":154402001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402601":{"recipe_id":11109,"main_level":1,"cap":90,"target":154402701,"material_cfg":154402001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402701":{"recipe_id":11110,"main_level":1,"cap":95,"target":154402801,"material_cfg":154402001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402801":{"recipe_id":11111,"main_level":1,"cap":99,"target":154402901,"material_cfg":154402001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402901":{"recipe_id":11112,"main_level":1,"cap":99,"target":154402011,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"154402011":{"recipe_id":11113,"main_level":1,"cap":99,"target":154402111,"material_cfg":154402001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402111":{"recipe_id":11114,"main_level":1,"cap":99,"target":154402211,"material_cfg":154402001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402211":{"recipe_id":11115,"main_level":1,"cap":99,"target":154402311,"material_cfg":154402001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402311":{"recipe_id":11116,"main_level":1,"cap":99,"target":154402411,"material_cfg":154402001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402411":{"recipe_id":11117,"main_level":1,"cap":99,"target":154402511,"material_cfg":154402001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402511":{"recipe_id":11118,"main_level":1,"cap":99,"target":154402611,"material_cfg":154402001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402611":{"recipe_id":11119,"main_level":1,"cap":99,"target":154402711,"material_cfg":154402001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402711":{"recipe_id":11120,"main_level":1,"cap":99,"target":154402811,"material_cfg":154402001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402811":{"recipe_id":11121,"main_level":1,"cap":99,"target":154402911,"material_cfg":154402001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402911":{"recipe_id":11122,"main_level":1,"cap":99,"target":154402021,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"154402021":{"recipe_id":11123,"main_level":1,"cap":99,"target":154402121,"material_cfg":154402001,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402121":{"recipe_id":11124,"main_level":1,"cap":99,"target":154402221,"material_cfg":154402001,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402221":{"recipe_id":11125,"main_level":1,"cap":99,"target":154402321,"material_cfg":154402001,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402321":{"recipe_id":11126,"main_level":1,"cap":99,"target":154402421,"material_cfg":154402001,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402421":{"recipe_id":11127,"main_level":1,"cap":99,"target":154402521,"material_cfg":154402001,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402521":{"recipe_id":11128,"main_level":1,"cap":99,"target":154402621,"material_cfg":154402001,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402621":{"recipe_id":11129,"main_level":1,"cap":99,"target":154402721,"material_cfg":154402001,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402721":{"recipe_id":11130,"main_level":1,"cap":99,"target":154402821,"material_cfg":154402001,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402821":{"recipe_id":11131,"main_level":1,"cap":99,"target":154402921,"material_cfg":154402001,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"148301001":{"recipe_id":12015,"main_level":5,"cap":5,"target":148301101,"material_cfg":148301001,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301101":{"recipe_id":12016,"main_level":10,"cap":10,"target":148301201,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301201":{"recipe_id":12017,"main_level":15,"cap":15,"target":148301301,"material_cfg":148301001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301301":{"recipe_id":12018,"main_level":20,"cap":20,"target":158201001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6074":5}},"158201001":{"recipe_id":12019,"main_level":25,"cap":25,"target":158201101,"material_cfg":158201001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201101":{"recipe_id":12020,"main_level":30,"cap":30,"target":158201201,"material_cfg":158201001,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201201":{"recipe_id":12021,"main_level":35,"cap":35,"target":158201301,"material_cfg":158201001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201301":{"recipe_id":12022,"main_level":40,"cap":40,"target":158203002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158203002":{"recipe_id":12023,"main_level":45,"cap":45,"target":158203102,"material_cfg":158203002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203102":{"recipe_id":12024,"main_level":50,"cap":50,"target":158203202,"material_cfg":158203002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203202":{"recipe_id":12025,"main_level":55,"cap":55,"target":158203302,"material_cfg":158203002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203302":{"recipe_id":12026,"main_level":60,"cap":60,"target":158203402,"material_cfg":158203002,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203402":{"recipe_id":12027,"main_level":60,"cap":60,"target":158203502,"material_cfg":158203002,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203502":{"recipe_id":12028,"main_level":60,"cap":60,"target":158203602,"material_cfg":158203002,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158203602":{"recipe_id":12029,"main_level":60,"cap":60,"target":152202002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"152202002":{"recipe_id":11074,"main_level":1,"cap":60,"target":152202102,"material_cfg":152202002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202102":{"recipe_id":11075,"main_level":1,"cap":65,"target":152202202,"material_cfg":152202002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202202":{"recipe_id":11076,"main_level":1,"cap":70,"target":152202302,"material_cfg":152202002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202302":{"recipe_id":11077,"main_level":1,"cap":75,"target":152202402,"material_cfg":152202002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202402":{"recipe_id":11078,"main_level":1,"cap":80,"target":152202502,"material_cfg":152202002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202502":{"recipe_id":11079,"main_level":1,"cap":85,"target":152202602,"material_cfg":152202002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202602":{"recipe_id":11080,"main_level":1,"cap":90,"target":152202702,"material_cfg":152202002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202702":{"recipe_id":11081,"main_level":1,"cap":95,"target":152202802,"material_cfg":152202002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202802":{"recipe_id":11082,"main_level":1,"cap":99,"target":152202902,"material_cfg":152202002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202902":{"recipe_id":11083,"main_level":1,"cap":99,"target":152202012,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"152202012":{"recipe_id":11084,"main_level":1,"cap":99,"target":152202112,"material_cfg":152202002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202112":{"recipe_id":11085,"main_level":1,"cap":99,"target":152202212,"material_cfg":152202002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202212":{"recipe_id":11086,"main_level":1,"cap":99,"target":152202312,"material_cfg":152202002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202312":{"recipe_id":11087,"main_level":1,"cap":99,"target":152202412,"material_cfg":152202002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202412":{"recipe_id":11088,"main_level":1,"cap":99,"target":152202512,"material_cfg":152202002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202512":{"recipe_id":11089,"main_level":1,"cap":99,"target":152202612,"material_cfg":152202002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202612":{"recipe_id":11090,"main_level":1,"cap":99,"target":152202712,"material_cfg":152202002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202712":{"recipe_id":11091,"main_level":1,"cap":99,"target":152202812,"material_cfg":152202002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202812":{"recipe_id":11092,"main_level":1,"cap":99,"target":152202912,"material_cfg":152202002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202912":{"recipe_id":11093,"main_level":1,"cap":99,"target":152202022,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"152202022":{"recipe_id":11094,"main_level":1,"cap":99,"target":152202122,"material_cfg":152202002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202122":{"recipe_id":11095,"main_level":1,"cap":99,"target":152202222,"material_cfg":152202002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202222":{"recipe_id":11096,"main_level":1,"cap":99,"target":152202322,"material_cfg":152202002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202322":{"recipe_id":11097,"main_level":1,"cap":99,"target":152202422,"material_cfg":152202002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202422":{"recipe_id":11098,"main_level":1,"cap":99,"target":152202522,"material_cfg":152202002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202522":{"recipe_id":11099,"main_level":1,"cap":99,"target":152202622,"material_cfg":152202002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202622":{"recipe_id":11100,"main_level":1,"cap":99,"target":152202722,"material_cfg":152202002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202722":{"recipe_id":11101,"main_level":1,"cap":99,"target":152202822,"material_cfg":152202002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"152202822":{"recipe_id":11102,"main_level":1,"cap":99,"target":152202922,"material_cfg":152202002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"148301002":{"recipe_id":12060,"main_level":5,"cap":5,"target":148301102,"material_cfg":148301002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301102":{"recipe_id":12061,"main_level":10,"cap":10,"target":148301202,"material_cfg":148301002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301202":{"recipe_id":12062,"main_level":15,"cap":15,"target":148301302,"material_cfg":148301002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"148301302":{"recipe_id":12063,"main_level":20,"cap":20,"target":158201002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6074":5}},"158201002":{"recipe_id":12064,"main_level":25,"cap":25,"target":158201102,"material_cfg":158201002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201102":{"recipe_id":12065,"main_level":30,"cap":30,"target":158201202,"material_cfg":158201002,"material_level":1,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201202":{"recipe_id":12066,"main_level":35,"cap":35,"target":158201302,"material_cfg":158201002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201302":{"recipe_id":12067,"main_level":40,"cap":40,"target":158303001,"material_cfg":0,"material_level":0,"money":20000,"items":{"6075":5}},"158303001":{"recipe_id":12068,"main_level":45,"cap":45,"target":158303101,"material_cfg":158303001,"material_level":1,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303101":{"recipe_id":12069,"main_level":50,"cap":50,"target":158303201,"material_cfg":158303001,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303201":{"recipe_id":12070,"main_level":55,"cap":55,"target":158303301,"material_cfg":158303001,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303301":{"recipe_id":12071,"main_level":60,"cap":60,"target":158303401,"material_cfg":158303001,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303401":{"recipe_id":12072,"main_level":60,"cap":60,"target":158303501,"material_cfg":158303001,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303501":{"recipe_id":12073,"main_level":60,"cap":60,"target":158303601,"material_cfg":158303001,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158303601":{"recipe_id":12074,"main_level":60,"cap":60,"target":153301002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"153301002":{"recipe_id":11219,"main_level":1,"cap":60,"target":153301102,"material_cfg":153301002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301102":{"recipe_id":11220,"main_level":1,"cap":65,"target":153301202,"material_cfg":153301002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301202":{"recipe_id":11221,"main_level":1,"cap":70,"target":153301302,"material_cfg":153301002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301302":{"recipe_id":11222,"main_level":1,"cap":75,"target":153301402,"material_cfg":153301002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301402":{"recipe_id":11223,"main_level":1,"cap":80,"target":153301502,"material_cfg":153301002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301502":{"recipe_id":11224,"main_level":1,"cap":85,"target":153301602,"material_cfg":153301002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301602":{"recipe_id":11225,"main_level":1,"cap":90,"target":153301702,"material_cfg":153301002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301702":{"recipe_id":11226,"main_level":1,"cap":95,"target":153301802,"material_cfg":153301002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301802":{"recipe_id":11227,"main_level":1,"cap":99,"target":153301902,"material_cfg":153301002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301902":{"recipe_id":11228,"main_level":1,"cap":99,"target":153301012,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"153301012":{"recipe_id":11229,"main_level":1,"cap":99,"target":153301112,"material_cfg":153301002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301112":{"recipe_id":11230,"main_level":1,"cap":99,"target":153301212,"material_cfg":153301002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301212":{"recipe_id":11231,"main_level":1,"cap":99,"target":153301312,"material_cfg":153301002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301312":{"recipe_id":11232,"main_level":1,"cap":99,"target":153301412,"material_cfg":153301002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301412":{"recipe_id":11233,"main_level":1,"cap":99,"target":153301512,"material_cfg":153301002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301512":{"recipe_id":11234,"main_level":1,"cap":99,"target":153301612,"material_cfg":153301002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301612":{"recipe_id":11235,"main_level":1,"cap":99,"target":153301712,"material_cfg":153301002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301712":{"recipe_id":11236,"main_level":1,"cap":99,"target":153301812,"material_cfg":153301002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301812":{"recipe_id":11237,"main_level":1,"cap":99,"target":153301912,"material_cfg":153301002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301912":{"recipe_id":11238,"main_level":1,"cap":99,"target":153301022,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"153301022":{"recipe_id":11239,"main_level":1,"cap":99,"target":153301122,"material_cfg":153301002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301122":{"recipe_id":11240,"main_level":1,"cap":99,"target":153301222,"material_cfg":153301002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301222":{"recipe_id":11241,"main_level":1,"cap":99,"target":153301322,"material_cfg":153301002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301322":{"recipe_id":11242,"main_level":1,"cap":99,"target":153301422,"material_cfg":153301002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301422":{"recipe_id":11243,"main_level":1,"cap":99,"target":153301522,"material_cfg":153301002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301522":{"recipe_id":11244,"main_level":1,"cap":99,"target":153301622,"material_cfg":153301002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301622":{"recipe_id":11245,"main_level":1,"cap":99,"target":153301722,"material_cfg":153301002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301722":{"recipe_id":11246,"main_level":1,"cap":99,"target":153301822,"material_cfg":153301002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"153301822":{"recipe_id":11247,"main_level":1,"cap":99,"target":153301922,"material_cfg":153301002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"158101003":{"recipe_id":12075,"main_level":25,"cap":25,"target":158101103,"material_cfg":158101003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101103":{"recipe_id":12076,"main_level":30,"cap":30,"target":158101203,"material_cfg":158101003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101203":{"recipe_id":12077,"main_level":35,"cap":35,"target":158101303,"material_cfg":158101003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158101303":{"recipe_id":12078,"main_level":40,"cap":40,"target":158503005,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158503005":{"recipe_id":12079,"main_level":45,"cap":45,"target":158503105,"material_cfg":158503005,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503105":{"recipe_id":12080,"main_level":50,"cap":50,"target":158503205,"material_cfg":158503005,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503205":{"recipe_id":12081,"main_level":55,"cap":55,"target":158503305,"material_cfg":158503005,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503305":{"recipe_id":12082,"main_level":60,"cap":60,"target":158503405,"material_cfg":158503005,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503405":{"recipe_id":12083,"main_level":60,"cap":60,"target":158503505,"material_cfg":158503005,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503505":{"recipe_id":12084,"main_level":60,"cap":60,"target":158503605,"material_cfg":158503005,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158503605":{"recipe_id":12085,"main_level":60,"cap":60,"target":156502005,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"156502005":{"recipe_id":11016,"main_level":1,"cap":60,"target":156502105,"material_cfg":156502005,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502105":{"recipe_id":11017,"main_level":1,"cap":65,"target":156502205,"material_cfg":156502005,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502205":{"recipe_id":11018,"main_level":1,"cap":70,"target":156502305,"material_cfg":156502005,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502305":{"recipe_id":11019,"main_level":1,"cap":75,"target":156502405,"material_cfg":156502005,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502405":{"recipe_id":11020,"main_level":1,"cap":80,"target":156502505,"material_cfg":156502005,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502505":{"recipe_id":11021,"main_level":1,"cap":85,"target":156502605,"material_cfg":156502005,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502605":{"recipe_id":11022,"main_level":1,"cap":90,"target":156502705,"material_cfg":156502005,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502705":{"recipe_id":11023,"main_level":1,"cap":95,"target":156502805,"material_cfg":156502005,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502805":{"recipe_id":11024,"main_level":1,"cap":99,"target":156502905,"material_cfg":156502005,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502905":{"recipe_id":11025,"main_level":1,"cap":99,"target":156502015,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"156502015":{"recipe_id":11026,"main_level":1,"cap":99,"target":156502115,"material_cfg":156502005,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502115":{"recipe_id":11027,"main_level":1,"cap":99,"target":156502215,"material_cfg":156502005,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502215":{"recipe_id":11028,"main_level":1,"cap":99,"target":156502315,"material_cfg":156502005,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502315":{"recipe_id":11029,"main_level":1,"cap":99,"target":156502415,"material_cfg":156502005,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502415":{"recipe_id":11030,"main_level":1,"cap":99,"target":156502515,"material_cfg":156502005,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502515":{"recipe_id":11031,"main_level":1,"cap":99,"target":156502615,"material_cfg":156502005,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502615":{"recipe_id":11032,"main_level":1,"cap":99,"target":156502715,"material_cfg":156502005,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502715":{"recipe_id":11033,"main_level":1,"cap":99,"target":156502815,"material_cfg":156502005,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502815":{"recipe_id":11034,"main_level":1,"cap":99,"target":156502915,"material_cfg":156502005,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502915":{"recipe_id":11035,"main_level":1,"cap":99,"target":156502025,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"156502025":{"recipe_id":11036,"main_level":1,"cap":99,"target":156502125,"material_cfg":156502005,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502125":{"recipe_id":11037,"main_level":1,"cap":99,"target":156502225,"material_cfg":156502005,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502225":{"recipe_id":11038,"main_level":1,"cap":99,"target":156502325,"material_cfg":156502005,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502325":{"recipe_id":11039,"main_level":1,"cap":99,"target":156502425,"material_cfg":156502005,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502425":{"recipe_id":11040,"main_level":1,"cap":99,"target":156502525,"material_cfg":156502005,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502525":{"recipe_id":11041,"main_level":1,"cap":99,"target":156502625,"material_cfg":156502005,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502625":{"recipe_id":11042,"main_level":1,"cap":99,"target":156502725,"material_cfg":156502005,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502725":{"recipe_id":11043,"main_level":1,"cap":99,"target":156502825,"material_cfg":156502005,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502825":{"recipe_id":11044,"main_level":1,"cap":99,"target":156502925,"material_cfg":156502005,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"158201003":{"recipe_id":12086,"main_level":25,"cap":25,"target":158201103,"material_cfg":158201003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201103":{"recipe_id":12087,"main_level":30,"cap":30,"target":158201203,"material_cfg":158201003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201203":{"recipe_id":12088,"main_level":35,"cap":35,"target":158201303,"material_cfg":158201003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158201303":{"recipe_id":12089,"main_level":40,"cap":40,"target":158103003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158103003":{"recipe_id":12090,"main_level":45,"cap":45,"target":158103103,"material_cfg":158103003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103103":{"recipe_id":12091,"main_level":50,"cap":50,"target":158103203,"material_cfg":158103003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103203":{"recipe_id":12092,"main_level":55,"cap":55,"target":158103303,"material_cfg":158103003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103303":{"recipe_id":12093,"main_level":60,"cap":60,"target":158103403,"material_cfg":158103003,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103403":{"recipe_id":12094,"main_level":60,"cap":60,"target":158103503,"material_cfg":158103003,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103503":{"recipe_id":12095,"main_level":60,"cap":60,"target":158103603,"material_cfg":158103003,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158103603":{"recipe_id":12096,"main_level":60,"cap":60,"target":155101002,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"155101002":{"recipe_id":10958,"main_level":1,"cap":60,"target":155101102,"material_cfg":155101002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101102":{"recipe_id":10959,"main_level":1,"cap":65,"target":155101202,"material_cfg":155101002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101202":{"recipe_id":10960,"main_level":1,"cap":70,"target":155101302,"material_cfg":155101002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101302":{"recipe_id":10961,"main_level":1,"cap":75,"target":155101402,"material_cfg":155101002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101402":{"recipe_id":10962,"main_level":1,"cap":80,"target":155101502,"material_cfg":155101002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101502":{"recipe_id":10963,"main_level":1,"cap":85,"target":155101602,"material_cfg":155101002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101602":{"recipe_id":10964,"main_level":1,"cap":90,"target":155101702,"material_cfg":155101002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101702":{"recipe_id":10965,"main_level":1,"cap":95,"target":155101802,"material_cfg":155101002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101802":{"recipe_id":10966,"main_level":1,"cap":99,"target":155101902,"material_cfg":155101002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101902":{"recipe_id":10967,"main_level":1,"cap":99,"target":155101012,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"155101012":{"recipe_id":10968,"main_level":1,"cap":99,"target":155101112,"material_cfg":155101002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101112":{"recipe_id":10969,"main_level":1,"cap":99,"target":155101212,"material_cfg":155101002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101212":{"recipe_id":10970,"main_level":1,"cap":99,"target":155101312,"material_cfg":155101002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101312":{"recipe_id":10971,"main_level":1,"cap":99,"target":155101412,"material_cfg":155101002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101412":{"recipe_id":10972,"main_level":1,"cap":99,"target":155101512,"material_cfg":155101002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101512":{"recipe_id":10973,"main_level":1,"cap":99,"target":155101612,"material_cfg":155101002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101612":{"recipe_id":10974,"main_level":1,"cap":99,"target":155101712,"material_cfg":155101002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101712":{"recipe_id":10975,"main_level":1,"cap":99,"target":155101812,"material_cfg":155101002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101812":{"recipe_id":10976,"main_level":1,"cap":99,"target":155101912,"material_cfg":155101002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101912":{"recipe_id":10977,"main_level":1,"cap":99,"target":155101022,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"155101022":{"recipe_id":10978,"main_level":1,"cap":99,"target":155101122,"material_cfg":155101002,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101122":{"recipe_id":10979,"main_level":1,"cap":99,"target":155101222,"material_cfg":155101002,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101222":{"recipe_id":10980,"main_level":1,"cap":99,"target":155101322,"material_cfg":155101002,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101322":{"recipe_id":10981,"main_level":1,"cap":99,"target":155101422,"material_cfg":155101002,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101422":{"recipe_id":10982,"main_level":1,"cap":99,"target":155101522,"material_cfg":155101002,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101522":{"recipe_id":10983,"main_level":1,"cap":99,"target":155101622,"material_cfg":155101002,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101622":{"recipe_id":10984,"main_level":1,"cap":99,"target":155101722,"material_cfg":155101002,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101722":{"recipe_id":10985,"main_level":1,"cap":99,"target":155101822,"material_cfg":155101002,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"155101822":{"recipe_id":10986,"main_level":1,"cap":99,"target":155101922,"material_cfg":155101002,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"158401002":{"recipe_id":12097,"main_level":25,"cap":25,"target":158401102,"material_cfg":158401002,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401102":{"recipe_id":12098,"main_level":30,"cap":30,"target":158401202,"material_cfg":158401002,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401202":{"recipe_id":12099,"main_level":35,"cap":35,"target":158401302,"material_cfg":158401002,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158401302":{"recipe_id":12100,"main_level":40,"cap":40,"target":158403003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158403003":{"recipe_id":12101,"main_level":45,"cap":45,"target":158403103,"material_cfg":158403003,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403103":{"recipe_id":12102,"main_level":50,"cap":50,"target":158403203,"material_cfg":158403003,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403203":{"recipe_id":12103,"main_level":55,"cap":55,"target":158403303,"material_cfg":158403003,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403303":{"recipe_id":12104,"main_level":60,"cap":60,"target":158403403,"material_cfg":158403003,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403403":{"recipe_id":12105,"main_level":60,"cap":60,"target":158403503,"material_cfg":158403003,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403503":{"recipe_id":12106,"main_level":60,"cap":60,"target":158403603,"material_cfg":158403003,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158403603":{"recipe_id":12107,"main_level":60,"cap":60,"target":154402003,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"154402003":{"recipe_id":11335,"main_level":1,"cap":60,"target":154402103,"material_cfg":154402003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402103":{"recipe_id":11336,"main_level":1,"cap":65,"target":154402203,"material_cfg":154402003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402203":{"recipe_id":11337,"main_level":1,"cap":70,"target":154402303,"material_cfg":154402003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402303":{"recipe_id":11338,"main_level":1,"cap":75,"target":154402403,"material_cfg":154402003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402403":{"recipe_id":11339,"main_level":1,"cap":80,"target":154402503,"material_cfg":154402003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402503":{"recipe_id":11340,"main_level":1,"cap":85,"target":154402603,"material_cfg":154402003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402603":{"recipe_id":11341,"main_level":1,"cap":90,"target":154402703,"material_cfg":154402003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402703":{"recipe_id":11342,"main_level":1,"cap":95,"target":154402803,"material_cfg":154402003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402803":{"recipe_id":11343,"main_level":1,"cap":99,"target":154402903,"material_cfg":154402003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402903":{"recipe_id":11344,"main_level":1,"cap":99,"target":154402013,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"154402013":{"recipe_id":11345,"main_level":1,"cap":99,"target":154402113,"material_cfg":154402003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402113":{"recipe_id":11346,"main_level":1,"cap":99,"target":154402213,"material_cfg":154402003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402213":{"recipe_id":11347,"main_level":1,"cap":99,"target":154402313,"material_cfg":154402003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402313":{"recipe_id":11348,"main_level":1,"cap":99,"target":154402413,"material_cfg":154402003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402413":{"recipe_id":11349,"main_level":1,"cap":99,"target":154402513,"material_cfg":154402003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402513":{"recipe_id":11350,"main_level":1,"cap":99,"target":154402613,"material_cfg":154402003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402613":{"recipe_id":11351,"main_level":1,"cap":99,"target":154402713,"material_cfg":154402003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402713":{"recipe_id":11352,"main_level":1,"cap":99,"target":154402813,"material_cfg":154402003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402813":{"recipe_id":11353,"main_level":1,"cap":99,"target":154402913,"material_cfg":154402003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402913":{"recipe_id":11354,"main_level":1,"cap":99,"target":154402023,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"154402023":{"recipe_id":11355,"main_level":1,"cap":99,"target":154402123,"material_cfg":154402003,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402123":{"recipe_id":11356,"main_level":1,"cap":99,"target":154402223,"material_cfg":154402003,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402223":{"recipe_id":11357,"main_level":1,"cap":99,"target":154402323,"material_cfg":154402003,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402323":{"recipe_id":11358,"main_level":1,"cap":99,"target":154402423,"material_cfg":154402003,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402423":{"recipe_id":11359,"main_level":1,"cap":99,"target":154402523,"material_cfg":154402003,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402523":{"recipe_id":11360,"main_level":1,"cap":99,"target":154402623,"material_cfg":154402003,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402623":{"recipe_id":11361,"main_level":1,"cap":99,"target":154402723,"material_cfg":154402003,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402723":{"recipe_id":11362,"main_level":1,"cap":99,"target":154402823,"material_cfg":154402003,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"154402823":{"recipe_id":11363,"main_level":1,"cap":99,"target":154402923,"material_cfg":154402003,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"158602008":{"recipe_id":12108,"main_level":25,"cap":25,"target":158602108,"material_cfg":158602008,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602108":{"recipe_id":12109,"main_level":30,"cap":30,"target":158602208,"material_cfg":158602008,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602208":{"recipe_id":12110,"main_level":35,"cap":35,"target":158602308,"material_cfg":158602008,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158602308":{"recipe_id":12111,"main_level":40,"cap":40,"target":158603008,"material_cfg":0,"material_level":0,"money":30000,"items":{"6075":5}},"158603008":{"recipe_id":12112,"main_level":45,"cap":45,"target":158603108,"material_cfg":158603008,"material_level":1,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603108":{"recipe_id":12113,"main_level":50,"cap":50,"target":158603208,"material_cfg":158603008,"material_level":1,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603208":{"recipe_id":12114,"main_level":55,"cap":55,"target":158603308,"material_cfg":158603008,"material_level":1,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603308":{"recipe_id":12115,"main_level":60,"cap":60,"target":158603408,"material_cfg":158603008,"material_level":1,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603408":{"recipe_id":12116,"main_level":60,"cap":60,"target":158603508,"material_cfg":158603008,"material_level":1,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603508":{"recipe_id":12117,"main_level":60,"cap":60,"target":158603608,"material_cfg":158603008,"material_level":1,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5}},"158603608":{"recipe_id":12118,"main_level":60,"cap":60,"target":156502008,"material_cfg":0,"material_level":0,"money":30000,"items":{"6076":5}},"156502008":{"recipe_id":11306,"main_level":1,"cap":60,"target":156502108,"material_cfg":156502008,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502108":{"recipe_id":11307,"main_level":1,"cap":65,"target":156502208,"material_cfg":156502008,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502208":{"recipe_id":11308,"main_level":1,"cap":70,"target":156502308,"material_cfg":156502008,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502308":{"recipe_id":11309,"main_level":1,"cap":75,"target":156502408,"material_cfg":156502008,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502408":{"recipe_id":11310,"main_level":1,"cap":80,"target":156502508,"material_cfg":156502008,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502508":{"recipe_id":11311,"main_level":1,"cap":85,"target":156502608,"material_cfg":156502008,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502608":{"recipe_id":11312,"main_level":1,"cap":90,"target":156502708,"material_cfg":156502008,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502708":{"recipe_id":11313,"main_level":1,"cap":95,"target":156502808,"material_cfg":156502008,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502808":{"recipe_id":11314,"main_level":1,"cap":99,"target":156502908,"material_cfg":156502008,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502908":{"recipe_id":11315,"main_level":1,"cap":99,"target":156502018,"material_cfg":0,"material_level":0,"money":0,"items":{"520000001":1,"520000002":1}},"156502018":{"recipe_id":11316,"main_level":1,"cap":99,"target":156502118,"material_cfg":156502008,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502118":{"recipe_id":11317,"main_level":1,"cap":99,"target":156502218,"material_cfg":156502008,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502218":{"recipe_id":11318,"main_level":1,"cap":99,"target":156502318,"material_cfg":156502008,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502318":{"recipe_id":11319,"main_level":1,"cap":99,"target":156502418,"material_cfg":156502008,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502418":{"recipe_id":11320,"main_level":1,"cap":99,"target":156502518,"material_cfg":156502008,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502518":{"recipe_id":11321,"main_level":1,"cap":99,"target":156502618,"material_cfg":156502008,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502618":{"recipe_id":11322,"main_level":1,"cap":99,"target":156502718,"material_cfg":156502008,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502718":{"recipe_id":11323,"main_level":1,"cap":99,"target":156502818,"material_cfg":156502008,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502818":{"recipe_id":11324,"main_level":1,"cap":99,"target":156502918,"material_cfg":156502008,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502918":{"recipe_id":11325,"main_level":1,"cap":99,"target":156502028,"material_cfg":0,"material_level":0,"money":0,"items":{"530000001":1,"530000002":1}},"156502028":{"recipe_id":11326,"main_level":1,"cap":99,"target":156502128,"material_cfg":156502008,"material_level":1,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502128":{"recipe_id":11327,"main_level":1,"cap":99,"target":156502228,"material_cfg":156502008,"material_level":1,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502228":{"recipe_id":11328,"main_level":1,"cap":99,"target":156502328,"material_cfg":156502008,"material_level":1,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502328":{"recipe_id":11329,"main_level":1,"cap":99,"target":156502428,"material_cfg":156502008,"material_level":1,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502428":{"recipe_id":11330,"main_level":1,"cap":99,"target":156502528,"material_cfg":156502008,"material_level":1,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502528":{"recipe_id":11331,"main_level":1,"cap":99,"target":156502628,"material_cfg":156502008,"material_level":1,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502628":{"recipe_id":11332,"main_level":1,"cap":99,"target":156502728,"material_cfg":156502008,"material_level":1,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502728":{"recipe_id":11333,"main_level":1,"cap":99,"target":156502828,"material_cfg":156502008,"material_level":1,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"156502828":{"recipe_id":11334,"main_level":1,"cap":99,"target":156502928,"material_cfg":156502008,"material_level":1,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}}}
const J93_CAPS={"148101001":5,"148101101":10,"148101201":15,"148101301":20,"158301001":25,"158301101":30,"158301201":35,"158301301":40,"158103002":45,"158103102":50,"158103202":55,"158103302":60,"158103402":60,"158103502":60,"158103602":60,"148101002":5,"148101102":10,"148101202":15,"148101302":20,"158101002":25,"158101102":30,"158101202":35,"158101302":40,"158503001":45,"158503101":50,"158503201":55,"158503301":60,"158503401":60,"158503501":60,"158503601":60,"148201001":5,"148201101":10,"148201201":15,"148201301":20,"158101001":25,"158101101":30,"158101201":35,"158101301":40,"158403002":45,"158403102":50,"158403202":55,"158403302":60,"158403402":60,"158403502":60,"158403602":60,"148201002":5,"148201102":10,"148201202":15,"148201302":20,"158301002":25,"158301102":30,"158301202":35,"158301302":40,"158403001":45,"158403101":50,"158403201":55,"158403301":60,"158403401":60,"158403501":60,"158403601":60,"148301001":5,"148301101":10,"148301201":15,"148301301":20,"158201001":25,"158201101":30,"158201201":35,"158201301":40,"158203002":45,"158203102":50,"158203202":55,"158203302":60,"158203402":60,"158203502":60,"158203602":60,"148301002":5,"148301102":10,"148301202":15,"148301302":20,"158201002":25,"158201102":30,"158201202":35,"158201302":40,"158303001":45,"158303101":50,"158303201":55,"158303301":60,"158303401":60,"158303501":60,"158303601":60,"158101003":25,"158101103":30,"158101203":35,"158101303":40,"158503005":45,"158503105":50,"158503205":55,"158503305":60,"158503405":60,"158503505":60,"158503605":60,"158201003":25,"158201103":30,"158201203":35,"158201303":40,"158103003":45,"158103103":50,"158103203":55,"158103303":60,"158103403":60,"158103503":60,"158103603":60,"158401002":25,"158401102":30,"158401202":35,"158401302":40,"158403003":45,"158403103":50,"158403203":55,"158403303":60,"158403403":60,"158403503":60,"158403603":60,"158602008":25,"158602108":30,"158602208":35,"158602308":40,"158603008":45,"158603108":50,"158603208":55,"158603308":60,"158603408":60,"158603508":60,"158603608":60}
const J93_PLAN={"A10B_93D6J_STOCK_196":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_196"},"main_cfg":158301002,"main_iid":935,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3397,"m_NowMaxHp":3397,"m_bt_level":0.0,"m_card_id":158301002,"m_card_inst_id":10001,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_203":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_203"},"main_cfg":158301102,"main_iid":935,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3397,"m_NowMaxHp":3397,"m_bt_level":0.0,"m_card_id":158301002,"m_card_inst_id":10002,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_210":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_210"},"main_cfg":158301202,"main_iid":935,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3397,"m_NowMaxHp":3397,"m_bt_level":0.0,"m_card_id":158301002,"m_card_inst_id":10003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_217":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_217"},"main_cfg":158301302,"main_iid":935,"money":20000,"items":{"6075":5,"7018":5},"card":null},"A10B_93D6J_STOCK_224":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_224"},"main_cfg":158403001,"main_iid":935,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10004,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_231":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_231"},"main_cfg":158403101,"main_iid":935,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10005,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_238":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_238"},"main_cfg":158403201,"main_iid":935,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10006,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_245":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_245"},"main_cfg":158403301,"main_iid":935,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10007,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_252":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_252"},"main_cfg":158403401,"main_iid":935,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10008,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_254":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_254"},"main_cfg":158403501,"main_iid":935,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":6782,"m_NowMaxHp":6782,"m_bt_level":0.0,"m_card_id":158403001,"m_card_inst_id":10009,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_256":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_256"},"main_cfg":158403601,"main_iid":935,"money":30000,"items":{"6076":5},"card":null},"A10B_93D6J_STOCK_258":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_258"},"main_cfg":154402001,"main_iid":935,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10010,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_260":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_260"},"main_cfg":154402101,"main_iid":935,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10011,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_262":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_262"},"main_cfg":154402201,"main_iid":935,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10012,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_264":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_264"},"main_cfg":154402301,"main_iid":935,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10013,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_266":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_266"},"main_cfg":154402401,"main_iid":935,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10014,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_268":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_268"},"main_cfg":154402501,"main_iid":935,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10015,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_270":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_270"},"main_cfg":154402601,"main_iid":935,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10016,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_272":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_272"},"main_cfg":154402701,"main_iid":935,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10017,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_274":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_274"},"main_cfg":154402801,"main_iid":935,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10018,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_276":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_276"},"main_cfg":154402901,"main_iid":935,"money":0,"items":{"520000001":1,"520000002":1},"card":null},"A10B_93D6J_STOCK_278":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_278"},"main_cfg":154402011,"main_iid":935,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10019,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_280":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_280"},"main_cfg":154402111,"main_iid":935,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10020,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_282":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_282"},"main_cfg":154402211,"main_iid":935,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10021,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_284":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_284"},"main_cfg":154402311,"main_iid":935,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10022,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_286":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_286"},"main_cfg":154402411,"main_iid":935,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10023,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_288":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_288"},"main_cfg":154402511,"main_iid":935,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10024,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_290":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_290"},"main_cfg":154402611,"main_iid":935,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10025,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_292":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_292"},"main_cfg":154402711,"main_iid":935,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10026,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_294":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_294"},"main_cfg":154402811,"main_iid":935,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10027,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_296":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_296"},"main_cfg":154402911,"main_iid":935,"money":0,"items":{"530000001":1,"530000002":1},"card":null},"A10B_93D6J_STOCK_298":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_298"},"main_cfg":154402021,"main_iid":935,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10028,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_300":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_300"},"main_cfg":154402121,"main_iid":935,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10029,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_302":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_302"},"main_cfg":154402221,"main_iid":935,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10030,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_304":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_304"},"main_cfg":154402321,"main_iid":935,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10031,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_306":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_306"},"main_cfg":154402421,"main_iid":935,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10032,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_308":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_308"},"main_cfg":154402521,"main_iid":935,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10033,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_310":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_310"},"main_cfg":154402621,"main_iid":935,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10034,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_312":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_312"},"main_cfg":154402721,"main_iid":935,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10035,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6J_STOCK_314":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_314"},"main_cfg":154402821,"main_iid":935,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1658,"m_NowMaxHp":1658,"m_bt_level":0.0,"m_card_id":154402001,"m_card_inst_id":10036,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}}}
const K93_SEED="94fb00120557705736a6a92d5508dfc6ffe63940405680a52856813cf9468156"
const K93_PLAN={"A10B_93D6K_LEX_STOCK_316":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_316"},"main_cfg":154402921,"main_iid":935,"money":0,"items":{},"card":{"m_NowDamagedState":0.0,"m_NowHp":7066,"m_NowMaxHp":7066,"m_bt_level":0.0,"m_card_id":148101001,"m_card_inst_id":11001,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_317":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_317"},"main_cfg":148101001,"main_iid":11001,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":4},"card":{"m_NowDamagedState":0.0,"m_NowHp":7066,"m_NowMaxHp":7066,"m_bt_level":0.0,"m_card_id":148101001,"m_card_inst_id":12001,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_323":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_323"},"main_cfg":148101101,"main_iid":11001,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":7066,"m_NowMaxHp":7066,"m_bt_level":0.0,"m_card_id":148101001,"m_card_inst_id":12002,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_330":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_330"},"main_cfg":148101201,"main_iid":11001,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":7066,"m_NowMaxHp":7066,"m_bt_level":0.0,"m_card_id":148101001,"m_card_inst_id":12003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_337":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_337"},"main_cfg":148101301,"main_iid":11001,"money":20000,"items":{"6074":5,"7018":5},"card":null},"A10B_93D6K_LEX_STOCK_344":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_344"},"main_cfg":158301001,"main_iid":11001,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":14110,"m_NowMaxHp":14110,"m_bt_level":0.0,"m_card_id":158301001,"m_card_inst_id":12005,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_351":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_351"},"main_cfg":158301101,"main_iid":11001,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":14110,"m_NowMaxHp":14110,"m_bt_level":0.0,"m_card_id":158301001,"m_card_inst_id":12006,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_358":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_358"},"main_cfg":158301201,"main_iid":11001,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":14110,"m_NowMaxHp":14110,"m_bt_level":0.0,"m_card_id":158301001,"m_card_inst_id":12007,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_365":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_365"},"main_cfg":158301301,"main_iid":11001,"money":30000,"items":{"6075":5,"7018":5},"card":null},"A10B_93D6K_LEX_STOCK_372":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_372"},"main_cfg":158103002,"main_iid":11001,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12009,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_379":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_379"},"main_cfg":158103102,"main_iid":11001,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12010,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_386":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_386"},"main_cfg":158103202,"main_iid":11001,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12011,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_393":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_393"},"main_cfg":158103302,"main_iid":11001,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12012,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_400":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_400"},"main_cfg":158103402,"main_iid":11001,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12013,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_402":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_402"},"main_cfg":158103502,"main_iid":11001,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":28173,"m_NowMaxHp":28173,"m_bt_level":0.0,"m_card_id":158103002,"m_card_inst_id":12014,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_404":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_404"},"main_cfg":158103602,"main_iid":11001,"money":30000,"items":{"6076":5},"card":null},"A10B_93D6K_LEX_STOCK_406":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_406"},"main_cfg":155102003,"main_iid":11001,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12016,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_408":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_408"},"main_cfg":155102103,"main_iid":11001,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12017,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_410":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_410"},"main_cfg":155102203,"main_iid":11001,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12018,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_412":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_412"},"main_cfg":155102303,"main_iid":11001,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12019,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_414":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_414"},"main_cfg":155102403,"main_iid":11001,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12020,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_416":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_416"},"main_cfg":155102503,"main_iid":11001,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12021,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_418":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_418"},"main_cfg":155102603,"main_iid":11001,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12022,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_420":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_420"},"main_cfg":155102703,"main_iid":11001,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12023,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_422":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_422"},"main_cfg":155102803,"main_iid":11001,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12024,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_424":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_424"},"main_cfg":155102903,"main_iid":11001,"money":0,"items":{"520000001":1,"520000002":1},"card":null},"A10B_93D6K_LEX_STOCK_426":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_426"},"main_cfg":155102013,"main_iid":11001,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12026,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_428":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_428"},"main_cfg":155102113,"main_iid":11001,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12027,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_430":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_430"},"main_cfg":155102213,"main_iid":11001,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12028,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_432":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_432"},"main_cfg":155102313,"main_iid":11001,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12029,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_434":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_434"},"main_cfg":155102413,"main_iid":11001,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12030,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_436":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_436"},"main_cfg":155102513,"main_iid":11001,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12031,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_438":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_438"},"main_cfg":155102613,"main_iid":11001,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12032,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_440":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_440"},"main_cfg":155102713,"main_iid":11001,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12033,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_442":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_442"},"main_cfg":155102813,"main_iid":11001,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12034,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_444":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_444"},"main_cfg":155102913,"main_iid":11001,"money":0,"items":{"530000001":1,"530000002":1},"card":null},"A10B_93D6K_LEX_STOCK_446":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_446"},"main_cfg":155102023,"main_iid":11001,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12036,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_448":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_448"},"main_cfg":155102123,"main_iid":11001,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12037,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_450":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_450"},"main_cfg":155102223,"main_iid":11001,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12038,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_452":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_452"},"main_cfg":155102323,"main_iid":11001,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12039,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_454":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_454"},"main_cfg":155102423,"main_iid":11001,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12040,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_456":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_456"},"main_cfg":155102523,"main_iid":11001,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12041,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_458":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_458"},"main_cfg":155102623,"main_iid":11001,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12042,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_460":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_460"},"main_cfg":155102723,"main_iid":11001,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12043,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_LEX_STOCK_462":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_LEX_STOCK_462"},"main_cfg":155102823,"main_iid":11001,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3892,"m_NowMaxHp":3892,"m_bt_level":0.0,"m_card_id":155102003,"m_card_inst_id":12044,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_316":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_316"},"main_cfg":154402921,"main_iid":935,"money":0,"items":{},"card":{"m_NowDamagedState":0.0,"m_NowHp":1977,"m_NowMaxHp":1977,"m_bt_level":0.0,"m_card_id":158602008,"m_card_inst_id":11002,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_317":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_317"},"main_cfg":158602008,"main_iid":11002,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":24},"card":{"m_NowDamagedState":0.0,"m_NowHp":1977,"m_NowMaxHp":1977,"m_bt_level":0.0,"m_card_id":158602008,"m_card_inst_id":12001,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_343":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_343"},"main_cfg":158602108,"main_iid":11002,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1977,"m_NowMaxHp":1977,"m_bt_level":0.0,"m_card_id":158602008,"m_card_inst_id":12002,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_350":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_350"},"main_cfg":158602208,"main_iid":11002,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1977,"m_NowMaxHp":1977,"m_bt_level":0.0,"m_card_id":158602008,"m_card_inst_id":12003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_357":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_357"},"main_cfg":158602308,"main_iid":11002,"money":30000,"items":{"6075":5,"7018":5},"card":null},"A10B_93D6K_EUG_STOCK_364":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_364"},"main_cfg":158603008,"main_iid":11002,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12005,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_371":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_371"},"main_cfg":158603108,"main_iid":11002,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12006,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_378":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_378"},"main_cfg":158603208,"main_iid":11002,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12007,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_385":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_385"},"main_cfg":158603308,"main_iid":11002,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12008,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_392":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_392"},"main_cfg":158603408,"main_iid":11002,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12009,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_394":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_394"},"main_cfg":158603508,"main_iid":11002,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":3950,"m_NowMaxHp":3950,"m_bt_level":0.0,"m_card_id":158603008,"m_card_inst_id":12010,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_396":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_396"},"main_cfg":158603608,"main_iid":11002,"money":30000,"items":{"6076":5},"card":null},"A10B_93D6K_EUG_STOCK_398":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_398"},"main_cfg":156502008,"main_iid":11002,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12012,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_400":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_400"},"main_cfg":156502108,"main_iid":11002,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12013,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_402":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_402"},"main_cfg":156502208,"main_iid":11002,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12014,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_404":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_404"},"main_cfg":156502308,"main_iid":11002,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12015,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_406":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_406"},"main_cfg":156502408,"main_iid":11002,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12016,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_408":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_408"},"main_cfg":156502508,"main_iid":11002,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12017,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_410":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_410"},"main_cfg":156502608,"main_iid":11002,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12018,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_412":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_412"},"main_cfg":156502708,"main_iid":11002,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12019,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_414":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_414"},"main_cfg":156502808,"main_iid":11002,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12020,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_416":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_416"},"main_cfg":156502908,"main_iid":11002,"money":0,"items":{"520000001":1,"520000002":1},"card":null},"A10B_93D6K_EUG_STOCK_418":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_418"},"main_cfg":156502018,"main_iid":11002,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12022,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_420":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_420"},"main_cfg":156502118,"main_iid":11002,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12023,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_422":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_422"},"main_cfg":156502218,"main_iid":11002,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12024,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_424":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_424"},"main_cfg":156502318,"main_iid":11002,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12025,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_426":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_426"},"main_cfg":156502418,"main_iid":11002,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12026,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_428":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_428"},"main_cfg":156502518,"main_iid":11002,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12027,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_430":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_430"},"main_cfg":156502618,"main_iid":11002,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12028,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_432":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_432"},"main_cfg":156502718,"main_iid":11002,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12029,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_434":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_434"},"main_cfg":156502818,"main_iid":11002,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12030,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_436":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_436"},"main_cfg":156502918,"main_iid":11002,"money":0,"items":{"530000001":1,"530000002":1},"card":null},"A10B_93D6K_EUG_STOCK_438":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_438"},"main_cfg":156502028,"main_iid":11002,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12032,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_440":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_440"},"main_cfg":156502128,"main_iid":11002,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12033,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_442":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_442"},"main_cfg":156502228,"main_iid":11002,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12034,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_444":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_444"},"main_cfg":156502328,"main_iid":11002,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12035,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_446":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_446"},"main_cfg":156502428,"main_iid":11002,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12036,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_448":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_448"},"main_cfg":156502528,"main_iid":11002,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12037,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_450":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_450"},"main_cfg":156502628,"main_iid":11002,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12038,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_452":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_452"},"main_cfg":156502728,"main_iid":11002,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12039,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_EUG_STOCK_454":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_EUG_STOCK_454"},"main_cfg":156502828,"main_iid":11002,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4698,"m_NowMaxHp":4698,"m_bt_level":0.0,"m_card_id":156502008,"m_card_inst_id":12040,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_316":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_316"},"main_cfg":154402921,"main_iid":935,"money":0,"items":{},"card":{"m_NowDamagedState":0.0,"m_NowHp":2364,"m_NowMaxHp":2364,"m_bt_level":0.0,"m_card_id":148301002,"m_card_inst_id":11003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_317":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_317"},"main_cfg":148301002,"main_iid":11003,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":4},"card":{"m_NowDamagedState":0.0,"m_NowHp":2364,"m_NowMaxHp":2364,"m_bt_level":0.0,"m_card_id":148301002,"m_card_inst_id":12001,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_323":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_323"},"main_cfg":148301102,"main_iid":11003,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":2364,"m_NowMaxHp":2364,"m_bt_level":0.0,"m_card_id":148301002,"m_card_inst_id":12002,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_330":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_330"},"main_cfg":148301202,"main_iid":11003,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":2364,"m_NowMaxHp":2364,"m_bt_level":0.0,"m_card_id":148301002,"m_card_inst_id":12003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_337":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_337"},"main_cfg":148301302,"main_iid":11003,"money":30000,"items":{"6074":5,"7018":5},"card":null},"A10B_93D6K_I401_STOCK_344":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_344"},"main_cfg":158201002,"main_iid":11003,"money":3000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4721,"m_NowMaxHp":4721,"m_bt_level":0.0,"m_card_id":158201002,"m_card_inst_id":12005,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_351":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_351"},"main_cfg":158201102,"main_iid":11003,"money":4000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4721,"m_NowMaxHp":4721,"m_bt_level":0.0,"m_card_id":158201002,"m_card_inst_id":12006,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_358":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_358"},"main_cfg":158201202,"main_iid":11003,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":4721,"m_NowMaxHp":4721,"m_bt_level":0.0,"m_card_id":158201002,"m_card_inst_id":12007,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_365":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_365"},"main_cfg":158201302,"main_iid":11003,"money":20000,"items":{"6075":5,"7018":5},"card":null},"A10B_93D6K_I401_STOCK_372":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_372"},"main_cfg":158303001,"main_iid":11003,"money":2000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12009,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_379":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_379"},"main_cfg":158303101,"main_iid":11003,"money":6000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12010,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_386":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_386"},"main_cfg":158303201,"main_iid":11003,"money":9000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12011,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_393":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_393"},"main_cfg":158303301,"main_iid":11003,"money":12000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5,"7018":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12012,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_400":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_400"},"main_cfg":158303401,"main_iid":11003,"money":24000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12013,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_402":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_402"},"main_cfg":158303501,"main_iid":11003,"money":27000,"items":{"502000001":5,"502000002":5,"502000003":5,"502000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":9426,"m_NowMaxHp":9426,"m_bt_level":0.0,"m_card_id":158303001,"m_card_inst_id":12014,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_404":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_404"},"main_cfg":158303601,"main_iid":11003,"money":30000,"items":{"6076":5},"card":null},"A10B_93D6K_I401_STOCK_406":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_406"},"main_cfg":153301002,"main_iid":11003,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12016,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_408":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_408"},"main_cfg":153301102,"main_iid":11003,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12017,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_410":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_410"},"main_cfg":153301202,"main_iid":11003,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12018,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_412":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_412"},"main_cfg":153301302,"main_iid":11003,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12019,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_414":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_414"},"main_cfg":153301402,"main_iid":11003,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12020,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_416":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_416"},"main_cfg":153301502,"main_iid":11003,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12021,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_418":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_418"},"main_cfg":153301602,"main_iid":11003,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12022,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_420":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_420"},"main_cfg":153301702,"main_iid":11003,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12023,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_422":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_422"},"main_cfg":153301802,"main_iid":11003,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12024,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_424":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_424"},"main_cfg":153301902,"main_iid":11003,"money":0,"items":{"520000001":1,"520000002":1},"card":null},"A10B_93D6K_I401_STOCK_426":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_426"},"main_cfg":153301012,"main_iid":11003,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12026,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_428":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_428"},"main_cfg":153301112,"main_iid":11003,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12027,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_430":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_430"},"main_cfg":153301212,"main_iid":11003,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12028,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_432":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_432"},"main_cfg":153301312,"main_iid":11003,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12029,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_434":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_434"},"main_cfg":153301412,"main_iid":11003,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12030,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_436":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_436"},"main_cfg":153301512,"main_iid":11003,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12031,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_438":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_438"},"main_cfg":153301612,"main_iid":11003,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12032,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_440":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_440"},"main_cfg":153301712,"main_iid":11003,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12033,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_442":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_442"},"main_cfg":153301812,"main_iid":11003,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12034,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_444":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_444"},"main_cfg":153301912,"main_iid":11003,"money":0,"items":{"530000001":1,"530000002":1},"card":null},"A10B_93D6K_I401_STOCK_446":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_446"},"main_cfg":153301022,"main_iid":11003,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12036,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_448":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_448"},"main_cfg":153301122,"main_iid":11003,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12037,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_450":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_450"},"main_cfg":153301222,"main_iid":11003,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12038,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_452":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_452"},"main_cfg":153301322,"main_iid":11003,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12039,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_454":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_454"},"main_cfg":153301422,"main_iid":11003,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12040,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_456":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_456"},"main_cfg":153301522,"main_iid":11003,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12041,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_458":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_458"},"main_cfg":153301622,"main_iid":11003,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12042,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_460":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_460"},"main_cfg":153301722,"main_iid":11003,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12043,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}},"A10B_93D6K_I401_STOCK_462":{"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6K_I401_STOCK_462"},"main_cfg":153301822,"main_iid":11003,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"card":{"m_NowDamagedState":0.0,"m_NowHp":1063,"m_NowMaxHp":1063,"m_bt_level":0.0,"m_card_id":153301002,"m_card_inst_id":12044,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}}}
func magic93_k_enabled() -> bool:
    return OS.get_environment("JN_O13_STAGE93D6K_EXPLICIT_TEST")=="1" and a14b_scope_path(_root)
func magic93_j_scope(generation: int) -> bool:
    return generation>=196 and generation<512 and OS.get_environment("JN_O13_STAGE93D6J_EXPLICIT_TEST")=="1" and magic93_i_scope(196)
func magic93_j_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6J_TEST_STOCK_V1","STAGE93D6J_EVOLVE_ACK_V1","STAGE93D6J_FEED_ACK_V1"]
func magic93_j_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if generation<197 or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")=="STAGE93D6J_TEST_STOCK_V1":
        if tx=="A10B_93D6J_STOCK_205" and support93_t3_scope():
            return generation==206 and _same(op,magic93_j_setup(tx))
        if tx=="A10B_93D6J_STOCK_202": return magic93_p_enabled() and generation==203 and _same(op,P93_PLAN)
        if tx.begins_with("A10B_93D6K_"):
            return magic93_k_enabled() and generation>=317 and tx.ends_with("_STOCK_"+str(generation-1)) and K93_PLAN.has(tx) and _same(op,K93_PLAN[tx])
        return tx=="A10B_93D6J_STOCK_"+str(generation-1) and J93_PLAN.has(tx) and _same(op,J93_PLAN[tx])
    if op.get("kind")=="STAGE93D6J_EVOLVE_ACK_V1": return tx=="A10B_93D6J_EVOLVE_"+str(generation-1)
    return op.get("kind")=="STAGE93D6J_FEED_ACK_V1" and tx=="A10B_93D6J_FEED_"+str(generation-1)
func magic93_j_spec(cfg: int) -> Dictionary:
    return J93_SPECS.get(str(cfg),{}).duplicate(true)
const P93_SEED="8ac2ac484334fa60e4fa76ed7df3c2a1346ede00e790767a5783189f2e97b673"
const P93_PLAN={"kind":"STAGE93D6J_TEST_STOCK_V1","wire":{"tx_id":"A10B_93D6J_STOCK_202"},"main_cfg":158301002,"main_iid":935,"money":0,"items":{},"card":{"m_NowDamagedState":0,"m_NowHp":3559,"m_NowMaxHp":3559,"m_bt_level":0,"m_card_id":158301002,"m_card_inst_id":10002,"m_exp":0,"m_level":2,"m_protected":false,"m_slots":[]}}
func magic93_p_enabled() -> bool:
    return OS.get_environment("JN_O13_STAGE93D6P_EXPLICIT_TEST")=="1" and a14b_scope_path(_root) and _root.replace("\\","/").ends_with("/MULTI/A14B_LEDGER/A3_LEDGER/JN_A11O9D_o9e_cb_a2_account")
func magic93_j_setup(tx: String) -> Dictionary:
    if tx=="A10B_93D6J_STOCK_205" and support93_t3_scope():
        var plan: Dictionary=J93_PLAN["A10B_93D6J_STOCK_203"].duplicate(true)
        plan["wire"]["tx_id"]=tx
        return plan
    if tx=="A10B_93D6J_STOCK_202" and magic93_p_enabled(): return P93_PLAN.duplicate(true)
    if magic93_k_enabled() and K93_PLAN.has(tx): return K93_PLAN[tx].duplicate(true)
    return J93_PLAN.get(tx,{}).duplicate(true)
func magic93_j_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    return magic93_i_offer(state,packet,true)
func magic93_j_feed_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    return magic93_i_feed_offer(state,packet,true)

# Q2: only a private V202 fork; preserve the original 1164 packet and
# replay the same pure Q1 plan. No generic mutation or extra 1054 commit.
const Q2_POLICY=preload("res://scripts/original_brain/original_in_form_response_policy_stage93d6q1.gd")
func magic93_q2_case() -> String:
    if OS.get_environment("JN_O13_STAGE93D6Q2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6Q1_EXPLICIT_TEST")!="1" or not a14b_scope_path(_root): return ""
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    for mode in ["SINGLE","DUAL"]:
        if base.ends_with("/Q2_"+mode+"/A14B_LEDGER/A3_LEDGER"): return mode
    return ""
func magic93_q2_scope(generation: int) -> bool:
    return generation in [202,203] and magic93_j_scope(generation) and not magic93_q2_case().is_empty()
func magic93_q2_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6Q2_TEST_FORM_SETUP_V1","STAGE93D6Q2_EVOLVE_ACK_V1"]
func magic93_q2_setup() -> Dictionary:
    return {"kind":"STAGE93D6Q2_TEST_FORM_SETUP_V1","wire":{"tx_id":"A10B_93D6Q2_SETUP_202"},"case":magic93_q2_case()}
func magic93_q2_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if magic93_q2_case().is_empty() or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")=="STAGE93D6Q2_TEST_FORM_SETUP_V1": return generation==203 and tx=="A10B_93D6Q2_SETUP_202" and _same(op,magic93_q2_setup())
    return generation==204 and tx=="A10B_93D6Q2_EVOLVE_203" and op.get("kind")=="STAGE93D6Q2_EVOLVE_ACK_V1" and op.get("confirmed")==true
func magic93_q2_offer(state: Dictionary,packet: Dictionary) -> Dictionary:
    if not magic93_q2_scope(203) or not _same(packet.get("m_main_card_inst_id"),935) or not packet.get("m_make_item") is Dictionary or not _same(packet["m_make_item"].get("m_card_inst_id"),[10001,935]) or not _same(packet["m_make_item"].get("m_recipe_id"),12049): return {}
    var head: Dictionary={"state":state,"generation":203,"token":P93_SEED,"real_player_bound":false,"master_blocked":14}
    var plan: Dictionary=Q2_POLICY.new().call("plan",self,head,packet)
    if not plan.get("ok",false) or not _same(plan["affected"],[0,8] if magic93_q2_case()=="DUAL" else [0]): return {}
    return plan
func magic93_q2_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not op.get("wire") is Dictionary: return deny("93D6Q2_STATE")
    if op.get("kind")=="STAGE93D6Q2_TEST_FORM_SETUP_V1":
        if not magic93_q2_scope(202) or not _same(op,magic93_q2_setup()): return deny("93D6Q2_SETUP_SCOPE")
        var next: Dictionary=state.duplicate(true)
        var material: Dictionary=_a10_card(next,10001)
        if material.is_empty() or not material["m_slots"].is_empty() or not _same(next["forms"],[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":902,"m_pos":0},{"m_card_inst_id":901,"m_pos":2}]},{"m_form_idx":8,"m_slots":[{"m_card_inst_id":904,"m_pos":0}]}]): return deny("93D6Q2_SETUP_PREIMAGE")
        next["forms"][0]["m_slots"].append({"m_pos":3,"m_card_inst_id":10001})
        if magic93_q2_case()=="DUAL":
            next["forms"][1]["m_slots"].append({"m_pos":2,"m_card_inst_id":10001})
            if next["bag"].is_empty() or int(next["bag"][0]["m_fabao_inst_id"])!=713: return deny("93D6Q2_SETUP_GEAR")
            var gear: Dictionary=next["bag"].pop_front()
            material["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
        if not valid_state(next): return deny("93D6Q2_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_IN_FORM_SETUP"],"published":false}
    if not _shape(op,["kind","wire","confirmed"]) or not magic93_q2_binding("A10B_93D6Q2_EVOLVE_203",op,204): return deny("93D6Q2_OP")
    var w: Dictionary=op["wire"]
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),1164,1164) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("result")!=null or not w.get("packet") is Dictionary: return deny("93D6Q2_WIRE")
    var plan: Dictionary=magic93_q2_offer(state,w["packet"])
    if plan.is_empty(): return deny("93D6Q2_PLAN")
    return magic93_in_form_finish(plan,w)
func magic93_in_form_finish(plan: Dictionary,w: Dictionary) -> Dictionary:
    var normalized: Dictionary={"kind":"STAGE93D6J_EVOLVE_ACK_V1","wire":w.duplicate(true)}
    normalized["wire"]["packet"]=plan["normalized_packet"]
    var result: Dictionary=magic93_i_derive(plan["cleaned"],normalized,true)
    if not result.get("ok",false) or result.get("published",true) or not valid_state(result["state"]) or not _same(result["state"]["forms"],plan["cleaned"]["forms"]): return deny("93D6Q2_DERIVE")
    for idx in plan["affected"]: result["event_intents"].append("Event_Form_Changed")
    return result

# Q3: general business route within explicit isolated test roots. Fixture
# provisioning remains separately anchored and does NOT authorize a recipe.
const Q3_FIXTURES={"LEX":{"seed":329,"anchor":"514e3de5da94993b31b497eed807f5e43462f662d5ae7b1bfc415cce636d68b5","main":11001,"material":12002,"recipe":11986,"slots":[[8,4]],"gear":0,"target":148101201},"EUG":{"seed":342,"anchor":"58824f6992bed49cbf7765e395284fb153bd8a1c9cefbe9201ad44a69017f17e","main":11002,"material":12001,"recipe":12108,"slots":[[0,4],[8,5]],"gear":713,"target":158602108}}
func magic93_q3_fixture() -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6Q3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6Q1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_STAGE93D6K_EXPLICIT_TEST")!="1" or not a14b_scope_path(_root): return {}
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    for case_id in Q3_FIXTURES:
        if base.ends_with("/Q3_"+case_id+"/A14B_LEDGER/A3_LEDGER"): return Q3_FIXTURES[case_id].duplicate(true)
    return {}
func magic93_q3_scope(generation: int) -> bool:
    var f: Dictionary=magic93_q3_fixture()
    return not f.is_empty() and generation>=int(f["seed"]) and magic93_j_scope(generation)
func magic93_q3_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6Q3_TEST_FORM_SETUP_V1","STAGE93D6Q3_EVOLVE_ACK_V1"]
func magic93_q3_setup() -> Dictionary:
    var f: Dictionary=magic93_q3_fixture()
    if f.is_empty(): return {}
    return {"kind":"STAGE93D6Q3_TEST_FORM_SETUP_V1","wire":{"tx_id":"A10B_93D6Q3_SETUP_"+str(int(f["seed"]))},"fixture":f}
func magic93_q3_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not magic93_q3_scope(generation-1) or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")=="STAGE93D6Q3_TEST_FORM_SETUP_V1":
        return generation==int(magic93_q3_fixture()["seed"])+1 and _same(op,magic93_q3_setup())
    return op.get("kind")=="STAGE93D6Q3_EVOLVE_ACK_V1" and tx=="A10B_93D6Q3_EVOLVE_"+str(generation-1) and op.get("confirmed")==true and generation>int(magic93_q3_fixture()["seed"])+1
func magic93_q3_offer(state: Dictionary,packet: Dictionary,generation: int) -> Dictionary:
    if not magic93_q3_scope(generation): return {}
    # Q1 uses generation/fixture scope, not a persisted head token, for pure planning.
    # The actual caller and journal enforce the real current token separately.
    var head: Dictionary={"state":state,"generation":generation,"token":P93_SEED,"real_player_bound":false,"master_blocked":14}
    var plan: Dictionary=Q2_POLICY.new().call("plan",self,head,packet)
    return plan if plan.get("ok",false) else {}
func magic93_q3_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not op.get("wire") is Dictionary: return deny("93D6Q3_STATE")
    var w: Dictionary=op["wire"]
    var tx: String=str(w.get("tx_id",""))
    var suffix: String=tx.get_slice("_",3)
    if not suffix.is_valid_int(): return deny("93D6Q3_TX")
    var generation: int=int(suffix)
    if not magic93_q3_binding(tx,op,generation+1): return deny("93D6Q3_BINDING")
    if op["kind"]=="STAGE93D6Q3_TEST_FORM_SETUP_V1":
        var f: Dictionary=magic93_q3_fixture()
        var next: Dictionary=state.duplicate(true)
        var material: Dictionary=_a10_card(next,int(f["material"]))
        if material.is_empty() or material["m_protected"] or not material["m_slots"].is_empty(): return deny("93D6Q3_SETUP_MATERIAL")
        for form in next["forms"]:
            for sl in form["m_slots"]:
                if int(sl["m_card_inst_id"])==int(f["material"]): return deny("93D6Q3_SETUP_ALREADY_USED")
        for pair in f["slots"]:
            var found: bool=false
            for form in next["forms"]:
                if int(form["m_form_idx"])!=int(pair[0]): continue
                for sl in form["m_slots"]:
                    if int(sl["m_pos"])>=int(pair[1]): return deny("93D6Q3_SETUP_SLOT")
                form["m_slots"].append({"m_pos":int(pair[1]),"m_card_inst_id":int(f["material"])})
                found=true
            if not found: return deny("93D6Q3_SETUP_FORM")
        if int(f["gear"])!=0:
            if next["bag"].is_empty() or int(next["bag"][0]["m_fabao_inst_id"])!=int(f["gear"]): return deny("93D6Q3_SETUP_GEAR")
            material["m_slots"].append({"m_slot_idx":0,"m_fabao":next["bag"].pop_front()})
        if not valid_state(next): return deny("93D6Q3_SETUP_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_IN_FORM_SETUP"],"published":false}
    if not _shape(op,["kind","wire","confirmed"]) or not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not _integer(w.get("request_code"),1164,1164) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("result")!=null or not w.get("packet") is Dictionary: return deny("93D6Q3_WIRE")
    var plan: Dictionary=magic93_q3_offer(state,w["packet"],generation)
    if plan.is_empty(): return deny("93D6Q3_PLAN")
    return magic93_in_form_finish(plan,w)

# Stage93D6T1: narrowly anchored private support member receipt. Source limits,
# no new ledger writer, no sparse support or special form repair admission.
const T1_ANCHOR="081b360ff1b53d33dfaaecb63bbf29c3453da0ce691582a367b65877e076938e"
const T1_SETUP={"kind":"STAGE93D6T1_TEST_LEVEL_AND_EMPTY_SUPPORT_V1","wire":{"tx_id":"A10B_93D6T1_SETUP_203"}}
const T1_KIND="STAGE93D6T1_SUPPORT_MEMBER_ACK_V1"
func support93_t1_scope() -> bool:
    return OS.get_environment("JN_O13_STAGE93D6T1_EXPLICIT_TEST")=="1" and magic93_j_scope(203) and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func support93_t1_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [T1_SETUP["kind"],T1_KIND]
func support93_t1_limit(level: int) -> int:
    return clampi(int(floor(float(level)/10.0))-2,0,6)
func support93_t1_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not support93_t1_scope() or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==T1_SETUP["kind"]: return generation==204 and _same(op,T1_SETUP)
    if generation in [272,273]: return t5b4a_binding(tx,[op],generation)
    if op.get("kind")!=T1_KIND or generation not in [205,206] or tx!="A10B_93D6T1_MEMBER_"+str(generation-1): return false
    return _same(op.get("selected"),[935] if generation==205 else [])
func support93_t1_candidates(state: Dictionary,form_id: int) -> Dictionary:
    if not support93_t1_scope() or form_id!=8 or not _pair_ok(state): return {}
    var limit: int=support93_t1_limit(int(state["packet_context"]["m_level"]))
    if limit==0: return {}
    var selected: Array=[];var main_families: Array=[];var support_families: Array=[];var rows: Array=[]
    for slot in state["forms"][0]["m_slots"]:
        var c: Dictionary=_a10_card(state,int(slot["m_card_inst_id"]))
        if c.is_empty(): return {}
        main_families.append(family(int(c["m_card_id"])))
    for slot in state["forms"][1]["m_slots"]:
        if int(slot["m_pos"])!=selected.size(): return {} # existing Stage57 sparse fence
        var c: Dictionary=_a10_card(state,int(slot["m_card_inst_id"]))
        if c.is_empty(): return {}
        selected.append(int(c["m_card_inst_id"]));support_families.append(family(int(c["m_card_id"])))
    if selected.size()>limit: return {}
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"]);var cid: int=int(c["m_card_id"]);var fam: int=family(cid);var checked: bool=iid in selected;var reason: String="OK"
        if fam in main_families: reason="OTHER_FORM_FAMILY"
        elif not checked and fam in support_families: reason="SAME_FORM_FAMILY"
        elif not checked and selected.size()>=limit: reason="LEVEL_LIMIT"
        rows.append({"iid":iid,"card_id":cid,"selected":checked,"enabled":reason=="OK","reason":reason})
    return {"form_id":8,"selected":selected,"limit":limit,"rows":rows}
func support93_t1_body(state: Dictionary,selected: Array) -> Dictionary:
    var cand: Dictionary=support93_t1_candidates(state,8)
    if cand.is_empty() or selected.size()>int(cand["limit"]): return {}
    var current: Array=cand["selected"];var wanted: Array=[];var added: Array=[];var removed: Array=[]
    for iid in selected:
        if not _integer(iid,1,4294967295) or int(iid) in wanted: return {}
        wanted.append(int(iid))
    for iid in current:
        if iid not in wanted: removed.append(iid)
    for iid in wanted:
        if iid not in current: added.append(iid)
    if added.size()+removed.size()!=1: return {}
    var toggle: int=int(added[0] if not added.is_empty() else removed[0]);var enabled: bool=false
    for row in cand["rows"]:
        if int(row["iid"])==toggle: enabled=bool(row["enabled"])
    if not enabled: return {}
    var ordered: Array=current.duplicate()
    if not removed.is_empty(): ordered.erase(toggle)
    else: ordered.append(toggle)
    if not _same(ordered,wanted): return {}
    var by_pos: Dictionary={}
    for sl in state["forms"][1]["m_slots"]:
        if int(sl["m_card_inst_id"]) in wanted: by_pos[int(sl["m_pos"])]=int(sl["m_card_inst_id"])
    for iid in added:
        for pos in range(6):
            if not by_pos.has(pos): by_pos[pos]=iid;break
    var slots: Array=[]
    for pos in range(by_pos.size()):
        if not by_pos.has(pos) or pos==3: return {} # sparse / GUIDE_SETFORM step 7 unclosed
        slots.append({"m_pos":pos,"m_card_inst_id":by_pos[pos]})
    return {"m_form":{"m_form_idx":8,"m_slots":slots}}
func support93_t1_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not support93_t1_scope() or not _pair_ok(state): return deny("93D6T1_SCOPE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind")==T1_SETUP["kind"]:
        var c: Dictionary=_a10_card(state,935)
        if not _same(op,T1_SETUP) or int(state["packet_context"]["m_level"])!=23 or int(c.get("m_card_id",0))!=158301102 or not _same(state["forms"][1]["m_slots"],[{"m_pos":0,"m_card_inst_id":904}]): return deny("93D6T1_SETUP_PRESTATE")
        next["packet_context"]["m_level"]=30;next["forms"][1]["m_slots"]=[]
        if not valid_state(next): return deny("93D6T1_SETUP_STATE")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_SUPPORT_SETUP"],"published":false}
    if not _shape(op,["kind","selected","wire"]) or not op.get("selected") is Array: return deny("93D6T1_SHAPE")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _integer(w.get("request_code"),1054,1054) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("93D6T1_WIRE")
    var tx: String=str(w.get("tx_id",""));var generation: int=205 if tx=="A10B_93D6T1_MEMBER_204" else (206 if tx=="A10B_93D6T1_MEMBER_205" else (272 if tx=="A10B_93D6T1_MEMBER_271" else (273 if tx=="A10B_93D6T1_MEMBER_272" else 0)))
    if not support93_t1_binding(tx,op,generation): return deny("93D6T1_TX")
    var expected: Dictionary=support93_t1_body(state,op["selected"])
    var body: Variant=_decode_typed({"m_form":{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}},w.get("body"))
    if expected.is_empty() or not body is Dictionary or not _same(expected,body): return deny("93D6T1_BODY")
    next["forms"][1]=expected["m_form"]
    if not valid_state(next): return deny("93D6T1_POST_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_Form_Changed"],"published":false}

const T3_ANCHOR="8ccec7d056f93715edc66c622fb581c2bd4b15c901fae8d2aaf04a7ead7c2f71"
func support93_t3_scope() -> bool:
    return OS.get_environment("JN_O13_STAGE93D6T3_EXPLICIT_TEST")=="1" and support93_t1_scope() and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")

# T5B2: versioned ordinary EatCard receipt, existing Store only.
const T5B2_ANCHOR="8ccec7d056f93715edc66c622fb581c2bd4b15c901fae8d2aaf04a7ead7c2f71"
const T5B2_STOCK={"kind":"STAGE93D6T5B2_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B2_STOCK_205"},"cards":[{"m_card_inst_id":13001,"m_card_id":121101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]},{"m_card_inst_id":13002,"m_card_id":121101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]}]}
func t5b2_scope() -> bool:
    if _r10c_b9_live(): return true
    return OS.get_environment("JN_O13_STAGE93D6T5B2_EXPLICIT_TEST")=="1" and support93_t3_scope() and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b2_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in ["STAGE93D6T5B2_TEST_STOCK_V1","STAGE93D6T5B2_EAT_ACK_V1","STAGE93D6T5B3A_TEST_STOCK_V1","STAGE93D6T5B3A_EAT_ACK_V1"]
func t5b2_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if _r10c_b9_live() and generation>=218 and op.get("kind")=="STAGE93D6T5B3A_EAT_ACK_V1": return tx=="A10B_T5B3A_EAT_"+str(generation-1)
    if not t5b2_scope() or not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op.get("kind")==T5B2_STOCK["kind"]: return generation==206 and _same(op,T5B2_STOCK)
    if op.get("kind")==T5B3A_STOCK["kind"]: return t5b3a_scope() and generation==208 and _same(op,T5B3A_STOCK)
    if op.get("kind")=="STAGE93D6T5B3A_EAT_ACK_V1": return t5b3a_scope() and generation in [209,210,211] and tx=="A10B_T5B3A_EAT_"+str(generation-1)
    return op.get("kind")=="STAGE93D6T5B2_EAT_ACK_V1" and generation==207 and tx=="A10B_T5B2_EAT_206"
func t5b2_repair(state: Dictionary,iid: int) -> bool:
    for domain in ["m_maintain_data","m_waitmaintain_data"]:
        for r in state["packet_context"][domain]["m_cards"]:
            if int(r["m_card_inst_id"])==iid: return true
    return false
func t5b2_normal(cid: int) -> bool:
    return floori(float(cid)/1000000.0) not in [148,158] and cid>0
func t5b2_target(state: Dictionary,iid: int) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return {}
    var c: Dictionary=_a10_card(state,iid)
    if c.is_empty() or not t5b2_normal(int(c["m_card_id"])) or int(c["m_NowDamagedState"])==3 or t5b2_repair(state,iid): return {}
    var cfg: Dictionary=_a10b_catalog.call("config","Cards",int(c["m_card_id"]))
    if cfg.is_empty() or not _integer(c.get("m_level"),1,99) or not _integer(c.get("m_exp"),0,2147483647): return {}
    return {"card":c,"cfg":cfg}
func t5b2_candidates(state: Dictionary,iid: int) -> Array:
    var out: Array=[]
    if t5b2_target(state,iid).is_empty(): return out
    var using: Array=[]
    for f in state["forms"]:
        for slot in f["m_slots"]: using.append(int(slot["m_card_inst_id"]))
    for c in state["cards"]:
        var sub: int=int(c["m_card_inst_id"]);var cid: int=int(c["m_card_id"])
        if sub==iid or sub in using or c["m_protected"] or t5b2_repair(state,sub) or not t5b2_normal(cid): continue
        if cid in [134301115,146201225] and int(state["packet_context"]["m_level"])<=6: continue
        var cfg: Dictionary=_a10b_catalog.call("config","Cards",cid)
        # Blue+ confirmation, MoBoss special classification and equipped material return remain outside this admitted slice.
        if cfg.is_empty() or cfg.get("color") not in ["white","green"] or int(cfg.get("exp",0))<=0 or not c["m_slots"].is_empty(): continue
        out.append(sub)
    return out
func t5b2_exp(lv: int) -> int:
    if lv<21: return 150+(lv-1)*50
    if lv<41: return 1600+(lv-20)*100
    if lv<51: return 4200+(lv-40)*500
    if lv<61: return 6950+(lv-50)*900
    if lv<71: return 15400+(lv-60)*1700
    if lv<81: return 37400+(lv-70)*2700
    if lv<91: return 91100+(lv-80)*7500
    return 202700+(lv-90)*15000
func t5b2_offer(state: Dictionary,packet: Dictionary,continuous: bool=false) -> Dictionary:
    if not _shape(packet,["m_card_inst_id","m_target_card_inst_id"]) or not _integer(packet.get("m_card_inst_id"),1,2147483647) or not packet.get("m_target_card_inst_id") is Array: return {}
    var iid: int=int(packet["m_card_inst_id"]);var ids: Array=packet["m_target_card_inst_id"]
    if ids.is_empty() or ids.size()>10: return {}
    var target: Dictionary=t5b2_target(state,iid)
    if target.is_empty(): return {}
    var lv: int=int(target["card"]["m_level"]);var cap_: int=mini(int(target["cfg"]["level_max"]),int(state["packet_context"]["m_level"]))
    var old_exp: int=int(target["card"]["m_exp"])
    if lv>=cap_ or old_exp>=t5b2_exp(lv): return {}
    var eligible: Array=t5b2_candidates(state,iid);var seen: Array=[];var gain: int=0
    for raw in ids:
        if not _integer(raw,1,2147483647) or int(raw) not in eligible or int(raw) in seen: return {}
        seen.append(int(raw))
        var c: Dictionary=_a10_card(state,int(raw));var cfg: Dictionary=_a10b_catalog.call("config","Cards",int(c["m_card_id"]))
        gain+=int(cfg["exp"])*int(c["m_level"])
    var cost: int=100*lv*ids.size()
    if int(state["resources"]["m_money"])<cost: return {}
    var exp_: int=old_exp+gain;var next_lv: int=lv
    while next_lv<cap_ and exp_>=t5b2_exp(next_lv):
        exp_-=t5b2_exp(next_lv);next_lv+=1
    # Local response policy: no overflow/cap ambiguity; only known crossing-level remainder is admitted.
    if (not continuous and next_lv==lv) or next_lv>=cap_: return {}
    return {"cost":cost,"gain_exp":gain,"preview_level":next_lv,"preview_exp":exp_,"high_quality":false}
func t5b2_auto(state: Dictionary,iid: int,continuous: bool=false) -> Array:
    var out: Array=[]
    # Source EatCard.lua allowlist, narrowed to currently admitted low-quality cards.
    var allow: Array=[136501001,136501002,134401001,134401002,132201001,136501003,134401003,134401004,134401005,134401006,134401007,124401001,124401002,124401003,121101001,126501001,117101001,127101001,137101001,147101001]
    var rows: Array=[]
    for sub in t5b2_candidates(state,iid):
        var c: Dictionary=_a10_card(state,int(sub));var cid: int=int(c["m_card_id"])
        if cid not in allow: continue
        var cfg: Dictionary=_a10b_catalog.call("config","Cards",cid);var gain: int=int(cfg["exp"])*int(c["m_level"])
        rows.append({"iid":int(sub),"sort":gain if cid in [117101001,127101001,137101001,147101001] else -gain})
    rows.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["sort"])>int(b["sort"]) if a["sort"]!=b["sort"] else int(a["iid"])<int(b["iid"]))
    for r in rows:
        if out.size()>=10: break
        var trial: Array=out.duplicate();trial.append(r["iid"])
        if not t5b2_offer(state,{"m_card_inst_id":iid,"m_target_card_inst_id":trial},continuous).is_empty(): out=trial
    return out
func t5b2_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not t5b2_scope() or not valid_state(state): return deny("T5B2_SCOPE")
    var next: Dictionary=state.duplicate(true)
    if op.get("kind") in [T5B2_STOCK["kind"],T5B3A_STOCK["kind"]]:
        var stock: Dictionary=T5B3A_STOCK if op.get("kind")==T5B3A_STOCK["kind"] else T5B2_STOCK
        if (op.get("kind")==T5B3A_STOCK["kind"] and not t5b3a_scope()) or not _same(op,stock): return deny("T5B2_STOCK")
        for c in stock["cards"]:
            if not _a10_card(next,int(c["m_card_inst_id"])).is_empty(): return deny("T5B2_STOCK_DUP")
            next["cards"].append(c.duplicate(true))
        if not valid_state(next): return deny("T5B2_STOCK_POST")
        return {"ok":true,"state":next,"event_intents":["TEST_ONLY_CARD_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]) or not op.get("wire") is Dictionary: return deny("T5B2_OP")
    var w: Dictionary=op["wire"]
    var continuous: bool=op.get("kind")=="STAGE93D6T5B3A_EAT_ACK_V1"
    var wire_generation: int=207
    if continuous:
        var tx_generations: Dictionary={"A10B_T5B3A_EAT_208":209,"A10B_T5B3A_EAT_209":210,"A10B_T5B3A_EAT_210":211}
        wire_generation=int(tx_generations.get(str(w.get("tx_id","")),0))
        if _r10c_b9_live() and wire_generation==0 and str(w.get("tx_id","")).begins_with("A10B_T5B3A_EAT_"):
            wire_generation=int(str(w.get("tx_id","")).trim_prefix("A10B_T5B3A_EAT_"))+1
    if not _shape(w,["tx_id","request_code","response_code","dest","packet","result"]) or not t5b2_binding(str(w.get("tx_id","")),op,wire_generation) or not _integer(w.get("request_code"),1055,1055) or not _integer(w.get("response_code"),9002010,9002010) or not _integer(w.get("dest"),122,122) or not w.get("packet") is Dictionary: return deny("T5B2_WIRE")
    var q: Dictionary=t5b2_offer(state,w["packet"],continuous)
    if q.is_empty() or not _shape(w.get("result"),["m_new_level","m_new_exp"]) or not _integer(w["result"].get("m_new_level"),int(q["preview_level"]),int(q["preview_level"])) or not _integer(w["result"].get("m_new_exp"),int(q["preview_exp"]),int(q["preview_exp"])): return deny("T5B2_RECEIPT")
    for iid in w["packet"]["m_target_card_inst_id"]:
        for idx in range(next["cards"].size()-1,-1,-1):
            if int(next["cards"][idx]["m_card_inst_id"])==int(iid): next["cards"].remove_at(idx);break
    var main_card: Dictionary=_a10_card(next,int(w["packet"]["m_card_inst_id"]))
    main_card["m_level"]=int(w["result"]["m_new_level"]);main_card["m_exp"]=int(w["result"]["m_new_exp"])
    next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(q["cost"])
    if not valid_state(next): return deny("T5B2_POST")
    return {"ok":true,"state":next,"event_intents":["Event_CardList_Changed","Event_CardList_Changed","Event_Card_Changed","Event_Money_Changed"],"published":false}

func t5b2_stock_op() -> Dictionary:
    return T5B2_STOCK.duplicate(true)

# T5B3A: explicit continuation of the certified T5B2 branch; no real-player permission.
const T5B3A_ANCHOR="a1d7f35f0ef4f1226d9c8089afeebeee2b2e436c907a117e1b67e5c2902c6b56"
const T5B3A_STOCK={"kind":"STAGE93D6T5B3A_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3A_STOCK_207"},"cards":[{"m_NowDamagedState":0,"m_NowHp":84,"m_NowMaxHp":84,"m_bt_level":0,"m_card_id":121101001,"m_card_inst_id":13003,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":84,"m_NowMaxHp":84,"m_bt_level":0,"m_card_id":121101001,"m_card_inst_id":13004,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}]}
func t5b3a_scope() -> bool:
    if _r10c_b9_live(): return true
    return t5b2_scope() and OS.get_environment("JN_O13_STAGE93D6T5B3A_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b3a_stock_op() -> Dictionary:
    return T5B3A_STOCK.duplicate(true)

# T5B3B: exact continuation, shared original D4 recipe and atomic derive.
const T5B3B_ANCHOR="415e4158d8d7bdfc25756033ed7bb7e4fde1f38af1f1a6daf82f1a9fa2c779f7"
const T5B3B_STOCK={"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3B_STOCK_211"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13005,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10030,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}}
const T5B3B_PACKET={"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13005,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10030}}
func t5b3b_scope() -> bool:
    return t5b3a_scope() and OS.get_environment("JN_O13_STAGE93D6T5B3B_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b3b_packet() -> Dictionary:
    return T5B3B_PACKET.duplicate(true)

# T5B3C: exact 19-step private route, shared D4 derive; old B3B unchanged.
const T5B3C_ANCHOR="419d4a32427441a5debfb4a49feab5884770fd25856e26a2e9d39f05717c8fdd"
const T5B3C_STEPS=[{"gen":213,"recipe":10031,"main_cfg":151102102,"target":151102202,"kind":"evolve","material":13006,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_213"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13006,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10031,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13006,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10031}},"attr":{"hp":6515,"att":5130,"def":2050},"power":1140,"cap":70},{"gen":215,"recipe":10032,"main_cfg":151102202,"target":151102302,"kind":"evolve","material":13007,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_215"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13007,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10032,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13007,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10032}},"attr":{"hp":7525,"att":5638,"def":2318},"power":1252,"cap":75},{"gen":217,"recipe":10033,"main_cfg":151102302,"target":151102402,"kind":"evolve","material":13008,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_217"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13008,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10033,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13008,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10033}},"attr":{"hp":8695,"att":6224,"def":2623},"power":1377,"cap":80},{"gen":219,"recipe":10034,"main_cfg":151102402,"target":151102502,"kind":"evolve","material":13009,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_219"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13009,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10034,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13009,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10034}},"attr":{"hp":10040,"att":6903,"def":2974},"power":1518,"cap":85},{"gen":221,"recipe":10035,"main_cfg":151102502,"target":151102602,"kind":"evolve","material":13010,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_221"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13010,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10035,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13010,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10035}},"attr":{"hp":11596,"att":7686,"def":3381},"power":1676,"cap":90},{"gen":223,"recipe":10036,"main_cfg":151102602,"target":151102702,"kind":"evolve","material":13011,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_223"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13011,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10036,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13011,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10036}},"attr":{"hp":13394,"att":8591,"def":3851},"power":1854,"cap":95},{"gen":225,"recipe":10037,"main_cfg":151102702,"target":151102802,"kind":"evolve","material":13012,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_225"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13012,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10037,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13012,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10037}},"attr":{"hp":15469,"att":9638,"def":4395},"power":2055,"cap":99},{"gen":227,"recipe":10038,"main_cfg":151102802,"target":151102902,"kind":"evolve","material":13013,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_227"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13013,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10038,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13013,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10038}},"attr":{"hp":17870,"att":10845,"def":5023},"power":2280,"cap":99},{"gen":229,"recipe":10039,"main_cfg":151102902,"target":151102012,"kind":"engagement","material":0,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_229"},"cards":[],"main":902,"recipe_id":10039,"money":0,"items":{"520000001":1,"520000002":1}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10039}},"attr":{"hp":10205,"att":6990,"def":3462},"power":1556,"cap":99},{"gen":231,"recipe":10040,"main_cfg":151102012,"target":151102112,"kind":"evolve","material":13015,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_231"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13015,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10040,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13015,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10040}},"attr":{"hp":11786,"att":7788,"def":3943},"power":1718,"cap":99},{"gen":233,"recipe":10041,"main_cfg":151102112,"target":151102212,"kind":"evolve","material":13016,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_233"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13016,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10041,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13016,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10041}},"attr":{"hp":13613,"att":8709,"def":4499},"power":1901,"cap":99},{"gen":235,"recipe":10042,"main_cfg":151102212,"target":151102312,"kind":"evolve","material":13017,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_235"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13017,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10042,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13017,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10042}},"attr":{"hp":15722,"att":9770,"def":5142},"power":2107,"cap":99},{"gen":237,"recipe":10043,"main_cfg":151102312,"target":151102412,"kind":"evolve","material":13018,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_237"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13018,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10043,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13018,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10043}},"attr":{"hp":18161,"att":10998,"def":5887},"power":2338,"cap":99},{"gen":239,"recipe":10044,"main_cfg":151102412,"target":151102512,"kind":"evolve","material":13019,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_239"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13019,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10044,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13019,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10044}},"attr":{"hp":20976,"att":12418,"def":6747},"power":2598,"cap":99},{"gen":241,"recipe":10045,"main_cfg":151102512,"target":151102612,"kind":"evolve","material":13020,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_241"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13020,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10045,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13020,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10045}},"attr":{"hp":24229,"att":14054,"def":7739},"power":2890,"cap":99},{"gen":243,"recipe":10046,"main_cfg":151102612,"target":151102712,"kind":"evolve","material":13021,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_243"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13021,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10046,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13021,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10046}},"attr":{"hp":27985,"att":15948,"def":8888},"power":3219,"cap":99},{"gen":245,"recipe":10047,"main_cfg":151102712,"target":151102812,"kind":"evolve","material":13022,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_245"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13022,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10047,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13022,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10047}},"attr":{"hp":32320,"att":18133,"def":10216},"power":3588,"cap":99},{"gen":247,"recipe":10048,"main_cfg":151102812,"target":151102912,"kind":"evolve","material":13023,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_247"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13023,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10048,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13023,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10048}},"attr":{"hp":37331,"att":20658,"def":11746},"power":4003,"cap":99},{"gen":249,"recipe":10049,"main_cfg":151102912,"target":151102022,"kind":"wedding","material":0,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3C_STOCK_249"},"cards":[],"main":902,"recipe_id":10049,"money":0,"items":{"530000001":1,"530000002":1}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10049}},"attr":{"hp":41949,"att":22981,"def":12893},"power":4367,"cap":99}]
func t5b3c_scope() -> bool:
    return t5b3b_scope() and OS.get_environment("JN_O13_STAGE93D6T5B3C_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/B3C/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b3c_step(generation: int) -> Dictionary:
    if not t5b3c_scope(): return {}
    for step in T5B3C_STEPS:
        if generation in [int(step["gen"]),int(step["gen"])+1]: return step.duplicate(true)
    return {}

# T5B3D: exact wedding +1..+9 continuation. D4 ceiling is extended only
# for this private branch, exact recipes 10050..10058 and generations 251..269.
const T5B3D_ANCHOR="e36aa2708039daacdfb07a04fe7cfa44ff0dfeb728f1fdf1360d4253c7c4373e"
const T5B3D_STEPS=[{"gen":251,"recipe":10050,"main_cfg":151102022,"target":151102122,"kind":"evolve","material":13024,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_251"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13024,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10050,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13024,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10050}},"attr":{"hp":48452,"att":26254,"def":14836},"power":4877,"cap":99,"talent":0.551,"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":253,"recipe":10051,"main_cfg":151102122,"target":151102222,"kind":"evolve","material":13025,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_253"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13025,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10051,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13025,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10051}},"attr":{"hp":55964,"att":30037,"def":17083},"power":5451,"cap":99,"talent":0.572,"money":6000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":255,"recipe":10052,"main_cfg":151102222,"target":151102322,"kind":"evolve","material":13026,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_255"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13026,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10052,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13026,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10052}},"attr":{"hp":64635,"att":34405,"def":19675},"power":6095,"cap":99,"talent":0.593,"money":9000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":257,"recipe":10053,"main_cfg":151102322,"target":151102422,"kind":"evolve","material":13027,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_257"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13027,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10053,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13027,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10053}},"attr":{"hp":74653,"att":39450,"def":22673},"power":6818,"cap":99,"talent":0.614,"money":12000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":259,"recipe":10054,"main_cfg":151102422,"target":151102522,"kind":"evolve","material":13028,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_259"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13028,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10054,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13028,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10054}},"attr":{"hp":86225,"att":45276,"def":26134},"power":7631,"cap":99,"talent":0.635,"money":24000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":261,"recipe":10055,"main_cfg":151102522,"target":151102622,"kind":"evolve","material":13029,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_261"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13029,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10055,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13029,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10055}},"attr":{"hp":99592,"att":52006,"def":30132},"power":8543,"cap":99,"talent":0.656,"money":27000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":263,"recipe":10056,"main_cfg":151102622,"target":151102722,"kind":"evolve","material":13030,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_263"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13030,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10056,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13030,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10056}},"attr":{"hp":115032,"att":59781,"def":34750},"power":9567,"cap":99,"talent":0.677,"money":30000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":265,"recipe":10057,"main_cfg":151102722,"target":151102822,"kind":"evolve","material":13031,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_265"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13031,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10057,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13031,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10057}},"attr":{"hp":132861,"att":68761,"def":40087},"power":10717,"cap":99,"talent":0.698,"money":33000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},{"gen":267,"recipe":10058,"main_cfg":151102822,"target":151102922,"kind":"evolve","material":13032,"stock":{"kind":"STAGE93D4_TEST_STOCK_V1","wire":{"tx_id":"A10B_T5B3D_STOCK_267"},"cards":[{"m_NowDamagedState":0,"m_NowHp":4289,"m_NowMaxHp":4289,"m_bt_level":0,"m_card_id":151102002.0,"m_card_inst_id":13032,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}],"main":902,"recipe_id":10058,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}},"packet":{"m_forms":[],"m_main_card_inst_id":902,"m_make_item":{"m_card_inst_id":[13032,902],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10058}},"attr":{"hp":153455,"att":79134,"def":46244},"power":12008,"cap":99,"talent":0.719,"money":36000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}}]
func t5b3d_scope() -> bool:
    return t5b3b_scope() and OS.get_environment("JN_O13_STAGE93D6T5B3D_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/B3D/B3C/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b3d_step(generation: int) -> Dictionary:
    if not t5b3d_scope(): return {}
    for step in T5B3D_STEPS:
        if generation in [int(step["gen"]),int(step["gen"])+1]: return step.duplicate(true)
    return {}

# Immutable prior C step lookup; does not open its stock or issue port.
func _t5b3dh_c_step(generation: int) -> Dictionary:
    for step in T5B3C_STEPS:
        if generation in [int(step["gen"]),int(step["gen"])+1]: return step.duplicate(true)
    return {}

# T5B4: two exact 1054 writes; preserve original A11A typed receipt and atomic owner.
const T5B4_ANCHOR="7749ec032dc8e173be216e75ee2e50e86356dac0130e90b61f1f46527865b78d"
const T5B4_OPS=[{"kind":"A11A_FORM_MEMBER_ACK_V1","selected":[902],"wire":{"tx_id":"A10B_MEMBER_269","request_code":1054,"response_code":1,"dest":122,"body":{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}},"ack":null}},{"kind":"A11A_FORM_MEMBER_ACK_V1","selected":[902,904],"wire":{"tx_id":"A10B_MEMBER_270","request_code":1054,"response_code":1,"dest":122,"body":{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":902},{"m_pos":2,"m_card_inst_id":904}]}},"ack":null}}]
func t5b4_scope() -> bool:
    return t5b3d_scope() and OS.get_environment("JN_O13_STAGE93D6T5B4_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/B4/B3D/B3C/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b4_anchor_ok() -> bool:
    if not t5b4_scope() or not a14b_scope_path(_root): return false
    var a: Variant=_parse(_read(_root.path_join(_file(269))))
    return a is Dictionary and a.get("sha256")==T5B4_ANCHOR
func t5b4_binding(tx: String,ops: Array,generation: int) -> bool:
    if t8k4_op(ops): return t8k4_binding(tx,ops,generation)
    if t8f_op(ops): return t8f_binding(tx,ops,generation)
    if generation>273: return b4c_binding(tx,ops,generation)
    if generation in [272,273]: return t5b4a_binding(tx,ops,generation)
    if not t5b4_scope() or generation not in [270,271]: return false
    var expected: Dictionary=T5B4_OPS[generation-270]
    return tx==expected["wire"]["tx_id"] and _same(ops,[expected])
# The old member_body fails closed on logical position 1. In the original
# SCForm.UploadForm (attack formation), exactly [0,1] maps the second card to 2.
# Admit only this proven two-card repair. Other hidden/guide positions remain blocked.
func member_body(state: Dictionary,form_id: int,selected: Array) -> Dictionary:
    if t5b4_scope() and form_id==0 and _same(selected,[902,904]) and _pair_ok(state) and _same(state["forms"][0]["m_slots"],[{"m_pos":0,"m_card_inst_id":902}]) and _same(state["forms"][1]["m_slots"],[{"m_pos":0,"m_card_inst_id":935}]):
        var main: Dictionary=_a10_card(state,902)
        var candidate: Dictionary=_a10_card(state,904)
        if int(main.get("m_card_id",0))==151102922 and int(candidate.get("m_card_id",0))==156502004:
            var c: Dictionary=candidate_rows(state,0)
            if int(c.get("limit",0))>=2:
                for row in c.get("rows",[]):
                    if int(row["iid"])==904 and row["enabled"]:
                        return T5B4_OPS[1]["wire"]["body"].duplicate(true)
    return super.member_body(state,form_id,selected)

# B4A: sealed B4 history, two exact support receipts; no old write admission.
const T5B4A_ANCHOR="d2a7a9d9053eb9b4aef6d0c6b272c79efd5dc63525938f0a23214b1b37b3e230"
const T5B4A_OPS=[{"kind":"STAGE93D6T1_SUPPORT_MEMBER_ACK_V1","selected":[],"wire":{"tx_id":"A10B_93D6T1_MEMBER_271","request_code":1054,"response_code":1,"dest":122,"body":{"m_form":{"m_form_idx":8,"m_slots":[]}},"ack":null}},{"kind":"STAGE93D6T1_SUPPORT_MEMBER_ACK_V1","selected":[935],"wire":{"tx_id":"A10B_93D6T1_MEMBER_272","request_code":1054,"response_code":1,"dest":122,"body":{"m_form":{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":935}]}},"ack":null}}]
func t5b4a_scope() -> bool:
    return t5b4_scope() and OS.get_environment("JN_O13_STAGE93D6T5B4A_EXPLICIT_TEST")=="1" and _absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT")).ends_with("/B4A/B4/B3D/B3C/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER")
func t5b4a_anchor_ok() -> bool:
    if not t5b4a_scope() or not t5b4_anchor_ok(): return false
    var a: Variant=_parse(_read(_root.path_join(_file(271))))
    return a is Dictionary and a.get("sha256")==T5B4A_ANCHOR
func t5b4a_binding(tx: String,ops: Array,generation: int) -> bool:
    if not t5b4a_anchor_ok() or generation not in [272,273]: return false
    var expected: Dictionary=T5B4A_OPS[generation-272]
    return tx==expected["wire"]["tx_id"] and _same(ops,[expected])

# B4C: general 1054 rules, private lineage only. Replay does not require write switch.
const B4C_ADMISSION=preload("res://scripts/original_brain/original_form_member_admission_stage93d6t5b4b.gd")
const B4C_KIND="STAGE93D6T5B4C_MEMBER_ACK_V1"
const B4C_ANCHOR="9c086d96a440950c7f3d22a8ebabec8bb821ea0ab32f103d6d80c401db2c53df"
func b4c_scope() -> bool:
    if _r10c_b9_live(): return true
    return OS.get_environment("JN_O13_STAGE93D6T5B4C_EXPLICIT_TEST")=="1" and t5b4a_scope() and a14b_scope_path(_root)
func b4c_anchor_ok() -> bool:
    if _r10c_b9_live(): return true
    if not b4c_scope() or not t5b4a_anchor_ok(): return false
    var a: Variant=_parse(_read(_root.path_join(_file(273))))
    return a is Dictionary and a.get("sha256")==B4C_ANCHOR
func b4c_write_scope() -> bool:
    if _r10c_b9_live(): return true
    return b4c_anchor_ok() and OS.get_environment("JN_O13_T5B4C_WRITE")=="1"
func b4c_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==B4C_KIND
func b4c_binding(tx: String,ops: Array,generation: int) -> bool:
    if _r10c_b9_live(): return generation>=218 and generation<=_journal_limit() and b4c_op(ops) and ops[0].get("wire") is Dictionary and ops[0]["wire"].get("tx_id")==tx and tx=="A10B_B4C_MEMBER_"+str(generation-1)
    return b4c_anchor_ok() and generation>273 and generation<=_journal_limit() and b4c_op(ops) and ops[0].get("wire") is Dictionary and ops[0]["wire"].get("tx_id")==tx and tx=="A10B_B4C_MEMBER_"+str(generation-1)
func b4c_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not b4c_anchor_ok() or not _pair_ok(state) or not _shape(op,["kind","selected","wire"]) or not op.get("selected") is Array: return deny("B4C_SCOPE")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("request_code"),1054,1054) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("B4C_WIRE")
    var body: Variant=_decode_typed({"m_form":{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}},w.get("body"))
    if not body is Dictionary: return deny("B4C_BODY")
    var fid: int=int(body["m_form"]["m_form_idx"])
    var proposal: Dictionary=B4C_ADMISSION.new().propose(state,fid,op["selected"])
    if not proposal.get("ok",false) or not _same(proposal.get("body"),body): return deny("B4C_PROPOSAL")
    var next: Dictionary=state.duplicate(true)
    next["forms"][0 if fid==0 else 1]=proposal["body"]["m_form"]
    if not valid_state(next): return deny("B4C_POST_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_Form_Changed"],"published":false}

# Stage93D7F. Test-only operation registration on the SAME canonical Store.
# Keep the preview dependency dynamic to avoid a preload cycle back to this Store.
const T8F_FIXTURE_PATH="res://legacy_ui/original_brain/T8F_PRIVATE_SETTLEMENT_FIXTURE.json"
const T8F_FIXTURE_SHA="b00c8b262af1388a5310d105932472c072b90cfced9935636f7aee67668f6ff6"
const T8F_SETUP_KIND="STAGE93D7F_TEST_PVE_POINTS_V1"
const T8F_SETTLE_KIND="STAGE93D7F_PRIVATE_SETTLEMENT_V1"
func t8f_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [T8F_SETUP_KIND,T8F_SETTLE_KIND]
func t8f_scope() -> bool:
    if OS.get_environment("JN_O13_T8F_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8E_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A14B2BP_FAST_TEST")=="1": return false
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    var prefix: String=_absolute(OS.get_environment("JN_O13_T8F_ROOT"))
    return prefix.is_absolute_path() and prefix.get_file().begins_with("T8F_") and base==prefix.path_join("B4A/B4/B3D/B3C/B3B/T5B3A/T5B2/T3/T1_SUPPORT/A14B_LEDGER/A3_LEDGER") and b4c_anchor_ok()
func t8f_fixture() -> Dictionary:
    if FileAccess.get_sha256(T8F_FIXTURE_PATH).to_lower()!=T8F_FIXTURE_SHA: return {}
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(T8F_FIXTURE_PATH))
    return f if f is Dictionary and f.get("scope")=="T8F_PRIVATE_FIXTURE_ONLY" else {}
func t8f_binding(tx: String,ops: Array,generation: int) -> bool:
    if not t8f_scope() or not t8f_op(ops) or generation not in [287,288]: return false
    var f: Dictionary=t8f_fixture()
    if f.is_empty(): return false
    var op: Dictionary=ops[0]
    var a: Variant=_parse(_read(_root.path_join(_file(286))))
    var prev: Variant=_parse(_read(_root.path_join(_file(generation-1))))
    if not a is Dictionary or a.get("sha256")!=f["anchor"] or not prev is Dictionary or op.get("base_token")!=prev.get("sha256") or op.get("tx_id")!=tx or op.get("base_generation")!=generation-1: return false
    if generation==287:
        return tx==f["setup_key"] and _shape(op,["kind","tx_id","base_generation","base_token"]) and op["kind"]==T8F_SETUP_KIND
    if not _shape(op,["kind","tx_id","base_generation","base_token","receipt"]) or op["kind"]!=T8F_SETTLE_KIND or tx!=f["key"] or not op.get("receipt") is Dictionary: return false
    var r: Dictionary=op["receipt"]
    return r.get("identity")==f["plan"]["identity"] and r.get("base_generation")==287 and r.get("base_token")==op["base_token"]
func t8f_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not _integer(op.get("base_generation"),286,287) or not t8f_binding(str(op.get("tx_id","")),[op],int(op["base_generation"])+1): return deny("T8F_DERIVE_BINDING")
    var f: Dictionary=t8f_fixture()
    if not valid_state(state): return deny("T8F_STATE")
    if op["kind"]==T8F_SETUP_KIND:
        if not _same(state,f["initial"]): return deny("T8F_SETUP_PRESTATE")
        var ctx_script: Script=load("res://scripts/original_brain/original_battle_context_owner_preflight_stage93d7c.gd") as Script
        if ctx_script==null: return deny("T8F_CONTEXT_SCRIPT")
        var ctx: RefCounted=ctx_script.new()
        var seeded: Dictionary=ctx.call("context_c",state,"AddCampWarPVEPoints",[5],f["config"])
        if not seeded.get("ok",false) or not _same(seeded.get("state"),f["prepared"]): return deny("T8F_SETUP_RESULT")
        return {"ok":true,"state":seeded["state"],"event_intents":seeded["events"],"published":false}
    if not _same(state,f["prepared"]): return deny("T8F_SETTLEMENT_PRESTATE")
    var preview_script: Script=load("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd") as Script
    if preview_script==null: return deny("T8F_PREVIEW_SCRIPT")
    var preview: RefCounted=preview_script.new()
    var result: Dictionary=preview.call("candidate_d",state,f["plan"],f["config"],287,op["base_token"])
    if not result.get("ok",false) or not _same(result.get("receipt"),op["receipt"]) or not _same(result.get("state"),f["expected"]) or not valid_state(result["state"]): return deny("T8F_RECEIPT_OR_CANDIDATE")
    var events: Array=[]
    for step in result["receipt"]["steps"]: events.append_array(step["event_intents"])
    if not _same(events,f["events"]): return deny("T8F_EVENT_ORDER")
    return {"ok":true,"state":result["state"],"event_intents":events,"published":false}

# K4: one sealed private combined transaction, replayed from the preceding state.
const T8K4_KIND="STAGE93D7K4_PRIVATE_COMBINED_V1"
const T8K4_FIXTURE_PATH="res://legacy_ui/original_brain/T8K4_PRIVATE_COMBINED_FIXTURE.json"
const T8K4_FIXTURE_SHA="02201a33bd14a3423630051296ecebbf912b0f365e5446effc47a89e946eb86c"
func t8k4_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==T8K4_KIND
func t8k4_root() -> bool:
    return t8f_scope() and _absolute(OS.get_environment("JN_O13_T8F_ROOT")).get_file().begins_with("T8F_K4_")
func t8k4_scope() -> bool:
    return t8k4_root() and OS.get_environment("JN_O13_T8K4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func t8k4_fixture() -> Dictionary:
    if FileAccess.get_sha256(T8K4_FIXTURE_PATH).to_lower()!=T8K4_FIXTURE_SHA: return {}
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(T8K4_FIXTURE_PATH))
    return f if f is Dictionary and f.get("scope")=="T8K4_FIXED_PRIVATE_BRANCH_ONLY" else {}
func t8k4_binding(tx: String,ops: Array,generation: int) -> bool:
    if not t8k4_scope() or not t8k4_op(ops) or generation!=288: return false
    var f: Dictionary=t8k4_fixture()
    if f.is_empty(): return false
    var op: Dictionary=ops[0]
    if not _shape(op,["kind","tx_id","base_generation","base_token","request","raw_report","receipt","event_policy"]) or not op.get("receipt") is Dictionary or not op.get("request") is Dictionary or not op.get("raw_report") is String: return false
    var prev: Variant=_parse(_read(_root.path_join(_file(287))))
    if not prev is Dictionary or prev.get("sha256")!=f["base_token"] or op["base_token"]!=f["base_token"] or op["base_generation"]!=287: return false
    var rc: Dictionary=op["receipt"]
    return tx==f["receipt"]["transaction_key"] and tx!=f["historical_key"] and op["tx_id"]==tx and rc.get("transaction_key")==tx and rc.get("identity")==f["receipt"]["identity"] and rc.get("base_generation")==287 and rc.get("base_token")==op["base_token"]
# K4H: restore the exact native types used by K1 before hashing a JSON witness.
# Only the sealed PVE fixture is admitted; no general receipt coercion.
func t8k4_typed_binding(f: Dictionary) -> Dictionary:
    var b: Dictionary=f["binding"].duplicate(true)
    for key in ["formation_orientation","generation","leader_instance"]: b[key]=int(b[key])
    for row in b["members"]:
        for key in ["card_id","damaged_state","hp","instance_id","max_hp","pos"]: row[key]=int(row[key])
    for row in b["hp_rows"]:
        for key in ["card_id","instance_id","m_hp_max","m_resultHP","pos"]: row[key]=int(row[key])
        row["percentage"]=float(row["m_resultHP"])*100.0/float(row["m_hp_max"])
    var result: Dictionary=b["result"]
    for row in result["m_cardsXueLiang"]:
        for key in ["m_card_id","m_hp_max","m_resultHP"]: row[key]=int(row[key])
        row["percentage"]=float(row["m_resultHP"])*100.0/float(row["m_hp_max"])
    for name in ["m_extradrops","m_normaldrops"]:
        for row in result["m_drop_items"][name]:
            for key in ["m_item_id","m_item_inst_id","m_item_level","m_type"]: row[key]=int(row[key])
    for key in ["m_exp","m_exploit","m_gold","m_hurt","m_money","m_rank","m_reputation","m_star","m_total_hurt","m_yuanzhengbi"]: result[key]=int(result[key])
    return b
func t8k4_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not t8k4_binding(str(op.get("tx_id","")),[op],288): return deny("T8K4_DERIVE_BINDING")
    var f: Dictionary=t8k4_fixture()
    if not valid_state(state) or not _same(state,f["initial"]): return deny("T8K4_PRESTATE")
    if op["raw_report"]!=f["raw_report"] or op["raw_report"].sha256_text()!=f["receipt"]["reward_receipt"]["raw_sha256"] or not _same(op["request"],f["request"]) or op["event_policy"]!=f["event_policy"]: return deny("T8K4_RAW_BINDING")
    if not _same(op["receipt"],f["receipt"]): return deny("T8K4_RECEIPT_BINDING")
    # Dynamic loading avoids a preload cycle with the preview scripts, which use Store for validation.
    var plan_script: Script=load("res://scripts/original_brain/original_battle_report_candidate_stage93d7k2.gd") as Script
    var preview_script: Script=load("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd") as Script
    var sync_script: Script=load("res://scripts/original_brain/original_battle_card_sync_candidate_stage93d7k3.gd") as Script
    if plan_script==null or preview_script==null or sync_script==null: return deny("T8K4_SCRIPTS")
    var planner: RefCounted=plan_script.new()
    var binding: Dictionary=t8k4_typed_binding(f)
    if _canon(binding).sha256_text()!=f["receipt"]["reward_receipt"]["binding_sha256"]: return deny("T8K4_TYPED_BINDING_HASH")
    var plan: Dictionary=planner.call("plan_k2",binding)
    if not _same(plan,f["plan"]) or _canon(plan).sha256_text()!=f["receipt"]["reward_receipt"]["ordered_receipt"]["plan_sha256"]: return deny("T8K4_PLAN")
    var preview: RefCounted=preview_script.new()
    var reward: Dictionary=preview.call("candidate_d",state,plan,f["config"],287,op["base_token"])
    var rc: Dictionary=op["receipt"]
    if not reward.get("ok",false) or not _same(reward.get("receipt"),rc["reward_receipt"]["ordered_receipt"]) or not _same(reward.get("state"),f["reward_expected"]): return deny("T8K4_REWARD")
    var sync_projection: RefCounted=sync_script.new()
    var combined: Dictionary=sync_projection.call("project_sync_data_k3",reward["state"],rc["reward_receipt"],rc["notification"],f["notification"])
    if not combined.get("ok",false) or not valid_state(combined.get("state")) or not _same(combined.get("state"),f["expected"]) or not _same(combined.get("changes"),rc["changes"]): return deny("T8K4_SYNC")
    if preview.call("hash_d",combined["state"])!=rc["candidate_sha256"]: return deny("T8K4_CANDIDATE_HASH")
    var events: Array=[]
    for step in reward["receipt"]["steps"]: events.append_array(step["event_intents"])
    if not _same(events,rc["reward_event_intents"]) or not _same(combined["sync_event_intents"],rc["sync_event_intents"]): return deny("T8K4_EVENT_STREAMS")
    # Deliberate LOCAL test order, not a certification of original cross-stream delivery order.
    events.append_array(combined["sync_event_intents"])
    if not _same(events,f["events"]): return deny("T8K4_EVENT_POLICY")
    return {"ok":true,"state":combined["state"],"event_intents":events,"published":false}
# R7: one explicitly scoped synthetic GM supply; no player transport and no historical override.
# V217 is the audited original GM head. Reject all other amounts, roots and generations.
const R7_GM_KIND="MAINLINE_R7_GM_STOCK_V1"
const R7_GM_TX="A10B_MAINLINE_R7_GM_STOCK_217"
const R7_GM_STOCK={"money_add":250000,"gold_add":3000,"items":{"7011":120,"431000001":30,"431000002":30,"431000003":30,"431111001":10}}
func r7_gm_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==R7_GM_KIND
func r7_gm_scope() -> bool:
    return OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_G01_GM_EXPLICIT")!="1" and a14b_scope_path(_root)
func r7_gm_binding(tx: String,op: Dictionary) -> bool:
    if not r7_gm_scope() or not _shape(op,["kind","tx_id","base_generation","base_token","stock","wire"]): return false
    if op["kind"]!=R7_GM_KIND or op["tx_id"]!=R7_GM_TX or tx!=R7_GM_TX or not _same(op["wire"],{"tx_id":R7_GM_TX}) or not _integer(op["base_generation"],217,217) or not _same(op["stock"],R7_GM_STOCK): return false
    var doc: Variant=_parse(_read(_root.path_join(_file(217))))
    return doc is Dictionary and doc.get("sha256") is String and doc["sha256"]==op["base_token"]
func r7_gm_derive(state: Dictionary,op: Dictionary) -> Dictionary:
    if not r7_gm_binding(str(op.get("tx_id","")),op) or not valid_state(state) or int(state["packet_context"].get("m_MyId",0))!=123: return deny("R7_GM_REPLAY_SCOPE")
    # Do not manufacture cards, equipment or identities. Reuse typed canonical state validation.
    var next: Dictionary=state.duplicate(true)
    var res: Dictionary=next["resources"]
    if not _integer(res.get("m_money"),0,2147483647-250000) or not _integer(res.get("m_gold"),0,2147483647-3000): return deny("R7_RESOURCE_RANGE")
    res["m_money"]=int(res["m_money"])+250000
    res["m_gold"]=int(res["m_gold"])+3000
    for key in R7_GM_STOCK["items"]:
        var current: Variant=res["items"].get(key,0)
        var increment: int=int(R7_GM_STOCK["items"][key])
        if not _integer(current,0,2147483647-increment): return deny("R7_ITEM_RANGE")
        res["items"][key]=int(current)+increment
    if not valid_state(next): return deny("R7_TYPED_STATE_INVALID")
    return {"ok":true,"state":next,"event_intents":["TEST_ONLY_R7_GM_STOCK"],"published":false}


func _s9_apply_master_exp(next_st: Dictionary, exp_add: int, auto_lvup: bool, evs: Array) -> void:
    if exp_add <= 0: return
    var ctx: Dictionary = next_st["packet_context"]
    ctx["m_exp"] = int(ctx.get("m_exp", 0)) + exp_add
    if not evs.has("Event_Exp_Changed"): evs.append("Event_Exp_Changed")
    if not auto_lvup: return
    var lp: String = "res://legacy_ui/original_brain/MasterLevelUp.json"
    if not FileAccess.file_exists(lp): return
    var tbl: Variant = JSON.parse_string(FileAccess.get_file_as_string(lp))
    if not tbl is Dictionary: return
    var lv: int = int(ctx.get("m_level", 1))
    var cur_exp: int = int(ctx.get("m_exp", 0))
    var leveled: bool = false
    while lv < 200:
        var need: int = int(tbl.get(str(lv + 1), 0))
        if need <= 0 or cur_exp < need: break
        cur_exp -= need; lv += 1; leveled = true
    if leveled:
        ctx["m_level"] = lv; ctx["m_exp"] = cur_exp
        ctx["m_energy"] = maxi(int(ctx.get("m_energy", 0)), 100)
        if not evs.has("Event_Level_Changed"): evs.append("Event_Level_Changed")

func s7_derive(state: Dictionary, op: Dictionary) -> Dictionary:
    if not _r10c_s7_live() or not valid_state(state): return deny("S7_SCOPE")
    var next: Dictionary = state.duplicate(true)
    var kind: String = str(op.get("kind", ""))
    if kind == "STAGE7C_REFILL_ENERGY_V1":
        var is_auto: bool = bool(op.get("auto_restore", false)) or (not op.has("auto_restore") and int(op.get("gold_cost", 0)) == 0)
        var cur_e: int = int(next["packet_context"].get("m_energy", 0))
        if is_auto:
            if cur_e >= 100: return deny("S7_AUTO_CAP")
            next["packet_context"]["m_energy"] = mini(100, cur_e + 1)
            if op.has("v2_tiered"):
                next["packet_context"]["m_energy_restore_seconds_left"] = 360
            if not valid_state(next): return deny("S7_ENERGY_POST")
            return {"ok": true, "state": next, "event_intents": ["Event_Energy_Changed"], "published": false}
        if not bool(op.get("v2_tiered", false)):
            # 历史 V241 事务兼容重放，确保不触发 SEMANTIC_REPLAY_MISMATCH
            var leg_g: int = maxi(0, int(op.get("gold_cost", 0)))
            if int(next["resources"]["m_gold"]) < leg_g: return deny("S7_GOLD_INSUFFICIENT")
            next["packet_context"]["m_energy"] = clampi(cur_e + maxi(1, int(op.get("add_energy", 100))), 0, 255)
            next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - leg_g
            if not valid_state(next): return deny("S7_ENERGY_POST")
            var leg_evs: Array = ["Event_Energy_Changed"]
            if leg_g > 0: leg_evs.append("Event_Gold_Changed")
            return {"ok": true, "state": next, "event_intents": leg_evs, "published": false}
        if cur_e >= 255: return deny("S7_ENERGY_MAX_255")
        var charged: int = int(next["packet_context"].get("m_total_gold_charged", 0))
        var vip_th: Array = [0, 60, 300, 600, 1200, 2500, 5000, 8000, 12000, 25000, 30000, 40000, 50000]
        var vip_max: Array = [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 18, 20]
        var prices: Array = [50, 80, 100, 100, 150, 150, 200, 200, 200, 300, 300, 300, 400, 400, 400, 500, 500, 500, 800, 1000]
        var vip_lv: int = 0
        for vi in range(vip_th.size()):
            if charged >= int(vip_th[vi]): vip_lv = vi
        var bought: int = int(next["packet_context"].get("m_energy_buy_times", 0))
        if bought >= int(vip_max[vip_lv]): return deny("S7_BUY_ENERGY_LIMIT")
        var tier_cost: int = int(prices[mini(bought, prices.size() - 1)])
        if int(next["resources"]["m_gold"]) < tier_cost: return deny("S7_GOLD_INSUFFICIENT")
        next["packet_context"]["m_energy"] = mini(255, cur_e + 100)
        next["packet_context"]["m_energy_buy_times"] = bought + 1
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - tier_cost
        if not valid_state(next): return deny("S7_ENERGY_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Energy_Changed", "Event_Gold_Changed"], "published": false}
    if kind == "STAGE7C_USE_ENERGY_ITEM_V1":
        var iid: int = int(op.get("item_id", 0))
        var gain_map: Dictionary = {7006: 25, 7005: 50, 7004: 100}
        if not gain_map.has(iid): return deny("S7_ITEM_TYPE")
        var cur_e2: int = int(next["packet_context"].get("m_energy", 0))
        if cur_e2 >= 255: return deny("S7_ENERGY_MAX_255")
        var k_s: String = str(iid)
        var own_q: int = int(next["resources"]["items"].get(k_s, 0))
        if own_q < 1: return deny("S7_ITEM_EMPTY")
        if own_q == 1: next["resources"]["items"].erase(k_s)
        else: next["resources"]["items"][k_s] = own_q - 1
        next["packet_context"]["m_energy"] = mini(255, cur_e2 + int(gain_map[iid]))
        if not valid_state(next): return deny("S7_ITEM_ENERGY_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Energy_Changed", "Event_ItemList_Changed"], "published": false}
    if kind == "STAGE7C_REPAIR_CARDS_V1":
        var ids: Array = op.get("card_ids", [])
        var m_cost: int = maxi(0, int(op.get("money_cost", 0)))
        var g_cost: int = maxi(0, int(op.get("gold_cost", 0)))
        var item_qty: int = maxi(0, int(op.get("item_qty", 0)))
        var max_map: Dictionary = op.get("max_hp_map", {})
        if ids.is_empty() or int(next["resources"]["m_money"]) < m_cost or int(next["resources"]["m_gold"]) < g_cost: return deny("S7_REPAIR_ARGS")
        if item_qty > 0 and int(next["resources"]["items"].get("501000001", 0)) < item_qty: return deny("S7_REPAIR_ITEM")
        var healed: int = 0
        for raw_id in ids:
            var iid: int = int(raw_id)
            for c in next["cards"]:
                if int(c["m_card_inst_id"]) == iid:
                    var target_max: int = maxi(int(c["m_NowMaxHp"]), int(max_map.get(str(iid), c["m_NowMaxHp"])))
                    c["m_NowMaxHp"] = target_max
                    c["m_NowHp"] = target_max
                    c["m_NowDamagedState"] = 0
                    healed += 1
                    break
        if healed == 0: return deny("S7_REPAIR_NONE")
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - m_cost
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - g_cost
        var evs: Array = ["Event_Card_Changed"]
        if m_cost > 0: evs.append("Event_Money_Changed")
        if g_cost > 0: evs.append("Event_Gold_Changed")
        if item_qty > 0:
            var left_i: int = int(next["resources"]["items"]["501000001"]) - item_qty
            if left_i == 0: next["resources"]["items"].erase("501000001")
            else: next["resources"]["items"]["501000001"] = left_i
            evs.append("Event_ItemList_Changed")
        if not valid_state(next): return deny("S7_REPAIR_POST")
        return {"ok": true, "state": next, "event_intents": evs, "published": false}
    if kind == "STAGE7B_BATTLE_SETTLE_V1":
        var e_cost: int = maxi(0, int(op.get("energy_cost", 0)))
        var cur_e: int = int(next["packet_context"].get("m_energy", 0))
        next["packet_context"]["m_energy"] = maxi(0, cur_e - e_cost)
        var m_gain: int = maxi(0, int(op.get("money_gain", 0)))
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) + m_gain
        var exp_gain: int = maxi(0, int(op.get("exp_gain", 0)))
        var cur_lv: int = int(next["packet_context"].get("m_level", 1))
        var cur_exp: int = int(next["packet_context"].get("m_exp", 0)) + exp_gain
        var truth: RefCounted = preload("res://scripts/headinfo_original_truth.gd").new()
        if truth.call("configure"):
            while cur_lv < 99:
                var need_exp: int = int(truth.call("get_master_level_exp", cur_lv))
                if need_exp <= 0 or cur_exp < need_exp: break
                cur_exp -= need_exp
                cur_lv += 1
        next["packet_context"]["m_level"] = cur_lv
        next["packet_context"]["m_exp"] = cur_exp
        var hp_map: Dictionary = op.get("hp_updates", {})
        for k_id in hp_map.keys():
            var iid: int = int(k_id)
            var upd: Dictionary = hp_map[k_id]
            for c in next["cards"]:
                if int(c["m_card_inst_id"]) == iid:
                    var max_hp: int = maxi(int(c["m_NowMaxHp"]), int(upd.get("max_hp", c["m_NowMaxHp"])))
                    c["m_NowMaxHp"] = max_hp
                    var nhp: int = clampi(int(upd.get("hp", max_hp)), 1, max_hp)
                    c["m_NowHp"] = nhp
                    c["m_NowDamagedState"] = clampi(int(upd.get("po", 0)), 0, 3)
                    break
        # 原版 SCBaseInfo.lua StepFBProcess: 通关当前前沿关卡后逐关推进解锁
        if bool(op.get("win", true)) and op.has("scene_id") and op.has("fight_idx0"):
            var sc_id: int = int(op["scene_id"])
            var fi0: int = int(op["fight_idx0"])
            var st_cnt: int = maxi(1, int(op.get("stage_count", 5)))
            var cur_sc: int = int(next["packet_context"].get("m_ongoing_copy_map_id", 0))
            var cur_fi: int = int(next["packet_context"].get("m_ongoing_fight_idx", 0))
            if sc_id < 200 and sc_id == cur_sc and fi0 == cur_fi:
                if cur_fi + 1 >= st_cnt:
                    next["packet_context"]["m_ongoing_copy_map_id"] = cur_sc + 1
                    next["packet_context"]["m_ongoing_fight_idx"] = 0
                else:
                    next["packet_context"]["m_ongoing_fight_idx"] = cur_fi + 1
        var b_evs: Array = ["Event_Money_Changed", "Event_Exp_Changed", "Event_Energy_Changed", "Event_Card_Changed"]
        # 真实战斗掉落入账 (仅当 op 显式携带 drop_items / drop_fabaos 时执行，100% 兼容 V1~V260 历史回放)
        if op.has("drop_items") and op["drop_items"] is Dictionary:
            var di_map: Dictionary = op["drop_items"]
            for dk in di_map.keys():
                var dq: int = maxi(0, int(di_map[dk]))
                if dq > 0:
                    next["resources"]["items"][str(dk)] = int(next["resources"]["items"].get(str(dk), 0)) + dq
                    if not b_evs.has("Event_ItemList_Changed"): b_evs.append("Event_ItemList_Changed")
        if op.has("drop_chips") and op["drop_chips"] is Dictionary:
            var dc_map: Dictionary = op["drop_chips"]
            for ck in dc_map.keys():
                var cq: int = maxi(0, int(dc_map[ck]))
                if cq > 0:
                    next["resources"]["chips"][str(ck)] = int(next["resources"]["chips"].get(str(ck), 0)) + cq
                    if not b_evs.has("Event_ChipList_Changed"): b_evs.append("Event_ChipList_Changed")
        if op.has("drop_fabaos") and op["drop_fabaos"] is Array:
            var max_fb_slots: int = int(next["capacity"].get("m_num_fabao_slots", 30))
            var max_iid: int = 1000
            var total_fb: int = next["bag"].size()
            for ef in next["bag"]:
                max_iid = maxi(max_iid, int(ef.get("m_fabao_inst_id", 0)))
            for c_row in next["cards"]:
                for sl_row in c_row.get("m_slots", []):
                    total_fb += 1
                    max_iid = maxi(max_iid, int(sl_row.get("m_fabao_inst_id", 0)))
            for fid_raw in op["drop_fabaos"]:
                if total_fb >= max_fb_slots: break
                var fid: int = int(fid_raw)
                if fid <= 0: continue
                max_iid += 1
                total_fb += 1
                next["bag"].append({
                    "m_fabao_inst_id": max_iid, "m_fabao_id": fid, "m_level": 1,
                    "m_enchant_level": 0, "m_enchant_exp": 0,
                    "m_enchant_prop_id1": 0, "m_enchant_prop_id2": 0, "m_enchant_prop_id3": 0,
                })
                if not b_evs.has("Event_FabaoList_Changed"): b_evs.append("Event_FabaoList_Changed")
        if not valid_state(next): return deny("S7_BATTLE_POST")
        return {"ok": true, "state": next, "event_intents": b_evs, "published": false}
    if kind == "STAGE7C_SPEND_GOLD_V1":
        var g_spend: int = maxi(1, int(op.get("gold_cost", 0)))
        if int(next["resources"]["m_gold"]) < g_spend: return deny("S7_GOLD_INSUFFICIENT")
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - g_spend
        if not valid_state(next): return deny("S7_GOLD_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Gold_Changed"], "published": false}
    if kind == "STAGE7A_CLAIM_FULLSTAR_V1":
        var add_g: int = maxi(0, int(op.get("gold_gain", 0)))
        var add_m: int = maxi(0, int(op.get("money_gain", 0)))
        var add_items: Dictionary = op.get("items_gain", {})
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) + add_g
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) + add_m
        var evs: Array = []
        if add_g > 0: evs.append("Event_Gold_Changed")
        if add_m > 0: evs.append("Event_Money_Changed")
        for ik in add_items.keys():
            var qty: int = maxi(0, int(add_items[ik]))
            if qty > 0:
                next["resources"]["items"][str(ik)] = int(next["resources"]["items"].get(str(ik), 0)) + qty
                evs.append("Event_ItemList_Changed")
        if not valid_state(next): return deny("S7_FULLSTAR_POST")
        return {"ok": true, "state": next, "event_intents": evs, "published": false}
    if kind == "STAGE7C_EATCARD_V1":
        var m_iid: int = int(op.get("main_iid", 0))
        var sub_ids: Array = op.get("sub_iids", [])
        var m_cost: int = maxi(0, int(op.get("money_cost", 0)))
        var add_exp: int = maxi(0, int(op.get("exp_gain", 0)))
        var new_lv: int = maxi(1, int(op.get("new_level", 1)))
        var new_exp: int = maxi(0, int(op.get("new_exp", 0)))
        if m_iid <= 0 or sub_ids.is_empty(): return deny("S7_EAT_ARGS")
        if int(next["resources"]["m_money"]) < m_cost: return deny("S7_EAT_MONEY")
        var sub_set: Dictionary = {}
        for sid in sub_ids:
            if int(sid) == m_iid: return deny("S7_EAT_SELF")
            sub_set[int(sid)] = true
        for f in next["forms"]:
            for sl in f.get("m_slots", []):
                if sub_set.has(int(sl.get("m_card_inst_id", 0))): return deny("S7_EAT_IN_FORM")
        var kept: Array = []
        var found_main: bool = false
        var removed: int = 0
        for c in next["cards"]:
            var ci: int = int(c["m_card_inst_id"])
            if sub_set.has(ci):
                if bool(c.get("m_protected", false)): return deny("S7_EAT_PROTECTED")
                removed += 1; continue
            if ci == m_iid:
                c["m_level"] = new_lv; c["m_exp"] = new_exp; found_main = true
            kept.append(c)
        if not found_main or removed != sub_set.size(): return deny("S7_EAT_MISSING")
        next["cards"] = kept
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - m_cost
        if not valid_state(next): return deny("S7_EAT_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Money_Changed", "Event_Card_Changed", "Event_CardList_Changed"], "published": false}
    if kind == "STAGE7C_DAILY_RESET_V1":
        next["packet_context"]["m_energy_buy_times"] = 0
        if not valid_state(next): return deny("S7_DAILY_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Energy_Changed"], "published": false}
    if kind == "STAGE7C_TOGGLE_PROTECT_V1":
        var p_iid: int = int(op.get("card_inst_id", 0))
        var want_p: bool = bool(op.get("protected", false))
        var found_p: bool = false
        for c in next["cards"]:
            if int(c["m_card_inst_id"]) == p_iid:
                c["m_protected"] = want_p; found_p = true; break
        if not found_p or not valid_state(next): return deny("S7_PROTECT_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Card_Changed"], "published": false}
    if kind == "STAGE8A_CLAIM_MAIL_V1":
        var evs8: Array = []
        var add_g8: int = maxi(0, int(op.get("gold", 0)))
        var add_m8: int = maxi(0, int(op.get("money", 0)))
        var add_e8: int = maxi(0, int(op.get("energy", 0)))
        var add_cs8: int = maxi(0, int(op.get("card_slots", 0)))
        var add_fs8: int = maxi(0, int(op.get("fabao_slots", 0)))
        if add_g8 > 0:
            next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) + add_g8
            evs8.append("Event_Gold_Changed")
        if add_m8 > 0:
            next["resources"]["m_money"] = int(next["resources"]["m_money"]) + add_m8
            evs8.append("Event_Money_Changed")
        if add_e8 > 0:
            next["packet_context"]["m_energy"] = mini(255, int(next["packet_context"].get("m_energy", 0)) + add_e8)
            evs8.append("Event_Energy_Changed")
        if add_cs8 > 0:
            next["capacity"]["m_num_card_slots"] = mini(255, int(next["capacity"].get("m_num_card_slots", 8)) + add_cs8)
            evs8.append("Event_CardList_Changed")
        if add_fs8 > 0:
            next["capacity"]["m_num_fabao_slots"] = mini(255, int(next["capacity"].get("m_num_fabao_slots", 8)) + add_fs8)
            evs8.append("Event_FabaoList_Changed")
        if op.has("items") and op["items"] is Dictionary:
            for ik8 in op["items"].keys():
                var iq8: int = maxi(0, int(op["items"][ik8]))
                if iq8 > 0:
                    next["resources"]["items"][str(ik8)] = int(next["resources"]["items"].get(str(ik8), 0)) + iq8
                    if not evs8.has("Event_ItemList_Changed"): evs8.append("Event_ItemList_Changed")
        if op.has("chips") and op["chips"] is Dictionary:
            for ck8 in op["chips"].keys():
                var cq8: int = maxi(0, int(op["chips"][ck8]))
                if cq8 > 0:
                    next["resources"]["chips"][str(ck8)] = int(next["resources"]["chips"].get(str(ck8), 0)) + cq8
                    if not evs8.has("Event_ChipList_Changed"): evs8.append("Event_ChipList_Changed")
        if op.has("fabaos") and op["fabaos"] is Array and not (op["fabaos"] as Array).is_empty():
            var max_fb8: int = int(next["capacity"].get("m_num_fabao_slots", 30))
            var total_fb8: int = next["bag"].size()
            var max_fiid8: int = 1000
            for ef8 in next["bag"]: max_fiid8 = maxi(max_fiid8, int(ef8.get("m_fabao_inst_id", 0)))
            for c_r8 in next["cards"]:
                for sl_r8 in c_r8.get("m_slots", []):
                    total_fb8 += 1; max_fiid8 = maxi(max_fiid8, int(sl_r8.get("m_fabao_inst_id", 0)))
            if total_fb8 + (op["fabaos"] as Array).size() > max_fb8:
                return deny("S8_FABAO_BAG_FULL")
            for fid_raw8 in op["fabaos"]:
                var fid8: int = int(fid_raw8)
                if fid8 <= 0: continue
                max_fiid8 += 1
                next["bag"].append({
                    "m_fabao_inst_id": max_fiid8, "m_fabao_id": fid8, "m_level": 1,
                    "m_enchant_level": 0, "m_enchant_exp": 0,
                    "m_enchant_prop_id1": 0, "m_enchant_prop_id2": 0, "m_enchant_prop_id3": 0,
                })
            if not evs8.has("Event_FabaoList_Changed"): evs8.append("Event_FabaoList_Changed")
        if op.has("cards") and op["cards"] is Array and not (op["cards"] as Array).is_empty():
            var max_cd8: int = int(next["capacity"].get("m_num_card_slots", 8))
            if next["cards"].size() + (op["cards"] as Array).size() > max_cd8:
                return deny("S8_CARD_DOCK_FULL")
            var max_ciid8: int = 1000
            for c_e8 in next["cards"]: max_ciid8 = maxi(max_ciid8, int(c_e8.get("m_card_inst_id", 0)))
            var cat8: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
            for cid_raw8 in op["cards"]:
                var cid8: int = int(cid_raw8)
                var ccfg8: Dictionary = cat8.call("config", "Cards", cid8)
                if ccfg8.is_empty(): return deny("S8_CARD_UNKNOWN")
                var hp1: int = maxi(100, int(ccfg8.get("hp", 500)) + int(ccfg8.get("hp_grow", 20)))
                max_ciid8 += 1
                next["cards"].append({
                    "m_card_inst_id": max_ciid8, "m_card_id": cid8, "m_level": 1, "m_exp": 0,
                    "m_bt_level": 0, "m_NowHp": hp1, "m_NowMaxHp": hp1, "m_NowDamagedState": 0,
                    "m_protected": false, "m_slots": [],
                })
            if not evs8.has("Event_CardList_Changed"): evs8.append("Event_CardList_Changed")
        if evs8.is_empty(): evs8.append("Event_Money_Changed")
        if not valid_state(next): return deny("S8_MAIL_POST")
        return {"ok": true, "state": next, "event_intents": evs8, "published": false}
    if kind == "STAGE8B_SYNTH_CORE_V1":
        var chip_id_s: String = str(op.get("chip_id", ""))
        var need_q: int = maxi(1, int(op.get("need_qty", 30)))
        var card_id8: int = int(op.get("card_id", 0))
        var own_q: int = int(next["resources"]["chips"].get(chip_id_s, 0))
        if own_q < need_q: return deny("S8_CHIP_INSUFFICIENT")
        if next["cards"].size() >= int(next["capacity"].get("m_num_card_slots", 8)): return deny("S8_CARD_DOCK_FULL")
        var cat8b: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
        var ccfg8b: Dictionary = cat8b.call("config", "Cards", card_id8)
        if ccfg8b.is_empty(): return deny("S8_CORE_CARD_UNKNOWN")
        if own_q == need_q: next["resources"]["chips"].erase(chip_id_s)
        else: next["resources"]["chips"][chip_id_s] = own_q - need_q
        var max_cid8b: int = 1000
        for ce8b in next["cards"]: max_cid8b = maxi(max_cid8b, int(ce8b.get("m_card_inst_id", 0)))
        var hp8b: int = maxi(100, int(ccfg8b.get("hp", 500)) + int(ccfg8b.get("hp_grow", 20)))
        next["cards"].append({
            "m_card_inst_id": max_cid8b + 1, "m_card_id": card_id8, "m_level": 1, "m_exp": 0,
            "m_bt_level": 0, "m_NowHp": hp8b, "m_NowMaxHp": hp8b, "m_NowDamagedState": 0,
            "m_protected": false, "m_slots": [],
        })
        if not valid_state(next): return deny("S8_SYNTH_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_ChipList_Changed", "Event_CardList_Changed"], "published": false}
    if kind == "STAGE8B_SELL_CARDS_V1":
        var sell_ids: Array = op.get("card_inst_ids", [])
        var gain_m: int = maxi(0, int(op.get("money_gain", 0)))
        if sell_ids.is_empty(): return deny("S8_SELL_EMPTY")
        var sset: Dictionary = {}
        for sid in sell_ids: sset[int(sid)] = true
        for f8 in next["forms"]:
            for sl8 in f8.get("m_slots", []):
                if sset.has(int(sl8.get("m_card_inst_id", 0))): return deny("S8_SELL_IN_FORM")
        var kept8: Array = []; var rem8: int = 0
        for c8 in next["cards"]:
            var ci8: int = int(c8["m_card_inst_id"])
            if sset.has(ci8):
                if bool(c8.get("m_protected", false)): return deny("S8_SELL_PROTECTED")
                if not (c8.get("m_slots", []) as Array).is_empty(): return deny("S8_SELL_EQUIPPED")
                rem8 += 1; continue
            kept8.append(c8)
        if rem8 != sset.size() or kept8.is_empty(): return deny("S8_SELL_MISMATCH")
        next["cards"] = kept8
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) + gain_m
        if not valid_state(next): return deny("S8_SELL_CARDS_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_CardList_Changed", "Event_Money_Changed"], "published": false}
    if kind == "STAGE8B_SELL_ITEMS_V1":
        var sell_map: Dictionary = op.get("items", {})
        var gain_im: int = maxi(0, int(op.get("money_gain", 0)))
        if sell_map.is_empty(): return deny("S8_SELL_ITEM_EMPTY")
        for ik in sell_map.keys():
            var sq: int = maxi(1, int(sell_map[ik]))
            var oq: int = int(next["resources"]["items"].get(str(ik), 0))
            if oq < sq: return deny("S8_SELL_ITEM_SHORT")
            if oq == sq: next["resources"]["items"].erase(str(ik))
            else: next["resources"]["items"][str(ik)] = oq - sq
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) + gain_im
        if not valid_state(next): return deny("S8_SELL_ITEMS_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_ItemList_Changed", "Event_Money_Changed"], "published": false}
    if kind == "STAGE8B_OPEN_BOX_V1":
        var bid_s: String = str(op.get("box_id", ""))
        var own_b: int = int(next["resources"]["items"].get(bid_s, 0))
        if own_b < 1: return deny("S8_BOX_EMPTY")
        if own_b == 1: next["resources"]["items"].erase(bid_s)
        else: next["resources"]["items"][bid_s] = own_b - 1
        var add_m_b: int = maxi(0, int(op.get("money_gain", 0)))
        var add_g_b: int = maxi(0, int(op.get("gold_gain", 0)))
        var evs_b: Array = ["Event_ItemList_Changed"]
        if add_m_b > 0: next["resources"]["m_money"] = int(next["resources"]["m_money"]) + add_m_b; evs_b.append("Event_Money_Changed")
        if add_g_b > 0: next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) + add_g_b; evs_b.append("Event_Gold_Changed")
        if not valid_state(next): return deny("S8_BOX_POST")
        return {"ok": true, "state": next, "event_intents": evs_b, "published": false}
    if kind == "STAGE8C_RECRUIT_V1":
        var g_c8c: int = maxi(0, int(op.get("gold_cost", 0)))
        var m_c8c: int = maxi(0, int(op.get("money_cost", 0)))
        var drawn: Array = op.get("drawn_card_ids", [])
        if drawn.is_empty() or drawn.size() > 10: return deny("S8C_RECRUIT_COUNT")
        if int(next["resources"]["m_gold"]) < g_c8c: return deny("S8C_GOLD_SHORT")
        if int(next["resources"]["m_money"]) < m_c8c: return deny("S8C_MONEY_SHORT")
        var max_cd8c: int = int(next["capacity"].get("m_num_card_slots", 8))
        if next["cards"].size() + drawn.size() > max_cd8c: return deny("S8C_DOCK_FULL")
        var max_id8c: int = 1000
        for ce in next["cards"]: max_id8c = maxi(max_id8c, int(ce.get("m_card_inst_id", 0)))
        if bool(op.get("v2_safe_id", false)):
            for cr_s in next["cards"]:
                for sl_rc in cr_s.get("m_slots", []):
                    var mf_rc: Dictionary = sl_rc.get("m_fabao", {}) if sl_rc.get("m_fabao") is Dictionary else sl_rc
                    max_id8c = maxi(max_id8c, int(mf_rc.get("m_fabao_inst_id", 0)))
            for ef_rc in next["bag"]: max_id8c = maxi(max_id8c, int(ef_rc.get("m_fabao_inst_id", 0)))
        var cat8c: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
        for raw_cid in drawn:
            var cid8c: int = int(raw_cid)
            var cfg8c: Dictionary = cat8c.call("config", "Cards", cid8c)
            if cfg8c.is_empty(): return deny("S8C_CARD_UNKNOWN")
            var hp8c: int = maxi(100, int(cfg8c.get("hp", 500)) + int(cfg8c.get("hp_grow", 20)))
            max_id8c += 1
            next["cards"].append({
                "m_card_inst_id": max_id8c, "m_card_id": cid8c, "m_level": 1, "m_exp": 0,
                "m_bt_level": 0, "m_NowHp": hp8c, "m_NowMaxHp": hp8c, "m_NowDamagedState": 0,
                "m_protected": false, "m_slots": [],
            })
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - g_c8c
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - m_c8c
        if not valid_state(next): return deny("S8C_RECRUIT_POST")
        var ev_r: Array = ["Event_CardList_Changed"]
        if g_c8c > 0: ev_r.append("Event_Gold_Changed")
        if m_c8c > 0: ev_r.append("Event_Money_Changed")
        return {"ok": true, "state": next, "event_intents": ev_r, "published": false}
    if kind == "STAGE8C_SHOP_BUY_V1":
        var sg_c: int = maxi(0, int(op.get("gold_cost", 0)))
        var sm_c: int = maxi(0, int(op.get("money_cost", 0)))
        if int(next["resources"]["m_gold"]) < sg_c: return deny("S8C_SHOP_GOLD_SHORT")
        if int(next["resources"]["m_money"]) < sm_c: return deny("S8C_SHOP_MONEY_SHORT")
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - sg_c
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - sm_c
        var ev_s: Array = []
        if sg_c > 0: ev_s.append("Event_Gold_Changed")
        if sm_c > 0: ev_s.append("Event_Money_Changed")
        var add_cs: int = maxi(0, int(op.get("card_slots", 0)))
        var add_fs: int = maxi(0, int(op.get("fabao_slots", 0)))
        if add_cs > 0: next["capacity"]["m_num_card_slots"] = mini(255, int(next["capacity"].get("m_num_card_slots", 8)) + add_cs); ev_s.append("Event_CardList_Changed")
        if add_fs > 0: next["capacity"]["m_num_fabao_slots"] = mini(255, int(next["capacity"].get("m_num_fabao_slots", 8)) + add_fs); ev_s.append("Event_FabaoList_Changed")
        if op.has("items") and op["items"] is Dictionary:
            for iks in op["items"].keys():
                var qs: int = maxi(1, int(op["items"][iks]))
                next["resources"]["items"][str(iks)] = int(next["resources"]["items"].get(str(iks), 0)) + qs
                if not ev_s.has("Event_ItemList_Changed"): ev_s.append("Event_ItemList_Changed")
        if not valid_state(next): return deny("S8C_SHOP_POST")
        return {"ok": true, "state": next, "event_intents": ev_s, "published": false}
    if kind == "STAGE8C_CLAIM_LEVEL_TASK_V1":
        var req_lv: int = maxi(1, int(op.get("req_level", 1)))
        if int(next["packet_context"].get("m_level", 1)) < req_lv: return deny("S8C_LEVEL_LOW")
        var lg: int = maxi(0, int(op.get("gold", 0))); var lm: int = maxi(0, int(op.get("money", 0)))
        var ev_l: Array = []
        if lg > 0: next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) + lg; ev_l.append("Event_Gold_Changed")
        if lm > 0: next["resources"]["m_money"] = int(next["resources"]["m_money"]) + lm; ev_l.append("Event_Money_Changed")
        if op.has("items") and op["items"] is Dictionary:
            for ikl in op["items"].keys():
                var ql: int = maxi(1, int(op["items"][ikl]))
                next["resources"]["items"][str(ikl)] = int(next["resources"]["items"].get(str(ikl), 0)) + ql
                if not ev_l.has("Event_ItemList_Changed"): ev_l.append("Event_ItemList_Changed")
        if not valid_state(next): return deny("S8C_LEVELTASK_POST")
        return {"ok": true, "state": next, "event_intents": ev_l, "published": false}
    if kind == "STAGE8C_RECRUIT_FABAO_V1":
        var mc_f: int = maxi(0, int(op.get("money_cost", 0)))
        var drawn_f: Array = op.get("drawn_fabao_ids", [])
        if drawn_f.is_empty() or drawn_f.size() > 10: return deny("S8C_RF_COUNT")
        if int(next["resources"]["m_money"]) < mc_f: return deny("S8C_RF_MONEY_SHORT")
        var max_fb_s: int = int(next["capacity"].get("m_num_fabao_slots", 8))
        var cur_fb_s: int = next["bag"].size()
        var max_fi: int = 1000
        for ef in next["bag"]: max_fi = maxi(max_fi, int(ef.get("m_fabao_inst_id", 0)))
        for cr in next["cards"]:
            if bool(op.get("v2_safe_id", false)):
                max_fi = maxi(max_fi, int(cr.get("m_card_inst_id", 0)))
            for slr in cr.get("m_slots", []):
                cur_fb_s += 1; var mf_i: Dictionary = slr.get("m_fabao", {}) if slr.get("m_fabao") is Dictionary else slr; max_fi = maxi(max_fi, int(mf_i.get("m_fabao_inst_id", 0)))
        if cur_fb_s + drawn_f.size() > max_fb_s: return deny("S8C_FABAO_FULL")
        for rfid in drawn_f:
            max_fi += 1
            next["bag"].append({
                "m_fabao_inst_id": max_fi, "m_fabao_id": int(rfid), "m_level": 1,
                "m_enchant_level": 0, "m_enchant_exp": 0,
                "m_enchant_prop_id1": 0, "m_enchant_prop_id2": 0, "m_enchant_prop_id3": 0,
            })
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - mc_f
        if not valid_state(next): return deny("S8C_RF_POST")
        return {"ok": true, "state": next, "event_intents": ["Event_Money_Changed", "Event_FabaoList_Changed"], "published": false}
    if kind == "STAGE9A_REWARD_V1":
        var cg9: int = maxi(0, int(op.get("gold_cost", 0)))
        var cm9: int = maxi(0, int(op.get("money_cost", 0)))
        if int(next["resources"]["m_gold"]) < cg9: return deny("S9_GOLD_SHORT")
        if int(next["resources"]["m_money"]) < cm9: return deny("S9_MONEY_SHORT")
        var ag9: int = maxi(0, int(op.get("gold_gain", 0)))
        var am9: int = maxi(0, int(op.get("money_gain", 0)))
        var ae9: int = maxi(0, int(op.get("energy_gain", 0)))
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - cg9 + ag9
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - cm9 + am9
        var evs9: Array = []
        if cg9 > 0 or ag9 > 0: evs9.append("Event_Gold_Changed")
        if cm9 > 0 or am9 > 0: evs9.append("Event_Money_Changed")
        if ae9 > 0:
            next["packet_context"]["m_energy"] = mini(255, int(next["packet_context"].get("m_energy", 0)) + ae9)
            evs9.append("Event_Energy_Changed")
        if op.has("items") and op["items"] is Dictionary:
            for ik9 in op["items"].keys():
                var q9: int = maxi(1, int(op["items"][ik9]))
                next["resources"]["items"][str(ik9)] = int(next["resources"]["items"].get(str(ik9), 0)) + q9
                if not evs9.has("Event_ItemList_Changed"): evs9.append("Event_ItemList_Changed")
        if evs9.is_empty(): evs9.append("Event_Money_Changed")
        if not valid_state(next): return deny("S9_REWARD_POST")
        return {"ok": true, "state": next, "event_intents": evs9, "published": false}
    if kind == "STAGE9C_CAMPSHOP_BUY_V1":
        var coin_k: String = str(int(op.get("coin_id", 6063)))
        var price_c: int = maxi(1, int(op.get("price", 1)))
        var cur_c: int = int(next["resources"]["items"].get(coin_k, 0))
        if cur_c < price_c: return deny("S9C_COIN_SHORT")
        var rem_c: int = cur_c - price_c
        if rem_c <= 0: next["resources"]["items"].erase(coin_k)
        else: next["resources"]["items"][coin_k] = rem_c
        var item_id_c: int = int(op.get("item_id", 0))
        var qty_c: int = maxi(1, int(op.get("quantity", 1)))
        var evs_c: Array = ["Event_ItemList_Changed"]
        var is_chip: bool = (item_id_c >= 600000000 and item_id_c < 700000000)
        if is_chip:
            var ck9: String = str(item_id_c)
            next["resources"]["chips"][ck9] = int(next["resources"]["chips"].get(ck9, 0)) + qty_c
            evs_c.append("Event_ChipList_Changed")
        elif item_id_c > 0:
            var ik9c: String = str(item_id_c)
            next["resources"]["items"][ik9c] = int(next["resources"]["items"].get(ik9c, 0)) + qty_c
        if not valid_state(next): return deny("S9C_SHOP_POST")
        return {"ok": true, "state": next, "event_intents": evs_c, "published": false}
    if kind == "STAGE9D_TRADE_V1":
        var cg: int = maxi(0, int(op.get("gold_cost", 0)))
        var cm: int = maxi(0, int(op.get("money_cost", 0)))
        if int(next["resources"]["m_gold"]) < cg: return deny("S9D_GOLD_SHORT")
        if int(next["resources"]["m_money"]) < cm: return deny("S9D_MONEY_SHORT")
        if op.has("cost_items") and op["cost_items"] is Dictionary:
            for cik in op["cost_items"].keys():
                var cq: int = maxi(1, int(op["cost_items"][cik]))
                var have_c: int = int(next["resources"]["items"].get(str(cik), 0))
                if have_c < cq: return deny("S9D_ITEM_SHORT")
                if have_c - cq <= 0: next["resources"]["items"].erase(str(cik))
                else: next["resources"]["items"][str(cik)] = have_c - cq
        var ag: int = maxi(0, int(op.get("gold_gain", 0)))
        var am: int = maxi(0, int(op.get("money_gain", 0)))
        var ae: int = maxi(0, int(op.get("energy_gain", 0)))
        var axp: int = maxi(0, int(op.get("exp_gain", 0)))
        next["resources"]["m_gold"] = int(next["resources"]["m_gold"]) - cg + ag
        next["resources"]["m_money"] = int(next["resources"]["m_money"]) - cm + am
        var evs: Array = []
        if cg > 0 or ag > 0: evs.append("Event_Gold_Changed")
        if cm > 0 or am > 0: evs.append("Event_Money_Changed")
        if ae > 0:
            next["packet_context"]["m_energy"] = mini(255, int(next["packet_context"].get("m_energy", 0)) + ae)
            evs.append("Event_Energy_Changed")
        if axp > 0:
            _s9_apply_master_exp(next, axp, bool(op.get("v2_auto_lvup", false)), evs)
        if op.has("gain_items") and op["gain_items"] is Dictionary:
            for gik in op["gain_items"].keys():
                var gq: int = maxi(1, int(op["gain_items"][gik]))
                next["resources"]["items"][str(gik)] = int(next["resources"]["items"].get(str(gik), 0)) + gq
                if not evs.has("Event_ItemList_Changed"): evs.append("Event_ItemList_Changed")
        if op.has("gain_chips") and op["gain_chips"] is Dictionary:
            for gck in op["gain_chips"].keys():
                var gcq: int = maxi(1, int(op["gain_chips"][gck]))
                next["resources"]["chips"][str(gck)] = int(next["resources"]["chips"].get(str(gck), 0)) + gcq
                if not evs.has("Event_ChipList_Changed"): evs.append("Event_ChipList_Changed")
        if evs.is_empty(): evs.append("Event_Money_Changed")
        if not valid_state(next): return deny("S9D_TRADE_POST")
        return {"ok": true, "state": next, "event_intents": evs, "published": false}
    return deny("S7_UNKNOWN")

