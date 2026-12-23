extends RefCounted
# Permanent Cocos2d-x CCLReader XML + Plist TimeLine runtime renderer for JN_NIRVANA.
# Zero hand-guessed coordinates: evaluates original XML <Pos relative>, <Anchor>, <Content>,
# <PreSize>, <Scale>, <Scale9Sprite> (Cocos w/3,h/3 capInsets), <Button>, <ProgressTimer>,
# <LabelTTF>, <LabelBMFont>, <RichLabel>, and 30fps Plist <TimeLine> animations directly.

const LAYOUT_DIR: String = "res://legacy_ui/ccl_layouts/"
const TIMELINE_DIR: String = "res://legacy_ui/ccl_timelines/"

static var _tex_cache: Dictionary = {}
static var _font_cache: Dictionary = {}

static func _norm_res(raw: String) -> String:
	var s: String = raw.strip_edges().replace("\\", "/")
	if s.begins_with("Res/"): s = s.substr(4)
	elif s.begins_with("/Res/"): s = s.substr(5)
	return "res://legacy_res/" + s

static func tex(raw: String) -> Texture2D:
	if raw.is_empty(): return null
	var p: String = _norm_res(raw)
	if _tex_cache.has(p) and _tex_cache[p] != null: return _tex_cache[p]
	var t: Texture2D = load(p) as Texture2D if ResourceLoader.exists(p) else null
	if t == null:
		var abs_p: String = ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(abs_p):
			var img := Image.new()
			if img.load(abs_p) == OK and not img.is_empty(): t = ImageTexture.create_from_image(img)
	if t == null and (p.find("/Cards/head/") >= 0 or p.find("/Cards/Alats/") >= 0 or p.find("/Cards/fight/") >= 0):
		var fn_b: String = p.get_file().get_basename()
		var us_i: int = fn_b.find("_")
		var base9: String = fn_b.substr(0, us_i) if us_i > 0 else fn_b
		var suf: String = fn_b.substr(us_i) if us_i > 0 else ""
		if base9.length() == 9 and base9.is_valid_int():
			var cur_p: String = base9.substr(0, 2); var tail7: String = base9.substr(2)
			var order_p: Array = ["14", "12", "15", "11"] if cur_p == "13" else (["13", "15", "12", "11"] if cur_p == "14" else ["14", "13", "12", "15", "11"])
			for pfx in order_p:
				var alt_p: String = p.get_base_dir() + "/" + pfx + tail7 + suf + ".png"
				if ResourceLoader.exists(alt_p): t = load(alt_p) as Texture2D; break
				var alt_abs: String = ProjectSettings.globalize_path(alt_p)
				if FileAccess.file_exists(alt_abs):
					var im2 := Image.new()
					if im2.load(alt_abs) == OK and not im2.is_empty(): t = ImageTexture.create_from_image(im2); break
	if t != null: _tex_cache[p] = t
	return t

static func ttf() -> Font:
	var p: String = "res://legacy_res/UIFont/fzzy.ttf"
	if _font_cache.has(p): return _font_cache[p]
	var f: Font = load(p) as Font if ResourceLoader.exists(p) else null
	_font_cache[p] = f
	return f

static func bm_or_ttf(fnt_raw: String, text: String) -> Font:
	if not fnt_raw.is_empty() and fnt_raw.find("20fangzheng") < 0:
		var p: String = _norm_res(fnt_raw)
		if FileAccess.file_exists(p):
			var body: String = FileAccess.get_file_as_string(p)
			var ok: bool = true
			for i in range(text.length()):
				var ch: String = text.substr(i, 1)
				if ch == " " or ch == "\n": continue
				if body.find("char id=" + str(ch.unicode_at(0)) + " ") < 0:
					ok = false; break
			if ok and ResourceLoader.exists(p):
				if not _font_cache.has(p): _font_cache[p] = load(p) as Font
				if _font_cache[p] != null: return _font_cache[p]
	return ttf()

