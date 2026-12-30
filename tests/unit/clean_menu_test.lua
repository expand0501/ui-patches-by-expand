-- Clean Main Menu: only the disclaimer of the main menu layouts is moved, and a layout without it is left alone
local T = require("harness")

local function load()
	local handler
	local M = T.load_script("modxml_uip_clean_menu", { RegisterScriptCallback = function(_, f) handler = f end })
	M.on_xml_read()
	return handler
end

local function xml(found)
	local o = { set = {} }
	function o:query(q) T.eq(q, "static_disclaimer") return found and { "el" } or {} end
	function o:setElementAttr(el, a) self.set[#self.set + 1] = a.x end
	return o
end

T.test("every main menu layout", function()
	local handler = load()
	for _, name in ipairs({ [[ui\ui_mm_main.xml]], [[ui\ui_mm_main_16.xml]], [[ui\ui_mm_main_21.xml]] }) do
		local o = xml(true)
		handler(name, o)
		T.eq(o.set[1], -5000, name)
	end
end)

T.test("other files and a layout without the disclaimer are left alone", function()
	local handler = load()
	handler([[ui\ui_mm_opt.xml]], { })
	local o = xml(false)
	handler([[ui\ui_mm_main.xml]], o)
	T.eq(#o.set, 0)
end)

T.run()
