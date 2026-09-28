--
-- My keymaps, on top of LazyVim's. Note that <leader> is <Space> here, not the
-- "\" it used to be in my init.vim config.
--
-- Loaded from ~/.config/nvim/lua/config/keymaps.lua, on the VeryLazy event.
--

local map = vim.keymap.set

-- Leave insert and visual mode without reaching for Esc
map({ "i", "v" }, "jk", "<Esc>", { desc = "Escape" })

-- Delete without clobbering the unnamed register.
-- Note: <leader>x only fires after 'timeoutlen' (300ms in LazyVim), because
-- Trouble owns <leader>xx, <leader>xX, <leader>xL, <leader>xQ, <leader>xt and
-- <leader>xT, so Vim has to wait and see whether another key is coming.
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete (blackhole)" })
map({ "n", "v" }, "<leader>x", '"_x', { desc = "Delete char (blackhole)" })

--
-- Absolute / relative line numbers, exactly like the old init.vim setter
-- pair (not a toggle, unlike LazyVim's own <leader>uL/<leader>ul): the exact
-- literal keys \1 and \2, not <leader>1/<leader>2 -- "\" is not <leader>
-- here (that's Space), but it isn't bound to anything on its own either
-- (it's maplocalleader, which only matters as a placeholder inside *other*
-- mappings' lhs strings, e.g. "<localleader>x" -- it doesn't itself claim
-- bare "\"). which-key's own triggers are Space/`/'/g/z, not "\", so mapping
-- the literal two-key sequence directly sidesteps it entirely -- verified
-- with real keystrokes, both work with no delay/interference.
--
map("n", "\\1", "<cmd>set norelativenumber<cr>", { desc = "Absolute line numbers" })
map("n", "\\2", "<cmd>set relativenumber<cr>", { desc = "Relative line numbers" })

--
-- Toggle 'listchars' between a quiet default (tab arrows, nbsp marker --
-- quiet enough to leave on permanently, which is why LazyVim always turns
-- 'list' on) and the old init.vim's much more thorough set (marks every
-- space and every line ending too -- too noisy to leave on all the time,
-- which is why 'list' was never turned on by default there). 'list' itself
-- stays always on either way; this only swaps *what* shows while it is.
-- Uses LazyVim's own Snacks.toggle mechanism (global, a global variable
-- snacks.nvim provides -- no require() needed, matching how LazyVim's own
-- toggles in this same file are written), so it shows up consistently in
-- the <leader>u group like every other UI toggle.
--
-- The "off" state reads back whatever options.lua already set 'listchars'
-- to (see there for why it's not nvim's raw built-in default) instead of
-- duplicating that string here and risking the two drifting apart.
--
Snacks.toggle.option("listchars", {
   name = "Verbose Whitespace",
   global = true,
   off = vim.o.listchars, -- set once in options.lua, before this file loads
   on = "eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:␣", -- the old init.vim set
}):map("<leader>uW")

-- Trim the trailing whitespace on the current line
map("n", "ws", "<cmd>s/\\s\\+$//e<cr>", { silent = true, desc = "Trim trailing whitespace" })

--
-- F5/F6/F7 session save/restore, as aliases for LazyVim's persistence.nvim
-- (already bound to <leader>qs/<leader>qS/<leader>ql/<leader>qd).
--
-- One real difference from the old init.vim setup: persistence.nvim keeps
-- exactly one session file per project directory (see persistence.save():
-- always `mks! <one file computed from cwd>`), used *both* for its own
-- auto-save-on-quit and for a manual save -- unlike the old setup, which had
-- two independent files (~/.vim/shutdown_session.vim, auto-saved on every
-- quit; ~/.vim/manual_session.vim, only touched by F5/F6). So F5-then-quit
-- means the "auto-saved" and "manually saved" states end up identical here --
-- there is no separate manual slot to keep them apart. Practically:
--   F5 -- save now (persistence.save(), same as <leader>qs's target)
--   F6 -- restore *this directory's* session (whether it came from F5 or
--         the automatic save on last quit -- same file either way)
--   F7 -- restore whatever was open when I last quit, *regardless of which
--         directory that was in* (persistence.load({ last = true })) --
--         this one matches old F7's behavior most closely, since the old
--         shutdown_session.vim was a single global file, not per-directory.
--
map("n", "<F5>", function() require("persistence").save() end, { desc = "Save session" })
map("n", "<F6>", function() require("persistence").load() end, { desc = "Restore session (this directory)" })
map("n", "<F7>", function() require("persistence").load({ last = true }) end, { desc = "Restore last session (any directory)" })

-- Detach clangd from the current buffer, when it gets in the way
map("n", "<leader>ld", function()
   local bufnr = vim.api.nvim_get_current_buf()

   for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
      if client.name == "clangd" then
         vim.lsp.buf_detach_client(bufnr, client.id)
         vim.notify("LSP detached: " .. client.name)
      end
   end
end, { desc = "Detach LSP (clangd) from this buffer" })
