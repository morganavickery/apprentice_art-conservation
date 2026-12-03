extends Node
## Player preferences and accessibility options: text scaling, color-blind
## modes, captions, reduced motion, volume, auto-advance, and input mapping.
##
## UI and gameplay read from here so preferences apply everywhere.


## Everything SaveSystem needs to restore these preferences. Empty until the
## first preferences are added.
func to_dict() -> Dictionary:
	return {}


## Restores preferences from to_dict() output. Keys that are missing (for
## example, from an older save) keep their defaults.
func from_dict(_data: Dictionary) -> void:
	pass
