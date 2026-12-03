return {
  {
    "smart-splits-nvim/smart-splits.nvim",
    lazy = false,
    cond = profile() == "default",
    build = function(plugin)
      if vim.fn.executable("herdr") == 0 then return end
      vim.cmd("!herdr plugin link " .. plugin.dir .. " && herdr server reload-config")
    end,
    keys = function()
      local splits = require("smart-splits")
      return {
        -- { "<c-w><c-w>", splits.move_cursor_previous, desc = "Window: Focus Previous" },
        { "<a-h>",   splits.move_cursor_left,  desc = "Window: Focus Left",  mode = { "n", "x", "t" } },
        { "<a-j>",   splits.move_cursor_down,  desc = "Window: Focus Down",  mode = { "n", "x", "t" } },
        { "<a-k>",   splits.move_cursor_up,    desc = "Window: Focus Up",    mode = { "n", "x", "t" } },
        { "<a-l>",   splits.move_cursor_right, desc = "Window: Focus Right", mode = { "n", "x", "t" } },
        -- { "<c-a-h>", splits.resize_left,       desc = "Window: Resize Left",  mode = { "n", "x", "t" } },
        -- { "<c-a-j>", splits.resize_down,       desc = "Window: Resize Down",  mode = { "n", "x", "t" } },
        -- { "<c-a-k>", splits.resize_up,         desc = "Window: Resize Up",    mode = { "n", "x", "t" } },
        -- { "<c-a-l>", splits.resize_right,      desc = "Window: Resize Right", mode = { "n", "x", "t" } },
        { "<a-s-h>", splits.swap_buf_left,     desc = "Window: Swap Left",   mode = { "n", "x", "t" } },
        { "<a-s-j>", splits.swap_buf_down,     desc = "Window: Swap Down",   mode = { "n", "x", "t" } },
        { "<a-s-k>", splits.swap_buf_up,       desc = "Window: Swap Up",     mode = { "n", "x", "t" } },
        { "<a-s-l>", splits.swap_buf_right,    desc = "Window: Swap Right",  mode = { "n", "x", "t" } },
      }
    end,
    opts = {
      at_edge = "stop",
      cursor_follows_swapped_bufs = true,
    },
  },

  {
    "Tim4c/tuios-nvim-navigator",
    lazy = false,
    cond = profile() == "default",
    opts = {
      keymaps = {
        left = "<a-h>",
        down = "<a-j>",
        up = "<a-k>",
        right = "<a-l>",
      }
    },
    -- keys = {
    --   { "<a-h>" },
    --   { "<a-j>" },
    --   { "<a-k>" },
    --   { "<a-l>" },
    -- },
  },

  {
    "pogyomo/submode.nvim",
    lazy = false,
    cond = profile() == "default",
    config = function()
      local splits = require("smart-splits")
      require("submode").create("WinResize", {
        mode = "n",
        enter = "<c-w>r",
        leave = { "<esc>", "q", "<c-c>" },
        hook = {
          on_enter = function()
            vim.notify("Window Resize Mode")
          end,
        },
        default = function(register)
          register("h", splits.resize_left, { desc = "Window: Resize Left" })
          register("j", splits.resize_down, { desc = "Window: Resize Down" })
          register("k", splits.resize_up, { desc = "Window: Resize Up" })
          register("l", splits.resize_right, { desc = "Window: Resize Right" })
        end
      })
    end
  },

}
