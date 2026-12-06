(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))

(define M :plugins.misc)

(nvim.pack! [:benoror/gpg.nvim :kylechui/nvim-surround])

M
