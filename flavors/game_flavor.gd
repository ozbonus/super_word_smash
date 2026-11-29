class_name GameFlavor
extends Resource

## A [b]unique[/b] ID used for saving settings.
@export var id: StringName
## The name show to the operator in the flavor selector.
@export var display_name: String
## The title screen of the flavor.
@export var title_screen: PackedScene
## The screen shown after completing the game
@export var finished_screen: PackedScene
## Several levels used for demonstrating how to play the game.
@export var tutorial_levels: Array[PackedScene]
## A series of regular levels that may have their order shuffled.
@export var main_levels: Array[PackedScene]
## An optional set of levels to be played last.
@export var coda_levels: Array[PackedScene]
## Whether the order of the main levels is to be shuffled for each game.
@export var shuffle_main_levels := true