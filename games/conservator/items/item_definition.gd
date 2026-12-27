class_name ItemDefinition
extends Resource
## One object that can come to the bench: what it is, its base image, and the
## conditions it arrives with.
## The base image is the clean, post-treatment photograph. The conditions'
## overlays recreate the object's state before treatment, and treatment
## removes them to reveal the photograph again.

## e.g. &"vos_alice_barney". Matches the base image's file name.
@export var id: StringName
@export var title: String
@export var creator: String
## As the holding museum gives it, e.g. "1894" or "c. 1900".
@export var date: String
## e.g. "Oil on canvas".
@export var medium: String
## Same text as the base image's attribution_text in ASSET_LOG.csv.
@export_multiline var credit_line: String
@export var base_image: Texture2D
@export var conditions: Array[ConditionInstance] = []
## Color of every crack-style condition on this item (craquelure, cupped
## cracking, flaking paint), so they read as one network: e.g. cream where
## cracks open to the ground, dark brown where they hold dirt. Multiplied
## with the condition's overlay texture (the ground), so white gives cream
## cracks that match paint losses.
@export var crack_color := Color(0.16, 0.12, 0.09)
