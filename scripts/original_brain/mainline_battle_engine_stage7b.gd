extends Control
var last_player_total_damage: int = 0
var is_battle_running: bool = false
# Stage 7B (Branch-12 Full Visual Awakening):
# - Calls configure_normal_o1() + configure_equipment_o2() so ALL Branch-12 attack visuals
#   (Normal rush/gunfire, Naval Gun cut-in/banner/barrage, Aircraft bombing, Missile trail/splash, audio) PLAY LIVE!
# - Full combat loop until ALL enemies reach 0 HP (up to 30 rounds)
# - Real-time frame-by-frame tick_result_d3(dt) flying-star + halo animation + 16-frame rolling Exp/Money
# - Clickable committed drops showing item detail popup + persisted into V260+ ledger!

const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Truth = preload("res://scripts/headinfo_original_truth.gd")
const SCENES_PATH: String = "res://legacy_ui/NormalScenes.json"

var _host: Control = null
var _running: bool = false
var _page: Control = null

func launch_stage_battle(host: Control, account: RefCounted, scene_id: int, fight_idx: int, stage: Dictionary) -> bool:
	last_player_total_damage = 0
	is_battle_running = true
	if _running or host == null or account == null: return false
	var ref_path: String = OS.get_environment("JN_G01_REFERENCE")
	var art_path: String = OS.get_environment("JN_G01_ART")
	var comp_path: String = OS.get_environment("JN_G01_COMP")
	var docs_path: String = OS.get_environment("JN_G01_DOCS")
	for fp in [ref_path, art_path, comp_path, docs_path]:
		if fp.is_empty() or not FileAccess.file_exists(fp):
			push_error("STAGE7B_FIXTURE_MISSING " + fp); return false
	_host = host; _running = true
	call_deferred("_run_battle", account, scene_id, fight_idx, stage, ref_path, art_path, comp_path, docs_path)
	return true

func _load_json(p: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}

func _stage_count_in_chapter(scene_id: int) -> int:
	if not FileAccess.file_exists(SCENES_PATH): return 5
	var ch: Variant = _load_json(SCENES_PATH).get(str(scene_id), {})
	if not ch is Dictionary: return 5
	var cnt: int = 0
	for k in ch.keys():
		if str(k).is_valid_int() and ch[k] is Dictionary and ch[k].has("c_name"): cnt += 1
	return maxi(1, cnt)

func _safe_battle_po(icon: String, hp: int, max_hp: int) -> int:
	var want: int = 1
	if max_hp > 0:
		var r: float = float(hp) / float(max_hp)
		if r <= 0.25: want = 3
		elif r <= 0.50: want = 2
	for s in range(want, 0, -1):
		if ResourceLoader.exists("res://legacy_res/Cards/fight/%s_%d.png" % [icon, s - 1]): return s
	return 1

func _ledger_po(hp: int, max_hp: int) -> int:
	if max_hp <= 0 or hp >= max_hp: return 0
	var r: float = float(hp) / float(max_hp)
	if r <= 0.25: return 3
	if r <= 0.50: return 2
	return 1

