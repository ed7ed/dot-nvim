(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local which-key (autoload :which-key))

(define M :plugins.which-key)

(nvim.pack! [:folke/which-key.nvim])

(which-key.setup {:preset :helix :win {:padding [1 2]}})

M
