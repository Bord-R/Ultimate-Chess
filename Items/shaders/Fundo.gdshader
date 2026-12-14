shader_type canvas_item;

uniform float alpha : hint_range(0.0, 1.0, 0.1);

const float VEL = 0.5;

void vertex() {
	UV.x += TIME * VEL;
	UV.y -= TIME * VEL;
	
	COLOR.a = alpha;
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
