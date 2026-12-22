-- Runs a table of cases, each in its own Nvim started on the case file (as with `nvim file.py`),
-- so lazy-loading order matters as in real use. A case without `want` prints RECORD and its result.
--
-- case = { name, ext, lines, cursor, keys, get, setup? }
--   keys:  a string, or chunks fed 100 ms apart (endwise acts in a scheduled callback)
--   get:   "sel" selected text | "buf" whole buffer | "pos" cursor "row:col"
--          | "hl" highlight captures at cursor | a function returning a string
--   setup: function run in the case's Nvim before the cursor is placed
local M = {}

local function result(get)
  if type(get) == "function" then
    return get()
  elseif get == "sel" then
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
    local caps = vim.treesitter.get_captures_at_pos(0, p[1] - 1, p[2])
    return table.concat(vim.tbl_map(function(c) return c.capture end, caps), ",")
  end
end

local function run_case(c)
  local _, _, _, cursor, keys, get, setup = unpack(c)
  vim.wait(300)
  if setup then setup() end
  vim.api.nvim_win_set_cursor(0, cursor)
  local chunks = type(keys) == "table" and keys or { keys }
  -- "x!" stays in Insert mode until a timer-fed chunk leaves it
  for j = 2, #chunks do
    vim.defer_fn(function() vim.api.nvim_feedkeys(vim.keycode(chunks[j]), "m", false) end, 100 * (j - 1))
  end
  vim.api.nvim_feedkeys(vim.keycode(chunks[1]), #chunks > 1 and "mx!" or "mx", false)
  vim.fn.writefile({ (result(get):gsub("\n", "\\n")) }, vim.env.NVIM_TEST_OUT)
  vim.cmd("qa!")
end

--- @param opts? { prepare?: fun() } prepare runs once before the cases (not in the case Nvims)
function M.run(cases, want, opts)
  if vim.env.NVIM_TEST_CASE then
    return run_case(cases[tonumber(vim.env.NVIM_TEST_CASE)])
  end
  if opts and opts.prepare then opts.prepare() end
  local file = debug.getinfo(2, "S").source:sub(2)
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  local fails = 0
  for i, c in ipairs(cases) do
    local name, ext, lines = unpack(c)
    local path, out = ("%s/case%02d.%s"):format(dir, i, ext), ("%s/case%02d.out"):format(dir, i)
    vim.fn.writefile(lines, path)
    vim.system({ vim.v.progpath, "--headless", "-i", "NONE", path, "-c", "luafile " .. file },
      { env = { NVIM_TEST_CASE = tostring(i), NVIM_TEST_OUT = out } }):wait(60000)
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
end

return M
