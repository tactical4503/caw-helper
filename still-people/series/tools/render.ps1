# Windows: series\tools\render.ps1 -Scene res://series/episodes/ep1/maintenance_poc.tscn -Out D:\frames\ep1_43 -Fmt 43 -Every 2
# Leaves finished frames alone, so it can be stopped and run again. -Every 2 is a rough preview. -Godot is the path to the Godot 4.8 program.
param([string]$Scene, [string]$Out, [string]$Fmt = "43", [int]$Last = 359, [int]$Every = 1, [string]$Godot = "godot")
$root = Resolve-Path "$PSScriptRoot\..\.."
& $Godot --path $root --rendering-method gl_compatibility --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution 320x240 $Scene -- $Out $Fmt 0 $Last $Every
