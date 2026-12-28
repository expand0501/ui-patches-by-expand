local T = require("harness")

-- a window: only place, size, shown and cursor state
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
	function o:SetTextureColor() end
	function o:GetTextureRect() return { x1 = 1620, y1 = 0, x2 = 2304, y2 = 1536 } end
	function o:SetTextureRect(r) self.rect = r end
	function o:IsCursorOverWindow() return self.cursor or false end
	return o
end

local function item(id, section)
	return { id = function() return id end, section = function() return section end }
end

local function container(id)
	local cc = { ID = id, cell = {}, prof = win(0, 0, 100, 100), scroll = win(0, 0, 100, 100), st = win(0, 0, 100, 100),
		disable_callback = {}, objs = {}, grid_size = 41, grid_line = 2 }
	function cc:AddItemManual(obj, _, i)
		local c = self.cell[i]
		if not c then
			c = { cell = win(), hl = win(), lit = 0 }
			function c:Highlight(v) if v then self.lit = self.lit + 1 end end
			function c:IsShown() return self.ID ~= nil end
			self.cell[i] = c
		end
		if obj then c.ID = obj:id() self.objs[i] = obj end
	end
	function cc:RemoveItemManual(i) self.cell[i].ID = nil self.objs[i] = nil end
	function cc:Reinit(t) self.filled = t end
	function cc:GetObj(i) return self.objs[i] end
	function cc:Scroll_Reinit() end
	function cc:SetGridSpecs() end
	function cc:Show(v) self.prof:Show(v) end
	function cc:IsCursorOverWindow() return self.cursor or false end
	function cc:GetCell_Focused() if self.focus then return self.ID, self.focus, self.objs[self.focus] end end
	return cc
end

local SLOT = { wd_promin = "forearm", wd_promin_2 = "forearm", wd_vektor = "wrist", glowstick = "side", photo = "patch" }

