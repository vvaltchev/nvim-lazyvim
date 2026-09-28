--
-- Disable auto-closing of quotes/brackets/parens (mini.pairs, a LazyVim
-- default): typing an opening character like " ( [ { used to immediately
-- insert its matching closer too. Not wanted at all -- fully disabled,
-- not just remapped.
--
return {
   "nvim-mini/mini.pairs",
   enabled = false,
}
