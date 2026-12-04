-- Turn off inlay hints in insert mode
local hint_group = vim.api.nvim_create_augroup("InlayHintsSmartToggle", { clear = true })
local hints_were_enabled = false

vim.api.nvim_create_autocmd("InsertEnter", {
  group = hint_group,
  callback = function()
    hints_were_enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    -- dd(hints_were_enabled)
    if hints_were_enabled then
      vim.lsp.inlay_hint.enable(false, { bufnr = 0 })
    end
  end
})
vim.api.nvim_create_autocmd("InsertLeave", {
  group = hint_group,
  callback = function()
    -- dd(hints_were_enabled)
    if hints_were_enabled then
      vim.lsp.inlay_hint.enable(true, { bufnr = 0 })
    end
  end
})


vim.diagnostic.config({
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  -- jump = { float = true },
  signs = {
    text = { " ", " ", " ", "󰠠 " },
    numhl = {
      "DiagnosticSignError",
      "DiagnosticSignWarn",
      "DiagnosticSignInfo",
      "DiagnosticSignHint",
    },
  },
})

return {

  -- LSP/formatter/debugger binaries are declared (lazy) in
  -- ~/.config/mise/conf.d/neovim/mise.neovim.toml. miser puts them on PATH
  -- and enables the matching LSP servers; conform (below) does formatting.
  {
    "carldaws/miser.nvim",
    cond = profile() == "default",
    lazy = false,
    keys = {
      { "<leader>cm",  "<cmd>Miser status<cr>",                                  desc = "Miser",      mode = { "n", "x" } },
      { "<leader>k",   function() vim.lsp.buf.hover({ border = "rounded" }) end, desc = "LSP: Hover", mode = { "n", "x" }, },
      { "<leader>cil", "<cmd>checkhealth vim.lsp<cr>",                           desc = "Info: LSP",  mode = { "n", "x" }, },
    },
    opts = {
      -- Tools are lazy in mise: their shims install them on first use, so no
      -- `mise install` (of the whole global config) on every startup.
      auto_install = false,
      auto_format = false, -- conform.nvim handles formatting
      task_keymaps = { enabled = false }, -- <leader>m is MiniFiles
      -- mise tool name -> lspconfig server(s), for tools miser doesn't know
      registry = {
        -- lazydev provides the Neovim library; skip miser's own on_init
        ["lua-language-server"] = { config = { on_init = function() end } },
        marksman = { lsp = "marksman" },
        ty = { lsp = "ty" },
        taplo = { lsp = "taplo" },
        ["pipx:basedpyright"] = { lsp = "basedpyright" },
        ["npm:vscode-langservers-extracted"] = { lsp = { "jsonls", "cssls" } },
        ["npm:yaml-language-server"] = { lsp = "yamlls" },
        ["npm:gh-actions-language-server"] = { lsp = "gh_actions_ls" },
        ["npm:bash-language-server"] = { lsp = "bashls" },
        ["npm:fish-lsp"] = { lsp = "fish_lsp" },
        ["github:ribru17/ts_query_ls"] = { lsp = "ts_query_ls" },
        ["github:uros-5/jinja-lsp"] = { lsp = "jinja_lsp" },
        ["github:hyprland-community/hyprls"] = { lsp = "hyprls" },
        ["cargo:https://github.com/oxalica/nil"] = { lsp = "nil_ls" },
      },
    },
    config = function(plugin, opts)
      -- Bundled lspconfig on rtp now, so ftplugins can vim.lsp.enable()
      -- servers miser doesn't manage (mojo)
      vim.opt.rtp:prepend(plugin.dir .. "/deps/nvim-lspconfig")
      -- System-installed servers (no mise package), enabled with miser's
      -- batch. qmlls6 comes from qt6-declarative, matching system Qt modules.
      local system_lsps = { qmlls = "qmlls6" }
      -- setup() makes 4 blocking `mise` calls (~200ms); run it after the
      -- first draw. vim.lsp.enable() then attaches to already-open buffers.
      vim.schedule(function()
        -- After startup every vim.lsp.enable() re-fires FileType on all
        -- buffers; miser enables servers one by one, which can spawn
        -- duplicate clients (e.g. ruby_lsp's reuse_client). Batch them into
        -- a single enable() call.
        local enable, names = vim.lsp.enable, {}
        vim.lsp.enable = function(name, on)
          if on == false then return enable(name, on) end
          vim.list_extend(names, type(name) == "table" and name or { name })
        end
        local ok, err = pcall(require("miser").setup, opts)
        vim.lsp.enable = enable
        for name, bin in pairs(system_lsps) do
          if vim.fn.executable(bin) == 1 then table.insert(names, name) end
        end
        if #names > 0 then enable(names) end
        if not ok then error(err) end
      end)
    end,
  },

  {
    "chrisgrieser/nvim-origami",
    cond = profile() == "default",
    event = "VeryLazy",
    opts = {
      foldKeymaps = {
        scrollLeftOnCaret = true,
      }
    },
  },

  {
    "nvimtools/none-ls.nvim",
    cond = profile() == "default",
    cmd = { "NullLsInfo", "NullLsLog" },
    keys = {
      { "<leader>cin", "<cmd>NullLsInfo<cr>", desc = "Info: Null-Ls", mode = { "n", "x" } },
    },
    config = function(_, opts)
      local nls = require("null-ls")
      nls.setup({
        sources = {
          nls.builtins.hover.printenv,
          nls.builtins.diagnostics.fish,
        }
      })
    end,
  },

  {
    "rachartier/tiny-inline-diagnostic.nvim",
    cond = profile() == "default",
    event = "VeryLazy",
    opts = {
      options = {
        -- show_source = {
        --   enabled = true,
        --   if_many = true,
        -- },
        multilines = {
          enabled = true,
        },
        use_icons_from_diagnostic = true,
      },
    },
  },

  {
    "rachartier/tiny-code-action.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
    },
    cond = profile() == "default",
    event = "VeryLazy",
    keys = {
      { "g.", function() require("tiny-code-action").code_action() end, desc = "LSP: Code Action", mode = { "n", "x" }, },
    },
    opts = {
      backend = "delta",
      picker = {
        "snacks",
        opts = {
          layout = "code_action",
          focus = "list",
        },
      },
      -- backend = "difftastic",
      -- picker = {
      --   "buffer",
      --   opts = {
      --     hotkeys = true,
      --     hotkeys_mode = "text_based",
      --     auto_preview = true,
      --   }
      -- }
    },
  },

  {
    "saecki/live-rename.nvim",
    cond = profile() == "default",
    keys = {
      { "grn", function() require("live-rename").rename() end, desc = "LSP: Rename", mode = { "n", "x" } },
    },
    opts = { hl = { current = "IncSearch" } },
  },

  {
    "j-hui/fidget.nvim",
    cond = profile() == "default",
    event = "LspAttach",
    opts = {},
  },

  {
    "stevearc/conform.nvim",
    cond = profile() == "default",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>cic", "<cmd>ConformInfo<cr>",                     desc = "Info: Conform", mode = { "n", "x" } },
      { '<leader>cf',  function() require('conform').format() end, desc = "LSP: Format",   mode = { "n", "x" } },
    },
    opts = {
      format_on_save = {
        timeout_ms = 500,
      },
      default_format_opts = {
        lsp_format = "fallback",
        async = true,
      },
      formatters = {
        shfmt = {
          append_args = { "-i", "2", "-bn", "-ci", "-sr" },
        },
        mojo = {
          command = "mojo",
          args = { "format", "-" },
          stdin = true,
        },
        injected = {
          options = {
            ignore_errors = true,
          },
        },
      },
      formatters_by_ft = {
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        json = { "prettierd" },
        jsonc = { "prettierd" },
        yaml = { "prettierd" },
        nix = { "nixfmt" },
        xonsh = { "ruff" },
        fish = { "fish_indent" },
        markdown = { "prettierd" },
        rust = { "rustfmt" },
        mojo = { "mojo" },
        toml = { "taplo", "injected" },
      }
    },
    config = function(_, opts)
      require("conform").setup(opts)
      vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
    init = function()
      -- Automatically clear the conform log on startup
      vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup("ConformLogCleanup", { clear = true }),
        callback = function()
          local log_path = vim.fn.stdpath("state") .. "/conform.log"
          local f = io.open(log_path, "w")
          if f then
            f:write("")
            f:close()
          end
        end,
      })
    end
  },

  {
    "linux-cultist/venv-selector.nvim",
    cond = profile() == "default",
    ft = "python",
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", desc = "Select VirtualEnv", },
    },
    opts = { settings = { options = { notify_user_on_venv_activation = true } } },
  },

  {
    "folke/lazydev.nvim",
    cond = profile() == "default",
    ft = "lua",
    cmd = "LazyDev",
    keys = {
      { "<leader>cis", "<cmd>LazyDev lsp<cr>", desc = "Info: Attached LSP Config", mode = { "n", "x" } },
    },
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim",        words = { "Snacks" } },
      }
    },
  },

  {
    "jmbuhr/otter.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      vim.api.nvim_create_autocmd({ "FileType" }, {
        pattern = { "toml" },
        group = vim.api.nvim_create_augroup("EmbedToml", {}),
        callback = function()
          require("otter").activate()
        end,
      })
    end,
  },

}
