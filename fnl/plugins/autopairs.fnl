(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local autopairs (autoload :nvim-autopairs))

(local M (define :plugins.autopairs))

(nvim.pack! [:windwp/nvim-autopairs])

(autopairs.setup {:check_ts true
                  :disable_in_macro true
                  :disable_in_replace_mode true
                  :enable_check_bracket_line true})

M
