--
-- snacks.nvim animations -- all off.
--
-- Two independent switches, both needed, because they cover different things
-- and LazyVim's own toggles can bring either back on its own:
--
--  1. `vim.g.snacks_animate = false` is the global one every snacks module
--     consults (via Snacks.animate.enabled): the indent-guide scope
--     animation, snacks.dim, scrolling, and anything else that animates.
--
--  2. `scroll = { enabled = false }` turns the smooth-scrolling module off
--     outright, rather than just leaving it un-animated. LazyVim enables it
--     by default (lazy/LazyVim/lua/lazyvim/plugins/ui.lua: `scroll =
--     { enabled = true }`), and with it on, every scroll -- including a
--     *jump*, e.g. G or <C-d> -- walks the screen there one step at a time
--     (200ms, or 50ms when repeated) instead of arriving at once. That
--     delays seeing where the jump landed, and each intermediate step is a
--     full screen repaint, so it visibly lags over ssh on a slow terminal.
--     Keeping the module off means <leader>ua (animations back on) does not
--     drag smooth scrolling back with it, and saves its autocmds/state
--     tracking entirely.
--
-- Both stay one keypress away when wanted:
--
--    <leader>ua     all snacks animations on/off
--    <leader>uS     smooth scrolling on/off
--
-- Those are LazyVim's own bindings (Snacks.toggle.animate / .scroll, mapped
-- in its config/keymaps.lua) and are deliberately NOT re-implemented here --
-- the standing rule is to use what LazyVim already provides. They keep
-- working with the settings below, which only decide the *starting* state:
-- the toggles write vim.g.snacks_animate and call Snacks.scroll.enable() /
-- .disable() directly. Note both are global, unlike <leader>uh (inlay
-- hints), which is per-buffer.
--
return {
   "folke/snacks.nvim",
   init = function()
      vim.g.snacks_animate = false
   end,
   opts = {
      scroll = { enabled = false },
   },
}
