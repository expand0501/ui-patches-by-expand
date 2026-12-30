-- Save name: the number offered, counted only on a real save, kept in the save
local T = require("harness")

local function setup(files, off)
	local callbacks, box = {}, {}
	local class = { FillList = function() end, SaveFile = function() end }
	local env = {
		ui_patches_mcm = { get = function() return not off end, find_missing = function() end },
		ui_save_dialog = { UISaveDialog = class }, ui_load_dialog = { saved_game_extension = ".scop" },
		zzz_msat_manual_save_auto_titling = false,
		RegisterScriptCallback = function(name, f) callbacks[name] = f end,
		db = { actor = { character_name = function() return "Bob K" end } },
		bit_or = function(a, b) return a + b end, FS = { FS_ListFiles = 1, FS_RootOnly = 4 },
		getFS = function() return { file_list_open_ex = function() return {
			Size = function() return #files end,
			GetAt = function(_, i) return { NameFull = function() return files[i + 1] end } end } end } end,
	}
	T.load_script("uip_save_name", env).on_game_start()
	local dialog = { editbox = { SetText = function(_, t) box.text = t end } }
	return callbacks, function() box.text = nil class.FillList(dialog) return box.text end,
		function(name) class.SaveFile(dialog, name) end
end

T.test("counts confirmed saves, not opened windows", function()
	local _, open, save = setup({})
	T.eq(open(), "bob k - hardsave_1")
	T.eq(open(), "bob k - hardsave_1")
	save("my own name")
	T.eq(open(), "bob k - hardsave_2")
end)

T.test("never offers a file that exists", function()
	local _, open = setup({ "Bob K - hardsave_7.scop", "bob k - hardsave_9backup.scop", "other - hardsave_30.scop" })
	T.eq(open(), "bob k - hardsave_8")
end)

T.test("the count travels in the save and takes over the separate mod's", function()
	local cb, open = setup({})
	cb.load_state({ msat_hardsave_count = 4 })
	T.eq(open(), "bob k - hardsave_5")
	local data = {}
	cb.save_state(data)
	T.eq(data.uip_hardsaves, 4)
end)

T.test("off: the box stays empty", function()
	local _, open = setup({}, true)
	T.eq(open(), nil)
end)
return T.run()
