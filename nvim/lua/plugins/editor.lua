return {
  {
    "folke/flash.nvim",
    enabled = false,
  },

  {
    "brenoprata10/nvim-highlight-colors",
    event = "BufReadPre",
    opts = {
      render = "background",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_hsl_without_function = true,
      enable_ansi = true,
      enable_var_usage = true,
      enable_tailwind = true,
    },
  },

  {
    "dinhhuy258/git.nvim",
    event = "BufReadPre",
    opts = {
      keymaps = {
        blame = "<leader>gb",
        browse = "<leader>go",
      },
    },
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-telescope/telescope-file-browser.nvim" },
    keys = {
      {
        ";f",
        function()
          require("telescope.builtin").find_files({ hidden = true })
        end,
        desc = "Find files",
      },
      {
        ";r",
        function()
          require("telescope.builtin").live_grep({ additional_args = { "--hidden" } })
        end,
        desc = "Live grep",
      },
      { "\\\\", "<cmd>Telescope buffers<cr>", desc = "Open buffers" },
      { ";t", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
      { ";;", "<cmd>Telescope resume<cr>", desc = "Resume picker" },
      { ";e", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
      { ";s", "<cmd>Telescope treesitter<cr>", desc = "Treesitter symbols" },
      { ";c", "<cmd>Telescope lsp_incoming_calls<cr>", desc = "Incoming calls" },
      {
        "sf",
        function()
          require("telescope").extensions.file_browser.file_browser({
            path = "%:p:h",
            cwd = vim.fn.expand("%:p:h"),
            respect_gitignore = false,
            hidden = true,
            grouped = true,
            previewer = false,
            initial_mode = "normal",
            layout_config = { height = 40 },
          })
        end,
        desc = "File browser for current buffer",
      },
    },
    opts = function(_, opts)
      local actions = require("telescope.actions")
      local file_browser = require("telescope").extensions.file_browser.actions
      opts.defaults = vim.tbl_deep_extend("force", opts.defaults or {}, {
        wrap_results = true,
        layout_strategy = "horizontal",
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
        winblend = 0,
      })
      opts.pickers = vim.tbl_deep_extend("force", opts.pickers or {}, {
        diagnostics = { theme = "ivy", initial_mode = "normal", layout_config = { preview_cutoff = 9999 } },
      })
      opts.extensions = vim.tbl_deep_extend("force", opts.extensions or {}, {
        file_browser = {
          theme = "dropdown",
          hijack_netrw = true,
          mappings = {
            n = {
              ["N"] = file_browser.create,
              ["h"] = file_browser.goto_parent_dir,
              ["/"] = function()
                vim.cmd("startinsert")
              end,
              ["<C-u>"] = function(prompt_bufnr)
                for _ = 1, 10 do
                  actions.move_selection_previous(prompt_bufnr)
                end
              end,
              ["<C-d>"] = function(prompt_bufnr)
                for _ = 1, 10 do
                  actions.move_selection_next(prompt_bufnr)
                end
              end,
            },
          },
        },
      })
    end,
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)
      pcall(telescope.load_extension, "fzf")
      telescope.load_extension("file_browser")
    end,
  },

  {
    "kazhala/close-buffers.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<leader>th",
        function()
          require("close_buffers").delete({ type = "hidden" })
        end,
        desc = "Close hidden buffers",
      },
      {
        "<leader>tu",
        function()
          require("close_buffers").delete({ type = "nameless" })
        end,
        desc = "Close nameless buffers",
      },
    },
  },

  {
    "saghen/blink.cmp",
    opts = {
      completion = { menu = { winblend = vim.o.pumblend } },
      signature = { window = { winblend = vim.o.pumblend } },
    },
  },
}
