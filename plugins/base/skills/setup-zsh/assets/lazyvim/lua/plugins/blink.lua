-- LazyVim maps Ctrl+Y in blink.cmp to "select and accept", a buffer-local Insert-mode map that
-- shadows the Windows-style Ctrl+Y redo from keymaps.lua. Enter still accepts a completion.
-- In the command line, Up/Down move through the completion menu while it is open and walk the
-- command history otherwise.
return {
  "saghen/blink.cmp",
  opts = {
    keymap = {
      ["<C-y>"] = false,
    },
    cmdline = {
      keymap = {
        ["<Up>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
      },
    },
  },
}
