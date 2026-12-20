local M = {}
local ns = vim.api.nvim_create_namespace("mdrun")

local function find_block(lines, cur)
  local open
  for i, l in ipairs(lines) do
    if not open then
      if l:match("^```%s*python") or l:match("^```%s*py%s*$") then open = i end
    elseif l:match("^```%s*$") then
      if cur >= open and cur <= i then return open, i end
      open = nil
    end
  end
end

local function preamble(dir, id)
  return ([[
try:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as _plt
    _n = [0]
    def _show(*a, **k):
        _n[0] += 1
        _plt.savefig(f"%s/%s_{_n[0]}.png", dpi=150, bbox_inches="tight")
        _plt.close()
    _plt.show = _show
except ImportError:
    pass
]]):format(dir, id)
end

function M.run()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local s, e = find_block(lines, vim.api.nvim_win_get_cursor(0)[1])
  if not s then return vim.notify("Cursor is not inside a python block", vim.log.levels.WARN) end

  local code = table.concat(vim.list_slice(lines, s + 1, e - 1), "\n")
  local mark = vim.api.nvim_buf_set_extmark(buf, ns, e - 1, 0, {}) -- tracks the closing fence
  local cwd = vim.fn.expand("%:p:h")
  local dir = cwd .. "/figures"
  local id = vim.fn.sha256(code):sub(1, 8)
  vim.fn.mkdir(dir, "p")
  for _, f in ipairs(vim.fn.glob(dir .. "/" .. id .. "_*.png", false, true)) do os.remove(f) end

  local script = vim.fn.tempname() .. ".py"
  vim.fn.writefile(vim.split(preamble(dir, id) .. code, "\n"), script)
  vim.notify("Running python block...")

  vim.system({ "python3", script }, { text = true, cwd = cwd }, function(res)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then return end
      local row = vim.api.nvim_buf_get_extmark_by_id(buf, ns, mark, {})[1]
      vim.api.nvim_buf_del_extmark(buf, ns, mark)

      local out = { "<!-- out -->" }
      local function fence(kind, text)
        table.insert(out, "```" .. kind)
        vim.list_extend(out, vim.split(text, "\n"))
        table.insert(out, "```")
      end
      local stdout, stderr = vim.trim(res.stdout or ""), vim.trim(res.stderr or "")
      if stdout ~= "" then fence("output", stdout) end
      if res.code ~= 0 and stderr ~= "" then fence("error", stderr) end
      for _, f in ipairs(vim.fn.glob(dir .. "/" .. id .. "_*.png", false, true)) do
        table.insert(out, "![](figures/" .. vim.fn.fnamemodify(f, ":t") .. ")")
      end
      table.insert(out, "<!-- /out -->")

      -- replace previous output if present
      local cur = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      local from, to = row + 1, row + 1
      if cur[row + 2] == "<!-- out -->" then
        for k = row + 2, #cur do
          if cur[k] == "<!-- /out -->" then to = k break end
        end
      end
      vim.api.nvim_buf_set_lines(buf, from, to, false, out)
      vim.notify("Done")
    end)
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("MdRun", M.run, {})
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function(a)
      vim.keymap.set("n", "<leader>r", M.run, { buffer = a.buf, desc = "Run python block" })
    end,
  })
end

return M
