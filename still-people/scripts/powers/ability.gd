class_name Ability
extends Resource
## Something a person can do, as data. Made from tools/abilities.py; Powers runs it, Book decides who may have it.
@export var id := ""
@export var title := ""
@export var icon := ""
@export_multiline var text := ""       ## what it does
@export_multiline var rule := ""       ## what it will not do, or what it costs you
@export var classes := PackedStringArray() ## empty: anybody
@export_enum("regular", "move", "guard", "ult") var slot := "regular"
@export_enum("instant", "charged", "sustained", "toggle", "passive", "summon", "form") var mode := "instant"
@export var cost := 0.0                ## from the class's own gauge
@export var breath := 0.0
@export var wait := 6.0                ## seconds before it can be used again
@export var needs := PackedStringArray() ## Powers.NEEDS
@export_enum("self", "foe", "any", "front", "around", "point", "dead", "set", "pal") var aim := "self"
@export var reach := 0.0
@export var arc := 30.0
@export var time := 0.0                ## how long a charge or a sustained use may last
@export var clip := "use"
@export var sound := "hush"
@export var effects: Array[Effect] = []
@export var branches: Array[Dictionary] = [] ## {n, d, set, add}: two ways it can grow, one at a time
@export var rank := 1                  ## class rank that teaches it
@export var law := ""                  ## one of the older laws: Laws runs it
@export var seen := ""                 ## how a resident who watches would put it
