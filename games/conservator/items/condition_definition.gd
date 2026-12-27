class_name ConditionDefinition
extends Resource
## One kind of condition (surface grime, discolored varnish, paint loss),
## defined once and placed on any number of items by a ConditionInstance.
## Holds what the condition is and how it looks. Where it sits on a given item,
## and how severe it is there, belong to the ConditionInstance.
## Reference: docs/design/conditions_reference.md.

## The painting's physical strata, bottom to top. Each condition lives on one.
## Layers are drawn in this order, and treatment works from the top down.
enum Stratum {
	STRUCTURE = 1, # Lining, stretcher or panel, tacking edges
	SUPPORT, # Canvas or panel: tears, distortion, mold
	GROUND, # Seen only where losses expose it
	PAINT, # Flaking, losses, cracks, abrasion, fading
	LATER_PAINT, # Old retouching, overpaint
	VARNISH, # Discolored varnish, bloom
	SURFACE, # Grime, debris
}

## How the condition's distribution mask is made. Severity then sets how much
## of the mask is covered.
enum MaskKind {
	NOISE, # A generated noise, reseeded per instance (e.g., surface grime)
	MAP, # A tileable library map, shifted per instance (e.g., the varnish application map)
	SHAPES, # Library shapes placed in a region by ShapeMask (e.g., paint losses)
}

## Matches the folder name under assets/conditions/ and the IDs that
## EventBus signals carry, e.g. &"discolored_varnish".
@export var id: StringName
@export var display_name: String
@export var stratum: Stratum = Stratum.SURFACE

@export_group("Description")
@export_multiline var cause: String
## Examination modes that reveal the condition, e.g. &"visible", &"uv",
## &"raking", &"magnification".
@export var revealed_by: Array[StringName] = []
## Treatment IDs, in the order they are normally applied, e.g.
## [&"spot_test", &"surface_cleaning"]. Placeholder until TreatmentStep
## Resources exist (Phase 3); risks and mistreatment will live there.
@export var treatments: Array[StringName] = []
@export_multiline var if_untreated: String

@export_group("Appearance")
## The overlay shader with its tuned look (textures, tint, thickness).
## Shared by every instance: the compositor gives each instance its own copy
## and sets severity and mask on that copy.
@export var material: ShaderMaterial
@export var mask_kind: MaskKind = MaskKind.NOISE
## Used when mask_kind is NOISE.
@export var mask_noise: FastNoiseLite
## Used when mask_kind is MAP.
@export var mask_map: Texture2D
## Used when mask_kind is SHAPES.
@export var mask_shapes: Array[Texture2D] = []
## SHAPES: smallest and largest shape, as fractions of the item's short side,
## before severity (which scales them by 0.7 to 1.1).
@export var shape_size := Vector2(0.06, 0.15)
## SHAPES: shapes placed at full severity, per short-side length of edge
## (edges region) or per short-side square of area (overall region).
@export var shape_density := 5.0
## SHAPES: how shapes meet the item's edge in the edges region.
@export var shape_edge_fit := ShapeMask.EdgeFit.FLAT_SIDE
## SHAPES: fades each shape out toward a round edge over this fraction of its
## radius, for textures that fill their whole canvas (0 = no fade).
@export_range(0.0, 1.0, 0.01) var shape_feather := 0.0