static func eval_expr(raw: Variant, base: float) -> float:
	if raw is int or raw is float: return float(raw)
	var s: String = str(raw).strip_edges()
	if s.is_empty(): return 0.0
	if s.ends_with("x"): s = s.trim_suffix("x") # 兼容 UIHeadInfo.xml 笔误 "3x"
	var pct_i: int = s.find("%")
	if pct_i >= 0:
		var pct_v: float = float(s.substr(0, pct_i)) * 0.01 * base
		var rest: String = s.substr(pct_i + 1).strip_edges()
		if rest.is_empty(): return pct_v
		return pct_v + float(rest)
	return float(s)

static func ref_point(relative: String, psz: Vector2) -> Vector2:
	match relative:
		"LeftTop": return Vector2(0.0, 0.0)
		"Top": return Vector2(psz.x * 0.5, 0.0)
		"RightTop": return Vector2(psz.x, 0.0)
		"Left": return Vector2(0.0, psz.y * 0.5)
		"Center": return psz * 0.5
		"Right": return Vector2(psz.x, psz.y * 0.5)
		"LeftBottom": return Vector2(0.0, psz.y)
		"Bottom": return Vector2(psz.x * 0.5, psz.y)
		"RightBottom": return psz
	return Vector2(0.0, psz.y)

static func rich_bbcode(src: String) -> String:
	var out: String = ""
	var open_c: bool = false
	var i: int = 0
	var n: int = src.length()
	while i < n:
		if src.substr(i, 1) == "#" and i + 7 <= n:
			var hx: String = src.substr(i + 1, 6)
			if hx.is_valid_hex_number(false):
				if open_c: out += "[/color]"
				out += "[color=#" + hx + "]"; open_c = true; i += 7; continue
		var ch: String = src.substr(i, 1)
		out += "[lb]" if ch == "[" else ch
		i += 1
	if open_c: out += "[/color]"
	return out

static func _parse_hex_color(raw: String, fallback: Color = Color.WHITE) -> Color:
	var s: String = raw.strip_edges().trim_prefix("#")
	if s.length() >= 6 and s.substr(0, 6).is_valid_hex_number(false):
		return Color(s.substr(0, 6))
	return fallback

# --- 递归构建原版 XML 节点树 ---
static func build_layout(layout_name: String, parent_size: Vector2 = Vector2(640, 1138)) -> Dictionary:
	var p: String = LAYOUT_DIR + layout_name + ".json"
	if not FileAccess.file_exists(p):
		push_error("CCL_LAYOUT_MISSING " + p); return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not parsed is Dictionary or not parsed.has("root"): return {}
	var ids: Dictionary = {}
	var root: Control = _build_node(parsed["root"], parent_size, ids)
	return {"root": root, "ids": ids}

static func _default_anchor(tag: String, props: Dictionary) -> float:
	if tag in ["Node", "NodeRGBA", "Layer", "LayerColor", "Menu", "ScrollView", "TableViewCell", "LuaTableView"]:
		return 0.0
	if tag == "Scale9Sprite" and not props.has("Anchor"):
		if not props.has("Pos"): return 0.0
		var pd_a: Dictionary = props["Pos"]
		if str(pd_a.get("relative", "LeftBottom")) == "LeftBottom" and str(pd_a.get("x", "0")) == "0" and str(pd_a.get("y", "0")) == "0":
			return 0.0
	return 0.5

