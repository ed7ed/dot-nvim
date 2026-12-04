(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local which-key (autoload :which-key))

(local M (define :plugins.which-key))

(nvim.pack! [:folke/which-key.nvim])

(which-key.setup {:preset :helix :win {:padding [1 2]}})

M
