class_name CocosLayoutCompat
extends RefCounted

# Reconstructed directly from assets/Application.lua.
const DESIGN_W: float = 640.0
const DESIGN_H_MIN: float = 960.0
const DESIGN_H_MAX: float = DESIGN_W * (1280.0 / 720.0)

static func design_height_for_frame(frame_w: float, frame_h: float) -> float:
    if frame_w <= 0.0:
        return DESIGN_H_MIN
    var ratio: float = frame_h / frame_w
    ratio = clampf(ratio, DESIGN_H_MIN / DESIGN_W, DESIGN_H_MAX / DESIGN_W)
    return DESIGN_W * ratio

# Supports the expressions actually seen in the legacy XML:
#   100%
#   100%-316
#   100%+20
#   50%
#   590
static func eval_axis(expr: String, parent_extent: float) -> float:
    var s: String = expr.strip_edges().replace(" ", "")
    if s.is_empty():
        return 0.0
    var pct: int = s.find("%")
    if pct < 0:
        return float(s)

    var pct_text: String = s.substr(0, pct)
    var value: float = float(pct_text) * 0.01 * parent_extent
    var rest: String = s.substr(pct + 1)
    if rest.is_empty():
        return value
    if rest.begins_with("+"):
        return value + float(rest.substr(1))
    if rest.begins_with("-"):
        return value - float(rest.substr(1))
    return value

# Convert one Cocos node's anchor-point position into Godot top-left coordinates.
# IMPORTANT: parent_size is the immediate Cocos parent Content, never the global stage
# unless the node is actually a root child.
static func top_left(
    parent_size: Vector2,
    node_size: Vector2,
    relative: String,
    offset: Vector2,
    anchor: Vector2
) -> Vector2:
    var cocos_x: float = 0.0
    var cocos_y: float = 0.0

    match relative:
        "LeftBottom":
            cocos_x = offset.x
            cocos_y = offset.y
        "RightBottom":
            cocos_x = parent_size.x + offset.x
            cocos_y = offset.y
        "Bottom":
            cocos_x = parent_size.x * 0.5 + offset.x
            cocos_y = offset.y
        "LeftTop":
            cocos_x = offset.x
            cocos_y = parent_size.y + offset.y
        "RightTop":
            cocos_x = parent_size.x + offset.x
            cocos_y = parent_size.y + offset.y
        "Top":
            cocos_x = parent_size.x * 0.5 + offset.x
            cocos_y = parent_size.y + offset.y
        "Center":
            cocos_x = parent_size.x * 0.5 + offset.x
            cocos_y = parent_size.y * 0.5 + offset.y
        "Left":
            cocos_x = offset.x
            cocos_y = parent_size.y * 0.5 + offset.y
        "Right":
            cocos_x = parent_size.x + offset.x
            cocos_y = parent_size.y * 0.5 + offset.y
        _:
            cocos_x = offset.x
            cocos_y = offset.y

    return Vector2(
        cocos_x - anchor.x * node_size.x,
        parent_size.y - cocos_y - (1.0 - anchor.y) * node_size.y
    )
