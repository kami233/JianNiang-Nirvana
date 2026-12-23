extends "res://scripts/original_brain/original_fight_persistent_status_stage93d6t7c1g.gd"
# Read-only event cursor. No new HP or settlement mutation.
var _hp_ready_d: bool=false
var _hp_atlas_d: Dictionary={}
var _hp_pool_d: Array=[]
var _hp_tints_d: Dictionary={}
var _hp_history_d: Array=[]
var _hp_cursor_d: int=0
func configure_float_d() -> bool:
    if OS.get_environment("JN_O13_T7D_EXPLICIT_TEST")!="1" or not _prepared or _hp_ready_d or not _order_ready_f1: return false
    for color_s in HP_D["fonts"]:
        var spec: Dictionary=HP_D["fonts"][color_s]
        var sheet: Texture2D=_texture(spec["path"])
        if sheet==null or sheet.get_size()!=Vector2(float(spec["size"][0]),float(spec["size"][1])): return false
        var glyphs: Dictionary={}
        for ch in spec["chars"]:
            var g: Array=spec["chars"][ch]
            if int(g[2])<=0 or int(g[3])<=0: continue
            var tex:=AtlasTexture.new();tex.atlas=sheet;tex.region=Rect2(float(g[0]),float(g[1]),float(g[2]),float(g[3]));glyphs[ch]=tex
        _hp_atlas_d[color_s]=glyphs
    var hp_root_d: Control = get_node("idHpRoot") as Control; hp_root_d.z_index = 2500; hp_root_d.show()
    _hp_cursor_d=_runtime()["events"].size();_hp_ready_d=true;return true
func float_spec_d(kind_s: String,value: int,critical: int) -> Dictionary:
    if kind_s not in ["hp","max_hp"]: return {}
    var crit: bool=critical==1
    return {"font":"purple" if kind_s=="max_hp" else ("green" if value>0 else "red"),"text":str(absi(value)),"base":1.8 if crit and kind_s=="hp" else 1.0,"critical":crit,"tint":kind_s=="hp" and value<=0}
func spawn_float_d(ev: Dictionary) -> void:
    var key: String=str(int(ev["pos"]))
    if not _bars.has(key): return
    var spec: Dictionary=float_spec_d(str(ev["kind"]),int(ev["value"]),int(ev.get("critical",0)))
    var font_s: String=spec["font"];var text_s: String=spec["text"];var font: Dictionary=HP_D["fonts"][font_s];var chars: Dictionary=font["chars"]
    var idx: int=-1
    for i in range(_hp_pool_d.size()):
        if not (_hp_pool_d[i]["node"] as Node2D).visible: idx=i;break
    var n: Node2D
    if idx<0:
        n=Node2D.new();idx=_hp_pool_d.size();n.name="HpLabel"+str(idx+1);get_node("idHpRoot").add_child(n);_hp_pool_d.append({})
    else: n=_hp_pool_d[idx]["node"]
    var width: float=0.0
    for i in range(text_s.length()): width+=float(chars[text_s[i]][6])
    var x: float=-width*0.5
    for i in range(text_s.length()):
        var ch: String=text_s[i];var g: Array=chars[ch];var glyph: Sprite2D
        if i<n.get_child_count(): glyph=n.get_child(i) as Sprite2D
        else: glyph=Sprite2D.new();glyph.centered=false;n.add_child(glyph)
        glyph.texture=_hp_atlas_d[font_s][ch];glyph.position=Vector2(x+float(g[4]),float(g[5])-float(font["height"])*0.5);glyph.show();x+=float(g[6])
    for i in range(text_s.length(),n.get_child_count()): (n.get_child(i) as Sprite2D).hide()
    var mount: Control=get_node("idHpRoot") as Control;var stand: Vector2=(_cells[key] as Control).get_meta("standPos")
    n.position=mount.get_global_transform().affine_inverse()*(get_global_transform()*(stand+Vector2(0,-40)))
    n.modulate=Color.WHITE;n.show()
    _hp_pool_d[idx]={"node":n,"age":0.0,"pos":int(key),"font":font_s,"text":text_s,"base":float(spec["base"]),"critical":spec["critical"],"value":int(ev["value"])}
    if spec["critical"]: spawn_order_f1(key,"baoji")
    if spec["tint"]: _hp_tints_d[key]=0.0
    _hp_history_d.append({"pool":idx,"pos":int(key),"value":int(ev["value"]),"font":font_s,"critical":spec["critical"],"kind":ev["kind"]})
    draw_float_d(_hp_pool_d[idx])
    if spec["tint"]: draw_tint_d(key,0.0)