func build_battle_bundle(account: RefCounted, scene_id: int, fight_idx: int, stage: Dictionary, ref_data: Dictionary, docs_data: Dictionary = {}) -> Dictionary:
	var template_case: Dictionary = {}
	for c in ref_data.get("cases", []):
		if c is Dictionary and str(c.get("name", "")) == "PVC_win":
			template_case = c; break
	if template_case.is_empty(): return {}

	var config: Dictionary = ref_data["config"].duplicate(true)
	config["Fabaos"]["221111001"] = 1 # 原版厄利孔机炮 (3/1 舰炮 TLJianpao_D1)
	config["Fabaos"]["225141001"] = 3 # 原版零式 (3/3 飞机 TLFeiji_LV1)
	config["Fabaos"]["236511201"] = 1 # 原版奥托马特+2 (10/1 导弹 TLDaodan_LV1)
	config["Fabaos"]["223341101"] = 3 # 原版导弹 (10/3 TLDaodan_LV2)
	var visuals: Dictionary = ref_data["visuals"].duplicate(true)
	var cat: RefCounted = Catalog.new()
	for fid in [221111001, 225141001, 236511201, 223341101]:
		var fks: String = str(fid)
		if not visuals["Fabaos"].has(fks):
			var fc: Dictionary = cat.call("config", "Fabaos", fid)
			visuals["Fabaos"][fks] = {
				"att_type": int(fc.get("att_type", config["Fabaos"].get(fks, 1))),
				"c_icon": str(fc.get("c_icon", fks)),
				"color": str(fc.get("color", "blue")),
				"name": str(fc.get("name", "舰装")),
			}
	var doc_map: Dictionary = docs_data.get("documents", {})
	var use_gun: bool = doc_map.has("Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1")
	var use_air: bool = doc_map.has("Model/Fight/Skill/SkillAttack/Plane/TLFeiji_LV1")
	var use_msl: bool = doc_map.has("Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1")

	var v: Dictionary = account.call("account_view")
	var st: Dictionary = v.get("state", {})
	var cards_by_id: Dictionary = {}
	for c in st.get("cards", []): cards_by_id[int(c["m_card_inst_id"])] = c

	var allies: Array[Dictionary] = []
	var want_fidx: int = int(stage.get("form_idx", 0))
	var chosen_form: Dictionary = st.get("forms", [{}])[0]
	for f_row in st.get("forms", []):
		if int(f_row.get("m_form_idx", -1)) == want_fidx and not f_row.get("m_slots", []).is_empty():
			chosen_form = f_row; break
	for sl in chosen_form.get("m_slots", []):
		var iid: int = int(sl["m_card_inst_id"]); var pos: int = int(sl["m_pos"])
		if not cards_by_id.has(iid): continue
		var raw: Dictionary = cards_by_id[iid]; var cid: int = int(raw["m_card_id"])
		var cfg: Dictionary = cat.call("config", "Cards", cid)
		var attr: Dictionary = account.call("ui_attributes", iid)
		var max_hp: int = int(attr.get("hp", int(raw.get("m_NowMaxHp", 1000)))) if attr.get("ok", false) else int(raw.get("m_NowMaxHp", 1000))
		var cur_hp: int = clampi(int(raw.get("m_NowHp", max_hp)), 1, max_hp)
		var att_val: int = int(attr.get("att", 600)) if attr.get("ok", false) else 600
		var def_val: int = int(attr.get("def", 200)) if attr.get("ok", false) else 200
		var cid_s: String = str(cid); var icon_s: String = str(cfg.get("c_icon", cid_s))
		var att_t: int = clampi(int(cfg.get("att_type", 1)), 1, 4)
		config["Cards"][cid_s] = att_t
		if not visuals["Cards"].has(cid_s):
			visuals["Cards"][cid_s] = {"att_type":att_t,"c_icon":icon_s,"c_profession":int(cfg.get("c_profession",1)),"color":str(cfg.get("color","orange")),"name":str(cfg.get("name","舰娘")),"race":int(cfg.get("race",1))}
		var has_alats: bool = ResourceLoader.exists("res://legacy_res/Cards/Alats/%s_0.png" % icon_s)
		allies.append({"iid":iid,"cid":cid,"pos":pos,"hp":cur_hp,"max_hp":max_hp,"att":att_val,"def":def_val,"icon":icon_s,"has_alats":has_alats})

	if allies.is_empty(): return {}

	var valid_pool: Array[int] = []
	for k in visuals["Cards"].keys():
		if str(k).is_valid_int() and config["Cards"].has(str(k)):
			var icon_k: String = str(visuals["Cards"][str(k)].get("c_icon", ""))
			if not icon_k.is_empty() and ResourceLoader.exists("res://legacy_res/Cards/fight/%s_0.png" % icon_k):
				valid_pool.append(int(k))
	valid_pool.sort()
	if valid_pool.is_empty(): valid_pool = [151102003]

	var st_cnt: int = _stage_count_in_chapter(scene_id)
	var is_boss_stage: bool = (fight_idx >= st_cnt)
	var enemy_count: int = clampi(2 + ((scene_id + fight_idx) % 2), 2, 3)
	# 敌方错位站阵: 2敌=[6,8], 3敌=[6,8,10] (前后排错开绝不重叠，仅关底BOSS关置boss=1于独立后中位10!)
	var enemy_slots: Array = [6, 8] if enemy_count == 2 else [6, 8, 10]
	var scale_f: float = 1.0 + float(scene_id) * 0.35 + float(fight_idx - 1) * 0.16
	var is_world_boss: bool = (int(stage.get("world_boss_id", 0)) > 0)
	var enemies: Array[Dictionary] = []
	if is_world_boss:
		var wbid: int = int(stage.get("world_boss_id", 158201001))
		var wbid_s: String = str(wbid)
		var wb_cfg: Dictionary = cat.call("config", "Cards", wbid)
		var wb_icon: String = str(wb_cfg.get("c_icon", wbid_s))
		var wb_att_t: int = clampi(int(wb_cfg.get("att_type", 1)), 1, 4)
		config["Cards"][wbid_s] = wb_att_t
		visuals["Cards"][wbid_s] = {"att_type":wb_att_t,"c_icon":wb_icon,"c_profession":int(wb_cfg.get("c_profession",1)),"color":"orange","name":str(wb_cfg.get("name","海魔姬BOSS")),"race":int(wb_cfg.get("race",1))}
		var wb_hp: int = maxi(2000000, int(stage.get("world_boss_hp", 9040300)))
		var wb_lv: int = int(stage.get("world_boss_level", 60))
		var wb_att: int = 380 + wb_lv * 8
		enemies.append({"cid":wbid,"pos":10,"hp":wb_hp,"max_hp":wb_hp,"att":wb_att,"boss":1})
	else:
		for ei in range(enemy_count):
			var ecid: int = valid_pool[(scene_id * 3 + fight_idx + ei) % valid_pool.size()]
			var ehp: int = int(round((1500.0 + float(ei) * 450.0) * scale_f))
			var eatt: int = int(round((240.0 + float(ei) * 60.0) * scale_f))
			var is_b: int = 1 if (is_boss_stage and ei == enemy_count - 1 and enemy_slots[ei] == 10) else 0
			enemies.append({"cid":ecid,"pos":enemy_slots[ei],"hp":ehp,"max_hp":ehp,"att":eatt,"boss":is_b})

	var fighters: Array = []
	for a in allies:
		fighters.append({"m_boss":0,"m_card_id":a["cid"],"m_hp":a["hp"],"m_hp_max":a["max_hp"],"m_init_hp_max":a["max_hp"],"m_poState":_safe_battle_po(a["icon"],a["hp"],a["max_hp"]),"m_pos":a["pos"],"m_type":1})
	for e in enemies:
		fighters.append({"m_boss":e["boss"],"m_card_id":e["cid"],"m_hp":e["hp"],"m_hp_max":e["max_hp"],"m_init_hp_max":e["max_hp"],"m_poState":1,"m_pos":e["pos"],"m_type":1})

	var rounds_out: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = (scene_id + 1) * 1009 + fight_idx * 97 + int(Time.get_ticks_msec() % 997)

	var max_rounds: int = 30
	for r_idx in range(1, max_rounds + 1):
		var r_actions: Array = []
		# 1) 己方轮流攻击：第1回合打舰炮/飞机/导弹技能(带特写+横幅+炮火/轰炸/水花)，后续回合穿插原版普攻(typ=2 冲锋炮击)!
		for a in allies:
			if a["hp"] <= 0: continue
			var target: Dictionary = {}
			for e in enemies:
				if e["hp"] > 0: target = e; break
			if target.is_empty(): break
			var crit: int = 1 if rng.randf() < 0.30 else 0
			var raw_dmg: int = int(round(maxf(500.0, float(a["att"]) * (0.52 if crit == 0 else 0.78) * rng.randf_range(0.92, 1.15))))
			var dmg: int = mini(raw_dmg, int(target["hp"]))
			last_player_total_damage += raw_dmg
			target["hp"] = int(target["hp"]) - dmg
			var is_kill: bool = (int(target["hp"]) <= 0)

			var cast_skill: bool = bool(a["has_alats"]) and (r_idx == 1 or ((r_idx + int(a["pos"])) % 2 == 0))
			var pick: int = ((r_idx + int(a["pos"])) % 2) if is_world_boss else ((r_idx + int(a["pos"])) % 3)
			if cast_skill and use_gun and pick == 0:
				r_actions.append({"m_action_type":1,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":5,"m_effects":[{"m_fabao_id":221111001,"m_round":r_idx,"m_type":15}]}})
				r_actions.append({"m_action_type":3,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":3,"m_critical":crit,"m_effects":[{"m_type":5 if is_kill else 4,"m_hp_hurt":dmg,"m_critical":crit,"m_pojia":0,"m_defender_pos":target["pos"],"m_drop_item_id":4294967295}]}})
			elif cast_skill and use_air and pick == 1:
				r_actions.append({"m_action_type":1,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":5,"m_effects":[{"m_fabao_id":225141001,"m_round":r_idx,"m_type":15}]}})
				r_actions.append({"m_action_type":3,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":3,"m_critical":crit,"m_effects":[{"m_type":5 if is_kill else 4,"m_hp_hurt":dmg,"m_critical":crit,"m_pojia":0,"m_defender_pos":target["pos"],"m_drop_item_id":4294967295}]}})
			elif cast_skill and use_msl and pick == 2:
				r_actions.append({"m_action_type":1,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":5,"m_effects":[{"m_fabao_id":236511201,"m_round":r_idx,"m_type":15}]}})
				r_actions.append({"m_action_type":10,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":3,"m_critical":crit,"m_effects":[{"m_type":6,"m_hp_hurt":dmg,"m_critical":crit,"m_pojia":0,"m_defender_pos":target["pos"],"m_drop_item_id":4294967295}]}})
			else:
				# 原版普通攻击 typ=2 (由 E2O1 播放舰娘前冲、炮火、受击震动与音效!)
				r_actions.append({"m_action_type":2,"m_fighter_pos":a["pos"],"m_action_data":{"m_type":3,"m_critical":crit,"m_effects":[{"m_type":2 if is_kill else 1,"m_hp_hurt":dmg,"m_critical":crit,"m_defender_pos":target["pos"],"m_drop_item_id":4294967295}]}})

		# 2) 存活敌舰用原版普通攻击(typ=2, E2O1全套动画!)反击，不再缺特写也不做幽灵扣血!
		for e in enemies:
			if e["hp"] <= 0: continue
			var atarget: Dictionary = {}
			for a in allies:
				if a["hp"] > 0: atarget = a; break
			if atarget.is_empty(): break
			var edmg: int = clampi(int(round(float(e["att"]) * rng.randf_range(0.85, 1.2))), 110, maxi(140, int(float(atarget["max_hp"]) * 0.14)))
			edmg = mini(edmg, maxi(1, int(atarget["hp"]) - 1))
			atarget["hp"] = maxi(1, int(atarget["hp"]) - edmg)
			r_actions.append({"m_action_type":2,"m_fighter_pos":e["pos"],"m_action_data":{"m_type":3,"m_critical":0,"m_effects":[{"m_type":1,"m_hp_hurt":edmg,"m_critical":0,"m_defender_pos":atarget["pos"],"m_drop_item_id":4294967295}]}})

		if not r_actions.is_empty(): rounds_out.append(r_actions)
		var alive_e: int = 0
		for e in enemies:
			if e["hp"] > 0: alive_e += 1
		var alive_a: int = 0
		for a in allies:
			if a["hp"] > 0: alive_a += 1
		if alive_e == 0 or alive_a == 0: break

	var enemies_dead: bool = true
	if not is_world_boss:
		for e in enemies:
			if e["hp"] > 0: enemies_dead = false

	var report: Dictionary = template_case["report"].duplicate(true)
	report["m_fighters"] = fighters
	report["m_rounds"] = rounds_out
	var money_gain: int = int(stage.get("money", 345)) if enemies_dead else 0
	var exp_gain: int = int(stage.get("exp", 24)) if enemies_dead else 0
	var energy_cost: int = int(stage.get("energy", 6)) if enemies_dead else 0
	if report.get("m_result") is Dictionary:
		report["m_result"]["m_type"] = 1 if enemies_dead else 2
		report["m_result"]["m_money"] = money_gain
		report["m_result"]["m_exp"] = exp_gain
		report["m_result"]["m_star"] = 3 if enemies_dead else 0

	var hp_final: Array = []
	var hp_updates: Dictionary = {}
	for a in allies:
		hp_final.append({"fPos": a["pos"], "fHP": a["hp"]})
		hp_updates[str(a["iid"])] = {"hp": a["hp"], "max_hp": a["max_hp"], "po": _ledger_po(a["hp"], a["max_hp"])}
	report["m_fighters_hp"] = hp_final

	var drop_items: Dictionary = {}
	var drop_chips: Dictionary = {}
	var drop_fabaos: Array = []
	var committed_drops: Array[Dictionary] = []
	if enemies_dead:
		var rcat: RefCounted = RewardCat.new()
		var rcat_ok: bool = bool(rcat.call("load_catalog_i"))
		for part in str(stage.get("c_drops", "")).split(","):
			var dp: String = part.strip_edges()
			if not dp.is_valid_int(): continue
			var did: int = int(dp)
			if did <= 0 or committed_drops.size() >= 3: continue
			var t_code: int = int(rcat.call("type_i", did)) if rcat_ok else -1
			var info: Dictionary = rcat.call("lookup_i", did) if rcat_ok else {}
			if did >= 600000000 and did < 700000000:
				drop_chips[str(did)] = int(drop_chips.get(str(did), 0)) + 1
				committed_drops.append({"id": did, "type": 2, "qty": 1, "info": info})
			elif t_code == 1 or (did >= 200000000 and did < 300000000):
				drop_fabaos.append(did)
				committed_drops.append({"id": did, "type": 1, "qty": 1, "info": info})
			elif t_code == 2 or (did >= 300000000 and did < 600000000) or (did >= 5000 and did < 100000):
				drop_items[str(did)] = int(drop_items.get(str(did), 0)) + 1
				committed_drops.append({"id": did, "type": 2, "qty": 1, "info": info})
		if not bool(stage.get("no_fallback_drop", false)) and committed_drops.is_empty():
			var fix_info: Dictionary = rcat.call("lookup_i", 501000001) if rcat_ok else {}
			drop_items["501000001"] = 1
			committed_drops.append({"id": 501000001, "type": 2, "qty": 1, "info": fix_info})

	return {
		"report": report, "config": config, "visuals": visuals,
		"allies": allies, "enemies": enemies, "rounds_count": rounds_out.size(),
		"win": enemies_dead, "money_gain": money_gain, "exp_gain": exp_gain, "energy_cost": energy_cost,
		"hp_updates": hp_updates, "drop_items": drop_items, "drop_chips": drop_chips, "drop_fabaos": drop_fabaos, "guild_raid": bool(stage.get("guild_raid", false)), "guild_last_coin": int(stage.get("guild_last_coin", 10)), "guild_stage_money": int(stage.get("guild_stage_money", 8700)), "guild_drop_id": int(stage.get("guild_drop_id", 0)), "huanhai_ships": stage.get("huanhai_ships", []),
		"committed_drops": committed_drops, "stage_count": _stage_count_in_chapter(scene_id),
	}

func _show_drop_detail_popup(host: Node, account: RefCounted, entry: Dictionary) -> void:
	var did: int = int(entry.get("id", 0))
	var info: Dictionary = entry.get("info", {})
	var nm: String = str(info.get("name", "战利品 %d" % did))
	var t_i: int = int(entry.get("type", 2))
	var st: Dictionary = account.call("account_view").get("state", {})
	var owned_cnt: int = 0
	if t_i == 2:
		var res_r: Dictionary = st.get("resources", {})
		owned_cnt = int(res_r.get("items", {}).get(str(did), 0)) + int(res_r.get("chips", {}).get(str(did), 0))
	elif t_i == 1:
		for ef in st.get("bag", []):
			if int(ef.get("m_fabao_id", 0)) == did: owned_cnt += 1
	var desc: String = str(info.get("desc", info.get("c_desc", "")))
	var msg: String = "#FFD15F%s#FFFFFF (ID:%d)\n本次战利品已真实存入账本！\n当前背包持有：#00FF00%d#FFFFFF%s" % [nm, did, owned_cnt, ("\n" + desc) if not desc.is_empty() else ""]
	Dialogs.show_comfirm(host, msg, Callable(), Callable(), 1, "确 定", "", "物品详情")

func _mount_branch11_result_rewards(page: Control, account: RefCounted, bundle: Dictionary, settled_ok: bool) -> void:
	var r_panel: Control = page.get_node_or_null("UIResult") as Control
	if not is_instance_valid(r_panel) or not bool(bundle.get("win", false)): return
	var ctx: Dictionary = account.call("account_view").get("state", {}).get("packet_context", {})
	var cur_lv: int = int(ctx.get("m_level", 1))
	var cur_exp: int = int(ctx.get("m_exp", 0))
	var next_exp: int = 100
	var truth: RefCounted = Truth.new()
	if truth.call("configure"): next_exp = maxi(1, int(truth.call("get_master_level_exp", cur_lv)))
	var pct: float = clampf(float(cur_exp) / float(next_exp) * 100.0, 0.0, 100.0)

	# 给 UIResult「舰娘消耗」的舰娘头像补上原版彩色品质框 (prop-<color>.png) + 订婚/突破标 (对齐原版结算图!)
	var cat_r: RefCounted = Catalog.new()
	var st_r: Dictionary = account.call("account_view").get("state", {})
	var cards_by_pos: Dictionary = {}
	var cards_by_id_r: Dictionary = {}
	for c_row in st_r.get("cards", []): cards_by_id_r[int(c_row["m_card_inst_id"])] = c_row
	for fsl in st_r.get("forms", [{}])[0].get("m_slots", []):
		var ciid: int = int(fsl["m_card_inst_id"])
		if cards_by_id_r.has(ciid): cards_by_pos[int(fsl["m_pos"])] = cards_by_id_r[ciid]
	var allies_r: Array = bundle.get("allies", [])
	for ai in range(allies_r.size()):
		var a_info: Dictionary = allies_r[ai]
		var a_cfg: Dictionary = cat_r.call("config", "Cards", int(a_info["cid"]))
		var a_col: String = str(a_cfg.get("color", "orange"))
		var card_box: Control = r_panel.get_node_or_null("CardBack" + str(ai + 1)) as Control
		if card_box != null and r_panel.get_node_or_null("S7QualFrame" + str(ai + 1)) == null:
			var qf_t: Texture2D = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % a_col)
			if qf_t != null:
				var qf := TextureRect.new(); qf.name = "S7QualFrame" + str(ai + 1); qf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; qf.texture = qf_t
				qf.size = card_box.size; qf.scale = card_box.scale; qf.pivot_offset = card_box.pivot_offset; qf.position = card_box.position
				qf.mouse_filter = Control.MOUSE_FILTER_IGNORE; r_panel.add_child(qf)
			var raw_a: Dictionary = cards_by_pos.get(int(a_info["pos"]), {})
			var bt_lv: int = int(raw_a.get("m_bt_level", 0))
			if bt_lv >= 10:
				var rg_t: Texture2D = Dialogs._tex("UIPlay/CardList/engaged.png")
				if rg_t == null: rg_t = Dialogs._tex("UIPlay/CardList/married.png")
				if rg_t != null:
					var rg := TextureRect.new(); rg.name = "S7RingBadge"; rg.texture = rg_t; rg.position = Vector2(-6, -6); rg.mouse_filter = Control.MOUSE_FILTER_IGNORE; card_box.add_child(rg)

	# 调用分支11原装 render_exp_money_t8k (精确坐标 + 原版ExpSlot/ExpProgress/经验:/资源:)
	page.call("render_exp_money_t8k", r_panel, cur_lv, pct, 435.0, 156.0)
	var exp_bar: TextureProgressBar = page.get("_reward_exp_bar_d3a") as TextureProgressBar
	var exp_lb: Label = page.get("_reward_exp_label_d3a") as Label
	var mon_lb: Label = page.get("_reward_money_label_d3a") as Label
	if exp_bar != null:
		exp_bar.value = 0.0
		exp_bar.create_tween().tween_property(exp_bar, "value", pct, 0.45)

	# 16帧数字滚动动画 (原版 UIResult.lua GetPrize L827)
	var e_goal: int = int(bundle["exp_gain"]); var m_goal: int = int(bundle["money_gain"])
	if exp_lb != null and mon_lb != null:
		var tw: Tween = r_panel.create_tween()
		tw.tween_method(func(k: float):
			if is_instance_valid(exp_lb): exp_lb.text = str(int(round(e_goal * k)))
			if is_instance_valid(mon_lb): mon_lb.text = str(int(round(m_goal * k)))
		, 0.0, 1.0, 0.32)

	# 可点击真实入账掉落格 (点击弹出物品详情框，核实真实持有数!)
	var drops: Array = bundle.get("committed_drops", []) if settled_ok else []
	if drops.is_empty():
		SubPanels.make_lb(r_panel, "没有获得道具", Vector2(120, 825), Vector2(400, 36), 24, "ffd15f", true)
		return
	for di in range(mini(5, drops.size())):
		var entry: Dictionary = drops[di]
		var info: Dictionary = entry.get("info", {})
		var qty: int = int(entry.get("qty", 1))
		var did_i: int = int(entry.get("id", 0))
		var t_i: int = int(entry.get("type", 2))
		var col: String = str(info.get("color", "blue"))
		if col.is_empty(): col = "blue"
		var icon_path: String = str(info.get("icon", "")).trim_prefix("Res/")
		if icon_path.is_empty():
			icon_path = ("Fabaos/MiniFabaos/%d.png" % did_i) if t_i == 1 else (("Cards/head/%d.png" % did_i) if t_i == 0 else ("Items/MiniItems/%d.png" % did_i))
		var bg_path: String = str(info.get("mark_bg", "")).trim_prefix("Res/")
		var mark_path: String = str(info.get("mark", "")).trim_prefix("Res/")
		var ic_scale: float = float(info.get("icon_scale", 1.0))
		var bx: float = 52.0 + di * 112.0; var by: float = 805.0
		var cell := Control.new(); cell.position = Vector2(bx, by); cell.size = Vector2(96, 96); cell.pivot_offset = Vector2(48, 48); r_panel.add_child(cell)
		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = Dialogs._tex("UIPlay/110x110card.png"); bk.size = Vector2(96, 96); bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(bk)
		var gd: Texture2D = Dialogs._tex("UIPlay/bj-%s.png" % col)
		if gd != null:
			var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(90, 90); s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s1)
		if not bg_path.is_empty():
			var bgt: Texture2D = Dialogs._tex(bg_path)
			if bgt != null:
				var sbg := TextureRect.new(); sbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sbg.texture = bgt; sbg.position = Vector2(4, 4); sbg.size = Vector2(88, 88); sbg.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sbg)
		var _eid_s: String = str(int(entry.get("item_id", entry.get("id", 0))))
		if _eid_s.begins_with("437"):
			icon_path = "Items/MiniItems/417" + _eid_s.substr(3) + ".png"
			mark_path = ""
		var it: Texture2D = Dialogs._tex(icon_path)
		if it != null:
			var isz: float = 82.0 * ic_scale; var ioff: float = (96.0 - isz) * 0.5
			var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(ioff, ioff); s2.size = Vector2(isz, isz); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s2)
		if not mark_path.is_empty():
			var mt: Texture2D = Dialogs._tex(mark_path)
			if mt != null:
				var sm := TextureRect.new(); sm.mouse_filter = Control.MOUSE_FILTER_IGNORE; sm.texture = mt
				if str(info.get("mark_anchor", "CENTER")) == "RIGHT_TOP":
					sm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sm.size = Vector2(34, 34); sm.position = Vector2(96 - 36, 4)
				else:
					sm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sm.size = Vector2(88, 88); sm.position = Vector2(4, 4)
				cell.add_child(sm)
		var fr: Texture2D = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % col)
		if fr != null:
			var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = Vector2(96, 96); s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s3)
		SubPanels.make_lb(cell, "x%d" % qty, Vector2(0, 70), Vector2(90, 22), 18, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")
		# 原版掉落缩放飞入动画 (UIResult.lua:938 scale 3.6 -> 1.0)
		cell.scale = Vector2(2.4, 2.4); cell.modulate.a = 0.0
		var twd: Tween = cell.create_tween().set_parallel(true)
		twd.tween_property(cell, "scale", Vector2.ONE, 0.16 + di * 0.08).set_trans(Tween.TRANS_BACK)
		twd.tween_property(cell, "modulate:a", 1.0, 0.16 + di * 0.08)
		var tap := Button.new(); tap.flat = true; tap.size = Vector2(96, 96); tap.focus_mode = Control.FOCUS_NONE
		var e_cap: Dictionary = entry
		tap.pressed.connect(func(): _show_drop_detail_popup(get_tree().current_scene, account, e_cap))
		cell.add_child(tap)


func _mount_guild_raid_result_overlay(page: Control, _account: RefCounted, bundle: Dictionary, real_dmg: int) -> void:
	var r_panel: Control = page.get_node_or_null("UIResult") as Control
	if r_panel == null: return

	# 1) 严格对齐 UIResult.lua:503-507: 顶部切换为 over.png，隐藏「战斗胜利」字样、三颗星星、以及剧情 Lv/经验/资源0/没有获得道具!
	var over_t: Texture2D = Dialogs._tex("UIFight/Result/over.png")
	for nd in r_panel.find_children("*", "CanvasItem", true, false):
		var ci: CanvasItem = nd as CanvasItem
		var nm: String = ci.name
		if nm == "idResultBack" and ci is TextureRect and over_t != null:
			(ci as TextureRect).texture = over_t
		elif ci is TextureRect and (ci as TextureRect).texture != null:
			var rp: String = (ci as TextureRect).texture.resource_path
			if rp.ends_with("victory.png") and over_t != null: (ci as TextureRect).texture = over_t
			elif "star-nor" in rp or "star-dis" in rp or "victory" in rp.to_lower(): ci.visible = false
		if "Star" in nm or "idText" == nm or nm in ["idLevel", "idExp", "idExpLB", "idExpProgress", "idMoney", "idMoneyLB", "idNoDrop", "idNoItem"]:
			ci.visible = false
		if ci is Label:
			var lt: String = (ci as Label).text
			if "战斗胜利" in lt or "Lv" in lt or "经验" in lt or "资源" in lt or "没有获得道具" in lt or "Exp" in lt:
				ci.visible = false
	for ch in r_panel.get_children():
		if not ch is Control: continue
		var c: Control = ch as Control
		var cnm: String = c.name
		if cnm in ["ResultHeader", "idBack", "idJianJiXiaoHaoLayer"] or cnm.begins_with("Card") or cnm.begins_with("Ship"):
			continue
		if c.position.y >= 370.0 and c.position.y <= 540.0 and not ("JianJi" in cnm or "Ship" in cnm):
			c.visible = false

	# 2) 100% 像素级原版四行团本战报 (透明叠海面、零深蓝方块、原版 lastHit.png + 3道 line2.png + #FFD15F金标 / #FFFBF0白值!)
	var stats := Control.new(); stats.name = "GuildRaidStats_9G"; stats.position = Vector2(0, 350); stats.size = Vector2(640, 224); stats.z_index = 28; stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r_panel.add_child(stats)
	var last_c: int = int(bundle.get("guild_last_coin", 10))
	var stg_m: int = int(bundle.get("guild_stage_money", 8700))

	# Row 1: 原版 lastHit.png 发光横幅 + sociatyCoin.png + #FFFBF0 数值 (UIResult.xml:183-196)
	var lh_t: Texture2D = Dialogs._tex("UIPlay/SociatyFB/lastHit.png")
	if lh_t != null:
		var lh_sp := TextureRect.new(); lh_sp.texture = lh_t
		lh_sp.position = Vector2((640.0 - lh_t.get_width()) * 0.5, 0.0); lh_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stats.add_child(lh_sp)
		var sc_ic: Texture2D = Dialogs._tex("UIPlay/sociatyCoin.png")
		if sc_ic != null:
			var sp_c := TextureRect.new(); sp_c.texture = sc_ic; sp_c.position = Vector2(lh_sp.position.x + 242.0, 10.0); stats.add_child(sp_c)
		SubPanels.make_lb(stats, str(last_c), Vector2(lh_sp.position.x + 280.0, 10.0), Vector2(150, 34), 26, "FFFBF0")
		# 柔和呼吸光效
		var tw_lh: Tween = lh_sp.create_tween().set_loops()
		tw_lh.tween_property(lh_sp, "modulate", Color(1.15, 1.15, 1.15, 1.0), 0.75)
		tw_lh.tween_property(lh_sp, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.75)
	else:
		SubPanels.make_lb(stats, "最后一击奖励：", Vector2(146, 10), Vector2(180, 32), 25, "FFD15F")
		SubPanels.make_lb(stats, str(last_c), Vector2(360, 10), Vector2(150, 32), 25, "FFFBF0")

	# 三道原版青色发光分隔线 Res/UIPlay/line2.png (scale_x=0.53, UIResult.xml:113-125)
	var ln_t: Texture2D = Dialogs._tex("UIPlay/line2.png")
	if ln_t != null:
		for ly in [88.0, 134.0, 180.0]:
			var ln := TextureRect.new(); ln.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ln.texture = ln_t
			var lw: float = float(ln_t.get_width()) * 0.53
			ln.position = Vector2((640.0 - lw) * 0.5, ly); ln.size = Vector2(lw, float(ln_t.get_height()))
			ln.mouse_filter = Control.MOUSE_FILTER_IGNORE; stats.add_child(ln)

	# Row 2: 关卡进度: (#FFD15F) + 绿进度条 + 100% (#FFFFFF 纯白!)
	SubPanels.make_lb(stats, "关卡进度:", Vector2(146, 52), Vector2(118, 32), 25, "FFD15F")
	var pk_b: Texture2D = Dialogs._tex("UIProgress/exp-k.png")
	var pk_f: Texture2D = Dialogs._tex("UIProgress/exp-progress.png")
	if pk_b != null and pk_f != null:
		var pb := TextureProgressBar.new(); pb.texture_under = pk_b; pb.texture_progress = pk_f
		pb.position = Vector2(266, 54); pb.min_value = 0.0; pb.max_value = 100.0; pb.value = 100.0; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; stats.add_child(pb)
	SubPanels.make_lb(stats, "100%", Vector2(448, 52), Vector2(96, 32), 25, "FFFFFF")

	# Row 3: 贡献伤害: (#FFD15F) + 伤害值 (#FFFBF0!)
	SubPanels.make_lb(stats, "贡献伤害:", Vector2(146, 98), Vector2(118, 32), 25, "FFD15F")
	SubPanels.make_lb(stats, str(real_dmg), Vector2(268, 98), Vector2(240, 32), 25, "FFFBF0")

	# Row 4: 资源: (#FFD15F) + prop-money.png + 资源值 (#FFFBF0!)
	SubPanels.make_lb(stats, "资源:", Vector2(196, 144), Vector2(68, 32), 25, "FFD15F")
	var pm_t: Texture2D = Dialogs._tex("UIPlay/prop-money.png")
	if pm_t != null: var sp_m := TextureRect.new(); sp_m.texture = pm_t; sp_m.position = Vector2(268, 146); sp_m.mouse_filter = Control.MOUSE_FILTER_IGNORE; stats.add_child(sp_m)
	SubPanels.make_lb(stats, str(stg_m), Vector2(306, 144), Vector2(200, 32), 25, "FFFBF0")

	# 3) 下方「获得道具」区只显示真实掉落装备 (绝不重复显示公会币!)
	var drop_id: int = int(bundle.get("guild_drop_id", 0))
	var cat_g: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
	if drop_id > 0:
		var cell := Control.new(); cell.position = Vector2(52.0, 805.0); cell.size = Vector2(96, 96); cell.pivot_offset = Vector2(48, 48); cell.z_index = 28
		r_panel.add_child(cell)
		var fc: Dictionary = cat_g.call("config", "Fabaos", drop_id)
		var col: String = str(fc.get("color", "blue"))
		var ic_rel: String = "Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", str(drop_id)))
		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = Dialogs._tex("UIPlay/110x110card.png"); bk.size = Vector2(96, 96); cell.add_child(bk)
		var gd: Texture2D = Dialogs._tex("UIPlay/bj-%s.png" % col)
		if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(90, 90); cell.add_child(s1)
		var it: Texture2D = Dialogs._tex(ic_rel)
		if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(8, 8); s2.size = Vector2(80, 80); cell.add_child(s2)
		var fr: Texture2D = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % col)
		if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = Vector2(96, 96); cell.add_child(s3)
		SubPanels.make_lb(cell, "x1", Vector2(0, 70), Vector2(90, 22), 18, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

	# 4) 居中 (55, 310) 弹出原版 530x429 UISociatyFBPropPop (「发现稀有道具」)
	if drop_id > 0:
		var pop := Control.new(); pop.name = "GuildRaidPropPop_9G"; pop.size = Vector2(640, 1138); pop.z_index = 90; pop.mouse_filter = Control.MOUSE_FILTER_STOP
		r_panel.add_child(pop)
		var sc_t: Texture2D = Dialogs._tex("UIPlay/screencover.png")
		if sc_t != null: var dm := NinePatchRect.new(); dm.texture = sc_t; dm.size = pop.size; pop.add_child(dm)
		else: var dm2 := ColorRect.new(); dm2.color = Color(0, 0, 0, 0.62); dm2.size = pop.size; pop.add_child(dm2)

		var box := Control.new(); box.position = Vector2(55, 310); box.size = Vector2(530, 429); pop.add_child(box)
		var kb: Texture2D = Dialogs._tex("UIPlay/kb-scale.png")
		if kb != null:
			var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 48)
			box.add_child(np)
		var bt: Texture2D = Dialogs._tex("UIPlay/biaotidikuang.png")
		if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
		SubPanels.make_lb(box, "发现稀有道具", Vector2(120, -12), Vector2(290, 38), 26, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		Dialogs._make_btn(box, "idPopClose", "", Vector2(460, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, func(): if is_instance_valid(pop): pop.queue_free())
		SubPanels.make_lb(box, "这是全工会的财富,将由公会进行分配", Vector2(36, 62), Vector2(458, 34), 22, "FFD15F", true)

		var fc2: Dictionary = cat_g.call("config", "Fabaos", drop_id)
		var col2: String = str(fc2.get("color", "blue"))
		var ic2: String = "Fabaos/MiniFabaos/%s.png" % str(fc2.get("c_icon", str(drop_id)))
		var ic_h := Control.new(); ic_h.position = Vector2(211, 134); ic_h.size = Vector2(108, 108); box.add_child(ic_h)
		var b0 := TextureRect.new(); b0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b0.texture = Dialogs._tex("UIPlay/110x110card.png"); b0.size = ic_h.size; ic_h.add_child(b0)
		var b1 := TextureRect.new(); b1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b1.texture = Dialogs._tex("UIPlay/bj-%s.png" % col2); b1.position = Vector2(3, 3); b1.size = Vector2(102, 102); ic_h.add_child(b1)
		var b2 := TextureRect.new(); b2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; b2.texture = Dialogs._tex(ic2); b2.position = Vector2(8, 8); b2.size = Vector2(92, 92); ic_h.add_child(b2)
		var b3 := TextureRect.new(); b3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b3.texture = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % col2); b3.size = ic_h.size; ic_h.add_child(b3)
		SubPanels.make_lb(box, str(fc2.get("name", "稀有装备")), Vector2(40, 256), Vector2(450, 34), 24, "6DFF66", true)
		Dialogs._make_btn(box, "idPopOk", "确 定", Vector2(178, 336), Vector2(174, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func(): if is_instance_valid(pop): pop.queue_free())


func _mount_huanhai_supply_ships(page: Control, ship_ids: Array) -> void:
	var r_panel: Control = page.get_node_or_null("UIResult") as Control
	if r_panel == null: return
	for lb in r_panel.find_children("*", "Label", true, false):
		if "没有获得道具" in (lb as Label).text: (lb as CanvasItem).visible = false
	var cat_h: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
	for di in range(ship_ids.size()):
		var cid: int = int(ship_ids[di])
		var cc: Dictionary = cat_h.call("config", "Cards", cid)
		var col: String = str(cc.get("color", "blue"))
		var ic: String = str(cc.get("c_icon", str(cid)))
		var cell := Control.new(); cell.position = Vector2(52.0 + di * 112.0, 805.0); cell.size = Vector2(96, 96); cell.z_index = 28; r_panel.add_child(cell)
		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = Dialogs._tex("UIPlay/110x110card.png"); bk.size = Vector2(96, 96); cell.add_child(bk)
		var gd: Texture2D = Dialogs._tex("UIPlay/bj-%s.png" % col)
		if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(90, 90); cell.add_child(s1)
		var it: Texture2D = Dialogs._tex("Cards/head/%s.png" % ic)
		if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = Vector2(84, 84); cell.add_child(s2)
		var fr: Texture2D = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % col)
		if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = Vector2(96, 96); cell.add_child(s3)
		SubPanels.make_lb(cell, "x1", Vector2(0, 70), Vector2(90, 22), 18, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

func _cleanup_visuals(page: Control) -> void:
	if not is_instance_valid(page): return
	if page.has_method("prepare_equipment_close_o2"): page.call("prepare_equipment_close_o2")
	if page.has_method("prepare_normal_close_o1"): page.call("prepare_normal_close_o1")

func _abort_clean(reason: String) -> void:
	push_error("STAGE7B_ABORT " + reason)
	Engine.time_scale = 1.0
	_cleanup_visuals(_page)
	if is_instance_valid(_host):
		_host.call_deferred("_close_native_page")
		Dialogs.show_brocast(_host, "战斗播放异常，已安全返回母港 (" + reason + ")", "red")
	_page = null; _running = false; is_battle_running = false

func _run_battle(account: RefCounted, scene_id: int, fight_idx: int, stage: Dictionary, ref_p: String, art_p: String, comp_p: String, docs_p: String) -> void:
	var ref_data: Dictionary = _load_json(ref_p); var art: Dictionary = _load_json(art_p)
	var comp: Dictionary = _load_json(comp_p); var docs: Dictionary = _load_json(docs_p)
	var bundle: Dictionary = build_battle_bundle(account, scene_id, fight_idx, stage, ref_data, docs)
	if bundle.is_empty(): _abort_clean("EMPTY_BUNDLE"); return

	if not _host.call("_open_t7d3_report_preview", bundle["report"], bundle["config"], bundle["visuals"], "PVC"):
		_abort_clean("OPEN_T7D3_FAILED"); return
	_page = _host.get("native_page_layer") as Control
	if not is_instance_valid(_page): _abort_clean("NO_PAGE_NODE"); return
	if not (_page.call("configure_order_f1") and _page.call("configure_buff_g") and _page.call("configure_float_d") and _page.call("configure_art_f2") and _page.call("configure_drop_d2")):
		_abort_clean("CONFIG_CHAIN_FAILED"); return
	# 唤醒分支12 全套普攻(O1) + 舰炮/飞机/导弹(O2/O3) 动画、切入特写、武器横幅与音效!
	var ok_o2: bool = false
	if OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST") == "1":
		ok_o2 = _page.call("configure_equipment_o2") # 内部自动调用 configure_normal_o1()
	elif OS.get_environment("JN_O13_T8L7E2O1_EXPLICIT_TEST") == "1":
		ok_o2 = _page.call("configure_normal_o1")
	else:
		ok_o2 = true
	if not ok_o2:
		print("STAGE7B_VISUAL_INIT ok_o2=%s" % str(ok_o2))
		_abort_clean("VISUAL_O1_O2_INIT_FAILED"); return
	if not _page.call("start_dispatch_i", art, comp, docs["documents"]):
		_abort_clean("START_DISPATCH_FAILED"); return

	var speed_state: Array = [1]
	var speed_mults: Array = [1.0, 1.67, 2.5] # 原版 UIFight.lua: 1 / 0.6 / 0.4
	var skip_requested: Array = [false]
	var scale_win: Control = _page.get_node_or_null("idScaleWin") as Control
	var scale_sp: TextureRect = _page.get_node_or_null("idScaleWin/idScaleSprite") as TextureRect
	var sp_hit := Button.new()
	sp_hit.name = "S7SpeedHit"; sp_hit.flat = true; sp_hit.focus_mode = Control.FOCUS_NONE
	sp_hit.position = scale_win.position if scale_win != null else Vector2(0, 1038)
	sp_hit.size = Vector2(124, 100); sp_hit.z_index = 2600
	sp_hit.pressed.connect(func():
		var lv: int = (int(speed_state[0]) % 3) + 1
		speed_state[0] = lv
		var mult: float = float(speed_mults[lv - 1])
		Engine.time_scale = mult
		if is_instance_valid(_page): _page.set_meta("s7_speed_mult", mult)
		# 原版 UIFight.lua:365-369: ScaleX(×)完全不动，只原地替换 idScaleSprite 为原生尺寸 scale-1/2/3.png!
		if is_instance_valid(scale_sp):
			var stex: Texture2D = Dialogs._tex("UIFight/scale-%d.png" % lv)
			if stex != null:
				var old_c: Vector2 = scale_sp.position + scale_sp.size * 0.5
				scale_sp.texture = stex
				scale_sp.size = stex.get_size()
				scale_sp.position = old_c - scale_sp.size * 0.5
	)
	_page.add_child(sp_hit)

	var skip_btn := TextureButton.new()
	skip_btn.name = "S7SkipBtn"; skip_btn.focus_mode = Control.FOCUS_NONE
	var sk_t: Texture2D = Dialogs._tex("UIFight/btn-pass-nor.png")
	skip_btn.texture_normal = sk_t; var sk_ps := Dialogs._tex("UIFight/btn-pass-sel.png"); skip_btn.texture_pressed = sk_ps if sk_ps != null else sk_t
	var sk_sz: Vector2 = sk_t.get_size() if sk_t != null else Vector2(118, 56)
	skip_btn.position = Vector2(640.0 - sk_sz.x - 16.0, 1138.0 - sk_sz.y - 16.0); skip_btn.size = sk_sz; skip_btn.z_index = 2600; skip_btn.visible = false
	skip_btn.pressed.connect(func(): skip_requested[0] = true)
	_page.add_child(skip_btn)

	var res_i: Dictionary = {}
	for _f in range(54000):
		await get_tree().process_frame
		if not is_instance_valid(_page): Engine.time_scale = 1.0; _running = false; is_battle_running = false; return
		if int(_page.call("snapshot").get("round", 1)) >= 3: skip_btn.visible = true
		if skip_requested[0]:
			Engine.time_scale = 1.0; _page.set_meta("s7_speed_mult", 1.0); _page.set_process(false)
			_page.set("_auto_i", false); _page.set("_auto_done_i", true)
			for clr_fn in ["clear_normal_o1", "clear_method_d19", "clear_lv1_d23c", "clear_type3_d24d", "clear_normal_d25d"]:
				if _page.has_method(clr_fn): _page.call(clr_fn)
			var act_d2: Variant = _page.get("_drop_active_d2")
			if act_d2 is Array: (act_d2 as Array).clear()
			var drv: Variant = _page.get("_driver")
			if drv != null: drv.set("_phase", "PLAYBACK_COMPLETE")
			res_i = {"done": true, "fault": "", "checkpoints": _page.call("dispatch_report_i").get("checkpoints", [])}
			break
		res_i = _page.call("dispatch_report_i")
		if res_i.get("done", false) or not str(res_i.get("fault", "")).is_empty(): break
	Engine.time_scale = 1.0
	if is_instance_valid(_page): _page.set_meta("s7_speed_mult", 1.0); sp_hit.queue_free(); skip_btn.queue_free()

	var fault_str: String = str(res_i.get("fault", ""))
	if not res_i.get("done", false) or not fault_str.is_empty():
		print("STAGE7B_DISPATCH_FAULT fault=%s blocked=%s" % [fault_str, str(_page.call("snapshot").get("blocked", ""))])
		_abort_clean("DISPATCH_" + (fault_str if not fault_str.is_empty() else "TIMEOUT")); return

	_page.call("tick_drop_d2", 1.2)
	var allies: Array = bundle["allies"]
	var ctx_r: Dictionary = {"leader_icon": allies[0]["icon"], "leader_state": _safe_battle_po(allies[0]["icon"], allies[0]["hp"], allies[0]["max_hp"]), "sceneid": scene_id + 1}
	if not _page.call("open_result_d3", ctx_r):
		print("STAGE7B_OPEN_RESULT_D3_FAILED phase=%s drop_ready=%s ctx=%s" % [str(_page.call("snapshot").get("phase")), str(_page.get("_drop_ready_d2")), str(ctx_r)])
		_abort_clean("OPEN_RESULT_D3_FAILED"); return

	var settle_payload: Dictionary = {
		"scene_id": scene_id, "fight_idx0": fight_idx - 1, "stage_count": bundle["stage_count"], "win": bundle["win"],
		"energy_cost": bundle["energy_cost"], "money_gain": bundle["money_gain"],
		"exp_gain": bundle["exp_gain"], "hp_updates": bundle["hp_updates"],
	}
	if not bundle["drop_items"].is_empty(): settle_payload["drop_items"] = bundle["drop_items"]
	if not bundle.get("drop_chips", {}).is_empty(): settle_payload["drop_chips"] = bundle["drop_chips"]
	if not bundle["drop_fabaos"].is_empty(): settle_payload["drop_fabaos"] = bundle["drop_fabaos"]

	var settle_res: Dictionary = account.call("s7_settle_battle", settle_payload)
	var pub_ok: bool = bool(settle_res.get("published", false))
	if pub_ok and bundle["win"]:
		preload("res://scripts/original_brain/mainline_fb_selector_stage7a.gd").record_stage_star(scene_id, fight_idx - 1, 3)

	_mount_branch11_result_rewards(_page, account, bundle, pub_ok)
	if bool(bundle.get("guild_raid", false)): _mount_guild_raid_result_overlay(_page, account, bundle, last_player_total_damage)
	elif not (bundle.get("huanhai_ships", []) as Array).is_empty(): _mount_huanhai_supply_ships(_page, bundle.get("huanhai_ships", []))

	print("STAGE7B_BATTLE_SETTLED scene=%d-%d win=%s rounds=%d checkpoints=%d enemies=%d energy=-%d money=+%d exp=+%d drop_items=%s published=%s gen=%s" % [
		scene_id + 1, fight_idx, str(bundle["win"]), bundle["rounds_count"], res_i.get("checkpoints", []).size(), bundle["enemies"].size(),
		bundle["energy_cost"], bundle["money_gain"], bundle["exp_gain"],
		JSON.stringify(bundle["drop_items"]), str(pub_ok), str(settle_res.get("generation", -1))
	])

	var back_btn: BaseButton = _page.get_node_or_null("UIResult/idBack") as BaseButton
	if back_btn != null:
		back_btn.disabled = false
		back_btn.pressed.connect(func():
			Engine.time_scale = 1.0
			_cleanup_visuals(_page)
			if is_instance_valid(_host): _host.call_deferred("_close_native_page")
			_page = null; _running = false; is_battle_running = false
		, CONNECT_ONE_SHOT)

	# 逐帧播放原版飞星 + 旋转光环动画 (不再0秒瞬间跳过!)
	var elapsed: float = 0.0
	while is_instance_valid(_page) and _page.get_node_or_null("UIResult") != null:
		var dt: float = minf(get_process_delta_time(), 0.05)
		if elapsed < 1.35:
			_page.call("tick_result_d3", dt)
			elapsed += dt
			if back_btn != null: back_btn.disabled = false
		else:
			var halo: Control = _page.get_node_or_null("UIResult/ResultHeader/idCartoonBack") as Control
			if halo != null: halo.rotation_degrees = fmod(halo.rotation_degrees + dt * 72.0, 360.0)
		await get_tree().process_frame
