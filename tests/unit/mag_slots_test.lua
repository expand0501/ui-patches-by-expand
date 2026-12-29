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
	function o:GetTextColor() return self.color end
	function o:GetText() return self.text end
	function o:AdjustWidthToText() self.w = #self.text * (o.char_w or 5) end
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
			c = { container = self, cell = win(), hl = win(), lit = 0, grid_size = self.grid_size } -- the game copies the size only here
			function c:Highlight(v) if v then self.lit = self.lit + 1 end end
			function c:Add_ProgressBar() self.H = 20 end
			function c:Reset() self.ID = nil end
			c.manual = true
			self.cell[i] = c
		end
		if obj then c.ID, c.size, self.objs[i] = obj:id(), c.grid_size, obj c:Add_ProgressBar("xml", obj, obj:section(), 1) end
	end
	function cc:Reset() self.resets = self.resets + 1 self.objs = {} for _, c in pairs(self.cell) do c:Reset() end end
	function cc:Reinit(t) self.filled = t end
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
	for _, name in ipairs({ "InitControls", "UpdateSlots", "Update", "On_CC_DragDrop", "On_CC_Mouse1", "On_CC_Mouse1_DB", "On_CC_Hover", "OnKeyboard" }) do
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
	if o.game then -- the default inventory: no grid pictures, no styles, Reset runs at every opening
		class.UpdateStyles, gui.player_grid = nil, nil
		gui.CC.actor_bag.cols, gui.CC.actor_trade_bag.cols = 10, 10
		gui.CC.actor_bag.scroll.w, gui.CC.actor_trade_bag.scroll.w = 461, 461 -- 10.7 columns: 346 / 0.75, as in the game
		class.Reset = function(self, obj) w.y_at_reset = self.CC.actor_bag.prof.pos.y return obj end
	end

	local data = function(id) return w.carried[id] end
	local stubs = {
		game = { translate_string = function(s) return s end },
		GetARGB = function(a, r, g, b) return a .. "," .. r .. "," .. g .. "," .. b end,
		AC_ID = 0, EDDListType = { iActorBag = 3 },
		zz_hd_inventory_icons_patches = {},
		aaa_rax_icon_override_mcm = { icon_override = { section_exist = function(_, s) return s == "drum" end,
			r_float_ex = function(_, _, key) return key == "inv_grid_scale" and 4 or 8 end } }, -- 2x2 at scale 4
		db = { actor = { item_in_slot = function() return not w.no_suit and {} or nil end } },
		level = { object_by_id = function(id) return w.inv[id] end },
		time_global = function() return w.now end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		CScriptXmlInit = function() return { ParseFile = function() end, InitStatic = function() return win() end, InitTextWnd = function() return win() end } end,
		utils_ui = { UICellContainer = function(id) return container(id, 0, 84) end },
		utils_xml = {
			screen_ratio = function() return 1 end,
			lerp_color = function(v, lo, mid, hi) w.colors = { lo, mid, hi } return v end,
		},
		z_item_icon_info = not o.plain and { bar_list = { condition_progess_bar = { min = "lo", mid = "mid", max = "hi" } } } or false, -- nil would become a stub
		ui_inventory = { UIInventory = class, GUI = gui, ui_rework_support = not o.game and {} or nil },
		actor_menu = { set_msg = function(_, s) w.msgs[#w.msgs + 1] = s end },
		ui_patches_mcm = { get = function(key)
			if key == "mag_slot_size" then return o.size or 0 end
			if key == "mag_caliber" then return o.caliber or 0 end
			return w.mcm ~= false
		end, find_missing = T.load_script("ui_patches_mcm", {}).find_missing },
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
			get_data = function(id) return w.data and w.data[id] end,
			get_loadout_size = function() return { small = w.cap.small, medium = w.cap.medium, large = w.cap.large } end,
			is_carried_mag = function(id) return data(id) ~= nil end,
			is_magazine = function(obj) return MAGS[obj:section()] ~= nil end,
			room_in_pouch = function() return not w.full end,
			toggle_carried_mag = function(id)
				if w.carried[id] then w.carried[id] = nil return false end
				local n = 0
				for _ in pairs(w.carried) do n = n + 1 end
				if n < w.room then w.carried[id] = { loaded = {} } return true end
			end,
			validate_loadout = function()
				local n = 0
				for id in pairs(w.carried) do n = n + 1 if n > w.room then w.carried[id] = nil end end
			end,
		},
		magazines_keybinds = {}, DIK_keys = { DIK_LSHIFT = 42, DIK_RSHIFT = 54, DIK_LMENU = 56 },
		key_state = function(k) return k == w.key and 1 or 0 end,
		magazines = { inventory_refresh = function() w.mags_refreshed = (w.mags_refreshed or 0) + 1 end, func_unload_ammo = function(obj) w.unloaded = obj:id() end, loadout_func = function(obj)
			local id = obj:id()
			w.carried[id] = not w.carried[id] and { loaded = {} } or nil
		end },
	}
	if o.labels then
		w.ammo, w.count = "FMJ", "30/30"
		stubs.z_item_icon_info.utjan_xml = { InitStatic = function() return win() end, InitTextWnd = function() return win() end }
		-- like Add_Mag_Icon_Text: hides, then leaves without a magazine or in a cell filled by hand
		stubs.z_item_icon_info.Add_Mag_Icon_Text = function(self, _, _, sec)
			if self.mag_ammo_count then self.mag_ammo_count:Show(false) end
			for _, l in pairs(self.mag_ammo_name or {}) do l:Show(false) end
			if not sec or not MAGS[sec] or self.manual or w.labels_off then return end
			local function label(text, h) -- text plus padding, where the mod puts it: on the left and bottom edge
				local l = win(0, self.H - h, 0, 11)
				l.text = text l:AdjustWidthToText() l.w = l.w + 2
				return l
			end
			w.wrap_w = self.cell.w
			self.mag_ammo_name, self.mag_ammo_name_bg = {}, {}
			for i, line in ipairs(w.lines or { w.ammo }) do
				self.mag_ammo_name[i], self.mag_ammo_name_bg[i] = label(line, 11 + 11 * i), win(-1)
			end
			if w.count_off then return end
			self.mag_ammo_count, self.mag_ammo_count_bg = label(w.count, 11), win()
		end
	end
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
	w.env, w.binder, w.stubs = env, stubs.magazine_binder, stubs
	w.validate = function(room, no_suit) w.room, w.no_suit = room, no_suit stubs.magazine_binder.validate_loadout() end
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
		if o.game then gui:Reset() else gui:UpdateStyles() end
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
	T.eq(w.strip.rounds[1].text, "8/8") T.eq(w.strip.rounds[2].text, "3/8") T.eq(w.strip.rounds[1].color, 1)
	T.eq(w.strip.rounds[4].text, "75/75")
end)