func draw_float_d(row: Dictionary) -> void:
    var n: Node2D=row["node"];var src: Dictionary=HP_D["tracks"]["TLPiaoXue"];var t: float=float(row["age"])*float(src["fps"])
    n.scale=Vector2.ONE*(float(row["base"])+float(sample_b(src["tracks"][0],t)));n.modulate.a=float(sample_b(src["tracks"][1],t))/255.0
    if t>=float(src["duration"])*float(src["tracks"][2][0][0])-0.000001: n.hide()
func draw_tint_d(key: String,t: float) -> bool:
    var src: Dictionary=HP_D["tracks"]["TLHitColored"];var v: Array=sample_b(src["tracks"][0],minf(t*float(src["fps"]),float(src["duration"])))
    var color:=Color(1.0+float(v[0])/255.0,1.0+float(v[1])/255.0,1.0+float(v[2])/255.0,1.0)
    for id in ["idColor","idHeadImage"]: ((_cells[key] as Control).get_node(id) as CanvasItem).self_modulate=color
    return true
func _refresh(hide_finished_dead: bool=false) -> void:
    super._refresh(hide_finished_dead)
    if not _hp_ready_d: return
    var events: Array=_runtime()["events"]
    while _hp_cursor_d<events.size():
        var ev: Dictionary=events[_hp_cursor_d];_hp_cursor_d+=1
        if ev["kind"] in ["hp","max_hp"]: spawn_float_d(ev)
func tick_float_d(seconds: float) -> bool:
    if not _hp_ready_d or _normal_released_c or not is_finite(seconds) or seconds<0.0: return false
    if not tick_order_f1(seconds): return false
    for row in _hp_pool_d:
        if (row["node"] as Node2D).visible:
            row["age"]=float(row["age"])+seconds;draw_float_d(row)
    # 实时平滑缩减黄色延迟血条 (_bars[key] = {"hp": red_bar, "pale": yellow_bar, ...})
    for bkey in _bars.keys():
        var bd: Variant = _bars[bkey]
        if not bd is Dictionary: continue
        var red_b: TextureProgressBar = (bd as Dictionary).get("hp") as TextureProgressBar
        var yel_b: TextureProgressBar = (bd as Dictionary).get("pale") as TextureProgressBar
        if red_b != null and yel_b != null and yel_b.value > red_b.value:
            yel_b.value = move_toward(yel_b.value, red_b.value, 95.0 * seconds)
    for key in _hp_tints_d.keys():
        var age: float=float(_hp_tints_d[key])+seconds;draw_tint_d(key,age)
        if age>=7.0/24.0-0.0000001: _hp_tints_d.erase(key)
        else: _hp_tints_d[key]=age
    return true
func float_report_d() -> Dictionary:
    var out: Dictionary={"ready":_hp_ready_d,"fonts":_hp_atlas_d.size(),"history":_hp_history_d.duplicate(true),"pool":[],"tints":{},"critical_effects":[],"cursor":_hp_cursor_d,"settlement_authorized":false,"native_animation_certified":false}
    for row in _hp_pool_d:
        var n: Node2D=row["node"];var glyph_count: int=0;var bound: bool=true
        for child in n.get_children():
            var glyph: Sprite2D=child as Sprite2D
            if glyph.visible: glyph_count+=1;bound=bound and glyph.texture!=null
        out["pool"].append({"pos":row["pos"],"font":row["font"],"text":row["text"],"value":row["value"],"critical":row["critical"],"base":row["base"],"age":row["age"],"scale":n.scale.x,"alpha":n.modulate.a,"visible":n.visible,"id":n.get_instance_id(),"glyphs":glyph_count,"bound":bound,"position":[n.position.x,n.position.y]})
    for key in _bars:
        var color: Color=((_cells[key] as Control).get_node("idHeadImage") as CanvasItem).self_modulate;var frame: Color=((_cells[key] as Control).get_node("idColor") as CanvasItem).self_modulate
        out["tints"][key]={"head":[color.r,color.g,color.b],"frame":[frame.r,frame.g,frame.b]}
    for item in order_report_f1()["effects"]:
        if item["effect"]=="baoji": out["critical_effects"].append(item)
    return out
func release_normal_c() -> Dictionary:
    _hp_ready_d=false;_hp_pool_d.clear();_hp_atlas_d.clear();_hp_tints_d.clear()
    return super.release_normal_c()
