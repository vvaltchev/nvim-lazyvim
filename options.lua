--
-- Options that differ from LazyVim's own defaults. Everything LazyVim already
-- gets right is deliberately not repeated here.
--
-- Loaded from ~/.config/nvim/lua/config/options.lua. LazyVim sources its own
-- options first and that file second, so these win.
--

local opt = vim.opt

--
-- Indentation width. A project's own .nvim.lua can override this by setting
-- vim.g.indent_width before opening any file in it -- deliberately a plain,
-- unbranded name: other people work in these projects too, and a personal
-- name in shared project config isn't appropriate. 'exrc' sources .nvim.lua
-- at startup, before the first buffer's FileType event, early enough for
-- the FileType autocmd below (which re-asserts this on every buffer,
-- including a deferred pass to outlast treesitter/LSP) to already see the
-- project's value every time it runs, no race. E.g. in a project that wants
-- 3 instead of the default 4:
--    vim.g.indent_width = 3
--
local DEFAULT_INDENT_WIDTH = 4
local function indent_width()
   return vim.g.indent_width or DEFAULT_INDENT_WIDTH
end

-- No automatic indenting of any kind.
opt.tabstop = indent_width()
opt.shiftwidth = indent_width()
opt.softtabstop = indent_width()
opt.expandtab = true       -- converts tabs to white space
opt.autoindent = false
opt.smartindent = false    -- LazyVim turns this on
opt.cindent = false
vim.cmd("filetype indent off")

--
-- No format-on-save. LazyVim defaults vim.g.autoformat to true, which runs
-- conform.nvim -- falling back to the LSP -- over the WHOLE buffer on every
-- write; with clangd's --fallback-style=llvm that rewrites any C/C++ file
-- lacking a .clang-format. Omarchy's own config/options.lua already sets this
-- to false, but plain LazyVim boxes (six-symlink setup) never did. Manual
-- formatting stays available: <leader>cf, and <leader>uf / <leader>uF toggle
-- autoformat back on (global / buffer).
--
vim.g.autoformat = false

-- 80 columns, with the border shown.
opt.textwidth = 80
opt.wrapmargin = 0
opt.colorcolumn = "80"

-- c: wrapping only for comments, r and o: auto-insert the comment leader,
-- q: handle the comment leader correctly when formatting.
opt.formatoptions = "croq"

--
-- 'listchars', minus nvim's own built-in "trail:-": verified live that
-- with it, each trailing space rendered as a literal "-" character *inside*
-- the ENABLE_TRAILING_WHITESPACE_HL red highlight below (three trailing
-- spaces showed as "---" on a red background) -- redundant clutter once
-- that highlight already flags the same thing. keymaps.lua's <leader>uW
-- toggle (verbose whitespace display) reads this value back as its "off"
-- state, rather than duplicating it.
--
opt.listchars = "tab:> ,nbsp:+"

--
-- Make page-up, page-down scroll by N lines.
--
-- 'scroll' is window-local and Neovim recalculates it to half the window
-- height every time a window is resized (:help 'scroll'), which includes
-- opening splits and the very first statusline/UI layout -- so setting it
-- once at startup never sticks. Reassert it on every resize instead.
--
-- Valid range is 1..window height, so a tiny window (a snacks.nvim picker
-- popup, a command-line window, ...) raises E49 on a flat "= 10" -- which,
-- thrown from inside a WinEnter autocmd, aborts whatever keys were still
-- pending. Clamp instead of failing.
--
local function set_scroll()
   local height = vim.api.nvim_win_get_height(0)
   vim.wo.scroll = math.max(1, math.min(10, height - 1))
end

opt.scroll = 10
vim.api.nvim_create_autocmd({ "UIEnter", "VimResized", "WinEnter" }, {
   group = vim.api.nvim_create_augroup("vlad_scroll", { clear = true }),
   callback = set_scroll,
})

-- On startup specifically, the statusline/winbar are still being set up by
-- LazyVim after UIEnter fires, which changes the window height a second time
-- (measured ~10-50ms after UIEnter) and re-triggers the half-height
-- recalculation above. Catch that with one delayed reassertion, once.
vim.api.nvim_create_autocmd("UIEnter", {
   group = vim.api.nvim_create_augroup("vlad_scroll_startup", { clear = true }),
   once = true,
   callback = function()
      vim.defer_fn(set_scroll, 200)
   end,
})

-- Per-directory .nvim.lua configs
opt.exrc = true            -- allow per-directory configs
opt.secure = true          -- sandbox unknown commands in local configs

