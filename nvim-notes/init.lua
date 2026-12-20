require("mdview")
require('mdrun').setup()
vim.g.mapleader = ' ' 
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
                ensure_installed = { "markdown", "markdown_inline", "latex"}, 
                auto_install = true, 
                highlight = { enable = true }, 
                indent = { enable = true }, 
            })
        end,
    },
    {
        "iamcco/markdown-preview.nvim",
        ft = { "markdown" },
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        build = "cd app && npm install",
        init = function()
            vim.g.mkdp_filetypes = { "markdown" }
            vim.g.mkdp_auto_start = 0
            vim.g.mkdp_auto_close = 0
            vim.g.mkdp_refresh_slow = 0
            vim.g.mkdp_theme = "dark"
            vim.g.mkdp_preview_options = {mkit = { breaks = true }}
            vim.g.mkdp_markdown_css = vim.fn.expand("~/.config/nvim-notes/markdown.css")
        end,
        keys = { { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown preview" } },
    },
    {
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
            default = {
                dir_path = "/home/user/Datadrive/A duplicate/New folder/Main/Img",
                relative_to_current_file = false,
                use_absolute_path = true,
                url_encode_path = true,
                prompt_for_file_name = false,
            },
            filetypes = {
                markdown = {
                    url_encode_path = true,
                    template = "![$CURSOR]($FILE_PATH)",
                },
            },
        },
        keys = {
            { "<leader>p", "<cmd>PasteImage<cr>", desc = "Paste image from clipboard" },
        },
    }
})
