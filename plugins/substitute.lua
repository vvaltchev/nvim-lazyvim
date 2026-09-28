--
-- gbprod/substitute.nvim: replace text under a motion/line/eol/selection with
-- the contents of a register, instead of the usual delete-then-paste dance.
--
-- Split across two namespaces, not all under <leader> as first intended --
-- see the "operator-style bindings" comment below for why.
--
return {
   "gbprod/substitute.nvim",
   event = "VeryLazy",
   opts = {},
   --
   -- Keymaps are set directly here with vim.keymap.set, not through lazy.nvim's
   -- `keys` field: that field's lazy-load wrapper has its own problems with
   -- the operator-style bindings below, on top of the which-key issue.
   --
   config = function(_, opts)
      require("substitute").setup(opts)

      --
      -- Substitute highlights the replaced text using 3 highlight groups that
      -- don't exist by default in every colorscheme, which used to crash with
      -- "Invalid highlight id" the first time they were used. Link them to
      -- groups that always exist.
      --
      -- Redo this on every ColorScheme event: Omarchy's theme hot-reload runs
      -- `:highlight clear` before applying the new theme (see
      -- lua/plugins/omarchy-theme-hotreload.lua), which would otherwise drop
      -- these links again on the next theme switch.
      --
      local function link_highlights()
         vim.api.nvim_set_hl(0, "SubstituteSubject", { link = "IncSearch" })
         vim.api.nvim_set_hl(0, "SubstituteScope", { link = "Search" })
         vim.api.nvim_set_hl(0, "SubstituteRange", { link = "Search" })
      end

      link_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", {
         group = vim.api.nvim_create_augroup("vlad_substitute_hl", { clear = true }),
         callback = link_highlights,
      })

      local map = vim.keymap.set
      local substitute = require("substitute")
      local range = require("substitute.range")

      --
      -- Every binding lives under the "g" prefix -- none under <leader> and
      -- none on bare s/S/r/R, which flash.nvim owns (see the plugin's own
      -- README: "Substitute over range motion"). This mirrors the original
      -- init.vim scheme (bare s/ss/S/visual-s, <leader>s/<leader>ss for the
      -- range variants) one-for-one, just with "g" typed first throughout --
      -- gs/gss/gS/visual-gs instead of s/ss/S/visual-s, gR instead of the old
      -- range <leader>s (range.word stays on <leader>rw: no reason to move
      -- what already works).
      --
      -- Why "g" and not <leader>: operator()/visual() (and range.operator()/
      -- range.visual()) set 'operatorfunc' and feed "g@" (:h g@), which needs
      -- a motion typed *immediately afterwards* to complete. Wiring that
      -- under <leader> silently corrupts the buffer instead of substituting
      -- -- verified (not a lazy.nvim-`keys` artifact: still happens with a
      -- plain vim.keymap.set; not a <leader>s/<leader>ss prefix-ambiguity
      -- artifact: still happens fully isolated, on <leader>rs, with every
      -- sibling unmapped). Root cause: which-key's own <Space> trigger runs
      -- its own key-reading loop to resolve the <leader> sequence (see
      -- which-key/state.lua:M.execute, the nvim_feedkeys(keystr, "mit", ...)
      -- + the "flush pending keys to prevent a trigger loop" call right
      -- after), and that loop does not hand the very next keystroke on to the
      -- operator the way plain Neovim mapping dispatch does. A bare (non-
      -- leader) key never goes through which-key's <Space> trigger at all --
      -- verified this scheme works even with e.g. "gs" and "gss" both mapped
      -- (the exact kind of prefix ambiguity that broke <leader>s).
      --
      -- Not "gr"/"gR" for the range variants: gr is LazyVim's "go to
      -- references" LSP keymap -- set per-buffer only once a language server
      -- attaches, so it looks unclaimed here but would silently stop working
      -- the moment a real code buffer has an LSP active, exactly where this
      -- would be wanted most. gR is genuinely free.
      --
      map("n", "gs", substitute.operator, { desc = "Substitute" })
      map("x", "gs", substitute.visual, { desc = "Substitute Selection" })
      map("n", "gss", substitute.line, { desc = "Substitute Line" })
      map("n", "gS", substitute.eol, { desc = "Substitute to EOL" })
      map("n", "gR", range.operator, { desc = "Substitute Range" })
      map("x", "gR", range.visual, { desc = "Substitute Range" })
      map("n", "<leader>rw", range.word, { desc = "Substitute Range (word)" })
   end,
}
