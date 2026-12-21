-- Behavior: treesitter-based editing (selections, indent, endwise, matchup, treesj) works as expected.
-- Run: tests/nvim/sandbox.zsh --headless -c 'luafile tests/nvim/test_010_treesitter.lua'
-- Each case runs in its own Nvim started on the case file. A case without `want` prints RECORD.

local py = { "class A:", "    def f(self, x):", "        y = x + 1", "        return y" }
local lua = { "if a then", "  b({ 1, 2 })", "end" }

-- keys: a string, or chunks fed 100 ms apart (endwise acts in a scheduled callback)
-- get: sel = selected text, buf = whole buffer, pos = cursor "row:col", hl = highlight captures at cursor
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

local function result(get)
  if get == "sel" then
    local m = vim.fn.mode()
    if not m:match("^[vV\22]") then return "(mode " .. m .. ")" end
    return table.concat(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = m }), "\n")
  elseif get == "buf" then
    return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  elseif get == "pos" then
    local p = vim.api.nvim_win_get_cursor(0)
    return p[1] .. ":" .. p[2]
  elseif get == "hl" then
    local p = vim.api.nvim_win_get_cursor(0)
    return table.concat(vim.tbl_map(function(c) return c.capture end, vim.treesitter.get_captures_at_pos(0, p[1] - 1, p[2])), ",")
  end
end

local this = debug.getinfo(1, "S").source:sub(2)

if vim.env.TS_CASE then
  local _, _, _, cursor, keys, get = unpack(cases[tonumber(vim.env.TS_CASE)])
  vim.wait(300)
  vim.api.nvim_win_set_cursor(0, cursor)
  local chunks = type(keys) == "table" and keys or { keys }
  -- "x!" stays in Insert mode until a timer-fed chunk leaves it
  for j = 2, #chunks do
    vim.defer_fn(function() vim.api.nvim_feedkeys(vim.keycode(chunks[j]), "m", false) end, 100 * (j - 1))
  end
  vim.api.nvim_feedkeys(vim.keycode(chunks[1]), #chunks > 1 and "mx!" or "mx", false)
  vim.fn.writefile({ (result(get):gsub("\n", "\\n")) }, vim.env.TS_OUT)
  vim.cmd("qa!")
end

require("nvim-treesitter").install({ "python" }):wait(300000) -- parsers are installed by hand; lua ships with Nvim

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local fails = 0
for i, c in ipairs(cases) do
  local name, ext, text = unpack(c)
  local path, out = ("%s/case%02d.%s"):format(dir, i, ext), ("%s/case%02d.out"):format(dir, i)
  vim.fn.writefile(text, path)
  vim.system({ vim.v.progpath, "--headless", "-i", "NONE", path, "-c", "luafile " .. this },
    { env = { TS_CASE = tostring(i), TS_OUT = out } }):wait(60000)
  local got = vim.fn.filereadable(out) == 1 and vim.fn.readfile(out)[1] or "(no result)"
  if want[name] == nil then
    io.stdout:write(("RECORD %-22s %s\n"):format(name, got))
  elseif want[name] == got then
    io.stdout:write(("ok   %s\n"):format(name))
  else
    fails = fails + 1
    io.stdout:write(("FAIL %s: got [%s] want [%s]\n"):format(name, got, want[name]))
  end
end
io.stdout:write(("--- %d failure(s)\n"):format(fails))
vim.cmd("cquit " .. math.min(fails, 1))