static func _build_node(rec: Dictionary, psz: Vector2, ids: Dictionary) -> Control:
	var tag: String = str(rec.get("tag", "Node"))
	var attrs: Dictionary = rec.get("attrs", {})
	var props: Dictionary = rec.get("props", {})

	var frame_file: String = str(props.get("Frame", {}).get("file", ""))
	if frame_file.is_empty() and props.has("Normal"):
		frame_file = str(props["Normal"].get("file", ""))
	var t_main: Texture2D = tex(frame_file) if not frame_file.is_empty() else null
	if tag == "ProgressTimer" and rec.has("sprite_child"):
		var spf: String = str(rec["sprite_child"].get("props", {}).get("Frame", {}).get("file", ""))
		if not spf.is_empty(): t_main = tex(spf)

	# 1) 严格按原版 Content / PreSize / Dim / Texture 原生像素确定节点尺寸
	var sz: Vector2 = Vector2.ZERO
	if props.has("Content"):
		sz = Vector2(eval_expr(props["Content"].get("w", 0), psz.x), eval_expr(props["Content"].get("h", 0), psz.y))
	elif props.has("PreSize"):
		sz = Vector2(eval_expr(props["PreSize"].get("w", 0), psz.x), eval_expr(props["PreSize"].get("h", 0), psz.y))
	elif props.has("ViewSize"):
		sz = Vector2(eval_expr(props["ViewSize"].get("w", 0), psz.x), eval_expr(props["ViewSize"].get("h", 0), psz.y))
	elif props.has("EditSize"):
		sz = Vector2(eval_expr(props["EditSize"].get("w", 0), psz.x), eval_expr(props["EditSize"].get("h", 0), psz.y))
	elif props.has("Dim"):
		sz = Vector2(eval_expr(props["Dim"].get("w", 0), psz.x), eval_expr(props["Dim"].get("h", 0), psz.y))
	elif t_main != null:
		sz = t_main.get_size()
	elif tag in ["LabelTTF", "LabelBMFont"]:
		var txt_est: String = str(attrs.get("text", ""))
		var pt_est: int = int(attrs.get("fontSize", 30 if str(attrs.get("fntFile", "")).find("30") >= 0 else 22))
		var f_est: Font = bm_or_ttf(str(attrs.get("fntFile", "")), txt_est) if tag == "LabelBMFont" else ttf()
		if f_est != null and not txt_est.is_empty():
			var msz: Vector2 = f_est.get_string_size(txt_est, HORIZONTAL_ALIGNMENT_LEFT, -1, pt_est)
			sz = Vector2(ceilf(msz.x) + 6.0, maxf(ceilf(msz.y) + 4.0, float(pt_est) + 6.0))
		else:
			sz = Vector2(0.0, float(pt_est) + 6.0)

	# 2) 创建精确对应 Godot 控件
	var node: Control = null
	match tag:
		"LayerColor":
			var cr := ColorRect.new()
			var raw_c: String = str(attrs.get("color", ""))
			var raw_o: Variant = attrs.get("opacity", null)
			if raw_c.is_empty() and raw_o == null:
				cr.color = Color(0, 0, 0, 0)
			else:
				var col: Color = _parse_hex_color(raw_c if not raw_c.is_empty() else "000000", Color.BLACK)
				col.a = float(raw_o) / 255.0 if raw_o != null else (0.0 if raw_c.to_lower() == "ffffff" else 1.0)
				cr.color = col
			node = cr
		"Scale9Sprite":
			var np := NinePatchRect.new()
			if t_main != null:
				np.texture = t_main
				# Cocos2d-x CCScale9Sprite 默认 capInsets = 居中 1/3 区域 (floor(w/3), floor(h/3))
				var mx: int = maxi(1, int(floor(float(t_main.get_width()) / 3.0)))
				var my: int = maxi(1, int(floor(float(t_main.get_height()) / 3.0)))
				np.patch_margin_left = mx; np.patch_margin_right = mx
				np.patch_margin_top = my; np.patch_margin_bottom = my
			node = np
		"Sprite":
			var tr := TextureRect.new()
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP if not props.has("Content") else TextureRect.STRETCH_SCALE
			if t_main != null: tr.texture = t_main
			node = tr
		"Button":
			var btn := TextureButton.new()
			var nor_d: Dictionary = props.get("Normal", {})
			var act_d: Dictionary = props.get("Active", {})
			var dis_d: Dictionary = props.get("Disable", {})
			var tn: Texture2D = tex(str(nor_d.get("file", "")))
			var ta: Texture2D = tex(str(act_d.get("file", "")))
			var td: Texture2D = tex(str(dis_d.get("file", "")))
			btn.texture_normal = tn
			btn.texture_pressed = ta if ta != null else tn
			btn.texture_disabled = td if td != null else tn
			btn.ignore_texture_size = true
			btn.stretch_mode = TextureButton.STRETCH_SCALE
			var btxt: String = str(nor_d.get("text", ""))
			if not btxt.strip_edges().is_empty():
				var lb := Label.new()
				lb.name = "_BtnText"
				lb.text = btxt
				lb.size = sz
				lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var bf: Font = bm_or_ttf(str(nor_d.get("fntFile", "")), btxt)
				if bf != null: lb.add_theme_font_override("font", bf)
				lb.add_theme_font_size_override("font_size", 26 if sz.y >= 55 else 22)
				lb.add_theme_color_override("font_color", Color.WHITE)
				lb.add_theme_constant_override("outline_size", 2)
				lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
				btn.add_child(lb)
			node = btn
		"LabelTTF":
			var lb := Label.new()
			var txt: String = str(attrs.get("text", ""))
			var pt: int = int(attrs.get("fontSize", 24))
			lb.text = txt
			var f: Font = ttf()
			if f != null: lb.add_theme_font_override("font", f)
			lb.add_theme_font_size_override("font_size", pt)
			lb.add_theme_color_override("font_color", _parse_hex_color(str(attrs.get("color", "FFFFFF"))))
			lb.add_theme_constant_override("outline_size", 2)
			lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.90))
			lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var anc_x: float = float(props.get("Anchor", {}).get("x", 0.5))
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if anc_x < 0.25 else (HORIZONTAL_ALIGNMENT_RIGHT if anc_x > 0.75 else HORIZONTAL_ALIGNMENT_CENTER)
			if props.has("Dim"): lb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
			node = lb
		"LabelBMFont":
			var lb := Label.new()
			var txt: String = str(attrs.get("text", ""))
			lb.text = txt
			var f: Font = bm_or_ttf(str(attrs.get("fntFile", "")), txt)
			if f != null: lb.add_theme_font_override("font", f)
			lb.add_theme_font_size_override("font_size", 30 if str(attrs.get("fntFile","")).find("30") >= 0 else 22)
			lb.add_theme_color_override("font_color", Color.WHITE)
			lb.add_theme_constant_override("outline_size", 2)
			lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
			lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var anc_x: float = float(props.get("Anchor", {}).get("x", 0.5))
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if anc_x < 0.25 else (HORIZONTAL_ALIGNMENT_RIGHT if anc_x > 0.75 else HORIZONTAL_ALIGNMENT_CENTER)
			node = lb
		"RichLabel":
			var r := RichTextLabel.new()
			r.bbcode_enabled = true; r.scroll_active = false; r.fit_content = false
			var f: Font = ttf()
			if f != null: r.add_theme_font_override("normal_font", f)
			r.add_theme_font_size_override("normal_font_size", int(attrs.get("fontSize", 24)))
			r.add_theme_color_override("default_color", _parse_hex_color(str(attrs.get("color", "FFFFFF"))))
			r.add_theme_constant_override("line_separation", int(attrs.get("lineSpace", 10)))
			node = r
		"ProgressTimer":
			var pb := TextureProgressBar.new()
			pb.texture_progress = t_main
			pb.min_value = 0.0; pb.max_value = 100.0; pb.step = 0.01; pb.value = 100.0
			pb.nine_patch_stretch = false
			node = pb
		_:
			node = Control.new()

	var raw_id: String = str(attrs.get("id", ""))
	if not raw_id.is_empty():
		node.name = raw_id
		if not ids.has(raw_id):
			ids[raw_id] = node
	else:
		node.name = tag

	node.size = sz
	node.visible = str(attrs.get("visible", "true")).to_lower() != "false"
	node.z_index = clampi(int(attrs.get("zOrder", 0)), -3000, 3000)
	node.mouse_filter = Control.MOUSE_FILTER_STOP if (tag == "Button" or str(attrs.get("passThrough", "true")).to_lower() == "false") else Control.MOUSE_FILTER_IGNORE

	# 3) 唯一真公式 (a7q_inherited_components.gd:121): Cocos relative + offset + anchor -> Godot position
	var def_a: float = _default_anchor(tag, props)
	var anc_d: Dictionary = props.get("Anchor", {})
	var anchor := Vector2(float(anc_d.get("x", def_a)), float(anc_d.get("y", def_a)))
	var pos_d: Dictionary = props.get("Pos", {})
	var rel: String = str(pos_d.get("relative", "LeftBottom"))
	var rp: Vector2 = ref_point(rel, psz)
	var off := Vector2(eval_expr(pos_d.get("x", 0), psz.x), eval_expr(pos_d.get("y", 0), psz.y))
	var origin_pt: Vector2 = rp + Vector2(off.x, -off.y)
	node.set_meta("_ccl_origin", origin_pt)
	node.set_meta("_ccl_anchor", anchor)
	node.set_meta("_ccl_has_explicit_sz", props.has("Content") or props.has("PreSize") or props.has("ViewSize") or props.has("Dim"))
	node.set_meta("_ccl_fnt_raw", str(attrs.get("fntFile", "")))
	node.set_meta("_ccl_pt", int(attrs.get("fontSize", 30 if str(attrs.get("fntFile", "")).find("30") >= 0 else 22)))
	node.position = origin_pt - Vector2(anchor.x * sz.x, (1.0 - anchor.y) * sz.y)

	if props.has("Scale"):
		var sc: Dictionary = props["Scale"]
		node.pivot_offset = Vector2(anchor.x * sz.x, (1.0 - anchor.y) * sz.y)
		node.scale = Vector2(float(sc.get("x", 1)), float(sc.get("y", 1)))

	# 4) 递归构建所有子节点
	for ch_rec in rec.get("children", []):
		if ch_rec is Dictionary:
			var ch_node: Control = _build_node(ch_rec, sz, ids)
			node.add_child(ch_node)

	if tag == "EditBox":
		var ein: Control = node.get_node_or_null("EditInput") as Control
		if ein != null:
			for ch_eb in node.get_children():
				if ch_eb != ein and ch_eb is Control: (ch_eb as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
			node.move_child(ein, -1)
			ein.mouse_filter = Control.MOUSE_FILTER_STOP
			ein.focus_mode = Control.FOCUS_ALL
	return node


static func _reanchor(node: Control, new_sz: Vector2) -> void:
	node.size = new_sz
	if node.has_meta("_ccl_origin") and node.has_meta("_ccl_anchor"):
		var o: Vector2 = node.get_meta("_ccl_origin")
		var a: Vector2 = node.get_meta("_ccl_anchor")
		node.position = o - Vector2(a.x * new_sz.x, (1.0 - a.y) * new_sz.y)
		if node.scale != Vector2.ONE:
			node.pivot_offset = Vector2(a.x * new_sz.x, (1.0 - a.y) * new_sz.y)

static func set_text(node: Label, txt: String) -> void:
	if node == null: return
	node.text = txt
	if not bool(node.get_meta("_ccl_has_explicit_sz", false)):
		var fnt_raw: String = str(node.get_meta("_ccl_fnt_raw", ""))
		var pt: int = int(node.get_meta("_ccl_pt", 24))
		var f: Font = bm_or_ttf(fnt_raw, txt) if not fnt_raw.is_empty() else ttf()
		if f != null:
			node.add_theme_font_override("font", f)
			var msz: Vector2 = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, pt)
			_reanchor(node, Vector2(ceilf(msz.x) + 6.0, maxf(ceilf(msz.y) + 4.0, float(pt) + 6.0)))

