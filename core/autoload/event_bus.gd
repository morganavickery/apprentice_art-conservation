extends Node
## Game-wide signals for every meaningful player action (tool used,
## condition identified, help requested, and so on).
##
## Emitters call EventBus.<signal>.emit(...); GameState, mentor rules, and
## Telemetry connect to these signals rather than to each other.
##
## IDs are StringNames that match the id of the related Resource or
## Dialogic file (for example a ConditionDefinition's id), so this script
## stays game-agnostic.


## A case has begun.
signal case_started(case_id: StringName)

## A case has finished. [param outcome] is a short tag, for example
## [code]&"completed"[/code] or [code]&"abandoned"[/code].
signal case_ended(case_id: StringName, outcome: StringName)

## The player used a tool. [param target_id] is what it was used on
## (an item, a region, or a condition); empty if it was not aimed at anything.
signal tool_used(tool_id: StringName, target_id: StringName)

## The player marked a condition as present. Whether that was right is
## for GameState and the mentor rules to judge, not the emitter.
signal condition_identified(condition_id: StringName)

## The player asked for help. [param source_id] is who or what was asked
## (the mentor, the case file); [param topic_id] is the question.
signal help_requested(source_id: StringName, topic_id: StringName)

## The player picked a dialogue option. [param timeline_id] is the Dialogic
## timeline; [param choice_id] is the argument of the timeline's Signal event.
signal dialogue_choice_made(timeline_id: StringName, choice_id: StringName)
