(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local flash (autoload :flash))

(local M (define :plugins.flash))

(nvim.pack! [:folke/flash.nvim])

(map! [[:n :x :o] :s #(flash.jump) :Flash]
      [[:n :x :o] :S #(flash.treesitter) "Flash treesitter"])

M
