(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local lualine (autoload :lualine))

(define M :plugins.lualine)

(nvim.pack! [:nvim-tree/nvim-web-devicons :nvim-lualine/lualine.nvim])

(lualine.setup {:sections {:lualine_y [:lsp_status]}})

M
