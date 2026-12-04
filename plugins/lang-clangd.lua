--
-- C/C++ support (clangd) cmd override, on top of LazyVim's own
-- lazyvim.plugins.extras.lang.clangd extra, which gets us -- for free --
-- everything the old init.vim's LSP block wrote by hand: mason install,
-- nvim-lspconfig wiring, cmp integration, the cpp treesitter parser,
-- clangd_extensions.nvim (inlay hints, AST view), and a `utf-16` offset
-- encoding fix for a known clangd/neovim position-mismatch bug the old
-- config never had.
--
-- The extra itself is enabled via ~/.config/nvim/lazyvim.json's "extras"
-- list (alongside Omarchy's own "editor.neo-tree"), *not* imported directly
-- from here -- verified live that importing it as a plain
-- `{ import = "lazyvim.plugins.extras.lang.clangd" }` nested inside this
-- file triggers LazyVim's own import-order check (`spec.modules` showed it
-- landing *after* the "plugins" tier, three levels deep: plugins ->
-- vlad.plugins -> this file), which requires: lazyvim.plugins, then any
-- extras, then your own plugins, in that order. lazyvim.json-listed extras
-- get folded into lazyvim.plugins' own resolution instead, so they're
-- already correctly ordered before "plugins" -- confirmed by checking
-- spec.modules directly: neo-tree/blink/snacks_picker (all lazyvim.json
-- entries) all land at indices 2-4, right after lazyvim.plugins at index 1.
-- So enabling *any* future extra needs the same treatment: add it to
-- lazyvim.json (a manual per-machine step, like the three symlinks/appends
-- under "Integration" above), not a nested import from an overlay file.
--
-- The extra's own default `cmd` already covers 4 of the old config's 8
-- flags (--background-index, --clang-tidy, --header-insertion=iwyu,
-- --completion-style=detailed) and adds 2 more of its own
-- (--function-arg-placeholders, --fallback-style=llvm). Only 4 flags are
-- genuinely missing, added below.
--
-- Deliberately not ported: the old config's blanket
-- `vim.lsp.config["*"] = { root_markers = { ".git", "compile_commands.json" } }`.
-- That applied to *every* language server, not just clangd -- LazyVim
-- already manages root-marker detection per-server itself (other language
-- extras configure their own), and a global override risked interfering
-- with those instead of just clangd, for no benefit once clangd has its
-- own (more thorough) root_markers via the extra.
--
--
-- The default --query-driver glob. clangd runs a matching compiler to learn
-- its system include paths and target triple, which is what makes a
-- cross-compiled project resolve headers correctly instead of falling
-- back to the host's. This default is deliberately broad -- any path ending in
-- -linux-gcc / -linux-g++ -- and a project can narrow it to its own toolchain
-- via vim.g.clangd_query_driver (see below).
--
local DEFAULT_QUERY_DRIVER = "**/*-linux-gcc,**/*-linux-g++"

return {
   {
      "neovim/nvim-lspconfig",
      --
      -- opts is a *function*, not a table, for one specific reason: it lets a
      -- project's own .nvim.lua influence clangd, which a table cannot.
      --
      -- A project file that does the obvious thing --
      --    vim.lsp.config["clangd"] = { cmd = {... --query-driver=... } }
      -- as a real project's .nvim.lua used to -- is *silently ignored* under
      -- LazyVim. Measured with a probe spec that logged a marker global at two
      -- points: at spec-evaluation time it was still nil ('exrc' had not run
      -- yet), and inside this opts function it was set. So the real order is
      --    specs evaluated  ->  'exrc' runs .nvim.lua  ->  LazyVim configures
      --    clangd through nvim-lspconfig
      -- and whatever LazyVim writes last wins. Under the old init.vim config
      -- the project won, because there nothing ran after 'exrc'.
      --
      -- Reading vim.g.clangd_query_driver *here* works precisely because this
      -- function runs in that last step. A project's .nvim.lua then only needs:
      --    vim.g.clangd_query_driver = vim.fn.getcwd() .. "/toolchain/**/bin/*-linux-*"
      -- ('exrc' only ever sources .nvim.lua from the cwd, never from a parent,
      -- so getcwd() is by definition the directory that file lives in.)
      -- Deliberately an unbranded global, same reasoning as vim.g.indent_width:
      -- .nvim.lua lives in the *project's* repo, which other people work in.
      --
      opts = function(_, opts)
         opts.servers = opts.servers or {}
         opts.servers.clangd = opts.servers.clangd or {}

         --
         -- `cmd` is a plain array and lazy.nvim's opts merging replaces arrays
         -- wholesale rather than appending, so the *whole* command has to be
         -- spelled out -- the extra's own 6 defaults plus the 4 this config
         -- adds -- not just the new flags. Everything else the extra sets for
         -- clangd (keys, root_markers, capabilities, init_options) is left
         -- untouched: only cmd is replaced.
         --
         opts.servers.clangd.cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
            -- The 4 flags the extra's own default cmd doesn't have:
            "--cross-file-rename",
            "--all-scopes-completion",
            "--tweaks=-DefineInline",
            "--query-driver=" .. (vim.g.clangd_query_driver or DEFAULT_QUERY_DRIVER),
         }

         --
         -- Mason's clangd package has no Linux arm64 build (its targets are
         -- darwin x64/arm64, linux_x64_gnu and win_x64 -- upstream clangd
         -- ships no aarch64 Linux release). Left to Mason, the extra's
         -- ensure_installed fails on every launch with "[mason-lspconfig]
         -- failed to install clangd" and no server is enabled at all.
         -- mason = false makes LazyVim enable clangd straight from PATH
         -- instead, so there install the distro's clang package (Arch:
         -- `clang`, Debian/Ubuntu: `clangd`). Every other platform keeps
         -- Mason's clangd, unchanged.
         --
         if jit.os == "Linux" and jit.arch == "arm64" then
            opts.servers.clangd.mason = false
         end

         return opts
      end,
   },
}
