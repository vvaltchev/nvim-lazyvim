--
-- LSP inlay hints -- the greyed-out labels the language server draws *inside*
-- the line, e.g. the parameter names at a call site:
--
--    memcpy(dest: buf, src: p, n: 32)
--
-- (nothing is actually in the file; it is virtual text). LazyVim turns these
-- on for every buffer whose server supports them -- see
-- lazy/LazyVim/lua/lazyvim/plugins/lsp/init.lua, `inlay_hints = { enabled =
-- true }`, applied from an LSP-attach hook. Occasionally useful, noisy the
-- rest of the time, so the default is flipped here to OFF.
--
-- They stay one keypress away, per buffer:
--
--    <leader>uh     toggle inlay hints in the current buffer
--
-- That is LazyVim's own binding (Snacks.toggle.inlay_hints, mapped in its
-- config/keymaps.lua) and is deliberately NOT re-implemented in this repo --
-- the standing rule is to use what LazyVim already provides rather than add a
-- custom binding for it. It keeps working with the option below set to false,
-- because the toggle calls vim.lsp.inlay_hint.enable(state, { bufnr = 0 })
-- directly; this option only decides the *starting* state. Being buffer-local
-- (bufnr = 0), switching hints on in one file leaves every other file alone.
--
return {
   "neovim/nvim-lspconfig",
   opts = {
      inlay_hints = { enabled = false },
   },
}
