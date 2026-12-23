shader_type canvas_item;

// R0.7G3 — local 3D RotationX projection for the legacy split-flap clock.
// The source Timeline still owns position / scale / opacity / angle.
// This shader only changes how RotationX is projected to the 2D canvas.
uniform float angle_deg = 0.0;
uniform float focal_length = 320.0;
uniform vec2 pivot = vec2(0.0, 0.0);

void vertex() {
    vec2 p = VERTEX - pivot;
    float a = radians(angle_deg);
    float c = cos(a);
    float s = sin(a);

    // Rotate around local X axis in virtual 3D space.
    float y3 = p.y * c;
    float z3 = p.y * s;

    // Perspective divide. The clamp keeps the quad stable even if future
    // timelines use a much steeper fold than the current clock.
    float denom = max(48.0, focal_length + z3);
    float persp = focal_length / denom;

    VERTEX = pivot + vec2(p.x * persp, y3 * persp);
}
