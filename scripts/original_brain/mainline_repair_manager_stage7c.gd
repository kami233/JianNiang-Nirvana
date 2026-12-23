extends Node
# Authentic Master/SCRepair.lua runtime manager:
# 5 main slots (VIP 0/0/1/4/6), 5 wait slots (slot4=100g, others=200g),
# exact T breakpoints (30/50/70/90/100), 1s tick per-second HP increment & auto-promotion.

signal maintain_changed
signal repair_slot_completed(slot_idx: int, card_inst_id: int)

const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const LOCAL_PREFS_PATH: String = "user://jn_repair_dock_prefs_v1.json"
const SLOT_VIP_REQ: Array[int] = [0, 0, 1, 4, 6]

var _account: RefCounted = null
var _cat: RefCounted = null
var _timer: Timer = null
var main_slots: Array[Dictionary] = []
var wait_slots: Array[Dictionary] = []
var tong_dao_enabled: bool = true

func setup(account: RefCounted) -> void:
	_account = account
	if _cat == null:
		_cat = Catalog.new()
	if main_slots.is_empty():
		for i in range(5):
			main_slots.append({
				"m_card_inst_id": 0, "m_remain_second": 0, "m_needVipLv": SLOT_VIP_REQ[i],
				"m_pos": i, "m_norTime": 0, "m_cardMaxXueLiang": 0,
				"m_Hp_Init_": 0, "m_hpAddS": 0.0, "m_live_hp": 0.0,
			})
	if wait_slots.is_empty():
		for i in range(5):
			wait_slots.append({"m_card_inst_id": 0, "m_slot_opened": false, "m_idx": i})
		_load_prefs()
	if _timer == null:
		_timer = Timer.new()
		_timer.wait_time = 1.0
		_timer.autostart = true
		_timer.timeout.connect(_on_tick)
		add_child(_timer)

func _load_prefs() -> void:
	if not FileAccess.file_exists(LOCAL_PREFS_PATH): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(LOCAL_PREFS_PATH))
	if not d is Dictionary: return
	tong_dao_enabled = bool(d.get("tong_dao", true))
	var opened: Variant = d.get("wait_opened", [])
	if opened is Array:
		for i in range(mini(5, opened.size())):
			wait_slots[i]["m_slot_opened"] = bool(opened[i])

func _save_prefs() -> void:
	var opened: Array = []
	for w in wait_slots: opened.append(bool(w["m_slot_opened"]))
	var f: FileAccess = FileAccess.open(LOCAL_PREFS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"tong_dao": tong_dao_enabled, "wait_opened": opened}))
		f.close()

func get_vip_level() -> int:
	if _account == null: return 0
	var ctx: Dictionary = _account.call("account_view").get("state", {}).get("packet_context", {})
	return Dialogs.vip_level_from_charged(int(ctx.get("m_total_gold_charged", 0)))

func set_tong_dao(val: bool) -> void:
	tong_dao_enabled = val
	_save_prefs()
	maintain_changed.emit()

func get_card_raw(iid: int) -> Dictionary:
	if _account == null or iid <= 0: return {}
	for c in _account.call("account_view").get("state", {}).get("cards", []):
		if int(c["m_card_inst_id"]) == iid: return c
	return {}

func get_card_cfg(cid: int) -> Dictionary:
	if _cat == null: _cat = Catalog.new()
	return _cat.call("config", "Cards", cid)

func get_card_max_hp(iid: int) -> int:
	var raw: Dictionary = get_card_raw(iid)
	if raw.is_empty(): return 1
	var raw_max: int = maxi(1, int(raw.get("m_NowMaxHp", 1)))
	if _account != null and _account.has_method("ui_attributes"):
		var attr: Dictionary = _account.call("ui_attributes", iid)
		if attr.get("ok", false): return maxi(raw_max, int(attr.get("hp", raw_max)))
	return raw_max

func get_card_live_hp(iid: int) -> int:
	for sl in main_slots:
		if int(sl["m_card_inst_id"]) == iid:
			return clampi(int(ceil(float(sl["m_live_hp"]))), 1, maxi(1, int(sl["m_cardMaxXueLiang"])))
	var raw: Dictionary = get_card_raw(iid)
	return int(raw.get("m_NowHp", 0)) if not raw.is_empty() else 0

func get_card_form_usage(iid: int) -> int:
	if _account == null: return -1
	for f in _account.call("account_view").get("state", {}).get("forms", []):
		for sl in f.get("m_slots", []):
			if int(sl["m_card_inst_id"]) == iid: return int(f["m_form_idx"])
	return -1

