(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local paredit (autoload :nvim-paredit))

(define M :plugins.paredit)

(nvim.pack! [:julienvincent/nvim-paredit])

(paredit.setup)

M
