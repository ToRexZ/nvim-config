-- Follow whatever theme Omarchy currently has staged.
--
-- This was a symlink to ~/.local/state/omarchy/current/theme/neovim.lua, with a
-- relative target of ../../../../. That resolved to $HOME while the config lived
-- at ~/.config/nvim, but this repo is now a submodule of omarchy-dotfiles, and
-- the same relative target points four levels up from
-- <repo>/dotfiles/nvim/lua/plugins/ -- somewhere that does not exist. A symlink
-- cannot express "$HOME" without either hardcoding the user or hardcoding how
-- deep the checkout is, so resolve the path at runtime instead.
--
-- omarchy-theme-set rewrites what current/theme points at on every theme change,
-- so this still picks the new colorscheme up on the next nvim start.
local staged = vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")

if vim.uv.fs_stat(staged) then
	return dofile(staged)
end

-- Not an Omarchy machine. Fall through to LazyVim's default colorscheme rather
-- than erroring out of the whole plugin spec.
return {}
