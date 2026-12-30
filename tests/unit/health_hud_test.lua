-- Aligned health display, with the engine's own DXML parser and base GAMMA's own layout files (reference\)
local T = require("harness")
local ROOT = os.getenv("LUA_TEST_SRC") .. "/../../../../../"
local DXML = "../../../../../reference/repos/xray-monolith-baseline/gamedata/scripts/"
local HUD = ROOT .. "reference/repos/gamma-main/G.A.M.M.A/modpack_addons/G.A.M.M.A. Minimalist HUD/gamedata/configs/ui/"

local function explode(str, sep, plain)
	local out, from = {}, 1
	while true do
		local a, b = str:find(sep, from, plain)
		out[#out + 1] = str:sub(from, (a or 0) - 1):match("^%s*(.-)%s*$")
		if not a then return out end
		from = b + 1
	end
end

local function game(opt)
	opt = opt or {}
	local env, cb, now = nil, {}, 0
	local settings = { health_hud = opt.on ~= false, health_hud_plate = 30, health_hud_radiation = true, health_hud_warnings = true }
	local bhs = {
		maxhp = { head = 11, torso = 11, leftarm = 5, rightarm = 5, leftleg = 5, rightleg = 5 },
		health = { head = 11, torso = 11, leftarm = 5, rightarm = 5, leftleg = 5, rightleg = 5 },
		timedhp = { head = 0, torso = 0, leftarm = 0, rightarm = 0, leftleg = 0, rightleg = 0 },
		hud_blink_timer = { head = 0, torso = 0, leftarm = 0, rightarm = 0, leftleg = 0, rightleg = 0 },
		preview = { health = {}, bonus = {} },
	}
	-- as GAMMA sets them
	local bhs_mcm = { TEXT_BASED_PATCH = opt.text == true, NEW_LIMB_PENALTIES_FEATURE = not opt.old_penalties, leg_penalty_minimum_hp = 2, arm_penalty_minimum_hp = 6 }
	local shared = {
		printf = function() end,
		clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end,
		printf_me = function() end,
		is_empty = function(t) return not t or next(t) == nil end,
		str_explode = explode,
		str_explode_lim = function(str, sep)
			local a, b = str:find(sep)
			return a and { str:sub(1, a - 1), str:sub(b + 1) } or { str }
		end,
		try = function(f, ...) return f(...) end,
		trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end,
		one_space = function(s) return (s:gsub("%s+", " ")) end,
		dup_table = function(t) local r = {} for k, v in pairs(t) do r[k] = v end return r end,
		k2t_table = function(t) local r = {} for k in pairs(t) do r[#r + 1] = k end return r end,
		getFS = function() return { file_list_open_ex = function() return { Size = function() return 0 end } end } end,
		FS = { FS_ListFiles = 1, FS_RootOnly = 2 },
		bit_or = function(a, b) return a + b end,
		RegisterScriptCallback = function(n, f) cb[n] = f end,
		SendScriptCallback = function(n, ...) if cb[n] then cb[n](...) end end,
		device = function() return { width = opt.w or 1920, height = opt.h or 1080 } end,
		time_global = function() return now end,
		GetARGB = function(a, r, g, b) return ((a * 256 + r) * 256 + g) * 256 + b end,
		zzz_player_injuries = not opt.no_bhs and bhs or false,
		zzz_player_injuries_mcm = { get_config = function(k) return bhs_mcm[k] end },
		vector2 = function() return { set = function(self, x, y) self.x, self.y = x, y return self end } end,
		Frect = function() return { set = function(self, a, b, c, d) self.x1, self.y1, self.x2, self.y2 = a, b, c, d return self end } end,
		modxml_z_dart_bhs = opt.dart and {} or false,
		ui_patches_mcm = { PLATE_MAX = 80, get = function(k) return settings[k] end },
	}
	-- one HUD static, remade by BHS now and then
	local G = { statics = {}, settings = settings, cb = cb, bhs = bhs, made = 0 }
	function G.static(name)
		local w = { color = 0, name = "uip_hh_plate_short", sets = 0 }
		function w:InitTexture(n) self.name = n self.sets = self.sets + 1 end
		function w:SetTextureColor(c) self.color = c end
		function w:GetTextureColor() return self.color end
		G.statics[name] = { wnd = function() return w end }
		return w
	end
	-- pictures the script makes itself: only what the screen would show is kept
	local function picture()
		local w = { shown = true, rect = { x1 = 100, y1 = 20, x2 = 178, y2 = 30 } }
		function w:InitTexture(n) self.name = n end
		function w:SetWndPos(v) self.x = v.x * 1.875 self.y = v.y * 1080 / 768 end
		function w:SetWndSize(v) self.w = v.x * 1.875 self.h = v.y * 1080 / 768 end
		function w:Show(b) self.shown = b end
		function w:SetTextureColor(c) self.alpha, self.rgb = math.floor(c / 2 ^ 24), c % 2 ^ 24 end
		function w:GetTextureRect() return self.rect end
		function w:SetTextureRect(r) self.rect = r end
		return w
	end
	shared.CScriptXmlInit = function()
		return {
			ParseFile = function(_, f) assert(f == "uip_health_hud.xml" or f == "ui_sidhud_component.xml", f) end,
			InitStatic = function(_, path, parent)
				assert(path == "picture")
				local w = picture()
				table.insert(parent.kids, w)
				return w
			end,
			InitProgressBar = function(_, path, parent)
				assert(path == "sidhud:rad_health:squares" and parent == G.row)
				G.squares = { made = (G.squares and G.squares.made or 0) + 1, SetProgressPos = function(self, v) self.pos = v end }
				return G.squares
			end,
		}
	end
	shared.get_hud = function()
		return {
			GetCustomStatic = function(_, n) return G.statics[n] end,
			AddCustomStatic = function(_, n)
				assert(n == "uip_hh_warn" and not G.statics[n])
				local w = { kids = {} }
				G.made = G.made + 1
				G.statics[n] = { wnd = function() return w end }
			end,
			RemoveCustomStatic = function(_, n) G.statics[n] = nil end,
		}
	end
	-- BHS makes its bars anew
	function G.bars()
		local name
		G.statics.bhs_health_leftleg_bar = { wnd = function()
			return { WindowName = function() return name or "" end, SetWindowName = function(_, n) name = n end }
		end }
	end
	-- what the warnings color: "head letter eb3c32 255" and so on
	function G.colored()
		local s, out = G.statics.uip_hh_warn, {}
		for _, w in ipairs(s and s:wnd().kids or {}) do
			if w.shown then
				local what = w.name:match("letter_(.*)") or string.format("%d %d %g", math.floor(w.x), math.floor(w.y), math.floor(w.w * 100 + 0.5) / 100)
				out[#out + 1] = string.format("%s %06x %d", what, w.rgb, w.alpha)
			end
		end
		table.sort(out)
		return table.concat(out, " | ")
	end
	if not opt.no_sidhud then
		local bar = { pos = 0, GetProgressPos = function(self) return self.pos end }
		local row = { shown = true, Show = function(self, b) self.shown = b end }
		shared.ui_sidhud_mcm = { HUD = { radhealthbar = bar, radhealthwindow = row }, get_setting = function() return opt.bar_off ~= true end }
		G.bar, G.row, G.sidhud = bar, row, shared.ui_sidhud_mcm
	else
		shared.ui_sidhud_mcm = false
	end
	shared.slaxml = T.load_script(DXML .. "slaxml", shared)
	env = T.load_script("modxml_uip_health_hud", shared)
	env.on_xml_read()
	local dxml = T.load_script(DXML .. "dxml_core", shared)
	function G.read(file, as)
		local f = assert(io.open(HUD .. file .. ".xml", "rb"))
		local text = f:read("*a")
		f:close()
		return dxml.COnXmlRead("ui\\" .. (as or file) .. ".xml", text), text
	end
	function G.start(restarted)
		if not restarted then G.read("ui_custom_msgs") end
		env.on_game_start()
		cb.actor_on_first_update()
	end
	function G.tick(ms) now = now + (ms or 100) cb.actor_on_update() end
	function G.at(t) now = t cb.actor_on_update() end
	function G.hit(limb, points) bhs.health[limb] = bhs.health[limb] - points bhs.hud_blink_timer[limb] = now end
	return G
end

local function attr(text, name, key)
	local tag = assert(text:match("<" .. name .. "%s[^>]*>"), name)
	return tonumber((tag:match("%s" .. key .. '="([^"]*)"')))
end

-- screen pixels of a node
local function rect(text, name, w, h)
	return attr(text, name, "x") * w / 1024, attr(text, name, "y") * h / 768, attr(text, name, "width") * w / 1024,
		attr(text, name, "height") * h / 768
end

local function near4(text, name, want, w, h, scale)
	local x, y, width, height = rect(text, name, w or 1920, h or 1080)
	for i, v in ipairs({ x, y, width, height }) do
		T.near(v, want[i] * (scale or 1), 0.05, name .. " " .. i)
		if not scale and i < 3 then T.eq(math.floor(v), want[i], name .. " whole pixel " .. i) end
	end
end

T.test("default interface, 1080 lines: every picture pixel is one screen pixel", function()
	local G = game()
	local msgs, bars, main = G.read("ui_custom_msgs"), G.read("ui_body_health"), G.read("maingame_16")
	near4(msgs, "body_health_system", { 0, 859, 200, 217 })
	near4(msgs, "bhs_health_bar", { 73, 922, 48, 109 })
	near4(msgs, "bhs_stamina_bar", { 43, 1050, 120, 14 })
	near4(msgs, "bhs_stamina_bar_bg", { 43, 1050, 120, 14 })
	near4(msgs, "bhs_health_torso_bar", { 123, 927, 39, 5 })
	near4(msgs, "bhs_health_leftleg_bar_green", { 29, 1003, 39, 5 })
	near4(main, "progress_bar_psy", { 43, 1036, 120, 14 })
	T.near(attr(bars, "bhs_health", "width") * 1.875, 48, 0.02)
	T.eq(attr(bars, "bhs_health", "max"), 100, "the picture is as high as the figure")
	T.ok(msgs:find("<uip_hh_warn", 1, true))
	T.ok(bars:find("uip_hh_limb_green", 1, true) and bars:find("uip_hh_body", 1, true) and bars:find("uip_hh_line", 1, true))
	T.ok(msgs:find("<auto_static", 1, true) and msgs:find("uip_hh_frame", 1, true))
end)

T.test("radiation row: places inside the window of the other mod", function()
	local G = game()
	G.read("ui_custom_msgs")
	local text = G.read("ui_sidhud_component")
	T.near(attr(text, "rad_health", "y") * 1080 / 768 + 700 * 1080 / 768, 859, 0.05)
	T.near(attr(text, "auto_static", "x") * 1.875, 28, 0.02)
	local value = text:match("<rad_health.-</rad_health>")
	near4(value, "value", { 44, 42, 118, 7 })
	near4(value, "squares", { 44, 42, 118, 7 })
	T.eq(attr(value, "value", "max"), 100)
	T.ok(text:find("bleeding_health", 1, true), "the rest of the file stays")
end)

T.test("other screens: same shape, not stretched", function()
	for _, s in ipairs({ { 1440, 1080 }, { 1728, 1080 }, { 2560, 1080 }, { 3840, 2160 }, { 1280, 720 } }) do
		local G = game({ w = s[1], h = s[2] })
		local msgs = G.read("ui_custom_msgs")
		for _, suffix in ipairs({ "", "_43", "_1610" }) do
			near4(msgs, "body_health_system" .. suffix, { 0, 859, 200, 217 }, s[1], s[2], s[2] / 1080)
			near4(msgs, "bhs_health_torso_bar" .. suffix, { 123, 927, 39, 5 }, s[1], s[2], s[2] / 1080)
		end
	end
end)

T.test("switched off, without BHS, with its text display or with Dynamic Aspect Ratio Tweaks nothing is changed", function()
	for _, opt in ipairs({ { on = false }, { no_bhs = true }, { text = true }, { dart = true } }) do
		local G = game(opt)
		G.start()
		for _, file in ipairs({ "ui_custom_msgs", "ui_body_health", "maingame_16", "ui_sidhud_component" }) do
			T.ok(not G.read(file):find("uip_hh", 1, true), file)
		end
		T.eq(G.cb.actor_on_update, nil)
	end
end)

T.test("a save loaded from the running game: the script engine restarts after ui_custom_msgs was read", function()
	local G = game()			-- the new script engine never sees ui_custom_msgs
	T.ok(G.read("ui_body_health"):find("uip_hh", 1, true))
	T.ok(G.read("ui_sidhud_component"):find("uip_hh", 1, true))
	G = game()
	G.start(true)
	T.ok(G.cb.actor_on_update, "row and plate work")
end)

T.test("a changed setting counts from the next load on, in the old and the new script engine", function()
	local G = game()
	G.start()
	G.settings.health_hud = false
	T.ok(G.read("ui_body_health"):find("uip_hh", 1, true), "not before")
	for _, file in ipairs({ "ui_custom_msgs", "maingame_16" }) do
		T.ok(not G.read(file):find("uip_hh", 1, true), file)
	end
end)

T.test("radiation row and plate follow the bar", function()
	local G = game()
	G.start()
	local w = G.static("body_health_system")
	G.tick()
	T.eq(G.row.shown, false)
	T.eq(w.name, "uip_hh_plate_short")
	T.eq(math.floor(w.color / 2 ^ 24), 77)
	G.bar.pos = 20
	G.tick()
	T.eq(G.row.shown, true)
	T.eq(w.name, "uip_hh_plate_tall")
	local sets = w.sets
	G.tick() G.tick()
	T.eq(w.sets, sets, "nothing to do")
	w = G.static("body_health_system")		-- BHS made a new one
	G.tick()
	T.eq(w.name, "uip_hh_plate_tall")
	T.eq(math.floor(w.color / 2 ^ 24), 77)
	G.statics = {}
	G.bar.pos = 1
	G.tick()
	T.eq(G.row.shown, false)
	w = G.static("body_health_system_43")
	G.tick()
	T.eq(w.name, "uip_hh_plate_short")
	T.eq(math.floor(w.color / 2 ^ 24), 77)
end)

T.test("settings apply at once; strength at both ends", function()
	local G = game()
	G.start()
	local w = G.static("body_health_system")
	G.bar.pos = 50
	for strength, alpha in pairs({ [0] = 0, [80] = 204 }) do
		G.settings.health_hud_plate = strength
		G.cb.on_option_change()
		G.tick()
		T.eq(math.floor(w.color / 2 ^ 24), alpha)
	end
	G.settings.health_hud_radiation = false
	G.cb.on_option_change()
	G.tick()
	T.eq(G.row.shown, false)
	T.eq(w.name, "uip_hh_plate_short")
end)

T.test("no radiation bar: its own setting is off, or its mod is missing", function()
	local G = game({ bar_off = true })
	G.start()
	G.bar.pos = 50
	G.tick()
	T.eq(G.row.shown, false)
	G = game({ no_sidhud = true })
	G.start()
	local w = G.static("body_health_system")
	G.tick()
	T.eq(w.name, "uip_hh_plate_short")
end)

T.test("radiation: whole squares only, at least one, our bar made once", function()
	local G = game()
	G.start()
	for pos, n in pairs({ [1.5] = 1, [20] = 3, [50] = 8, [95] = 15, [100] = 16 }) do
		G.bar.pos = pos
		G.tick()
		local px = G.squares.pos * 1.18
		T.near(px, n * 7.57 - 2, 0.01, pos .. " %")
	end
	T.eq(G.squares.made, 1)
	-- SidHUD switched off and on makes a second window; the game raises an error for == on two of them
	local sidhud, old = G.sidhud, G.sidhud.HUD
	local mt = { __eq = function() error("No such operator [__eq]") end }
	sidhud.HUD = setmetatable({ radhealthbar = old.radhealthbar, radhealthwindow = old.radhealthwindow }, mt)
	setmetatable(old, mt)
	G.tick()
	G.tick()
	T.eq(G.squares.made, 2)
end)

local function healthy(opt)
	local G = game(opt)
	G.start()
	G.static("body_health_system")
	G.bars()
	G.at(100000)
	T.eq(G.colored(), "") T.eq(G.made, 0, "nothing is made while healthy")
	return G
end

T.test("hit: letter and bar red for a second, the lost part lighter; two hits add up", function()
	local G = healthy()
	G.hit("rightarm", 2)
	G.tick(100)
	-- 3 of 5 left: 23.4 pixels, 15.6 lost
	T.eq(G.colored(), "123 106 23.4 eb3c32 255 | 146 106 15.6 ff8773 255 | rightarm eb3c32 255")
	G.hit("rightarm", 1)
	G.tick(100)
	T.ok(G.colored():find("138 106 23.4 ff8773", 1, true), G.colored())
	G.tick(600)
	T.ok(G.colored():find("rightarm eb3c32 99", 1, true), G.colored())
	G.tick(400)
	T.eq(G.colored(), "") T.eq(G.statics.uip_hh_warn, nil)
end)

T.test("head and torso: red pulse from 3 points on, yellow bar when only temporary healing is left", function()
	local G = healthy()
	G.bhs.health.head = 4
	G.at(100500) T.eq(G.colored(), "")
	G.bhs.health.head = 3
	G.at(102000)		-- a multiple of the pulse: dark
	T.eq(G.colored(), "29 68 10.64 eb3c32 0 | head eb3c32 0")
	G.at(102750) T.eq(G.colored(), "29 68 10.64 eb3c32 255 | head eb3c32 255")
	G.bhs.health.head, G.bhs.timedhp.head = 6, 6
	G.at(105750) T.eq(G.colored(), "29 68 21.27 f5be32 255")
	G.bhs.timedhp.head = 5
	G.at(105850) T.eq(G.colored(), "")
	G.bhs.health.torso, G.bhs.timedhp.torso = 0, 0
	G.at(108750) T.eq(G.colored(), "123 68 0 eb3c32 255 | torso eb3c32 255")
end)

T.test("penalties: red letter by BHS's own limits", function()
	local G = healthy()
	G.bhs.health.leftleg = 2
	G.tick() T.eq(G.colored(), "")
	G.bhs.health.leftleg = 1
	G.bhs.health.leftarm, G.bhs.health.rightarm = 2, 4
	G.tick() T.eq(G.colored(), "leftleg eb3c32 255")
	G.bhs.health.rightarm = 3
	G.tick() T.eq(G.colored(), "leftarm eb3c32 255 | leftleg eb3c32 255 | rightarm eb3c32 255")
	G = healthy({ old_penalties = true })
	G.bhs.health.leftleg, G.bhs.health.leftarm, G.bhs.health.rightarm = 1, 1, 0
	G.tick() T.eq(G.colored(), "rightarm eb3c32 255")
end)

T.test("BHS switches its HUD: ours is made again on top, letters only with the panel, nothing without bars", function()
	local G = healthy()
	G.bhs.health.leftleg, G.bhs.health.head = 0, 2
	G.at(102750) T.eq(G.made, 1)
	G.at(105750) T.eq(G.made, 1, "kept")
	G.bars()
	G.at(108750) T.eq(G.made, 2, "younger than the new bars")
	G.statics.body_health_system = nil
	G.at(111750) T.eq(G.colored(), "29 68 7.09 eb3c32 255")
	G.statics.bhs_health_leftleg_bar = nil
	G.at(114750) T.eq(G.statics.uip_hh_warn, nil)
	G.bars()
	G.at(117750) T.eq(G.colored(), "29 68 7.09 eb3c32 255")
	G.statics.uip_hh_warn = nil				-- the game cleared its statics
	G.at(120750) T.eq(G.colored(), "29 68 7.09 eb3c32 255")
end)

T.test("medicine preview: the bars belong to it; warnings off in MCM", function()
	local G = healthy()
	G.bhs.health.head = 2
	G.bhs.preview.health.head = 7
	G.at(102750) T.eq(G.colored(), "head eb3c32 255")
	G.bhs.preview.health.head = nil
	G.at(105750) T.eq(G.colored(), "29 68 7.09 eb3c32 255 | head eb3c32 255")
	G.settings.health_hud_warnings = false
	G.cb.on_option_change()
	G.at(108750) T.eq(G.statics.uip_hh_warn, nil)
end)

return T.run()
