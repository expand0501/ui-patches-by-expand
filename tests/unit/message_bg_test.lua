local T = require("harness")

local function wnd(x, y, w, h, text)
	local o = { x = x, y = y, w = w, h = h, text = text, shown = true, kids = {} }
	function o:GetWndPos() return { x = self.x, y = self.y } end
	function o:SetWndPos(p) self.x, self.y = p.x, p.y end
	function o:GetWidth() return self.w end
	function o:GetHeight() return self.h end
	function o:SetWndSize(s) self.w, self.h = s.x, s.y end
	function o:GetText() return self.text end
	function o:SetText(t) self.text = t end
	function o:GetFont() return 1 end
	function o:SetFont() end
	function o:AdjustWidthToText() self.w = #self.text * 5 end
	function o:IsShown() return self.shown end
	function o:Show(b) self.shown = b end
	function o:DetachChild(c)
		for i, k in ipairs(self.kids) do if k == c then table.remove(self.kids, i) return end end
		error("not a child")
	end
	function o:AttachChild(c) self.kids[#self.kids + 1] = c end
	return o
end

local function load_patch(strength, on, header, align, ratio)
	local cb, node = {}, nil
	local window = wnd(0, 0, 1024, 768)
	local env = setmetatable({
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		device = function() return { width = 1024, height = 768 } end,
		printf = function() end,
		pdax_news_header = header,
		db = { actor = {} },
		ActorMenu = { get_messages_menu = function() return window end },
		utils_xml = { screen_ratio = function() return ratio or 0.75 end },
		CUITextWnd = function() return wnd(0, 0, 0, 0, "") end,
		CScriptXmlInit = function() return { ParseFile = function() end, InitFrame = function(_, n, parent)
			node = n
			local f = wnd(0, 0, 30, 30)
			f.panel = true
			parent:AttachChild(f)
			return f
		end } end,
		RegisterScriptCallback = function(n, f) cb[n] = cb[n] or {} table.insert(cb[n], f) end,
		ui_patches_mcm = { STRENGTH_MIN = 10, STRENGTH_MAX = 80, STRENGTH_STEP = 5, get = function(k) if k == "message_bg" then return on end if k == "message_bg_align" then return align end return strength end },
	}, { __index = _G })
	local chunk = assert(loadfile("mods/ui-patches-by-expand/src/gamedata/scripts/modxml_uip_message_bg.script"))
	setfenv(chunk, env)
	chunk()
	env.on_game_start()
	env.on_xml_read()
	cb.actor_on_first_update[1]()
	return cb, function() return node end, window, env
end

local function message(text, keep_owner)
	local m = wnd(15, 0, 800, 43)
	local icon, time, cap, msg = wnd(0, 0, 41, 29), wnd(46, 0, 25, 14, "12:00"), wnd(74, 0, 408, 14, "Name"), wnd(46, 20, 454, 20, text)
	m.kids = { icon, time, cap, msg }
	if keep_owner then
		m.AttachChildKeepOwner = m.AttachChild
	end
	return m, time, cap, msg, icon
end

local function send(cb, ...)
	for _, f in ipairs(cb.on_news_received) do f(...) end
end

T.test("panel, order, size, settings, list room", function()
for _, keep in ipairs({ true, false }) do
	local cb, node = load_patch(32, true)
	local m, time, cap, msg, icon = message("%c[255,1,2,3]" .. ("a"):rep(20) .. "\\nbb", keep)
	send(cb, m, time, cap, msg, icon)
	assert(node() == "strength_30", node())
	local p = m.kids[1]
	assert(p.panel and p.shown and m.kids[2] == icon and m.kids[5] == msg and #m.kids == 5, "draw order")
	assert(p.x == -10 and p.y == -10 and p.w == 146 + 20 and p.h == 43 + 17 and m.h == 48, p.w .. " " .. p.h)
	assert(msg.w == 454 and msg.text:find("%c[", 1, true), "text untouched")
end

local cb = load_patch(500, true)
local m, time, cap, msg, icon = message(("a"):rep(500))
send(cb, m, time, cap, msg, icon)
assert(m.kids[1].w == 500 + 20, "wrapped text fills its window")

cb = load_patch(30, false)
m, time, cap, msg, icon = message("x")
send(cb, m, time, cap, msg, icon)
assert(#m.kids == 4 and m.h == 48, "off")

-- 0.5.5: a place name longer than the name and the message stuck out of the panel (PDA Expanded hides the caption)
local function panel_width(header)
	local cb = load_patch(30, true, header)
	local m, time, cap, msg, icon = message("x")
	cap.shown = false
	send(cb, m, time, cap, msg, icon)
	return m.kids[1].w - 20
end
local function place(text) return { sender_place = function(caption) assert(caption == "Name") return text end } end
local second_row = 74 + 4 * 5 + 1.5 * 14
assert(panel_width(nil) == second_row and panel_width({}) == second_row and panel_width(place(nil)) == second_row, "no place")
assert(panel_width(place("ab")) == second_row, "short place")
assert(panel_width(place(("p"):rep(40))) == 74 + 200, "long place")
assert(panel_width(place(("p"):rep(400))) == 800, "place cut off at the message's edge")

local attr = { x = "15", y = "365", width = "800", height = "270", inverse_dir = "1", vert_interval = "3" }
cb.on_xml_read[1]([[ui\messages_window.xml]], {
	query = function() return { {} } end,
	getElementAttr = function() return attr end,
	setElementAttr = function(_, _, t) for k, v in pairs(t) do attr[k] = v end end,
})
assert(attr.x == 3 and attr.width == 812 and attr.right_ident == 12 and attr.height == 275 and attr.vert_interval == -2)
end)

-- the panel's half-strength point (12) must land on that of the health display: 6.83 * screen ratio
T.test("messages aligned with the health display", function()
	for _, ratio in ipairs({ 1, 0.8333, 0.75, 0.5625 }) do
		local _, _, window = load_patch(30, true, nil, true, ratio)
		assert(math.abs(12 + window.x - 6.83 * ratio) < 0.01 and window.y == 0, ratio .. ": " .. window.x)
	end
	local _, _, window = load_patch(30, true, nil, false)
	assert(window.x == 0, "switch off")
	_, _, window = load_patch(30, false, nil, true)
	assert(window.x == 0, "background off")

	local cb, _, live, env = load_patch(30, true, nil, true)
	local on = true
	env.ui_patches_mcm.get = function(k) if k == "message_bg_strength" then return 30 end return on end
	on = false
	cb.on_option_change[1]()
	assert(live.x == 0, "moves back at once")
	on = true
	cb.on_option_change[1]()
	local aligned = live.x
	assert(aligned < 0, "moves left again")
	live.x = 0 -- a new window after a resolution change
	cb.on_screen_resolution_changed[1]()
	assert(live.x == aligned, "aligned again after a resolution change")
	live.x = 0
	env.db.actor = nil
	cb.on_option_change[1]()
	assert(live.x == 0, "no level: window untouched")
end)

return T.run()
