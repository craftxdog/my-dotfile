return {
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    ft = { "html", "css", "javascript", "typescript", "javascriptreact", "typescriptreact", "markdown", "svg" },
    dependencies = { "folke/snacks.nvim" },
    keys = {
      { "<leader>lp", "<cmd>LivePreview start<cr>", desc = "Start live preview" },
      { "<leader>lP", "<cmd>LivePreview close<cr>", desc = "Close live preview" },
    },
    config = function()
      require("livepreview.config").set({
        address = "127.0.0.1",
        dynamic_root = false,
        picker = "telescope",
        sync_scroll = true,
      })
    end,
  },
}
