--
-- No Mason on the BSDs: every tool comes from the OS package manager instead.
--
-- Mason installs prebuilt binaries, and its registry has no BSD builds for
-- anything LazyVim asks it for here: stylua and shfmt (LazyVim's own
-- mason.nvim ensure_installed), lua-language-server and clangd (through
-- mason-lspconfig), and the tree-sitter CLI. Left enabled, every one of
-- those fails on every launch, and LazyVim then wires up no LSP at all for
-- the servers it expected Mason to provide.
--
-- Disabling both plugins is cleaner than patching each list: with
-- mason-lspconfig absent, LazyVim's lsp setup treats every server as
-- "not from Mason" and enables it straight from PATH; conform finds stylua
-- and shfmt on PATH the same way; and LazyVim's treesitter helper only falls
-- back to Mason when no `tree-sitter` executable is on PATH. So on FreeBSD:
--
--    pkg install tree-sitter-cli lua-language-server stylua shfmt llvm
--
-- (`llvm` is the meta-package for the default LLVM, which adds the
-- unversioned `clangd` name; a versioned llvmNN alone only installs
-- `clangdNN`.)
--
if jit.os ~= "BSD" then
   return {}
end

return {
   { "mason-org/mason.nvim", enabled = false },
   { "mason-org/mason-lspconfig.nvim", enabled = false },
}
