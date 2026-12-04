(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local yanky (autoload :yanky))

(local M (define :plugins.yanky))

(nvim.pack! [:gbprod/yanky.nvim])

(yanky.setup {:highlight {:on_put false :on_yank false}})

(map! [[:n :x] :p "<Plug>(YankyPutAfter)" "Yanky put after"]
      [[:n :x] :P "<Plug>(YankyPutBefore)" "Yanky put before"]
      [[:n :x] :gp "<Plug>(YankyGPutAfter)" "Yanky gput after"]
      [[:n :x] :gP "<Plug>(YankyGPutBefore)" "Yanky gput before"]
      [:n :<c-p> "<Plug>(YankyNextEntry)" "Yanky cycle forward"]
      [:n :<c-n> "<Plug>(YankyPreviousEntry)" "Yanky cycle backward"])

M
