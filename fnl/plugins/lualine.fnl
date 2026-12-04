(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local lualine (autoload :lualine))

(local M (define :plugins.lualine))

(nvim.pack! [:nvim-tree/nvim-web-devicons :nvim-lualine/lualine.nvim])

(lualine.setup)

M
