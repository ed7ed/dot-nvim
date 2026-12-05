(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local autopairs (autoload :nvim-autopairs))
(local conds (autoload :nvim-autopairs.conds))

(local M (define :plugins.autopairs))

(nvim.pack! [:windwp/nvim-autopairs])

(autopairs.setup {:check_ts true
                  :disable_in_macro true
                  :disable_in_replace_mode true
                  :enable_check_bracket_line false
                  :map_cr true})

(let [not-lisp (conds.not_filetypes [:fennel :clojure :lisp :scheme :janet])]
  (each [_ rule (ipairs (autopairs.get_rules "'"))]
    (rule:with_pair not-lisp)))

M
