-- Usage: lune run tests/run.luau [place file] [suite]   (no suite = all three, one after another)
local process = require("@lune/process")
local Engine = require("./engine")
local place = process.args[1] or "build/WARGROUNDS.rbxl"
local passed, failed = 0, 0
local function check(name, fn)
	local ok, err = xpcall(fn, function(e)
		return debug.traceback(tostring(e), 2)
	end)
	if ok then
		passed += 1
		print(`  ok    {name}`)
	else
		failed += 1
		print(`  FAIL  {name}\n        {string.gsub(err, "\n", "\n        ")}`)
	end
end
Engine.boot(place)
local suites = if process.args[2] then { process.args[2] } else { "hotel", "sim", "multiplayer" }
for _, suite in suites do
	print(`\n{suite}`)
	local ok, tests = pcall(require, `./{suite}`)
	if not ok then
		print(tests)
		failed += 1
	else
		tests(Engine, check)
	end
end
print(`\n{passed} passed, {failed} failed`)
process.exit(if failed > 0 then 1 else 0)