--
-- Spelling word lists, for `zg`/`zw`. Up to two, and every entry of
-- 'spellfile' is both a write target and a word source: nvim loads each
-- entry's compiled <file>.spl directly, whether or not it is on 'runtimepath'
-- (verified in `nvim --clean`: two lists in unrelated directories, both
-- recognised; a nonexistent entry is silently skipped). `zg` writes to the
-- FIRST entry, `2zg` to the second.
--
--   1. Machine-local, optional: ~/.config/nvim/spell/en.utf-8.add. Used only
--      if it exists -- a plain file, or a symlinked spell/ directory kept in
--      some other (e.g. private) repo. When present it comes first, so `zg`
--      adds words there and never to this public repo.
--   2. This repo's own spell/en.utf-8.add, deliberately empty. Reached
--      through the ~/.config/nvim/lua/vlad symlink, so no hardcoded clone
--      path. It is the `zg` target only on a machine with no local list.
--
-- Absolute paths, not "~/...": 'spellfile' is NOT tilde-expanded on the write
-- path, so a literal "~" makes every `zg` fail with E484 (verified by pressing
-- zg for real; reading the option back with expand(&spellfile) hides this).
-- stdpath() already returns an absolute path.
--
do
   local config = vim.fn.stdpath("config")
   local lists = {}
   local local_list = config .. "/spell/en.utf-8.add"
   if vim.fn.filereadable(local_list) == 1 then
      table.insert(lists, local_list)
   end
   table.insert(lists, config .. "/lua/vlad/spell/en.utf-8.add")
   opt.spellfile = table.concat(lists, ",")
end

--
-- Filetype plugins set indentation and text width per buffer, and they run
-- after the options above: nvim's own ftplugin/python.vim forces shiftwidth=4,
-- ftplugin/gitcommit.vim forces textwidth=72, and treesitter/LSP may install an
-- indentexpr. Re-assert our settings on every buffer, so there is one place
-- deciding this instead of an after/ftplugin file per filetype.
--
local function apply_indent_settings(buf)
   local bo = vim.bo[buf]
   local width = indent_width()

   bo.tabstop = width
   bo.shiftwidth = width
   bo.softtabstop = width
   bo.expandtab = true
   bo.autoindent = false
   bo.smartindent = false
   bo.cindent = false
   bo.indentexpr = ""
   bo.indentkeys = ""
   bo.textwidth = 80
   bo.formatoptions = "croq"
end

vim.api.nvim_create_autocmd("FileType", {
   group = vim.api.nvim_create_augroup("vlad_indent", { clear = true }),
   callback = function(ev)
      apply_indent_settings(ev.buf)

      -- LazyVim's own treesitter setup is lazy-loaded on this same FileType
      -- event, and typically runs its "install indentexpr" step *after* this
      -- callback (loader autocmds registered later run later). Its
      -- LazyVim.set_default() helper only backs off from a value it can tell
      -- was deliberately set, and an empty indentexpr looks indistinguishable
      -- from nvim's own untouched default -- so it happily overwrites ours.
      -- Reassert once more on the next event-loop tick, once any lazy-loaded
      -- plugin triggered by this same FileType event has already run.
      vim.schedule(function()
         if vim.api.nvim_buf_is_valid(ev.buf) then
            apply_indent_settings(ev.buf)
         end
      end)
   end,
})

--
-- Highlight trailing whitespace in red -- a straight port of the old
-- init.vim setup: a window-local `:match` (not a syntax rule) on the
-- trailing-whitespace pattern, not the shared `Whitespace` highlight group
-- that listchars/<leader>uW use (see nvim-lazyvim-doc.txt) -- this
-- flags *only* trailing whitespace, nothing else, even when the verbose
-- listchars set is also toggled on (both can be active at once, same as in
-- the old config; not a conflict).
--
-- Set to false to turn this off entirely.
--
local ENABLE_TRAILING_WHITESPACE_HL = true

