local T = require("harness")

local function win(x, y, w, h)
	local o = { pos = { x = x or 0, y = y or 0 }, w = w or 10, h = h or 10, shown = true }
	function o:GetWndPos() return self.pos end
	function o:SetWndPos(p) self.pos = { x = p.x, y = p.y } end
	function o:GetWidth() return self.w end
	function o:GetHeight() return self.h end
	function o:SetWndSize(s) self.w, self.h = s.x, s.y end
	function o:Show(v) assert(type(v) == "boolean") self.shown = v end
	function o:IsShown() return self.shown end
	function o:InitTexture(t) self.texture = t end
	function o:SetText(t) assert(type(t) == "string") self.text = t end
	function o:SetTextColor(c) self.color = c end
	function o:IsCursorOverWindow() return self.cursor or false end
	return o
end

local function item(id, section)
	return { id = function() return id end, section = function() return section end }
end

local function container(id, y, h)
	local cc = { ID = id, cell = {}, prof = win(10, y, 350, h), scroll = win(0, 0, 350, h), st = win(0, 0, 350, h),
		drag_down = win(0, h - 41), disable_callback = {}, objs = {}, grid_size = 41, grid_line = 2, resets = 0 }
	function cc:AddItemManual(obj, _, i)
		local c = self.cell[i]
		if not c then
			c = { cell = win(), hl = win(), lit = 0 }
			function c:Highlight(v) if v then self.lit = self.lit + 1 end end
			self.cell[i] = c
		end
		if obj then c.ID, c.size, self.objs[i] = obj:id(), self.grid_size, obj end
	end
	function cc:Reset() self.resets = self.resets + 1 self.objs = {} for _, c in pairs(self.cell) do c.ID = nil end end
	function cc:GetObj(i) return self.objs[i] end
	function cc:Scroll_Reinit() end
	function cc:Show(v) self.prof:Show(v) end
	function cc:IsCursorOverWindow() return self.cursor or false end
	function cc:GetCell_Focused() if self.focus then return self.ID, self.focus, self.objs[self.focus] end end
	return cc
end

-- section -> { mag size, icon width, icon height, capacity }
local MAGS = { pm = { "small", 1, 2, 8 }, ak = { "medium", 1, 2, 30 }, rpk = { "medium", 1, 3, 45 },
	drum = { "large", 2, 2, 75 }, wide = { "large", 3, 2, 100 } }

