# nvim-lazyvim

A small overlay on top of a **stock LazyVim** install. This file is for
whoever (agent or human) is *maintaining* it; the user-facing cheat sheet is
`nvim-lazyvim-doc.txt`.

**This repo is public. Keep personal details out of it**: names of specific
machines, home-directory paths, other (private) repos, employer- or
project-specific words (spell lists included), and decisions or delegations
that belong to one user rather than to the overlay. Those go in the user's own
private notes. This file carries only what is true of the overlay on any
machine.

**Where it is checked out: anywhere.** Commands below write `<clone>` for the
clone's absolute path. Nothing in the Lua code depends on it: every file is
reached through the `~/.config/nvim/lua/vlad` symlink.

**Installed and verified** on Omarchy (Arch-based, ships its own LazyVim
config), macOS, Ubuntu 22.04 and FreeBSD 15.1. macOS, Ubuntu and FreeBSD use
the plain-LazyVim procedure (five symlinks); only Omarchy uses the two
appended `require` lines, and only because its migrations prepend to those
files. FreeBSD (any BSD) runs without Mason — see `no-mason-bsd.lua` under
"Installed plugins".

## Repo layout

This directory **is** the Lua module `vlad` (it is symlinked as
`~/.config/nvim/lua/vlad`):

```
options.lua         -> module vlad.options   (loaded via config/options.lua)
keymaps.lua         -> module vlad.keymaps   (loaded via config/keymaps.lua)
plugins/*.lua       -> modules vlad.plugins.*
plugins-import.lua  Symlinked as ~/.config/nvim/lua/plugins/vlad.lua.
lazyvim-options.lua One-liner requiring vlad.options. Symlinked as
lazyvim-keymaps.lua ~/.config/nvim/lua/config/{options,keymaps}.lua on
                    plain LazyVim boxes ONLY -- never on Omarchy, which must
                    keep those as real files (its migrations prepend to them).
lazyvim.json        LazyVim's own extras list, symlinked into ~/.config/nvim
                    so the enabled extras are tracked here. Shared by all
                    boxes; LazyVim rewrites it in place through the symlink.
nvim-lazyvim-doc.txt
                    User-facing cheat sheet for the custom bindings added by
                    the overlay (not a dump of LazyVim's own huge default
                    keymap set). Keep in sync whenever a binding changes.
                    Inert here -- lazy.nvim only imports plugins/*.lua and
                    nothing require()s a .txt -- and reachable through the
                    ~/.config/nvim/lua/vlad symlink.
spell/              This repo's spelling word list, deliberately EMPTY. The
                    last entry of 'spellfile'; a machine-local list, when
                    present, takes precedence (see the `spellfile` entry under
                    "Settings ported").
CLAUDE.md, README.md, LICENSE
                    Also inert inside the module, for the same reason.
```

Style: Lua uses 3-space indent. Commit subjects are
`component: imperative description` (e.g. `options: disable format-on-save`).

---

## neovim

### Why an overlay and not a port of init.vim

Verified by diffing the `omarchy-nvim` package against the upstream LazyVim
starter: `init.lua`, `lua/config/lazy.lua`, `keymaps.lua`, `autocmds.lua` and
`plugins/example.lua` are **byte-identical to the stock starter**. Omarchy's
entire delta is theming and plumbing — `all-themes.lua`, the `theme.lua` symlink
into `~/.local/state/omarchy/current/theme/`, `omarchy-theme-hotreload.lua`,
`snacks-animated-scrolling-off.lua`, `disable-news-alert.lua`,
`remote_clipboard.lua`, `plugin/after/transparency.lua`, plus three lines in
`options.lua` (`relativenumber=false`, `autoformat=false`, remote clipboard) and
one extra (`editor.neo-tree`).

So the overlay targets **LazyVim**, not Omarchy — it would work on a plain
LazyVim box too. Hence the name `nvim-lazyvim`.

### Never symlink `~/.config/nvim` as a whole

Omarchy writes into that directory at runtime and on upgrade:
`lua/plugins/theme.lua` (symlink to live theme state), `plugin/after/transparency.lua`,
and migrations that `install` files and **prepend** lines to
`lua/config/options.lua`. `omarchy-refresh-config` can also replace shipped
files. The config source is the `omarchy-nvim` package under
`/usr/share/omarchy-nvim/config`.

### Keeping the custom footprint small (standing rule)

The user's explicit preference: "the smaller my custom configuration, the
better." Before adding *any* new keybinding to this overlay:

1. **Check LazyVim doesn't already do it.** Grep
   `~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/config/keymaps.lua` and the
   relevant `~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/*.lua` for
   the exact key, *and* verify live with `maparg()` in a real running
   instance — many defaults come from scattered plugin `keys` tables, not
   just the central keymaps file, so a text grep alone can miss one (or,
   worse, a plugin `keys` entry can look present in the source while actually
   being gated behind a LazyVim extra that isn't enabled here — verify with a
   real key press, not just a grep hit).
2. If it's already covered, don't add a custom binding for it — point the
   user at the existing LazyVim one instead.
3. If a custom binding turns out to duplicate one added *after the fact*
   (e.g. a LazyVim update starts covering something we already had a
   binding for), remove ours.

**Every custom keybinding change must update
`nvim-lazyvim-doc.txt` in the same commit.** That file is the
single source of truth for the user
to read — they've said plainly they don't want to go hunting through Lua
files they didn't write to remember a binding. `CLAUDE.md` is for whoever
(agent or human) is *maintaining* this repo; the `.txt` file is for the user
*using* it day to day. Keep both current, but don't confuse their audiences:
implementation reasoning (why a key landed where it did, what was ruled out)
belongs in `CLAUDE.md`; the `.txt` file states only what a key does, plainly.

### mapleader is Space, not `\`