const HP_D={"source":{"assets/Res/UIFont/num-red.fnt":"D2425C20A2F9175B3EF2AF259C723575DA024F3E7AB244836AEA1F01DC77F6CE","assets/Res/UIFont/num-red.png":"2B680B59BAB280CFC13DD01BE5B472DE926AF6309FCAF9E8ED2AACFEDD07A756","assets/Res/UIFont/num-green.fnt":"EA2EBA732CD3954A840C7C4D4F5D0CE2479ADC677D3A8E3BFA6E612172843153","assets/Res/UIFont/num-green.png":"3CAA5CEEB76A12A50F519C963567F3B1376C5BE54460EB6C11B7E8192D599F06","assets/Res/UIFont/num-purple.fnt":"092835506020ED736587D960C85D402E68CBB5FB01DFC1B41C2EB8313EADC26A","assets/Res/UIFont/num-purple.png":"2A72A13AD59BA4EF9DBB25A6F083568FD0A88AB8D4C8BAB98619CDF316F9955B","assets/Model/Fight/Fighter/UIFighter.lua":"EFD95C5F3F59588976905FDF6EDCAC66A1E394D173343BECD8BEF4E3C8785767","assets/Model/Fight/UIFight.lua":"785BF9C595DFB5C19EA47F6D32E1277E02644DAA746E0F0BA06F07BC2E0B48CF","assets/Model/Fight/UIFight.xml":"B6F1205B10739555DAF6D60044108465998B1ED8F30A4190FE9D01A00587B074","assets/Model/Fight/Effect/TLPiaoXue.xml":"3F6528878CBBE8E36A1D1F13F9D177A98CD318549B227FE18C07E01F9EC1B57E","assets/Model/Fight/Effect/TLHitColored.xml":"78534071E61AADC05180946313A5F0CAD140E6E4AFCE20288D083D01EF6722E4"},"assets":{"legacy_res/UIFont/num-red.png":{"source":"assets/Res/UIFont/num-red.png","sha256":"2B680B59BAB280CFC13DD01BE5B472DE926AF6309FCAF9E8ED2AACFEDD07A756"},"legacy_res/UIFont/num-green.png":{"source":"assets/Res/UIFont/num-green.png","sha256":"3CAA5CEEB76A12A50F519C963567F3B1376C5BE54460EB6C11B7E8192D599F06"},"legacy_res/UIFont/num-purple.png":{"source":"assets/Res/UIFont/num-purple.png","sha256":"2A72A13AD59BA4EF9DBB25A6F083568FD0A88AB8D4C8BAB98619CDF316F9955B"}},"fonts":{"red":{"size":[123,250],"height":60,"chars":{" ":[0,0,0,0,0,0,10],"+":[2,2,37,38,0,11,37],"-":[41,2,24,16,0,22,24],"0":[67,2,37,60,0,0,37],"1":[2,64,29,58,0,1,29],"2":[33,64,36,60,0,0,36],"3":[71,64,37,60,0,0,37],"4":[2,126,39,58,0,1,39],"5":[43,126,38,60,0,0,38],"6":[83,126,38,60,0,0,38],"7":[2,188,32,58,0,1,32],"8":[36,188,37,60,0,0,37],"9":[75,188,38,60,0,0,38]},"path":"Res/UIFont/num-red.png"},"green":{"size":[253,126],"height":60,"chars":{" ":[0,0,0,0,0,0,10],"%":[202,64,49,60,0,0,49],"+":[2,64,37,38,0,11,37],"-":[2,2,24,16,0,22,24],"0":[209,2,37,60,0,0,37],"1":[28,2,29,58,0,1,29],"2":[93,2,36,60,0,0,36],"3":[170,2,37,60,0,0,37],"4":[161,64,39,58,0,1,39],"5":[121,64,38,60,0,0,38],"6":[41,64,38,60,0,0,38],"7":[59,2,32,58,0,1,32],"8":[131,2,37,60,0,0,37],"9":[81,64,38,60,0,0,38]},"path":"Res/UIFont/num-green.png"},"purple":{"size":[123,250],"height":60,"chars":{" ":[0,0,0,0,0,0,10],"+":[2,2,37,38,0,11,37],"-":[41,2,24,16,0,22,24],"0":[67,2,37,60,0,0,37],"1":[2,64,29,58,0,1,29],"2":[33,64,36,60,0,0,36],"3":[71,64,37,60,0,0,37],"4":[2,126,39,58,0,1,39],"5":[43,126,38,60,0,0,38],"6":[83,126,38,60,0,0,38],"7":[2,188,32,58,0,1,32],"8":[36,188,37,60,0,0,37],"9":[75,188,38,60,0,0,38]},"path":"Res/UIFont/num-purple.png"}},"tracks":{"TLPiaoXue":{"fps":24,"duration":19,"tracks":[[[0.0,0.1],[2.0,0.69],[5.0,-0.11],[8.0,0.02],[11.0,-0.11]],[[0.0,255.0],[2.0,186.0],[5.0,255.0],[11.0,255.0],[15.0,242.0],[19.0,0.0]],[[0.99,false]]]},"TLHitColored":{"fps":24,"duration":7,"tracks":[[[0.0,[0,0,0]],[4.0,[0,-255,-255]],[7.0,[0,0,0]]]]}},"source_fences":{"native_animation_certified":false,"max_hp_route_locked":true,"settlement_authorized":false}}
