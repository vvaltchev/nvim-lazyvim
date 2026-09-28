--
-- Symlinked as ~/.config/nvim/lua/plugins/vlad.lua. LazyVim auto-imports
-- every file in lua/plugins/, and each is expected to return one plugin spec
-- -- except this one, which instead points lazy.nvim at our own plugins/
-- directory (nvim-lazyvim/plugins/, i.e. the vlad.plugins module) the same
-- way LazyVim's own lua/config/lazy.lua points it at "plugins".
--
return { { import = "vlad.plugins" } }