static func set_tex(node: TextureRect, raw_path: String) -> void:
	if node == null: return
	var t: Texture2D = tex(raw_path)
	if t == null: return
	node.texture = t
	if not bool(node.get_meta("_ccl_has_explicit_sz", false)):
		_reanchor(node, t.get_size())

# --- 30fps 原版 Plist + TimeLine 逐帧播放器 ---
class CCLTimelinePlayer extends Control:
	var _data: Dictionary = {}
	var _sprites: Array[Dictionary] = []
	var _t: float = 0.0
	var _fps: float = 30.0
	var _dur: float = 20.0
	var _loop: bool = true

	func setup(tl_data: Dictionary) -> void:
		_data = tl_data
		_fps = maxf(1.0, float(tl_data.get("fps", 30.0)))
		_dur = maxf(1.0, float(tl_data.get("duration", 20.0)))
		_loop = bool(tl_data.get("loop", true))
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for lay in tl_data.get("layers", []):
			var sp := Sprite2D.new()
			sp.z_index = int(lay.get("zOrder", 0))
			sp.position = Vector2(float(lay.get("x", 0.0)), -float(lay.get("y", 0.0)))
			sp.scale = Vector2(float(lay.get("sx", 1.0)), float(lay.get("sy", 1.0)))
			if bool(lay.get("additive", false)):
				var mat := CanvasItemMaterial.new()
				mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				sp.material = mat
			add_child(sp)
			_sprites.append({"sp": sp, "lay": lay})
		_apply_frame(0.0)

	func _process(delta: float) -> void:
		_t += delta * _fps
		if _loop:
			_t = fmod(_t, _dur)
		elif _t >= _dur:
			_t = _dur - 0.001
			set_process(false)
		_apply_frame(_t)

	func _apply_frame(cur_f: float) -> void:
		for item in _sprites:
			var sp: Sprite2D = item["sp"]
			var lay: Dictionary = item["lay"]
			var loff: float = float(lay.get("offset", 0.0))
			var ldur: float = float(lay.get("duration", _dur))
			var local_f: float = cur_f - loff
			if local_f < 0.0 or (ldur > 0.0 and local_f >= ldur):
				sp.visible = false; continue
			var chosen: Dictionary = {}
			for fr in lay.get("frames", []):
				if float(fr["t"]) <= local_f: chosen = fr["frame"]
				else: break
			if chosen.is_empty():
				sp.visible = false; continue
			var atlas_t: Texture2D = load("res://legacy_res/" + str(chosen["atlas"])) as Texture2D
			if atlas_t == null:
				sp.visible = false; continue
			sp.visible = true
			var at := AtlasTexture.new()
			at.atlas = atlas_t
			var rot: bool = bool(chosen.get("rotated", false))
			# TexturePacker rotated=true 存储时宽高互换，逆时针转90度恢复正向
			at.region = Rect2(float(chosen["x"]), float(chosen["y"]), float(chosen["h"]) if rot else float(chosen["w"]), float(chosen["w"]) if rot else float(chosen["h"]))
			sp.texture = at
			sp.rotation_degrees = -90.0 if rot else 0.0
			sp.position = Vector2(float(lay.get("x", 0.0)) + float(chosen.get("ox", 0.0)), -(float(lay.get("y", 0.0)) + float(chosen.get("oy", 0.0))))

static func play_timeline(parent: Node, tl_name: String, pos: Vector2) -> Control:
	var p: String = TIMELINE_DIR + tl_name + ".json"
	if not FileAccess.file_exists(p): return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not d is Dictionary: return null
	var player := CCLTimelinePlayer.new()
	player.name = "TL_" + tl_name
	player.position = pos
	parent.add_child(player)
	player.setup(d)
	return player
