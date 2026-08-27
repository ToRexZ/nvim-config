-- Transparent background, applied to whatever colorscheme Omarchy has staged.
--
-- Omarchy stages a neovim.lua per theme and expects the editor to let the
-- terminal background through ("Leave the editor background transparent so the
-- terminal background shows through" -- default/themed/helix.toml.tpl). Which
-- colorscheme that theme names is not fixed: 15 themes ship a real plugin
-- (monokai-pro, tokyonight, gruvbox, kanagawa, ...) and the rest fall back to a
-- generated aether.nvim. So this cannot hardcode group names or per-plugin
-- options like monokai-pro's `transparent_background` -- it has to work against
-- any of them.
--
-- The rule is name-free: a colorscheme uses a background either as a *surface*
-- (the window itself) or to carry *state* (cursorline, search, selection).
-- Surfaces are discovered from the groups every colorscheme defines for them,
-- and any group painted in a surface colour is cleared. State backgrounds use
-- their own colours, so they survive untouched.

local M = {}

-- Groups that are the window surface by definition. Plugins conventionally name
-- theirs "<Plugin>Normal" / "<Plugin>NormalNC" / "<Plugin>NormalFloat"
-- (NeoTreeNormal, TelescopeNormal, LazyNormal, SnacksNormal...), so match on the
-- suffix rather than listing every plugin.
local SURFACE_EXACT = {
	Pmenu = true,
	TabLineFill = true,
	WinBar = true,
	WinBarNC = true,
}

local function is_surface_group(name)
	return SURFACE_EXACT[name]
		or name == "Normal"
		or name:match("Normal$")
		or name:match("NormalNC$")
		or name:match("NormalFloat$")
end

-- Backgrounds that mean something. Cleared only if a theme happens to paint them
-- in a surface colour, which would make them invisible rather than transparent.
local KEEP = {
	Cursor = true,
	lCursor = true,
	TermCursor = true,
	CursorLine = true,
	CursorColumn = true,
	Visual = true,
	VisualNOS = true,
	Search = true,
	IncSearch = true,
	CurSearch = true,
	Substitute = true,
	MatchParen = true,
}

function M.apply()
	local all = vim.api.nvim_get_hl(0, {})

	-- Pass 1: collect the colours this colorscheme uses as window surfaces.
	local surfaces = {}
	for name, def in pairs(all) do
		if def.bg and not def.link and is_surface_group(name) then
			surfaces[def.bg] = true
		end
	end
	if not next(surfaces) then
		return
	end

	-- Pass 2: anything painted in a surface colour becomes transparent.
	for name, def in pairs(all) do
		if def.bg and not def.link and surfaces[def.bg] and not KEEP[name] then
			def.bg = nil
			pcall(vim.api.nvim_set_hl, 0, name, def)
		end
	end
end

-- ColorScheme alone is not enough: a lazy-loaded plugin defines its own
-- highlight groups when it loads, which can be long after the colorscheme is
-- applied (neo-tree does exactly this, and loses the race on a slow start such
-- as inside the devcontainer). So also re-apply whenever lazy.nvim loads a
-- plugin. Debounced, because that fires once per plugin.
local pending = false
local function schedule_apply()
	if pending then
		return
	end
	pending = true
	vim.defer_fn(function()
		pending = false
		M.apply()
	end, 50)
end

-- The augroup is cleared on re-source because plugins/omarchy-theme-hotreload.lua
-- sources this file again after an Omarchy theme switch.
local group = vim.api.nvim_create_augroup("OmarchyTransparency", { clear = true })

-- Every colorscheme load, including an Omarchy theme switch at runtime.
vim.api.nvim_create_autocmd("ColorScheme", {
	group = group,
	callback = schedule_apply,
})

-- Every lazy.nvim plugin load, for groups defined after the colorscheme.
vim.api.nvim_create_autocmd("User", {
	group = group,
	pattern = "LazyLoad",
	callback = schedule_apply,
})

-- Startup is finished; catches anything loaded before the autocmds existed.
vim.api.nvim_create_autocmd("VimEnter", {
	group = group,
	callback = schedule_apply,
})

-- A colorscheme is already loaded by the time this file is sourced at startup.
M.apply()

return M
