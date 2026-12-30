-- Craft list marks: what counts as craftable, which rounds get a gun's name, and their place in the list
local T = require("harness")

local function item(id, sec, extra)
	extra = extra or {}
	return { id = function() return id end, section = function() return sec end,
		ammo_get_count = function() return extra.rounds or 0 end, ammo_box_size = function() return 30 end,
		get_remaining_uses = function() return extra.uses or 1 end }
end

local function widget()
	local w = { shown = false }
	function w:Show(s) self.shown = s end
	function w:SetText(t) self.text = t end
	function w:SetWndSize(v) self.size = v end
	function w:SetWndPos(v) self.pos = v end
	return w
end

local function setup(opts)
	opts = opts or {}
	local carried = opts.carried or {}
	local class = { ListItems = function(self)
		local list = self.CC.list
		list.cell = {}
		local sort = opts.containers.GetSortMethod(list)
		local keys = {}
		for i in ipairs(self.recipes[1]) do keys[#keys + 1] = i end
		local secs = {}
		for i, r in ipairs(self.recipes[1]) do secs[i] = r.sec end
		table.sort(keys, function(a, b) return sort(secs, a, b) end)
		for n, i in ipairs(keys) do
			list.cell[n] = { flags = { info = i }, IsShown = function() return true end,
				cell = { GetWidth = function() return opts.width or 54 end } }
		end
	end, On_CC_Mouse1 = function() end }
	opts.containers = { GetSortMethod = function() return function(_, a, b) return a < b end end }
	local guns = opts.guns or {}
	local env = {
		ui_patches_mcm = { get = function() return not opts.off end, find_missing = function() end },
		ui_workshop = { UIWorkshopCraft = class }, utils_ui = { UICellContainer = opts.containers },
		utils_xml = { screen_ratio = function() return 0.75 end },
		utils_item = { get_ammo = function(sec) return guns[sec].ammo end },
		ini_sys = { r_string_ex = function(_, sec, key) return key == "inv_name_short" and guns[sec].name or nil end },
		game = { translate_string = function(s) return s end },
		IsWeapon = function() return true end,
		IsItem = function(kind, sec, obj) if kind == "ammo" then return sec:find("^ammo") ~= nil end return (sec or obj:section()) == "kit" end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		CScriptXmlInit = function() return { ParseFile = function() end, InitStatic = widget, InitTextWnd = widget } end,
		get_object_by_id = function() return nil end,
		IterateStashesInRange = false,
		zzz_craft_ui_tweaks = false,
		db = { actor = {
			item_in_slot = function(_, slot) return opts.slots and opts.slots[slot] end,
			iterate_belt = function(_, f) for _, it in ipairs(opts.belt or {}) do f(nil, it) end end,
			iterate_inventory = function(_, f) for _, it in ipairs(carried) do f(nil, it) end end,
		} },
	}
	T.load_script("uip_craft_marks", env).on_game_start()
	local window = setmetatable({ last_type = 1, recipes = { opts.recipes }, recipes_items = { book = true },
		toolkits_state = { true, false }, CC = { list = { cell = {} } } }, { __index = class })
	window:ListItems()
	local by_sec = {}
	for n, cell in pairs(window.CC.list.cell) do
		by_sec[opts.recipes[cell.flags.info].sec] = { at = n, marks = cell.uip_marks }
	end
	return by_sec, window, class
end

local function ticked(c) return c.marks and c.marks.tick.shown or false end

local function recipe(sec, part, amount, extra)
	local r = { sec = sec, tool = 1, rsp = "book", [1] = { part, amount } }
	for k, v in pairs(extra or {}) do r[k] = v end
	return r
end

T.test("tick: all parts, the book and the toolkit", function()
	local by = setup{ carried = { item(1, "cloth"), item(2, "cloth"), item(3, "kit", { uses = 3 }) }, recipes = {
		recipe("bandage", "cloth", 2), recipe("short", "cloth", 3), recipe("uses", "kit", 3),
		recipe("locked", "cloth", 1, { rsp = "other" }), recipe("tool", "cloth", 1, { tool = 2 }) } }
	T.ok(ticked(by.bandage))
	T.ok(ticked(by.uses))
	T.ok(not ticked(by.short))
	T.ok(not ticked(by.locked))
	T.ok(not ticked(by.tool))
end)

T.test("belt items don't count; two part boxes make one", function()
	local by = setup{ belt = { item(1, "af") }, carried = { item(1, "af"), item(2, "ammo_x", { rounds = 20 }), item(3, "ammo_x", { rounds = 15 }) },
		recipes = { recipe("a", "af", 1), recipe("b", "ammo_x", 1) } }
	T.ok(not ticked(by.a))
	T.ok(ticked(by.b))
end)

local function wpn(sec) return { section = function() return sec end, id = function() return 1 end } end

T.test("rounds of the guns come first with the gun's name, +1 when a second gun takes them", function()
	local by = setup{ slots = { [3] = wpn("rifle"), [2] = wpn("pistol") },
		guns = { rifle = { name = "AK-74", ammo = { "ammo_b" } }, pistol = { name = "PM", ammo = { "ammo_b", "ammo_c" } } },
		recipes = { recipe("ammo_a", "x", 1), recipe("ammo_b", "x", 1), recipe("ammo_c", "x", 1) } }
	T.eq(by.ammo_b.at, 1)
	T.eq(by.ammo_c.at, 2)
	T.eq(by.ammo_a.at, 3)
	T.eq(by.ammo_b.marks.name.text, "AK-74 +1")
	T.eq(by.ammo_c.marks.name.text, "PM")
	T.ok(not by.ammo_a.marks)
end)

T.test("a long gun name is cut, shorter beside a tick", function()
	local opts = { slots = { [3] = wpn("r") }, guns = { r = { name = "Very Long Rifle Name", ammo = { "ammo_a" } } },
		recipes = { recipe("ammo_a", "x", 1) } }
	T.eq(setup(opts).ammo_a.marks.name.text, "Very Long Rifl")
	opts.carried = { item(1, "x") }
	T.eq(setup(opts).ammo_a.marks.name.text, "Very Long R")
end)

T.test("a one-cell round with no tick gives the name the whole cell", function()
	local by = setup{ width = 35 * 0.75, slots = { [3] = wpn("r") }, guns = { r = { name = "PP-19 Bizon", ammo = { "ammo_a" } } },
		recipes = { recipe("ammo_a", "x", 1) } }
	T.eq(by.ammo_a.marks.name.text, "PP-19 B")
end)

T.test("a pistol in the knife slot counts; two of the same gun are one name; a cut keeps the +", function()
	local guns = { pm = { name = "PM", ammo = { "ammo_a" } }, tt = { name = "TT", ammo = { "ammo_a" } }, long = { name = "Very Long Rifle Name", ammo = { "ammo_a" } } }
	local function text(slots) return setup{ slots = slots, guns = guns, recipes = { recipe("ammo_a", "x", 1) } }.ammo_a.marks.name.text end
	T.eq(text{ [1] = wpn("pm") }, "PM")
	T.eq(text{ [2] = wpn("pm"), [1] = wpn("pm") }, "PM")
	T.eq(text{ [3] = wpn("tt"), [2] = wpn("pm"), [1] = wpn("tt") }, "TT +1")
	T.eq(text{ [3] = wpn("long"), [2] = wpn("pm"), [1] = wpn("tt") }, "Very Long R +2")
end)

T.test("off: no marks, the list keeps its order", function()
	local by = setup{ off = true, carried = { item(1, "cloth") }, recipes = { recipe("b", "cloth", 1), recipe("a", "cloth", 1) } }
	T.ok(not by.a.marks)
end)
return T.run()
