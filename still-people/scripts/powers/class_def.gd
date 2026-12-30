class_name ClassDef
extends Resource
## One of the twelve things a person can be. Body, clothes and background are separate: any of them goes with any class.
@export var id := ""
@export var title := ""
@export var icon := ""
@export_multiline var text := ""
@export_multiline var plays := ""      ## how a night with it goes
@export var gauge := {}                ## {n, max, start, fill, d}. fill: using powers raises it, and full is trouble
@export var mods := {}                 ## standing rules, multiplied
@export var traits: Array[Dictionary] = []  ## {id, n, d}
@export var flaw := {}
@export var paths: Array[Dictionary] = []   ## {id, n, d, evos, mods}
@export var clip := ""                 ## how it stands about
@export var tint := "#9080c8"
