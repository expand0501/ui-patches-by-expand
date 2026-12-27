local T = require("harness")

-- a bar that dies with its HUD, like the engine's
local function new_bar()
	local bar = { writes = 0 }
	function bar:SetProgressPos(pos)
		if self.dead then error("write to a deleted bar") end
		self.pos, self.writes = pos, self.writes + 1
	end
	return bar
end

local function setup(share, stacking)
	local w = { cb = {}, now = 1000, share = share or 1, inventory = {} }
	local function register(n, f) w.cb[n] = f end
	w.bhs = { progress_health = new_bar(), preview = { health = {}, bonus = {} }, health = {}, timedhp = {}, maxhp = {} }
	local items = { medkit = { eat_health = 0.1, boost_health_restore = 0.001, boost_time = 10 }, bandage = { eat_health = 0.05 }, vodka = {} }
	local tolerance = T.load_script("ui_patches_tolerance", {
		time_global = function() return w.now end, printf = function(...) w.log = string.format(...) end,
		item_effect_stacking = share and { tolerance_dump = function()
			w.dumps = (w.dumps or 0) + 1
			return "t0(boost_health_restore)=12.4 f=" .. w.share .. " win=1 t5(boost_radiation_protection)=no U_t (no tolerance)"
		end } or false,
	})
	local env = T.load_script("bhs_use_preview", {
		ui_inventory = w.inventory, zzz_player_injuries = w.bhs, ui_patches_tolerance = tolerance, RegisterScriptCallback = register,
		ui_patches_mcm = { get = function() return w.enabled ~= false end },
		item_effect_stacking = share and {} or false,
		ui_mcm = { get = function(path) w.asked = true if path == "item_effect_stacking/enabled" then return stacking end end },
		ini_sys = { r_float_ex = function(_, s, k) return items[s][k] end },
		level = { get_time_factor = function() return 10 end },
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		time_global = function() return w.now end,
	})
	env.on_game_start()
	w.tolerance = tolerance
	w.hud_update = function(health) if not w.hud_off then w.bhs.progress_health:SetProgressPos(health * 100) end end
	w.item = { id = function() return 7 end, section = function() return "medkit" end }
	return w
end

local function near(a, b) T.ok(math.abs(a - b) < 0.001, tostring(a) .. " ~= " .. tostring(b)) end

T.test("hover shows the gain, leaving gives the bar back to BHS", function()
	local w = setup()
	local bar = w.bhs.progress_health
	w.cb.ActorMenu_on_item_focus_receive(w.item)
	w.hud_update(0.5)
	near(bar.pos, 70)
	w.cb.ActorMenu_on_item_focus_lost(w.item)
	T.eq(w.bhs.progress_health, bar)
	w.hud_update(0.5)
	near(bar.pos, 50)
end)

T.test("no lost focus from the inventory: the preview stops off the item and comes back on it", function()
	local w = setup()
	local bar = w.bhs.progress_health
	local other = { id = function() return 8 end, section = function() return "vodka" end }
	local cells = { actor_bag = { [3] = w.item }, actor_mags = { [3] = other } }
	for _, cc in pairs(cells) do cc.GetObj = function(self, i) return self[i] end end
	w.inventory.GUI = { found_cell = true, hover = { bag = "actor_bag", idx = 3 }, CC = cells, IsShown = function() return w.shown ~= false end }
	local function shows(pos)
		w.now = w.now + 250
		w.cb.actor_on_update()
		w.hud_update(0.5)
		near(bar.pos, pos)
	end
	w.cb.ActorMenu_on_item_focus_receive(w.item)
	shows(70)
	w.inventory.GUI.found_cell = false -- out of the grid
	shows(50)
	w.inventory.GUI.found_cell = true
	shows(70)
	w.inventory.GUI.hover.bag = "actor_mags" -- same cell number in another container
	shows(50)
	w.inventory.GUI.hover.bag = "actor_bag"
	shows(70)
	cells.actor_mags[3] = { id = function() return 9 end, section = function() return "bandage" end }
	w.inventory.GUI.hover.bag = "actor_mags" -- the inventory reports nothing: same cell number
	shows(55)
	w.inventory.GUI.hover.bag = "actor_bag"
	shows(70)
	w.cb.actor_on_item_use() -- used: the real health at once
	w.hud_update(0.5)
	near(bar.pos, 50)
	cells.actor_bag[3] = { id = function() return 10 end, section = w.item.section } -- the next one of the stack
	shows(70)
	bar.dead = true -- BHS rebuilt its display
	bar = new_bar()
	w.bhs.progress_health = bar
	shows(70)
	w.enabled = false
	w.cb.on_option_change()
	shows(50)
	w.enabled = true
	w.cb.on_option_change()
	shows(70)
	w.shown = false -- closed: ActorMenu_on_mode_changed ends the preview, nothing brings it back
	w.cb.ActorMenu_on_mode_changed()
	shows(50)
end)

T.test("a bar BHS has deleted is never written to", function()
	local w = setup()
	local bar = w.bhs.progress_health
	w.cb.ActorMenu_on_item_focus_receive(w.item)
	w.hud_update(0.5)
	bar.dead, w.hud_off = true, true -- HUD switched off while hovering
	w.cb.ActorMenu_on_item_focus_lost(w.item)
	w.cb.ActorMenu_on_item_focus_receive(w.item) -- hover again with the HUD off
	w.cb.ActorMenu_on_item_focus_lost(w.item)
	w.cb.ActorMenu_on_item_focus_receive(w.item)
	local fresh = new_bar() -- HUD back: BHS makes a new bar
	w.bhs.progress_health, w.hud_off = fresh, false
	w.cb.ActorMenu_on_item_focus_lost(w.item)
	T.eq(w.bhs.progress_health, fresh)
	w.hud_update(0.5)
	near(fresh.pos, 50)
end)

T.test("tolerance shortens healing over time only, and only with stacking on", function()
	for _, case in ipairs({ { 0.5, true, 65 }, { 0.1, nil, 61 }, { 0.5, false, 70 }, { nil, true, 70 } }) do
		local w = setup(case[1], case[2])
		local bar = w.bhs.progress_health
		w.cb.ActorMenu_on_item_focus_receive(w.item)
		w.hud_update(0.5)
		near(bar.pos, case[3])
		T.eq(w.asked, case[1] and true or nil) -- without Pharmacokinetics its option is not read
	end
end)

T.test("tolerance data: cached for a moment, read again after a clock reset, full share when unknown", function()
	local w = setup(0.5)
	near(w.tolerance.get_share(0), 0.5) T.eq(w.tolerance.get_share(5), 1) T.eq(w.dumps, 1)
	w.share, w.now = 0.25, 1300
	near(w.tolerance.get_share(0), 0.25)
	w.share, w.now = 1, 10
	T.eq(w.tolerance.get_share(0), 1) T.eq(w.dumps, 3)
end)

return T.run()
