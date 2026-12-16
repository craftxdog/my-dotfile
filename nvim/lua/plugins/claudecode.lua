return {
  {
    "coder/claudecode.nvim",
    -- Load without waiting for a keymap, so a `claude` running in a tmux pane
    -- can find this editor with `/ide`.
    event = "VeryLazy",
  },
}
