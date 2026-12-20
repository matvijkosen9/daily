vim.g.mapleader = ' ' 
vim.opt.statusline = "%{fnamemodify(getcwd(), ':~')} | %F"
vim.opt.laststatus = 3
vim.opt.number = true 
vim.opt.shiftwidth = 4 
vim.opt.tabstop = 4
vim.opt.expandtab = true 
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim" 
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({"git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath})
	if vim.v.shell_error ~= 0 then 
		vim.api.nvim_echo({
      			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      			{ out, "WarningMsg" },
      			{ "\nPress any key to exit..." },
    		}, true, {})
		vim.fn.getchar() 
		os.exit(1) 
	end
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup({
    {
        "catppuccin/nvim",  
        name = "catppuccin", 
        priority = 1000, 
        config = function() 
            vim.cmd.colorscheme("catppuccin-mocha") 
        end,
    }, 
    {
        "nvim-treesitter/nvim-treesitter", 
        build = ":TSUpdate", 
        config = function() 
            local ok, configs = pcall(require, "nvim-treesitter.configs")
            if not ok then return end
            configs.setup({
                ensure_installed = { "python", "lua", "vim", "vimdoc", "javascript", "typescript" }, 
                auto_install = true, 
                highlight = { enable = true }, 
                indent = { enable = true }, 
            })
        end,
    },
    -- LSP & Autocompletion
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
    },
    config = function()
      local ok_mason, mason = pcall(require, "mason")
      if not ok_mason then return end
      mason.setup()

      local ok_mlsp, mason_lspconfig = pcall(require, "mason-lspconfig")
      if not ok_mlsp then return end
      mason_lspconfig.setup({
        ensure_installed = { "pyright", "ts_ls" },
      })
      
      local ok_cmp_lsp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      local capabilities = ok_cmp_lsp and cmp_nvim_lsp.default_capabilities() or nil

      -- Configure and enable language servers
      vim.lsp.config("pyright", { capabilities = capabilities })
      vim.lsp.config("ts_ls", { capabilities = capabilities })
      vim.lsp.enable("pyright")
      vim.lsp.enable("ts_ls")
      
      -- Autocompletion setup
      local ok_cmp, cmp = pcall(require, "cmp")
      if ok_cmp then
        cmp.setup({
          snippet = {
            expand = function(args)
              pcall(function() require("luasnip").lsp_expand(args.body) end)
            end,
          },
          mapping = cmp.mapping.preset.insert({
            ["<C-Space>"] = cmp.mapping.complete(),
            ["<CR>"] = cmp.mapping.confirm({ select = true }),
            ["<Tab>"] = cmp.mapping.select_next_item(),
            ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          }),
          sources = cmp.config.sources({
            { name = "nvim_lsp" },
          }),
        })
      end

      -- Keymaps
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
      vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover Documentation" })
      vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol" })
      vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show Line Diagnostics" })
    end,
  },
  -- Debug Adapter Protocol (DAP)
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "jay-babu/mason-nvim-dap.nvim",
    },
    config = function()
      local ok_dap, dap = pcall(require, "dap")
      local ok_ui, dapui = pcall(require, "dapui")
      local ok_mason_dap, mason_dap = pcall(require, "mason-nvim-dap")

      if not (ok_dap and ok_ui and ok_mason_dap) then return end

      mason_dap.setup({
        ensure_installed = { "python", "js" },
        automatic_installation = true,
      })

      dapui.setup()

      -- Automatically open/close Debugger UI when starting/stopping sessions
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

      -- Debugging Keymaps
      vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
      vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
      vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
      vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
      vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
    end,
  },
})
