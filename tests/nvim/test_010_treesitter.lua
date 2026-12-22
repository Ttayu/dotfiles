-- Behavior: treesitter-based editing (selections, indent, endwise, matchup, treesj) works as expected.
-- Run: tests/nvim/sandbox.zsh --headless -c 'luafile tests/nvim/test_010_treesitter.lua'
-- Cases run through tests/nvim/lib.lua (one Nvim per case).

local py = { "class A:", "    def f(self, x):", "        y = x + 1", "        return y" }
local lua = { "if a then", "  b({ 1, 2 })", "end" }

local cases = {
  { "highlight python",           "py",  py,  { 1, 0 },  "",           "hl" },
  { "highlight lua",              "lua", lua, { 1, 0 },  "",           "hl" },
  { "af",                         "py",  py,  { 3, 8 },  "vaf",        "sel" },
  { "if",                         "py",  py,  { 3, 8 },  "vif",        "sel" },
  { "ac",                         "py",  py,  { 3, 8 },  "vac",        "sel" },
  { "ic",                         "py",  py,  { 3, 8 },  "vic",        "sel" },
  { "ao",                         "py",  py,  { 3, 8 },  "vao",        "sel" },
  { "ai",                         "py",  py,  { 3, 8 },  "vai",        "sel" },
  { "ah",                         "py",  py,  { 3, 8 },  "vah",        "sel" },
  { "al",                         "py",  py,  { 3, 8 },  "val",        "sel" },
  { "af looks ahead",             "py",  py,  { 1, 0 },  "vaf",        "sel" },
  { "textsubjects .",             "py",  py,  { 3, 12 }, "v.",         "sel" },
  { "textsubjects . .",           "py",  py,  { 3, 12 }, "v..",        "sel" },
  { "textsubjects . . ,",         "py",  py,  { 3, 12 }, "v..,",       "sel" },
  { "textsubjects ;",             "py",  py,  { 3, 12 }, "v;",         "sel" },
  { "textsubjects i;",            "py",  py,  { 3, 12 }, "vi;",        "sel" },
  { "an",                         "py",  py,  { 3, 12 }, "van",        "sel" },
  { "an an",                      "py",  py,  { 3, 12 }, "vanan",      "sel" },
  { "an an in",                   "py",  py,  { 3, 12 }, "vananin",    "sel" },
  { "]n",                         "py",  py,  { 3, 8 },  "van]n",      "sel" },
  { "indent after o",             "py",  py,  { 3, 0 },  "oz<Esc>",    "buf" },
  { "endwise",                    "lua", { "if a then" }, { 1, 0 }, { "A<CR>", "b<Esc>" }, "buf" },
  { "matchup %",                  "lua", lua, { 1, 0 },  "%",          "pos" },
  { "treesj J",                   "lua", lua, { 2, 4 },  "J",          "buf" },
}

local want = {
  ["highlight python"] = "keyword.type",
  ["highlight lua"] = "keyword.conditional",
  ["af"] = "def f(self, x):\\n        y = x + 1\\n        return y",
  ["if"] = "y = x + 1\\n        return y",
  ["ac"] = "class A:\\n    def f(self, x):\\n        y = x + 1\\n        return y",
  ["ic"] = "def f(self, x):\\n        y = x + 1\\n        return y",
  ["ao"] = "y = x + 1",
  ["ai"] = "y",
  ["ah"] = "y",
  ["al"] = "x + 1",
  ["af looks ahead"] = "def f(self, x):\\n        y = x + 1\\n        return y",
  ["textsubjects ."] = "    def f(self, x):\\n        y = x + 1\\n        return y",
  ["textsubjects . ."] = "class A:\\n    def f(self, x):\\n        y = x + 1\\n        return y",
  ["textsubjects . . ,"] = "    def f(self, x):\\n        y = x + 1\\n        return y",
  ["textsubjects ;"] = "    def f(self, x):\\n        y = x + 1\\n        return y",
  ["textsubjects i;"] = "        y = x + 1\\n        return y",
  ["an"] = "x + 1",
  ["an an"] = "y = x + 1",
  ["an an in"] = "x + 1",
  ["]n"] = "return y",
  ["indent after o"] = "class A:\\n    def f(self, x):\\n        y = x + 1\\n        z\\n        return y",
  ["endwise"] = "if a then\\n  b\\nend",
  ["matchup %"] = "3:2",
  ["treesj J"] = "if a then\\n  b({\\n    1,\\n    2,\\n  })\\nend",
}

local lib = dofile(vim.fs.joinpath(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)), "lib.lua"))
lib.run(cases, want, {
  -- parsers are installed by hand; lua ships with Nvim
  prepare = function() require("nvim-treesitter").install({ "python" }):wait(300000) end,
})
