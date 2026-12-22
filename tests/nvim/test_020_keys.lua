-- Behavior: window and line-movement keys (keymaps.lua, accelerated-jk) on Neovim 0.13.
-- Run: tests/nvim/sandbox.zsh --headless -c 'luafile tests/nvim/test_020_keys.lua'
-- Cases run through tests/nvim/lib.lua (one Nvim per case).

local text = { "a", ("word "):rep(60), "c", "d", "e", "f", "g" } -- line 2 wraps over several screen lines

local function split()
  vim.cmd("vsplit")
  vim.cmd("wincmd h")
end

local function split_with_cursor()
  split()
  vim.api.nvim_buf_set_extmark(0, vim.api.nvim_create_namespace("nvim.multicursor"), 2, 0, {})
end

local function window_and_cursors()
  local ns = vim.api.nvim_create_namespace("nvim.multicursor")
  return vim.fn.winnr() .. " cursors=" .. #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {})
end

local cases = {
  { "<C-l> moves to the right window", "txt", text, { 1, 0 }, "<C-l>", window_and_cursors, split },
  { "<C-l> clears cursors first",      "txt", text, { 1, 0 }, "<C-l>", window_and_cursors, split_with_cursor },
  { "5j moves by real lines",          "txt", text, { 1, 0 }, "5j",    "pos" },
}

local want = {
  ["<C-l> moves to the right window"] = "2 cursors=0",
  ["<C-l> clears cursors first"] = "1 cursors=0",
  ["5j moves by real lines"] = "6:0",
}

local lib = dofile(vim.fs.joinpath(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)), "lib.lua"))
lib.run(cases, want)
