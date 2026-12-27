class_name ConditionInstance
extends Resource
## One condition placed on one item: which condition, where, and how severe.
## This is authored data, describing the item as it arrives. Changes made by
## treatment are recorded in GameState, never written back here.

@export var condition: ConditionDefinition
## 0 shows nothing; 1 is the condition at its worst.
@export_range(0.0, 1.0, 0.01) var severity: float = 0.5
## Where on the item the condition is placed (conditions_reference.md,
## "Placement"). ShapeMask implements "edges" and "overall" so far; noise and map masks
## cover the whole item.
@export_enum("overall", "edges", "corners", "lower_half", "upper_half", "scattered", "single_spot")
var region: String = "overall"
## Varies the mask so the same condition looks different on each item.
## Fixed per campaign case, so the item looks the same on every playthrough;
## random in infinite mode.
@export var layout_seed: int = 0
## Where the record says this item had this condition, e.g.
## "SAAM blog, Spring Cleaning for Alice Pike Barney (2011)". Severity and
## placement are authored; the condition's presence is sourced.
@export_multiline var source: String
