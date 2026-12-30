-- FPS Counter: average and 1% low of the last 10 seconds
local T = require("harness")

local function load()
	local env = { ui_patches_mcm = { get = function() return true end }, class = function() return function() end end,
		CUIScriptWnd = {}, uip_fps_hud = {}, game = { translate_string = function(id) return id end } }
	local M = T.load_script("uip_fps_counter", env)
	M.reset()
	return M
end

T.test("steady frames: average and low agree", function()
	local M = load()
	for _ = 1, 500 do M.add_frame(10) end
	T.eq(M.average(), 100)
	T.eq(M.low(), 100)
end)

T.test("1% low shows the slow frames the average hides", function()
	local M = load()
	for _ = 1, 297 do M.add_frame(10) end
	for _ = 1, 3 do M.add_frame(100) end
	T.eq(M.low(), 10)
	T.ok(M.average() > 90)
end)

T.test("frames older than 10 seconds are forgotten", function()
	local M = load()
	for _ = 1, 100 do M.add_frame(100) end
	for _ = 1, 1000 do M.add_frame(10) end
	T.eq(M.average(), 100)
	T.eq(M.low(), 100)
end)

T.test("no frames yet", function()
	local M = load()
	T.eq(M.average(), 0)
	T.eq(M.low(), 0)
end)

T.test("a second Apply leaves one call per frame", function()
	local registered, queue = {}, {}	-- as _g.script: a removed call leaves when it next runs
	local updates = 0
	local hud = { text = { Show = function() end, SetText = function() end } }
	local M = T.load_script("uip_fps_counter", { ui_patches_mcm = { get = function() return true end },
		class = function() return function() end end, CUIScriptWnd = {},
		get_hud = function() return { AddDialogToRender = function() end, RemoveDialogToRender = function() end } end,
		main_hud_shown = function() updates = updates + 1 return true end,
		device = function() return { time_continual = function() return 0 end } end,
		AddUniqueCall = function(f)
			if registered[f] then return end
			registered[f] = true
			queue[#queue + 1] = f
		end,
		RemoveUniqueCall = function(f) registered[f] = nil end })
	M.uip_fps_hud = function() return hud end
	M.apply()
	M.apply()
	for _, f in ipairs(queue) do
		if registered[f] then f() end
	end
	T.eq(updates, 1)
end)

T.run()
