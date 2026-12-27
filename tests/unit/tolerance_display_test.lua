local T = require("harness")

local function setup(pharma, pictos, level, share)
	local w = { cb = {}, asked = 0, log = {}, dots = {}, wheel = { UpdateItemCell = function() end } }
	w.ui_item = {
		item_description = function() return "text" end,
		build_desc_footer = function(_, _, str) return str .. " \\n" end,
		get_sec_desc = function() return "text" end,
	}
	w.base = { w.ui_item.item_description, w.ui_item.build_desc_footer, w.ui_item.get_sec_desc }
	local ini = {
		section_exist = function() return true end,
		line_exist = function(_, _, key) return key == "icons_texture" or key == "boost_time" or key == "boost_health_restore" or key == "ptd_pictos" and pictos ~= nil end,
		r_string_ex = function(_, _, key) return key == "icons_texture" and "ui\\\\ui_grip_meds" or pictos end,
		r_float_ex = function(_, _, key) return (key == "boost_time" or key == "boost_health_restore") and 10 or nil end,
	}
	local env = T.load_script("pharma_tolerance_display", {
		item_effect_stacking = pharma and {} or false, ui_item = w.ui_item,
		system_ini = function() return ini end,
		game = { translate_string = function(key) return key end },
		printf = function(...) w.log[#w.log + 1] = string.format(...) end,
		ui_patches_mcm = { get = function(key) return ({ tooltip_mode = 1, wheel_dots = true, wheel_min_level = level or 10 })[key] end },
		ui_patches_tolerance = { refresh = function() return true end, get_share = function() return share or 0.55 end },
		ui_mcm = { get = function() w.asked = w.asked + 1 end },
		utils_xml = { get_color = function() return "" end, screen_ratio = function() return 1 end },
		CreateTimeEvent = function(_, _, _, f) w.event = f end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		GetARGB = function() return 0 end,
		CUIStatic = function() local s = {} for _, n in ipairs({ "InitTexture", "SetStretchTexture", "SetTextureColor", "SetWndSize" }) do s[n] = function() end end
			s.Show = function(o, v) o.shown = v end s.SetWndPos = function(o, p) o.pos = p end w.dots[#w.dots + 1] = s return s end,
		haru_quick_action_wheel_mcm = { QConsumableWheelOption = w.wheel },
		RegisterScriptCallback = function(name, f) w.cb[name] = f end,
	})
	env.on_game_start()
	w.item = { section = function() return "medkit" end }
	return w
end

T.test("without Pharmacokinetics nothing is hooked and MCM is not asked", function()
	local w = setup(false)
	T.eq(w.ui_item.item_description, w.base[1])
	T.eq(w.ui_item.build_desc_footer, w.base[2])
	T.eq(w.ui_item.get_sec_desc, w.base[3])
	T.eq(w.ui_item.item_description(w.item), "text")
	T.eq(next(w.cb), nil) T.eq(w.asked, 0) T.eq(#w.log, 1)
end)

T.test("with it a medicine gets its tolerance line", function()
	local w = setup(true)
	local text = w.ui_item.item_description(w.item)
	T.ok(text:find("ptd_tt_tolerance ptd_name_0: ", 1, true) and text:find("50%", 1, true), text)
	T.ok(w.cb.actor_on_first_update, "first update")
	T.eq(#w.log, 0)
end)

-- 0.8.0 before release: D.O.G.M.A. puts its function back at every pause menu, on top of our first hook only
T.test("section tooltips keep one tolerance line when another mod reinstalls its hook", function()
	local w = setup(true)
	local ui = w.ui_item
	local base = ui.get_sec_desc
	local function other(sec) return "header " .. base(sec) end
	local function check(when)
		local _, n = ui.get_sec_desc("medkit"):gsub("ptd_name_0", "")
		T.eq(n, 1, when)
	end
	check("at game start")
	ui.get_sec_desc = other
	w.cb.actor_on_first_update()
	T.eq(w.event(), true)
	check("after the first update")
	ui.get_sec_desc = other
	check("after the pause menu")
end)

T.test("wheel dots: under the pictogram of the effect, else in a row under the cell", function()
	local function dot_of(pictos)
		local w = setup(true, pictos)
		w.cb.actor_on_first_update()
		local cell = { GetWidth = function() return 100 end, GetHeight = function() return 100 end, AttachChild = function() end }
		w.wheel.UpdateItemCell({ section = "medkit", GetCellItem = function() return { cell = cell } end })
		T.eq(#w.log, 1, w.log[2]) -- "patched"
		T.eq(#w.dots, 1) T.eq(w.dots[1].shown, true)
		return w.dots[1].pos
	end
	T.eq(dot_of(nil).x, 84) T.eq(dot_of(nil).y, 100.5)                      -- GRIP medkit: red cross at 85.5
	T.eq(dot_of("ui_grip, c20 h40 h60").x, 38.5)                            -- the white plus wins, the first of two
	T.eq(dot_of("ui_grip, t20").y, 101) T.eq(dot_of("ui_grip, t20").x, 48.5) -- no pictogram for it
end)

T.test("wheel dots: a dot at full tolerance with every level, also with the 100 older versions allowed", function()
	for _, level in ipairs({ 0, 99, 100 }) do
		local w = setup(true, nil, level, 0.1)
		w.cb.actor_on_first_update()
		local cell = { GetWidth = function() return 100 end, GetHeight = function() return 100 end, AttachChild = function() end }
		w.wheel.UpdateItemCell({ section = "medkit", GetCellItem = function() return { cell = cell } end })
		T.eq(w.dots[1].shown, true, level)
	end
end)

return T.run()
