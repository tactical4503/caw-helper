class_name Effect
extends Resource
## One thing an ability does. `op` names a routine in Powers (_op_hold, _op_zone and so on); `args` are its numbers.
## Any number written as [low, high] follows how long a charged ability was held.
@export var op := ""
@export var args := {}
