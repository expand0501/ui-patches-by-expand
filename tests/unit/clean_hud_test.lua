-- Clean Hide HUD: what is hidden with hud_draw off, and that only that comes back
local T = require("harness")

local function window(shown, x)
	local w = { shown = shown, x = x or 0, y = 0 }
	function w:IsShown() return self.shown end
	function w:Show(v) self.shown = v end
	function w:GetWndPos() return { x = self.x, y = self.y } end
	function w:SetWndPos(p) self.x, self.y = p.x, p.y end
	return w
end

local function load()
	local g = { draw = true, on = true, now = 0, news = window(true, -13), bar = window(true), gone = window(false),
		patch = window(true), off = window(false), calls = {} }
	local statics = { bhs_health_bar_43 = g.bar, bar_disguise = g.gone }
	g.statics = statics
	local M = T.load_script("uip_clean_hud", {
		-- the script reads the modules from _G by name
		ui_patches_mcm = { get = function() return g.on end },
		get_console = function() return { get_bool = function() return g.draw end } end,
		get_hud = function() return { GetCustomStatic = function(_, n)
			local w = statics[n]
			return w and { wnd = function() return w end }
		end } end,
		time_global = function() return g.now end,
		ActorMenu = { get_messages_menu = function() return g.news end },
		vector2 = function() return { set = function(self, x, y) self.x, self.y = x, y return self end } end,
		RegisterScriptCallback = function(name, f) g.calls[name] = f end,
	})
	-- the script looks the modules up with rawget(_G, name); here _G is the script's environment
	M.factionid_hud_mcm, M.actor_status = { HUD = g.patch }, { HUD = g.off }
	g.M = M
	M.on_game_start()
	function g.tick() g.now = g.now + 100 g.calls.actor_on_update() end
	return g
end

T.test("hidden with the HUD, shown again with it", function()
	local g = load()
	g.draw = false
	g.tick()
	T.eq(g.bar.shown, false)
	T.eq(g.patch.shown, false)
	T.eq(g.news.x, 4987)
	g.tick()
	T.eq(g.news.x, 4987)
	g.draw = true
	g.tick()
	T.eq(g.bar.shown, true)
	T.eq(g.patch.shown, true)
	T.eq(g.news.x, -13)
	T.eq(g.gone.shown, false)
	T.eq(g.off.shown, false)
end)

T.test("switched off in MCM while hidden: everything comes back", function()
	local g = load()
	g.draw = false
	g.tick()
	g.on = false
	g.tick()
	T.eq(g.patch.shown, true)
	T.eq(g.news.x, -13)
end)

T.test("the message window moved back by another script is moved away again", function()
	local g = load()
	g.draw = false
	g.tick()
	g.news.x = -13
	g.tick()
	T.eq(g.news.x, 4987)
end)

T.test("the game's on-screen text: hidden, also a message that comes later", function()
	local g = load()
	g.draw = false
	g.tick()
	local late = window(true)
	g.statics.gameplay_notification = late
	g.tick()
	T.eq(late.shown, false)
	g.draw = true
	g.tick()
	T.eq(late.shown, true)
end)

T.test("a load restores", function()
	local g = load()
	g.draw = false
	g.tick()
	g.calls.actor_on_net_destroy()
	T.eq(g.patch.shown, true)
	T.eq(g.news.x, -13)
end)

T.test("the ammo check popup is closed, not hidden, and stays closed", function()
	local g = load()
	local popup = window(true)
	g.M.mag_check_ui = { HUD = popup, close_hud = function() g.closed = true popup.shown = false end }
	g.draw = false
	g.tick()
	T.eq(g.closed, true)
	g.draw = true
	g.tick()
	T.eq(popup.shown, false)
end)

return T.run()
