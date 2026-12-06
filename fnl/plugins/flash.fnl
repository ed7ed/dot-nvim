(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local flash (autoload :flash))

(define M :plugins.flash)

(nvim.pack! [:folke/flash.nvim])

(map! [[:n :x :o] :s #(flash.jump) :Flash]
      [[:n :x :o] :S #(flash.treesitter) "Flash treesitter"])

M
