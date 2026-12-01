return {
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      { "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Code diff" },
      { "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "File history" },
      { "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "Repository history" },
    },
    opts = {
      explorer = {
        width = 50,
        auto_open_on_cursor = true,
        view_mode = "tree",
        line_stats = { enabled = true },
      },
      diff = {
        compact = true,
        compact_context_lines = 8,
        compact_sync_folds = true,
      },
    },
  },
}