# 100% 原版 Master/SCRepair.lua:507-551 公式 (T分段 30/50/70/90/100)
func get_need_repair_seconds(iid: int) -> int:
	var raw: Dictionary = get_card_raw(iid)
	if raw.is_empty(): return 0
	var max_hp: int = get_card_max_hp(iid)
	var now_hp: int = mini(int(raw.get("m_NowHp", max_hp)), max_hp)
	if max_hp <= 0 or now_hp >= max_hp: return 0
	var m_ratio: float = float(max_hp - now_hp) / float(max_hp)
	var lv: int = int(raw.get("m_level", 1))
	var t_val: float = 10.0 if lv <= 30 else (12.0 if lv <= 50 else (14.0 if lv <= 70 else (16.0 if lv <= 90 else 18.0)))
	var cfg: Dictionary = get_card_cfg(int(raw["m_card_id"]))
	var n_map: Dictionary = {"white": 0.8, "green": 0.9, "blue": 1.0, "purple": 1.1, "orange": 1.2}
	var n_val: float = float(n_map.get(str(cfg.get("color", "blue")), 1.0))
	var sec: float = ceil((float(lv) / 5.0 + pow(float(lv) / 20.0, 3.0)) * (n_val * (t_val - 9.0) / 5.0) * (-1.2 * m_ratio * m_ratio + 3.0 * m_ratio + 0.1)) + 10.0
	return maxi(10, int(sec))

func is_in_main(iid: int) -> bool:
	for sl in main_slots:
		if int(sl["m_card_inst_id"]) == iid: return true
	return false

func is_in_wait(iid: int) -> bool:
	for w in wait_slots:
		if bool(w["m_slot_opened"]) and int(w["m_card_inst_id"]) == iid: return true
	return false

func is_repairing_or_waiting(iid: int) -> bool:
	return is_in_main(iid) or is_in_wait(iid)

func get_max_selectable_count() -> int:
	var vip: int = get_vip_level()
	var cnt: int = 0
	for sl in main_slots:
		if int(sl["m_needVipLv"]) <= vip and int(sl["m_card_inst_id"]) == 0: cnt += 1
	for w in wait_slots:
		if bool(w["m_slot_opened"]): cnt += 1
	return cnt

func open_wait_slot(idx: int) -> Dictionary:
	if idx < 0 or idx >= 5 or _account == null: return {"ok": false}
	if bool(wait_slots[idx]["m_slot_opened"]): return {"ok": true}
	var need_gold: int = 100 if (idx + 1) == 4 else 200
	var res: Dictionary = _account.call("s7_spend_gold", need_gold, "OPEN_WAIT_SLOT_%d" % idx)
	if res.get("published", false):
		wait_slots[idx]["m_slot_opened"] = true
		_save_prefs()
		maintain_changed.emit()
	return res

func _put_into_main_slot(slot_idx: int, iid: int) -> bool:
	var raw: Dictionary = get_card_raw(iid)
	if raw.is_empty(): return false
	var max_hp: int = get_card_max_hp(iid)
	var init_hp: int = mini(int(raw.get("m_NowHp", max_hp)), max_hp)
	var nor_time: int = get_need_repair_seconds(iid)
	if nor_time <= 0: return false
	var sl: Dictionary = main_slots[slot_idx]
	sl["m_card_inst_id"] = iid; sl["m_Hp_Init_"] = init_hp; sl["m_cardMaxXueLiang"] = max_hp
	sl["m_norTime"] = nor_time; sl["m_remain_second"] = nor_time
	sl["m_hpAddS"] = float(max_hp - init_hp) / float(nor_time); sl["m_live_hp"] = float(init_hp)
	return true

func _clear_main_slot(slot_idx: int) -> void:
	var sl: Dictionary = main_slots[slot_idx]
	sl["m_card_inst_id"] = 0; sl["m_remain_second"] = 0; sl["m_norTime"] = 0
	sl["m_cardMaxXueLiang"] = 0; sl["m_Hp_Init_"] = 0; sl["m_hpAddS"] = 0.0; sl["m_live_hp"] = 0.0

func _promote_wait_queue() -> void:
	var vip: int = get_vip_level()
	for i in range(5):
		if int(main_slots[i]["m_needVipLv"]) > vip or int(main_slots[i]["m_card_inst_id"]) != 0: continue
		var next_iid: int = 0
		for w_i in range(5):
			if bool(wait_slots[w_i]["m_slot_opened"]) and int(wait_slots[w_i]["m_card_inst_id"]) > 0:
				next_iid = int(wait_slots[w_i]["m_card_inst_id"])
				for k in range(w_i, 4):
					if bool(wait_slots[k + 1]["m_slot_opened"]):
						wait_slots[k]["m_card_inst_id"] = wait_slots[k + 1]["m_card_inst_id"]
						wait_slots[k + 1]["m_card_inst_id"] = 0
					else:
						wait_slots[k]["m_card_inst_id"] = 0
				if w_i == 4: wait_slots[4]["m_card_inst_id"] = 0
				break
		if next_iid > 0: _put_into_main_slot(i, next_iid)

