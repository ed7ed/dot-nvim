(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))

(local M (define :plugins.misc))

(nvim.pack! [:benoror/gpg.nvim :kylechui/nvim-surround])

M
