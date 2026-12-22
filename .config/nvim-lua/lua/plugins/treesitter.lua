return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(ev)
          if not pcall(vim.treesitter.start, ev.buf) then return end
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufNewFile", "BufReadPre" },
    config = function()
      require("nvim-treesitter-textobjects").setup({ select = { lookahead = true } })
      local select = require("nvim-treesitter-textobjects.select").select_textobject
      for lhs, query in pairs({
        ao = "@assignment.outer",
        ai = "@assignment.inner",
        ah = "@assignment.lhs",
        al = "@assignment.rhs",
        af = "@function.outer",
        ["if"] = "@function.inner",
        ac = "@class.outer",
        ic = "@class.inner",
      }) do
        vim.keymap.set({ "x", "o" }, lhs, function() select(query, "textobjects") end, { desc = query })
      end
    end,
  },
  {
    "kevintraver/nvim-treesitter-textsubjects",
    branch = "nvim-treesitter-main-migration",
    event = { "BufNewFile", "BufReadPre" },
  },
  {
    "RRethy/nvim-treesitter-endwise",
    event = { "BufNewFile", "BufReadPre" },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufNewFile", "BufReadPre" },
    opts = {
      max_lines = 4
    }
  },
  {
    "Wansmer/treesj",
    event = { "BufNewFile", "BufReadPre" },
    opts = {
      use_default_keymaps = false,
    },
    keys = {
      { "J", "<Cmd>TSJToggle<CR>", desc = "Toggle TSJ" },
    },
  },
  {
    "andymass/vim-matchup",
    opts = {
      treesitter = {
        stopline = 500,
      }
    }
  }
}
