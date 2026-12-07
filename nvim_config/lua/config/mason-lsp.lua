local M = {}

function M.setup()
    require("mason-lspconfig").setup({
        ensure_installed = {
            "lua_ls", --brew install lua-language-server
            "marksman",
            "rust_analyzer", --brew install rust-analyzer
            "ts_ls", -- yarn global add tsserver
            "clangd",
            "basedpyright",
            "bashls", -- you may need to run `sudo nvim` in order to install this properly
            "terraformls",
            "tflint",
            "eslint",
        },
        -- Mason also has pyright installed, and enabling it would run a second
        -- Python server beside basedpyright with duplicate diagnostics.
        automatic_enable = { exclude = { "pyright" } },
    })
end

return M
