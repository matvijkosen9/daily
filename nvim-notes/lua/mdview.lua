local py = vim.fn.expand("~/.local/share/mdview-venv/bin/python")
local script = vim.fn.expand("~/.config/nvim-notes/mdview.py")
local job

function _G.MdViewOpen(url)
  if job then pcall(vim.fn.jobstop, job) end
  job = vim.fn.jobstart({ py, script, url })
end

function _G.MdViewClose()
  if job then pcall(vim.fn.jobstop, job); job = nil end
end

vim.cmd([[
  function! OpenMarkdownPreview(url)
    call v:lua.MdViewOpen(a:url)
  endfunction
]])
vim.g.mkdp_browserfunc = "OpenMarkdownPreview"

vim.api.nvim_create_autocmd("VimLeavePre", { callback = _G.MdViewClose })
vim.keymap.set("n", "<leader>mc", _G.MdViewClose, { desc = "Close md preview window" })


