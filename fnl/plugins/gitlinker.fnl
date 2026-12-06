(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local gitlinker (autoload :gitlinker))

(define M :plugins.gitlinker)

(nvim.pack! [:nvim-lua/plenary.nvim :linrongbin16/gitlinker.nvim])

(map! [[:n :v]
       :<leader>gy
       #(gitlinker.link)
       "Copy git source url"
       {:silent true}])

M