-- 0.8.0: the strip stayed off in plain Anomaly, where no mod brings z_item_icon_info
T.test("round count colors: the ones of the item icon mod, or our own without it", function()
	local w = setup()
	w.add(1, "ak", 15)
	w.gui:UpdateSlots()
	T.eq(table.concat(w.colors, " "), "lo mid hi")
	w = setup({ game = true, plain = true })
	T.eq(w.log, nil)
	w.add(1, "ak", 15)
	w.gui:UpdateSlots()
	T.eq(w.strip.rounds[1].text, "15/30") T.eq(w.strip.rounds[1].color, 0.5)
	-- lerp_color wants alpha, red, green, blue and the share the color belongs to
	for i, share in ipairs({ 0, 0.5, 1 }) do T.eq(#w.colors[i], 5) T.eq(w.colors[i][5], share) end
end)

T.test("a mag over the capacity is still shown, without a letter", function()
	local w = setup()
	w.cap = { small = 0, medium = 0, large = 0 }
	w.add(1, "ak", 0)
	w.gui:UpdateSlots()
	T.eq(letters(w), "1") T.eq(w.strip.rounds[1].text, "0/30")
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
	for _, cap in ipairs({ { 11, 0, 0, 86 }, { 12, 0, 0, 86 }, { 14, 0, 0, 86 }, { 15, 0, 0, 129 }, { 12, 11, 4, 129 }, { 16, 14, 7, 129 }, { 40, 20, 9, 129 } }) do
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

-- 1.0.0: height for two rows was taken as soon as the slots needed more than the grid's 11 columns
T.test("no empty second row: slots that fit one row of narrower cells take the height of one row", function()
	local w = setup()
	w.cap = { small = 5, medium = 5, large = 2 }
	for i = 1, 4 do w.add(i, "pm", 0) end
	for i = 5, 9 do w.add(i, "ak", 0) end
	w.add(10, "drum", 0) w.add(11, "drum", 0)
	w.gui:UpdateSlots()
	T.eq(w.cc.prof.h, 86) T.eq(w.gui.CC.actor_bag.prof.pos.y, 121 + 86)
	for i = 1, 12 do T.eq(w.cc.cell[i].cell.pos.y, 2) T.eq(w.cc.cell[i].cell.h, 84) end
end)

-- 1.0.1: only the width of the grid's 10 whole columns was used, so the 14th slot went to a second row with free space beside the first
T.test("default inventory: narrower slots use the whole width of the panel, normal ones follow the grid", function()
	local w = setup({ game = true })
	for _, case in ipairs({ { 10, 86, 41 }, { 14, 86, 461 / 14 - 2 }, { 15, 129, 461 / 14 - 2 } }) do
		w.cap = { small = case[1], medium = 0, large = 0 }
		w.gui:UpdateSlots()
		T.eq(w.cc.prof.h, case[2])
		near(w.cc.cell[1].cell.w, case[3])
		local last = w.cc.cell[math.min(case[1], 14)].cell
		T.eq(last.pos.y, 2) T.ok(last.pos.x + last.w < 461.001)
	end
end)

T.test("a wide mag that does not fit the end of a row starts the next one", function()
	local w = setup()
	w.cap = { small = 0, medium = 13, large = 1 }
	for i = 1, 14 do w.add(i, i == 11 and "drum" or "ak", 30) end
	w.gui:UpdateSlots()
	T.eq(w.cc.prof.h, 129)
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
	w.unloaded, w.gui.mode = nil, "trade" -- the mags mod unloads nothing in a trade
	w.gui:On_CC_Mouse1("actor_mags", 1)
	T.eq(w.unloaded, nil)
end)

T.test("labels of the item icon mod: on filled slots, instead of our count; gone with the mag; ours when they are off", function()
	local w = setup({ labels = true })
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	local ci, rounds = w.cc.cell[1], w.strip.rounds[1]
	T.eq(ci.mag_ammo_count.shown, true) T.eq(rounds.shown, false) T.eq(w.strip.rounds_shadow[1].shown, false)
	T.eq(ci.manual, true) T.eq(ci.H, 20) T.eq(ci.cell.w, 41) -- the cell keeps its state
	near(w.wrap_w, 41 - 4)
	T.eq(w.cc.cell[2].mag_ammo_count, nil)
	w.carried[1] = nil
	w.gui:UpdateSlots()
	T.eq(ci.mag_ammo_count.shown, false) T.eq(rounds.shown, false)
	w.labels_off = true
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	T.eq(ci.mag_ammo_count.shown, false) T.eq(rounds.shown, true) T.eq(rounds.text, "30/30")
	near(rounds.pos.y + rounds.h, ci.cell.pos.y + ci.cell.h)
	w.labels_off, w.count_off = false, true -- the name alone takes the bottom line
	w.add(1, "ak", 29)
	w.gui:UpdateSlots()
	T.eq(rounds.shown, true) near(rounds.pos.y, ci.cell.pos.y)
end)

T.test("labels stay inside the slot's rim; a text wider than the slot goes on in a new line", function()
	local w = setup({ labels = true })
	w.ammo, w.count = "7.62x39mm", "100/100" -- 45 and 35 wide in a slot of 41 with a pad of 2
	w.add(1, "ak", 30)
	w.gui:UpdateSlots()
	local ci = w.cc.cell[1]
	local function texts()
		local r = {}
		for _, l in ipairs(ci.mag_ammo_name) do if l.shown then r[#r + 1] = l.text end end
		return table.concat(r, " ") .. " " .. ci.mag_ammo_count.text
	end
	local function inside()
		local tops = {}
		local function one(l, back)
			T.ok(l.pos.x >= 2 and l.pos.x + l.w <= ci.cell.w - 2 + 0.001, "x " .. l.text)
			T.ok(l.pos.y >= 2 and l.pos.y + l.h <= ci.cell.h - 2 + 0.001, "y " .. l.text)
			T.eq(back.pos.x, l.pos.x) T.eq(back.pos.y, l.pos.y) T.eq(back.w, l.w)
			T.eq(tops[l.pos.y], nil) tops[l.pos.y] = true
		end
		one(ci.mag_ammo_count, ci.mag_ammo_count_bg)
		for i, l in ipairs(ci.mag_ammo_name) do if l.shown then one(l, ci.mag_ammo_name_bg[i]) end end
	end
	T.eq(texts(), "39mm 7.62x 100/100") inside()
	w.cap = { small = 10, medium = 6, large = 0 } -- narrower slots
	w.ammo = "7.62x39"
	w.add(1, "ak", 29)
	w.gui:UpdateSlots()
	ci = w.cc.cell[1]
	T.ok(ci.cell.w < 35, "narrow") inside()
	T.eq(texts(), "39 100/ 7.62x 100")
	w.cap = { small = 13, medium = 13, large = 0 } -- the name fills the slot: our own count has no line left at the top
	w.count_off = true
	for n = 1, 9 do
		w.ammo = ("39x"):rep(n)
		w.add(1, "ak", n)
		w.gui:UpdateSlots()
		local rounds = w.strip.rounds[1]
		T.eq(rounds.shown, true)
		for _, l in ipairs(ci.mag_ammo_name) do
			if l.shown then T.ok(l.pos.y >= rounds.pos.y - ci.cell.pos.y + rounds.h, "count on line " .. l.text .. " of " .. n) end
		end
	end
	w.count_off, w.ammo = false, "7.62x39"
	w.cap = { small = 20, medium = 20, large = 5 } -- too narrow for the name: only the count, in as many lines as it needs
	w.add(1, "ak", 28)
	w.gui:UpdateSlots()
	inside()
	for _, l in ipairs(ci.mag_ammo_name) do if l.shown then T.ok(not l.text:find("[.x9]"), l.text) end end
	w.carried[1] = nil
	w.gui:UpdateSlots()
	for _, l in ipairs(ci.mag_ammo_name) do T.eq(l.shown, false) end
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

T.test("a grid refilled by another mod with the full list has no loadout mags", function()
	local w = setup()
	local mag, spare = w.add(1, "ak", 30), w.add(2, "ak")
	for _, id in ipairs({ "actor_bag", "actor_trade_bag" }) do
		w.gui.CC[id]:Reinit({ mag, spare })
		T.eq(#w.gui.CC[id].filled, 1) T.eq(w.gui.CC[id].filled[1]:id(), 2)
	end
	w.gui.CC.actor_bag:Reinit()
	T.eq(w.gui.CC.actor_bag.filled, nil)
	w.gui.mode = "repair"
	w.gui:UpdateStyles()
	w.gui.CC.actor_bag:Reinit({ mag, spare })
	T.eq(#w.gui.CC.actor_bag.filled, 2)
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
	T.eq(w.cc.resets, n + 1) T.eq(w.strip.rounds[1].text, "29/30")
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

-- the game counts any two clicks within 0.4 s as a double-click, also on two different cells; the mags mod's Alt+click
-- moves the mag of the cell after every click, double or not
T.test("Alt+click on several mags quickly: each one moves once", function()
	local w = setup()
	local function alt_click(bag, idx, double)
		if double then
			w.gui:On_CC_Mouse1_DB(bag, idx)
		end
		local id = w.gui.CC[bag].objs[idx]:id()
		if w.carried[id] then w.carried[id] = nil else w.carried[id] = {} end
	end
	local bag = w.gui.CC.actor_bag
	bag.objs[1], bag.objs[2], bag.objs[3] = w.add(1, "ak"), w.add(2, "ak"), w.add(3, "ak")
	w.key = 56
	alt_click("actor_bag", 1)
	alt_click("actor_bag", 2, true)
	T.ok(w.carried[1]) T.ok(w.carried[2], "the second mag stays in")
	w.gui:UpdateSlots()
	w.cc.cursor = true
	alt_click("actor_mags", 1, true)
	T.eq(w.carried[w.cc:GetObj(1):id()], nil, "out of the slot, and it stays out")
	w.gui.mode = "loot" -- there the game's own double-click would move the mag into the stash as well
	w.gui:UpdateStyles()
	alt_click("actor_bag", 3, true)
	T.ok(w.carried[3]) T.eq(w.base.On_CC_Mouse1_DB, nil)
end)

T.test("hovering a spare mag lights the slot it would take, once", function()
	local w = setup()
	w.gui.CC.actor_bag.objs[1] = w.add(1, "ak")
	w.gui:On_CC_Hover("actor_bag", 1) w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.cc.cell[5].lit, 1) T.eq(w.cc.cell[1].lit, 0)
	T.eq(w.strip.frame[5].texture, "ui_mag_slots_slot_lit") T.eq(w.strip.frame[1].texture, "ui_mag_slots_slot")
	T.eq(w.gui.highlight_set, true) -- else SortingPlus never puts it out
	w.gui.found_cell = false
	w.gui:Update()
	w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.cc.cell[5].lit, 2)
end)

T.test("a slot with a mag that fits the hovered gun gets the bright frame, until the hover ends or the slot changes", function()
	local w = setup()
	w.add(1, "ak", 30) w.add(2, "drum", 75)
	w.gui:UpdateSlots() -- S S S S M(1) M M M L(2)
	local ak, drum = 5, 9
	for i = 1, 9 do if w.cc.cell[i].ID == 1 then ak = i elseif w.cc.cell[i].ID == 2 then drum = i end end
	local function frame(i) return w.strip.frame[i].texture end
	w.cc.cell[ak]:Highlight(true, "blue", false) w.cc.cell[drum]:Highlight(true, "blue", false)
	T.eq(frame(ak), "ui_mag_slots_slot_lit") T.eq(frame(drum), "ui_mag_slots_slot_wide_lit")
	T.eq(w.cc.cell[ak].hl.shown, false) -- one light, not two
	w.cc.cell[ak]:Highlight(false)
	T.eq(frame(ak), "ui_mag_slots_slot")
	w.cc.cell[ak]:Highlight(true, "def") -- the cursor is on the slot itself
	T.eq(frame(ak), "ui_mag_slots_slot")
	w.carried[2] = nil
	w.gui:UpdateSlots()
	for i = 1, 9 do T.eq(frame(i), "ui_mag_slots_slot") end
end)

T.test("slot size: exact in one or two rows, smaller when two rows are too short; the grid starts below", function()
	-- size, slots, height of the strip, width of a slot, columns; the strip is 11 cells of 43 wide
	for _, case in ipairs({ { 60, 18, 1.2, 0.6 }, { 60, 19, 2.4, 0.6 }, { 75, 14, 1.5, 0.75 }, { 100, 11, 2, 1 }, { 100, 14, 4, 1 }, { 125, 8, 2.5, 1.25 },
		{ 150, 14, 6, 1.5 }, { 150, 16, 4 * 11 / 8, 11 / 8 }, { 100, 40, 4 * 11 / 20, 11 / 20 } }) do
		local w = setup({ size = case[1] })
		w.cap = { small = case[2], medium = 0, large = 0 }
		w.gui:UpdateSlots()
		near(w.cc.prof.h, case[3] * 43) near(w.gui.CC.actor_bag.prof.pos.y, 121 + case[3] * 43)
		near(w.cc.cell[1].cell.w, case[4] * 43 - 2) near(w.cc.cell[1].cell.h, case[4] * 86 - 2)
		for i = 1, case[2] do
			local c = w.cc.cell[i].cell
			T.ok(c.pos.x + c.w <= 474.5 and c.pos.y + c.h <= case[3] * 43 + 0.001, case[1] .. "% slot " .. i)
		end
	end
end)

T.test("slot size: the icon grows and shrinks with the slot, a dragged one keeps the grid's size", function()
	for _, case in ipairs({ { 60, 0.6 * 43 - 6 }, { 100, 40 }, { 150, (127 - 4) / 2 } }) do
		local w = setup({ size = case[1] })
		w.add(1, "ak", 30)
		w.gui:UpdateSlots()
		for i = 1, 9 do if w.cc.cell[i].ID == 1 then near(w.cc.cell[i].size, math.min(case[2], (w.cc.cell[i].cell.w - 4))) end end
		T.eq(w.cc.grid_size, 41)
	end
end)

T.test("caliber: hidden in the slots, in the grids, in both or nowhere", function()
	for hidden, want in pairs({ [0] = { "5.56x45 FMJ", "5.56x45 FMJ" }, { "FMJ", "5.56x45 FMJ" }, { "5.56x45 FMJ", "FMJ" }, { "FMJ", "FMJ" } }) do
		local w = setup({ labels = true, caliber = hidden, size = 150 })
		w.ammo = "5.56x45 FMJ"
		w.add(1, "ak", 30)
		w.gui:UpdateSlots()
		local function text(ci)
			local r = {}
			for i = #ci.mag_ammo_name, 1, -1 do
				if ci.mag_ammo_name[i].shown then r[#r + 1] = ci.mag_ammo_name[i].text end
			end
			return table.concat(r):gsub(" ", "")
		end
		T.eq(text(w.cc.cell[1]), (want[1]:gsub(" ", "")))
		local ci = { container = w.gui.CC.actor_bag, cell = win(0, 0, 80, 80), H = 80 }
		w.stubs.z_item_icon_info.Add_Mag_Icon_Text(ci, nil, nil, "ak")
		T.eq(text(ci), (want[2]:gsub(" ", "")))
		if hidden >= 2 then T.eq(ci.mag_ammo_name[1].w, 3 * 5 + 2) end -- the box shrinks with the text
	end
end)

T.test("caliber: what counts as one, in names of one and of several lines", function()
	local w = setup({ labels = true, caliber = 2 })
	local mm = string.char(236, 236)
	for name, want in pairs({ ["5.56x45 FMJ"] = "FMJ", [".45 ACP"] = "ACP", [".338 Lapua Magnum"] = "Lapua Magnum", ["9x39 SP-5"] = "SP-5", ["7.62x54 7N1"] = "7N1",
		["5,45x39 " .. mm .. " HP"] = "HP", ["9x19 mm AP"] = "AP", ["Ammo 5,56x45 " .. mm .. " FMJ"] = "FMJ", ["9x18 +P+"] = "+P+", ["12.7x55"] = "12.7x55",
		["OG-7V"] = "OG-7V", ["M203"] = "M203", ["VOG-25"] = "VOG-25", ["Bullet?"] = "Bullet?" }) do
		for words = 1, 4 do -- so many words in a line, the last line first
			local list = {}
			for word in name:gmatch("%S+") do list[#list + 1] = word end
			local lines = {}
			for i = #list, 1, -words do
				lines[#lines + 1] = table.concat(list, " ", math.max(i - words + 1, 1), i)
			end
			w.lines = lines
			local ci = { container = w.gui.CC.actor_bag, cell = win(0, 0, 80, 80), H = 80 }
			w.stubs.z_item_icon_info.Add_Mag_Icon_Text(ci, nil, nil, "ak")
			local r = {}
			for i = #ci.mag_ammo_name, 1, -1 do r[#r + 1] = ci.mag_ammo_name[i].text end
			T.eq(table.concat(r, " "), want)
		end
	end
end)

T.test("right-click actions are the backpack's; a missing function turns the patch off", function()
	local w = setup()
	T.eq(w.gui:Cont_Custom(nil, "actor_mags"), true)
	T.eq(w.gui.bag_id.actor_mags, 3)
	w = setup({ missing = true })
	T.ok(w.log:find("magazine_binder.room_in_pouch", 1, true))
	T.eq(w.gui:Cont_Custom(nil, "actor_mags"), false)
end)

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

T.test("suit change: thrown out mags go back in, once, and only those still carried", function()
	local w = setup()
	for id = 1, 4 do w.add(id, "ak", 5) end
	w.validate(1, true) -- suit off
	T.eq(count(w.carried), 1)
	w.validate(1, true) -- something else is put on, still no room
	T.eq(count(w.carried), 1)
	w.validate(4)
	T.eq(count(w.carried), 4) T.eq(w.mags_refreshed, 1)
	w.validate(0, true)
	w.on_ground = 2
	w.validate(4)
	T.eq(count(w.carried), 3) T.eq(w.carried[2], nil)
end)

T.test("a smaller suit takes what fits; the rest is forgotten", function()
	local w = setup()
	for id = 1, 4 do w.add(id, "ak", 5) end
	w.validate(0, true) w.validate(2)
	T.eq(count(w.carried), 2)
	w.validate(4)
	T.eq(count(w.carried), 2)
end)

T.test("a suit without room for any: all are forgotten", function()
	local w = setup()
	for id = 1, 4 do w.add(id, "ak", 5) end
	w.validate(0, true)
	w.validate(0) w.validate(4)
	T.eq(count(w.carried), 0)
end)

T.test("a backpack or pouch taken off with a suit on: its mags stay out", function()
	local w = setup()
	for id = 1, 4 do w.add(id, "ak", 5) end
	w.validate(2) w.validate(4)
	T.eq(count(w.carried), 2)
end)

T.test("a smaller suit takes the mags with the most rounds", function()
	for _, full in ipairs({ { 1, 2 }, { 3, 4 }, { 1, 4 }, { 2, 3 } }) do
		local w = setup()
		w.data = {}
		for id = 1, 4 do
			w.add(id, "ak", 0)
			w.data[id] = { loaded = {} }
		end
		for _, id in ipairs(full) do w.data[id].loaded = { "a", "a" } end
		w.validate(0, true) w.validate(2)
		T.eq(count(w.carried), 2)
		for _, id in ipairs(full) do T.eq(w.carried[id] ~= nil, true) end
	end
end)

T.test("a backpack or pouch worn before the suit takes some; the suit still gets the rest", function()
	local w = setup()
	for id = 1, 4 do w.add(id, "ak", 5) end
	w.validate(0, true) w.validate(1, true)
	T.eq(count(w.carried), 1)
	w.validate(4)
	T.eq(count(w.carried), 4)
end)

T.test("switched off: the mags mod is left alone", function()
	local w = setup()
	w.mcm = false
	w.callbacks.on_option_change()
	w.add(1, "ak", 5)
	w.validate(0, true) w.validate(4)
	T.eq(count(w.carried), 0)
end)

T.test("scripts that survive a load (-keep_lua) patch the inventory and the mags mod once", function()
	local w = setup()
	local init, parse = w.gui.InitControls, w.gui.ParseInventory
	local validate = w.binder.validate_loadout
	w.env.on_game_start()
	w.callbacks.actor_on_first_update()
	T.eq(w.gui.InitControls, init) T.eq(w.gui.ParseInventory, parse) T.eq(w.binder.validate_loadout, validate)
end)

T.test("default inventory: the strip is as wide as the panel and in place before Reset fills the grid", function()
	local w = setup({ game = true })
	T.eq(letters(w), "S S S S M M M M L")
	T.eq(w.gui:Reset("x"), "x") T.eq(w.y_at_reset, 121 + 86)
	T.eq(w.cc.prof.w, 462)
	w.gui.mode = "trade"
	w.gui:Reset()
	T.eq(w.gui.CC.actor_bag.prof.pos.y, 121) T.eq(w.gui.CC.actor_trade_bag.prof.pos.y, 379 + 86)
	w.gui.mode = "repair"
	w.gui:Reset()
	T.eq(w.gui.CC.actor_trade_bag.prof.pos.y, 379) T.eq(w.cc.prof.shown, false)
	w.gui.mode = "inventory"
	w.mcm = false
	w.callbacks.on_option_change()
	w.gui:Reset()
	T.eq(w.gui.CC.actor_bag.prof.pos.y, 121) T.eq(w.gui.CC.actor_bag.prof.h, 602)
end)

T.test("thrown out mags are forgotten: option off and on, another game, taken out by hand", function()
	for _, how in ipairs({ "option", "load", "hand" }) do
		local w = setup()
		for id = 1, 2 do w.add(id, "ak", 5) end
		w.validate(0, true)
		if how == "option" then
			w.mcm = false w.callbacks.on_option_change()
			w.mcm = true w.callbacks.on_option_change()
		elseif how == "load" then
			w.env.on_game_start()
		else
			for _ = 1, 2 do -- in, then out again
				for id = 1, 2 do w.stubs.magazines.loadout_func(w.inv[id]) end
				w.gui:UpdateSlots()
			end
		end
		w.validate(4)
		T.eq(count(w.carried), 0, how)
	end
end)

T.test("hover keys of a mags mod fork work on a mag in a slot", function()
	local w = setup()
	w.add(1, "ak", 5)
	w.gui.mode = "inventory"
	w.gui:UpdateSlots()
	local keys = { key_load_mag = 19, key_unload_mag = 45, key_loadout_mag = 46, untagged_load = true }
	local loaded
	w.stubs.magazines.begin_mag_load = function(obj, ammo) loaded = ammo end
	w.env.ui_events = { WINDOW_KEY_PRESSED = 1 }
	w.env.simple_load_magazine = false -- BWais's mod is not there
	w.env.magazines_mcm = { get_config = function(k) return keys[k] end }
	w.env.mag_marks = { get_mark = function() end, find_auto_ammo = function() return "box" end }
	w.gui.hover = { bag = "actor_mags", idx = 1 }
	w.gui:OnKeyboard(19, 1) T.eq(loaded, "box")
	w.gui:OnKeyboard(45, 1) T.eq(w.unloaded, 1)
	w.gui:OnKeyboard(46, 0) T.ok(w.carried[1]) -- a key release
	w.gui.mode = "trade"
	w.gui:OnKeyboard(46, 1) T.ok(w.carried[1])
	w.gui.mode = "inventory"
	w.gui.hover.bag = "actor_bag"
	w.gui:OnKeyboard(46, 1) T.ok(w.carried[1]) -- the fork's own
	w.gui.hover.bag = "actor_mags"
	w.gui:OnKeyboard(46, 1) T.eq(w.carried[1], nil)
	T.eq(w.base.OnKeyboard, 6)
end)

T.test("hover keys: without the fork its config is never asked (the base mod's errors on unknown keys)", function()
	local w = setup()
	w.add(1, "ak", 5)
	w.gui.mode = "inventory"
	w.gui:UpdateSlots()
	w.env.ui_events = { WINDOW_KEY_PRESSED = 1 }
	w.env.simple_load_magazine, w.env.mag_marks = false, false
	w.env.magazines_mcm = { get_config = function(k) error("unknown key " .. k) end }
	w.gui.hover = { bag = "actor_mags", idx = 1 }
	w.gui:OnKeyboard(46, 1)
	T.ok(w.carried[1])
end)

return T.run()