local function setup(o)
	o = o or {}
	local w = { inv = {}, carried = {}, cap = { small = 4, medium = 4, large = 1 }, msgs = {}, callbacks = {}, base = {}, now = 1000, refreshed = 0 }
	local class = {}
	for _, name in ipairs({ "InitControls", "UpdateSlots", "Update", "On_CC_DragDrop", "On_CC_Mouse1", "On_CC_Mouse1_DB", "On_CC_Hover" }) do
		class[name] = function() w.base[name] = (w.base[name] or 0) + 1 end
	end
	class.UpdateStyles = function(self) -- remembers what UI Rework finds: the grids must be in their own place
		w.found_y = self.CC.actor_bag.prof.pos.y
		if w.new_style then
			w.new_style = nil
			self.CC.actor_bag.prof.h = 592
		end
	end
	class.ParseInventory = function(_, _, _, by_id)
		local r = {}
		for _, obj in pairs(w.inv) do r[by_id and obj:id() or #r + 1] = obj end
		return r
	end
	class.Cont_Custom = function(_, _, bag) return bag == "actor_bag" end
	class.On_Item_Update = function() w.refreshed = w.refreshed + 1 end
	class.Item_On_Mode = function(self, name) return name == "to_ruck" and self.mode ~= "loot" end
	class.Action_UnEquip = function(_, obj) w.taken_off = obj:id() end
	class.Picker_Ownership = function(_, bag, idx) if bag == "picker" then return "actor_bag", 1 end return bag, idx end

	local gui = setmetatable({ mode = "inventory", CC = {}, bag_id = {}, properties = { drop = { cont = {} } }, trash = win(),
		player_dialog = win(), player_grid = win(9, 121.5, 355.5 / 0.75, 603) }, { __index = class })
	gui.CC.actor_bag = container("actor_bag", 121, 602)
	gui.CC.actor_trade_bag = container("actor_trade_bag", 379, 344)
	gui.CC.npc_bag = container("npc_bag", 121, 602)

	local data = function(id) return w.carried[id] end
	local stubs = {
		game = { translate_string = function(s) return s end },
		GetARGB = function(a, r, g, b) return a .. "," .. r .. "," .. g .. "," .. b end,
		AC_ID = 0, EDDListType = { iActorBag = 3 },
		zz_hd_inventory_icons_patches = {},
		aaa_rax_icon_override_mcm = { icon_override = { section_exist = function(_, s) return s == "drum" end,
			r_float_ex = function(_, _, key) return key == "inv_grid_scale" and 4 or 8 end } }, -- 2x2 at scale 4
		level = { object_by_id = function(id) return w.inv[id] end },
		time_global = function() return w.now end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		CScriptXmlInit = function() return { ParseFile = function() end, InitStatic = function() return win() end, InitTextWnd = function() return win() end } end,
		utils_ui = { UICellContainer = function(id) return container(id, 0, 84) end },
		utils_xml = {
			screen_ratio = function() return 1 end,
			lerp_color = function(v) return v end,
		},
		z_item_icon_info = { bar_list = { condition_progess_bar = {} } },
		ui_inventory = { UIInventory = class, GUI = gui, ui_rework_support = {} },
		actor_menu = { set_msg = function(_, s) w.msgs[#w.msgs + 1] = s end },
		ui_patches_mcm = { get = function() return w.mcm ~= false end },
		utils_item = { in_actor_inv = function(obj) return obj:id() ~= w.on_ground end },
		IsWeapon = function(obj) return obj:section() == "wpn" end,
		SYS_GetParam = function(_, s, key, def)
			if key == "mag_size" then return MAGS[s][1] end
			if key == "max_mag_size" then return MAGS[s][4] end
			if key == "inv_grid_width" then return MAGS[s][2] * 2 end -- HD icons: twice the grid, scale 2
			if key == "inv_grid_height" then return MAGS[s][3] * 2 end
			if key == "inv_grid_scale" then return 2 end
			return def
		end,
		RegisterScriptCallback = function(n, f) w.callbacks[n] = f end,
		printf = function(s, a) w.log = s:format(a) end,
		magazine_binder = {
			get_carried_mags = function(t) for id, d in pairs(w.carried) do t[id] = d end end,
			get_loadout_size = function() return { small = w.cap.small, medium = w.cap.medium, large = w.cap.large } end,
			is_carried_mag = function(id) return data(id) ~= nil end,
			is_magazine = function(obj) return MAGS[obj:section()] ~= nil end,
			room_in_pouch = function() return not w.full end,
		},
		magazines_keybinds = {}, DIK_keys = { DIK_LSHIFT = 42, DIK_RSHIFT = 54 },
		key_state = function(k) return k == w.key and 1 or 0 end,
		magazines = { func_unload_ammo = function(obj) w.unloaded = obj:id() end, loadout_func = function(obj)
			local id = obj:id()
			w.carried[id] = not w.carried[id] and { loaded = {} } or nil
		end },
	}
	if o.missing then stubs.magazine_binder.room_in_pouch = nil end
	local env = T.load_script("ui_mag_slots", stubs)
	env.on_game_start()
	-- UI Rework's weight_of_catergory: counts the list it gets, patched in on_game_start after ours
	local base_parse = class.ParseInventory
	class.ParseInventory = function(...)
		local inv = base_parse(...)
		w.counted = 0
		for _ in pairs(inv) do w.counted = w.counted + 1 end
		return inv
	end
	if w.callbacks.actor_on_first_update then w.callbacks.actor_on_first_update() end
	w.gui = gui
	w.add = function(id, section, rounds)
		w.inv[id] = item(id, section)
		if rounds then
			local loaded = {}
			for i = 1, rounds do loaded[i] = 1 end
			w.carried[id] = { loaded = loaded }
		end
		return w.inv[id]
	end
	if not o.missing then
		gui:InitControls()
		gui:UpdateStyles()
		w.cc, w.strip = gui.CC.actor_mags, gui.mag_strip
	end
	return w
end

local function near(a, b) T.ok(math.abs(a - b) < 0.001, a .. " ~= " .. b) end
local function letters(w)
	local r = {}
	for i = 1, 48 do if w.strip.size[i].shown then r[#r + 1] = w.strip.size[i].text .. (w.cc.cell[i].ID or "") end end
	return table.concat(r, " ")
end

T.test("free slots follow the capacity; one row takes two grid rows", function()
	local w = setup()
	T.eq(letters(w), "S S S S M M M M L")
	T.eq(w.gui.CC.actor_bag.prof.pos.y, 121 + 86) T.eq(w.gui.CC.actor_bag.prof.h, 602 - 86)
	T.eq(w.gui.CC.actor_bag.scroll.h, 602 - 86) T.eq(w.gui.CC.actor_bag.drag_down.pos.y, 561 - 86)
	T.eq(w.gui.CC.actor_trade_bag.prof.pos.y, 379)
	T.eq(w.cc.prof.pos.y, 118.5) T.eq(w.cc.prof.h, 86)
	T.eq(w.cc.cell[1].cell.w, 41) T.eq(w.cc.cell[1].cell.h, 84)
	T.eq(w.cc.cell[10].cell.w, 0) T.eq(w.strip.frame[10].shown, false)
end)

T.test("filled slots first, by size; a full size overflows into the next one", function()
	local w = setup()
	w.cap = { small = 1, medium = 2, large = 1 }
	w.add(1, "ak", 30) w.add(2, "pm", 8) w.add(3, "pm", 3) w.add(4, "drum", 75)
	w.gui:UpdateSlots()
	T.eq(letters(w), "S2 M3 M1 L4")
	T.eq(w.strip.rounds[1].text, "8") T.eq(w.strip.rounds[2].text, "3") T.eq(w.strip.rounds[1].color, 1)
	T.eq(w.strip.rounds[4].text, "75")
end)

T.test("a mag over the capacity is still shown, without a letter", function()
	local w = setup()
	w.cap = { small = 0, medium = 0, large = 0 }
	w.add(1, "ak", 0)
	w.gui:UpdateSlots()
	T.eq(letters(w), "1") T.eq(w.strip.rounds[1].text, "0")
end)

T.test("slot width follows the icon: 2x2 two cells, 3x2 three, 1x3 one with a smaller icon", function()
	local w = setup()
	w.add(1, "drum", 1) w.add(2, "rpk", 1)
	w.gui:UpdateSlots()
	T.eq(w.cc.cell[1].ID, 2) T.eq(w.cc.cell[1].cell.w, 41) near(w.cc.cell[1].size, 80 / 3)
	T.eq(w.cc.cell[2].ID, 1) T.eq(w.cc.cell[2].cell.w, 84) T.eq(w.strip.frame[2].texture, "ui_mag_slots_slot_wide")
	T.eq(w.cc.cell[3].cell.pos.x, 2 + 3 * 43)
	w = setup()
	w.add(1, "wide", 1)
	w.gui:UpdateSlots()
	T.eq(w.cc.cell[1].cell.w, 127) T.eq(w.cc.cell[1].size, 40)
	T.eq(w.cc.grid_size, 41)
end)

T.test("two rows when one is too short; narrower cells when two are; nothing overlaps or leaves the strip", function()
	local w = setup()
	for _, cap in ipairs({ { 11, 0, 0, 86, 41 }, { 12, 0, 0, 129 }, { 12, 11, 4, 129 }, { 16, 14, 7, 129 }, { 40, 20, 9, 129 } }) do
		w.cap = { small = cap[1], medium = cap[2], large = cap[3] }
		w.gui:UpdateSlots()
		T.eq(w.cc.prof.h, cap[4])
		T.eq(w.gui.CC.actor_bag.prof.pos.y, 121 + cap[4])
		local last
		for i = 1, math.min(cap[1] + cap[2] + cap[3], 48) do
			local c = w.cc.cell[i].cell
			T.ok(c.pos.x + c.w <= 474.5 and c.pos.y + c.h <= cap[4] and c.w > 10)
			T.ok(not last or c.pos.y > last.pos.y or c.pos.x >= last.pos.x + last.w)
			last = c
		end
	end
end)

T.test("a wide mag that does not fit the end of a row starts the next one", function()
	local w = setup()
	w.cap = { small = 0, medium = 10, large = 1 }
	for i = 1, 10 do w.add(i, "ak", 30) end
	w.add(11, "drum", 75)
	w.gui:UpdateSlots()
	T.eq(w.cc.prof.h, 129)
	T.eq(w.cc.cell[11].cell.pos.y, 2)
	w.cap.medium = 13
	for i = 12, 14 do w.add(i, "ak", 30) end
	w.gui:UpdateSlots()
	T.eq(w.cc.cell[14].ID, 11) T.eq(w.cc.cell[14].cell.pos.y, 2 + 64.5) T.eq(w.cc.cell[14].cell.pos.x, 2)
end)

T.test("Shift+click unloads a mag of the strip only", function()
	local w = setup()
	w.add(1, "ak", 30) w.add(2, "ak", nil)
	w.gui:UpdateSlots()
	w.gui:On_CC_Mouse1("actor_mags", 1)
	T.eq(w.unloaded, nil)
	w.key = 54
	w.gui:On_CC_Mouse1("actor_mags", 2) -- an empty slot
	w.gui:On_CC_Mouse1("actor_bag", 1)  -- the mags mod's own
	T.eq(w.unloaded, nil)
	w.gui:On_CC_Mouse1("actor_mags", 1)
	T.eq(w.unloaded, 1) T.eq(w.base.On_CC_Mouse1, 4)
end)

T.test("the round count sits at the bottom of its slot", function()
	local w = setup()
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	local cell, rounds = w.cc.cell[1].cell, w.strip.rounds[1]
	T.eq(w.cc.cell[1].ID, 1)
	near(rounds.pos.y + rounds.h, cell.pos.y + cell.h)
end)

T.test("loadout mags leave the actor's grid only, and stay in the repair list", function()
	local w = setup()
	w.add(1, "ak", 30) w.add(2, "ak")
	local by_id = w.gui:ParseInventory(item(0, "actor"), nil, true)
	T.eq(by_id[1], nil) T.eq(by_id[2]:id(), 2)
	T.eq(w.counted, 2) -- the tab weight still counts the loadout mag
	T.eq(#w.gui:ParseInventory(item(0, "actor")), 1)
	T.eq(#w.gui:ParseInventory(item(9, "npc")), 2)
	w.gui.mode = "repair"
	w.gui:UpdateStyles()
	T.eq(#w.gui:ParseInventory(item(0, "actor")), 2)
	T.eq(w.cc.prof.shown, false) T.eq(w.gui.CC.actor_bag.prof.pos.y, 121)
end)

T.test("trade uses the trade grid; switched off the grids are restored; UI Rework always finds its own layout", function()
	local w = setup()
	w.gui.mode = "trade"
	w.gui:UpdateStyles()
	T.eq(w.found_y, 121)
	T.eq(w.gui.CC.actor_bag.prof.pos.y, 121) T.eq(w.gui.CC.actor_trade_bag.prof.pos.y, 379 + 86) T.eq(w.cc.prof.pos.y, 376.5)
	w.gui.mode, w.new_style = "inventory", true
	w.gui:UpdateStyles()
	T.eq(w.gui.CC.actor_trade_bag.prof.h, 344) T.eq(w.gui.CC.actor_bag.prof.h, 592 - 86)
	w.mcm = false
	w.callbacks.on_option_change()
	w.gui:UpdateStyles()
	T.eq(w.gui.CC.actor_bag.prof.h, 592) T.eq(w.cc.prof.shown, false)
	w.add(1, "ak", 30)
	T.eq(#w.gui:ParseInventory(item(0, "actor")), 1)
end)

T.test("nothing is rebuilt while nothing changes; rounds and capacity do rebuild", function()
	local w = setup()
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	local n = w.cc.resets
	w.gui:UpdateSlots()
	T.eq(w.cc.resets, n)
	w.add(1, "ak", 29)
	w.gui:UpdateSlots()
	T.eq(w.cc.resets, n + 1) T.eq(w.strip.rounds[1].text, "29")
	w.gui:Update()
	T.eq(w.refreshed, 0)
	w.cap.small = 9
	w.now = w.now + 100
	w.gui:Update()
	T.eq(w.refreshed, 0)
	w.now = w.now + 100
	w.gui:Update()
	T.eq(w.refreshed, 1)
end)

T.test("drag in and out; weapon, ammo and trash belong to the game", function()
	local w = setup()
	local bag = w.gui.CC.actor_bag
	bag.objs[1], bag.objs[2], bag.objs[3] = w.add(1, "ak"), w.add(2, "wpn"), w.add(3, "ammo")
	w.gui:On_CC_DragDrop("actor_bag", 1)
	T.eq(w.base.On_CC_DragDrop, 1) T.eq(w.carried[1], nil)
	w.cc.cursor = true
	w.gui:On_CC_DragDrop("actor_bag", 1)
	T.ok(w.carried[1]) T.eq(w.refreshed, 1)
	w.gui:On_CC_DragDrop("actor_bag", 3)
	T.eq(w.base.On_CC_DragDrop, 2)
	w.gui:UpdateSlots()
	w.gui:On_CC_DragDrop("actor_mags", 1) -- dropped on the strip itself
	T.ok(w.carried[1])
	w.cc.cursor, bag.cursor, bag.focus = false, true, 2
	w.gui:On_CC_DragDrop("actor_mags", 1)
	T.eq(w.base.On_CC_DragDrop, 3) T.ok(w.carried[1])
	w.gui.trash.cursor = true
	w.gui:On_CC_DragDrop("actor_mags", 1)
	T.eq(w.base.On_CC_DragDrop, 4)
	w.gui.trash.cursor, bag.focus = false, nil
	w.gui:On_CC_DragDrop("actor_mags", 1)
	T.eq(w.carried[1], nil)
	local npc = w.gui.CC.npc_bag
	npc.objs[1], w.cc.cursor = w.inv[1], true
	w.gui:On_CC_DragDrop("npc_bag", 1)
	T.eq(w.carried[1], nil) T.eq(w.base.On_CC_DragDrop, 5)
end)

T.test("a mag lying on the ground leaves the strip", function()
	local w = setup()
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	T.eq(w.cc.cell[1].ID, 1)
	w.on_ground = 1
	w.gui:UpdateSlots()
	T.eq(letters(w), "S S S S M M M M L")
end)

T.test("a worn item dropped on the strip is taken off, not in loot mode", function()
	local w = setup()
	w.gui.CC.actor_equ = container("actor_equ", 0, 100)
	w.gui.CC.actor_equ.objs[7] = w.add(7, "wpn")
	w.cc.cursor = true
	w.gui:On_CC_DragDrop("actor_equ", 7)
	T.eq(w.taken_off, 7) T.eq(w.base.On_CC_DragDrop, nil)
	w.taken_off, w.gui.mode = nil, "loot"
	w.gui:On_CC_DragDrop("actor_equ", 7)
	T.eq(w.taken_off, nil) T.eq(w.base.On_CC_DragDrop, 1)
end)

T.test("no room: a message, nothing changes", function()
	local w = setup()
	w.full = true
	w.gui.CC.actor_bag.objs[1] = w.add(1, "ak")
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(w.msgs[1], "st_mag_slots_no_room") T.eq(w.carried[1], nil)
end)

T.test("double-click: in the inventory both ways, in loot and trade only out", function()
	local w = setup()
	local bag = w.gui.CC.actor_bag
	bag.objs[1], bag.objs[2] = w.add(1, "ak"), w.add(2, "bread")
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.ok(w.carried[1])
	w.gui:On_CC_Mouse1_DB("actor_bag", 2)
	T.eq(w.base.On_CC_Mouse1_DB, 1)
	w.gui.mode = "loot"
	w.gui:UpdateStyles()
	w.gui:On_CC_Mouse1_DB("actor_mags", 1)
	T.eq(w.carried[1], nil)
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(w.carried[1], nil) T.eq(w.base.On_CC_Mouse1_DB, 2)
end)

T.test("hovering a spare mag lights the slot it would take, once", function()
	local w = setup()
	w.gui.CC.actor_bag.objs[1] = w.add(1, "ak")
	w.gui:On_CC_Hover("actor_bag", 1) w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.cc.cell[5].lit, 1) T.eq(w.cc.cell[1].lit, 0)
	w.gui.found_cell = false
	w.gui:Update()
	w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.cc.cell[5].lit, 2)
end)

T.test("right-click actions are the backpack's; a missing function turns the patch off", function()
	local w = setup()
	T.eq(w.gui:Cont_Custom(nil, "actor_mags"), true)
	T.eq(w.gui.bag_id.actor_mags, 3)
	w = setup({ missing = true })
	T.ok(w.log:find("magazine_binder.room_in_pouch", 1, true))
	T.eq(w.gui:Cont_Custom(nil, "actor_mags"), false)
end)

return T.run()
