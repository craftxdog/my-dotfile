return {
  {
    "coder/claudecode.nvim",
    -- Load without waiting for a keymap, so a `claude` running in a tmux pane
    -- can find this editor with `/ide`.
    event = "VeryLazy",
    opts = {
      -- Claude's fullscreen renderer leaves no scrollback in the buffer, so Vim
      -- motions have nothing to move over. Use the classic renderer here.
      env = { CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN = "1" },
      terminal = {
        -- "auto" opens a Ghostty pane when Neovim runs outside tmux.
        provider = "snacks",
        snacks_win_opts = {
          keys = {
            claude_normal = {
              "<C-q>",
              function()
                vim.cmd.stopinsert()
              end,
              mode = "t",
              desc = "Normal mode (scroll)",
            },
          },
        },
      },
    },
  },
}
