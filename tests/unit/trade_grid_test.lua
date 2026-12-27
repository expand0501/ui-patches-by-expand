local T = require("harness")

local function win(y, w, h)
	local o = { y = y, w = w, h = h, shown = true, rect = { x1 = 2048, y1 = 0, x2 = 2996, y2 = 1206 } }
	function o:GetWndPos() return { x = 0, y = self.y } end
	function o:SetWndPos(p) self.y = p.y end
	function o:GetWidth() return self.w end
	function o:GetHeight() return self.h end
	function o:SetWndSize(s) self.w, self.h = s.x, s.y end
	function o:Show(v) self.shown = v end
	function o:IsShown() return self.shown end
	function o:InitTexture(t) self.texture = t end
	function o:GetTextureRect() return self.rect end
	function o:SetTextureRect(r) self.rect = r end
	return o
end

local function setup(small)
	local made = {}
	local env
	local class = { UpdateStyles = function(self) self.seen = self.player_grid.h end }
	-- like the engine: a field a script does not have is looked up as a global, and script names are globals
	local ui_inventory = setmetatable({ UIInventory = class, color_settings = { use_small_icons = small } },
		{ __index = function(_, key) return key == "uip_trade_grid" and env or nil end })
	env = T.load_script("uip_trade_grid", {
		ui_inventory = ui_inventory,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		Frect = function() return { set = function(_, a, b, c, d) return { x1 = a, y1 = b, x2 = c, y2 = d } end } end,
	})
	env.on_game_start()
	env.on_game_start() -- a load with -keep_lua: patched once
	local size = small and 35 or 41
	local gui = setmetatable({ mode = "trade", player_grid = win(121.5, 355, 603), npc_grid = win(121.5, 355, 603), CC = {
		npc_trade = { grid_size = size, grid_line = 2, prof = win(121, 350, small and 185 or 172) },
		npc_trade_bag = { grid_size = size, grid_line = 2, prof = win(small and 379.75 or 379, 350, small and 333 or 344) },
	}, xml = { InitStatic = function(_, _, parent) made[#made + 1] = parent return win(0, 0, 0) end } }, { __index = class })
	return gui, made
end

T.test("trade: 4 rows above, 8 below, the texture follows; the inventory gets the whole grid back", function()
	local gui, made = setup(false)
	gui:UpdateStyles()
	local grid, lower = gui.player_grid, gui.uip_grid.player.lower
	T.eq(grid.h, 173) T.eq(grid.rect.y2, 346) T.eq(grid.rect.x1, 2048)
	T.eq(lower.y, 258) T.eq(lower.h, 345) T.eq(lower.rect.y1, 516) T.eq(lower.rect.y2, 1206) T.eq(lower.rect.x1, 2048)
	T.eq(lower.texture, "ui_inGame2_actor_menu_grid") T.eq(gui.npc_grid.h, 173)
	gui:UpdateStyles() -- again: UI Rework finds its own size, nothing shrinks
	T.eq(gui.seen, 603) T.eq(grid.h, 173) T.eq(#made, 2)
	gui.mode = "inventory"
	gui:UpdateStyles()
	T.eq(grid.h, 603) T.eq(grid.rect.y2, 1206) T.eq(lower.shown, false)
end)

T.test("small icons: 5 rows above, 9 below", function()
	local gui = setup(true)
	gui:UpdateStyles()
	local lower = gui.uip_grid.npc.lower
	T.eq(gui.npc_grid.h, 186) T.eq(lower.y, 259) T.eq(lower.h, 334) T.eq(lower.texture, "ui_inGame2_actor_menu_grid_small")
end)

T.test("no grid style: nothing is made", function()
	local gui, made = setup(false)
	gui.player_grid.shown, gui.npc_grid.shown = false, false
	gui:UpdateStyles()
	T.eq(#made, 0)
end)

return T.run()
