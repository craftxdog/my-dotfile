local tools = {
  "actionlint",
  "clang-format",
  "clangd",
  "codelldb",
  "csharpier",
  "css-lsp",
  "emmet-language-server",
  "eslint-lsp",
  "gitleaks",
  "gofumpt",
  "goimports",
  "golangci-lint",
  "hadolint",
  "html-lsp",
  "netcoredbg",
  "omnisharp",
  "semgrep",
  "shellcheck",
  "tailwindcss-language-server",
  "yamlfmt",
}

-- macOS has a comparatively low per-process fs-event budget. These language
-- servers already watch their projects themselves; declining dynamic watcher
-- registration prevents Neovim from exhausting file descriptors in web repos.
local without_file_watchers = {
  workspace = {
    didChangeWatchedFiles = {
      dynamicRegistration = false,
    },
  },
}

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      -- nvim-dap-go can use the system `dlv`. Keep it out of Mason because
      -- Homebrew owns the Go toolchain on this host.
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return tool ~= "delve"
      end, opts.ensure_installed)
      for _, tool in ipairs(tools) do
        if not vim.tbl_contains(opts.ensure_installed, tool) then
          table.insert(opts.ensure_installed, tool)
        end
      end
    end,
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Homebrew supplies gopls because the Go proxy is unavailable on this
        -- host. Prevent Mason from repeatedly retrying that failed download.
        gopls = { mason = false },
        bashls = {},
        intelephense = {},
        neocmake = {},
        pyright = {},
        ruff = {
          on_attach = function(client)
            client.server_capabilities.hoverProvider = false
          end,
        },
        rust_analyzer = {},
        tombi = {},
        sqruff = {
          root_dir = function(bufnr, on_dir)
            local filename = vim.api.nvim_buf_get_name(bufnr)
            if filename == "" then
              return
            end
            local config = vim.fs.find(".sqruff", { path = vim.fs.dirname(filename), upward = true })[1]
            if config then
              on_dir(vim.fs.dirname(config))
            end
          end,
        },
        cssls = {
          capabilities = vim.deepcopy(without_file_watchers),
          settings = {
            css = { validate = true, lint = { unknownAtRules = "ignore" } },
            scss = { validate = true, lint = { unknownAtRules = "ignore" } },
            less = { validate = true, lint = { unknownAtRules = "ignore" } },
          },
        },
        html = {
          capabilities = vim.deepcopy(without_file_watchers),
          init_options = {
            provideFormatter = false,
            embeddedLanguages = { css = true, javascript = true },
          },
        },
        emmet_language_server = { capabilities = vim.deepcopy(without_file_watchers) },
        eslint = {
          mason = false,
          settings = {
            workingDirectories = { mode = "auto" },
            format = false,
          },
        },
        tailwindcss = { capabilities = vim.deepcopy(without_file_watchers) },
        yamlls = {
          settings = {
            yaml = {
              keyOrdering = false,
              schemas = {
                ["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
                ["https://json.schemastore.org/gitlab-ci.json"] = "/.gitlab-ci.yml",
                ["https://json.schemastore.org/azure-pipelines.json"] = "/azure-pipelines*.yml",
              },
            },
          },
        },
      },
    },
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang_format" },
        cpp = { "clang_format" },
        go = { "goimports", "gofumpt" },
        yaml = { "yamlfmt", stop_after_first = true },
        cs = { "csharpier" },
        python = { "ruff_format" },
      },
      formatters = {
        prettier = {
          prefer_local = "node_modules/.bin",
        },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        dockerfile = { "hadolint" },
        go = { "golangcilint" },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "cmake",
        "fish",
        "graphql",
        "http",
        "java",
        "php",
        "rust",
        "scss",
        "sql",
      },
    },
  },

  -- Only GitHub Actions workflow files are passed to actionlint. Running it on
  -- every YAML file produces false positives for Kubernetes and Compose files.
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("user_actionlint", { clear = true }),
        pattern = { "*/.github/workflows/*.yml", "*/.github/workflows/*.yaml" },
        callback = function(args)
          require("lint").try_lint("actionlint", { ignore_errors = true, bufnr = args.buf })
        end,
      })
    end,
  },
}
