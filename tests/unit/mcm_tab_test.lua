-- MCM memory: what is typed in the search box reaches MCM as plain text, not as a Lua pattern
local T = require("harness")

T.test("typing a bracket does not break MCM's addon search", function()
	local seen
	local mcm = { Update = function() end, OnKeyboard = function() end, OnSearch = function() end,
		Register_Tree = function(self) seen = self.search_filter return ("mod (x) 100%"):find(self.search_filter or "") end }
	local now = 0
	local env = { ui_patches_mcm = { get = function() return true end }, zzz_mcm_last_tab_mcm = false,
		ui_mcm = { UI_MCM = mcm, options = {} }, game = { translate_string = function(id) return id end },
		time_continual = function() return now end }
	local M = T.load_script("uip_mcm_tab_mcm", env)
	M.on_mcm_load()
	for _, typed in ipairs({ "(", "[", "%", "(x)", "100%" }) do
		local window = setmetatable({ mod_search = { GetText = function() return typed end, SetText = function() end } }, { __index = mcm })
		window:Update()
		now = now + 1000
		window:Update()
		T.ok(seen, typed .. " reached the list")
		T.ok(("mod (x) 100% [y]"):find(seen), typed .. " is found as written")
	end
end)
return T.run()
