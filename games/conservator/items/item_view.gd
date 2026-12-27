class_name ItemView
extends AspectRatioContainer
## Draws an item: its base image with one overlay per condition instance,
## stacked by stratum (structure at the bottom, surface on top).
## Built from an ItemDefinition. Each layer starts at the instance's authored
## severity; set_severity() changes what is shown (for treatment, or a
## sandbox slider) without changing the definition.

## Changing this rebuilds the view.
@export var item: ItemDefinition:
	set(value):
		item = value
		if is_node_ready():
			_build()

## ConditionInstance -> the ColorRect that draws it.
var _layers := {}


func _ready() -> void:
	_build()


## Shows the instance's condition at a different severity (0 to 1).
func set_severity(instance: ConditionInstance, severity: float) -> void:
	var layer := _layers.get(instance) as ColorRect
	if layer == null:
		push_warning("ItemView: no layer for that condition instance")
		return
	(layer.material as ShaderMaterial).set_shader_parameter("severity", severity)
	if instance.condition.mask_kind == ConditionDefinition.MaskKind.SHAPES:
		_rebuild_shape_mask(instance)


func get_severity(instance: ConditionInstance) -> float:
	var layer := _layers.get(instance) as ColorRect
	return (layer.material as ShaderMaterial).get_shader_parameter("severity") if layer else 0.0


func set_layer_visible(instance: ConditionInstance, shown: bool) -> void:
	var layer := _layers.get(instance) as ColorRect
	if layer:
		layer.visible = shown


func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_layers.clear()
	if item == null or item.base_image == null:
		return

	var base_size := item.base_image.get_size()
	ratio = base_size.x / base_size.y

	var base := TextureRect.new()
	base.name = "Base"
	base.texture = item.base_image
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	# Bottom stratum first. Instances on the same stratum keep the order they
	# are listed in the item.
	var stack: Array[ConditionInstance] = []
	for instance in item.conditions:
		if instance and instance.condition:
			stack.append(instance)
	stack.sort_custom(func(a: ConditionInstance, b: ConditionInstance) -> bool:
		if a.condition.stratum != b.condition.stratum:
			return a.condition.stratum < b.condition.stratum
		return item.conditions.find(a) < item.conditions.find(b))

	for instance in stack:
		_add_layer(instance, base_size)


func _add_layer(instance: ConditionInstance, base_size: Vector2) -> void:
	var definition := instance.condition
	if definition.material == null:
		push_warning("ItemView: condition '%s' has no material" % definition.id)
		return

	# Each instance gets its own copy, so severity and mask on one item don't
	# change the shared definition or other items.
	var layer_material := definition.material.duplicate() as ShaderMaterial
	var overlay := layer_material.get_shader_parameter("overlay_texture") as Texture2D
	# Repeat the overlay so its detail is the same size on every item.
	layer_material.set_shader_parameter("tile_count", base_size / (overlay.get_size() if overlay else base_size))
	layer_material.set_shader_parameter("base_texture", item.base_image)
	layer_material.set_shader_parameter("severity", instance.severity)
	# Crack-style shaders all take the item's crack color, so they match.
	if _has_uniform(layer_material.shader, "crack_color"):
		layer_material.set_shader_parameter("crack_color", item.crack_color)

	match definition.mask_kind:
		ConditionDefinition.MaskKind.NOISE:
			if definition.mask_noise:
				var noise := definition.mask_noise.duplicate() as FastNoiseLite
				noise.seed = instance.layout_seed
				var noise_texture := NoiseTexture2D.new()
				noise_texture.noise = noise
				layer_material.set_shader_parameter("mask_texture", noise_texture)
		ConditionDefinition.MaskKind.MAP:
			if definition.mask_map:
				layer_material.set_shader_parameter("mask_texture", definition.mask_map)
				layer_material.set_shader_parameter("mask_tile_count", base_size / definition.mask_map.get_size())
				# Shift the map so the same streaks land differently on each item.
				var rng := RandomNumberGenerator.new()
				rng.seed = instance.layout_seed
				layer_material.set_shader_parameter("mask_offset", Vector2(rng.randf(), rng.randf()))
		ConditionDefinition.MaskKind.SHAPES:
			layer_material.set_shader_parameter("mask_from_alpha", true)

	# Film shaders tint what is already drawn. Godot snapshots the screen only
	# once per frame by itself, so each film layer needs a fresh snapshot that
	# includes the layers below it.
	if _reads_screen(layer_material.shader):
		var snapshot := BackBufferCopy.new()
		snapshot.name = "%sBackBuffer" % String(definition.id).to_pascal_case()
		snapshot.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		add_child(snapshot)

	var layer := ColorRect.new()
	layer.name = String(definition.id).to_pascal_case()
	layer.material = layer_material
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	_layers[instance] = layer

	if definition.mask_kind == ConditionDefinition.MaskKind.SHAPES:
		_rebuild_shape_mask(instance)


## Shapes are placed for a given severity, so they are re-placed whenever it
## changes. Built at half the base image's resolution, which is plenty for a mask.
func _rebuild_shape_mask(instance: ConditionInstance) -> void:
	var layer_material := (_layers[instance] as ColorRect).material as ShaderMaterial
	var size := Vector2i(item.base_image.get_size() / 2.0)
	var definition := instance.condition
	var mask := ShapeMask.build(definition.mask_shapes, size, instance.region,
			instance.layout_seed, layer_material.get_shader_parameter("severity"),
			definition.shape_size, definition.shape_density, definition.shape_edge_fit,
			definition.shape_feather)
	layer_material.set_shader_parameter("mask_texture", mask)


## Re-places an instance's shapes, e.g. after its region changed in a sandbox.
func rebuild_layer(instance: ConditionInstance) -> void:
	if _layers.has(instance) and instance.condition.mask_kind == ConditionDefinition.MaskKind.SHAPES:
		_rebuild_shape_mask(instance)


## True for shaders that read the screen texture (the film shaders).
static func _reads_screen(shader: Shader) -> bool:
	return shader != null and shader.code.contains("hint_screen_texture")


static func _has_uniform(shader: Shader, uniform_name: String) -> bool:
	if shader == null:
		return false
	for uniform in shader.get_shader_uniform_list():
		if uniform.name == uniform_name:
			return true
	return false
