extends Control
## Sandbox for the crack-style conditions (craquelure, cupped cracking,
## flaking paint) on the Vos base image. Not part of the game.
## Shows the same conditions on two copies of the painting with different
## crack colors, to compare a cream crack style with a dark one. The controls
## on the right change both copies; each copy has its own color picker.

const BASE_IMAGE := preload("res://games/conservator/assets/art/vos_alice_barney.jpg")
const CONDITION_PATHS: Array[String] = [
	"res://games/conservator/conditions/craquelure.tres",
	"res://games/conservator/conditions/cupped_cracking.tres",
	"res://games/conservator/conditions/flaking_paint.tres",
]
const REGIONS: Array[String] = [ShapeMask.OVERALL, ShapeMask.EDGES]
## White shows the ground texture as it is (cream, matching paint losses);
## dark brown is a crack holding dirt.
const CRACK_COLORS: Array[Color] = [Color(1, 1, 1), Color(0.16, 0.12, 0.09)]
const DEFAULT_SEED := 1894

## Shared by both copies, so one slider changes both.
var _instances: Array[ConditionInstance] = []
var _views: Array[ItemView] = []


func _ready() -> void:
	for path in CONDITION_PATHS:
		var instance := ConditionInstance.new()
		instance.condition = load(path)
		instance.region = ShapeMask.OVERALL
		instance.severity = 0.6 if _instances.is_empty() else 0.0
		_instances.append(instance)
	_set_seeds(DEFAULT_SEED)

	var layout := HBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 16)
	add_child(layout)

	for color in CRACK_COLORS:
		layout.add_child(_make_copy(color))
	layout.add_child(_make_controls())


func _make_copy(color: Color) -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var item := ItemDefinition.new()
	item.id = &"vos_alice_barney"
	item.base_image = BASE_IMAGE
	item.crack_color = color
	item.conditions.assign(_instances)

	var picker := ColorPickerButton.new()
	picker.text = "Crack color"
	picker.color = color
	picker.edit_alpha = false
	column.add_child(picker)

	var view := ItemView.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.item = item
	column.add_child(view)
	_views.append(view)

	# Rebuilds the copy once the picker closes, not on every drag step.
	picker.popup_closed.connect(func() -> void:
		item.crack_color = picker.color
		view.item = item)
	return column


func _make_controls() -> Control:
	var panel := VBoxContainer.new()
	panel.custom_minimum_size.x = 280

	for instance in _instances:
		var title := Label.new()
		title.text = instance.condition.display_name
		panel.add_child(title)

		var row := HBoxContainer.new()
		var slider := HSlider.new()
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = instance.severity
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var value_label := Label.new()
		value_label.custom_minimum_size.x = 48
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.text = "%.2f" % instance.severity
		row.add_child(slider)
		row.add_child(value_label)
		panel.add_child(row)

		var region := OptionButton.new()
		for region_name in REGIONS:
			region.add_item(region_name)
		region.select(REGIONS.find(instance.region))
		panel.add_child(region)

		slider.value_changed.connect(func(value: float) -> void:
			instance.severity = value
			value_label.text = "%.2f" % value
			for view in _views:
				view.set_severity(instance, value))
		region.item_selected.connect(func(index: int) -> void:
			instance.region = REGIONS[index]
			for view in _views:
				view.rebuild_layer(instance))

	var seed_label := Label.new()
	seed_label.text = "Seed"
	panel.add_child(seed_label)
	var seed_box := SpinBox.new()
	seed_box.max_value = 99999
	seed_box.value = DEFAULT_SEED
	seed_box.value_changed.connect(func(value: float) -> void:
		_set_seeds(int(value))
		for instance in _instances:
			for view in _views:
				view.rebuild_layer(instance))
	panel.add_child(seed_box)
	return panel


## Each condition gets a different seed, so their shapes don't line up.
func _set_seeds(value: int) -> void:
	for i in _instances.size():
		_instances[i].layout_seed = value + i * 101
