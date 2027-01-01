-- Context Menu Overhaul inside UI Patches: the switch off leaves the game's menu alone, and the settings come from our page.
local T = require("harness")

local function setup(saved)
	local calls = { props = 0, fill = 0, add = 0, update = 0, wpo = 0 }
	local cell = {
		FillList = function() calls.fill = calls.fill + 1 end,
		AddItemToList = function() calls.add = calls.add + 1 end,
		Update = function() calls.update = calls.update + 1 end,
	}
	local inventory = { InitProperties = function() calls.props = calls.props + 1 end }
	local M = T.load_script("context_menu_overhaul", {
		ini_file_ex = function() return {} end,
		context_menu_overhaul_utils = {},
		ui_patches_mcm = { DEFAULTS = { cmo = true, cmo_hide_gift = true, cmo_colors = false },
			get = function(id) return saved[id] end },
		ui_inventory = { UIInventory = inventory },
		utils_ui = { UICellProperties = cell },
		context_menu_overhaul_wpo = { highlight = function() calls.wpo = calls.wpo + 1 return true end,
			clear = function() end, patch = function() end },
		RegisterScriptCallback = function() end,
	})
	M.on_game_start()
	return M, cell, inventory, calls
end

T.test("settings are read from the UI Patches page", function()
	local M = setup({ cmo = false, cmo_hide_gift = false, cmo_colors = true })
	T.eq(M.settings.on, false)
	T.eq(M.settings.hide_gift, false)
	T.eq(M.settings.use_colors, true)
	T.ok(M.uip_cmo)
end)

T.test("switched off, each hook only calls the game", function()
	local M, cell, inventory, calls = setup({ cmo = false })
	local widget = { list_box = { SetWndPos = function() error("moved an untouched menu") end } }
	inventory.InitProperties(widget, {}, "actor_bag")
	cell.FillList(widget, {}, {}, {})
	cell.Update(widget)
	T.eq(calls.props, 1)
	T.eq(calls.fill, 1)
	T.eq(calls.update, 1)
	T.eq(calls.wpo, 0)
end)

T.test("switched off after it shifted a menu, the list goes back", function()
	local M, cell = setup({ cmo = false })
	M.vec = function(x, y) return { x = x, y = y } end
	local pos
	local widget = { cmo_list_x = 5, cmo_list_y = 7, cmo_column = 20, list_box = { SetWndPos = function(_, p) pos = p end } }
	cell.FillList(widget, {}, {}, {})
	T.eq(pos.x, 5)
	T.eq(pos.y, 7)
	T.eq(widget.cmo_column, nil)
end)

T.test("switched off after a field strip moved the list, it goes back", function()
	local M = setup({ cmo = true, cmo_field_strip = true })
	M.vec = function(x, y) return { x = x, y = y } end
	local pos = { x = 5, y = 7 }
	local widget = { list_box = { GetWndPos = function() return pos end, SetWndPos = function(_, p) pos = p end } }
	local wpo = M.context_menu_overhaul_wpo
	wpo.is_field_strip = function() return true end
	wpo.fill_icons = function(w) w.list_box:SetWndPos({ x = 8, y = 52 }) end
	M.sub_fill_list(widget, {}, {}, {})
	M.settings.on = false
	M.sub_fill_list(widget, {}, {}, {})
	T.eq(pos.x, 5)
	T.eq(pos.y, 7)
end)

return T.run()
