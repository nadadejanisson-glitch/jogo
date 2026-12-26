extends Node

var selected_class: String = "Mago"
var sound_enabled: bool = true
var fullscreen_enabled: bool = true

func get_class_color() -> Color:
	match selected_class:
		"Tank":
			return Color("#4c9c83")
		"Equilibrado":
			return Color("#d49b4b")
		_:
			return Color("#8c72df")
