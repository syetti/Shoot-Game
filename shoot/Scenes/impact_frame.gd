extends CanvasLayer
@onready var rect: ColorRect = $ColorRect

func impact_frame(focus_uv: Vector2 = Vector2(0.5, 0.5), frames: = 3, emitter_color: Color = Color(1, 1, 1, 1)) -> void :
	var mat: = rect.material as ShaderMaterial
	mat.set_shader_parameter("focus_point", focus_uv)
	mat.set_shader_parameter("line_seed", randf())
	mat.set_shader_parameter("dark_color", emitter_color)
	if emitter_color == Color(1, 1, 1, 1):
		mat.set_shader_parameter("dark_color", Color(0, 0, 0, 1))
		mat.set_shader_parameter("invert", false)
	rect.visible = true
	for i in frames:
		mat.set_shader_parameter("speed_lines", i * 0.1)
		mat.set_shader_parameter("line_seed", i * 0.1)
		mat.set_shader_parameter("line_inner_radius", i * 0.1)
		await get_tree().create_timer(1.0 / 60.0, true, false, true).timeout



	rect.visible = false
