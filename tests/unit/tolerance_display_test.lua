local T = require("harness")

local function setup(pharma)
	local w = { cb = {}, asked = 0, log = {} }
	w.ui_item = {
		item_description = function() return "text" end,
		build_desc_footer = function(_, _, str) return str .. " \\n" end,
		get_sec_desc = function() return "text" end,
	}
	w.base = { w.ui_item.item_description, w.ui_item.build_desc_footer, w.ui_item.get_sec_desc }
	local ini = {
		section_exist = function() return true end,
		line_exist = function(_, _, key) return key == "boost_time" or key == "boost_health_restore" end,
		r_float_ex = function() return 10 end,
	}
	local env = T.load_script("pharma_tolerance_display", {
		item_effect_stacking = pharma and {} or false, ui_item = w.ui_item,
		system_ini = function() return ini end,
		game = { translate_string = function(key) return key end },
		printf = function(...) w.log[#w.log + 1] = string.format(...) end,
		ui_patches_mcm = { get = function(key) return ({ tooltip_mode = 1, wheel_dots = true, wheel_min_level = 10 })[key] end },
		ui_patches_tolerance = { refresh = function() return true end, get_share = function() return 0.55 end },
		ui_mcm = { get = function() w.asked = w.asked + 1 end },
		utils_xml = { get_color = function() return "" end },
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
	T.ok(text:find("Tolerance to boost_health_restore: ", 1, true) and text:find("50%", 1, true), text)
	T.ok(w.cb.actor_on_first_update, "first update")
	T.eq(#w.log, 0)
end)

return T.run()
