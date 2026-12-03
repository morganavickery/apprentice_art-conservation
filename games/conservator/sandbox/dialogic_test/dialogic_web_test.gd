extends Control
## Throwaway check that a Dialogic timeline runs in the web export.
## Press Start, play through the timeline, and the status label reports
## each signal and the end. Not wired to EventBus: this is scaffolding.

const TIMELINE := "web_test"

@onready var _start_button: Button = $VBox/StartButton
@onready var _status: Label = $VBox/Status


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	Dialogic.signal_event.connect(_on_dialogic_signal)
	Dialogic.timeline_ended.connect(_on_timeline_ended)
	_status.text = "Ready"


func _on_start_pressed() -> void:
	_start_button.disabled = true
	_status.text = "Running"
	print("[web_test] start")
	Dialogic.start(TIMELINE)


func _on_dialogic_signal(argument: Variant) -> void:
	print("[web_test] signal: ", argument)
	_status.text = "Signal: %s" % argument


func _on_timeline_ended() -> void:
	print("[web_test] ended")
	_status.text += " | Done"
	_start_button.disabled = false