if ENABLE_TRAILING_WHITESPACE_HL then
   vim.api.nvim_set_hl(0, "ExtraWhitespace", { bg = "red" })

   -- Redo on every ColorScheme event: Omarchy's theme hot-reload runs
   -- `:highlight clear` before applying the new theme (see
   -- lua/plugins/omarchy-theme-hotreload.lua), which would otherwise drop
   -- this highlight again on the next theme switch (same reasoning as
   -- plugins/substitute.lua's own highlight-link autocmd).
   vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("vlad_extra_whitespace_hl", { clear = true }),
      callback = function()
         vim.api.nvim_set_hl(0, "ExtraWhitespace", { bg = "red" })
      end,
   })

   --
   -- `:match` is window-local and doesn't survive a buffer switch on its
   -- own, so it needs reapplying whenever a window's contents or focus
   -- changes. While actively typing (InsertEnter), relax the pattern to
   -- exclude whatever's right at the cursor, so trailing spaces mid-typed
   -- aren't flagged red until typing stops or insert mode is left
   -- (InsertLeave reverts to the strict pattern).
   --
   -- Using vim.cmd (the actual :match/:match-none commands) rather than
   -- matchadd()/matchdelete(): :match replaces (or clears, with "none")
   -- whatever was in this same "slot" on each call -- the semantics wanted
   -- here. matchadd() would instead stack a second, independent match on
   -- top, and clearmatches() would wipe any *other* plugin's own matchadd()
   -- highlights in that window too, not just this one.
   --
   -- Only in real editing buffers: LazyVim's own screens rely on trailing
   -- spaces for layout all over the place -- verified live that the
   -- snacks.nvim dashboard pads ~half its lines with them to center the
   -- ASCII art, and it turned solid red almost everywhere before this guard
   -- existed (caught by capturing the actual rendered ANSI colors:
   -- `48;2;255;0;0`, pure red, streaked across the banner). `buftype ~= ""`
   -- catches that (dashboard and neo-tree are both `buftype=nofile`);
   -- excluding floating windows additionally catches popups (which-key,
   -- snacks picker, LSP hover/signature help, notifications, ...), some of
   -- which report `buftype=""` like a normal buffer despite not being one.
   --
   -- The dashboard specifically needed one more fix: verified live (traced
   -- with an instrumented copy of this file) that snacks.nvim shows its
   -- buffer *before* setting buftype=nofile, wrapping that latter step in
   -- 'eventignore=all' -- so at the BufWinEnter/WinEnter we get, buftype
   -- still looks like a normal buffer, and no event (not even FileType)
   -- ever fires once it's actually set, since eventignore suppresses it.
   -- Deferring the whole check by one tick via vim.schedule() (the same
   -- technique already used above for the indentexpr race) runs it after
   -- that synchronous setup has finished, by which point buftype is
   -- correct. Captures win/buf explicitly and uses nvim_win_call, rather
   -- than trusting "current window" is still the same one a tick later.
   --
   -- The old init.vim version of this also cleared the match on
   -- BufWinLeave. Dropped: verified live that closing a split fires a
   -- *spurious* BufWinLeave for the *surviving* window too (an internal
   -- window-layout bookkeeping quirk, not a real "this window is going
   -- away"), and since merely regaining window focus fires WinEnter but not
   -- BufWinEnter, nothing was left to reapply the match afterwards -- the
   -- highlight would vanish and never come back. Reapplying on both
   -- BufWinEnter and WinEnter, with no explicit clearing, fixes that
   -- instead -- verified with the exact open/:new/:close sequence that
   -- exposed the bug, and separately with plain split-focus switching.
   --
   local ws_group = vim.api.nvim_create_augroup("vlad_extra_whitespace", { clear = true })

   local function is_real_buffer(win, buf)
      return vim.bo[buf].buftype == "" and vim.api.nvim_win_get_config(win).relative == ""
   end

   -- Some plugins (verified: snacks.nvim's dashboard) set buftype *after*
   -- showing the buffer in its window -- guarded by 'eventignore=all', so no
   -- autocmd (not even FileType) fires once it's actually set. Deferring one
   -- tick via vim.schedule() runs this after that synchronous setup has
   -- finished, the same technique already used above for the indentexpr
   -- race. Captures win/buf explicitly rather than trusting "current" is
   -- still the same window a tick later, and uses nvim_win_call to target
   -- that exact window regardless of what else is current by then.
   local function sync_match(win, buf, insert_mode)
      vim.schedule(function()
         if not (vim.api.nvim_win_is_valid(win) and vim.api.nvim_buf_is_valid(buf)) then
            return
         end
         vim.api.nvim_win_call(win, function()
            if not is_real_buffer(win, buf) then
               vim.cmd("match none")
            elseif insert_mode then
               vim.cmd([[match ExtraWhitespace /\s\+\%#\@<!$/]])
            else
               vim.cmd([[match ExtraWhitespace /\s\+$/]])
            end
         end)
      end)
   end

   vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "FileType" }, {
      group = ws_group,
      callback = function()
         sync_match(vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf(), false)
      end,
   })
   vim.api.nvim_create_autocmd("InsertEnter", {
      group = ws_group,
      callback = function()
         sync_match(vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf(), true)
      end,
   })
   vim.api.nvim_create_autocmd("InsertLeave", {
      group = ws_group,
      callback = function()
         sync_match(vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf(), false)
      end,
   })
end
