class_name ShapeMask
extends RefCounted
## Builds a distribution mask by stamping shape images into an item-sized
## image, following a region preset. Shapes keep their color as well as their
## alpha: the paint loss shader reads only alpha, while the crack shader also
## reads color (dark crack, soft shadow, light highlight).
## Severity sets how many shapes are placed and how large; the seed makes the
## layout repeatable (fixed per campaign case, random in infinite mode).

const EDGES := "edges"
const OVERALL := "overall"

## How shapes meet the item's edge in the edges region.
enum EdgeFit {
	FLAT_SIDE, ## Shapes drawn with a flat side along the bottom of their canvas, turned to lie against the edge (paint loss edge shapes).
	CROPPED, ## Any shape, placed across the edge in any orientation and cut off by it.
}

## Severity scales stamp size from the first value (low) to the second (high).
const SEVERITY_SIZE_SCALE := Vector2(0.7, 1.1)

## Feathered copies of shapes, made once per shape and feather amount.
static var _feather_cache := {}


## shape_size: smallest and largest stamp, as fractions of the item's short side.
## density: stamps at full severity, per short-side length of edge (edges) or
## per short-side square of area (overall).
## feather: fades each shape out toward a round edge over this fraction of its
## radius (0 = no fade), for textures that fill their whole canvas.
static func build(shapes: Array[Texture2D], size: Vector2i, region: String, layout_seed: int,
		severity: float, shape_size := Vector2(0.06, 0.15), density := 5.0,
		edge_fit := EdgeFit.FLAT_SIDE, feather := 0.0) -> ImageTexture:
	var mask := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	if severity > 0.0 and not shapes.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = layout_seed
		match region:
			EDGES:
				_stamp_edges(mask, shapes, rng, severity, shape_size, density, edge_fit, feather)
			OVERALL:
				_stamp_overall(mask, shapes, rng, severity, shape_size, density, feather)
			_:
				push_warning("ShapeMask: unknown region preset '%s'" % region)
	return ImageTexture.create_from_image(mask)


static func _stamp_edges(mask: Image, shapes: Array[Texture2D], rng: RandomNumberGenerator,
		severity: float, shape_size: Vector2, density: float, edge_fit: EdgeFit, feather: float) -> void:
	var width := mask.get_width()
	var height := mask.get_height()
	var short_side := mini(width, height)

	# Sides in order: bottom, left, top, right.
	for side in 4:
		var edge_length := width if side % 2 == 0 else height
		var count := roundi(severity * density * edge_length / short_side)
		for i in count:
			var stamp := _shape_image(shapes[rng.randi() % shapes.size()], feather)
			if rng.randf() < 0.5:
				stamp.flip_x()
			var stamp_size := _stamp_size(rng, short_side, severity, shape_size)
			stamp.resize(stamp_size, stamp_size, Image.INTERPOLATE_TRILINEAR)
			var along := rng.randi_range(-stamp_size / 4, edge_length - stamp_size * 3 / 4)

			var position: Vector2i
			if edge_fit == EdgeFit.CROPPED:
				_rotate_quarters(stamp, rng.randi_range(0, 3))
				# The stamp's center sits up to a quarter of its size either
				# side of the edge, so the edge cuts off about half of it.
				var inset := stamp_size / 2 - rng.randi_range(-stamp_size / 4, stamp_size / 4)
				match side:
					0:
						position = Vector2i(along, height - inset)
					1:
						position = Vector2i(inset - stamp_size, along)
					2:
						position = Vector2i(along, inset - stamp_size)
					3:
						position = Vector2i(width - inset, along)
			else:
				# Turn the flat side to lie against this edge.
				match side:
					0:
						position = Vector2i(along, height - stamp_size)
					1:
						stamp.rotate_90(CLOCKWISE)
						position = Vector2i(0, along)
					2:
						stamp.rotate_180()
						position = Vector2i(along, 0)
					3:
						stamp.rotate_90(COUNTERCLOCKWISE)
						position = Vector2i(width - stamp_size, along)
			_blend_clipped(mask, stamp, position)


## Scatters shapes across the whole item, in any orientation. Shapes near the
## sides hang over and are cut off.
static func _stamp_overall(mask: Image, shapes: Array[Texture2D], rng: RandomNumberGenerator,
		severity: float, shape_size: Vector2, density: float, feather: float) -> void:
	var width := mask.get_width()
	var height := mask.get_height()
	var short_side := mini(width, height)
	var area := float(width * height) / (short_side * short_side)
	var count := roundi(severity * density * area)
	for i in count:
		var stamp := _shape_image(shapes[rng.randi() % shapes.size()], feather)
		if rng.randf() < 0.5:
			stamp.flip_x()
		_rotate_quarters(stamp, rng.randi_range(0, 3))
		var stamp_size := _stamp_size(rng, short_side, severity, shape_size)
		stamp.resize(stamp_size, stamp_size, Image.INTERPOLATE_TRILINEAR)
		var position := Vector2i(rng.randi_range(-stamp_size / 2, width - stamp_size / 2),
				rng.randi_range(-stamp_size / 2, height - stamp_size / 2))
		_blend_clipped(mask, stamp, position)


static func _stamp_size(rng: RandomNumberGenerator, short_side: int, severity: float, shape_size: Vector2) -> int:
	var fraction := rng.randf_range(shape_size.x, shape_size.y)
	return maxi(1, roundi(short_side * fraction * lerpf(SEVERITY_SIZE_SCALE.x, SEVERITY_SIZE_SCALE.y, severity)))


static func _rotate_quarters(image: Image, quarters: int) -> void:
	match quarters:
		1:
			image.rotate_90(CLOCKWISE)
		2:
			image.rotate_180()
		3:
			image.rotate_90(COUNTERCLOCKWISE)


## Blends the part of the stamp that lands inside the mask.
static func _blend_clipped(mask: Image, stamp: Image, position: Vector2i) -> void:
	var source := Rect2i(Vector2i.ZERO, stamp.get_size())
	var target := Rect2i(position, stamp.get_size()).intersection(Rect2i(Vector2i.ZERO, mask.get_size()))
	if target.has_area():
		source.position = target.position - position
		source.size = target.size
		mask.blend_rect(stamp, source, target.position)


## A copy of the shape's image, safe to flip, rotate, and resize.
static func _shape_image(shape: Texture2D, feather: float) -> Image:
	if feather <= 0.0:
		return _decoded(shape)
	var key := "%d:%.3f" % [shape.get_instance_id(), feather]
	if not _feather_cache.has(key):
		_feather_cache[key] = _feathered(_decoded(shape), feather)
	return (_feather_cache[key] as Image).duplicate()


static func _decoded(shape: Texture2D) -> Image:
	var image := shape.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


## Scales alpha down from the inscribed circle's inner edge to zero at its rim
## (and beyond, in the corners).
static func _feathered(image: Image, feather: float) -> Image:
	var width := image.get_width()
	var height := image.get_height()
	var data := image.get_data()
	var half := Vector2(width, height) / 2.0
	var inner := 1.0 - feather
	for y in height:
		var dy := (y + 0.5 - half.y) / half.y
		for x in width:
			var dx := (x + 0.5 - half.x) / half.x
			var radius := sqrt(dx * dx + dy * dy)
			if radius > inner:
				var i := (y * width + x) * 4 + 3
				data[i] = int(data[i] * smoothstep(1.0, inner, radius))
	return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, data)