func assign_selected_ships(selected_ids: Array, preferred_main_slot: int = -1) -> void:
	var vip: int = get_vip_level()
	for w in wait_slots: w["m_card_inst_id"] = 0
	var queue: Array[int] = []
	for raw_id in selected_ids:
		var iid: int = int(raw_id)
		if iid > 0 and not is_in_main(iid) and get_need_repair_seconds(iid) > 0: queue.append(iid)
	if preferred_main_slot >= 0 and preferred_main_slot < 5 and not queue.is_empty():
		var sl0: Dictionary = main_slots[preferred_main_slot]
		if int(sl0["m_needVipLv"]) <= vip and int(sl0["m_card_inst_id"]) == 0:
			_put_into_main_slot(preferred_main_slot, queue.pop_front())
	for i in range(5):
		if queue.is_empty(): break
		if int(main_slots[i]["m_needVipLv"]) <= vip and int(main_slots[i]["m_card_inst_id"]) == 0:
			_put_into_main_slot(i, queue.pop_front())
	for i in range(5):
		if queue.is_empty(): break
		if bool(wait_slots[i]["m_slot_opened"]) and int(wait_slots[i]["m_card_inst_id"]) == 0:
			wait_slots[i]["m_card_inst_id"] = queue.pop_front()
	maintain_changed.emit()

func quick_repair_slot(slot_idx: int, use_type: int) -> Dictionary:
	if _account == null or slot_idx < 0 or slot_idx >= 5: return {"ok": false}
	var sl: Dictionary = main_slots[slot_idx]
	var iid: int = int(sl["m_card_inst_id"])
	if iid <= 0: return {"ok": false}
	var need_min: int = maxi(1, int(ceil(float(maxi(1, int(sl["m_remain_second"]))) / 60.0)))
	var max_hp: int = int(sl["m_cardMaxXueLiang"])
	preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playTreasureHunt", 1)
	var res: Dictionary = _account.call("s7_repair_cards", [iid], 0, need_min if use_type == 1 else 0, need_min if use_type == 0 else 0, {str(iid): max_hp})
	if res.get("published", false):
		_clear_main_slot(slot_idx); _promote_wait_queue()
		repair_slot_completed.emit(slot_idx, iid); maintain_changed.emit()
	return res

func quick_repair_batch(card_ids: Array, use_type: int) -> Dictionary:
	if _account == null or card_ids.is_empty(): return {"ok": false}
	var total_min: int = 0
	var max_map: Dictionary = {}
	for raw_id in card_ids:
		var iid: int = int(raw_id)
		total_min += maxi(1, int(ceil(float(get_need_repair_seconds(iid)) / 60.0)))
		max_map[str(iid)] = get_card_max_hp(iid)
	preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playTreasureHunt", 1)
	var res: Dictionary = _account.call("s7_repair_cards", card_ids, 0, total_min if use_type == 1 else 0, total_min if use_type == 0 else 0, max_map)
	if res.get("published", false): maintain_changed.emit()
	return res

func _on_tick() -> void:
	if _account == null: return
	var any_active: bool = false
	for i in range(5):
		var sl: Dictionary = main_slots[i]
		var iid: int = int(sl["m_card_inst_id"])
		if iid <= 0: continue
		any_active = true
		sl["m_remain_second"] = int(sl["m_remain_second"]) - 1
		sl["m_live_hp"] = minf(float(sl["m_cardMaxXueLiang"]), float(sl["m_live_hp"]) + float(sl["m_hpAddS"]))
		if int(sl["m_remain_second"]) <= 0:
			preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playTreasureHunt", 1)
			var res: Dictionary = _account.call("s7_repair_cards", [iid], 0, 0, 0, {str(iid): int(sl["m_cardMaxXueLiang"])})
			if res.get("published", false):
				print("STAGE7C_NATURAL_REPAIR_DONE slot=%d iid=%d gen=%d" % [i, iid, int(res.get("generation", -1))])
			_clear_main_slot(i); _promote_wait_queue(); repair_slot_completed.emit(i, iid)
	if any_active: maintain_changed.emit()
