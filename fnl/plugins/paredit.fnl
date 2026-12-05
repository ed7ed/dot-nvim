(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local paredit (autoload :nvim-paredit))

(local M (define :plugins.paredit))

(nvim.pack! [:julienvincent/nvim-paredit])

(paredit.setup)

M
