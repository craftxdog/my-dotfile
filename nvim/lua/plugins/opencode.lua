return {
  {
    "nickjvandyke/opencode.nvim",
    -- OpenCode CLI v2 uses the current upstream integration on main.
    dependencies = { "folke/snacks.nvim" },
    event = "VeryLazy",

    config = function()
      -- OpenCode v2 discovers its background service automatically.  The
      -- legacy `--port` form is no longer a valid CLI flag.
      local opencode_cmd = "opencode"

      local terminal_opts = {
        win = {
          position = "right",
          enter = false,
        },
      }

      ---@type opencode.Opts
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(opencode_cmd, terminal_opts)
          end,
        },
      }

      local opencode = require("opencode")

      vim.keymap.set({ "n", "x" }, "<leader>oa", function()
        opencode.ask("@this: ")
      end, {
        desc = "Ask OpenCode",
      })

      vim.keymap.set({ "n", "x" }, "<leader>os", function()
        opencode.select()
      end, {
        desc = "OpenCode Select",
      })

      vim.keymap.set({ "n", "x" }, "<leader>o+", function()
        opencode.prompt("@this ")
      end, {
        desc = "Add Context to OpenCode",
      })

      vim.keymap.set({ "n", "x" }, "<leader>oe", function()
        opencode.prompt("Explain @this and its context")
      end, {
        desc = "Explain with OpenCode",
      })

      vim.keymap.set("n", "<leader>on", function()
        opencode.command("session.new")
      end, {
        desc = "New OpenCode Session",
      })

      vim.keymap.set("n", "<leader>ot", function()
        require("snacks.terminal").toggle(opencode_cmd, terminal_opts)
      end, {
        desc = "Toggle OpenCode",
      })

      vim.keymap.set({ "n", "t" }, "<C-.>", function()
        require("snacks.terminal").toggle(opencode_cmd, terminal_opts)
      end, {
        desc = "Toggle OpenCode",
      })

      vim.keymap.set({ "n", "x" }, "go", function()
        return opencode.operator("@this")
      end, {
        desc = "Send range to OpenCode",
        expr = true,
      })

      vim.keymap.set("n", "goo", function()
        return opencode.operator("@this") .. "_"
      end, {
        desc = "Send line to OpenCode",
        expr = true,
      })

      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("opencode_show_terminal", { clear = true }),
        pattern = "OpencodeEvent:session.execution.started",
        callback = function()
          local terminal = require("snacks.terminal").get(opencode_cmd, { create = false })
          if terminal then
            terminal:show()
          end
        end,
      })
    end,
  },

  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.input = vim.tbl_deep_extend("force", opts.input or {}, { enabled = true })
      opts.picker = opts.picker or {}
      opts.picker.enabled = true
      opts.picker.win = opts.picker.win or {}
      opts.picker.win.input = opts.picker.win.input or {}
      opts.picker.win.input.keys = opts.picker.win.input.keys or {}
      opts.picker.win.input.keys["<a-o>"] = { "opencode_send", mode = { "n", "i" } }
      opts.picker.actions = opts.picker.actions or {}
      opts.picker.actions.opencode_send = function(picker)
        local items = vim.tbl_map(function(item)
          return item.file and require("opencode").format({ path = item.file, from = item.pos, to = item.end_pos })
            or item.text
        end, picker:selected({ fallback = true }))
        require("opencode").prompt(table.concat(items, ", ") .. " ")
      end
    end,
  },

  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      opts.sources.per_filetype = opts.sources.per_filetype or {}
      opts.sources.per_filetype.opencode_ask = { "lsp", "buffer" }
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.lsp = vim.tbl_deep_extend("force", opts.sources.providers.lsp or {}, { fallbacks = {} })
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.sections = opts.sections or {}
      opts.sections.lualine_z = opts.sections.lualine_z or {}
      table.insert(opts.sections.lualine_z, function()
        return require("opencode").statusline()
      end)
    end,
  },
}
