-- The MCM page: headings, settings that hide with their switch, the Default button. The window is a small copy of what MCM's
-- Reset_opt, CacheValue and GetCurrentValue do with preconditions and on_selection_functor.
local T = require("harness")

local PATCHES = { "modxml_uip_health_hud", "bhs_use_preview", "ui_wearable_slots", "ui_mag_slots", "zzz_xp_no_grenade_names",
	"zzz_xp_camo_icon_pos", "pharma_tolerance_display", "modxml_uip_message_bg", "transition_hud_fade", "loadscreen", "uip_fps_counter",
	"uip_craft_marks", "uip_mcm_tab_mcm", "uip_save_name" }

-- hidden while the counter is off (its default)
local SUB_FPS = { fps_current = true, fps_avg = true, fps_low = true, fps_frametime = true, fps_corner = true, fps_size = true }

local function open(installed, saved)
	local on_menu
	local env = { ui_mcm = { get = function(path) return saved and saved[path:match("/(.+)$")] end },
		RegisterScriptCallback = function(name, f) if name == "main_menu_on_init" then on_menu = f end end }
	for _, name in ipairs(PATCHES) do env[name] = false end
	for _, name in ipairs(installed) do env[name] = { uip_loadscreen = true } end
	local M = T.load_script("ui_patches_mcm", env)
	local tree = M.on_mcm_load()
	local d = { last_path = "ui_patches", last_curr_tree = tree, pending = {}, draws = 0, scroll_opt = {
		GetCurrentScrollPos = function() return 7 end, SetScrollPos = function(self, pos) self.pos = pos end } }
	function d:GetCurrentValue(_, key)
		if self.pending[key] ~= nil then return self.pending[key] end
		return saved and saved[key]
	end
	function d:CacheValue(key, value)
		self.pending[key] = value
		local o = self.option[key]
		if o.on_selection_functor then o.on_selection_functor[1]("ui_patches", key, value, o) end
	end
	function d:Reset_opt(page, _, flags)
		self.draws = self.draws + 1
		assert(self.draws < 10, "endless redraw")
		self.shown, self.order = {}, {}
		for _, o in ipairs(page.gr) do
			local p = o.precondition
			if not p or p[1](unpack(p, 2)) then
				self.shown[o.id] = true
				self.order[#self.order + 1] = o.id
				if flags and flags.def and o.def ~= nil then self:CacheValue(o.id, o.def) end
			end
		end
	end
	d.option = {}
	for _, o in ipairs(tree.gr) do
		T.ok(not d.option[o.id], "id used twice: " .. o.id)
		d.option[o.id] = o
	end
	on_menu({ mcm_dlg = d })
	d:Reset_opt(tree)
	d.draws = 0
	return d, M
end

T.test("everything installed: each default has its option, five headings, no marker line", function()
	local d, M = open(PATCHES)
	local n = 0
	for key, def in pairs(M.DEFAULTS) do
		T.eq(d.option[key] and d.option[key].def, def, key)
		T.eq(d.shown[key] or false, not (key == "message_bg_align" or key == "message_bg_strength" or SUB_FPS[key]), key .. " is shown")
	end
	for _, o in ipairs(d.order) do if d.option[o].type == "title" then n = n + 1 end end
	T.eq(n, 5)
	T.ok(not d.shown.drawn)
end)

T.test("no heading without a patch under it", function()
	T.eq(table.concat(open({ "transition_hud_fade" }).order, " "), "title credits sec_screen transition_fade")
	T.eq(table.concat(open({}).order, " "), "title credits")
end)

T.test("a switch hides and shows its settings at once and keeps the scroll position", function()
	local d = open(PATCHES)
	for switch, settings in pairs({ health_hud = { "health_hud_plate", "health_hud_radiation", "health_hud_warnings" }, mag_slots = { "mag_slot_size" },
		wheel_dots = { "wheel_min_level" }, message_bg = { "message_bg_strength", "message_bg_align" } }) do
		for _, on in ipairs({ false, true }) do
			d.draws = 0
			d:CacheValue(switch, on)
			T.eq(d.draws, 1, switch)
			T.eq(d.scroll_opt.pos, 7)
			for _, id in ipairs(settings) do T.eq(d.shown[id] or false, on, id) end
		end
	end
	d:CacheValue("mag_slots", false)
	T.ok(d.shown.mag_caliber, "the caliber setting also works in the inventory")
end)

T.test("a saved off switch hides its settings when the page opens", function()
	local d = open(PATCHES, { health_hud = false })
	T.ok(d.shown.health_hud and not d.shown.health_hud_plate and d.shown.health_preview)
end)

T.test("Default resets hidden settings too, in one drawing", function()
	local d, M = open(PATCHES, { health_hud = false, health_hud_plate = 80 })
	d:Reset_opt(d.last_curr_tree, nil, { def = true })
	T.eq(d.draws, 1)
	-- the settings of a switch that is off by default stay as they are, like every hidden option in MCM
	for key, def in pairs(M.DEFAULTS) do
		if key ~= "message_bg_align" and key ~= "message_bg_strength" and not SUB_FPS[key] then T.eq(d.pending[key], def, key) end
	end
end)

T.test("another page is not redrawn", function()
	local d = open(PATCHES)
	d.last_path = "other"
	d:CacheValue("health_hud", false)
	T.eq(d.draws, 0)
end)

T.run()