local function setup(o)
	o = o or {}
	local w = { worn = {}, inv = {}, msgs = {}, calls = {}, callbacks = {}, queue = {}, now = 1000, modules = {}, base = {} }
	local class = {}
	for _, name in ipairs({ "InitControls", "UpdateSlots", "Update", "On_CC_DragDrop", "On_CC_Mouse1_DB", "On_CC_Hover" }) do
		class[name] = function() w.base[name] = (w.base[name] or 0) + 1 end
	end
	class.UpdateStyles = function(self) -- UI Rework picks the layout and puts the weapon cells back every time
		local vert = self.settings.use_inv_vert
		self.CC.actor_equ = vert and self.actor_equ_vert or self.actor_equ_def
		for i, y in pairs(vert and { [2] = 1, [3] = 1 } or { [2] = 217, [3] = 325 }) do
			self.CC.actor_equ.cell[i].cell:SetWndPos({ x = 1, y = y })
			self.CC.actor_equ.cell[i].hl:SetWndPos({ x = 1, y = y })
		end
		self.equ_background.texture = "original"
	end
	class.ParseInventory = function(_, _, _, by_id)
		local r = {}
		for _, obj in pairs(w.inv) do r[by_id and obj:id() or #r + 1] = obj end
		return r
	end
	class.Cont_Custom = function(_, _, bag) return bag == "actor_bag" end
	class.On_Item_Update = function() w.refreshed = (w.refreshed or 0) + 1 end
	class.DB_Custom = function() return false end
	class.Picker_Ownership = function(_, bag, idx) if bag == "picker" then return w.picker_of, 1 end return bag, idx end
	class.IsShown = function() return true end

	local settings = { use_alt_inv = o.style or 3, use_inv_vert = o.vert or false, use_alt_blockers = 1, slot_colors = true }
	local gui = setmetatable({ mode = "inventory", CC = {}, bag_id = {}, properties = { drop = { cont = {} } },
		blocker_arty = {}, trash = win(), equ_background = win(), faction_color = 1 }, { __index = class })
	for _, id in ipairs({ "actor_equ", "actor_belt", "actor_quick", "actor_bag", "actor_trade_bag" }) do gui.CC[id] = container(id) end
	for i = 1, 13 do gui.CC.actor_equ:AddItemManual(nil, nil, i) end
	gui.settings = settings
	gui.actor_equ_def = gui.CC.actor_equ
	gui.actor_equ_vert = container("actor_equ")
	gui.blocker_bkpk_vert = win(110, 325, 75, 96)
	gui.actor_equ_def.prof.pos.x, gui.actor_equ_vert.prof.pos.x = 11, -17
	for i = 1, 13 do gui.actor_equ_vert:AddItemManual(nil, nil, i) end
	for i = 2, 3 do gui.actor_equ_vert.cell[i].cell.h = 312 end
	gui.actor_equ_vert.cell[7].cell.h = 150
	gui.actor_equ_vert.cell[13].cell.pos.y = 325
	for i = 1, 5 do gui.CC.actor_belt:AddItemManual(nil, nil, i) gui.blocker_arty[i] = win(0, 0, 58, 58) end
	for i = 2, 3 do gui.CC.actor_equ.cell[i].cell.h = 96 end
	gui.CC.actor_equ.cell[4].cell.pos.y = 433
	gui.CC.actor_belt.prof.pos.y, gui.CC.actor_belt.prof.h = 510, 58
	class.UpdateStyles(gui)
	if o.game then -- the default inventory: one slot layout, no styles, Reset runs at every opening
		class.UpdateStyles, gui.actor_equ_def, gui.actor_equ_vert, gui.blocker_bkpk_vert = nil, nil, nil, nil
		class.Reset = function(_, obj) w.reset = obj w.y_at_reset = gui.CC.actor_quick.prof.pos.y return "done" end
		gui.CC.actor_equ, gui.CC.actor_quick, gui.CC.actor_belt = container("actor_equ"), container("actor_quick"), container("actor_belt")
		for i = 1, 13 do gui.CC.actor_equ:AddItemManual(nil, nil, i) end
		for i, p in pairs({ [2] = { 74, 233 }, [3] = { 74, 233 }, [4] = { 323, 41 }, [7] = { 132, 173 }, [9] = { 376, 36 }, [13] = { 322, 91 } }) do
			local c = gui.CC.actor_equ.cell[i]
			c.cell, c.hl = win(0, p[1], 70, p[2]), win(0, p[1], 70, p[2])
		end
		gui.CC.actor_quick.prof, gui.CC.actor_belt.prof = win(10, 430, 253, 54), win(0, o.moved and 540 or 510, 273, 50)
		for i = 1, 5 do gui.CC.actor_belt:AddItemManual(nil, nil, i) gui.blocker_arty[i] = win(7, -10, 48, 61) end
		gui.equ_background = win(0, 0, o.width or 273, 768)
		gui.blocker_bkpk = win(90, 320, 91, 103)
		settings = nil
	end

	local env
	local stubs = {
		game = { translate_string = function(s) return s end },
		AC_ID = 0, EDDListType = { iActorSlot = 1 },
		db = { actor = { alive = function() return true end, object_id = function(_, id) return w.inv[id] end } },
		time_global = function() return w.now end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		Frect = function() return { set = function(_, x1, y1, x2, y2) return { x1 = x1, y1 = y1, x2 = x2, y2 = y2 } end } end,
		CScriptXmlInit = function() return { ParseFile = function(_, f) w.file = f end, InitStatic = function() return win() end, InitTextWnd = function() return win() end } end,
		utils_ui = { UICellContainer = function(id) return container(id) end },
		utils_xml = { get_color = function() return "" end },
		ui_inventory = o.game and { UIInventory = class, GUI = gui } or { UIInventory = class, GUI = gui, color_settings = settings,
			slot_colors = { [9] = 9 }, ui_rework_support = { str_blocker_lst = { "_lock" } } },
		actor_menu = { set_msg = function(_, s) w.msgs[#w.msgs + 1] = s end },
		ui_patches_mcm = { get = function() return w.mcm ~= false end, find_missing = T.load_script("ui_patches_mcm", {}).find_missing },
		ui_item = { item_description = function() return "base" end, get_sec_name = function(s) return s end },
		SYS_GetParam = function(_, s) return s == "glowstick" and 8 or nil end,
		RegisterScriptCallback = function(n, f) w.callbacks[n] = f end,
		printf = function(s, a) w.log = s:format(a) end,
		d_bracer = {
			get_worn_object = function() return w.worn.bracer end,
			is_bracer_section = function(s) return s == "wd_bracer" end,
			wear = function(obj) w.worn.bracer = obj return true end,
			take_off = function() w.worn = { wrist = w.worn.wrist } end,
		},
		wd_slots = {
			get_mounted_object = function(s) return w.worn[s] end,
			get_slot_of = function(s) return SLOT[s] end,
			is_bracer_worn = function() return w.worn.bracer ~= nil end,
			is_in_place = function(s) return s == "patch" end,
			mount = function(obj)
				local s = SLOT[obj:section()]
				if s ~= "wrist" and not w.worn.bracer then return false, "no_bracer" end
				w.worn[s] = obj
				return true
			end,
			unmount = function(s) w.worn[s] = nil end,
		},
		wd_inspect = { run_swap = function(f) if w.delay then w.queue[#w.queue + 1] = f else f() end end },
		wd_customize = { get_install_reject_reason = function(_, bays, m)
			for _, b in ipairs(bays) do if b == m.bay then return nil end end
			return "module_locked"
		end },
		d_promin = {
			get_installed_modules = function() return w.modules end,
			get_active_bay_ids = function()
				if not w.worn.forearm then return {} end
				return w.worn.forearm:section() == "wd_promin_2" and { "map", "conn", "side" } or { "map" }
			end,
			install_module = function(obj) w.modules[#w.modules + 1] = obj:section() end,
		},
		d_promin_config = {
			get_module = function(n) return ({ mod_map = { bay = "map", section = "mod_map" } })[n] end,
			get_module_of_section = function(s) return ({ mod_map = { bay = "map" }, mod_side = { bay = "side" } })[s] end,
			get_tier_of = function(s) return s:find("wd_promin", 1, true) and {} or nil end,
		},
	}
	if o.missing then stubs.wd_slots.mount = nil end
	env = T.load_script("ui_wearable_slots", stubs)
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
	w.env = env
	w.stubs, w.gui, w.settings = stubs, gui, settings
	if not o.missing then
		gui:InitControls()
		gui.scroll_prev, gui.scroll_next = win(0, 500, 10, 48), win(200, 500, 10, 48) -- Artefacts Belt Scroller, after ours
		if o.game then gui:Reset() else gui:UpdateStyles() end
		w.row = gui.CC.actor_wear
	end
	w.add = function(id, section) w.inv[id] = item(id, section) return w.inv[id] end
	w.drag = function(id, to, from)
		from = from or "actor_bag"
		gui.CC[from].objs[1] = w.inv[id]
		w.row.focus = to
		gui:On_CC_DragDrop(from, 1)
	end
	return w
end

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

T.test("layout: moved with the row, restored without it, stable when applied again", function()
	local w = setup()
	local equ, belt = w.gui.CC.actor_equ, w.gui.CC.actor_belt
	w.gui:UpdateStyles()
	T.eq(w.gui.equ_background.texture, "ui_wearable_slots_back")
	T.eq(equ.cell[2].cell.pos.y, 217) T.eq(equ.cell[2].cell.h, 86)
	T.eq(equ.cell[3].cell.pos.y, 315) T.eq(equ.cell[3].hl.h, 86)
	T.eq(equ.cell[4].cell.pos.y, 461)
	T.eq(belt.prof.pos.y, 522) T.eq(belt.prof.h, 46)
	w.mcm = false
	w.callbacks.on_option_change()
	w.gui:UpdateStyles()
	T.eq(w.gui.equ_background.texture, "original")
	T.eq(equ.cell[3].cell.pos.y, 325) T.eq(equ.cell[3].cell.h, 96)
	T.eq(equ.cell[4].cell.pos.y, 433)
	T.eq(belt.prof.pos.y, 510) T.eq(belt.prof.h, 58)
	T.eq(w.row.prof.shown, false)
end)

T.test("vertical weapons: shorter weapons and armour, lower cells up, row offset; switching restores", function()
	local w = setup({ vert = true })
	local vert, belt = w.gui.actor_equ_vert, w.gui.CC.actor_belt
	T.eq(w.gui.equ_background.texture, "ui_wearable_slots_back_vert_3")
	T.eq(w.gui.wearable_row.equ, vert) T.eq(w.row.prof.pos.x, 28)
	T.eq(vert.cell[2].cell.h, 292) T.eq(vert.cell[3].hl.h, 292) T.eq(vert.cell[2].cell.pos.y, 1)
	T.eq(vert.cell[7].cell.h, 130)
	T.eq(vert.cell[13].cell.pos.y, 305) T.eq(w.gui.blocker_bkpk_vert.pos.y, 305)
	T.eq(belt.prof.pos.y, 522)
	w.settings.use_inv_vert = false
	w.gui:UpdateStyles()
	T.eq(w.gui.CC.actor_wear, w.gui.wearable_rows[false].cc)
	T.eq(vert.cell[7].cell.h, 150) T.eq(vert.cell[13].cell.pos.y, 325)
	T.eq(w.gui.actor_equ_def.cell[2].cell.h, 86) T.eq(belt.prof.pos.y, 522)
	w.settings.use_inv_vert = true
	w.settings.use_alt_inv = 4
	w.gui:UpdateStyles()
	T.eq(vert.cell[2].cell.h, 312) T.eq(belt.prof.pos.y, 510) T.eq(belt.prof.h, 58)
end)

T.test("every weapon layout and style has its own background", function()
	for vert, names in pairs({ [false] = { "_1", "_2", "" }, [true] = { "_vert_1", "_vert_2", "_vert_3" } }) do
		for style, name in ipairs(names) do
			T.eq(setup({ style = style, vert = vert }).gui.equ_background.texture, "ui_wearable_slots_back" .. name)
		end
	end
end)

T.test("labels follow UI Rework's own label option", function()
	local w = setup()
	T.eq(w.gui.wearable_row.label[1].shown, false)
	w.settings.use_inv_labels = true
	w.gui:UpdateStyles()
	T.eq(w.gui.wearable_row.label[5].shown, true)
end)

T.test("styles without our background keep the original layout and show worn items in the grid", function()
	for _, o in ipairs({ { style = 4 }, { style = 4, vert = true } }) do
		local w = setup(o)
		T.eq(w.gui.equ_background.texture, "original")
		w.worn.wrist = w.add(5, "wd_vektor")
		T.eq(count(w.gui:ParseInventory(item(0, "actor"), nil, true)), 1)
	end
end)

T.test("worn items leave the actor's grid, not another owner's and not the repair window", function()
	local w = setup()
	w.worn.wrist = w.add(5, "wd_vektor")
	w.add(6, "wd_vektor")
	local actor = item(0, "actor")
	local by_id = w.gui:ParseInventory(actor, nil, true)
	T.eq(by_id[5], nil) T.eq(by_id[6]:id(), 6)
	T.eq(w.counted, 2) -- the tab weight still counts the worn item
	T.eq(#w.gui:ParseInventory(actor), 1)
	T.eq(#w.gui:ParseInventory(item(77, "npc")), 2)
	w.gui.mode = "repair"
	T.eq(#w.gui:ParseInventory(actor), 2)
end)

T.test("a grid refilled by another mod with the full list has no worn items", function()
	local w = setup()
	w.worn.wrist = w.add(5, "wd_vektor")
	local all = { w.worn.wrist, w.add(6, "wd_vektor") }
	for _, id in ipairs({ "actor_bag", "actor_trade_bag" }) do
		w.gui.CC[id]:Reinit(all)
		T.eq(#w.gui.CC[id].filled, 1) T.eq(w.gui.CC[id].filled[1]:id(), 6)
	end
	w.gui.mode = "repair"
	w.gui.CC.actor_bag:Reinit(all)
	T.eq(#w.gui.CC.actor_bag.filled, 2)
end)

T.test("drag: right slot mounts, wrong slot only tells, missing bracer mounts nothing", function()
	local w = setup()
	w.add(5, "wd_vektor") w.add(6, "wd_promin") w.add(7, "wd_bracer")
	w.drag(5, 2)
	T.eq(w.worn.wrist, nil) T.eq(w.msgs[1], "st_wd_customize_wrong_slot")
	w.drag(5, 3)
	T.eq(w.worn.wrist:id(), 5)
	w.drag(6, 2)
	T.eq(w.worn.forearm, nil)
	w.drag(7, 1) w.drag(6, 2)
	T.eq(w.worn.forearm:id(), 6)
	T.eq(w.base.On_CC_DragDrop, nil)
	w.add(8, "bread") w.drag(8, 2)
	T.eq(w.base.On_CC_DragDrop, 1)
end)

T.test("drag from the row to the backpack takes off, dropping elsewhere does nothing, the trash is the game's", function()
	local w = setup()
	w.worn.wrist = w.add(5, "wd_vektor")
	w.gui:UpdateSlots()
	w.gui:On_CC_DragDrop("actor_wear", 3)
	T.eq(w.worn.wrist:id(), 5)
	w.gui.trash.cursor = true
	w.gui:On_CC_DragDrop("actor_wear", 3)
	T.eq(w.base.On_CC_DragDrop, 1)
	w.gui.trash.cursor = false
	w.gui.CC.actor_bag.cursor = true
	w.gui:On_CC_DragDrop("actor_wear", 3)
	T.eq(w.worn.wrist, nil)
end)

T.test("a delayed change does nothing when the item is gone", function()
	local w = setup()
	w.add(5, "wd_vektor")
	w.delay = true
	w.drag(5, 3)
	w.inv[5] = nil
	w.queue[1]()
	T.eq(w.worn.wrist, nil)
end)

T.test("double click: puts on and takes off; the glowstick too", function()
	local w = setup()
	local bag = w.gui.CC.actor_bag
	bag.objs[1] = w.add(5, "wd_vektor")
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(w.worn.wrist:id(), 5)
	w.gui:UpdateSlots()
	w.gui:On_CC_Mouse1_DB("actor_wear", 3)
	T.eq(w.worn.wrist, nil)
	T.eq(w.base.On_CC_Mouse1_DB, nil)
	bag.objs[1] = w.add(6, "glowstick")
	w.worn.bracer = w.add(1, "wd_bracer")
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(w.worn.side:id(), 6)
	T.eq(w.base.On_CC_Mouse1_DB, nil)
	bag.objs[1] = w.inv[5]
	w.gui.mode = "loot"
	w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(w.base.On_CC_Mouse1_DB, 1)
end)

T.test("locks and module markers", function()
	local w = setup()
	local row = w.gui.wearable_row
	w.gui:UpdateSlots()
	T.eq(row.lock[1].shown, false) T.eq(row.lock[2].shown, true) T.eq(row.lock[3].shown, false) T.eq(row.lock[5].shown, true)
	T.eq(row.mark[1].shown, false)
	w.worn.bracer, w.worn.forearm = w.add(1, "wd_bracer"), w.add(2, "wd_promin_2")
	w.modules = { "mod_map" }
	w.gui:UpdateSlots()
	T.eq(row.lock[5].shown, false)
	T.eq(row.mark[3].texture, "ui_wearable_slots_mark_full") -- first bay, left
	T.eq(row.mark[1].texture, "ui_wearable_slots_mark_free") T.eq(row.mark[1].shown, true)
	w.worn.forearm = w.add(3, "wd_promin")
	w.gui:UpdateSlots()
	T.eq(row.mark[1].texture, "ui_wearable_slots_mark_full") T.eq(row.mark[2].shown, false)
	T.eq(w.row.cell[2].ID, 3)
end)

T.test("modules: need a worn Promin with that bay", function()
	local w = setup()
	w.add(9, "mod_side") w.add(10, "mod_map")
	w.drag(10, 2)
	T.eq(w.msgs[1], "st_wd_customize_no_promin")
	w.worn.forearm = w.add(2, "wd_promin")
	w.drag(9, 2)
	T.eq(w.msgs[2], "st_wd_customize_module_locked")
	w.drag(10, 2)
	T.eq(w.modules[1], "mod_map")
end)

T.test("a change made elsewhere refreshes once", function()
	local w = setup()
	w.gui:Update()
	local before = w.refreshed or 0
	w.now = w.now + 300 w.gui:Update()
	T.eq(w.refreshed or 0, before)
	w.worn.wrist = w.add(5, "wd_vektor")
	w.gui:Update()
	T.eq(w.refreshed or 0, before)
	w.now = w.now + 300 w.gui:Update()
	w.now = w.now + 300 w.gui:Update()
	T.eq(w.refreshed, before + 1)
end)

-- 0.8.0 before release: the refresh that had just shown a change was followed by a second one
T.test("a change the inventory has already shown is not refreshed again", function()
	local w = setup()
	w.gui:UpdateSlots()
	w.now = 5000 w.gui:Update()
	T.eq(w.refreshed, nil, "after opening")
	w.worn.wrist = w.add(5, "wd_vektor")
	w.gui:UpdateSlots()
	w.now = 6000 w.gui:Update()
	T.eq(w.refreshed, nil, "after a change")
end)

T.test("scripts that survive a load (-keep_lua) patch the inventory once", function()
	local w = setup()
	local init, update = w.gui.InitControls, w.gui.Update
	w.env.on_game_start()
	local parse = w.gui.ParseInventory
	w.callbacks.actor_on_first_update()
	T.eq(w.gui.InitControls, init) T.eq(w.gui.Update, update) T.eq(w.gui.ParseInventory, parse)
end)

T.test("hover: the slot area doesn't clear a hovered wearable cell; matching cell lights up once", function()
	local w = setup()
	w.row.cursor = true
	w.gui:On_CC_Hover("actor_equ", false)
	T.eq(w.base.On_CC_Hover, nil)
	w.row.cursor = false
	w.gui.CC.actor_bag.objs[1] = w.add(5, "wd_vektor")
	w.gui:On_CC_Hover("actor_bag", 1) w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.row.cell[3].lit, 1)
	T.eq(w.gui.highlight_set, true) -- else SortingPlus never puts it out
end)

T.test("hover: the matching cell lights up again after the cursor left the grid", function()
	local w = setup()
	w.gui.CC.actor_bag.objs[1] = w.add(5, "wd_vektor")
	w.gui.found_cell = true
	w.gui:On_CC_Hover("actor_bag", 1) w.gui:Update() w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.row.cell[3].lit, 1)
	w.gui.found_cell = false
	w.gui:Update()
	w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.row.cell[3].lit, 2)
end)

T.test("tooltip lists bays only for the worn Promin", function()
	local w = setup()
	w.worn.forearm = w.add(2, "wd_promin_2")
	w.modules = { "mod_map" }
	local text = w.stubs.ui_item.item_description(w.inv[2], "")
	T.eq(text:find("mod_map", 1, true) ~= nil, true)
	local _, free = text:gsub("bay_free", "")
	T.eq(free, 2)
	T.eq(w.stubs.ui_item.item_description(w.add(3, "wd_promin"), ""), "base")
	T.eq(w.stubs.ui_item.item_description(w.add(4, "wd_other"), ""), "base")
	-- the text of the last item is kept by the game: our lines still follow the modules and what is worn
	w.modules = {}
	T.eq(w.stubs.ui_item.item_description(w.inv[2], ""):find("mod_map", 1, true), nil)
	w.worn.forearm = nil
	T.eq(w.stubs.ui_item.item_description(w.inv[2], ""), "base")
end)

T.test("a renamed function in Wearable Devices turns the patch off", function()
	local w = setup({ missing = true })
	T.eq(w.log:find("wd_slots.mount", 1, true) ~= nil, true)
	T.eq(w.callbacks.on_option_change, nil)
end)

T.test("weapon bars follow the shorter weapon cells", function()
	local w = setup()
	local bar = { pos = { x = 0, y = 103 } }
	function bar:GetWndPos() return { x = self.pos.x, y = self.pos.y } end
	function bar:SetWndPos(p) self.pos = p end
	w.gui.CC.actor_equ.cell[2].bar = bar
	w.gui:UpdateSlots()
	T.eq(w.base.UpdateSlots, 2) -- filled again, for the part dots
	w.gui:UpdateSlots()
	T.eq(w.base.UpdateSlots, 3)
	T.eq(bar.pos.y, 93)
	w.mcm = false
	w.callbacks.on_option_change()
	w.gui:UpdateStyles()
	T.eq(bar.pos.y, 103)
end)

T.test("default inventory: our picture above the stats, slots moved before Reset fills them, all restored", function()
	local w = setup({ game = true })
	local gui = w.gui
	local equ = gui.CC.actor_equ
	T.eq(gui:Reset("npc"), "done") T.eq(w.reset, "npc") T.eq(w.y_at_reset, 458)
	T.eq(w.file, "ui_wearable_slots_game.xml")
	T.eq(gui.equ_background.texture, "ui_wearable_slots_back_game") T.eq(gui.equ_background.h, 565)
	local rest = gui.wearable_rest.win
	T.eq(rest.shown, true) T.eq(rest.pos.y, 565) T.eq(rest.h, 203) T.eq(rest.rect.y1, 1130) T.eq(rest.rect.y2, 1536)
	T.eq(equ.cell[2].cell.h, 208) T.eq(equ.cell[3].hl.h, 208) T.eq(equ.cell[2].cell.pos.y, 74)
	T.eq(equ.cell[7].cell.h, 148) T.eq(equ.cell[4].cell.pos.y, 298) T.eq(equ.cell[13].cell.pos.y, 297)
	T.eq(gui.blocker_bkpk.pos.y, 295) T.eq(gui.CC.actor_belt.prof.pos.y, 520)
	T.eq(gui.blocker_arty[5].pos.y, -3) T.eq(gui.blocker_arty[5].h, 48)
	w.mcm = false
	w.callbacks.on_option_change()
	gui:Reset()
	T.eq(gui.equ_background.texture, "ui_inGame2_inventory_back") T.eq(gui.equ_background.h, 768) T.eq(rest.shown, false)
	T.eq(equ.cell[2].cell.h, 233) T.eq(equ.cell[4].cell.pos.y, 323) T.eq(gui.CC.actor_quick.prof.pos.y, 430)
	T.eq(gui.blocker_arty[1].h, 61) T.eq(w.row.prof.shown, false)
end)

T.test("default inventory: drag, hover, locks and the backpack grid work without UI Rework's settings", function()
	local w = setup({ game = true })
	w.gui.CC.actor_bag.objs[1] = w.add(5, "wd_vektor")
	w.gui:On_CC_Hover("actor_bag", 1)
	T.eq(w.row.cell[3].lit, 1)
	w.drag(5, 3)
	T.eq(w.worn.wrist:id(), 5)
	w.gui:UpdateSlots()
	T.eq(w.row.cell[3].ID, 5) T.eq(w.gui.wearable_row.lock[2].shown, true)
	T.eq(#w.gui:ParseInventory(item(0, "actor")), 0)
end)

T.test("default inventory: 4:3 has its own layout file; slots moved by another mod turn the row off", function()
	T.eq(setup({ game = true, width = 341 }).file, "ui_wearable_slots_game_43.xml")
	local w = setup({ game = true, moved = true })
	T.eq(w.gui.CC.actor_wear, nil) T.eq(w.gui.equ_background.texture, nil)
	w.worn.wrist = w.add(5, "wd_vektor")
	w.gui:UpdateSlots() w.gui:Update()
	w.gui:On_CC_Hover("actor_bag", 1) w.gui:On_CC_DragDrop("actor_bag", 1) w.gui:On_CC_Mouse1_DB("actor_bag", 1)
	T.eq(#w.gui:ParseInventory(item(0, "actor")), 1) -- still in the grid
end)

T.test("the arrows of Artefacts Belt Scroller move with the belt and back", function()
	for _, c in ipairs({ { { game = true }, 510 }, { {}, 506 }, { { vert = true }, 506 } }) do
		local w = setup(c[1])
		local open = function() if c[1].game then w.gui:Reset() else w.gui:UpdateStyles() end end
		open()
		T.eq(w.gui.scroll_prev.pos.y, c[2]) T.eq(w.gui.scroll_next.pos.y, c[2])
		w.mcm = false
		w.callbacks.on_option_change()
		open()
		T.eq(w.gui.scroll_next.pos.y, 500)
	end
end)

T.test("double click in the picker of a stack: like in the grid it belongs to", function()
	local w = setup()
	w.gui.CC.picker = container("picker")
	w.gui.CC.picker.objs[2] = w.add(5, "wd_vektor")
	w.picker_of = "npc_bag"
	w.gui:On_CC_Mouse1_DB("picker", 2)
	T.eq(w.worn.wrist, nil) T.eq(w.base.On_CC_Mouse1_DB, 1)
	w.picker_of = "actor_bag"
	w.gui:On_CC_Mouse1_DB("picker", 2)
	T.eq(w.worn.wrist:id(), 5) T.eq(w.base.On_CC_Mouse1_DB, 1)
end)

return T.run()
