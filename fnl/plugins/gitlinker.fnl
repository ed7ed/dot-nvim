(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local gitlinker (autoload :gitlinker))

(local M (define :plugins.gitlinker))

(nvim.pack! [:nvim-lua/plenary.nvim :linrongbin16/gitlinker.nvim])

(map! [[:n :v]
       :<leader>gy
       #(gitlinker.link)
       "Copy git source url"
       {:silent true}])

M
