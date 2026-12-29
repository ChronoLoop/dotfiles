local servers = require('kevin.lsp.servers')

return {
    {
        'williamboman/mason-lspconfig.nvim',
        opts = {
            ensure_installed = servers,
            automatic_installation = true,
            automatic_enable = false,
        },

        dependencies = {
            {
                'williamboman/mason.nvim',
                opts = {
                    ui = {
                        border = 'rounded',
                        icons = {
                            package_installed = '◍',
                            package_pending = '◍',
                            package_uninstalled = '◍',
                        },
                    },
                    log_level = vim.log.levels.INFO,
                    max_concurrent_installers = 4,
                },
            },
            'neovim/nvim-lspconfig',
        },
        config = function()
            local capabilities = vim.lsp.protocol.make_client_capabilities()

            local default_config = {
                capabilities = capabilities,
            }

            local function config(_config)
                return vim.tbl_deep_extend('force', {
                    capabilities = capabilities,
                }, _config or {})
            end

            for _, server in pairs(servers) do
                local has_custom_config, server_custom_config = pcall(require, 'kevin.lsp.settings.' .. server)
                vim.lsp.enable(server)
                if has_custom_config then
                    vim.lsp.config(server, config(server_custom_config))
                else
                    vim.lsp.config(server, default_config)
                end
            end
        end,
    },
}
