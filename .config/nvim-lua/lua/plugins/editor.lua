return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      defaults = {},
      spec = {
        {
          mode = { "n", "v" },
          { "<Leader>l", group = "Lsp" },
        },
        {
          mode = { "n", "v" },
          { "<Leader>f", group = "file/find" },
        },
        {
          mode = { "n", "v" },
          { "<Leader>g", group = "Git" },
        },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = true })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    }
  },
  {
    "smoka7/hop.nvim",
    event = "VeryLazy",
    config = true,
    keys = {
      { "ff", "<CMD>HopWord<CR>",      desc = "HopWord" },
      { "fl", "<CMD>HopLineStart<CR>", desc = "HopLineStart" },
    }
  },
  {
    "rainbowhxch/accelerated-jk.nvim",
    event = "VeryLazy",
    keys = {
      -- with a count, move by real lines so it matches 'relativenumber'
      { "j", function() return vim.v.count == 0 and "<Plug>(accelerated_jk_gj)" or "j" end, expr = true, remap = true, desc = "Accelerated gj movement" },
      { "k", function() return vim.v.count == 0 and "<Plug>(accelerated_jk_gk)" or "k" end, expr = true, remap = true, desc = "Accelerated gk movement" },
    }
  },
  {
    "lewis6991/gitsigns.nvim",
    event = "BufRead",
    keys = {
      { "<Leader>gs", "<CMD>Gitsigns stage_hunk<CR>",          mode = { "n", "v" },         desc = "Stage Hunk" },
      { "<Leader>gr", "<CMD>Gitsigns reset_hunk<CR>",          mode = { "n", "v" },         desc = "Reset Hunk" },
      { "<Leader>gp", "<CMD>Gitsigns preview_hunk<CR>",        desc = "Preview Hunk" },
      { "<Leader>gi", "<CMD>Gitsigns preview_hunk_inline<CR>", desc = "Preview Hunk Inline" },
      { "<Leader>gb", "<CMD>Gitsigns blame<CR>",               desc = "Blame Buffer" },
      { "<Leader>gd", "<CMD>Gitsigns diffthis<CR>",            desc = "Diff This" },
      { "<Leader>gt", "<CMD>Gitsigns toggle_deleted<CR>",      desc = "Toggle Deleted" },
      { "<Leader>gw", "<CMD>Gitsigns toggle_word_diff<CR>",    desc = "Toggle Word Diff" },
    }
  },
  {
    "stevearc/oil.nvim",
    config = true,
    dependencies = { { "nvim-mini/mini.icons", opts = {} } },
    lazy = false,
    keys = {
      { "<Leader>fo", "<CMD>Oil<CR>", desc = "Oil" },
    }
  },
  {
    "benomahony/oil-git.nvim",
    lazy = false,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { { "nvim-tree/nvim-web-devicons", opts = {} } },
    lazy = false,
    opts = {
      sections = {
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "overseer", "encoding", "fileformat", "filetype" },
      }
    }
  },
  {
    "simeji/winresizer",
  },
  {
    "christoomey/vim-tmux-navigator",
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
      vim.g.tmux_navigator_preserve_zoom = 1
    end,
    keys = {
      { "<C-t>h", "<CMD>:TmuxNavigateLeft<CR>",  desc = "Move Left" },
      { "<C-t>j", "<CMD>:TmuxNavigateDown<CR>",  desc = "Move Down" },
      { "<C-t>k", "<CMD>:TmuxNavigateUp<CR>",    desc = "Move Up" },
      { "<C-t>l", "<CMD>:TmuxNavigateRight<CR>", desc = "Move Right" },
    }
  },
  {
    "gbprod/yanky.nvim",
    dependencies = { "folke/snacks.nvim" },
    opts = {},
    keys = {
      { "<Leader>fy", function() Snacks.picker.yanky() end, mode = { "n", "x" },                                desc = "Open Yank History" },
      { "y",          "<Plug>(YankyYank)",                  mode = { "n", "x" },                                desc = "Yank text" },
      { "p",          "<Plug>(YankyPutAfter)",              mode = { "n", "x" },                                desc = "Put yanked text after cursor" },
      { "P",          "<Plug>(YankyPutBefore)",             mode = { "n", "x" },                                desc = "Put yanked text before cursor" },
      { "<c-p>",      "<Plug>(YankyPreviousEntry)",         desc = "Select previous entry through yank history" },
      { "<c-n>",      "<Plug>(YankyNextEntry)",             desc = "Select next entry through yank history" },
    }
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.icons' },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      heading = {
        width = "block",
        left_pad = 0,
        right_pad = 4,
      },
      code = {
        width = "block"
      }
    },
  }
}