Investigated directly (not assumed) after the user hit this as a real bug
report ("it doesn't work... I experienced the effects of undo"): pressing
`\` — `<leader>` in the old init.vim, and plain Vim's historical default —
does nothing here, because LazyVim sets `mapleader = " "` and `\` becomes
`maplocalleader` instead (a separate, barely-used mechanism). Since nothing
is bound to bare `\`, it's silently discarded, and the *next* key typed
fires as an ordinary unprefixed command -- reproduced exactly: edited a
line, pressed `\` then `u`, and the edit got undone (`u` = plain Vim undo).

The user asked what would break by switching `mapleader` to `\` to match old
muscle memory. Tested directly, not guessed: added `vim.g.mapleader = "\\"`
at the top of `options.lua` (loads via `config.options`, which
`lazyvim.config.init.lua`'s `M.load()` runs *before* `LazyVim.plugin.setup()`
— i.e. before lazy.nvim resolves any `<leader>` string in a `keys` table —
so the switch is picked up uniformly, not partially). Verified: 154 real
`<leader>`-based mappings ended up under `\`, zero remained under Space (no
split-brain), confirmed functionally with real keystrokes (`\d` + `iw`
actually deleted a word), which-key's own trigger moved to `\` cleanly.
**Decision: kept Space.** No technical reason not to switch — the reasons
against were: Space is the whole ecosystem's convention (every LazyVim
doc/video assumes it), it's ergonomically better (biggest key on the board,
reachable blind; `\` is a stretch), and any *future* `<leader>`-based plugin
with the same "waits for a motion" shape as `substitute.nvim`'s operator
functions would hit the identical which-key bug on whichever key `<leader>`
is — that risk doesn't go away by picking `\` instead of Space, it just
moves.

### Integration (per machine)

```bash
ln -s <clone> ~/.config/nvim/lua/vlad
echo 'require("vlad.options")' >> ~/.config/nvim/lua/config/options.lua
echo 'require("vlad.keymaps")' >> ~/.config/nvim/lua/config/keymaps.lua
ln -s <clone>/plugins-import.lua ~/.config/nvim/lua/plugins/vlad.lua
```

The repo directory *is* the Lua module `vlad`: `options.lua` → `vlad.options`,
and `plugins/foo.lua` → `vlad.plugins.foo`.

**Append, never prepend or symlink `config/options.lua`/`config/keymaps.lua`.**
LazyVim loads `lazyvim.config.options` before `config.options`, so being last
is what makes our values win; and Omarchy's migrations prepend, so a line at
the bottom survives them.

`lua/plugins/vlad.lua` is different: that whole file is a symlink, safe
because it's *ours* to begin with (Omarchy never writes a file by that name;
`lua/plugins/` is just LazyVim's user-spec import directory, scanning every
file in it). It contains one line, `return { { import = "vlad.plugins" } }`,
which is what makes LazyVim treat every file under `plugins/` as
its own plugin spec (`plugins/foo.lua` → `vlad.plugins.foo`).

**Enabling a LazyVim extra (e.g. `lang.clangd`) is a 4th manual step, not
something an overlay file can do on its own**: add its module name to
`~/.config/nvim/lazyvim.json`'s `"extras"` array (alongside whatever's
already there — Omarchy ships `"lazyvim.plugins.extras.editor.neo-tree"`).
Verified live (`require("lazy.core.config").spec.modules`, in registration
order) that a plain `{ import = "lazyvim.plugins.extras.X" }` nested inside
one of our own `plugins/*.lua` files lands *after* the
`"plugins"` tier (three levels deep: `plugins` → `vlad.plugins` → that
file) — triggering LazyVim's own import-order check/warning ("lazyvim.plugins
should be first, followed by any extras, then your own plugins"; disable
with `vim.g.lazyvim_check_order = false`, but that hides the symptom, not
the actual ordering problem). `lazyvim.json`-listed extras get folded into
`lazyvim.plugins`'s own resolution instead, landing correctly *before* the
`"plugins"` tier — confirmed directly: neo-tree/blink/snacks_picker (all
`lazyvim.json` entries) sit at indices 2-4, right after `lazyvim.plugins`
at index 1. A plugin's own `opts` (e.g. clangd's `cmd` override in
`lang-clangd.lua`) still merges correctly by plugin name regardless of
which import chain enabled the extra, so the overlay file only needs the
opts override, not the import.

### What the overlay contains

`options.lua` — only what differs from LazyVim: no format-on-save
(`vim.g.autoformat = false`; Omarchy sets it too, plain LazyVim does not),
4-space indent (see
per-project override below), no autoindent/smartindent/cindent +
`filetype indent off`, `textwidth`/`wrapmargin`/`colorcolumn` 80,
`formatoptions=croq`, `scroll=10`, `exrc`+`secure`. A single `FileType`
autocmd re-asserts indent, textwidth and formatoptions per buffer —
necessary because nvim's own ftplugins override them (`ftplugin/python.vim`
forces `shiftwidth=4`, `ftplugin/gitcommit.vim` forces `textwidth=72`). That
autocmd replaces what the pre-LazyVim config's `after/syntax/{python,gitcommit}.vim` used to do.

**Per-project indent width**: a project's own `.nvim.lua` can set
`vim.g.indent_width` (e.g. `= 3`) before opening any file in it, and every
buffer opened in that project gets that width instead of the global default
(4). Deliberately an unbranded global — no personal-name prefix — since
`.nvim.lua` lives in the *project's* repo, which other people work in too.
Verified this doesn't race the `FileType` autocmd's reassertion: `'exrc'`
sources `.nvim.lua` at actual nvim startup, before the first buffer's
`FileType` event, so by the time that autocmd (and its deferred pass, see
below) runs, `vim.g.indent_width` is already whatever the project set —
tested directly with a scratch copy, both the override (project → 3) and
the fallback (elsewhere → 4) confirmed with real files, not just reasoning
about timing. Re-verified on 2026-08-27 in a scratch replica: a buffer opened
inside a project whose `.nvim.lua` sets 3 came up 3/3/3, and one opened outside
any such project came up 4/4/4.

**Per-project clangd flags: `vim.g.clangd_query_driver`.** Same convention,
added 2026-08-25. A project carrying its own cross toolchain sets

```lua
vim.g.clangd_query_driver = vim.fn.getcwd() .. "/toolchain/**/bin/*-linux-*"
```

and `plugins/lang-clangd.lua` splices it into clangd's `--query-driver` flag,
falling back to the global `**/*-linux-gcc,**/*-linux-g++` when unset.
`'exrc'` only ever sources `.nvim.lua` from the cwd, never from a parent, so
`getcwd()` is by definition that file's own directory.

This exists because **the obvious way does not work under LazyVim**. A
project's `.nvim.lua` doing
`vim.lsp.config["clangd"] = { cmd = ..., ... }` + `vim.lsp.enable("clangd")`
— the old init.vim-era API — has that assignment **silently overridden**:
verified in a scratch replica carrying a distinctive marker flag, the attached
clangd came up with the overlay's global `cmd` and no trace of the project's.
Not platform-specific; every platform behaves the same. (A "verified all 10 flags"
note in the LSP section below was in fact recording this bug rather than
success — those were the global flags.)

Why, measured rather than reasoned: a probe spec logging `vim.g.<marker>` at
two points showed `'exrc'` runs **after** plugin specs are evaluated but
**before** any `opts = function(_, opts)` body. So the order is
*specs → exrc → LazyVim configures clangd*, and the last writer wins. Under
init.vim the project won because nothing ran after `'exrc'`. Reading the
global from inside an `opts` function puts our read in that last step, which
is the whole trick — a static `opts` table cannot do it.

**Worth knowing: this usually fixes nothing visible.** A cross toolchain
whose compilers are named `*-linux-gcc`/`*-linux-g++` is already matched by the
*global* fallback glob, so clangd was finding a driver either way. The
project-scoped glob is still worth setting: it is narrower (clangd *executes*
the drivers it finds in a compilation database, so a project-scoped allowlist
is mild hardening) and it survives a future rename of those binaries. Verified
both directions on 2026-08-27 — inside a project that sets the global, clangd's
`cmd` carries the project glob; outside one, the global fallback and
`shiftwidth=4` are unchanged.

Note that editing a project's `.nvim.lua` invalidates its `'exrc'` trust
entry — see "Re-trusting a `.nvim.lua` after it changes" below. It is a
routine chore, not a rare event.

`keymaps.lua` — `jk` → Esc, `<leader>d`/`<leader>x` blackhole delete (n+v),
`ws` trim trailing whitespace, `<leader>ld` detach clangd.

Deliberately **not** in the overlay: no colorscheme (Omarchy owns theming and
its `LazyReload` hook fights back), no `signcolumn` override (trying LazyVim's
`signcolumn=yes` + statuscolumn).

Two settings needed more than a one-shot assignment to actually stick — both
found by checking a *real* nvim UI session (tmux + `--listen`/`--remote-expr`),
not just `--headless`, since both bugs only showed up once LazyVim's async
startup (lazy-loaded plugins, statusline/winbar setup) had run:

- **`indentexpr`.** LazyVim's own treesitter setup is lazy-loaded on the same
  `FileType` event and typically runs its "install indentexpr" step *after*
  our autocmd (loader autocmds registered later run later). Its
  `LazyVim.set_default()` helper only backs off from a value it can tell was
  deliberately set, and an empty string looks indistinguishable from nvim's
  own untouched default — so it happily overwrites ours. Fixed by
  reasserting once more via `vim.schedule()`, i.e. on the next event-loop
  tick, once whatever plugin got lazy-loaded by that same `FileType` event
  has already run.
- **`scroll`.** Per `:help 'scroll'`, this window-local option is recalculated
  to half the window height *every time the window is resized* — including
  when a statusline/tabline is enabled. Setting it once at startup, before
  LazyVim's own statusline/winbar setup finishes resizing the window (~10–50ms
  after `UIEnter`, measured empirically), never survives. Fixed with three
  layers: an initial `opt.scroll`, a `UIEnter`/`VimResized`/`WinEnter`
  autocmd for anything that happens during normal use, and one `defer_fn`
  200ms after the first `UIEnter` to catch LazyVim's own late startup resize.
  (This was equally broken in the old `init.vim`'s `set scroll=10`, just less
  visible there — not a regression introduced by the port.)

### Re-trusting a `.nvim.lua` after it changes

`'exrc'`'s trust list (`~/.local/state/nvim/trust`) is keyed on a **content
hash**, so *any* change to a project's `.nvim.lua` invalidates it — including
a `git pull` that updates the file, not just a hand edit. The next nvim
started in that directory shows:

```
exrc: Found untrusted code. To enable it, choose (v)iew then run `:trust`:
/path/to/<project>/.nvim.lua
[i]gnore, (v)iew, (d)eny:
```

Until it is re-approved **the file simply does not run**: `vim.g.indent_width`
and `vim.g.clangd_query_driver` stay `nil`, so buffers come up at the global
4-space default with the global `--query-driver`. Nothing errors and nothing
is highlighted red — the same "looks fine, silently isn't" shape as the glibc
bug. If a project's indent suddenly looks wrong, check `:echo g:indent_width`
before suspecting the overlay.

Note the prompt has **no "allow" key** — it is `i`/`v`/`d` only. Pressing `a`
does nothing at all, which is an easy minute to lose.

**Interactive procedure**, from that prompt:

1. press **`v`** — opens the file in a preview split;
2. press **`Ctrl-w w`** — *not optional*. `v` opens the split but **leaves the
   cursor in the original window**, so a `:trust` typed now trusts whatever
   you were already editing instead of the `.nvim.lua`. That is exactly the
   TOCTOU hazard `:help :trust` warns about;
3. confirm you are actually in the right buffer — `:echo bufname('%')` should
   end in `.nvim.lua` — and read it;
4. run **`:trust`**, then **restart nvim**: `'exrc'` is sourced at startup, so
   approving it does not apply the settings to the session you approved it in.

**Non-interactive equivalent, and the one to prefer.** Same trust DB, same
result, cannot hit the focus trap, and no restart needed before it is useful:

```bash
cd ~ && nvim --headless /path/to/<project>/.nvim.lua -c 'trust' -c 'qa'
```

Starting from `~` rather than from inside the project is the point: `'exrc'`
only ever sources `.nvim.lua` from the cwd, so the file never executes and the
buffer being trusted is unambiguously the one named on the command line.

**Trust is per absolute path, not per content.** Byte-identical files at
different paths each need their own approval, so a repo checked out as N git
worktrees needs N of them. Worktrees parked on an older commit that predates
the file need nothing — verify with `git cat-file -e HEAD:.nvim.lua` rather
than assuming a missing file was deleted.

**Who does this.** Trusting is a security decision, so by default hand the
non-interactive command above to the user rather than running it. A user may
delegate it to the agent in their own instructions; even then, **read the file
first and say what is in it**, because the review is the whole point of the
gate. These files should contain nothing but `vim.g.*` assignments and
comments. Anything that actually executes — `io.*`, `os.*`, `vim.fn.system`,
`jobstart`, `require` of
project code — deserves a question rather than a rubber stamp.

### Keymap translation, old config → LazyVim

`<leader>` is now `<Space>`, not `\`.

| Old | Now |
|---|---|
| `<leader>ff`, `<leader>fb` | unchanged (snacks.picker) |
| `<leader>lg` live grep | `<leader>sg` or `<leader>/` |
| `<leader>ft` ctags outline | `<leader>ss` LSP symbols\* |
| `<leader>tt`/`<leader>tf` nvim-tree | `<leader>e` neo-tree |
| `<leader>1`/`<leader>2` number toggles | unchanged (`\1`/`\2`, literal — see "Settings ported" below), plus `<leader>ul`/`<leader>uL` |
| F5/F6/F7 sessions | persistence.nvim: `<leader>qs`, `<leader>ql`, `<leader>qd` |
| `<Space>` hlsearch toggle, `<Esc><Esc>` | `<Esc>` clears hlsearch |
| `gi`, `<leader>rn` | `gI`, `<leader>cr` (`gd gD gr K [d ]d` unchanged) |

`<leader>x` is kept as blackhole delete even though Trouble owns `<leader>x*`
(diagnostics/quickfix/todo lists). Consequence: it only fires after
`timeoutlen` (300ms). This was a deliberate choice, not an oversight.

\* `<leader>ss` is LSP symbols only if the `editor.snacks_picker` LazyVim extra
is enabled (it isn't here). Nothing of ours claims it: an earlier
version of this file said `substitute.lua` had taken it, which was never true
of the scheme that actually shipped — substitute.nvim's bindings are
`gs`/`gss`/`gS`/`gR` plus `<leader>rw`, none of them `<leader>ss` (corrected
2026-08-25 after re-reading the file).

### Installed plugins, and disabled LazyVim defaults

`plugins/`, imported via the `vlad.plugins` module (see
Integration below). User-facing cheat sheet:
`nvim-lazyvim-doc.txt`, next to the overlay it documents -- keep it in sync
with any binding change made here.

- **`lsp-inlay-hints.lua`** — flips LazyVim's `inlay_hints.enabled` to
  `false` (its default is `true`, applied from an LSP-attach hook in
  `lazyvim/plugins/lsp/init.lua`). User's request: the parameter-name labels
  clangd draws inside call sites are occasionally useful but usually in the
  way. **No custom keybinding was added** — LazyVim already maps
  `<leader>uh` to `Snacks.toggle.inlay_hints()`, which keeps working with the
  option off because it calls `vim.lsp.inlay_hint.enable(state, { bufnr = 0 })`
  directly; the option only decides the starting state. That toggle is
  buffer-local by construction (`bufnr = 0`), which is what the user wanted
  (asked and confirmed). Verified with real keystrokes on a real C file:
  `vim.lsp.inlay_hint.get()` returns 0 items at startup, **102** after
  `<leader>uh` (real label `v:` on line 81), 0 again after a second press,
  and a buffer opened afterwards still starts off. Also confirmed this spec
  coexists with `lang-clangd.lua`'s `opts` *function* for the same plugin —
  clangd still came up with the project-scoped `--query-driver`.

- **`no-autopairs.lua`** — disables `nvim-mini/mini.pairs` (LazyVim default:
  auto-inserts the matching closer when typing `"`/`(`/`[`/`{`) entirely, via
  the standard lazy.nvim pattern for turning off a plugin defined elsewhere
  (same `"source"` string, `enabled = false`) — not remapped, not
  reconfigured, fully off. Verified with real keystrokes: typing `(["`
  produces exactly `(["`, nothing auto-inserted.

- **`no-animations.lua`** — turns every snacks.nvim animation off, with two
  switches that do different jobs. `init` sets `vim.g.snacks_animate = false`,
  the global flag every snacks module consults through
  `Snacks.animate.enabled()` — indent-guide scope (`indent.lua:434`), dim
  (`dim.lua:67,100`) and scroll (`scroll.lua:64`). `opts.scroll.enabled =
  false` additionally turns the smooth-scrolling module off outright (LazyVim
  default: `scroll = { enabled = true }` in `lazyvim/plugins/ui.lua`), which
  animates *every* scroll, jumps included — 200ms, or 50ms when repeated.
  User's request: it delays seeing where a `G`/`<C-d>` jump landed, and each
  intermediate step is a full screen repaint, so it visibly lags over ssh on
  a slow terminal. Both switches are kept deliberately: the module-level one
  means `<leader>ua` (animations back on) does not drag smooth scrolling back
  with it, and it saves the module's autocmds and per-window state entirely.
  Omarchy makes the same call in its own `snacks-animated-scrolling-off.lua`,
  so this is the overlay catching up rather than a new opinion.
  **No custom keybinding was added** — LazyVim already maps `<leader>ua` to
  `Snacks.toggle.animate()` and `<leader>uS` to `Snacks.toggle.scroll()`
  (`config/keymaps.lua:157,159`), and both keep working with the settings
  below, which only decide the *starting* state: the toggles write
  `vim.g.snacks_animate` and call `Snacks.scroll.enable()`/`.disable()`
  directly. Both are global, unlike `<leader>uh` (inlay hints), which is
  per-buffer. Safe to use `init` here — checked that no LazyVim fragment
  defines one for `snacks.nvim` (its root spec, `lazyvim/plugins/init.lua:18`,
  has only `opts`/`config`), so nothing is being overridden.

  Verified in a real UI session (tmux + `--listen`), with a measured 3ms
  `--remote-expr` round trip and 2ms `capture-pane` so the harness can
  actually see a 200ms animation. At startup: `vim.g.snacks_animate` false,
  `Snacks.animate.enabled({})` and the `indent`/`dim`/`scroll`-named variants
  all false, `Snacks.scroll.enabled` false, `Snacks.config.indent.enabled`
  still true (the module stays on, it just does not animate). On a 5000-line
  file, `G` from line 1 reports `line("w0")` at its final value within 3ms;
  toggled on with a real `<leader>uS` *and* `<leader>ua`, the same `G` walks
  the window through 208 → 415 → … before settling. **The decisive test for
  the global flag**: with the scroll module switched back on by `<leader>uS`
  but `vim.g.snacks_animate` still false, `G` is instant — i.e. the global
  alone suppresses the animation of a module that is otherwise running. Real
  `<leader>ua` keypresses flip the flag in both directions. (An attempt to
  watch the indent scope guide grow on screen showed no change at 6–600ms
  sampling either way, so that consumer was verified by its
  `Snacks.animate.enabled` call, not visually.)

- **`no-mason-bsd.lua`** — on any BSD (`jit.os == "BSD"`), disables
  `mason.nvim` and `mason-lspconfig.nvim` outright; a no-op everywhere else.
  Mason's registry has no BSD builds of anything LazyVim asks it for —
  `stylua`/`shfmt` (its own `ensure_installed`), `lua-language-server` and
  `clangd` (via mason-lspconfig), the `tree-sitter` CLI — so left on, every
  launch fails each install and no LSP is enabled. Disabling the plugins
  beats patching each list: with mason-lspconfig absent, LazyVim's
  `lsp/init.lua` computes `use_mason = false` for every server and enables
  it from `$PATH`; conform finds the formatters on `$PATH`; and LazyVim's
  treesitter helper only reaches for Mason when no `tree-sitter` is on
  `$PATH`. The tools then come from the OS:
  `pkg install tree-sitter-cli lua-language-server stylua shfmt llvm` on
  FreeBSD. **`llvm`, not `llvmNN`**: only the meta-package adds the
  unversioned `clangd` name (a versioned one installs just `clangdNN`, which
  the clangd `cmd` would not find). Verified on FreeBSD 15.1 arm64 in a
  real UI session: `Installed 28/28 languages` with the packaged CLI,
  `lua_ls` and `clangd` (19.1.7, all 10 `cmd` flags) attaching from
  `/usr/local/bin`, clangd publishing diagnostics, conform reporting both
  formatters available, and nothing Mason-related in `:messages`.

- **`bookmarks.lua`** — MattesGroeger/vim-bookmarks. Default keymaps
  (`mm`/`mi`/`mn`/`mp`/`ma`/`mc`/`mx`), unchanged from the old config, none of
  which collide with anything LazyVim maps.

- **`substitute.lua`** — gbprod/substitute.nvim. Replace text under a
  motion/line/eol/selection with a register's contents. Every binding lives
  under a bare `g` prefix, not `<leader>` (tried first, and part-way
  reverted — see below for why) — mirroring the *original init.vim scheme*
  one-for-one, just with `g` typed first throughout:

  | Old (init.vim) | Now | Function |
  |---|---|---|
  | `s<motion>` | `gs<motion>` | `operator()` |
  | `ss` | `gss` | `line()` |
  | `S` | `gS` | `eol()` |
  | `x: s` | `x: gs` | `visual()` |
  | `<leader>s<m1><m2>` | `gR<m1><m2>` | `range.operator()` |
  | `x: <leader>s<m>` | `x: gR<m>` | `range.visual()` |
  | `<leader>ss<m>` | `<leader>rw<m>` (unchanged) | `range.word()` |

  Why `g` and not `<leader>`, verified empirically (not guessed):
  `operator()`/`visual()` (and their `range.*` counterparts) set
  `'operatorfunc'` and feed `g@` (`:h g@`), which needs a motion typed
  *immediately after* to complete. Wiring that under `<leader>` silently
  corrupts the buffer instead of substituting -- ruled out lazy.nvim's `keys`
  field (still breaks with a plain `vim.keymap.set`), ruled out the
  `<leader>s`/`<leader>ss` prefix ambiguity (still breaks fully isolated, with
  every sibling unmapped, on `<leader>rs` which has no ambiguous sibling at
  all), ruled out keystroke timing (still breaks sending the whole sequence
  as one fast batch). Root cause: which-key's own `<Space>` trigger (a real,
  buffer-local mapping -- check with `:lua =vim.fn.maparg(" ", "n", false,
  true)`) runs its own key-reading loop to resolve the `<leader>` sequence
  (`which-key/state.lua`: `M.execute`'s `nvim_feedkeys(keystr, "mit", ...)`,
  followed by `M.start`'s `nvim_feedkeys("", "x", false)` -- its own comment
  calls this "flush pending keys to prevent a trigger loop"), and that loop
  does not hand the very next keystroke on to the operator the way plain
  Neovim mapping dispatch does. A *bare* (non-leader) key never goes through
  which-key's `<Space>` trigger at all -- and this is not specific to `s`:
  `` ` ``/`'` (which-key's own marks triggers) break identically, verified.
  `g` is *also* a which-key trigger (it manages the popup for native
  `g`-prefixed commands), yet `gs`/`gss` coexisting works fine, verified --
  seemingly which-key's own dispatch only has this problem when there's
  enough ambiguity at that node for it to run its own multi-key read loop
  (`<leader>` has many more siblings/groups registered than a fresh `g`-key
  ever does); this is *not* fully understood, so don't assume any new
  `g`-prefixed addition is automatically safe -- verify it the same way.

  `gR` and not `gr` for the range variants: `gr` is LazyVim's "go to
  references" LSP keymap, set per-buffer only once a language server
  attaches -- looks unclaimed in a plain buffer, but would silently break the
  moment a real code buffer has an LSP active. `gR` is genuinely free.
  `gs` is technically vim's native "go to sleep N seconds" command (`:h
  gs`) — as obscure and safe to give up as `s`/`S` themselves were to
  flash.nvim.

  The `range.*` functions are a different feature from the base
  operator/visual/line/eol ones: they build and fill in a `:s/subject/.../`
  command line spanning a range picked by a *second* motion, rather than
  pasting a register -- see the plugin's own README ("Substitute over range
  motion") before assuming its interaction model matches the base operator.

### Settings ported since the first pass

- **`scrolloff`**: dropped, kept LazyVim's `4` (was `5`) — user's call, not
  worth the difference.
- **`spellfile`**: up to two word lists, in this order —
  1. **machine-local, optional**: `~/.config/nvim/spell/en.utf-8.add`, used
     only if that file exists (a plain file, or `~/.config/nvim/spell`
     symlinked to a spell directory kept in some other, e.g. private, repo);
  2. **this repo's** `spell/en.utf-8.add`, reached through the
     `~/.config/nvim/lua/vlad` symlink so no clone path is hardcoded. It is
     committed **empty on purpose**: a public repo is the wrong place for a
     personal word list, which tends to fill up with employer- and
     project-specific identifiers.

  `zg`/`zw` write to the **first** entry (`2zg` to the second), so on a machine
  with a local list nothing is ever added to this repo; without one, words
  land here and show up in `git status` before anything is published. Verified
  both cases live (2026-09-27), with the local list present and with it moved
  away.

  **Every `'spellfile'` entry is also a word source**: nvim loads each entry's
  compiled `<file>.spl` directly, whether or not it is on `'runtimepath'`.
  Verified in `nvim --clean` with two lists in unrelated directories: both
  recognised, `zg` appending to the first, and a nonexistent entry silently
  skipped. No `spell/` directory needs to be on the runtimepath.

  **Paths must be absolute** — a literal `~` breaks this option on *both*
  paths. Set from Lua, it is never expanded: loading fails (a custom word
  stays bad; reproduced in `nvim --clean`), and so does writing (`zg` fails
  with `E484: Can't open file ~/...`). `stdpath()` returns an absolute path,
  which is why `options.lua` builds the list from it. Reading the option back
  with `expand(&spellfile)` hides the problem entirely; it only shows with a
  genuinely custom word and a real `zg` keypress.

  History, since it explains the wrong turn: an earlier version set a
  hardcoded `"~/..."` path, and the load failure was misdiagnosed as "the
  `.spl` must be on the runtimepath" — so a `~/.config/nvim/spell` symlink
  was added to the integration steps, which *did* make the words load
  (through the runtimepath) while the real cause, the unexpanded `~`, went
  unnoticed until `zg` failed with `E484`. It had been "verified" with words
  the base dictionary already knows, which pass either way.
- **F5/F6/F7** session save/restore: aliased to LazyVim's persistence.nvim
  (already on `<leader>qs`/`<leader>qS`/`<leader>ql`/`<leader>qd`). One real
  semantic difference from the old setup, not just a keybinding-only change:
  persistence.nvim keeps exactly **one** session file per project directory
  (`persistence.save()` is always `mks! <one file computed from cwd>`), used
  both for its own auto-save-on-quit *and* for a manual save — the old setup
  had two independent files (`shutdown_session.vim`, auto-saved every quit;
  `manual_session.vim`, only touched by F5/F6). So F5-then-quit now makes
  those two states identical, where they used to be independent. Mapped as:
  `F5` → `persistence.save()`; `F6` → `persistence.load()` (this directory);
  `F7` → `persistence.load({ last = true })` (matches old F7's behavior most
  closely, since `shutdown_session.vim` was a single global file, not
  per-directory).
- **`showmode`**: dropped, kept LazyVim's `false` — confirmed redundant with
  lualine's mode-colored statusline, no reason to turn the plain-text
  indicator back on.
- **Absolute/relative line numbers**: `\1`/`\2` ported verbatim as the exact
  old explicit setters (`:set norelativenumber` / `:set relativenumber`),
  verified working with real keystrokes on the real config. Literal
  backslash, not `<leader>` — first tried as `<leader>1`/`<leader>2`
  aliases, then replaced with the exact old keys once it turned out `\` on
  its own isn't claimed by anything (`maplocalleader` doesn't itself claim
  bare `\`; it only matters as a placeholder *inside* other mappings' lhs
  strings). **Correction (2026-08-26): `\` IS a which-key trigger now** —
  `maparg("\\", "n", 0, 1)` reports a buffer-local mapping with
  `desc = "which-key-trigger"`, i.e. which-key registered it *because* these
  two mappings exist (the earlier claim that its triggers are only
  `<Space>`/`` ` ``/`'`/`g`/`z` no longer holds). Harmless for these:
  `\1`/`\2` are plain commands and were re-verified working with real
  keystrokes. It matters only for the operator-style shape that broke under
  `<leader>` (see substitute.nvim below) — so a *new* `\`-prefixed binding of
  that kind must be verified the same way, not assumed safe. LazyVim's own `<leader>uL` does the
  identical thing as a *toggle* instead — all three are kept, use whichever
  comes to mind. (`<leader>ul`, lowercase, is a different, broader toggle
  that hides/shows line numbers entirely — not what any of these do;
  flagged since mixing up the case is the most likely reason `<leader>uL`
  can look like it "isn't working".)
- **`wildmode`**: dropped, kept LazyVim's `longest:full,full` — confirmed a
  strict superset of the old `longest,list` (same longest-prefix completion,
  plus an actually-navigable wildmenu on top).
- **`listchars`**: LazyVim doesn't set `listchars` itself, only turns
  `list = true` on permanently, so what's active is nvim's own built-in
  default: `tab:> ,trail:-,nbsp:+` (verified live) — just tab arrows, a
  trailing dash, and non-breaking-space markers, quiet enough to leave on
  all the time. The old set, `eol:¬,tab:>·,trail:~,extends:>,precedes:<,
  space:␣`, marks the end of *every* line and puts a dot on *every* space —
  deliberately thorough, but too noisy to leave on permanently (confirmed:
  it was fully defined in the old init.vim but never actually turned on
  there — no `set list` anywhere in that file, not even a toggle key).
  Resolved with a toggle instead of picking one permanently, since the
  actual old workflow was "verbose, but only when needed": `<leader>uW`
  (`W` for Whitespace — checked LazyVim's full `<leader>u*` toggle list
  first, free and unclaimed) flips `listchars` between the two sets via
  `Snacks.toggle.option()`, matching how `<leader>uL`/`<leader>uD`/etc. are
  already written in this same file — verified both directions with real
  keystrokes. `list` itself stays permanently on either way; only the
  *value* toggles.
- **Trailing-whitespace highlighting**: ported verbatim as the original
  `match ExtraWhitespace /\s\+$/` + autocmds approach (not the one-line
  alternative of recoloring the shared `Whitespace` highlight group, which
  would also redden the `tab` glyph). Behind one boolean,
  `ENABLE_TRAILING_WHITESPACE_HL` in `options.lua`, for "simple to disable"
  — verified flipping it to `false` removes it entirely. One real bug found
  and fixed while porting, not present in a naive translation: the old
  version also cleared the match on `BufWinLeave`, and traced (via
  `getmatches()` at each step) that closing a split fires a *spurious*
  `BufWinLeave` for the window that *isn't* closing too (an internal
  Neovim window-layout bookkeeping quirk) — and since merely regaining
  window focus fires `WinEnter` but not `BufWinEnter`, nothing was left to
  reapply the match afterwards, so the highlight would vanish and never
  return. Fixed by reapplying on both `BufWinEnter` and `WinEnter` (the
  latter reliably fires whenever any window gains focus) and dropping the
  clear-on-leave step entirely, which provided no real benefit anyway.
  Verified fixed with the exact open→`:new`→`:close` sequence that exposed
  it, and separately with plain split-focus switching (`Ctrl-w w` back and
  forth), the more common daily case. Uses `vim.cmd([[match ...]])` (the
  actual `:match` command) rather than `matchadd()`: `:match` replaces
  whatever was in the same "slot" on each call — the semantics wanted here
  — where `matchadd()` would instead stack an independent second match.

  **Second bug, found only by actually testing LazyVim's own screens, not
  just plain files**: shipped the above without checking it against the
  dashboard, which the user then hit immediately ("breaks in many lazyvim
  screens, even the first one"). Captured the actual rendered ANSI colors
  (`tmux capture-pane -e`, grepping for `48;2;255;0;0`) and confirmed pure
  red streaked across the whole banner — the dashboard pads ~half its
  lines with trailing spaces to center the ASCII art, and the highlight,
  applied unconditionally to every window, lit all of them up. Fixed with
  a guard, `buftype == "" and not floating`, restricting it to real editing
  buffers (excludes `nofile` screens like the dashboard/neo-tree, and
  floating popups like which-key/snacks picker/LSP hover, some of which
  report `buftype=""` like a normal buffer despite not being one).

  That guard alone still wasn't enough for the dashboard specifically:
  traced with an instrumented copy of this file and found snacks.nvim
  shows its buffer *before* setting `buftype=nofile`, wrapped in
  `eventignore=all` — so at the `BufWinEnter`/`WinEnter` we get, `buftype`
  still looks like a normal buffer, and no event (not even `FileType`)
  fires once it's actually set, since `eventignore` suppresses it.
  Deferring the whole check by one tick via `vim.schedule()` — the same
  technique already used for the `indentexpr` race — runs it after that
  synchronous setup has finished, by which point `buftype` is correct.
  Verified clean on the dashboard (0 matches, 0 red pixels) and re-verified
  every previously-passing scenario still passes after this rewrite.

  **Third bug**, reported directly by the user right after the above two
  were fixed: nvim's own built-in `listchars` default (`tab:> ,trail:-,
  nbsp:+`, untouched by the `<leader>uW` toggle's "off"/quiet state at the
  time) marks trailing spaces with a literal `-` character — landing right
  on top of this highlight, so three trailing spaces rendered as `---`
  inside the red block instead of a clean block. Fixed by having
  `options.lua` set `listchars` explicitly at startup (`tab:> ,nbsp:+`,
  dropping `trail:-` specifically) instead of leaving it at nvim's raw
  default, and having the `<leader>uW` toggle's "off" state read that value
  back (`vim.o.listchars`) rather than duplicating the string — the verbose
  ("on") state's own `trail:~` is deliberately left alone, since showing a
  trail mark is the whole point of switching to that mode. Verified clean
  (plain trailing spaces, no dashes) and the toggle still working correctly
  in both directions.

### How LazyVim, lazy.nvim and "extras" actually fit together

Worth having straight before touching any of this, since the names collide:

- **lazy.nvim** (`folke/lazy.nvim`) is the plugin *manager* — vim-plug's
  replacement. Bootstrapped by a `git clone --branch=stable` at the top of
  the starter's `lua/config/lazy.lua`, and also listed in its own spec, so
  `:Lazy update` maintains it.
- **LazyVim** (`LazyVim/LazyVim`) is a *distro*: an ordinary plugin whose
  payload is ~100 plugin specs plus opinionated defaults, keymaps and
  options. `{ "LazyVim/LazyVim", import = "lazyvim.plugins" }` in that spec
  means "install this repo, *and* load every module under its
  `lua/lazyvim/plugins/` as further specs" — which is how one plugin pulls in
  a hundred. vim-plug has no equivalent: a `Plug` line clones a repo, and a
  plugin cannot contribute more `Plug` lines.
- Specs **merge by plugin name**, which is what lets `lang-clangd.lua`
  override just `opts.servers.clangd.cmd` without redefining the plugin.
  (Arrays replace wholesale rather than merging — see the clangd `cmd` note.)
- **Extras** are *not* separate plugins. They are 115 preconfigured modules
  shipping inside the LazyVim repo (`lua/lazyvim/plugins/extras/`, categories
  `ai coding dap editor formatting lang linting lsp test ui util`), inert
  until listed in `lazyvim.json`. Each is a spec bundle: it may install new
  plugins, reconfigure existing ones, or swap a default (e.g.
  `editor/telescope` puts telescope back in place of snacks.picker,
  `coding/nvim-cmp` swaps out blink.cmp). `lang.clangd` installs
  `clangd_extensions.nvim`, adds `cpp` to treesitter, configures clangd in
  nvim-lspconfig, and carries two `optional = true` hooks (nvim-cmp sorting,
  nvim-dap codelldb) that apply only if those plugins exist. `:LazyExtras`
  is the browser/toggle UI.

**Updating** therefore has three independent layers: `:Lazy update` updates
lazy.nvim, LazyVim and every plugin (the starter sets `version = false`, i.e.
latest commit, and `checker.enabled = true`, which *checks* but never
installs); `brew upgrade neovim` (or the distro equivalent) updates Neovim;
and the **starter template files are a one-time scaffold that nobody updates**
— its last upstream commit is 2024-12-11, and the files we care about are
exactly the ones we replace. That is why the docs say `rm -rf .git` after
cloning it.

### Setting up nvim-lazyvim on a plain LazyVim box (macOS, Ubuntu, Debian)

**Done and verified end to end on macOS on 2026-08-25** — the procedure below
is what was actually executed there, not a sketch. The overlay needed
**no changes at all** to work off Omarchy, exactly as designed (the one edit
made that day, the `spellfile` `expand()` fix, was a pre-existing bug that
affects Omarchy identically, not a portability change).

Neovim's paths are XDG-style on *every* platform including macOS
(`~/.config/nvim`, `~/.local/share/nvim`, `~/.local/state/nvim`) — it does not
follow the Application Support convention, so nothing here needs a Mac-only
path.

**Prerequisites** (checked with `command -v`; on macOS all come from
Homebrew + Xcode CLT): Neovim ≥ **0.11.2** built with LuaJIT (LazyVim's stated
minimum; verified with 0.12.4), git ≥ 2.19, a C compiler, `curl`, `tar`,
`unzip`, plus a Nerd Font configured in the terminal. `rg`/`fd` are used by the pickers; `lazygit` is optional
(`<leader>gg` only).

**On an old-glibc distro (Ubuntu 22.04 jammy), do this before trusting the
first launch.** Mason installs the `tree-sitter` CLI as a prebuilt binary that
needs **glibc 2.39**; jammy has **2.35**. LazyVim ships nvim-treesitter's
`main` branch, which compiles every parser with that CLI, so the install fails
silently — the tell is a burst of messages ending in `Installed 3/28
languages`, each carrying

    Error during "tree-sitter build": tree-sitter:
    /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.39' not found

and the damage is invisible day to day, because the parsers that still work
are the ones bundled inside the neovim binary. Fix:

```bash
brew install tree-sitter-cli          # 0.26.13 -- the exact version mason wanted
nvim -c 'Lazy load mason.nvim' -c 'MasonUninstall tree-sitter-cli'
```

Then confirm `:checkhealth nvim-treesitter` names brew's binary and the next
launch reports `Installed 28/28 languages`. **The full reasoning — why brew is
the right source, why mason's copy must be uninstalled rather than shadowed,
why `cargo install` fails too, and how to audit every other binary in one
command — is in "Old glibc: what breaks and how to tell" below.** Read it
before provisioning any other jammy-era box.

1. Install Neovim (`brew install neovim`; on Ubuntu check the version, since
   apt's is often older than the minimum above).
2. Install the starter, **keeping its `.git`** — deliberately different from
   LazyVim's own instructions:
   ```bash
   git clone https://github.com/LazyVim/starter ~/.config/nvim
   cd ~/.config/nvim && git remote rename origin upstream
   ```
   The local repo is *not* for pulling the template (see above: it never
   changes). It is there so that **`lazy-lock.json` is under version
   control**: after any `:Lazy update`, `git diff lazy-lock.json` shows
   exactly which plugin commits moved, and `git checkout lazy-lock.json` +
   `:Lazy restore` undoes it. On Omarchy the `omarchy-nvim` package provides
   that reference copy (`/usr/share/omarchy-nvim/config/lazy-lock.json`); on a
   plain box nothing else does. Renaming the remote to
   `upstream` means `git pull` cannot fire by accident, while
   `git fetch upstream && git diff upstream/main -- init.lua lua/config`
   still shows any template change. `~/.config/nvim` stays machine-local and
   is **not** added to either repo.
3. First launch. **Do not do this headless**: `nvim --headless "+Lazy! install"
   +qa` exits while mason is still installing asynchronously, and every
   in-flight package is killed ("Neovim is exiting while packages are still
   installing"). Launch a real `nvim`, let lazy.nvim finish, and check
   `:LazyHealth`. mason packages that got cut off can be finished with
   `:MasonInstall <pkg>` in a live session (the command only exists once
   mason is loaded — `:Lazy load mason.nvim` first).
4. Integration — **five symlinks, nothing hand-edited.** This differs from
   Omarchy, which appends two `require` lines instead (see "Integration"
   above): appending is mandatory *there* because Omarchy's migrations
   prepend into `config/options.lua`, so a symlink would redirect those
   writes into this repo. On a plain box nothing writes those files, and the
   starter's own versions are **comments only, no code**, so owning them
   outright loses nothing and keeps every file we author inside this repo:
   ```bash
   ln -s <clone>                        ~/.config/nvim/lua/vlad
   ln -s <clone>/lazyvim-options.lua    ~/.config/nvim/lua/config/options.lua
   ln -s <clone>/lazyvim-keymaps.lua    ~/.config/nvim/lua/config/keymaps.lua
   ln -s <clone>/plugins-import.lua     ~/.config/nvim/lua/plugins/vlad.lua
   ln -s <clone>/lazyvim.json           ~/.config/nvim/lazyvim.json
   ```
   (`lazyvim-options.lua` / `lazyvim-keymaps.lua` are one-line files in this
   repo that `require("vlad.options")` / `require("vlad.keymaps")`. Load order
   is unchanged: LazyVim still loads `lazyvim.config.options` first and
   `config.options` second, which is what makes ours win.)

   **Optional sixth step: a machine-local spell list.** Create
   `~/.config/nvim/spell/en.utf-8.add`, or symlink `~/.config/nvim/spell` to
   a spell directory kept elsewhere. When it exists, `zg` adds words there
   instead of to this repo — see the `spellfile` entry under "Settings
   ported".

   Everything else in `~/.config/nvim` stays stock and untouched: `init.lua`,
   `lua/config/lazy.lua`, `lua/config/autocmds.lua`, `lua/plugins/example.lua`
   (inert — it opens with `if true then return {} end`), `stylua.toml`,
   `.neoconf.json`. `lazy-lock.json` is generated and machine-local.
5. **`lazyvim.json` can safely be a symlink into this repo** — verified by
   reading LazyVim's writer (`lua/lazyvim/util/json.lua`, `M.save()`): it uses
   `io.open(path, "w")`, which truncates **in place** through the symlink, no
   unlink/rename, so the link survives every `:LazyExtras` toggle and the
   extras list lands here. Confirmed live by calling that exact save path and
   re-checking with `ls -l`. Two things to know:
   - the file also carries `version`, `install_version` and `news` (dismissed
     changelog hashes), so sharing it across machines shares that state too —
     harmless churn, but it is not purely "config";
   - it only works while every machine wants the *same* extras. If they ever
     diverge, `vim.g.lazyvim_json` (read at `lua/lazyvim/config/init.lua`:
     `path = vim.g.lazyvim_json or stdpath("config").."/lazyvim.json"`) can
     point each machine at its own file in this repo. That global must be set
     before `require("config.lazy")`, i.e. in `init.lua`, so it would mean
     owning that one-line file too. It is also the fallback if a future
     LazyVim ever switches to an atomic-rename write — which `git status` in
     `~/.config/nvim` would report immediately as a typechange.
6. Extras currently enabled: `lazyvim.plugins.extras.lang.clangd`
   and `lazyvim.plugins.extras.editor.neo-tree`. neo-tree is Omarchy's own
   default and is enabled everywhere deliberately, for parity, so `<leader>e`
   means the same thing everywhere (a stock starter would give the snacks
   explorer instead). See "Integration" above for why extras must go through
   `lazyvim.json` rather than a nested import.
7. The clone can live anywhere: nothing in the Lua code names its path (the
   spell list is reached through `~/.config/nvim/lua/vlad`, see "Settings
   ported").
8. **Colorscheme is a genuinely open decision off Omarchy** (no theme sync to
   defer to). The overlay adds none, so LazyVim's default (tokyonight)
   applies. The pre-LazyVim config's schemes (`OceanicNext`, `zephyr`,
   `edge`) stay unported. Ask the user per machine rather than assuming;
   don't decide it unilaterally.
9. vim-bookmarks, substitute.nvim and the clangd binary need nothing
   distro-specific — plain lazy.nvim specs and mason.

### Still to do on the neovim side

- **vim-easy-align** — skipped; the user doesn't rate it highly enough to
  bother porting.
- **vimade** — **not ported, still undecided** (explicitly not a "later"
  item to lose track of — the user is thinking it over). `snacks.dim` dims
  out-of-scope *lines*, not inactive *windows*; not a real equivalent, so
  there's a genuine decision here, not just unfinished work.

### LSP (clangd) — done

The `lang.clangd` extra is enabled via `~/.config/nvim/lazyvim.json`'s
`"extras"` array (see "Integration" above for why — a plain nested import
from an overlay file triggers LazyVim's own import-order check).
`plugins/lang-clangd.lua` supplies only an `nvim-lspconfig`
`opts.servers.clangd.cmd` override with the complete 10-flag list: the
extra's own 6 defaults (`--background-index --clang-tidy
--header-insertion=iwyu --completion-style=detailed
--function-arg-placeholders --fallback-style=llvm`) plus the old config's 4
the extra didn't have (`--cross-file-rename --all-scopes-completion
--tweaks=-DefineInline --query-driver=**/*-linux-gcc,**/*-linux-g++`).
**`--query-driver`'s glob is Linux-cross-toolchain-naming-specific** (carried
over verbatim from the old init.vim, itself presumably tuned for some
cross-compilation project's toolchain; a project needing a different one sets
`vim.g.clangd_query_driver` instead — see the per-project section above). On
macOS it will simply match nothing —
harmless, clangd just won't find a driver to query and falls back to its
default resource dir, not a crash — but it also does nothing useful there;
revisit with a real glob if doing equivalent cross-compilation work on a
Mac. `cmd` is a plain array, and lazy.nvim's opts merging replaces arrays
wholesale
rather than merging them element-by-element — the *entire* desired command
has to be spelled out, not just the 4 new flags, or the extra's own
defaults would be lost, not kept. The opts merge itself works correctly by
plugin name regardless of which import chain enabled the extra — verified
live: opened a real `.cpp` file in an actual project, not a throwaway test
file, and confirmed via `vim.lsp.get_clients()[1].config.cmd`
that all 10 flags were present and clangd attached, indexed, and answered
real requests (checked the LSP log).

Deliberately not ported: the old config's blanket
`vim.lsp.config["*"] = { root_markers = {...} }`. That applied to *every*
language server, not just clangd — LazyVim already manages root-marker
detection per-server (other language extras configure their own), and a
global override risked interfering with those for no benefit, since
clangd's own `root_markers` (via the extra) are already more thorough than
the old config's.

New plugin needed: `clangd_extensions.nvim` (inlay hints, AST view — part of
the extra). Installed with `require("lazy").install()`, **not** `.sync()` —
verified via a before/after `lazy-lock.json` diff that only this one plugin
was added, nothing else touched (the lesson from the earlier over-broad
`sync()` mistake, this time applied correctly from the start).

Muscle-memory differences from the old config (all pre-existing LazyVim
defaults, not something added here): `gi` → `gI` (capitalized),
`<leader>rn` → `<leader>cr`. Everything else (`gd`, `gD`, `gr`, `K`, `[d`,
`]d`, `<leader>ca`) matches exactly, and was already there unconditionally
(not clangd-extra-specific). New, with no old equivalent: `<leader>ch`
(switch between a source file and its header).

Two things surfaced in the actual clangd log worth knowing about, not bugs
introduced by this port:

- **Mason installed its own separate clangd** (`~/.local/share/nvim/mason/bin/clangd`,
  v22.1.6 at install time) that takes priority on `$PATH` inside nvim over
  the system one (`/usr/bin/clangd`, v22.1.8) — confirmed via `exepath("clangd")`
  inside nvim vs. plain shell. LazyVim's LSP setup manages servers through
  Mason by default; this is that default doing its job, not a mistake, but
  it does mean a second, older clangd copy now exists and is the one
  actually running. Undecided whether to keep it that way or pin to the
  system binary — flagged, not acted on. (This "two clangd binaries" tension
  is mostly an Arch/pacman thing, where a system package is the obvious
  alternative — on macOS, Apple's own Xcode Command Line Tools `clang`
  doesn't reliably ship `clangd` at all, so Mason's copy may end up being
  the *only* one, simplifying this away rather than needing the same
  decision.) **Checked on macOS on 2026-08-25: that guess was wrong.** The
  Xcode Command Line Tools do ship a `clangd`
  (`/usr/bin/clangd` → `/Library/Developer/CommandLineTools/usr/bin/clangd`,
  "Apple clangd version 21.0.0"), so the same two-binaries situation exists
  there. Mason's copy (22.1.6, i.e. the same version it installed on Omarchy)
  is the one that actually runs — confirmed via
  `vim.lsp.get_clients()[1].config.cmd[1]` resolving to
  `~/.local/share/nvim/mason/bin/clangd`. The overlay leaves this at
  LazyVim's default, so Mason's copy is what runs everywhere; pinning a
  system clangd instead would be a per-machine choice.
  **Except on Linux arm64, where Mason has no clangd at all.** Its package
  targets only `darwin_x64`, `darwin_arm64`, `linux_x64_gnu` and `win_x64`
  (read from `require("mason-registry").get_package("clangd").spec`), so the
  extra's ensure_installed fails on every launch ("[mason-lspconfig] failed
  to install clangd") and no clangd is enabled. `lang-clangd.lua` therefore
  sets `mason = false` for clangd when `jit.os == "Linux"` and
  `jit.arch == "arm64"`, and LazyVim then enables it straight from `$PATH`.
  That platform needs the distro's clangd installed (Arch: `clang`,
  Debian/Ubuntu: `clangd`). Verified on an aarch64 Arch box: empty
  notifier history, and clangd attaching from `/usr/bin/clangd` with all
  10 `cmd` flags. **On the BSDs there is no Mason at all** (see
  `no-mason-bsd.lua`), so clangd always comes from `$PATH` there. Every
  other platform is unchanged.
- **`--cross-file-rename`** is reported obsolete by clangd itself now
  (harmless — cross-file rename is default behavior in modern clangd, the
  flag is just a no-op). **`--function-arg-placeholders`** (LazyVim's own
  default flag, not one the user added) triggers a benign warning on this
  clangd version, which now wants an explicit boolean value instead of a
  bare flag — clangd falls back gracefully; not a functional break, just
  log noise inherited from LazyVim's own extra, unrelated to anything
  ported here.

Dropped for good, replaced by LazyVim: nvim-cmp stack (blink.cmp), telescope
(snacks.picker), nvim-tree (neo-tree), lightline (lualine), indent-blankline
(snacks.indent), nerdcommenter (native `gc`), mason/lspconfig wiring,

---

## Old glibc: what breaks, and how to tell

Ubuntu 22.04 (jammy) ships glibc **2.35**. Modern
developer tooling increasingly ships prebuilt Linux binaries built on Ubuntu
24.04 (**glibc 2.39**), and every layer that downloads a binary on your behalf
— Mason, npm postinstall scripts, `cargo` build dependencies, language-server
installers — can hand you one that cannot run here. This cost real time during
the 2026-08-27 port to Ubuntu 22.04. The lessons generalise well past
neovim, but every concrete case here was a neovim one.

**1. The failure is silent, and the surviving subset lies to you.** The
concrete case: mason's `tree-sitter` CLI needed GLIBC_2.39, so 25 of 28
treesitter parsers failed to build. Nothing crashed, nvim started clean, and
`.c` and `.lua` files highlighted perfectly — because *those* parsers ship
bundled inside the neovim binary and never touched the broken tool. Only
`.cpp`, bash, python, json, yaml and friends were dead, and only once you
opened one. That shape is typical: **assume the parts that still work are the
parts that never went near the tool**, and check specifically the ones that
did.

**2. Read the whole error.** `version 'GLIBC_2.39' not found` names one side
of the mismatch; `ldd --version` names the other. That is the entire
diagnosis, and it takes ten seconds.

**3. Audit the whole set at once — do not fix one binary at a time.** One
command answers "which of these can actually run here":

```bash
for b in ~/.local/share/nvim/mason/bin/*; do
   printf '%-22s %s\n' "$(basename "$b")" \
      "$(objdump -T "$(readlink -f "$b")" 2>/dev/null |
         grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)"
done
```

That turned an open-ended worry ("what else is quietly broken?") into a
one-line answer: `tree-sitter` was the only casualty — clangd needed just
GLIBC_2.18, `lua-language-server` and `shfmt` are static, `stylua` wanted
2.34. Without the sweep, the natural next move is to start second-guessing
clangd too, and waste an hour on a component that was never at fault.

**4. Homebrew is the escape hatch, because it brings its own glibc.**
linuxbrew installs **glibc 2.39** under `/home/linuxbrew/.linuxbrew/opt/glibc`
and points its binaries' ELF interpreter at it — which is *why* brew's neovim
and clangd run at all on a 2.35 system. So `brew install <thing>` is the most
reliable way to get a modern prebuilt tool onto an old box; look for a formula
before building anything. Mind the formula name: `tree-sitter` is the
*library* (no CLI binary at all), `tree-sitter-cli` is the program.

**5. Building from source is not automatically the safe fallback.**
`cargo install tree-sitter-cli` was tried first and failed **for the same
reason one layer down**: its `bindgen` build step dlopen()s `libclang`, picked
up Homebrew's, and that library needs GLIBC_2.38 when loaded by the *system*
loader. A source build only helps if its own build-time dependencies are
system-compatible too.

**6. Deleting the broken binary is part of the fix, not tidying up
afterwards.** A binary that exists but dies at exec still satisfies
`executable()` / `command -v`. LazyVim's `ensure_treesitter_cli()` tests
exactly `vim.fn.executable("tree-sitter") == 1`, so it kept "finding" mason's
corpse and ignoring the working brew copy until mason's was uninstalled.
PATH-order shadowing would not have helped either: `~/.local/share/nvim/
mason/bin` is *first* on nvim's `$PATH`.

**7. Match the version the tool asked for.** Mason wanted `tree-sitter-cli`
0.26.13 and brew had exactly 0.26.13, so parser ABI compatibility never had to
be reasoned about. When the versions cannot match, that becomes the next thing
to verify rather than assume.

---
