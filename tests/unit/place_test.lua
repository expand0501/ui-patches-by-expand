local T = require("harness")

local function win(x, y, w, h, text_w)
	local o = { x = x, y = y, w = w, h = h, shown = true }
	function o:GetWndPos() return { x = self.x, y = self.y } end
	function o:SetWndPos(p) self.x, self.y = p.x, p.y end
	function o:GetWidth() return self.w end
	function o:GetHeight() return self.h end
	function o:SetWndSize(s) self.w, self.h = s.x, s.y end
	function o:AdjustWidthToText() self.w = text_w end
	function o:IsShown() return self.shown end
	return o
end

-- the script runs in its own environment with stubbed engine names
local function load_patch(off)
	local first_update
	local env = setmetatable({
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		printf = function() end,
		RegisterScriptCallback = function(n, f) if n == "actor_on_first_update" then first_update = f end end,
		ui_patches_mcm = { get = function() return not off end },
		utils_ui = { UICellItem = { Add_Counter = function() end } },
	}, { __index = _G })
	local path = os.getenv("CAMO_SCRIPT")
		or "mods/ui-patches-by-expand/src/gamedata/scripts/zzz_xp_camo_icon_pos.script"
	local chunk = assert(loadfile(path))
	setfenv(chunk, env)
	chunk()
	env.on_game_start()
	first_update()
	return env.utils_ui.UICellItem.Add_Counter
end

local function cell(text_w, path)
	return { path = path, camo_icon = win(90, 40, 10, 12), wpn_name = win(20, 36, 80, 16, text_w) }
end

T.test("dot goes left of the name", function()
	local c = cell(40)
	load_patch()(c)
	T.eq(c.camo_icon.x, 49)
	T.eq(c.camo_icon.y, 37)
	T.eq(c.wpn_name.w, 80)
end)

T.test("dot goes above a name that fills the line", function()
	local c = cell(100)
	load_patch()(c)
	T.eq(c.camo_icon.x, 20)
	T.eq(c.camo_icon.y, 24)
end)

T.test("equipped slot is left alone", function()
	local c = cell(40, "equipment:cont_equ")
	load_patch()(c)
	T.eq(c.camo_icon.x, 90)
end)

T.test("switched off: the dot stays", function()
	local c = cell(40)
	load_patch(true)(c)
	T.eq(c.camo_icon.x, 90)
end)

return T.run()
